UndefineClass('husbandry_bench')
DefineClass.husbandry_bench = {
	__parents = { "Building", "OwnedComponent", "ProductionDeviceComponent" },
	__generated_by_class = "ModItemBuildingCompositeDef",


	object_class = "Building",
	unload_anim_hands = "standing_DropDown_Hands",
	load_anim_hands = "standing_PickUp_Hands",
	BuildMenuCategory = "sub_StoragePX_Crafting",
	display_name = T(823527238354, --[[ModItemBuildingCompositeDef husbandry_bench display_name]] "Husbandry Station"),
	description = T(943648123826, --[[ModItemBuildingCompositeDef husbandry_bench description]] "Used to create support tools for our animals, or interact with our herd(s)"),
	menu_display_name = T(233779472204, --[[ModItemBuildingCompositeDef husbandry_bench menu_display_name]] "Husbandry"),
	BuildMenuIcon = "UI/Icons/Build Menu/workbench_wood",
	BuildMenuPos = 10,
	display_name_pl = T(995896479092, --[[ModItemBuildingCompositeDef husbandry_bench display_name_pl]] "Husbandry Stations"),
	display_name_short = T(887820061488, --[[ModItemBuildingCompositeDef husbandry_bench display_name_short]] "Husbandry"),
	entity = "HusbandryBench",
	labels = {
		"BerserkTargets",
	},
	update_interval = 5000,
	construction_cost = PlaceObj('ConstructionCost', {
		Wood = 30000,
	}),
	construction_points = 20000,
	Health = 120000,
	MaxHealth = 120000,
	can_be_placed_on_floor = false,
	lock_block_box = box(-600, -1800, 0, 600, 300, 1050),
	SkirtSize = 56,
	EntityHeight = 1220,
	MinConstructionSkill = 2,
	attack_attraction = 5,
	prefer_in_buildmenu = true,
	enable_overlay_on_placement = {
		RoomsOverlay = true,
	},
	OwnedComponent = true,
	ProductionDeviceComponent = true,
	interfaces = {
		"Husbandry_interface",
	},
	ProductionDeviceSkipsStateChange = true,
}

