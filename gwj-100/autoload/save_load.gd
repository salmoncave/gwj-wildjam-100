extends Node

const EARTH = preload("uid://ca00vq5rapmnb")
const JUPITER = preload("uid://cl5xm5hlkgyx5")
const MARS = preload("uid://f3ur0f3pa6lc")
const NEPTUNE = preload("uid://udeekqsu1sy8")
const SATURN = preload("uid://bngj88nfitgty")
const URANUS = preload("uid://e463y82xhv2c")

var planets: Array[PlanetData] = [EARTH, JUPITER, MARS, NEPTUNE, SATURN, URANUS]

##Const used file path to the folder holding save data
const USER_SAVE_FILE_PATH: String = "user://savedata/"
const SAVE_DATA_FILE_NAME := "/save_data.tres"

var save_path := USER_SAVE_FILE_PATH + SAVE_DATA_FILE_NAME

var save_data: SaveData:
	get():
		return _save_data

@warning_ignore_start("unused_private_class_variable")
##Resouce is how we save
var _save_data: SaveData
##Checks to see if we are in the editor.
var _in_editor = OS.has_feature("editor")

func _init() -> void:
	#Create folder for saving resources in
	_load_or_create_save_data()

func _load_or_create_save_data() -> void:
	if not DirAccess.dir_exists_absolute(USER_SAVE_FILE_PATH):
		#print("Save Directoy does not exist, creating new directory")
		DirAccess.make_dir_absolute(USER_SAVE_FILE_PATH)
	
	if ResourceLoader.exists(save_path):
		_save_data = ResourceLoader.load(save_path)
	else:
		var new_save_data := SaveData.new()
		ResourceSaver.save(new_save_data, save_path)
		_save_data = new_save_data

func get_planet_by_id(id: int) -> PlanetData:
	for planet in planets:
		if planet.planet_id == id:
			return planet
		
	return null

func save():
	#var error_check = 
	ResourceSaver.save(_save_data, save_path)  #Error #Checking
	#if error_check:
		#push_error("ERROR OCCURED WHILE SAVING SETTINGS_DATA : ERROR ", error_check)

##Clears EVERYTHING within the save folder
func _clear_user_data() -> void:
	for file in DirAccess.get_files_at(USER_SAVE_FILE_PATH):
		DirAccess.remove_absolute(USER_SAVE_FILE_PATH + file)
