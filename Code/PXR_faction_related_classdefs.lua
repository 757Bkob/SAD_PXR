---------------------- Diplo Center ----------------------

MapVar('PXRFactions',{})

DefineClass.DiplomacyCenter = {
	__parents = { "ComplexResStorage", "SyncObject", "UpdateObject", },
	declared_alliance = false,
	faction_rapport = false,
	event_bus = false,
	active_tech = false,
	active_tech_idx = false,
	update_interval = 5000,
}

function PlayerResearch:CreateDiplomacyCenter()
	self.diplomacy_center = PlaceObject("DiplomacyCenter", {player = self})
	self.diplomacy_center['faction_rapport'] = {}
	for _,f in ipairs(GetPXRFactions()) do
		local rapport_tracker = self.diplomacy_center['faction_rapport']
		rapport_tracker[f] = PlaceObject()
		local f_preset = Presets.PXRFactionPreset.Default[f]
		local new_faction = f_preset:CreateInstance()
		new_faction:on_spawn()
		self.diplomacy_center.faction_rapport[faction_id] = new_faction
        self.diplomacy_center[faction_id] = new_faction
		if _G['PXRFactions'] and not (_G['PXRFactions'][faction_id]) then
			PXRFactions[faction_id] = new_faction
		end
	end
end

---------------------- RapportFactor ----------------------

DefineClass.RapportFactor = {
	__parents = { "UnitReactionsPreset", "StatusEffect", "ModifiersPreset", },

	properties = {
		{ id = "FactionInclinations", name = "Factional Inclinations", editor = "set", default = set( ), items = function (self) return GetInclinations() end, },
		{ id = "StackInUI", name = "Stack in UI", help = "Display multiple effects with the same id on one row in the Infopanel", editor = "bool", default = true, },
		{ id = "DisplayName", name = "Display name", editor = "text", default = false, translate = true, },
		{ id = "DisplayNameShort", name = "Display name (short)", editor = "text", default = false, translate = true, },
		{ id = "Description", name = "Description", editor = "text", default = "", translate = true, },
		{ id = "ShowFloatingText", name = "Show floating text", editor = "bool", default = true, },
		{ id = "Rapport", name = "Rapport", help = "Applied continuously to the Rapport level.", editor = "number", default = 0, min = -100, max = 100, },
		{ id = "ShockRapport", name = "Shock Happiness", help = "Applied immediately on receiving the condition.", editor = "number", default = 0, min = -100, max = 100, },
		{ id = "Threshold", name = "Threshold", help = "Arbitrary number used by the logic.", editor = "number", default = 0, },
	},
	HasParameters = true,
	GlobalMap = "RapportFactors",
	PersistAsReference = false,
	EditorMenubarName = "Rapport Factors",
	EditorIcon = "CommonAssets/UI/Icons/emoji emoticons face happy smiley.png",
	EditorMenubar = "Editors.Factions",
	EditorCustomActions = {
	{
		FuncName = "TestAdd",
		Icon = "CommonAssets/UI/Ged/play",
		Name = "Add",
		Rollover = "Add to a random faction",
		Toolbar = "main",
	},
},
	source = "",
}

--owner is the diplomacy_center attached to the player
function RapportFactor:OnExpire(owner, ...)
	owner:RemoveRapportFactor(self, "expire")
end

function RapportFactor:RemoveFromOwner(owner, reason)
	owner:RemoveRapportFactor(self, reason)
end

function RapportFactor:OnStackLimitReached(owner)
	local effect = owner:FirstEffectByCounter(self:StackLimitCounter())
	if effect then
		assert(IsKindOf(effect, "RapportFactor"))
		owner:RemoveRapportFactor(effect, "StackLimit")
		return owner:AddStatusEffect(self)
	end
end

function RapportFactor:TestAdd()
	NetSyncEvent("Cheat", "CheatApplyRapport", self.id, Selection)
end

function RapportFactor:GetRolloverText()
	local rollover_texts = { self.Description }
	if #(self.Modifiers or "") > 0 then
		table.insert(rollover_texts, T(""))
		FormatModifiersListText(self.Modifiers, nil, rollover_texts) 
	end
	if self.expiration_time then
		table.insert(rollover_texts, T{976879128263, "<newline>Time remaining<right><time_icon><em><duration(time_left)></em>",
			time_left = self.expiration_time - GameTime() + const.HourDuration,
		})
	end
	return table.concat(rollover_texts, "<newline>")
end

function RapportFactor:GetDisplayNameFloating()
	return self.DisplayNameShort or self.DisplayName or self.name
end

----- RapportFactor mod items
DefineModItemPreset("RapportFactor", { EditorName = "Rapport factor", EditorSubmenu = "Gameplay" })

if config.Mods then
	function ModItemRapportFactor:TestModItem(ged)
		ModItemPreset.TestModItem(self, ged)
	end
end

---------------------- FACTIONS ----------------------

-- need to condense these mini-fetch functions to a single one across my mods....
function GetPXRFactions()
	local to_return = {}
	local entries = Presets.PXRFactionPreset.Default
	for i = 1, #entries do
		local thing = entries[i]
		if thing.id then
			table.insert_unique(to_return, thing.id)
		end
	end
	return to_return
end


function Get_nest_species_preset()
	local to_return = {}
	local entries = Presets.NestingSpeciesPreset.Default
	for i = 1, #entries do
		local thing = entries[i]
		if thing.id then
			table.insert_unique(to_return, thing.id)
		end
	end
	return to_return
end

-- Class below allows creation of X# of factions
DefineClass.PXRFaction = {
	__parents = { "ListPreset", },
	properties = {
		-- we pull from the nest_species combat grouping
		{ category = "Faction",	id = "nest_species", name = "Related Nest Species", editor = "choice", default = false, items = function() return Get_nest_species_preset() end, help = "What species group this nesting species this belongs too", },
		{ category = "Faction",	id = "linked_inclination",	name = "Desired by Inclinations", editor = "set", default = set( ), items = function (self) return GetInclinations() end, help = "Colonists with this inclination will start with a small loyalty bonus towards this faction, and gain loyalty faster.", },
		{ category = "Faction",	id = "display_name", name = "Faction Name", editor = "text", default = '', translate = true },
		{ category = "Reactions", id = "attack_storybit_controller", name = "Story bit controller when enemy", editor = "choice", default = false, help = function(obj, prop_meta) return ListChances(obj[prop_meta.id], "Weight") end, base_class = "ExpeditionStoryBitWeight", inclusive = true, },
		{ category = "Reactions", id = "neutral_storybit_controller", name = "Story bit controller when enemy", editor = "choice", default = false, help = function(obj, prop_meta) return ListChances(obj[prop_meta.id], "Weight") end, base_class = "ExpeditionStoryBitWeight", inclusive = true, },
		{ category = "Reactions", id = "allied_storybit_controller", name = "Story bit controller when allied", editor = "choice", default = false, help = function(obj, prop_meta) return ListChances(obj[prop_meta.id], "Weight") end, base_class = "ExpeditionStoryBitWeight", inclusive = true, },
		{ category = "Relations",	id = "enemy_factions", name = "Enemy factions", editor = "set", default = set( ), items = function (self) return GetPXRFactions() end,},
		{ category = "Relations", id = "starting_rapport", name = "Starting Rapport", editor = "number", modifiable = true, default = 50, min = 0, max = 100 },
		{ category = "Relations", id = "AllyThreshold", name = "Rapport to start alliance", editor = "number", modifiable = true, default = 80, min = 0, max = 100 },
		{ category = "Relations", id = "NAPThreshold", name = "Rapport to start nonaggression", editor = "number", modifiable = true, default = 30, min = 0, max = 100 },
		-- Rapport between 0 -> 30 == Enemies w/ player; Rapport between 30 -> 80 == NAP w/ player; Rapport 80 -> 100 == Alliance
	},
	rapport = -1,
	player_state = 'unknown',
	combat_group = false
}

DefineModItemPreset("PXRFaction", { EditorName = "PXR Faction", EditorSubmenu = "Gameplay" })

function PXRFaction:get_combat_group()
	return ''
end

function PXRFaction:on_spawn()
	self.rapport = self.starting_rapport
	if self.rapport >= self.AllyThreshold then
		self.player_state = 'allied'
	elseif self.rapport >= self.NAPThreshold then
		self.player_state = 'nap'
	else
		self.player_state = 'hostile'
	end
	self.combat_group = self:get_combat_group()
end

function Is_faction_inclined(f,inc)
	local factions = Presets.PXRFactionPreset.Default
	local inclin = Presets.LoyaltyInclinationDef
	if factions[f] and inclin[inc] and table.find(factions[f]['linked_inclination'],inc) then return true end
	return false
end


function CheckIfInitFactions()
	for _, player in ipairs(Players) do
		if not player.diplomacy_center then	player:CreateDiplomacyCenter() end
	end
end

---------------------- Meta ----------------------

OnMsg.GameLoaded = CheckIfInitFactions
OnMsg.NewMapLoaded = CheckIfInitFactions