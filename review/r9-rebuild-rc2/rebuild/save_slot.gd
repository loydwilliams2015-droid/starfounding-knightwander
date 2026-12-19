extends RefCounted
## Explicit new save namespace; no automatic mutation of legacy saves.
const PATH := "user://sk_reconstructed_rc2_slot.json"
static func save_data(data:Dictionary,path:String=PATH)->bool:
    var payload:=JSON.stringify(data)
    var envelope:=JSON.stringify({"payload":payload,"sha256":payload.sha256_text()})
    var temp:=path+".tmp"
    var file:=FileAccess.open(temp,FileAccess.WRITE)
    if file==null:return false
    file.store_string(envelope);file.flush()
    var err:=file.get_error()
    file.close()
    if err!=OK:return false
    return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))==OK
static func load_data(path:String=PATH)->Dictionary:
    if not FileAccess.file_exists(path):return {}
    var f:=FileAccess.open(path,FileAccess.READ)
    if f==null:return {}
    if f.get_length()>8192:f.close();return {}
    var raw:=f.get_as_text();f.close()
    var doc:Variant=JSON.parse_string(raw)
    if not doc is Dictionary or not doc.get("payload") is String or not doc.get("sha256") is String:return {}
    if doc["payload"].sha256_text()!=doc["sha256"]:return {}
    var parsed:Variant=JSON.parse_string(doc["payload"])
    return parsed if parsed is Dictionary else {}
