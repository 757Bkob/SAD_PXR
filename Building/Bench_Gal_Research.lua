UndefineClass('Bench_Gal_Research')
DefineClass.Bench_Gal_Research = {
	__parents = { "ResearchTerminalBase", "OwnedComponent", "RelaxationDeviceComponent" },
	__generated_by_class = "ModItemBuildingCompositeDef",


	object_class = "ResearchTerminalBase",
	unload_anim_hands = "standing_DropDown_Hands",
	load_anim_hands = "standing_PickUp_Hands",
	BuildMenuCategory = "sub_ResearchDesks",
	display_name = T(649123330055, --[[ModItemBuildingCompositeDef Bench_Gal_Research display_name]] "Galactican Archive Client"),
	description = T(531890067567, --[[ModItemBuildingCompositeDef Bench_Gal_Research description]] "Research non base game stuff!"),
	menu_display_name = T(465782149623, --[[ModItemBuildingCompositeDef Bench_Gal_Research menu_display_name]] "Special"),
	BuildMenuIcon = "UI/Icons/Build Menu/research_desk_wood",
	BuildMenuPos = 11,
	display_name_pl = T(126437736433, --[[ModItemBuildingCompositeDef Bench_Gal_Research display_name_pl]] "Download Galactican Schematics"),
	display_name_short = T(126692687423, --[[ModItemBuildingCompositeDef Bench_Gal_Research display_name_short]] "Gal Research"),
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
	linked_tree = "TT_Galactican",
	OwnedComponent = true,
	RelaxationDeviceComponent = true,
}

