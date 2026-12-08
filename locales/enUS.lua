FonzAchi_Localization = {}
FonzAchi_Localization.code = GetLocale() or "enUS"
FonzAchi_Localization["enUS"] = {  
  ----------------------
  -- DIRECT TRANSLATIONS
  ----------------------
  
  [" Showing maximum of %s."] = true,
  [" for '%s'"] = true,
  [". Completed: %s."] = true,
  ["No achievement data available. Target not responding."] = true,
  ["Target cannot be inspected."] = true,
  ["Target data pending. Please wait."] = true,
  ["Target does not exist."] = true,
  ["Target inspect failed."] = true,
  ["Target must be a player."] = true,
  ["Target out of range."] = true,
  ["found %s achievement(s)%s."] = true,
  ["requesting achievements from target '%s' ..."] = true,
  ["searching for '%s'"] = true,
  ["text is too short (3 letters minimum)."] = true,
  
  ------------------------------------------------------------------------------
  
  ------------
  -- TOKENS --
  ------------
  
  SUBCOMMAND_HELP = "help",
  HELP_TITLE = "Search Achievements by subtext and display in chat.",
  HELP_DESCRIPTION = 
[[Commands: /link (/achi) | /linkt (/achit)
["?" | "help" | <query>]

Usage:
- /link ["?" | "help"]: show this help text in chat.
- /link <query>: search for subtext <query> in character Achievements then list any found as chat links.
- /linkt <query>: compare subtext <query> in target Achievements then list any found as chat text.
]],
  
  SLASHCMD_CMD1 = "/link",
  SLASHCMD_CMD2 = "/achi",
  SLASHCMD_CMD3 = "/linkt",
  SLASHCMD_CMD4 = "/achit",
}
FonzAchi_Localization["enGB"] = FonzAchi_Localization["enUS"]