-- Run from the repository root with Lua or Fengari. Engine functions are mocked.
local modules = {}
function Core_RegisterModule(name) modules[name] = true end
function Core_UnregisterModule(name) modules[name] = false end
function AGS_Print() end
function AGS_Log() end
function Util_PrintObject() end
function import() end

local function equal(actual, expected, description)
	assert(actual == expected, description .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

dofile("assets/scar/ags_global_settings.scar")

local choices = {}
for index, value in ipairs({1, 2, 3, 5, 10, 20, 50, 100}) do
	choices["multiplier_" .. value] = index - 1
	equal(AGS_GlobalSettings_GetResourceMultiplier({enum_items = choices, enum_value = index - 1}), value, "multiplier option")
end
equal(AGS_GlobalSettings_GetResourceMultiplier(nil), 1, "missing multiplier")
equal(AGS_GlobalSettings_GetResourceMultiplier({enum_items = choices, enum_value = 99}), 1, "unknown multiplier")
AGS_GlobalSettings_SetupSettings({
	section_outer_game_settings = {
		option_game_setting_starting_resources_multiplier = {enum_items = choices, enum_value = 1},
		option_game_setting_resource_gathering_multiplier = {enum_items = choices, enum_value = 5},
		option_game_setting_resource_deposit_multiplier = {enum_items = choices, enum_value = 7},
	},
})
equal(AGS_GLOBAL_SETTINGS.StartingResourcesMultiplier, 2, "starting lobby option")
equal(AGS_GLOBAL_SETTINGS.ResourceGatheringMultiplier, 20, "gathering lobby option")
equal(AGS_GLOBAL_SETTINGS.ResourceDepositMultiplier, 100, "deposit lobby option")

local treatyItems = {treaty_0 = 0, treaty_3 = 1, treaty_60 = 2, treaty_90 = 3, treaty_120 = 4}
for minutes, value in pairs({[0] = 0, [3] = 1, [60] = 2, [90] = 3, [120] = 4}) do
	local option = {enum_items = treatyItems, enum_value = value}
	AGS_GlobalSettings_SetTreaty(option)
	AGS_GlobalSettings_SetTreatyTimer(option)
	equal(AGS_GLOBAL_SETTINGS.Treaty, minutes > 0, "treaty enabled")
	equal(AGS_GLOBAL_SETTINGS.TreatySettings.Timer, minutes, "treaty duration")
end

PLAYERS = {{id = 1}, {id = 2}}
RT_Food, RT_Wood, RT_Gold, RT_Stone = 1, 2, 3, 4
local banks = {{0, 50, 0, 10}, {0, 200, 0, 0}}
function Player_GetResource(player, resource) return banks[player][resource] end
function Player_SetResource(player, resource, value) banks[player][resource] = value end

dofile("assets/scar/gameplay/ags_starting_resources.scar")
AGS_GLOBAL_SETTINGS.StartingResources = AGS_GS_RESOURCES_NORMAL
AGS_GLOBAL_SETTINGS.StartingResourcesMultiplier = 1
AGS_StartingResources_UpdateModuleSettings()
equal(modules.AGS_StartingResources, false, "normal 1x disables the module")
AGS_GLOBAL_SETTINGS.StartingResourcesMultiplier = 3
AGS_StartingResources_PrepareStart()
equal(banks[1][RT_Wood], 150, "first civilisation's wood")
equal(banks[1][RT_Stone], 30, "first civilisation's stone")
equal(banks[2][RT_Wood], 600, "second civilisation's wood")
AGS_GLOBAL_SETTINGS.StartingResources = AGS_GS_RESOURCES_HIGH
AGS_GLOBAL_SETTINGS.StartingResourcesMultiplier = 2
AGS_StartingResources_PrepareStart()
equal(banks[1][RT_Food], 20000, "high preset food")
equal(banks[2][RT_Gold], 10000, "high preset gold")
AGS_GLOBAL_SETTINGS.StartingResources = AGS_GS_RESOURCES_NONE
AGS_StartingResources_PrepareStart()
equal(banks[1][RT_Food], 0, "None preset food")
equal(banks[2][RT_Stone], 0, "None preset stone")

local gatheredRates
function BP_GetEntityBlueprintsWithType() return {{PropertyBagGroupID = 123}} end
function Modifier_Create(_, name, _, _, value) return {name = name, value = value} end
function Modifier_ApplyToPlayer(modifier, player)
	assert(gatheredRates[player][modifier.name] == nil, "modifier applied twice")
	gatheredRates[player][modifier.name] = modifier.value
end
dofile("assets/scar/gameplay/ags_game_rates.scar")

local function testRates(legacy, gathering, harvest, production)
	AGS_GLOBAL_SETTINGS.GameRates = legacy
	AGS_GLOBAL_SETTINGS.ResourceGatheringMultiplier = gathering
	AGS_GAME_RATES_MODIFIERS = {}
	gatheredRates = {{}, {}}
	AGS_GameRates_PresetFinalize()
	for _, rates in ipairs(gatheredRates) do
		for _, resource in ipairs({"food", "wood", "gold", "stone"}) do
			equal(rates["resource_entity_harvest_rate_" .. resource], harvest, resource .. " harvest")
		end
		equal(rates.production_speed_modifier, production, "production")
		equal(rates.construction_rate, production, "construction")
		equal(rates.repair_rate_modifier, production, "repair")
		equal(rates.resource_carry_capacity_food, nil, "carry capacity")
		equal(rates.trade_route_resource_generation_modifier, nil, "trade")
	end
end
testRates(1, 1, nil, nil)
testRates(1.5, 1, 1.5, 1.5)
testRates(1, 5, 5, nil)
testRates(1.5, 5, 5, 1.5)

local events = {}
local world = {}
local writeCount = 0
-- Retail 17.1.12465 lists GE_ResourceEnabled in scardocs but does not export it to this mode.
GE_EntitySpawn, GE_EntityKilled = 1, 3
function Rule_Exists(callback) return events[callback] ~= nil end
function Rule_AddGlobalEvent(callback, event)
	assert(type(event) == "number", "missing event constant")
	assert(events[callback] == nil, "event registered twice")
	events[callback] = event
end
function Rule_RemoveGlobalEvent(callback) events[callback] = nil end
function EGroup_Create(name) return name end
function EGroup_ForEach(_, callback)
	for index, entity in ipairs(world) do callback(nil, index, entity) end
end
function World_GetAllEntities() end
function EGroup_Destroy() end
function Entity_IsOfType(entity, kind) return entity.types[kind] == true end
function Entity_GetID(entity) return entity.id end
function Entity_GetRemainingResourceDepositAmount(entity) return entity.amount end
function Entity_SetRemainingResourceDepositAmount(entity, value)
	writeCount = writeCount + 1
	entity.amount = value
	AGS_ResourceDeposits_OnSpawn({entity = entity})
end

local gold = {id = 1, types = {resource = true}, amount = 4000}
local ovoo = {id = 2, types = {resource = true, ovoo = true}, amount = 900}
local deer = {id = 3, types = {animal_gatherable = true}, amount = 0}
local pickup = {id = 4, types = {resource = true, resource_pickup = true}, amount = 50}
world = {gold, ovoo, deer, pickup}
dofile("assets/scar/gameplay/ags_resource_deposits.scar")
AGS_GLOBAL_SETTINGS.ResourceDepositMultiplier = 1
AGS_ResourceDeposits_UpdateModuleSettings()
equal(modules.AGS_ResourceDeposits, false, "1x disables deposits")
AGS_GLOBAL_SETTINGS.ResourceDepositMultiplier = 10
AGS_ResourceDeposits_OnPlay()
equal(gold.amount, 40000, "gold deposit")
equal(ovoo.amount, 900, "Ovoo building")
equal(pickup.amount, 50, "pickup")
equal(writeCount, 1, "setter reentry")
deer.amount = 350
AGS_ResourceDeposits_OnAnimalKilled({victim = deer})
equal(deer.amount, 3500, "animal becomes harvestable")
gold.amount = 39500
AGS_ResourceDeposits_OnGameRestore()
AGS_ResourceDeposits_OnSpawn({entity = gold})
equal(gold.amount, 39500, "restored and respawned deposit")
local sheep = {id = 5, types = {animal_gatherable = true}, amount = 250}
AGS_ResourceDeposits_OnSpawn({entity = sheep})
AGS_ResourceDeposits_OnSpawn({entity = sheep})
equal(sheep.amount, 2500, "new sheep")
equal(writeCount, 3, "only eligible new deposits were changed")
AGS_ResourceDeposits_OnGameOver()
equal(next(events), nil, "registered events removed")
AGS_RESOURCE_DEPOSITS_SCALED = nil
AGS_ResourceDeposits_OnGameRestore()
AGS_ResourceDeposits_OnSpawn({entity = gold})
equal(next(events), nil, "missing restore history leaves event processing disabled")
equal(gold.amount, 39500, "missing restore history leaves saved deposits alone")

dofile("assets/scar/helpers/ags_blueprints.scar")
function BP_GetEntityBlueprint(name) return name end
function BP_GetSquadBlueprint(name) return name end
function Cardinal_TypeToBlueprint_Init() end
function Cardinal_TypeToBlueprint_GetCivData(civ) return civ == "test_discovered_race" end
function Cardinal_ConvertTypeToEntityBlueprint(kind, civ) return civ .. "/" .. kind end
function Cardinal_ConvertTypeToSquadBlueprint(kinds, civ) return civ .. "/" .. table.concat(kinds, "/") end
equal(AGS_GetCivilizationUnit("abbasid", AGS_BP_VILLAGER), "unit_villager_1_abb", "legacy villager")
equal(AGS_GetCivilizationUnit("test_discovered_race", AGS_BP_VILLAGER), "test_discovered_race/villager/scar_age1", "dynamic villager")
equal(AGS_GetCivilizationEntity("test_discovered_race", AGS_BP_TC), "test_discovered_race/town_center_non_capital", "dynamic secondary TC")
equal(AGS_GetCivilizationEntity("unknown", AGS_BP_TC), nil, "unknown race")

local villages = {11, 12, 13, 14, 15}
local deployed
PLAYERS = {{id = 1, raceName = "jin_dynasty"}}
function Player_GetSquadsFromType() return villages end
function SGroup_CountSpawned(group) return #group end
function SGroup_GetSpawnedSquadAt(group, index) return group[index] end
function Squad_GetBlueprint() return "existing map villager" end
function Player_GetEntitiesFromType() return nil end
function World_Pos(x, y, z) return {x = x, y = y, z = z} end
function Player_GetStartingPosition() return World_Pos(100, 0, 100) end
function AGS_SpawnSquad(_, _, blueprint, _, _, count) deployed = {blueprint, count} end
function Squad_Destroy(squad)
	for index, existing in ipairs(villages) do
		if existing == squad then
			table.remove(villages, index)
			return
		end
	end
	error("Attempted to destroy an unknown villager")
end
dofile("assets/scar/helpers/ags_starts.scar")
local villagerChoices = {starting_villagers_default = 21, starting_villagers_2 = 2, starting_villagers_6 = 6}
AGS_GlobalSettings_SetStartingVillagers({enum_items = villagerChoices, enum_value = 21})
AGS_Starts_AdjustPrefabVillagers()
equal(#villages, 5, "default preserves civilisation's prefab villagers")
equal(deployed, nil, "default never spawns villagers")
AGS_GlobalSettings_SetStartingVillagers({enum_items = villagerChoices, enum_value = 6})
AGS_Starts_AdjustPrefabVillagers()
equal(deployed[1], "existing map villager", "adds the same villager type as the prefab")
equal(deployed[2], 1, "explicit six adds one villager")
AGS_GlobalSettings_SetStartingVillagers({enum_items = villagerChoices, enum_value = 2})
AGS_Starts_AdjustPrefabVillagers()
equal(table.concat(villages, ","), "14,15", "removal handles shifting squad indices")

local popup
function Loc_FormatText(title, value) return value and title .. " " .. value or title end
function Obj_SetState(id, state) popup = {id, state} end
function Obj_CreatePopup(id, title, template)
	equal(id, popup[1], "popup objective")
	popup[3], popup[4] = title, template
end
dofile("assets/scar/coreconditions/ags_conditions_objectives.scar")
AGS_Objectives_Present(37, 2, "Treaty expired")
equal(popup[2], 2, "objective completion state")
equal(popup[3], "Treaty expired", "formatted popup")
equal(popup[4], "", "third popup argument retains default template")

dofile("assets/scar/conditions/ags_treaty.scar")
local steps = {}
local function step(value) table.insert(steps, value) end
function AGS_Treaty_EnableFighting() step("restore") end
function AGS_Treaty_CompleteObjective() step("popup") end
function AGS_Treaty_RemoveObjective() step("remove") end
function Core_CallDelegateFunctions() step("notify") end
AGS_GLOBAL_SETTINGS.TreatySettings.ChangeRelations = true
AGS_Treaty_StartWar()
equal(table.concat(steps, ","), "restore,notify,popup,remove", "treaty restores relationships before presentation")

dofile("assets/scar/gameplay/ags_wonder_scale_cost.scar")
AGS_GLOBAL_SETTINGS.WonderSettings.ScaleCost = 0
equal(AGS_WonderScaleCost_CalculateCost({food = 6000, wood = 6000, gold = 6000, stone = 6000}, 2), -0.5, "standard wonder")
equal(AGS_WonderScaleCost_CalculateCost({food = 8000, wood = 8000, gold = 8000, stone = 0}, 2), -0.5, "three-resource wonder")
equal(AGS_WonderScaleCost_CalculateCost({food = 0, wood = 0, gold = 0, stone = 0}, 2), 0, "free wonder")

print("Gameplay checks passed (mocked SCAR engine).")
