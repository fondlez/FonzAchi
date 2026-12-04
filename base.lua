FonzAchi = {}
local A = FonzAchi

local ln = FonzAchi_Localization
A._locale = setmetatable(ln[ln.code] or ln["enUS"], { 
  -- Cache new items. Use the search key as the value. 
  -- Warn of missing locale data during development.
  __index = function(tab, key)
              local value = tostring(key)
              rawset(tab, key, value)
              if A.debug then A.debug("Unknown locale item: [%s]", value) end
              return value
            end
})
A.locale = setmetatable({}, {
  -- Read-only proxy to actual locale data. 
  -- Fallback to search key as the value when the value is true boolean.
  __index = function(tab, key)
              local value = A._locale[key]
              return value == true and tostring(key) or value
            end,
  __newindex = function() end
})

A.name = "FonzAchi"
A.folder_name = A.name
A.version = GetAddOnMetadata(A.folder_name, "Version")
A.addon_path = [[Interface\AddOns\]] .. A.folder_name
