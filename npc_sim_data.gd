class_name NpcSimData
extends RefCounted

const NAMES: Array[String] = ["Марк", "Оливер", "Томас", "Генри", "Артур", "Клара", "Эмма", "Нора", "Софи", "Лео"]
const TRAITS: Array[String] = ["Весельчак", "Ворчун", "Сплетник", "Мечтатель", "Трудяга", "Храбрец", "Романтик", "Одиночка", "Гурман", "Чистюля", "Параноик", "Лежебока"]
const JOBS: Array[String] = ["Лесоруб", "Кузнец", "Пекарь", "Охотник", "Стражник", "Травник", "Зодчий"]
const ASPIRATIONS: Array[String] = ["Великий мастер", "Душа компании", "Богач равнин", "Защитник деревни", "Искатель приключений"]
const ZODIACS: Array[String] = ["Овен", "Телец", "Близнецы", "Рак", "Лев", "Дева", "Весы", "Скорпион", "Стрелец", "Козерог"]
const FOODS: Array[String] = ["жареное мясо", "свежий хлеб", "лесные ягоды", "сырная похлёбка", "печёные яблоки"]

var npc_name: String = "Житель"
var job: String = "Лесоруб"
var zodiac: String = "Овен"
var aspiration: String = "Великий мастер"
var fav_food: String = "свежий хлеб"
var traits: Array[String] = ["Весельчак", "Трудяга", "Гурман"]
var gold: int = 25

var mood: String = "Спокоен 🙂"
var moodlet: String = "Свежий воздух (+1)"
var mood_color: Color = Color(0.85, 0.92, 1.0)

var hunger: float = 80.0
var energy: float = 85.0
var social: float = 65.0
var fun: float = 70.0
var comfort: float = 80.0
var hygiene: float = 85.0

var skills: Dictionary = {"craft": 1, "charisma": 1, "cooking": 1, "combat": 1}
var relations: Dictionary = {}
var current_goal: String = "wander"
var home_pos: Vector3 = Vector3.ZERO
var last_event: String = "Осматривает окрестности"
var current_thought: String = "Тихий день на равнине..."

func init_random(seed_val: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	npc_name = NAMES[rng.randi() % NAMES.size()]
	job = JOBS[rng.randi() % JOBS.size()]
	zodiac = ZODIACS[rng.randi() % ZODIACS.size()]
	aspiration = ASPIRATIONS[rng.randi() % ASPIRATIONS.size()]
	fav_food = FOODS[rng.randi() % FOODS.size()]
	gold = rng.randi_range(10, 85)

	var pool := TRAITS.duplicate()
	traits.clear()
	for _i in range(3):
		var pick: int = rng.randi() % pool.size()
		traits.append(pool[pick])
		pool.remove_at(pick)

	hunger = rng.randf_range(50.0, 95.0); energy = rng.randf_range(55.0, 95.0)
	social = rng.randf_range(40.0, 85.0); fun = rng.randf_range(45.0, 90.0)
	comfort = rng.randf_range(65.0, 95.0); hygiene = rng.randf_range(60.0, 95.0)
	for k in skills.keys():
		skills[k] = rng.randi_range(1, 4)
	_recalc_mood()

func has_trait(t_name: String) -> bool:
	return t_name in traits

func change_relation(target_name: String, delta_val: int) -> int:
	var cur: int = clampi(int(relations.get(target_name, 0)) + delta_val, -100, 100)
	relations[target_name] = cur
	return cur

func get_relation_label(target_name: String) -> String:
	var val: int = int(relations.get(target_name, 0))
	if val >= 60: return "Лучший друг (%+d)" % val
	if val >= 25: return "Друг (%+d)" % val
	if val <= -50: return "Враг (%d)" % val
	if val <= -20: return "Неприязнь (%d)" % val
	return "Знакомый (%+d)" % val

func step_needs(delta: float) -> void:
	var soc_rate: float = 0.4 if has_trait("Одиночка") else (1.5 if has_trait("Сплетник") else 0.85)
	var hyg_rate: float = 1.25 if has_trait("Чистюля") else (0.45 if has_trait("Неряха") else 0.7)
	var eng_rate: float = 0.65 if has_trait("Трудяга") else (1.2 if has_trait("Лежебока") else 0.9)
	hunger = maxf(0.0, hunger - 0.8 * delta)
	energy = maxf(0.0, energy - 0.6 * eng_rate * delta)
	social = maxf(0.0, social - soc_rate * delta)
	fun = maxf(0.0, fun - 0.75 * delta)
	hygiene = maxf(0.0, hygiene - 0.55 * hyg_rate * delta)
	_recalc_mood()

func decide_best_goal(has_partner: bool, has_tree: bool) -> String:
	if energy < 32.0 or (has_trait("Лежебока") and energy < 52.0):
		current_goal = "sleep"; current_thought = "Пора вздремнуть в тёплой постели..."
	elif hunger < 40.0 or (has_trait("Гурман") and hunger < 58.0):
		current_goal = "eat"; current_thought = "Мечтаю съесть %s!" % fav_food
	elif social < 45.0 and has_partner and not has_trait("Одиночка"):
		current_goal = "social"; current_thought = "Пойду поболтаю с соседом."
	elif has_tree and (has_trait("Трудяга") or job == "Лесоруб" or fun > 45.0):
		current_goal = "work"; current_thought = "Пора поработать (%s)." % job.to_lower()
	else:
		current_goal = "wander"; current_thought = "Думаю о цели: %s." % aspiration
	_recalc_mood()
	return current_goal

func complete_action(goal: String, partner: NpcSimData = null) -> void:
	match goal:
		"sleep":
			energy = minf(100.0, energy + 58.0); comfort = minf(100.0, comfort + 15.0)
			last_event = "Выспался дома"; current_thought = "Бодрость на высоте!"
		"eat":
			hunger = minf(100.0, hunger + 52.0); hygiene = minf(100.0, hygiene + 12.0)
			skills["cooking"] = mini(10, int(skills["cooking"]) + 1)
			last_event = "Приготовил %s" % fav_food; current_thought = "Обожаю %s!" % fav_food
		"work":
			skills["craft"] = mini(10, int(skills["craft"]) + 1)
			gold += randi_range(3, 9); hygiene = maxf(0.0, hygiene - 12.0)
			fun = minf(100.0, fun + (14.0 if has_trait("Трудяга") else 4.0))
			last_event = "Заработал золото (Ремесло %d)" % skills["craft"]
			current_thought = "В кошельке уже %d монет!" % gold
		"social":
			if partner != null: _interact_with(partner)
	_recalc_mood()

func _interact_with(other: NpcSimData) -> void:
	social = minf(100.0, social + 30.0); other.social = minf(100.0, other.social + 30.0)
	skills["charisma"] = mini(10, int(skills["charisma"]) + 1)
	if has_trait("Ворчун") or other.has_trait("Ворчун"):
		change_relation(other.npc_name, -8); other.change_relation(npc_name, -8)
		last_event = "Поспорил с %s" % other.npc_name; current_thought = "%s: Вечно ты всем недоволен!" % npc_name
	else:
		var bonus: int = 14 if (has_trait("Романтик") or has_trait("Весельчак")) else 9
		change_relation(other.npc_name, bonus); other.change_relation(npc_name, bonus)
		fun = minf(100.0, fun + 18.0)
		last_event = "Подружился с %s" % other.npc_name; current_thought = "%s: Отличная беседа, %s!" % [npc_name, other.npc_name]

func _recalc_mood() -> void:
	if current_goal == "sleep":
		mood = "Спит 💤"; moodlet = "Сладкие сны (+2)"; mood_color = Color(0.62, 0.78, 1.0)
	elif hunger < 25.0:
		mood = "Голоден 🍖"; moodlet = "Урчит в животе (-3)"; mood_color = Color(1.0, 0.55, 0.25)
	elif hygiene < 25.0 and has_trait("Чистюля"):
		mood = "Дискомфорт 🧼"; moodlet = "Нужно умыться (-2)"; mood_color = Color(0.85, 0.75, 0.45)
	elif has_trait("Параноик") and social < 40.0:
		mood = "Напряжён 👁"; moodlet = "Кругом заговор (-2)"; mood_color = Color(0.95, 0.45, 0.55)
	elif (hunger + energy + social + fun + hygiene) * 0.2 >= 74.0:
		mood = "Вдохновлён ✨"; moodlet = "Жизнь удалась (+3)"; mood_color = Color(0.35, 1.0, 0.55)
	else:
		mood = "Спокоен 🙂"; moodlet = "Приятный бриз (+1)"; mood_color = Color(0.90, 0.95, 1.0)
