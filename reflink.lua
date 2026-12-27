local A = FonzAchi
local L = A.locale

local _G, env = getfenv(0), {}
setmetatable(env, { __index = _G })
setfenv(1, env)

local GetAchievementLink = GetAchievementLink
local GetItemInfo = GetItemInfo
local GetNumQuestLogEntries = GetNumQuestLogEntries
local GetQuestLink = GetQuestLink
local GetQuestLogTitle = GetQuestLogTitle
local GetSpellInfo = GetSpellInfo
local GetSpellLink = GetSpellLink
local SendChatMessage = SendChatMessage

local format, find, gsub, match = string.format, string.find, string.gsub,
  string.match

local PATTERN_REF = "{%s*(%a*:?%d+)%s*}"

do
  local MAX_MSG_BYTES = 255
  local PATTERN_PREFIX_REF = "^(%a+:%d+)$"
  local FORMAT_REF = "{%s}"
  
  local linkers = {
    achi = function(id) 
      return GetAchievementLink(id)
    end,
    item = function(id)
      local _, link = GetItemInfo(id)
      return link
    end,
    spell = function(id)
      return GetSpellLink(id)
    end,
    quest = function(id)
      for i = 1, GetNumQuestLogEntries() do
        local _, _, _, _, is_header, _, _, _, questId = GetQuestLogTitle(i)
        if not is_header and id == questId then
          return GetQuestLink(i)
        end
      end
    end,
  }
  linkers["enchant"] = linkers["spell"]
  linkers["recipe"] = linkers["spell"]
  
  function replaceRefs(msg)
    if not msg or type(msg) ~= "string" then return msg, false end
    
    local orig_msg = msg
    local replaced = false
    
    msg = gsub(msg, PATTERN_REF, function(ref)
      local linker
      local prefix, id = match(ref, PATTERN_PREFIX_REF)
      if prefix and id then
        linker = linkers[prefix]
      else
        linker = linkers["achi"]
        id = tonumber(ref)
      end
      
      local link = linker and id and linker(id)
      if link then
        replaced = true
        return link
      else
        return format(FORMAT_REF, ref)
      end
    end)
    
    local size = #msg
    local overflow = size - MAX_MSG_BYTES
    if overflow > 0 then
      A.error(format(
        L["'{ref}' ignored: message is %d bytes longer than %d chat limit."], 
        overflow, MAX_MSG_BYTES))
      return orig_msg, false
    end
    
    return msg, replaced
  end
end

function A.getRefLinks()
  return A.getDB("enable_reflinks", true)
end

function A.setReflinks(status)
  A.setDB("enable_reflinks", not not status)
end

do
  local is_hooked = false
  
  function hookFunction()
    if is_hooked then return end
    
    local original = _G.SendChatMessage

    _G.SendChatMessage = function(msg, ...)
      if A.getDB("enable_reflinks", true) and msg and find(msg, PATTERN_REF) 
          then
        msg = replaceRefs(msg)
      end
      
      return original(msg, ...)
    end
    
    is_hooked = true
  end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event)
  hookFunction()
  self:UnregisterEvent("PLAYER_LOGIN")
end)