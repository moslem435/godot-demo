extends Control

const SIDE_ICONS_LEFT := [
	{"id": "newbie",   "label": "新手目标"},
	{"id": "task",     "label": "任务"},
	{"id": "bag",      "label": "背包"},
	{"id": "mail",     "label": "邮件"},
	{"id": "announce", "label": "通讯录"},
]

const SIDE_ICONS_RIGHT := [
	{"id": "gacha",   "label": "抽卡"},
	{"id": "recharge","label": "储值"},
	{"id": "welfare", "label": "福利"},
	{"id": "shop",    "label": "商店"},
]

const BOTTOM_TABS := [
	{"id": "main",    "label": "主介面"},
	{"id": "heroes",  "label": "武将"},
	{"id": "advent",  "label": "冒险"},
	{"id": "house",   "label": "宅邸"},
	{"id": "guild",   "label": "同盟"},
]

@onready var gold_label: Label   = %GoldLabel
@onready var diamond_label: Label = %DiamondLabel
@onready var silver_label: Label = %SilverLabel
@onready var name_label: Label   = %NameLabel
@onready var level_label: Label  = %LevelLabel
@onready var content_title: Label = %ContentTitle
@onready var content_desc: Label  = %ContentDesc
@onready var tab_bar: HBoxContainer = %TabBar

func _ready() -> void:
	GameState.currency_changed.connect(_on_currency_changed)
	GameState.tab_changed.connect(_on_tab_changed)
	_build_side_icons(%LeftIcons,  SIDE_ICONS_LEFT)
	_build_side_icons(%RightIcons, SIDE_ICONS_RIGHT)
	_build_bottom_tabs()
	_refresh_top_bar()
	_on_tab_changed(GameState.current_tab)

func _refresh_top_bar() -> void:
	gold_label.text    = GameState.format_number(GameState.get_currency("gold"))
	diamond_label.text = str(GameState.get_currency("diamond"))
	silver_label.text  = str(GameState.get_currency("silver"))
	name_label.text    = GameState.player_name
	level_label.text   = "Lv.%d" % GameState.player_level

func _on_currency_changed(_name: String, _value: int) -> void:
	_refresh_top_bar()

func _build_side_icons(parent: VBoxContainer, defs: Array) -> void:
	for d in defs:
		var btn := Button.new()
		btn.text = d.label
		btn.custom_minimum_size = Vector2(72, 56)
		btn.pressed.connect(_on_side_icon.bind(d.id, d.label))
		parent.add_child(btn)

func _build_bottom_tabs() -> void:
	for d in BOTTOM_TABS:
		var btn := Button.new()
		btn.text = d.label
		btn.toggle_mode = true
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 64)
		btn.pressed.connect(GameState.switch_tab.bind(d.id))
		btn.set_meta("tab_id", d.id)
		tab_bar.add_child(btn)

func _on_side_icon(id: String, label: String) -> void:
	content_title.text = label
	content_desc.text  = "[%s] 功能占位 — 点了之后将打开 %s 面板。" % [id, label]
	if id == "gacha":
		GameState.add_currency("diamond", -300)
	elif id == "welfare":
		GameState.add_currency("gold", 5000)

func _on_tab_changed(tab: String) -> void:
	for c in tab_bar.get_children():
		if c is Button:
			c.button_pressed = c.get_meta("tab_id") == tab
	match tab:
		"main":
			content_title.text = "主介面"
			content_desc.text  = "当期主推角色立绘 — 因果轮迴，與宿命的少女相會。"
		"heroes":
			content_title.text = "武将"
			content_desc.text  = "队伍编队、武将培养、装备强化。"
		"advent":
			content_title.text = "冒险"
			content_desc.text  = "章节关卡 / 推图 / Boss 挑战。"
		"house":
			content_title.text = "宅邸"
			content_desc.text  = "好感度、宅邸装扮、互动剧情。"
		"guild":
			content_title.text = "同盟"
			content_desc.text  = "公会战、捐献、同盟商店。"

func _on_battle_pressed() -> void:
	content_title.text = "征战"
	content_desc.text  = "进入主线战斗 …（这里之后接战斗场景）"

func _on_arena_pressed() -> void:
	content_title.text = "竞技"
	content_desc.text  = "PvP 排行榜 …（这里之后接竞技场场景）"
