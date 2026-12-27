local A = FonzAchi
local L = A.locale

local _G, env = getfenv(0), {}
setmetatable(env, { __index = _G })
setfenv(1, env)

local GetAchievementInfo = GetAchievementInfo
local GetAchievementLink = GetAchievementLink
local GetCategoryList = GetCategoryList
local GetCategoryNumAchievements = GetCategoryNumAchievements

local strlenutf8 = strlenutf8
local format, find, gsub = string.format, string.find, string.gsub
local sort, tinsert = table.sort, table.insert
  
local strtrim = strtrim or function(str)
  return (gsub(str, "^%s*(.-)%s*$", "%1"))
end

function print(msg, no_header)
  DEFAULT_CHAT_FRAME:AddMessage(format("%s%s", 
    no_header and "" or format("%s: ", A.header), 
    msg))
end
A.print = print

function sortRecords2(records, field1, reverse1, field2, reverse2)
  if not records or type(records) ~= "table" then return end
  if not field1 then return end
  
  sort(records, function(a, b)
    if a[field1] and b[field1] and a[field1] ~= b[field1] then
      if not reverse1 then
        return a[field1] < b[field1]
      else
        return a[field1] > b[field1]
      end
    end
    if field2 and a[field2] and b[field2] and a[field2] ~= b[field2] then
      if not reverse2 then
        return a[field2] < b[field2]
      else
        return a[field2] > b[field2]
      end
    end
  end)
  
  return records
end

function c(r, g, b, a)
  if not a then a = 1 end
  
  local mt = {
    __metatable=false,
    __newindex=pass,
    color={ r, g, b, a },
  }
  
  function mt:__call(text)
    local r, g, b, a = unpack(mt.color)
    if text then
      return format("|c%02X%02X%02X%02X", a, r, g, b) 
        .. tostring(text) .. FONT_COLOR_CODE_CLOSE
    else
      return r/255, g/255, b/255, a
    end
  end
  
  function mt:__concat(text)
    local r, g, b, a = unpack(mt.color)
    return format("|c%02X%02X%02X%02X", a, r, g, b) .. tostring(text)
  end
  
  return setmetatable({}, mt)
end

---

local DONE = "|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t"
local NOT_DONE = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t"
local NUM_LINES_SHOW = 15
local RED = c(255, 0, 0)
local GREEN = c(0, 255, 0)

function printMatches(matches, unit_name)
  if #matches > 1 then
    sortRecords2(matches, "completed", true, "name")
  end
  
  local within_limit = (#matches <= NUM_LINES_SHOW)
  for i = 1, within_limit and #matches or NUM_LINES_SHOW do
    local entry = matches[i]
    print(format("- %s %s%s", 
      entry["completed"] == 1 and DONE or NOT_DONE, 
      entry["link"] or entry["name"],
      entry["date"] and format(L[". Completed: %s."], entry["date"]) or ""), 
      true)
  end
  
  print(format("%s%s", 
    format(L["found %s achievement(s)%s."], 
      #matches,
      unit_name and format(L[" for '%s'"], unit_name) or ""),
    within_limit and "" 
      or format(L[" Showing maximum of %s."], NUM_LINES_SHOW)))
end
A.printMatches = printMatches

function multiMatch(texts, query)
  for _, field in ipairs(texts) do
    if field and field ~= "" and find(strlower(field), strlower(query), 1, 
        true) then
      return true
    end
  end
  return false
end
A.multiMatch = multiMatch

function searchSelf(query)
  print(format(L["searching for '%s'"], query))
  
  local nquery = tonumber(query)
  local matches = {}
  
  if not nquery then
    local seen = {}
    local categories = GetCategoryList()
    
    for _, categoryId in ipairs(categories) do
      local num_achievements = GetCategoryNumAchievements(categoryId)
      
      for i = 1, num_achievements do
        --[[ id, name, points, completed, month, day, year, description, flags, 
        icon, rewardText --]]
        local id, name, _, completed, _, _, _, description, _, _, reward 
          = GetAchievementInfo(categoryId, i)
          
        if id and not seen[id] then
          seen[id] = true
          
          if multiMatch({name, reward, description}, query) then
            local link = GetAchievementLink(id)
            
            if link then            
              tinsert(matches, {["name"]=name, ["link"]=link, 
                ["completed"]=completed and 1 or 0})
            end
          end
        end
      end
    end
  else
    local id, name, _, completed = GetAchievementInfo(nquery)
    
    if id then
      local link = GetAchievementLink(id)
      
      tinsert(matches, {["name"]=name, ["link"]=link, 
        ["completed"]=completed and 1 or 0})
    end
  end
  
  printMatches(matches)
end
A.searchSelf = searchSelf

---

function A.initDB()
  _G.FonzAchiDB = _G.FonzAchiDB or {}
end

function A.getDB(key, default)
  A.initDB()
  
  if _G.FonzAchiDB[key] == nil then 
    _G.FonzAchiDB[key] = default
  end
  
  return _G.FonzAchiDB[key]
end

function A.setDB(key, value)
  A.initDB()
  
  _G.FonzAchiDB[key] = value
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
  if event == "ADDON_LOADED" and name == A.name then
    A.initDB()
    self:UnregisterEvent("ADDON_LOADED")
  end
end)

function help()
  print(format("%s\n\n%s", L["HELP_TITLE"], L["HELP_DESCRIPTION"]))
end

function SlashCmdList.FonzAchi(msg)
  msg = msg and strtrim(msg) or ""
  local lmsg = strlower(msg)
  
  if lmsg == "" or lmsg == "?" or lmsg == L["SUBCOMMAND_HELP"] then
    help()
    return
  end
  
  if strlenutf8(msg) < 3 then
    A.error(L["text is too short (3 letters minimum)."])
    return
  end
  
  searchSelf(msg)
end
_G.SLASH_FonzAchi1 = L["SLASHCMD_CMD1"]
_G.SLASH_FonzAchi2 = L["SLASHCMD_CMD2"]

function SlashCmdList.FonzAchit(msg)
  msg = msg and strtrim(msg) or ""
  local lmsg = strlower(msg)
  
  if lmsg == "" or lmsg == "?" or lmsg == L["SUBCOMMAND_HELP"] then
    help()
    return
  end
  
  if strlenutf8(msg) < 3 then
    A.error(L["text is too short (3 letters minimum)."])
    return
  end
  
  A.searchTarget(msg)
end
_G.SLASH_FonzAchit1 = L["SLASHCMD_CMD3"]
_G.SLASH_FonzAchit2 = L["SLASHCMD_CMD4"]

function SlashCmdList.FonzAchir(msg)
  msg = msg and strtrim(msg) or ""
  local lmsg = strlower(msg)
  
  if lmsg == "?" or lmsg == L["SUBCOMMAND_HELP"] then
    help()
    return
  end
  
  if lmsg == L["SUBCOMMAND_ON"] or lmsg == L["SUBCOMMAND_ENABLE"] then
    A.setReflinks(true)
  elseif lmsg == L["SUBCOMMAND_OFF"] or lmsg == L["SUBCOMMAND_DISABLE"] then
    A.setReflinks(false)
  end
  
  print(format(L["Reference Links %s."], A.getRefLinks() and GREEN(L["ON"]) 
    or RED(L["OFF"])))
end
_G.SLASH_FonzAchir1 = L["SLASHCMD_CMD5"]
_G.SLASH_FonzAchir2 = L["SLASHCMD_CMD6"]
