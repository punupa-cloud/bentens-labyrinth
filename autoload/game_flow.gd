extends Node

const MAIN_MENU := "res://scenes/main_menu.tscn"
const FIGHT_SCREEN := "res://scenes/fight_screen.tscn"

var lernziel_id := ""

func start_fight(id: String) -> void:
	lernziel_id = id
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func to_main_menu() -> void:
	lernziel_id = ""
	get_tree().change_scene_to_file(MAIN_MENU)
