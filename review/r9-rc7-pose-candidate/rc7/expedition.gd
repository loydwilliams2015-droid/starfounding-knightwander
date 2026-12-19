extends "res://rc5/expedition.gd"
## Optional art-only lab, never the incumbent scene. Reads existing pose/cadence.
const CANDIDATES:=[preload("res://rc7/assets/standing.png"),preload("res://rc7/assets/settling.png"),preload("res://rc7/assets/compression.png"),preload("res://rc7/assets/crouching.png")]
const SEQUENCE:=[0,0,1,2,3,3,3,3]
var original_candidate:Sprite2D
var candidate_index:=-1
var candidate_assignments:=0
func _ready()->void:
    super._ready()
    var driver:Node=stage.demo.art_driver
    driver.overlay.hide()
    original_candidate=Sprite2D.new()
    original_candidate.name="RC7OriginalPoseCandidate"
    original_candidate.centered=true
    original_candidate.region_enabled=false
    original_candidate.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
    original_candidate.z_index=driver.overlay.z_index
    original_candidate.light_mask=driver.overlay.light_mask
    stage.demo.actor.add_child(original_candidate)
    sync_candidate()
func _physics_process(dt:float)->void:
    super._physics_process(dt)
    if is_instance_valid(original_candidate):sync_candidate()
func sync_candidate()->void:
    var driver:Node=stage.demo.art_driver
    var index:int=SEQUENCE[clampi(driver.phase,0,7)]
    if index!=candidate_index:
        candidate_index=index
        var tex:Texture2D=CANDIDATES[index]
        original_candidate.texture=tex
        original_candidate.offset=Vector2(0,-tex.get_height()*0.5)
        candidate_assignments+=1
    original_candidate.position=driver.overlay.position
    original_candidate.flip_h=driver.overlay.flip_h
