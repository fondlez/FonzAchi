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
  
local strtrim = strtrim or function(str)
  return (gsub(str, "^%s*(.-)%s*$", "%1"))
end

function print(msg, no_header)
  DEFAULT_CHAT_FRAME:AddMessage(format("%s%s", 
    no_header and "" or format("%s: ", A.header), 
    msg))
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

local GOLD = c(255, 255, 154)
local WHITE = c(255, 255, 255)
local DONE = "|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t"
local NOT_DONE = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t"

function search(query)
  print(format(L["Searching for: '%s'"], WHITE(query)))
  
  local seen = {}
  local matches = 0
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
        
        local name_condition = name and find(strlower(name), query, 1, true)
        local desc_condition = description 
          and find(strlower(description), query, 1, true)
        local lreward = reward and reward ~= "" and strlower(reward)
        local reward_condition = lreward and find(lreward, query, 1, true)
        
        if name_condition or reward_condition or desc_condition then
          local link = GetAchievementLink(id)
          
          if link then            
            print(format("- %s %s %s", 
              completed and DONE or NOT_DONE,
              link, 
              reward_condition and GOLD(reward) or ""), 
              true)

            matches = matches + 1
          end
        end
      end
    end
  end
  
  print(format(L["Found: %s achievement(s)."], WHITE(matches)))
end

---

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
  
  if strlenutf8(lmsg) < 3 then
    A.error(L["Text too short (3 letters minimum)."])
    return
  end
  
  search(lmsg)
end
_G.SLASH_FonzAchi1 = L["SLASHCMD_SHORT"]
_G.SLASH_FonzAchi2 = L["SLASHCMD_LONG"]
_G.SLASH_FonzAchi3 = L["SLASHCMD_FULL"]
