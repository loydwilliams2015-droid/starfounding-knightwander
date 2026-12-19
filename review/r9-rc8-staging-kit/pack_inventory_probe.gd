extends SceneTree
const LEGACY:=["res://assets/knight_crouching.png", "res://assets/knight_standing.png", "res://assets/knight_transition_compress.png", "res://assets/knight_transition_compress_s19_trial.png", "res://assets/knight_transition_compress_s20_narrow.png", "res://assets/knight_transition_compress_s22_trial.png", "res://assets/knight_transition_settle.png", "res://assets/knight_transition_settle_s21_trial.png", "res://assets/knight_transition_settle_s22_trial.png", "res://assets/s24/profile_A_8x64x128.png", "res://assets/s24/profile_A_atlas_review.png"]
var n:=0
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
    n+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func run()->void:
    for path in LEGACY:
        check(not FileAccess.file_exists(path) and not ResourceLoader.exists(path),"legacy reference absent: "+path)
    for pair in [["standing",128],["settling",112],["compression",94],["crouching",80]]:
        var path:String="res://rc7/assets/"+pair[0]+".png"
        var tex:=load(path) as Texture2D
        check(is_instance_valid(tex) and tex.get_size()==Vector2(64,pair[1]),"candidate texture loaded: "+path)
    check(not ResourceLoader.exists("res://rc7/expedition.tscn"),"RC7 duplicate overlay absent")
    check(not ResourceLoader.exists("res://rc5/tests/route_review.gd"),"route QA script not included")
    check(not ResourceLoader.exists("res://rc4/tests/quality_route_test.gd"),"quality QA script not included")
    check(ProjectSettings.get_setting("application/run/main_scene")=="res://rc5/expedition.tscn","entry scene set")
    check(ProjectSettings.get_setting("application/config/name")=="Starfounding Knightwander RC8 Private Staging","isolated user-data namespace")
    print("RC8_PACK_INVENTORY_RESULT checks=",n," failures=",failures)
    quit(0 if failures==0 else 1)
