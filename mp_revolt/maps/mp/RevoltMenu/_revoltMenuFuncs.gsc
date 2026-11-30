#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility; 
#include maps\mp\gametypes\_clientids;
#include maps\mp\RevoltMenu\_revoltStructure;
#include maps\mp\RevoltMenu\_revoltFuncs;


menuInit(){
    self thread buttons();
    self thread menuDeath();
    self.menu = SpawnStruct();
    self.hud = SpawnStruct();
    self.scroll = 0;
    self.menuOpen = false;
    self.menuLocked = false;
    self.coordsVisible = false;
    self.maxVisibleOptions = 7;
    self favoritesLoad(); // 5.7
    self thread revolt_unfreezeHumansOnSpawn();
    level thread initBounceSystem();
    if(!isDefined(self.pers["hudColor"]))
    {
        self.pers["hudColor"] = (0.8705882352941176, 0.6156862745098039, 0.1725490196078431);
        if(isDefined(level.revolt_menuColor))
            self.pers["hudColor"] = level.revolt_menuColor; // 4.4 setting
    }
    if(!isDefined(self.pers["equipmentHandling"]))
    {
        self.pers["equipmentHandling"] = false; 
    }
    if(!isDefined(self.pers["EquipmentType"]))
    {
        class = self.class;
        class_num = int(class[class.size-1]) - 1;
        self.pers["EquipmentType"] = self.custom_class[class_num]["equipment"];
        self.pers["EquipmentTypePrint"] = getEquipmentPrintName(self.pers["EquipmentType"]);
    }
}

buttons()
{
    unlockState = 0;
    for(;;)
    {
        command = self waittill_any_return("dpad1", "dpad2", "dpad3", "dpad4", "usereload", "knife");
        if(self.menuLocked)
        {
            if(self GetStance() == "prone" && self AdsButtonPressed() && command == "knife"){
                self.menuLocked = false;
                self iPrintln("menu unlocked [{+speed_throw}] + [{+actionslot 2}] to open");
            }
        }
        else if(!self.menuOpen)
        {
            if(self AdsButtonPressed() && command == "knife")
                self thread open_menu();
        }
        else{
            if(command == "knife"){
                if(self.menu.parent[self.menu.current] == "exit")
                    self thread close_menu();
                else
                {
                    self _loadMenu(self.menu.parent[self.menu.current]);
                    if (isDefined(self.velotext))
                        self.velotext Destroy();
                }
                wait .07;
            }
            if(command == "usereload" && self AdsButtonPressed()){
                // 5.7: aim + select adds/removes the highlighted option as a favorite
                self toggleFavorite();
                self _loadMenu(self.menu.current);
                wait .05;
            }
            else if(command == "usereload"){
                // H13: rows with no function (cfg list names, separators) are info only
                menuBefore = self.menu.current;
                if(isDefined(self.menu.func[self.menu.current][self.scroll]))
                    [[self.menu.func[self.menu.current][self.scroll]]](self.menu.arg[self.menu.current][self.scroll], self.menu.arg2[self.menu.current][self.scroll], self.menu.arg3[self.menu.current][self.scroll]);
                // 4.1: refresh labels with ONE rebuild. Skip it when the option already
                // opened a submenu (that rebuilt) or closed the menu (lock menu, fake timer).
                // This used to rebuild the whole menu up to 3 times per press, and could
                // redraw rows after the menu had closed.
                if(self.menuOpen && self.menu.current == menuBefore)
                    self _loadMenu(self.menu.current);
                wait .05;
            }
            if(command == "dpad1"){
                self.scroll--;
                self skipSeparators(-1); // 4.3
                self thread update_scroller();
                wait .07;
            }
            if(command == "dpad2"){
                self.scroll++;
                self skipSeparators(1); // 4.3
                self thread update_scroller();
                wait .07;
            }
            // 4.2: d-pad left/right steps a slider row's value down/up
            // (binds are already ignored while the menu is open)
            if(command == "dpad3" || command == "dpad4"){
                if(isDefined(self.menu.adjustable[self.menu.current][self.scroll]))
                {
                    dir = 1;
                    if(command == "dpad3")
                        dir = -1;
                    [[self.menu.func[self.menu.current][self.scroll]]](dir);
                    if(self.menuOpen)
                        self _loadMenu(self.menu.current);
                }
                wait .07;
            }
        }
        wait .01;
    }
}

getEquipmentPrintName(equipment)
{
    if(equipment == "camera_spike_mp") return "camera spike";
    if(equipment == "satchel_charge_mp") return "c4";
    if(equipment == "tactical_insertion_mp") return "tactical insertion";
    if(equipment == "scrambler_mp") return "jammer";
    if(equipment == "acoustic_sensor_mp") return "motion sensor";
    if(equipment == "claymore_mp") return "claymore";
    return "unknown";
}

takeequiponopen()
{
	class = self.class;
	class_num = int( class[class.size-1] )-1;
	equipment = self.custom_class[class_num]["equipment"];
	self.pers["oldequip"] = self getWeaponAmmoStock( equipment );
	self takeWeapon( equipment );
	self SetActionSlot( 1, " " );
}

redoequiponclose()
{
	class = self.class;
	class_num = int( class[class.size-1] )-1;
	equipment = self.custom_class[class_num]["equipment"];
	self giveWeapon( equipment );
	self maps\mp\gametypes\_class::setWeaponAmmoOverall( equipment, self.pers["oldequip"] );
	self SetActionSlot( 1, "weapon", equipment );
}

toggleEquipmentHandling()
{
    if(self.pers["equipmentHandling"] == false)
    {
        self.pers["equipmentHandling"] = !self.pers["equipmentHandling"];
        self thread redoequiponclose();
    }
    else
    {
        self.pers["equipmentHandling"] = !self.pers["equipmentHandling"];
        self thread takeequiponopen();
    }
    
}

Render()
{
    hudColor = self.pers["hudColor"];
    alphaValue = 1;
    if(!isDefined(self.coordsVisible) || !self.coordsVisible){
        alphaValue = 0;
    }
    // 4.4: whole-menu offset from the settings block in _clientids.gsc
    ox = menuOffsetX();
    oy = menuOffsetY();
    // Frame anchored to the screen centre like the text (was the top edge, which
    // moves with the fullscreen safe area, so the frame slid off the text).
    // Same positions as before in windowed mode: centre y = old top y - 240.
    self.hud.bg = self createRectangle("LEFT", "CENTER", 160 + ox, -80 + oy, "white", 200, 127, (0.2, 0.207843137254902, 0.2), 0.85, -1);
    self.hud.vertright = self createRectangle("LEFT", "CENTER", 358 + ox, -93 + oy, "white", 2, 155, hudColor, 1, 1);
    self.hud.vertleft = self createRectangle("LEFT", "CENTER", 160 + ox, -93 + oy, "white", 2, 155, hudColor, 1, 1);
    self.hud.TopBanner = self createRectangle("LEFT", "CENTER", 160 + ox, -154 + oy, "emblem_bg_cemetary", 200, 34, hudColor, 1, 0);
    self.hud.horztop = self createRectangle("LEFT", "CENTER", 160 + ox, -170 + oy, "white", 200, 2, hudColor, 1, 1);
    self.hud.horzmid = self createRectangle("LEFT", "CENTER", 160 + ox, -137 + oy, "white", 200, 2, hudColor, 1, 1);
    self.hud.horzbott = self createRectangle("LEFT", "CENTER", 160 + ox, -16 + oy, "white", 200, 2, hudColor, 1, 1);
    self.hud.title = self createText("OBJECTIVE", 1.8, "LEFT", "CENTER", 167 + ox, -122 + oy, 2, hudColor, 1, self.menu.current);
    self.hud.byLine = self createText("EXTRASMALL", 1, "LEFT", "CENTER", 267 + ox, 12 + oy, 2, (1, 1, 1), 1, "by roach/boon^1+Magic");
    self.hud.position = self createText("EXTRASMALL", 1, "LEFT", "CENTER", 167 + ox, 12 + oy, 2, (1, 1, 1), 1, ""); // 4.3
    self.hud.currentLocation = self createText("EXTRASMALL", 1, "RIGHT", "CENTER", 355 + ox, -108 + oy, 2, hudColor, alphaValue, "(0, 0, 0)");
}

// 4.4: settings may be missing if init() hasn't run its settings block (safety)
menuOffsetX()
{
    if(isDefined(level.revolt_menuOffsetX))
        return level.revolt_menuOffsetX;
    return 0;
}

menuOffsetY()
{
    if(isDefined(level.revolt_menuOffsetY))
        return level.revolt_menuOffsetY;
    return 0;
}

// HUD string overflow protection (C6). Started automatically by the first AddString()
// call each map (i.e. the first time the menu draws text), after the game's own HUD is set up.
// Each distinct text sent to a hud element uses up a game string slot until the map
// ends. When 145 distinct strings have been used, all hud text after the anchor
// element is cleared and every menu element re-sends its current text (FixString).
OverflowFixInit() {
    if(isDefined(level.overflowElem))
        return;
    level.strings = [];
    level.stringsSeen = [];
    level.overflowElem = CreateServerFontString("default", 1.5);
    level.overflowElem setSafeText("");
    level.overflowElem.alpha = 0;
    level thread OverflowFixMonitor();
}

OverflowFixMonitor() {
    while(true) {
        level waittill("string_added");
        if(level.strings.size >= 145) {
            level.overflowElem ClearAllTextAfterHudElem();
            level.strings = [];
            level.stringsSeen = [];
            level notify("overflow_fixed");
        }
    }
}

setSafeText(text) {
    self.string = text;
    self SetText(text);
    self thread FixString();
    self AddString(text);
}

AddString(string) {
    if(!isDefined(string))
        return;
    if(!isDefined(level.strings))
        OverflowFixInit();
    // A text already shown since the last reset doesn't use a new slot.
    if(isDefined(level.stringsSeen[string]))
        return;
    level.stringsSeen[string] = true;
    level.strings[level.strings.size] = string;
    level notify("string_added");
}

FixString() {
    self notify("new_string");
    self endon("new_string");
    while(isdefined(self)) {
        level waittill("overflow_fixed");
        if(!isDefined(self))
            return;
        self SetSafeText(self.string);
    }
}

// 4.1: the 7 row elements are created once per menu open and reused; update_scroller()
// fills in the text. (They used to be destroyed and recreated on every selection, and
// rows were skipped for short menus, which update_scroller then wrote to anyway.)
draw_options()
{
	if(!isDefined(self.hud.text))
		self.hud.text = [];
	if(!isDefined(self.hud.bool))
		self.hud.bool = [];
	for(i = 0; i < self.maxVisibleOptions; i++)
	{
		if(!isDefined(self.hud.text[i]))
			self.hud.text[i] = self createText("OBJECTIVE", 1.2, "LEFT", "CENTER", 167 + menuOffsetX(), -92 + i * 15 + menuOffsetY(), 2, game["colors"]["white"], 1, "");
		if(!isDefined(self.hud.bool[i]))
			self.hud.bool[i] = self createText("OBJECTIVE", 1.2, "RIGHT", "CENTER", 353 + menuOffsetX(), -92 + i * 15 + menuOffsetY(), 2, (1,1,1), 1, "");
	}
}

destroy_options()
{
    for(i = 0; i < self.maxVisibleOptions; i++)
    {
        if(isDefined(self.hud.text[i]))
            self.hud.text[i] destroy();
        if(isDefined(self.hud.bool[i]))
            self.hud.bool[i] destroy();
    }
}

updateLocation()
{
    self endon("disconnect");
    self endon("closed");
    self endon("stop_coords_update");
    lastText = "";
    while(isDefined(self.hud.currentLocation) && self.menuOpen && self.coordsVisible)
    {
        // Whole numbers + only update when the text changes: standing still uses no new strings (C6)
        text = coordsText(self.origin);
        if(text != lastText)
        {
            self.hud.currentLocation SetSafeText(text);
            lastText = text;
        }
        wait 2;
    }
}

coordsText(origin)
{
    return "(" + int(origin[0]) + ", " + int(origin[1]) + ", " + int(origin[2]) + ")";
}

menuDeath()
{
    // C3: handle every death, not just the first (respawn modes like FFA).
    self endon("disconnect");
    for(;;)
    {
        self waittill("death");
        self.menuLocked = false;
        if(self.menuOpen)
            self close_menu(); // closes, hands equipment back, destroys the HUD
    }
}

destroy_huds()
{
    self notify("stop_coords_update");
    self.hud.bg Destroy();
    self.hud.vertright Destroy();
    self.hud.vertleft Destroy();
    self.hud.TopBanner Destroy(); 
    self.hud.horztop Destroy(); 
    self.hud.horzmid Destroy();
    self.hud.horzbott Destroy();
    self.hud.title Destroy(); 
    self.hud.byLine Destroy();
    if(isDefined(self.hud.position))
        self.hud.position Destroy(); // 4.3
    if(isDefined(self.hud.currentLocation)){
        self.hud.currentLocation Destroy();
    }
    if(isDefined(self.hud.text))
    {
        for(i = 0; i < self.maxVisibleOptions; i++)
        {
            if(isDefined(self.hud.text[i]))
                self.hud.text[i] Destroy();
        }
    }
    if(isDefined(self.hud.bool))
    {
        for(i = 0; i < self.maxVisibleOptions; i++)
        {
            if(isDefined(self.hud.bool[i]))
                self.hud.bool[i] Destroy();
        }
    }
    // 4.1: forget the destroyed rows so the next open creates fresh ones
    self.hud.text = [];
    self.hud.bool = [];
}

_loadMenu(menu)
{
    self thread structure(); // rebuilds every label from current values (runs to completion here)
    self.menu.saveScroll[self.menu.current] = self.scroll;
    self.menu.current = menu;

    if(isDefined(self.menu.saveScroll[menu]))
        self.scroll = self.menu.saveScroll[menu];
    else
        self.scroll = 0;
    self skipSeparators(1); // 4.3: never start on a separator row

    self thread draw_options();
    self thread update_scroller();
}

update_scroller()
{
    if(self.scroll > self.menu.text[self.menu.current].size - 1)
        self.scroll = 0;
    if(self.scroll < 0)
        self.scroll = self.menu.text[self.menu.current].size - 1;

    self.hud.title SetSafeText(self.menu.current);
    // 4.3: "3 / 42" position indicator
    if(isDefined(self.hud.position))
        self.hud.position SetSafeText((self.scroll + 1) + " / " + self.menu.text[self.menu.current].size);

    // Scroll near the start or a small menu
    if(!isDefined(self.menu.text[self.menu.current][self.scroll - 3]) || self.menu.text[self.menu.current].size <= 7)
    {
        for(i = 0; i < 7; i++)
        {
            if(isDefined(self.menu.text[self.menu.current][i]))
            {
                self.hud.text[i] SetSafeText(self.menu.text[self.menu.current][i]);
                self.hud.bool[i] SetSafeText("");

                if(isDefined(self.menu.toggle[self.menu.current][i]))
                {
                    if(self.menu.toggle[self.menu.current][i])
                        self.hud.bool[i] SetSafeText("on");
                    else
                        self.hud.bool[i] SetSafeText("off");
                }
                else if(isDefined(self.menu.print[self.menu.current][i]))
                {
                    stringValue = self.menu.print[self.menu.current][i];
                    if(!isDefined(stringValue) || stringValue == "")
                        stringValue = "None";
                    self.hud.bool[i] SetSafeText(stringValue);
                }
            }
            else
            {
                self.hud.text[i] SetSafeText("");
                self.hud.bool[i] SetSafeText("");
            }

            if(i == self.scroll)
            {
                self.hud.text[i].color = self.pers["hudColor"];
            }
            else
            {
                self.hud.text[i].color = (1, 1, 1);
            }
        }
    }
    // Scroll in the middle 
    else if(isDefined(self.menu.text[self.menu.current][self.scroll + 3]))
    {
        index = 0;
        for(i = self.scroll - 3; i <= self.scroll + 3; i++)
        {
            if(isDefined(self.menu.text[self.menu.current][i]))
            {
                self.hud.text[index] SetSafeText(self.menu.text[self.menu.current][i]);
                self.hud.bool[index] SetSafeText("");

                if(isDefined(self.menu.toggle[self.menu.current][i]))
                {
                    if(self.menu.toggle[self.menu.current][i])
                        self.hud.bool[index] SetSafeText("on");
                    else
                        self.hud.bool[index] SetSafeText("off");
                }
                else if(isDefined(self.menu.print[self.menu.current][i]))
                {
                    stringValue = self.menu.print[self.menu.current][i];
                    if(!isDefined(stringValue) || stringValue == "")
                        stringValue = "None";
                    self.hud.text[index].color = (1, 1, 1);
                    self.hud.bool[index] SetSafeText(stringValue);
                }
            }
            else
            {
                self.hud.text[index] SetSafeText("");
                self.hud.bool[index] SetSafeText("");
            }

            if(i == self.scroll)
            {
                self.hud.text[index].color = self.pers["hudColor"];
            }
            else
            {
                self.hud.text[index].color = (1, 1, 1);
            }
            index++;
        }
    }
    // Scroll near the end
    else
    {
        for(i = 0; i < 7; i++)
        {
            optionIndex = self.menu.text[self.menu.current].size + (i - 7);
            if(optionIndex >= self.menu.text[self.menu.current].size)
                optionIndex -= self.menu.text[self.menu.current].size;
            if(optionIndex < 0)
                optionIndex += self.menu.text[self.menu.current].size;

            if(isDefined(self.menu.text[self.menu.current][optionIndex]))
            {
                self.hud.text[i] SetSafeText(self.menu.text[self.menu.current][optionIndex]);
                self.hud.bool[i] SetSafeText("");

                if(isDefined(self.menu.toggle[self.menu.current][optionIndex]))
                {
                    if(self.menu.toggle[self.menu.current][optionIndex])
                        self.hud.bool[i] SetSafeText("on");
                    else
                        self.hud.bool[i] SetSafeText("off");
                }
                else if(isDefined(self.menu.print[self.menu.current][optionIndex]))
                {
                    stringValue = self.menu.print[self.menu.current][optionIndex];
                    if(!isDefined(stringValue) || stringValue == "")
                        stringValue = "None";
                    self.hud.bool[i] SetSafeText(stringValue);
                }
            }
            else
            {
                self.hud.text[i] SetSafeText("");
                self.hud.bool[i] SetSafeText("");
            }

            if(optionIndex == self.scroll)
            {
                self.hud.text[i].color = self.pers["hudColor"];
            }
            else
            {
                self.hud.text[i].color = (1, 1, 1);
            }
        }
    }
}





add_menu(menu, parent)
{
    self.menu.parent[menu] = parent;
    self.menu.menuCount[menu] = 0;
    self.menu.adjustable[menu] = []; // 4.2: slider flags are rebuilt with the menu
    self.menu.separator[menu] = [];  // 4.3: separator flags too
    // M1: start every menu empty on each rebuild, so a list that got shorter
    // (clients menu after someone leaves) can't keep showing old rows
    self.menu.text[menu] = [];
    self.menu.func[menu] = [];
    self.menu.arg[menu] = [];
    self.menu.arg2[menu] = [];
    self.menu.arg3[menu] = [];
    self.menu.toggle[menu] = [];
    self.menu.print[menu] = [];
}

// 4.3: a heading/divider row. Scrolling skips it and selecting it does nothing.
add_separator(menu, text)
{
    index = self.menu.menuCount[menu];
    self add_option(menu, text);
    self.menu.separator[menu][index] = true;
}

// 4.3: label for an option that only works for the host (see C1b). Non-hosts see
// a red [host] tag so they know before pressing it; the host sees the plain label.
hostTag(text)
{
    if(self isHost())
        return text;
    return text + " ^1[host]";
}

// ---------------------------------------------------------------------
// 5.7 Favorites. Aim + select on any option adds it to (or removes it from)
// the favorites menu at the top. A favorite is stored as "menu|label" and the
// row is copied from its real menu on every rebuild, so toggles and values
// stay live. Kept in pers (survives rounds) and in a dvar (survives map
// changes until the game is closed). Max 20.
// ---------------------------------------------------------------------
favoritesLoad()
{
    if(isDefined(self.pers["favorites"]))
        return;
    self.pers["favorites"] = [];
    saved = getDvar(self getguid() + "_revoltFavs");
    if(saved != "")
        self.pers["favorites"] = strTok(saved, "~");
}

favoritesSave()
{
    saved = "";
    for(i = 0; i < self.pers["favorites"].size; i++)
    {
        if(i > 0)
            saved += "~";
        saved += self.pers["favorites"][i];
    }
    setDvar(self getguid() + "_revoltFavs", saved);
}

toggleFavorite()
{
    menu = self.menu.current;
    index = self.scroll;
    if(self isSeparatorRow(menu, index))
        return;

    key = undefined;
    if(menu == "favorites")
        key = self.menu.favKey[index];
    else if(isDefined(self.menu.text[menu][index]))
        key = menu + "|" + self.menu.text[menu][index];
    if(!isDefined(key))
        return;

    favs = self.pers["favorites"];
    kept = [];
    found = false;
    for(i = 0; i < favs.size; i++)
    {
        if(favs[i] == key)
            found = true;
        else
            kept[kept.size] = favs[i];
    }

    if(found)
    {
        self.pers["favorites"] = kept;
        self iprintln("removed from ^?favorites");
    }
    else if(favs.size >= 20)
    {
        self iprintln("^1favorites full ^7(20) - remove one first");
        return;
    }
    else
    {
        favs[favs.size] = key;
        self.pers["favorites"] = favs;
        self iprintln("added to ^?favorites");
    }
    self favoritesSave();
}

// Called at the end of menu_struct(), after every other menu exists.
buildFavoritesMenu()
{
    self add_menu("favorites", "revolt");
    // this list shrinks when a favorite is removed, so clear old rows first
    // (otherwise the removed row would still show - see M1)
    self.menu.text["favorites"] = [];
    self.menu.func["favorites"] = [];
    self.menu.arg["favorites"] = [];
    self.menu.arg2["favorites"] = [];
    self.menu.arg3["favorites"] = [];
    self.menu.toggle["favorites"] = [];
    self.menu.print["favorites"] = [];
    self.menu.favKey = [];
    favs = self.pers["favorites"];
    if(!isDefined(favs) || favs.size == 0)
    {
        self add_separator("favorites", "aim + select an option to add it");
        return;
    }
    for(f = 0; f < favs.size; f++)
    {
        parts = strTok(favs[f], "|");
        if(parts.size < 2)
            continue;
        srcMenu = parts[0];
        srcText = getSubStr(favs[f], srcMenu.size + 1, favs[f].size);
        if(!isDefined(self.menu.menuCount[srcMenu]))
            continue; // that menu doesn't exist for you (e.g. host-only, other map)
        for(i = 0; i < self.menu.menuCount[srcMenu]; i++)
        {
            if(self.menu.text[srcMenu][i] != srcText)
                continue;
            index = self.menu.menuCount["favorites"];
            self.menu.text["favorites"][index] = srcText;
            self.menu.func["favorites"][index] = self.menu.func[srcMenu][i];
            self.menu.arg["favorites"][index] = self.menu.arg[srcMenu][i];
            self.menu.arg2["favorites"][index] = self.menu.arg2[srcMenu][i];
            self.menu.arg3["favorites"][index] = self.menu.arg3[srcMenu][i];
            self.menu.toggle["favorites"][index] = self.menu.toggle[srcMenu][i];
            self.menu.print["favorites"][index] = self.menu.print[srcMenu][i];
            if(isDefined(self.menu.adjustable[srcMenu][i]))
                self.menu.adjustable["favorites"][index] = true;
            self.menu.favKey[index] = favs[f];
            self.menu.menuCount["favorites"] += 1;
            break;
        }
    }
    if(self.menu.menuCount["favorites"] == 0)
        self add_separator("favorites", "aim + select an option to add it");
}

isSeparatorRow(menu, index)
{
    return isDefined(self.menu.separator[menu]) && isDefined(self.menu.separator[menu][index]);
}

// Move the cursor in `dir` until it is on a selectable row (wraps like normal scrolling).
skipSeparators(dir)
{
    size = self.menu.text[self.menu.current].size;
    for(tries = 0; tries < size; tries++)
    {
        if(self.scroll > size - 1)
            self.scroll = 0;
        if(self.scroll < 0)
            self.scroll = size - 1;
        if(!self isSeparatorRow(self.menu.current, self.scroll))
            return;
        self.scroll += dir;
    }
}

// 4.2 value stepping helpers -------------------------------------------

// Next (dir 1) / previous (dir -1) entry of `list`, wrapping around.
// A value that isn't in the list jumps to the first entry.
revolt_stepList(list, current, dir)
{
    for(i = 0; i < list.size; i++)
    {
        if(list[i] == current)
            return list[(i + dir + list.size) % list.size];
    }
    return list[0];
}

// current +/- step inside [min, max], wrapping at both ends and snapping to
// the step grid (stops float drift such as 0.30000001).
revolt_stepRange(current, min, max, step, dir)
{
    value = current + (step * dir);
    if(value > max + (step * 0.01))
        value = min;
    else if(value < min - (step * 0.01))
        value = max;
    value = min + (int(((value - min) / step) + 0.5) * step);
    if(value > max)
        value = max;
    return value;
}

revolt_list4(a, b, c, d)
{
    list = [];
    list[0] = a; list[1] = b; list[2] = c; list[3] = d;
    return list;
}

// 4.2: a value row that d-pad left/right can step down/up. `func(dir)` gets
// dir = -1 / +1 from the d-pad, or undefined when selected (keeps the old
// select behavior). The value is shown as "< value >".
add_slider(menu, text, func, string)
{
    index = self.menu.menuCount[menu];
    self add_string(menu, text, func, "< " + string + " >");
    self.menu.adjustable[menu][index] = true;
}

add_sub(menu, text, arg, string)
{
    index = self.menu.menuCount[menu];
    self.menu.text[menu][index] = text;
    self.menu.func[menu][index] = ::_loadMenu;
    self.menu.arg[menu][index] = arg;
    self.menu.print[menu][index] = string;
    self.menu.menuCount[menu] += 1;
}

add_option(menu, text, func, arg, arg2, arg3)
{
    index = self.menu.menuCount[menu];
    self.menu.text[menu][index] = text;
    self.menu.func[menu][index] = func;
    self.menu.arg[menu][index] = arg;
    self.menu.arg2[menu][index] = arg2;
    self.menu.arg3[menu][index] = arg3;
    self.menu.menuCount[menu] += 1;
}

add_bool(menu, text, func, bool, arg, arg2, arg3)
{
    index = self.menu.menuCount[menu];
    self.menu.text[menu][index] = text;
    self.menu.func[menu][index] = func;
    self.menu.arg[menu][index] = arg;
    self.menu.arg2[menu][index] = arg2;
    self.menu.arg3[menu][index] = arg3;
    if(!isDefined(bool))
        self.menu.toggle[menu][index] = undefined;
    else
        self.menu.toggle[menu][index] = bool;
    self.menu.menuCount[menu] += 1;
}

add_string(menu, text, func, string, arg, arg2, arg3)
{
    index = self.menu.menuCount[menu];
    self.menu.text[menu][index] = text;
    self.menu.func[menu][index] = func;
    self.menu.arg[menu][index] = arg;
    self.menu.arg2[menu][index] = arg2;
    self.menu.arg3[menu][index] = arg3;
    self.menu.print[menu][index] = string;
    self.menu.menuCount[menu] += 1;
}

update_last_text()
{
    for(i = 0; i < self.menu.text[self.menu.current].size; i++){
        if(((self.scroll - self.menu.text[self.menu.current].size) + 3) == i)
            self.hud.text[i].color = self.pers["hudColor"];
        else
            self.hud.text[i].color = (1,1,1);
    }
}

open_menu(){
    if(self.menuLocked)
    {
        return;
    }
    self.menuOpen = true;
    if(self.pers["equipmentHandling"] != true)
    {
        self thread takeequiponopen();
    }
    self Render();
    if(self.coordsVisible && isDefined(self.hud.currentLocation))
    {
        self notify("stop_coords_update");
        self thread updateLocation();
    }
    self _loadMenu("revolt");
    wait .1;
}

close_menu(){
    self.menuOpen = false;
    if(self.pers["equipmentHandling"] != true)
    {
        self thread redoequiponclose();
    }
    self notify("closed");
    // 4.1: just remember the scroll position and remove the HUD. Closing used to
    // rebuild the whole menu and redraw rows right before destroying them.
    self.menu.saveScroll[self.menu.current] = self.scroll;
    self.menu.current = "closed";
    self destroy_huds();
}


createText(font, fontscale, align, relative, x, y, sort, color, alpha, text, glowAlpha, glowColor)
{
    textElem = self CreateFontString(font, fontscale);
    textElem.hideWhenInMenu = true;
    textElem.archived = true;
    textElem.sort = sort;
    textElem.alpha = alpha;
    textElem.color = color;
    textElem.foreground = true;
    if(isDefined(glowAlpha))
        textElem.glowAlpha = glowAlpha;
    if(isDefined(glowColor))
        textElem.glowColor = glowColor;
    textElem setPoint(align, relative, x, y);
    textElem SetSafeText(text);
    return textElem;
}


createRectangle(align, relative, x, y, shader, width, height, color, alpha, sort)
{
    uiElement = NewClientHudElem(self);
    uiElement.elemType = "icon";
    uiElement.children = [];
    uiElement.hideWhenInMenu = true;
    uiElement.archived = true;
    uiElement.width = width;
    uiElement.height = height;
    uiElement.align = align;
    uiElement.relative = relative;
    uiElement.xOffset = 0;
    uiElement.yOffset = 0;
    uiElement.sort = sort;
    uiElement.color = color;
    uiElement.alpha = alpha;
    uiElement.shader = shader;
    uiElement.foreground = true;
    uiElement SetParent(level.uiParent);
    uiElement SetShader(shader, width, height);
    uiElement.hidden = false;
    uiElement SetPoint(align, relative, x, y);
    return uiElement;
}

set_text(text){
    self setText(text);
}

// C1b: options that change server-wide settings, the host's own view, or run
// console commands on the host's game. Non-hosts get a message and nothing happens.
hostOnlyBlocked()
{
    if(self isHost())
        return false;
    self iPrintln("^1host only");
    return true;
}

SetPersIfUni(key, value)
{
    if(!isdefined(self.pers[key]))
     {
        self.pers[key] = value;
    }
}

SetDvarIfUni(dvar, value)
{
	if (!IsInizialized(dvar))
		setDvar(dvar, value);
}

IsInizialized(dvar)
{
	result = getDvar(dvar);
	return result != "";
}

revolt_unfreezeHumansOnSpawn()
{
    self endon("disconnect");
    level endon("game_ended");

    for (;;)
    {
        self waittill("spawned_player");

        // If something freezes everyone on spawn, run AFTER it
        wait 0.10;

        // Only enforce for real players
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
        {
            self freezeControls(false);
            self freezeControlsAllowLook(false);
        }
    }
}


/*test_menu_lines()
{
	self.hudTestText = [];

	baseY = -160;
	lineHeight = 18;

	for(i = 0; i < 11; i++)
	{
		yPos = baseY + i * lineHeight;

		self.hudTestText[i] = self createText("objective", 1.1, "CENTER", "CENTER", 0, yPos, 2, (1, 1, 1), 1, "LINE " + i);
	}
}
*/