# FonzAchi

### [Download Latest](https://github.com/fondlez/FonzAchi/releases/latest)

***

## Description

FonzAchi is a World of Warcraft addon to search character Achievements and 
display the results in chat. It will search name, description, reward text, or
id of achievements. Tested on the Wrath of the Lich King (3.3.5) client.

## Slash Commands

Commands: `/link` (`/achi`) | `/linkt` (`/achit`)

- [x] `/link help`: show this help
- [x] `/link <query>`: search for subtext `query` in character Achievements then 
list any found as chat links.
- [x] `/linkt <query>`: compare subtext `<query>` in target Achievements then 
list any found as chat text.

![Example screenshot](doc/img/example.jpg "Example")

### Examples - common LFM achievement ids

```lua
/linkt 4584 -- The Light of Dawn (Lich King 25-man heroic)
/linkt 4597 -- The Frozen Throne ('Kingslayer' 25-man)
/linkt 4583 -- Bane of the Fallen King (Lich King 10-man heroic)
/linkt 4631 -- Heroic: The Frostwing Halls (Sindragosa 10-man heroic)
/linkt 4530 -- The Frozen Throne ('Kingslayer' 10-man)
/linkt 4816 -- Heroic: The Twilight Destroyer (Halion 25-man heroic)
/linkt 4815 -- The Twilight Destroyer (Halion 25-man)
```

## Credits

The original idea and implementation for this addon are by 
**[fondlez](https://github.com/fondlez)**.

Additionally, thank you to Srzm for the idea of *target* achievement checks.
