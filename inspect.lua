local A = FonzAchi
local L = A.locale

local _G, env = getfenv(0), {}
setmetatable(env, { __index = _G })
setfenv(1, env)

local AchievementFrame_LoadUI = AchievementFrame_LoadUI
local CanInspect = CanInspect
local CheckInteractDistance = CheckInteractDistance
local ClearAchievementComparisonUnit = ClearAchievementComparisonUnit
local GetCategoryList = GetCategoryList
local GetComparisonAchievementInfo = GetComparisonAchievementInfo
local GetComparisonCategoryNumAchievements 
  = GetComparisonCategoryNumAchievements
local SetAchievementComparisonUnit = SetAchievementComparisonUnit
local UnitExists = UnitExists
local UnitGUID = UnitGUID
local UnitIsPlayer = UnitIsPlayer
local UnitIsUnit = UnitIsUnit
local UnitName = UnitName

local MAX_INSPECT_TIMEOUT = 5
  
local frame = CreateFrame("Frame")

do
  local year = date("*t").year
  local century_start = math.floor(year/100) * 100
  
  function strdate(year2, month, day)
    if not year2 or not month or not day then return end
    
    local year_sum = century_start + year2
    return format("%d-%02d-%02d", year_sum, month, day)
  end
end

function clearInspect()
  frame:SetScript("OnUpdate", nil)
  frame:UnregisterEvent("INSPECT_ACHIEVEMENT_READY")
  frame.pending = false
  pcall(ClearAchievementComparisonUnit)
end

function searchTarget(query)  
  local unit = "target"
  
  if not UnitExists(unit) then  
    A.error(L["Target does not exist."])
    return
  end
  
  if not UnitIsPlayer(unit) then  
    A.error(L["Target must be a player."])
    return
  end
  
  if not CheckInteractDistance(unit, 1) then
    A.error(L["Target out of range."])
    return
  end
  
  if not CanInspect(unit, false) then
    A.error(L["Target cannot be inspected."])
    return
  end
  
  if UnitIsUnit(unit, "player") then
    A.searchSelf(query)
    return
  end
  
  if frame.pending then
    A.warn(L["Target data pending. Please wait."])
    return
  end
  
  -- Check Blizzard Achievement load-on-demand addon active, mitagating errors
  if not AchievementFrame then
    AchievementFrame_LoadUI()
  end
  
  -- Assure any prior inspect reset
  clearInspect()
  
  -- Initiate request for achievement data, then wait for ready event
  frame.pending = true
  frame.query = query
  frame.elapsed = 0
  frame.unit = unit
  frame.guid = UnitGUID(unit) or "Unknown"
  frame.name = UnitName(unit) or "Unknown"
  frame:RegisterEvent("INSPECT_ACHIEVEMENT_READY")
  
  local ok = pcall(SetAchievementComparisonUnit, unit)
  if not ok then
    clearInspect()
    A.error(L["Target inspect failed."])
    return
  end
  
  A.print(format(L["requesting achievements from target '%s' ..."],
    frame.name))
    
  frame:SetScript("OnUpdate", function(self, elapsed)
    self.elapsed = self.elapsed + elapsed
    if self.elapsed >= MAX_INSPECT_TIMEOUT then
      A.print(L["No achievement data available. Target not responding."])
      clearInspect()
    end
  end)
end
A.searchTarget = searchTarget

function compareAchieves()
  if not frame.pending then return end
  
  local multiMatch = A.multiMatch
  local query = frame.query
  local nquery = tonumber(query)
  local matches = {}
  
  if not nquery then
    local seen = {}
    local categories = GetCategoryList() or {}
    local ok
    
    for _, categoryId in ipairs(categories) do
      ok, num_achievements = pcall(GetComparisonCategoryNumAchievements,
        categoryId)
      num_achievements = tonumber(num_achievements)
      
      if ok and num_achievements then
        for i = 1, num_achievements do
          -- Achievement details are the same regardless of player unit
          --[[ id, name, points, completed, month, day, year, description,  
          flags, icon, rewardText --]]
          local id, name, _, _, _, _, _, description, _, _, reward 
            = GetAchievementInfo(categoryId, i)
            
          if id and not seen[id] then
            seen[id] = true
            
            if multiMatch({name, reward, description}, query) then
              local completed, month, day, year = 
                GetAchievementComparisonInfo(id)
              
              -- Link not available since a player can only link their own
              tinsert(matches, {["name"]=name, 
                ["completed"]=completed and 1 or 0,
                ["date"]=completed and strdate(year, month, day)})
            end
          end
        end
      end
    end
  else
    local id, name = GetAchievementInfo(nquery)
    id = tonumber(id)
    
    if id then
      local completed, month, day, year = GetAchievementComparisonInfo(id)
      
      tinsert(matches, {["name"]=name, ["completed"]=completed and 1 or 0,
        ["date"]=completed and strdate(year, month, day)})
    end
  end
  
  -- Achievement data request complete
  clearInspect()
  
  A.printMatches(matches, frame.name)
end

frame:SetScript("OnEvent", function(self, event)
  if event ~= "INSPECT_ACHIEVEMENT_READY" then return end
  if not self.pending then return end
  
  local guid = UnitGUID(self.unit) or "Unknown"
  if self.guid ~= UnitGUID(self.unit) then return end
  
  -- Achievement data request ready: no further waiting needed
  self:UnregisterEvent("INSPECT_ACHIEVEMENT_READY")
  self:SetScript("OnUpdate", nil)
  
  compareAchieves()
end)