AppendClass.LockablePreset = {
	properties = {
		{ category = "Lock", id = "CustomLockedText", name = "Custom Locked Text", editor = "text", default = false, help = "Text to show if locked conditions are not met. This will override other locked text.", translate = true}
	}
}

--Maybe to-do, edit this to respect teh customlockedtext, otherwise the added field is only respected in recipes
function GetPresetLockStateAndText(preset, player)
	if not IsKindOf(preset, "Preset") then return "enabled" end
	player = player or UIPlayer
	local class, group, preset_id = preset.class, preset.group, preset.id
	class = g_Classes[class]
	class = class.PresetClass or class.class
	local class_entries = player.lock_states[class]
	if not class_entries then return "enabled" end
	local group_entries = class_entries[group]
	if not group_entries then return "enabled" end
	local state = group_entries[preset_id] or "enabled"
	if state ~= "locked" then return state end
	local locked_text = player.lock_texts[class]
	locked_text = locked_text and locked_text[group]
	locked_text = locked_text and locked_text[preset_id]
	locked_text = locked_text and locked_text[preset_id]
	return state, locked_text
end


function Recipe:GetIPLockedText()
	local player = UIPlayer
	local state, locked_text = GetPresetLockStateAndText(self, player)
	if state == "locked" and self.CustomLockedText then
		return self.CustomLockedText
	elseif state == "locked" and (locked_text or "") ~= "" then
		return  T{582451272339, "\n\n<text>", text = locked_text}
	elseif state == "locked" and self.ApplyResRequirements then
		local unlocked_resources = player.unlocked_resources
		local Resources = Resources
		local unlock_texts
		for _, res_amount in ipairs(self.InputResources) do
			local res = res_amount.resource
			local res_def = Resources[res]
			if res_def and not unlocked_resources[res] then
				unlock_texts = table.create_add(unlock_texts, GetResDefUnlockText(res_def))
			end
		end
		if next(unlock_texts) then
			return T(284504135876, "<negative>To unlock this recipe:</negative>") .. TList(unlock_texts, "")
		end
	end
	return ""
end

function ProductionDeviceComponent:GetRecipeUnitAvailability(recipe, concrete_unit)
	recipe = recipe or self.selected_recipe
	if not recipe then return end
	-- get only workers from the device's area, there is only one area
	local workers = self:GetDeviceAreaWorkers()
	local recipe_id = recipe.id
	local def = Recipes[recipe_id]
	assert(def)
	if not def then return end
	local valid_unit = false
	local any_workers = next(workers)
	local no_skilled_worker = any_workers
	local no_assigned_worker = any_workers
	local manual_work = def.ManualWork
	local activity = ActivityTypes[def.Activity]
	local min_skill_level = def.MinSkillLevel
	local eval_worker = function(worker)
		local activity_priority = worker:GetActivityPriority(activity)
		if activity_priority then
			no_assigned_worker = false
		end
		local is_skilled
		if not manual_work or (worker:GetActivitySkillLevel(activity) >= min_skill_level) then
			if def.Prerequisites then
				is_skilled = true
				if worker.Age == 55 then print("Checking conditions for recipe against: ") end
				if worker.Age == 55 then print(worker.class) end
				if worker.Age == 55 then print(def.Prerequisites) end
				local needed = #def.Prerequisites
				for _, cond in ipairs(def.Prerequisites) do
					if worker.Age == 55 then print("Evaluating: ") end
					if worker.Age == 55 then print(cond) end
					local result = cond:Evaluate(def, worker)
					if worker.Age == 55 then print("result!") end
					if worker.Age == 55 then print(result) end
					if not result then
						is_skilled = false
					else
						needed = needed - 1
					end
				end
				if needed <= 0 then
					is_skilled = true
					no_skilled_worker = false
				end
			else
				no_skilled_worker = false
				is_skilled = true
			end
		end
		if activity_priority and is_skilled then
			valid_unit = true
		end
	end
	if concrete_unit then
		eval_worker(concrete_unit)
	else
		for _, worker in ipairs(workers) do
			eval_worker(worker)
		end
	end
	if no_skilled_worker then
		return concrete_unit and T(730295019206, "Insufficient skill level") or T{248433609034, "No one has <skill> <level>", skill = Skills[activity.Skill].DisplayName, level = min_skill_level}
	elseif no_assigned_worker then
		-- This is not a valid error for direct orders
		return not concrete_unit and T{120980171700, "No one assigned to <activity>", activity = activity.DisplayName}
	elseif not valid_unit then
		return T(519189458821, "No suitable worker")
	end
end


function ProductionActivityObject:CanUnitPerformActivity(unit, skill_level)
	local building = self.building
	assert(building)
	if not building or not building:CanUnitProduce(unit) then
		return false
	end
	local recipe_def = self.recipe_id and Recipes[self.recipe_id] or self.recipe_def
	assert(recipe_def)
	if not recipe_def then
		return false
	end
	if unit.command_center ~= building:GetChosenWorkArea() then
		return false
	end
	return self:CanUnitBringRequiredResources(unit, building, recipe_def)
end


function check_if_species_nearby(object,evo_chain,list_o_species)
	if evo_chain and Presets.UnitClassChain.Default[evo_chain] then
		local chain = Presets.UnitClassChain.Default[evo_chain]
		for _,unit in ipairs(chain.units) do
			local def = g_Classes[unit]
			if not def then return end
			local nearby = MapGetFirst(true,object,30*guim,unit)
			if nearby then return true end
		end

	elseif list_species then
		for _,unit in ipairs(list_o_species) do
			local def = g_Classes[unit]
			if not def then return end
			local nearby = MapGetFirst(true,object,30*guim,unit)
			if nearby then return true end
		end
	else return false
	end
end
