extends RefCounted
## New recovery-candidate ledger. No STAR07A save compatibility claim.
const MARKS := [
    Vector2(320,370),Vector2(700,415),Vector2(1100,280),Vector2(1450,370),Vector2(1600,370),Vector2(1720,370),
    Vector2(2020,370),Vector2(2230,370),Vector2(2430,280),Vector2(2660,370),Vector2(3040,415),Vector2(3310,370),
    Vector2(3890,370),Vector2(4120,280),Vector2(4290,370),Vector2(4650,415),Vector2(5050,370),Vector2(5300,280)
]
const SHRINES := [Vector2(1820,450),Vector2(3680,450),Vector2(5520,450)]
const NAMES := ["Moon Gate","Wandering Court","Astral Observatory"]
const CLUES := ["Moon first, Star second, Sun last.",
    "Sun before Star; Moon between them.",
    "Star before Sun; Moon last."]
const ANSWERS := [[3,2,1],[1,3,2],[2,1,3]]
const START := Vector2(190,450)
const RADIUS := 76.0
const FORMAT := "SK_R9_REBUILD_RC2_v1"
var marks: Dictionary = {}
var seals: Dictionary = {}
var active := -1
var step := 0
var recovery := 0
func total()->int:return marks.size()
func score()->int:return marks.size()*10+seals.size()*100
func finished()->bool:return seals.size()==3
func district_count(d:int)->int:
    var n:=0
    for i in range(d*6,d*6+6):
        if marks.has(i):n+=1
    return n
func next_mark()->int:
    for i in range(MARKS.size()):
        if not marks.has(i):return i
    return -1
func next_shrine()->int:
    for i in range(SHRINES.size()):
        if not seals.has(i):return i
    return -1
func collect_contact(rect:Rect2)->int:
    if finished():return 0
    var n:=0
    var reach:=rect.grow(12)
    for i in range(MARKS.size()):
        if not marks.has(i) and reach.has_point(MARKS[i]):
            marks[i]=true;n+=1
    return n
func cancel()->void:
    active=-1;step=0
func near(feet:Vector2)->int:
    for i in range(SHRINES.size()):
        if feet.distance_to(SHRINES[i])<=RADIUS:return i
    return -1
func interact(feet:Vector2)->String:
    var d:=near(feet)
    if d<0:cancel();return "FAR"
    if seals.has(d):cancel();return "OPEN"
    if d!=next_shrine():cancel();return "PREVIOUS"
    if district_count(d)!=6:cancel();return "MARKS"
    if active!=d:active=d;step=0
    return "PUZZLE"
func press_symbol(symbol:int,feet:Vector2)->String:
    if active<0 or near(feet)!=active:cancel();return "INACTIVE"
    if symbol<1 or symbol>3:return "INVALID"
    if symbol!=ANSWERS[active][step]:step=0;return "WRONG"
    step+=1
    if step<3:return "CORRECT"
    seals[active]=true
    cancel()
    return "FINISHED" if finished() else "SEALED"
func checkpoint()->Vector2:
    return START if seals.is_empty() else SHRINES[seals.size()-1]
func recover()->Vector2:
    recovery+=1;cancel();return checkpoint()
func snapshot()->Dictionary:
    var a:=marks.keys();a.sort()
    var b:=seals.keys();b.sort()
    return {"format":FORMAT,"marks":a,"seals":b}
func restore(data:Dictionary)->bool:
    if data.get("format")!=FORMAT or not data.get("marks") is Array or not data.get("seals") is Array:return false
    var m:Dictionary={}
    var s:Dictionary={}
    for raw in data["marks"]:
        if not (raw is int or raw is float) or not is_finite(float(raw)) or raw!=int(raw):return false
        var i:=int(raw)
        if i<0 or i>=MARKS.size() or m.has(i):return false
        m[i]=true
    for raw in data["seals"]:
        if not (raw is int or raw is float) or not is_finite(float(raw)) or raw!=int(raw):return false
        var i:=int(raw)
        if i<0 or i>=SHRINES.size() or s.has(i):return false
        s[i]=true
    for i in range(s.size()):
        if not s.has(i):return false
        for j in range(i*6,i*6+6):
            if not m.has(j):return false
    marks=m;seals=s;cancel()
    return true
