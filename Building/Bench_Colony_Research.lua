UndefineClass('Bench_Colony_Research')
DefineClass.Bench_Colony_Research = {
	__parents = { "ResearchTerminalBase", "OwnedComponent", "RelaxationDeviceComponent" },
	__generated_by_class = "ModItemBuildingCompositeDef",


	object_class = "ResearchTerminalBase",
	unload_anim_hands = "standing_DropDown_Hands",
	load_anim_hands = "standing_PickUp_Hands",
	BuildMenuCategory = "sub_ResearchDesks",
	display_name = T(480145773559, --[[ModItemBuildingCompositeDef Bench_Colony_Research display_name]] "Advanced Research Bench"),
	description = T(739297521561, --[[ModItemBuildingCompositeDef Bench_Colony_Research description]] "Research how to stop surviving and start thriving on this planet"),
	menu_display_name = T(527128743603, --[[ModItemBuildingCompositeDef Bench_Colony_Research menu_display_name]] "Special"),
	BuildMenuIcon = "UI/Icons/Build Menu/research_desk_wood",
	BuildMenuPos = 11,
	display_name_pl = T(408963945917, --[[ModItemBuildingCompositeDef Bench_Colony_Research display_name_pl]] "Adv Research Benches"),
	display_name_short = T(862408432847, --[[ModItemBuildingCompositeDef Bench_Colony_Research display_name_short]] "Adv Bench"),
	entity = "ResearchDesk",
	labels = {
		"BerserkTargets",
	},
	update_interval = 5000,
	construction_cost = PlaceObj('ConstructionCost', {
		Wood = 10000,
	}),
	construction_points = 15000,
	Health = 120000,
	MaxHealth = 120000,
	upgrade_label = "ResearchDesk",
	lock_block_box = box(-600, -1800, 0, 600, 600, 1050),
	SkirtSize = 83,
	EntityHeight = 1309,
	attack_attraction = 5,
	prefer_in_buildmenu = true,
	enable_overlay_on_placement = {
		RoomsOverlay = true,
	},
	linked_tree = "TT_Colony",
	OwnedComponent = true,
	RelaxationDeviceComponent = true,
}

