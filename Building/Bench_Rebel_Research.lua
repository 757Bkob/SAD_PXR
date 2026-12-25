UndefineClass('Bench_Rebel_Research')
DefineClass.Bench_Rebel_Research = {
	__parents = { "ResearchTerminalBase", "OwnedComponent", "RelaxationDeviceComponent" },
	__generated_by_class = "ModItemBuildingCompositeDef",


	object_class = "ResearchTerminalBase",
	unload_anim_hands = "standing_DropDown_Hands",
	load_anim_hands = "standing_PickUp_Hands",
	BuildMenuCategory = "sub_ResearchDesks",
	display_name = T(996556935825, --[[ModItemBuildingCompositeDef Bench_Rebel_Research display_name]] "Illicit Peer-to-Peer Node"),
	description = T(860898992768, --[[ModItemBuildingCompositeDef Bench_Rebel_Research description]] "Connect to other off-grid terminals to swap illegal knowledge"),
	menu_display_name = T(908676382006, --[[ModItemBuildingCompositeDef Bench_Rebel_Research menu_display_name]] "Special"),
	BuildMenuIcon = "UI/Icons/Build Menu/research_desk_wood",
	BuildMenuPos = 11,
	display_name_pl = T(948402367606, --[[ModItemBuildingCompositeDef Bench_Rebel_Research display_name_pl]] "Illicit Peer-to-Peer Nodes"),
	display_name_short = T(377720226716, --[[ModItemBuildingCompositeDef Bench_Rebel_Research display_name_short]] "Illegal Research"),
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
	linked_tree = "TT_Rebel",
	OwnedComponent = true,
	RelaxationDeviceComponent = true,
}

