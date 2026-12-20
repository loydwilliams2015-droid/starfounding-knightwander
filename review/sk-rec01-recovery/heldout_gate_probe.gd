extends SceneTree
const GEN = preload("res://qa/map/r2_m01_route_generator.gd")
const SAFE = preload("res://qa/map/r2_m03_chain_safety.gd")
const GATE = preload("res://patches/r2_m04_native_gate_REC01.gd")
var checks := 0
var fails := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String, seed_id: int, screens: int) -> void:
    checks += 1
    if not ok:
        fails += 1
        print("FAIL ", seed_id, "/", screens, " ", label)
func rejected(r: Dictionary) -> bool:
    return r.blocked and r.items.is_empty() and r.events.is_empty()
func run() -> void:
    for n in [4,5,6]:
        for s in range(1000,1016):
            var route: Dictionary = GEN.generate(s,n)
            var proxy: Dictionary = SAFE.classify(route,GEN.validate(route))
            var proposed: Dictionary = SAFE.safe_placements(route,proxy)
            var witnesses: Array[Dictionary] = []
            for i in range(route.edges.size()):
                witnesses.append({"edge":i,"origin_grounded":true,"landed_target":true})
            var issued: Dictionary = GATE.certificate(route,witnesses)
            var accepted: Dictionary = GATE.certified_placements(route,proxy,issued,proposed)
            check(proxy.passable and not accepted.blocked and not accepted.items.is_empty() and not accepted.events.is_empty(),"same-route placements survive",s,n)
            var reverse: Dictionary = {}; var keys: Array = route.keys(); keys.reverse()
            for k in keys: reverse[k] = route[k]
            check(not GATE.certified_placements(reverse,proxy,issued,proposed).blocked,"dictionary insertion order irrelevant",s,n)
            witnesses.reverse()
            check(GATE.certificate(route,witnesses).native_pass,"all edges in reverse observation order",s,n)
            var mutated: Dictionary = route.duplicate(true); mutated.ground[0].width -= 1
            check(rejected(GATE.certified_placements(mutated,proxy,issued,proposed)),"ground changes invalidate stale evidence",s,n)
            mutated=route.duplicate(true); mutated.edges[0].to=mutated.edges[0].to+1
            check(rejected(GATE.certified_placements(mutated,proxy,issued,proposed)),"directed edge changes invalidate stale evidence",s,n)
            var fault: Array[Dictionary] = witnesses.duplicate(true); fault[0].origin_grounded=false
            check(rejected(GATE.certified_placements(route,proxy,GATE.certificate(route,fault),proposed)),"missing grounded origin blocks placements",s,n)
            fault=witnesses.duplicate(true); fault[0].edge=route.edges.size()
            check(rejected(GATE.certified_placements(route,proxy,GATE.certificate(route,fault),proposed)),"out-of-range edge blocks placements",s,n)
            var bad_proxy: Dictionary = proxy.duplicate(true); bad_proxy.passable=false
            check(rejected(GATE.certified_placements(route,bad_proxy,issued,proposed)),"proxy failure blocks placements",s,n)
    print("REC01_HELDOUT checks=",checks," failures=",fails," routes=48 synthetic_witnesses_only=true")
    quit(int(fails>0))
