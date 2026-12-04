FonzAchi_Localization = {}
FonzAchi_Localization.code = GetLocale() or "enUS"
FonzAchi_Localization["enUS"] = {  
  ----------------------
  -- DIRECT TRANSLATIONS
  ----------------------
  
  ["Found: %s achievement(s)."] = true,
  ["Searching for: '%s'"] = true,
  ["Text too short (3 letters minimum)."] = true,
  
  ------------------------------------------------------------------------------
  
  ------------
  -- TOKENS --
  ------------
  
  SUBCOMMAND_HELP = "help",
  HELP_TITLE = "Search Achievements by subtext and display as chat links.",
  HELP_DESCRIPTION = 
[[Commands: /link | /alink | /fonzachi
["?" | "help" | <query>]

Usage:
- /link ["?" | "help"]: show this help text in chat.
- /link <query>: search for subtext <query> in character Achievements then list any found as chat links.
]],
  
  SLASHCMD_SHORT = "/link",
  SLASHCMD_LONG = "/alink",
  SLASHCMD_FULL = "/fonzachi",
}
FonzAchi_Localization["enGB"] = FonzAchi_Localization["enUS"]