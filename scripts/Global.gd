extends Node

const KAYIT_YOLU: String = "user://ilerleme.cfg"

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

# Her kategori için cihaza kaydedilen açık en yüksek seviye
var acik_seviyeler: Dictionary = {
	"Animals": 1,
	"Farm": 1,
	"Forest": 1,
	"Ocean": 1
}

# 4 Kategori x 6 Seviye tam veri yapısı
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
		},
		2: {
			"animals": [
				{"id": "dog", "name": "Dog", "image": "res://assets/animals/dog.png", "target_id": "doghouse", "scale": 1.0},
				{"id": "cat", "name": "Cat", "image": "res://assets/animals/cat.png", "target_id": "cat_bed", "scale": 1.0},
				{"id": "rabbit", "name": "Rabbit", "image": "res://assets/animals/rabbit.png", "target_id": "burrow", "scale": 1.0}
			],
			"habitats": [
				{"id": "cat_bed", "name": "Cat Bed", "image": "res://assets/homes/cat_bed.png", "scale": 1.0},
				{"id": "burrow", "name": "Burrow", "image": "res://assets/homes/burrow.png", "scale": 1.0},
				{"id": "doghouse", "name": "Doghouse", "image": "res://assets/homes/doghouse.png", "scale": 1.0}
			]
		},
		3: {
			"animals": [
				{"id": "lion", "name": "Lion", "image": "res://assets/animals/lion.png", "target_id": "savanna", "scale": 1.1},
				{"id": "monkey", "name": "Monkey", "image": "res://assets/animals/monkey.png", "target_id": "jungle_tree", "scale": 1.0},
				{"id": "penguin", "name": "Penguin", "image": "res://assets/animals/penguin.png", "target_id": "igloo", "scale": 1.0}
			],
			"habitats": [
				{"id": "jungle_tree", "name": "Jungle Tree", "image": "res://assets/homes/jungle_tree.png", "scale": 1.0},
				{"id": "igloo", "name": "Igloo", "image": "res://assets/homes/igloo.png", "scale": 1.0},
				{"id": "savanna", "name": "Savanna", "image": "res://assets/homes/savanna.png", "scale": 1.0}
			]
		},
		4: {
			"animals": [
				{"id": "bee", "name": "Bee", "image": "res://assets/animals/bee.png", "target_id": "beehive", "scale": 1.0},
				{"id": "bird", "name": "Bird", "image": "res://assets/animals/bird.png", "target_id": "bird_nest", "scale": 1.0},
				{"id": "squirrel", "name": "Squirrel", "image": "res://assets/animals/squirrel.png", "target_id": "tree_hollow", "scale": 1.0}
			],
			"habitats": [
				{"id": "bird_nest", "name": "Bird Nest", "image": "res://assets/homes/bird_nest.png", "scale": 1.0},
				{"id": "tree_hollow", "name": "Tree Hollow", "image": "res://assets/homes/tree_hollow.png", "scale": 1.0},
				{"id": "beehive", "name": "Beehive", "image": "res://assets/homes/beehive.png", "scale": 1.0}
			]
		},
		5: {
			"animals": [
				{"id": "elephant", "name": "Elephant", "image": "res://assets/animals/elephant.png", "target_id": "watering_hole", "scale": 1.2},
				{"id": "camel", "name": "Camel", "image": "res://assets/animals/camel.png", "target_id": "desert", "scale": 1.1},
				{"id": "polar_bear", "name": "Polar Bear", "image": "res://assets/animals/polar_bear.png", "target_id": "iceberg", "scale": 1.1}
			],
			"habitats": [
				{"id": "desert", "name": "Desert", "image": "res://assets/homes/desert.png", "scale": 1.0},
				{"id": "iceberg", "name": "Iceberg", "image": "res://assets/homes/iceberg.png", "scale": 1.0},
				{"id": "watering_hole", "name": "Watering Hole", "image": "res://assets/homes/watering_hole.png", "scale": 1.0}
			]
		},
		6: {
			"animals": [
				{"id": "bat", "name": "Bat", "image": "res://assets/animals/bat.png", "target_id": "cave_for_bat", "scale": 1.0},
				{"id": "turtle", "name": "Turtle", "image": "res://assets/animals/turtle.png", "target_id": "pond_for_turtle", "scale": 1.0},
				{"id": "spider", "name": "Spider", "image": "res://assets/animals/spider.png", "target_id": "spider_web", "scale": 1.0}
			],
			"habitats": [
				{"id": "pond_for_turtle", "name": "Pond", "image": "res://assets/homes/pond_for_turtle.png", "scale": 1.0},
				{"id": "spider_web", "name": "Spider Web", "image": "res://assets/homes/spider_web.png", "scale": 1.0},
				{"id": "cave_for_bat", "name": "Cave", "image": "res://assets/homes/cave_for_bat.png", "scale": 1.0}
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
		},
		2: {
			"animals": [
				{"id": "chicken", "name": "Chicken", "image": "res://assets/animals/chicken.png", "target_id": "coop", "scale": 1.0},
				{"id": "pig", "name": "Pig", "image": "res://assets/animals/pig.png", "target_id": "pigsty", "scale": 1.0},
				{"id": "duck", "name": "Duck", "image": "res://assets/animals/duck.png", "target_id": "farm_pond", "scale": 1.0}
			],
			"habitats": [
				{"id": "pigsty", "name": "Pigsty", "image": "res://assets/homes/pigsty.png", "scale": 1.0},
				{"id": "farm_pond", "name": "Farm Pond", "image": "res://assets/homes/farm_pond.png", "scale": 1.0},
				{"id": "coop", "name": "Coop", "image": "res://assets/homes/coop.png", "scale": 1.0}
			]
		},
		3: {
			"animals": [
				{"id": "goat", "name": "Goat", "image": "res://assets/animals/goat.png", "target_id": "barn", "scale": 1.0},
				{"id": "dog", "name": "Dog", "image": "res://assets/animals/dog.png", "target_id": "doghouse", "scale": 1.0},
				{"id": "bee", "name": "Bee", "image": "res://assets/animals/bee.png", "target_id": "beehive", "scale": 1.0}
			],
			"habitats": [
				{"id": "doghouse", "name": "Doghouse", "image": "res://assets/homes/doghouse.png", "scale": 1.0},
				{"id": "beehive", "name": "Beehive", "image": "res://assets/homes/beehive.png", "scale": 1.0},
				{"id": "barn", "name": "Barn", "image": "res://assets/homes/barn.png", "scale": 1.0}
			]
		},
		4: {
			"animals": [
				{"id": "donkey", "name": "Donkey", "image": "res://assets/animals/donkey.png", "target_id": "stable", "scale": 1.0},
				{"id": "turkey", "name": "Turkey", "image": "res://assets/animals/turkey.png", "target_id": "coop", "scale": 1.0},
				{"id": "cat", "name": "Cat", "image": "res://assets/animals/cat.png", "target_id": "hayloft", "scale": 1.0}
			],
			"habitats": [
				{"id": "coop", "name": "Coop", "image": "res://assets/homes/coop.png", "scale": 1.0},
				{"id": "hayloft", "name": "Hayloft", "image": "res://assets/homes/hayloft.png", "scale": 1.0},
				{"id": "stable", "name": "Stable", "image": "res://assets/homes/stable.png", "scale": 1.0}
			]
		},
		5: {
			"animals": [
				{"id": "goose", "name": "Goose", "image": "res://assets/animals/goose.png", "target_id": "farm_pond", "scale": 1.0},
				{"id": "rabbit", "name": "Rabbit", "image": "res://assets/animals/rabbit.png", "target_id": "hutch", "scale": 1.0},
				{"id": "rooster", "name": "Rooster", "image": "res://assets/animals/rooster.png", "target_id": "fence", "scale": 1.0}
			],
			"habitats": [
				{"id": "hutch", "name": "Hutch", "image": "res://assets/homes/hutch.png", "scale": 1.0},
				{"id": "fence", "name": "Fence", "image": "res://assets/homes/fence.png", "scale": 1.0},
				{"id": "farm_pond", "name": "Farm Pond", "image": "res://assets/homes/farm_pond.png", "scale": 1.0}
			]
		},
		6: {
			"animals": [
				{"id": "buffalo", "name": "Buffalo", "image": "res://assets/animals/buffalo.png", "target_id": "pasture", "scale": 1.3},
				{"id": "chick", "name": "Chick", "image": "res://assets/animals/chick.png", "target_id": "brooder", "scale": 1.0},
				{"id": "lamb", "name": "Lamb", "image": "res://assets/animals/lamb.png", "target_id": "pen", "scale": 1.0}
			],
			"habitats": [
				{"id": "brooder", "name": "Brooder", "image": "res://assets/homes/brooder.png", "scale": 1.0},
				{"id": "pen", "name": "Pen", "image": "res://assets/homes/pen.png", "scale": 1.0},
				{"id": "pasture", "name": "Pasture", "image": "res://assets/homes/pasture.png", "scale": 1.0}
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
		},
		2: {
			"animals": [
				{"id": "bear", "name": "Bear", "image": "res://assets/animals/bear.png", "target_id": "cave", "scale": 1.0},
				{"id": "squirrel", "name": "Squirrel", "image": "res://assets/animals/squirrel.png", "target_id": "tree_hollow_for_squirrel", "scale": 1.0},
				{"id": "deer", "name": "Deer", "image": "res://assets/animals/deer.png", "target_id": "meadow", "scale": 1.0}
			],
			"habitats": [
				{"id": "tree_hollow_for_squirrel", "name": "Tree Hollow For Squirrel", "image": "res://assets/homes/tree_hollow_for_squirrel.png", "scale": 1.0},
				{"id": "meadow", "name": "Meadow", "image": "res://assets/homes/meadow.png", "scale": 1.0},
				{"id": "cave", "name": "Cave", "image": "res://assets/homes/Cave.png", "scale": 1.0}
			]
		},
		3: {
			"animals": [
				{"id": "wolf", "name": "Wolf", "image": "res://assets/animals/wolf.png", "target_id": "wolf_den", "scale": 1.0},
				{"id": "hedgehog", "name": "Hedgehog", "image": "res://assets/animals/hedgehog.png", "target_id": "leaf_pile", "scale": 1.0},
				{"id": "woodpecker", "name": "Woodpecker", "image": "res://assets/animals/woodpecker.png", "target_id": "tree_trunk", "scale": 1.0}
			],
			"habitats": [
				{"id": "leaf_pile", "name": "Leaf Pile", "image": "res://assets/homes/leaf_pile.png", "scale": 1.0},
				{"id": "tree_trunk", "name": "Tree Trunk", "image": "res://assets/homes/tree_trunk.png", "scale": 1.0},
				{"id": "wolf_den", "name": "Wolf Den", "image": "res://assets/homes/wolf_den.png", "scale": 1.0}
			]
		},
		4: {
			"animals": [
				{"id": "rabbit", "name": "Rabbit", "image": "res://assets/animals/rabbit.png", "target_id": "burrow", "scale": 1.0},
				{"id": "beaver", "name": "Beaver", "image": "res://assets/animals/beaver.png", "target_id": "beaver_dam", "scale": 1.0},
				{"id": "butterfly", "name": "Butterfly", "image": "res://assets/animals/butterfly.png", "target_id": "flower_bush", "scale": 1.0}
			],
			"habitats": [
				{"id": "beaver_dam", "name": "Beaver Dam", "image": "res://assets/homes/beaver_dam.png", "scale": 1.0},
				{"id": "flower_bush", "name": "Flower Bush", "image": "res://assets/homes/flower_bush.png", "scale": 1.0},
				{"id": "burrow", "name": "Burrow", "image": "res://assets/homes/burrow.png", "scale": 1.0}
			]
		},
		5: {
			"animals": [
				{"id": "raccoon", "name": "Raccoon", "image": "res://assets/animals/raccoon.png", "target_id": "hollow_log", "scale": 1.0},
				{"id": "snake", "name": "Snake", "image": "res://assets/animals/snake.png", "target_id": "rock_crevice", "scale": 1.0},
				{"id": "badger", "name": "Badger", "image": "res://assets/animals/badger.png", "target_id": "sett", "scale": 1.0}
			],
			"habitats": [
				{"id": "rock_crevice", "name": "Rock Crevice", "image": "res://assets/homes/rock_crevice.png", "scale": 1.0},
				{"id": "sett", "name": "Sett", "image": "res://assets/homes/sett.png", "scale": 1.0},
				{"id": "hollow_log", "name": "Hollow Log", "image": "res://assets/homes/hollow_log.png", "scale": 1.0}
			]
		},
		6: {
			"animals": [
				{"id": "boar", "name": "Boar", "image": "res://assets/animals/boar.png", "target_id": "thicket", "scale": 1.1},
				{"id": "snail", "name": "Snail", "image": "res://assets/animals/snail.png", "target_id": "mushroom", "scale": 1.0},
				{"id": "ant", "name": "Ant", "image": "res://assets/animals/ant.png", "target_id": "anthill", "scale": 1.0}
			],
			"habitats": [
				{"id": "mushroom", "name": "Mushroom", "image": "res://assets/homes/mushroom.png", "scale": 1.0},
				{"id": "anthill", "name": "Anthill", "image": "res://assets/homes/anthill.png", "scale": 1.0},
				{"id": "thicket", "name": "Thicket", "image": "res://assets/homes/thicket.png", "scale": 1.0}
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
		},
		2: {
			"animals": [
				{"id": "octopus", "name": "Octopus", "image": "res://assets/animals/octopus.png", "target_id": "underwater_cave", "scale": 1.0},
				{"id": "seahorse", "name": "Seahorse", "image": "res://assets/animals/seahorse.png", "target_id": "seaweed", "scale": 1.0},
				{"id": "starfish", "name": "Starfish", "image": "res://assets/animals/starfish.png", "target_id": "tide_pool", "scale": 1.0}
			],
			"habitats": [
				{"id": "seaweed", "name": "Seaweed", "image": "res://assets/homes/seaweed.png", "scale": 1.0},
				{"id": "tide_pool", "name": "Tide Pool", "image": "res://assets/homes/tide_pool.png", "scale": 1.0},
				{"id": "underwater_cave", "name": "Underwater Cave", "image": "res://assets/homes/underwater_cave.png", "scale": 1.0}
			]
		},
		3: {
			"animals": [
				{"id": "dolphin", "name": "Dolphin", "image": "res://assets/animals/dolphin.png", "target_id": "lagoon", "scale": 1.1},
				{"id": "lobster", "name": "Lobster", "image": "res://assets/animals/lobster.png", "target_id": "rock_den", "scale": 1.0},
				{"id": "jellyfish", "name": "Jellyfish", "image": "res://assets/animals/jellyfish.png", "target_id": "deep_water", "scale": 1.0}
			],
			"habitats": [
				{"id": "rock_den", "name": "Rock Den", "image": "res://assets/homes/rock_den.png", "scale": 1.0},
				{"id": "deep_water", "name": "Deep Water", "image": "res://assets/homes/deep_water.png", "scale": 1.0},
				{"id": "lagoon", "name": "Lagoon", "image": "res://assets/homes/lagoon.png", "scale": 1.0}
			]
		},
		4: {
			"animals": [
				{"id": "shark", "name": "Shark", "image": "res://assets/animals/shark.png", "target_id": "shipwreck", "scale": 1.1},
				{"id": "clam", "name": "Clam", "image": "res://assets/animals/clam.png", "target_id": "sand_bed", "scale": 1.0},
				{"id": "pufferfish", "name": "Pufferfish", "image": "res://assets/animals/pufferfish.png", "target_id": "coral_reef", "scale": 1.0}
			],
			"habitats": [
				{"id": "sand_bed", "name": "Sand Bed", "image": "res://assets/homes/sand_bed.png", "scale": 1.0},
				{"id": "coral_reef", "name": "Coral Reef", "image": "res://assets/homes/coral_reef.png", "scale": 1.0},
				{"id": "shipwreck", "name": "Shipwreck", "image": "res://assets/homes/shipwreck.png", "scale": 1.0}
			]
		},
		5: {
			"animals": [
				{"id": "whale", "name": "Whale", "image": "res://assets/animals/whale.png", "target_id": "open_ocean", "scale": 1.2},
				{"id": "stingray", "name": "Stingray", "image": "res://assets/animals/stingray.png", "target_id": "sand_bed", "scale": 1.0},
				{"id": "eel", "name": "Eel", "image": "res://assets/animals/eel.png", "target_id": "rock_crevice", "scale": 1.0}
			],
			"habitats": [
				{"id": "sand_bed", "name": "Sand Bed", "image": "res://assets/homes/sand_bed.png", "scale": 1.0},
				{"id": "rock_crevice", "name": "Rock Crevice", "image": "res://assets/homes/rock_crevice.png", "scale": 1.0},
				{"id": "open_ocean", "name": "Open Ocean", "image": "res://assets/homes/open_ocean.png", "scale": 1.0}
			]
		},
		6: {
			"animals": [
				{"id": "walrus", "name": "Walrus", "image": "res://assets/animals/walrus.png", "target_id": "ice_floe", "scale": 1.1},
				{"id": "hermit_crab", "name": "Hermit Crab", "image": "res://assets/animals/hermit_crab.png", "target_id": "seashell_nest", "scale": 1.0},
				{"id": "swordfish", "name": "Swordfish", "image": "res://assets/animals/swordfish.png", "target_id": "deep_water", "scale": 1.1}
			],
			"habitats": [
				{"id": "seashell_nest", "name": "Seashell Nest", "image": "res://assets/homes/seashell_nest.png", "scale": 1.0},
				{"id": "deep_water", "name": "Deep Water", "image": "res://assets/homes/deep_water.png", "scale": 1.0},
				{"id": "ice_floe", "name": "Ice Floe", "image": "res://assets/homes/ice_floe.png", "scale": 1.0}
			]
		}
	}
}

func _ready() -> void:
	ilerlemeyi_yukle()
	_tum_gorselleri_onbellekle()

func _tum_gorselleri_onbellekle() -> void:
	for kat in kategoriler.values():
		for seviye in kat.values():
			for item in seviye.get("animals", []) + seviye.get("habitats", []):
				var yol: String = item["image"]
				if ResourceLoader.exists(yol) and not on_bellek_dokular.has(yol):
					on_bellek_dokular[yol] = load(yol)

func seviye_acik_mi(kategori: String, seviye: int) -> bool:
	var en_yuksek: int = acik_seviyeler.get(kategori, 1)
	return seviye <= en_yuksek

func seviye_tamamlandi(kategori: String, tamamlanan_seviye: int) -> void:
	var mevcut_en_yuksek: int = acik_seviyeler.get(kategori, 1)
	var sonraki_seviye: int = clampi(tamamlanan_seviye + 1, 1, 6)
	
	if sonraki_seviye > mevcut_en_yuksek:
		acik_seviyeler[kategori] = sonraki_seviye
		ilerlemeyi_kaydet()

func seviye_verisi_getir(kategori: String, seviye: int) -> Dictionary:
	var kat_verisi: Dictionary = kategoriler.get(kategori, kategoriler["Animals"])
	if kat_verisi.has(seviye):
		return kat_verisi[seviye]
	return kat_verisi[1]

func ilerlemeyi_kaydet() -> void:
	var config := ConfigFile.new()
	for kategori in acik_seviyeler.keys():
		config.set_value("Ilerleme", kategori, acik_seviyeler[kategori])
	config.save(KAYIT_YOLU)

func ilerlemeyi_yukle() -> void:
	var config := ConfigFile.new()
	if config.load(KAYIT_YOLU) == OK:
		for kategori in acik_seviyeler.keys():
			acik_seviyeler[kategori] = config.get_value("Ilerleme", kategori, 1)
