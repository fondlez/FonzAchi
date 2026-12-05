FonzAchi_Localization = {}
FonzAchi_Localization.code = GetLocale() or "enUS"
FonzAchi_Localization["enUS"] = {  
  ----------------------
  -- DIRECT TRANSLATIONS
  ----------------------
  
  [" Showing maximum of %s."] = true,
  ["found %s achievement(s)."] = true,
  ["searching for '%s'"] = true,
  ["text is too short (3 letters minimum)."] = true,
  
  ------------------------------------------------------------------------------
  
  ------------
  -- TOKENS --
  ------------
  
  SUBCOMMAND_HELP = "help",
  HELP_TITLE = "Search Achievements by subtext and display as chat links.",
  HELP_DESCRIPTION = 
[[Commands: /link | /achi | /fonzachi
["?" | "help" | <query>]

Usage:
- /link ["?" | "help"]: show this help text in chat.
- /link <query>: search for subtext <query> in character Achievements then list any found as chat links.
]],
  
  SLASHCMD_CMD1 = "/link",
  SLASHCMD_CMD2 = "/achi",
  SLASHCMD_CMD3 = "/fonzachi",
}
FonzAchi_Localization["enGB"] = FonzAchi_Localization["enUS"]