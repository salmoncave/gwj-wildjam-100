extends Node
	
##Const used file path to the folder holding save data
const USER_SAVE_FILE_PATH: String = "user://savedata/"
##Const used for _ data path 
const _DATA_PATH : String = "_data.tres"

@warning_ignore_start("unused_private_class_variable")
##Resouce is how we save
var _current_resource : Resource = Resource.new()

##Checks to see if we are in the editor.
var _in_editor = OS.has_feature("editor")


func _init() -> void:
	#Create Folder for saveing resources within
	DirAccess.make_dir_absolute(USER_SAVE_FILE_PATH)

func save_resource(resource: SaveData):
	var error_check = ResourceSaver.save(resource, USER_SAVE_FILE_PATH + resource.file_path)  #Error #Checking
	if error_check:
		push_error("ERROR OCCURED WHILE SAVING SETTINGS_DATA : ERROR ", error_check)

func load_resource(resource: SaveData) -> Resource:
	var temp = null
	if ResourceLoader.exists(USER_SAVE_FILE_PATH + resource.file_path):
		temp = ResourceLoader.load(USER_SAVE_FILE_PATH + resource.file_path).duplicate(true)
	return temp

##Clears EVERYTHING within the save folder
func _clear_user_data() -> void:
	for file in DirAccess.get_files_at(USER_SAVE_FILE_PATH):
		DirAccess.remove_absolute(USER_SAVE_FILE_PATH + file)
