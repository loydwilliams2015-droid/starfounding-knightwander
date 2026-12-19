extends "res://rebuild/expedition_state.gd"
## Consequential guardian ledger extends, never overwrites, RC2 authority.
const COMBAT_FORMAT := "SK_R9_REBUILD_RC3_v1"
const MAX_HEALTH := 3
const GUARDIAN_REWARD := 50
const GUARDIAN_HP := 2
const ANCHORS := [Vector2(1610,450),Vector2(3500,450),Vector2(5450,450)]
var defeated:Dictionary={}
var health:=MAX_HEALTH
var hp:Array[int]=[GUARDIAN_HP,GUARDIAN_HP,GUARDIAN_HP]
var hurt_ticks:=0
func score()->int:return super.score()+defeated.size()*GUARDIAN_REWARD
func guardian_hit(id:int)->String:
    if id<0 or id>=ANCHORS.size() or defeated.has(id):return "IGNORED"
    hp[id]-=1
    if hp[id]>0:return "HIT"
    hp[id]=0;defeated[id]=true
    return "DISPELLED"
func interact(feet:Vector2)->String:
    var d:=near(feet)
    if d>=0 and d==next_shrine() and district_count(d)==6 and not defeated.has(d):
        cancel();return "GUARDIAN"
    return super.interact(feet)
func press_symbol(symbol:int,feet:Vector2)->String:
    if active>=0 and not defeated.has(active):cancel();return "INACTIVE"
    return super.press_symbol(symbol,feet)
func hurt()->String:
    if hurt_ticks>0 or health<=0 or finished():return "IGNORED"
    health-=1;hurt_ticks=54;cancel()
    return "RECOVER" if health==0 else "HURT"
func step_hurt()->void:
    hurt_ticks=maxi(0,hurt_ticks-1)
func reset_transient()->void:
    health=MAX_HEALTH;hurt_ticks=54
    for i in range(ANCHORS.size()):hp[i]=0 if defeated.has(i) else GUARDIAN_HP
func recover()->Vector2:
    var pos:=super.recover()
    reset_transient()
    return pos
func snapshot()->Dictionary:
    var data:=super.snapshot()
    data["format"]=COMBAT_FORMAT
    var a:=defeated.keys();a.sort()
    data["guardians"]=a
    return data
func restore(data:Dictionary)->bool:
    if data.get("format")!=COMBAT_FORMAT or not data.get("guardians") is Array or not data.get("seals") is Array:return false
    var candidate:Dictionary={}
    for raw in data["guardians"]:
        if not (raw is int or raw is float) or not is_finite(float(raw)) or raw!=int(raw):return false
        var i:=int(raw)
        if i<0 or i>=ANCHORS.size() or candidate.has(i):return false
        candidate[i]=true
    # Validate combat prerequisites before the base transaction can mutate anything.
    for raw in data["seals"]:
        if not (raw is int or raw is float) or not is_finite(float(raw)) or raw!=int(raw):return false
        if not candidate.has(int(raw)):return false
    var base:=data.duplicate(true);base["format"]=FORMAT
    if not super.restore(base):return false
    defeated=candidate;reset_transient()
    return true
