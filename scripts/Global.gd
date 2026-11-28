extends Node

# Sahne ve arka planların anlık açılması için ön yüklemeler
const SAHNE_LEVEL_MENU: PackedScene = preload("res://LevelMenu.tscn")
const SAHNE_GAME: PackedScene = preload("res://Game.tscn")

const ON_BELLEK_GORSELLER = [
	preload("res://images/arkaplan_animals.png"),
	preload("res://images/arkaplan_farm.png"),
	preload("res://images/arkaplan_forest.png"),
	preload("res://images/arkaplan_ocean.png")
]

# Oyuncunun seçtiği kategori ve seviye
var secilen_kategori: String = "Animals"
var secilen_seviye: int = 1
var on_bellek_dokular: Dictionary = {}

# Seviye ve kategori verileri
var kategoriler = {
	"Animals": {
		1: {
			"animals": [
				{"id": "bear", "name": "Bear", "image": "res://assets/animals/bear.png", "target_id": "cave", "scale": 1.0},
				{"id": "buffalo", "name": "Buffalo", "image": "res://assets/animals/buffalo.png", "target_id": "farm", "scale": 1.4},
				{"id": "chick", "name": "Chick", "image": "res://assets/animals/chick.png", "target_id": "brooder", "scale": 1.0}
			],
			"habitats": [
				{"id": "cave", "name": "Cave", "image": "res://assets/homes/Cave.png", "scale": 1.0},
				{"id": "farm", "name": "Farm", "image": "res://assets/homes/Farm.png", "scale": 1.0},
				{"id": "brooder", "name": "Brooder", "image": "res://assets/homes/brooder.png", "scale": 1.0}
			]
		}
	},
	"Farm": {
		1: {
			"animals": [
				{"id": "cow", "name": "Cow", "image": "res://assets/animals/cow.png", "target_id": "pasture", "scale": 1.0},
				{"id": "sheep", "name": "Sheep", "image": "res://assets/animals/sheep.png", "target_id": "pen", "scale": 1.0},
				{"id": "horse", "name": "Horse", "image": "res://assets/animals/horse.png", "target_id": "stable", "scale": 1.0}
			],
			"habitats": [
				{"id": "pen", "name": "Pen", "image": "res://assets/homes/pen.png", "scale": 1.0},
				{"id": "pasture", "name": "Pasture", "image": "res://assets/homes/pasture.png", "scale": 1.0},
				{"id": "stable", "name": "Stable", "image": "res://assets/homes/stable.png", "scale": 1.0}
			]
		}
	},
	"Forest": {
		1: {
			"animals": [
				{"id": "owl", "name": "Owl", "image": "res://assets/animals/owl.png", "target_id": "tree_hollow", "scale": 1.1},
				{"id": "fox", "name": "Fox", "image": "res://assets/animals/fox.png", "target_id": "fox_den", "scale": 1.0},
				{"id": "frog", "name": "Frog", "image": "res://assets/animals/frog.png", "target_id": "pond", "scale": 1.0}
			],
			"habitats": [
				{"id": "tree_hollow", "name": "Tree Hollow", "image": "res://assets/homes/tree_hollow.png", "scale": 1.0},
				{"id": "fox_den", "name": "Fox Den", "image": "res://assets/homes/fox_den.png", "scale": 1.0},
				{"id": "pond", "name": "Pond", "image": "res://assets/homes/pond.png", "scale": 1.0}
			]
		}
	},
	"Ocean": {
		1: {
			"animals": [
				{"id": "clownfish", "name": "Clownfish", "image": "res://assets/animals/clownfish.png", "target_id": "anemone", "scale": 1.0},
				{"id": "sea_turtle", "name": "Sea Turtle", "image": "res://assets/animals/sea_turtle.png", "target_id": "coral_reef", "scale": 1.0},
				{"id": "crab", "name": "Crab", "image": "res://assets/animals/crab.png", "target_id": "seashell_nest", "scale": 1.0}
			],
			"habitats": [
				{"id": "coral_reef", "name": "Coral Reef", "image": "res://assets/homes/coral_reef.png", "scale": 1.0},
				{"id": "seashell_nest", "name": "Seashell Nest", "image": "res://assets/homes/seashell_nest.png", "scale": 1.0},
				{"id": "anemone", "name": "Anemone", "image": "res://assets/homes/anemone.png", "scale": 1.0}
			]
		}
	}
}

func _ready() -> void:
	_tum_gorselleri_onbellekle()

func _tum_gorselleri_onbellekle() -> void:
	for kat in kategoriler.values():
		for seviye in kat.values():
			for item in seviye.get("animals", []) + seviye.get("habitats", []):
				var yol: String = item["image"]
				if ResourceLoader.exists(yol) and not on_bellek_dokular.has(yol):
					on_bellek_dokular[yol] = load(yol)
