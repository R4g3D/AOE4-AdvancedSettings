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
function Entity_IsValid(id) return id ~= -1 end
function Entity_GetBlueprint(entity) return entity.blueprint end
function BP_GetName(blueprint) return blueprint end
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
local fishpond = {id = 6, types = {resource = true, fishpond = true}, amount = 350}
local tributary = {id = 7, types = {resource = true}, blueprint = "resource_tributary_fish_jin", amount = 400}
local farmstead = {id = 8, types = {resource = true, farm = true}, amount = 200}
local meteorite = {id = 9, types = {resource = true}, blueprint = "resource_meteorite_skirmish", amount = 600}
local invalid = {id = -1, types = {resource = true}, amount = 600}
world = {gold, ovoo, deer, pickup, fishpond, tributary, farmstead, meteorite, invalid}
dofile("assets/scar/gameplay/ags_resource_deposits.scar")
AGS_GLOBAL_SETTINGS.ResourceDepositMultiplier = 1
AGS_ResourceDeposits_UpdateModuleSettings()
equal(modules.AGS_ResourceDeposits, false, "1x disables deposits")
AGS_GLOBAL_SETTINGS.ResourceDepositMultiplier = 10
AGS_ResourceDeposits_OnPlay()
equal(gold.amount, 40000, "gold deposit")
equal(ovoo.amount, 900, "Ovoo building")
equal(pickup.amount, 50, "pickup")
equal(fishpond.amount, 350, "Scots Fishpond economy")
equal(tributary.amount, 400, "Jin tributary fishing")
equal(farmstead.amount, 200, "Vikings farmstead")
equal(meteorite.amount, 6000, "meteorite")
equal(invalid.amount, 600, "unavailable entity")
AGS_ResourceDeposits_OnPlay()
equal(writeCount, 2, "setter reentry and duplicate startup")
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
equal(writeCount, 4, "only eligible new deposits were changed")
AGS_ResourceDeposits_OnGameOver()
equal(next(events), nil, "registered events removed")
AGS_RESOURCE_DEPOSITS_SCALED = nil
AGS_ResourceDeposits_OnGameRestore()
AGS_ResourceDeposits_OnSpawn({entity = gold})
equal(next(events), nil, "missing restore history leaves event processing disabled")
equal(gold.amount, 39500, "missing restore history leaves saved deposits alone")

dofile("assets/scar/helpers/ags_civilisation_data.scar")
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
equal(AGS_GetCivilizationUnit("unknown", AGS_BP_KING), nil, "unknown race optional squad")
equal(AGS_GetCivilizationUnit("jin_dynasty", AGS_BP_KING), "unit_king_1_jin", "historical Jin lookup regression")

do
	-- The published mod sent a nil slot when a peer's UI colour was outside the legacy palette.
	local slots = {}
	local calls = 0
	PLAYERS = {
		{id = 1, slotIndex = 1},
		{id = 2, slotIndex = 2},
		{id = 3, slotIndex = 3},
		{id = 4, slotIndex = 4},
	}
	local colours = {"#ff188cff", "#FFA1B2C3", "#FF00C700"}
	function Player_GetUIColour(player) return colours[player] end
	function UI_GetColourAsString(colour) return colour end
	function PlayerColour_Enable() end
	function Game_SetPlayerColour(player, slot)
		assert(type(slot) == "number", "the engine colour setter requires a valid slot")
		slots[player] = slot
		calls = calls + 1
	end
	dofile("assets/scar/gameplay/ags_color_maintainer.scar")
	AGS_GLOBAL_SETTINGS.PlayerColors.IsEnforcing = false
	AGS_ColorMaintainer_UpdateModuleSettings()
	equal(modules.AGS_ColorMaintainer, false, "optional colour setting defaults to disabled")
	AGS_ColorMaintainer_EarlyInitializations()
	equal(slots[1], 1, "known lobby colour with lowercase digits")
	equal(slots[2], nil, "unknown colour keeps the game assignment")
	equal(slots[3], 4, "known AI colour")
	equal(slots[4], nil, "missing colour keeps the game assignment")
	equal(calls, 2, "only recognised colours reach the game setter")
	PLAYERS[1].isEliminated = true
	AGS_ColorMaintainer_DiplomacyForcedAction()
	equal(calls, 3, "treaty refresh skips eliminated players and missing colours")
end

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

local rosterSize = 0
local completed = {}
local unavailable = {}
local ages = {}
ITEM_REMOVED = "removed"
function BP_GetUpgradeBlueprint(name) return name ~= "unknown_upgrade" and name or nil end
function Player_HasUpgrade(_, blueprint) return completed[blueprint] == true end
function Player_CompleteUpgrade(_, blueprint)
	assert(not completed[blueprint], "a technology completed twice")
	completed[blueprint] = true
end
function Player_SetStateModelInt(player, _, value) ages[player] = value end
function Player_SetUpgradeAvailability(_, blueprint, setting) unavailable[blueprint] = setting end
function Player_SetEntityProductionAvailability(_, blueprint, setting) unavailable[blueprint] = setting end
dofile("assets/scar/gameplay/ags_technology_age.scar")
dofile("assets/scar/gameplay/ags_ending_age.scar")
for race, civ in pairs(AGS_CIVILISATIONS) do
	rosterSize = rosterSize + 1
	equal(AGS_GetCivilizationUnit(race, AGS_BP_VILLAGER), civ.villager, race .. " villager")
	equal(AGS_GetCivilizationUnit(race, AGS_BP_SCOUT), civ.scout, race .. " scout")
	equal(AGS_GetCivilizationUnit(race, AGS_BP_KING), civ.king, race .. " king")
	equal(AGS_GetCivilizationEntity(race, AGS_BP_TC_CAPITAL), civ.town_center_capital, race .. " capital")
	equal(AGS_GetCivilizationEntity(race, AGS_BP_TC), civ.town_center, race .. " secondary TC")
	equal(AGS_GetCivilizationEntity(race, AGS_BP_DOCK), civ.scar_dock, race .. " dock")
	equal(AGS_GetCivilizationEntity(race, AGS_BP_WONDER), civ.wonder, race .. " wonder")
	completed, unavailable = {}, {}
	PLAYERS = {{id = 1, raceName = race}}
	AGS_GLOBAL_SETTINGS.TechnologyAge = AGS_GS_AGE_IMPERIAL
	AGS_GLOBAL_SETTINGS.EndingAge = AGS_GS_AGE_FEUDAL
	AGS_TechnologyAge_PresetFinalize()
	AGS_TechnologyAge_PresetFinalize()
	AGS_EndingAge_PresetFinalize()
	equal(ages[1], 2, race .. " age ceiling")
	for age = 1, 4 do
		for _, name in ipairs(civ.research[age] or {}) do
			equal(completed[name] == true, age <= 2, race .. " research " .. name)
		end
		for _, group in ipairs({civ.ageBuildings or {}, civ.ageUpgrades or {}}) do
			for _, name in ipairs(group[age] or {}) do
				equal(unavailable[name] == ITEM_REMOVED, age >= 2, race .. " age gate " .. name)
				equal(completed[name], nil, race .. " age gate is never granted")
			end
		end
	end
end
equal(rosterSize, 25, "playable roster")
PLAYERS = {{id = 1, raceName = "unknown"}}
AGS_TechnologyAge_PresetFinalize()
AGS_EndingAge_PresetFinalize()
equal(AGS_ApplyUpgrade(1, "unknown_upgrade"), false, "unavailable upgrade")
equal(AGS_GetCivilizationEntity("jin_dynasty", AGS_BP_MARKET), "building_market_2_jin", "Jin market")
equal(AGS_GetCivilizationUnit("mongol", AGS_BP_TC_CAPITAL_UNIT), "building_town_center_capital_moving_mon", "Mongol packed TC")

PLAYERS = {
	{id = 1, slotIndex = 1, raceName = "scots"},
	{id = 2, slotIndex = 2, raceName = "vikings"},
	{id = 3, slotIndex = 3, raceName = "mongol"},
	{id = 4, slotIndex = 4, raceName = "mongol_ha_gol"},
}
local maxCaps, currentCaps = {200, 210, 200, 200}, {15, 20, 200, 15}
function Player_GetMaxPopulationCapOverride(player) return maxCaps[player] end
function Player_GetCurrentPopulationCap(player) return currentCaps[player] end
dofile("assets/scar/gameplay/ags_population_capacity.scar")
AGS_GLOBAL_SETTINGS.MaximumPopulation = 600
AGS_GLOBAL_SETTINGS.MinimumPopulation = 10
gatheredRates = {{}, {}, {}, {}}
AGS_PopulationCapacity_PresetFinalize()
AGS_PopulationCapacity_PresetFinalize()
equal(gatheredRates[1].max_personnel_cap_player_modifier, 400, "Scots max population")
equal(gatheredRates[1].personnel_cap_player_modifier, 10, "Scots housing allowance")
equal(gatheredRates[2].max_personnel_cap_player_modifier, 390, "Viking live maximum")
equal(gatheredRates[3].personnel_cap_player_modifier, 400, "Mongols start at full capacity")
equal(gatheredRates[4].personnel_cap_player_modifier, 10, "Golden Horde keeps housing")

local teams = {1, 1, 2, 2}
function Player_GetTeam(player) return teams[player] end
R_ALLY, R_ENEMY = 1, 2
local relations = {}
for player = 1, 4 do
	relations[player] = {}
	for target = 1, 4 do
		relations[player][target] = teams[player] == teams[target] and R_ALLY or R_ENEMY
	end
end
function Player_ObserveRelationship(player, target) return relations[player][target] end
function Player_SetRelationship(player, target, relation) relations[player][target] = relation end
function UI_IsXboxUI() return false end
dofile("assets/scar/helpers/ags_teams.scar")
dofile("assets/scar/diplomacy/ags_diplomacy.scar")
AGS_GLOBAL_SETTINGS.TeamVictory = AGS_GS_TEAM_VICTORY_STANDARD
AGS_Teams_EarlyInitializations()
equal(#AGS_Teams_GetAllCurrentTeammates(PLAYERS[1]), 1, "two humans share one team")
equal(#AGS_Teams_GetAllCurrentOpponents(PLAYERS[1]), 2, "two AI opponents")
equal(#AGS_Teams_GetAllCurrentTeammates(nil), 0, "observer has no teammates")
Diplomacy_AllPlayer_SaveAndChangeToFriends()
for player = 1, 4 do
	for target = 1, 4 do
		equal(relations[player][target], R_ALLY, "treaty relationship " .. player .. "/" .. target)
	end
end
Diplomacy_AllPlayer_LoadFromSave()
for player = 1, 4 do
	for target = 1, 4 do
		equal(relations[player][target], teams[player] == teams[target] and R_ALLY or R_ENEMY,
			"restored relationship " .. player .. "/" .. target)
	end
end

dofile("assets/scar/gameplay/ags_handicaps.scar")
local slots = AGS_GLOBAL_SETTINGS.PlayerHandicaps
slots.HandicapType = AGS_GS_HANDICAP_TYPE_ECONOMIC
slots.FirstSlot, slots.SecondSlot, slots.ThirdSlot, slots.FourthSlot = 0, 0, 1.25, 1.5
gatheredRates = {{}, {}, {}, {}}
AGS_Handicaps_PresetFinalize()
AGS_Handicaps_PresetFinalize()
equal(next(gatheredRates[1]), nil, "unconfigured human slot one")
equal(next(gatheredRates[2]), nil, "unconfigured human slot two")
equal(gatheredRates[3].resource_entity_harvest_rate_food, 1.25, "first AI handicap")
equal(gatheredRates[4].resource_entity_harvest_rate_food, 1.5, "second AI handicap")

dofile("assets/scar/conditions/ags_conquest.scar")
function Entity_GetStateModelBool(entity, key) return entity[key] == true end
function Entity_IsAlive(entity) return entity.alive == true end
function Entity_GetBuildingProgress(entity) return entity.progress end
local capital = {types = {landmark = true, town_center_capital_moving = true, mobile_building = true}, landmark_active = true}
local fortress = {types = {landmark = true, mortal_landmark = true}, alive = true, progress = 1}
local wonder = {types = {wonder = true, wonder_imperial_age = true}}
local keep = {types = {scar_keep = true}}
AGS_GLOBAL_SETTINGS.ConquestSettings = {Capital = false, Landmarks = true, TownCenters = false, Keeps = true, Wonder = false}
equal(AGS_Conquest_IsConquerable(capital), false, "landmark-only Conquest excludes packed capital")
equal(AGS_Conquest_IsConquerable(fortress), true, "Templar mortal landmark is a Conquest target")
equal(AGS_IsLandmarkActive(fortress), true, "completed Templar fortress counts without landmark_active")
equal(AGS_Conquest_IsConquerable(wonder), false, "wonder is a separate Conquest target")
equal(AGS_Conquest_IsConquerable(keep), true, "current keep classification")
AGS_GLOBAL_SETTINGS.ConquestSettings.Capital = true
equal(AGS_Conquest_IsConquerable(capital), true, "packed capital with capital Conquest")

-- Sacred Site rules ran during the opening treaty and queried disabled points.
dofile("assets/scar/coreconditions/ags_conditions.scar")
dofile("assets/scar/conditions/ags_religious.scar")
dofile("assets/scar/conditions/ags_culture.scar")
local siteEntities, progressQueries
local intervalRules = {}
GE_StrategicPointChanged = 4
OS_Incomplete, OS_Failed, OS_Complete = 1, 2, 3
AGS_NOTIFICATIONS_COUNTDOWN = {}
AGS_GS_LOCAL_PLAYER = PLAYERS[1]
function EGroup_CountSpawned(group) return #group end
function EGroup_GetSpawnedEntityAt(group, index) return group[index] end
function Entity_IsValid(id) return siteEntities[id] ~= nil end
function Entity_FromID(id) return siteEntities[id] end
function Entity_GetPosition(entity) return entity.id end
function Entity_IsStrategicPoint(entity)
	return entity.strategic and (entity.enabled or entity.reportsStrategicWhileDisabled)
end
function Entity_EnableStrategicPoint(entity, enabled)
	assert(entity.strategic, "tried to toggle a non-strategic entity")
	entity.enabled = enabled
end
function Player_GetStrategicPointCaptureProgress(player, entity)
	assert(entity.strategic and entity.enabled, "queried a disabled or non-strategic point")
	assert(siteEntities[entity.id] == entity, "queried a stale entity handle")
	table.insert(progressQueries, entity.id)
	return 0
end
function World_OwnsEntity() return true end
function Timer_Exists() return false end
function AGS_Objectives_Create() return {} end
function AGS_Objectives_CreateFromCore() return {} end
function AGS_Objectives_Set() end
function AGS_Objectives_Progress(_, current, total)
	equal(current, 0, "unclaimed sites")
	equal(total, 2, "only strategic points count")
end
function AGS_Objectives_SetColorProgress() end
function Rule_AddInterval(callback) intervalRules[callback] = true end

for _, mode in ipairs({"Religious", "Culture"}) do
	local prefix = "AGS_" .. mode
	local state = "AGS_" .. string.upper(mode)
	local ordinary = {id = 1, enabled = true}
	local sacred = {id = 2, strategic = true, enabled = true}
	local city = {id = 3, strategic = true, enabled = true, reportsStrategicWhileDisabled = true}
	local untracked = {id = 4, strategic = true, enabled = true}
	siteEntities = {ordinary, sacred, city, untracked}
	progressQueries = {}
	_G[state .. "_SACRED_SITE_OBJECTIVES"] = {}
	_G[state .. "_SACRED_SITE_EGROUP"] = {ordinary, sacred, city}
	local tick = _G[prefix .. "_OnTimerTick"]
	local changed = _G[prefix .. "_OnStrategicPointChanged"]

	_G[prefix .. "_TreatyStarted"]()
	_G[prefix .. "_OnPlay"]()
	equal(#_G[state .. "_SACRED_SITE_OBJECTIVES"], 2, mode .. " filters non-strategic sites")
	equal(sacred.enabled, false, mode .. " disables capture during the opening treaty")
	equal(intervalRules[tick], true, mode .. " schedules the objective update")
	equal(events[changed], GE_StrategicPointChanged, mode .. " tracks capture events")
	tick()
	changed({strategicPointEntity = city})
	equal(#progressQueries, 0, mode .. " does not query points disabled by a treaty")

	_G[prefix .. "_TreatyEnded"]()
	equal(sacred.enabled, true, mode .. " re-enables capture after the treaty")
	tick()
	equal(#progressQueries, 2, mode .. " resumes progress queries after expiry")
	changed({strategicPointEntity = ordinary})
	changed({strategicPointEntity = untracked})
	equal(#progressQueries, 2, mode .. " ignores unrelated events")
	changed({strategicPointEntity = city, changeType = 6})
	equal(#progressQueries, 3, mode .. " handles events on tracked sites")

	siteEntities[2] = {id = 2, strategic = true, enabled = true}
	siteEntities[3] = nil
	tick()
	equal(#progressQueries, 4, mode .. " queries the resolved handle and skips missing entities")
	equal(progressQueries[4], 2, mode .. " uses the same site ID after a handle change")

	_G[state .. "_SACRED_SITE_OBJECTIVES"] = {}
	_G[state .. "_SACRED_SITE_EGROUP"] = {ordinary}
	events[changed], intervalRules[tick] = nil, nil
	_G[prefix .. "_OnPlay"]()
	equal(modules[prefix], false, mode .. " unregisters without usable sites")
	equal(events[changed], nil, mode .. " leaves events unregistered without usable sites")
	equal(intervalRules[tick], nil, mode .. " leaves rules unregistered without usable sites")
end

print("Gameplay checks passed (mocked SCAR engine).")
