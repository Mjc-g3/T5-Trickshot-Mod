/*
 _______  _______  _______  _______           _  _______ 
(  ____ )(  ___  )(  ___  )(  ____ \|\     /|( )(  ____ \
| (    )|| (   ) || (   ) || (    \/| )   ( ||/ | (    \/
| (____)|| |   | || (___) || |      | (___) |   | (_____ 
|     __)| |   | ||  ___  || |      |  ___  |   (_____  )
| (\ (   | |   | || (   ) || |      | (   ) |         ) |
| ) \ \__| (___) || )   ( || (____/\| )   ( |   /\____) |
|/   \__/(_______)|/     \|(_______/|/     \|   \_______)
 _______  _______           _______  _    _________      
(  ____ )(  ____ \|\     /|(  ___  )( \   \__   __/      
| (    )|| (    \/| )   ( || (   ) || (      ) (         
| (____)|| (__    | |   | || |   | || |      | |         
|     __)|  __)   ( (   ) )| |   | || |      | |         
| (\ (   | (       \ \_/ / | |   | || |      | |         
| ) \ \__| (____/\  \   /  | (___) || (____/\| |         
|/   \__/(_______/   \_/   (_______)(_______/)_(         
 _______  _______  _                                     
(       )(  ____ \( (    /||\     /|                     
| () () || (    \/|  \  ( || )   ( |                     
| || || || (__    |   \ | || |   | |                     
| |(_)| ||  __)   | (\ \) || |   | |                     
| |   | || (      | | \   || |   | |                     
| )   ( || (____/\| )  \  || (___) |                     
|/     \|(_______/|/    )_)(_______)                     
                                                         
Version: 0.0.1
Date: April 15, 2025
*/
#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility;
#include maps\mp\RevoltMenu\_revoltMenuFuncs;
#include maps\mp\RevoltMenu\_revoltStructure;
#include maps\mp\RevoltMenu\_revoltFuncs;
#include maps\mp\RevoltMenu\_revoltBots;
#include maps\mp\RevoltMenu\_revoltWeapons;
#include maps\mp\RevoltMenu\_revoltBinds;
#include maps\mp\RevoltMenu\_revoltCFG;

// =====================================================================
//  REVOLT SETTINGS  (4.4)  - edit these, then restart the map.
//  The defaults match how the mod always behaved.
// =====================================================================
revoltSettings()
{
    // Turn cheats on (sv_cheats 1). Needed by several admin options
    // (gravity, timescale, jump/ladder/fall dvars are cheat protected).
    level.revolt_forceCheats = true;

    // Frame-rate cap forced on the host (com_maxfps). 0 = don't touch it.
    level.revolt_maxFps = 57;

    // Pretend every match is ranked (xblive_rankedmatch 1, onlinegame 1,
    // xblive_privatematch 0) on each host spawn, so stats/XP count.
    level.revolt_fakeRanked = true;

    // Custom team names and icons ("revolt" / "roach x boon").
    level.revolt_teamNames = true;
    level.revolt_alliesName = "^8Bots";
    level.revolt_axisName = "^6The Boys";

    // Death barriers = the map's kill zones (e.g. falling off the map).
    //   "lowered" - moved down by revolt_deathBarrierDrop units: you fall further
    //               before dying, but you still die
    //   "removed" - moved away completely (old behavior; players and bots can
    //               end up stuck under the map)
    //   "stock"   - left as the game made them
    // The out-of-map timer kill is off unless this is "stock", so you can
    // still trickshot out of bounds.
    level.revolt_deathBarriers = "lowered";
    level.revolt_deathBarrierDrop = 500;   // game units (~12.7 m), "lowered" only

    // Safety net: anyone more than this many units below the map's lowest spawn
    // point is killed, so nobody stays stuck under the map. 0 = off.
    level.revolt_voidKillDepth = 1500;     // ~38 m

    // Bot names from storage\t5\bots.txt instead of your friends list
    // (sets sv_botUseFriendNames 0 - confirmed working from the console).
    level.revolt_customBotNames = true;

    // Bots added automatically on the host's first spawn of a match:
    // - Free-for-all: fill every open slot with bots (minus revolt_ffaKeepSlots,
    //   which leaves room for friends to join).
    // - Search & Destroy: this many bots on the enemy team.
    // - Any other mode: 1 enemy bot (the old behavior).
    // Set revolt_autoBots = false to only get the single bot like before.
    level.revolt_autoBots = true;
    level.revolt_ffaKeepSlots = 0;
    level.revolt_sdBots = 2;

    // Bots spawn frozen? false = they walk around freely; you can still freeze
    // them any time with bots menu -> "freeze all bots" (that choice then sticks
    // for respawns and new rounds until you change it).
    level.revolt_freezeBots = false;

    // Sniper shots go through every wall (trickshot menu -> sniper wallbang).
    // This is the starting value for each player; each player can toggle it.
    level.revolt_sniperWallbang = true;

    // No sniper hitmarkers: any sniper bullet hit on another player kills,
    // anywhere on the body and at any range (hitmarker aimbot/bind still work).
    level.revolt_sniperOneShot = true;

    // Menu look: default color for new players (each player can still change
    // it in menu options) and an offset to move the whole menu on screen.
    level.revolt_menuColor = (0.8705882352941176, 0.6156862745098039, 0.1725490196078431); // orange
    level.revolt_menuOffsetX = 0;   // + right, - left
    level.revolt_menuOffsetY = 0;   // + down,  - up
}

init()
{
    revoltSettings();
    if(level.revolt_customBotNames)
        setDvar("sv_botUseFriendNames", 0); // before any bot is added
    level thread onPlayerConnect();
    precacheShader("emblem_bg_cemetary");
    if(level.revolt_teamNames)
    {
        level thread TeamName1(level.revolt_alliesName);
        level thread TeamName2(level.revolt_axisName);
    }
    setdvar("didyouknow", "revolt by @stealthroachs & @47boon");
    if(level.revolt_forceCheats)
        setDvar("sv_cheats", 1);
    setDvar("sv_enableBounces", 1 );
    setDvar("killcam_final", 1);
    if(level.revolt_maxFps > 0)
        setDvar("com_maxfps", level.revolt_maxFps);
    setDvar("scr_heli_maxhealth",1);
    setDvar("scr_heli_armor", 1);
    setDvar("scr_heli_armored_maxhealth", 1);
    setDvar("scr_sd_roundswitch", 0);
    if(level.revolt_deathBarriers != "stock")
        level.player_out_of_playable_area_monitor = 0;
    if(level.revolt_voidKillDepth > 0)
        level thread revoltVoidKill();
    level.prematchPeriod = 0;
    level.result = 0;
    level.numkills = 1;
    //level.rankedMatch = true;
    //level.contractsEnabled = true;
    level.c4array = [];
    level.claymorearray = [];
    precacheItem( "scavenger_item_mp" ); 
    precacheShader( "hud_scavenger_pickup" ); 
    precacheShader("tow_overlay");
    PreCacheModel("t5_veh_rcbomb_allies");
	PreCacheModel("t5_veh_rcbomb_axis");
    precacheShader("damage_feedback");
    PrecacheShader("hud_icon_stuck_semtex");
    PrecacheShader("hud_icon_stuck_arrow");
    PrecacheShader("overlay_low_health");
    PrecacheShader("net_new_animation");
    PrecacheShader("tow_filter_overlay");
    PrecacheShader("tow_filter_overlay_no_signal"); 
    PrecacheShader("hud_icon_stuck_semtex");
    PrecacheShader("overlay_low_health");
	PrecacheVehicle("rc_car_medium_mp");
    level.revoltPadFx = LoadFX( "misc/fx_equip_tac_insert_light_grn" ); // also the launch pad marker (5.9)


    /*developer stuff
    gametype = getDvar("g_gametype");
    setDvar("scr_"+gametype+"_timelimit", "new time lol");*/
	
}

onPlayerConnect()
{
    for(;;)
    {
        level waittill("connecting", player);
        player thread revoltPlayerConnecting();
    }
}

// Per-player connect setup. Waits until the end of the frame so bots spawned by
// the menu (spawnEnemyBot / spawnFriendlyBot / auto-fill) already have
// pers["isBot"] set, then skips the human-only threads for them (T2).
// A full FFA lobby of bots used to run ~80 menu/bind/console threads per bot.
revoltPlayerConnecting()
{
    self endon("disconnect");
    waittillframeend;
    player = self;
        player thread onPlayerSpawned();
        player thread boolInit();
        player thread MapSaves();
        player thread barriers();
        if(!isDefined(player.pers["first"]))
            player.pers["first"] = 1;
        player.pers["SavingandLoading"] = true;
        if(isDefined(player.pers["isBot"]) && player.pers["isBot"])
        {
            player thread monitorPerks();
            return;
        }
        player notifyOnPlayerCommand("dpad1", "+actionslot 1");
        player notifyOnPlayerCommand("dpad2", "+actionslot 2");
        player notifyOnPlayerCommand("dpad3", "+actionslot 3");
        player notifyOnPlayerCommand("dpad4", "+actionslot 4");
        player notifyOnPlayerCommand("knife", "+melee");
        player notifyOnPlayerCommand("knife", "+melee_zoom");
        player notifyOnPlayerCommand("usereload", "+usereload");
        player notifyOnPlayerCommand("usereload", "+reload");

        player thread playerSetup();
        player thread menuinit();
        player thread bindsinit();
        player cfg_start(); // C2: once per connect (was every spawn, which stacked listeners)
        player thread changeClass();
        player thread monitorPerks();
        player thread buttonWatch();
        player thread PlayerLoop();
        player thread revoltWallbangWatch(); // 5.11 sniper wallbang (checks the toggle per shot)
}

onPlayerSpawned()
{
    self endon("disconnect");
    for(;;)
    {
        self waittill("spawned_player");
        self thread modelcfgtest();
        self thread perrounds();
        if(!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
            self thread revoltPresetOnSpawn(); // 5.17 class presets
        if(self isHost())
        {
            self.shaxTakeaway = 0;
            self.shaxCycle = 0;
            self.isNotShaxWeapon = false;
            if(self.pers["first"] == 1)
            {
                if(level.revolt_autoBots)
                    self thread revoltAutoBots(); // FFA fill / SnD bot count (settings)
                else
                    self thread spawnEnemyBot();
                self.pers["first"] = 0;
            }
            if(isDefined(self.pers["savedLocation"]))
            {
                self setOrigin(self.pers["savedLocation"]);
                self setplayerangles(self.pers["savedAngles"]);
            }
            setDvar( "killcam_final", 1);
            if(level.revolt_fakeRanked) // 4.4 setting
            {
                setDvar( "xblive_privatematch", 0);
                setDvar( "xblive_rankedmatch", 1 );
                setDvar( "onlinegame", 1 );
            }
            setDvar("timescale", 1);
            setDvar("cg_nopredict", 0);
            self thread resetFunctions();
            level thread revoltPadMonitor(); // 5.9 launch pads (once per round)
            self thread WelcomeText();
            wait 1;

            // Do NOT toggle every spawn/round.
            // Just resume the monitor if the player has it enabled.
            self notify("SaveandLoad"); // stop any previous monitor thread safely
            if (isDefined(self.pers["snlBool"]) && self.pers["snlBool"])
            self thread dosaveandload();

            // Respect saved toggles instead of forcing them (C4)
            if(self.pers["GodBool"] == true)
                self enableInvulnerability();
            else
                self disableInvulnerability();

            if(self.pers["LungeBool"] == true)
            {
                self setClientDvar("player_bayonetLaunchDebugging", "999" );
                self setClientDvar("player_meleeRange", "1" );
            }
            else
            {
                self setClientDvar("player_bayonetLaunchDebugging", "0" );
                self setClientDvar("player_meleeRange", "64" );
            }
        }
        else
        {
            // Non-host spawn. This used to loop over the whole lobby and check each
            // OTHER player's bot flag, so the spawning player ran the bot or human
            // setup once per lobby member: humans got frozen whenever a bot existed,
            // and their save-and-load bind was toggled once per human in the lobby.
            // Now it checks the spawning player and runs its setup once.
            if(isDefined(self.pers["isBot"]) && self.pers["isBot"])
            {
                // only frozen when "freeze all bots" is on (default off: bots move freely)
                if(revolt_botsFrozen())
                    self freezeControls(true);
                wait 0.05;
                self clearperks();
                self setPerk("specialty_movefaster");
                self setPerk("specialty_fallheight");
                if(isDefined(self.pers["savedLocation"]))
                {
                    self setOrigin(self.pers["savedLocation"]);
                    self setplayerangles(self.pers["savedAngles"]);
                }
            }
            else
            {
                if(isDefined(self.pers["savedLocation"]))
                {
                    self setOrigin(self.pers["savedLocation"]);
                    self setplayerangles(self.pers["savedAngles"]);
                }
                setDvar( "killcam_final", 1);
                // Same as the host: keep the player's own save-and-load setting
                // (saveandload() is a toggle and must not be called on spawn).
                self notify("SaveandLoad");
                if(isDefined(self.pers["snlBool"]) && self.pers["snlBool"])
                    self thread dosaveandload();
                self thread WelcomeText();
            }
        }
        self.matchBonus = randomIntRange(400,610);
        if(game["teamScores"]["axis"] == 3 || game["teamScores"]["allies"] == 3)
		{
			maps\mp\gametypes\_globallogic_score::resetTeamScores();
		}
    }
}

WelcomeText()
{
    PlayerName = self.name;
    self iPrintLn("welcome ^?" + PlayerName + "^7 to ^?revolt");
    self IPrintLn("Press [{+speed_throw}] + [{+melee}] To Open");
}

MapSaves()
{
    self.ExampleSaved = (108.9,0.34,-1232.75); // use the hud element or dev menu to find your coords and save them like this 
    self.ArraySaved = undefined;
    self.CrackedSaved = undefined;
    self.CrisisSaved = undefined;
    self.FiringRangeSaved = undefined;
    self.GridSaved = undefined;
    self.HanoiSaved = undefined;
    self.HavanaSaved = undefined;
    self.JungleSaved = undefined;
    self.LaunchSaved = undefined;
    self.NuketownSaved = undefined;
    self.RadiationSaved = undefined;
    self.SummitSaved = undefined;
    self.VillaSaved = undefined;
    self.WMDSaved = undefined;
    self.BerlinWallSaved = undefined;
    self.DiscoverySaved = undefined;
    self.KowloonSaved = undefined;
    self.StadiumSaved = undefined;
    self.ConvoySaved = undefined;
    self.HotelSaved = undefined;
    self.StockpileSaved1 = undefined;
    self.StockpileSaved2 = undefined;
    self.ZooSaved = undefined;
    self.DriveInSaved = undefined;
    self.HangarSaved = undefined;
    self.HazardSaved = undefined;
    self.SiloSaved = undefined;
}

boolInit()
{ 
    SetPersIfUni("AlliesRoundAmount", 1);
    SetPersIfUni("AxisRoundAmount", 1);
    SetPersIfUni("aimbotRadius", 100); 
    SetPersIfUni("aimbotDelay", 0); 
    SetPersIfUni("hitmarkerRadius", 100); 
    SetPersIfUni("hitmarkerDelay", 0);
    SetPersIfUni("aimbotToggle", false); 
    SetPersIfUni("hitmarkerToggle", false);
    SetPersIfUni("invisBool", false);
    SetPersIfUni("GodBool", true); 
    SetPersIfUni("AltTac", false);
    SetPersIfUni("AmmoBool", false);
    self.testbool = false;
    SetPersIfUni("EquipBool", false);
    SetPersIfUni("fovBool", false);
    SetPersIfUni("thirdBool", false);
    SetPersIfUni("speedBool", false);
    SetPersIfUni("movingBool", false);
    SetPersIfUni("DWeapBool", false);
    SetPersIfUni("InvisWeapBool", false);
    SetPersIfUni("RapidBool", false);
    SetPersIfUni("DropBool", false); 
    SetPersIfUni("equipAimbot", false);
    SetPersIfUni("ForgeBool", false); 
    SetPersIfUni("ForgeRad", 200);
    SetPersIfUni("AimbotWeapon", "not saved"); 
    SetPersIfUni("aimbotRadiusPrint", "100");
    SetPersIfUni("aimbotDelayPrint", "0");
    SetPersIfUni("hitmarkerWeapon", "not saved");
    SetPersIfUni("tpgBool", false);
    SetPersIfUni("snlBool", false);
    SetPersIfUni("crateTimePrint", "2000");
    SetPersIfUni("classBindBool", "<>");
    SetPersIfUni("nacModBool", "<>");
    SetPersIfUni("snacModBool", "<>");
    SetPersIfUni("instaBindBool", "<>");
    SetPersIfUni("canswapBool", "<>");
    SetPersIfUni("canzoomBool", "<>");
    SetPersIfUni("vishBool", "<>"); 
    SetPersIfUni("repeaterBindBool", "<>");
    SetPersIfUni("cowboyBool", "<>");  
    SetPersIfUni("smoothactionBool", "<>"); 
    SetPersIfUni("illReloadBool", "<>");
    SetPersIfUni("rapidFireBool", "<>");
    SetPersIfUni("scavBool2", "<>");
    SetPersIfUni("laststandBool", "<>");
    SetPersIfUni("gflipBool", "<>");  
    SetPersIfUni("triokaLBool", "<>"); 
    SetPersIfUni("LungeInstashoot", false);
    SetPersIfUni("cGunBool", "<>");  
    SetPersIfUni("dropWeapBool", "<>"); 
    SetPersIfUni("proneBool", "<>"); 
    SetPersIfUni("altSwapBool", "<>"); 
    SetPersIfUni("elevatorBool", "<>"); 
    SetPersIfUni("elevatorSpeed", 5); 
    SetPersIfUni("elevatorType", "up"); 
    SetPersIfUni("fakeCPBool", "<>");  
    SetPersIfUni("CPType", "default"); 
    SetPersIfUni("CPStreak", "radar_mp"); 
    SetPersIfUni("CPSpeed", 5);
    SetPersIfUni("wallBreachBool", "<>");  
    SetPersIfUni("blackScreenBool", "<>"); 
    SetPersIfUni("whiteScreenBool", "<>"); 
    SetPersIfUni("discoCamoBool", "<>"); 
    SetPersIfUni("shaxBool", "<>"); 
    SetPersIfUni("shaxType", "default");
    SetPersIfUni("shaxGun", "not saved");  
    SetPersIfUni("shaxSoH", false);
    SetPersIfUni("invisWeapBool", "<>");
    SetPersIfUni("damageBool", "<>"); 
    SetPersIfUni("SelfDamage", 5); 
    SetPersIfUni("semtexBool", "<>"); 
    SetPersIfUni("crossbowBool", "<>");
    SetPersIfUni("killBotWeap", "not saved");
    SetPersIfUni("killBotBool", "<>"); 
    SetPersIfUni("underbarrelBool", "<>"); 
    SetPersIfUni("GiveSniper", "l96a1_mp"); 
    SetPersIfUni("giveSniperBool", "<>");  
    SetPersIfUni("conInterBool", "<>"); 
    SetPersIfUni("streakCanswap", "radio"); 
    SetPersIfUni("streakCanBool", "<>");  
    SetPersIfUni("flashBool", "<>");
    SetPersIfUni("thirdEyeBool", "<>");
    SetPersIfUni("FHBool", false);
    SetPersIfUni("MFBool", false);
    SetPersIfUni("EABool", false);
    SetPersIfUni("scavBool", false);
    SetPersIfUni("gpsBool", false);
    SetPersIfUni("NTBool", false);
    SetPersIfUni("NNBool", false);
    SetPersIfUni("flakBool", false);
    SetPersIfUni("KSBool", false);
    SetPersIfUni("GambleBool", false);
    SetPersIfUni("SRBool", false);
    SetPersIfUni("FMRBool", false);
    SetPersIfUni("HBBool", false);
    SetPersIfUni("FWSBool", false);
    SetPersIfUni("FRBool", false); 
    SetPersIfUni("FADSBool", false); 
    SetPersIfUni("TGBool", false);
    SetPersIfUni("LSBool", false);
    SetPersIfUni("USBool", false);
    SetPersIfUni("quietBool", false);
    SetPersIfUni("LEBool", false);
    SetPersIfUni("SEEBool", false);
    SetPersIfUni("DEBool", false);
    SetPersIfUni("disarmBool", false);
    SetPersIfUni("NMBool", false);
    SetPersIfUni("ShadesBool", false);
    SetPersIfUni("SPBool", false);
    SetPersIfUni("PDBool", false);
    SetPersIfUni("FSBool", false);
    SetPersIfUni("ammoBindBool", "<>");
    SetPersIfUni("ABType", "refill");
    SetPersIfUni("BotStanceStr", "standing"); 
    SetPersIfUni("frozenbots", level.revolt_freezeBots); // default from settings (was always true)
    SetPersIfUni("LungeBool", false);
    SetPersIfUni("precamBool", false);
    SetPersIfUni("EndGameBool", false);
    SetPersIfUni("UpsideDownBool", false); 
    SetPersIfUni("malaEquip", "claymore_mp"); 
    SetPersIfUni("malaWeap", "not saved"); 
    SetPersIfUni("doingMala", false); 
    SetPersIfUni("malaTime", 0.1);
    SetPersIfUni("AfterHitWeap", "not saved");
    SetPersIfUni("AfterHitTog", false);
    SetPersIfUni("ChromaColorStr", "green");
    SetPersIfUni("ChromaColor", "0 1 0 1");
    SetPersIfUni("DoingChroma", false);
    SetPersIfUni("HideHud", false);
    SetPersIfUni("NoHud", false);
    SetPersIfUni("NoKF", false);
    SetPersIfUni("HideCross", false);
    SetPersIfUni("boltBindBool", "<>");
    self.pers["currentvelo"] = (0,0,0);
    SetPersIfUni("VeloEdit", 1);
    SetPersIfUni("velocityBindBool", "<>");
    SetPersIfUni("movementBindBool", "<>");
    SetPersIfUni("recordedOrigins", []);
    SetPersIfUni("CurMovePoint", 0);
    SetPersIfUni("Movepoints", 0);
    SetPersIfUni("plevel", 15);
    SetPersIfUni("adminGrav", 800);
    SetPersIfUni("adminTS", 1);
    SetPersIfUni("adminLadPush", 128);
    SetPersIfUni("LadSpinsBool", false);
    SetPersIfUni("adminPickupRad", 128);
    SetPersIfUni("adminFragPickupRad", 160);
    SetPersIfUni("RollBool", false);
    SetPersIfUni("ProneSpins", false);
    SetPersIfUni("ProneAH", false);
    SetPersIfUni("backSpeed", false);
    SetPersIfUni("meleeRange", false);
    SetPersIfUni("playerCard", true);
    SetPersIfUni("JumpFati", false);
    SetPersIfUni("timerPause", false);
    SetPersIfUni("HideTimer", false);
    SetPersIfUni("KillcamOp", 0.2);
    SetPersIfUni("KillcamSlowMo", "default");
    SetPersIfUni("killcamTime", 5);
    SetPersIfUni("RedroomBool", false);
    SetPersIfUni("CCType", "default");
    SetPersIfUni("nacweap1", "<>");
    SetPersIfUni("nacweap2", "<>");
    SetPersIfUni("snacweap1", "<>");
    SetPersIfUni("snacweap2", "<>");
    SetPersIfUni("instaweap1", "<>");
    SetPersIfUni("instaweap2", "<>");
    SetPersIfUni("hostmigrationBool", "<>");
    SetPersIfUni("resetBindBool", "<>"); // 5.1 practice reset
    SetPersIfUni("shotStats", false); // 5.2 shot stats
    SetPersIfUni("scorePopup", "default"); // 5.8 score popup
    SetPersIfUni("padSpeed", 800);  // 5.9 launch pads
    SetPersIfUni("padHeight", 500);
    SetPersIfUni("sniperWallbang", level.revolt_sniperWallbang); // 5.11
    SetPersIfUni("unlimitedlives", false);
    SetPersIfUni("softLands", false); 
    SetPersIfUni("repongive", false);
    SetPersIfUni("bot_noteam_looking", 0);
    SetPersIfUni("bot_team_looking", 0);
    SetPersIfUni("newgiveBool", "<>");
    SetPersIfUni("takegunBool", "<>");
    SetPersIfUni("hitmarkerBool", "<>");
    SetPersIfUni("cfglistBool", "<>");
    SetPersIfUni("novagasBool", "<>");
    SetPersIfUni("NovagasDurationPrint", "1");
    SetPersIfUni("NovagasDuration", 1); // H12: was never set
    SetPersIfUni("resetroundpers", false);
    SetPersIfUni("ResetRoundBool", false);
    SetDvarIfUni("velx", 0);
    SetDvarIfUni("vely", 0);
    SetDvarIfUni("velz", 0);
    SetDvarIfUni("weapx", 0);
    SetDvarIfUni("weapy", 0);
    SetDvarIfUni("weapz", 0);
}

TeamName1(inp)
{
    setDvar("g_TeamName_Allies", inp);
    setDvar("g_TeamIcon_Allies","rank_prestige15");
}

TeamName2(inp)
{
    setDvar("g_TeamName_Axis",inp);
    setDvar("g_TeamIcon_Axis","rank_prestige010");
}

playerSetup()
{
    setdvar("safearea_vertical",0.85);
    setdvar("safearea_adjusted_vertical",0.85);
    setdvar("safearea_horizontal",0.85);
    setdvar("safearea_adjusted_horizontal",0.85);
    setDvar("testclients_watchkillcam",0);
    setDvar("vid_xpos",0);
    setDvar("vid_ypos",0);
}

changeClass()
{
    self endon("disconnect");
    for(;;)
    {
        self waittill( "changed_class");
        self thread maps\mp\gametypes\_class::giveLoadout( self.team, self.class );
        self iprintlnbold("                                                     ");
        wait .1;
    }
}

monitorPerks()
{
    self endon("disconnect");
    for(;;)
    {
        self waittill_either( "spawned_player", "changed_class" );
        wait .5;
        if(self hasPerk( "specialty_movefaster" )) // Lightweight
        {
            self setPerk( "specialty_fallheight" );
            self setPerk( "specialty_movefaster" );
            self.pers["FHBool"] = true;
            self.pers["MFBool"] = true;
        }
        if(self hasPerk( "specialty_scavenger" )) // Scavenger
        {
            self setPerk( "specialty_extraammo" );
            self setPerk( "specialty_scavenger" );
            self.pers["EABool"] = true;
            self.pers["scavBool"] = true;
        }
        if(self hasPerk( "specialty_gpsjammer" )) // Ghost
        {
            self setPerk( "specialty_gpsjammer" );
            self setPerk( "specialty_nottargetedbyai" );
            self setPerk( "specialty_noname" );
            self.pers["gpsBool"] = true;
            self.pers["NTBool"] = true;
            self.pers["NNBool"] = true;
        }
        if(self hasPerk( "specialty_flakjacket" )) // Flak Jacket
        {
            self setPerk( "specialty_flakjacket" );
            self setPerk( "specialty_flakjacket" );
            self setPerk( "specialty_flakjacket" );
            self.pers["flakBool"] = true;
        }
        if(self hasPerk( "specialty_killstreak" )) // Hardline
        {
            self setPerk( "specialty_killstreak" );
            self setPerk( "specialty_gambler" );
            self.pers["KSBool"] = true;
            self.pers["GambleBool"] = true;
        }
        if(self hasPerk( "specialty_bulletaccuracy" )) // Steady Aim
        {
            self setPerk( "specialty_fallheight" );
            self setPerk( "specialty_sprintrecovery" );
            self setPerk( "specialty_fastmeleerecovery" );
            self.pers["FHBool"] = true;
            self.pers["SRBool"] = true;
            self.pers["FMRBool"] = true;
        }
        if(self hasPerk( "specialty_holdbreath" )) // Scout
        {
            self setPerk( "specialty_holdbreath" );
            self setPerk( "specialty_fastweaponswitch" );
            self.pers["HBBool"] = true;
            self.pers["FWSBool"] = true;
        }
        if(self hasPerk( "specialty_fastreload" )) // Sleight of Hand
        {
            self setPerk( "specialty_fastreload" );
            self setPerk( "specialty_fastads" );
            self.pers["FRBool"] = true;
            self.pers["FADSBool"] = true;
        }
        if(self hasPerk( "specialty_twoattach" )) // War Lord
        {
            self setPerk("specialty_twoattach");
            self setPerk("specialty_twogrenades");
            self.pers["TGBool"] = true;
        }
        if(self hasPerk( "specialty_longersprint" )) // Marathon
        {
            self setPerk( "specialty_longersprint" );
            self setPerk( "specialty_unlimitedsprint" );
            self.pers["LSBool"] = true;
            self.pers["USBool"] = true;
        }
        if(self hasPerk( "specialty_quieter" )) // Ninja
        {
            self setPerk( "specialty_quieter" );
            self setPerk( "specialty_loudenemies" );
            self.pers["quietBool"] = true;
            self.pers["LEBool"] = true;
        }
        if(self hasPerk( "specialty_showenemyequipment" )) // Hacker
        {
            self setPerk( "specialty_showenemyequipment" );
            self setPerk( "specialty_detectexplosive" );
            self setPerk( "specialty_disarmexplosive" );
            self setPerk( "specialty_nomotionsensor" );
            self.pers["SEEBool"] = true;
            self.pers["DEBool"] = true;
            self.pers["disarmBool"] = true;
            self.pers["NMBool"] = true;
        }
        if(self hasPerk( "specialty_gas_mask" )) // Tactical Mask
        {
            self setPerk( "specialty_shades" );
            self setPerk( "specialty_stunprotection" );
            self.pers["ShadesBool"] = true;
            self.pers["SPBool"] = true;
        }
        if(self hasPerk( "specialty_pistoldeath" )) // last chance
        {
            self setPerk( "specialty_pistoldeath" );
            self setPerk( "specialty_finalstand" );
            for(i=0;i<level.players.size;i++)
            {
                player = level.players[i]; // H11: was the whole players array
                if(isDefined(player.pers["isBot"]) && player.pers["isBot"])
                {
                    if(player.pers["team"] == self.team)
                        continue;
                    self unsetPerk( "specialty_pistoldeath" );
                    self unsetPerk( "specialty_finalstand" );
                }
            }
        }
        wait .1;
    }
}

resetFunctions()
{
    // Restores saved toggles on (re)spawn. Host only (called from onPlayerSpawned).
    // Each toggle is checked independently. Before starting a looping thread, the
    // feature's own stop notify is sent first so a respawn never runs two copies.
    // Not handled here on purpose:
    //   - save and load bind: onPlayerSpawned restarts dosaveandload itself
    //     (saveandload() is a toggle and would switch it off)
    //   - mw2 after game: perrounds() -> mw2afterfix() restarts it
    //   - god mode / knife lunge dvars: applied in onPlayerSpawned after its wait

    // aimbot (both use the "Stop_trickshot" notify)
    self notify("Stop_trickshot");
    if(self.pers["aimbotToggle"] == true)
        self thread doRadiusAimbot();
    if(self.pers["hitmarkerToggle"] == true)
        self thread HmAimbot();

    // main menu
    if(self.pers["invisBool"] == true)
        self hide();
    if(self.pers["AmmoBool"] == true)
    {
        self notify("stop_unlimitedammo");
        self thread unlimited_ammo();
    }
    if(self.pers["EquipBool"] == true)
    {
        self notify("noMoreInfEquip");
        self thread InfEquipment();
    }
    if(self.pers["movingBool"] == true)
    {
        self notify("endon_MoveGun");
        self thread movegun();
    }
    if(self.pers["RapidBool"] == true)
    {
        self notify("end_rapidfire");
        self thread rapidfire_reload();
        self setperk("specialty_fastreload");
        setdvar("perk_weapReloadMultiplier", 0.001);
    }
    if(self.pers["DropBool"] == true)
    {
        self notify("stop_drop");
        self thread dropthebase();
    }

    // teleport
    if(self.pers["tpgBool"] == true)
    {
        self notify("Stop_TP");
        self thread TeleportRun();
    }

    // spawnables
    if(self.pers["ForgeBool"] == true)
    {
        self notify("stop_forge");
        self thread forgemodeon();
    }

    // perks
    if(self.pers["FHBool"] == true)
        self setPerk("specialty_fallheight");
    if(self.pers["MFBool"] == true)
        self setPerk("specialty_movefaster");
    if(self.pers["EABool"] == true)
        self setPerk("specialty_extraammo");
    if(self.pers["scavBool"] == true)
        self setPerk("specialty_scavenger");
    if(self.pers["gpsBool"] == true)
        self setPerk("specialty_gpsjammer");
    if(self.pers["NTBool"] == true)
        self setPerk("specialty_nottargetedbyai");
    if(self.pers["NNBool"] == true)
        self setPerk("specialty_noname");
    if(self.pers["flakBool"] == true)
        self setPerk("specialty_flakjacket");
    if(self.pers["KSBool"] == true)
        self setPerk("specialty_killstreak");
    if(self.pers["GambleBool"] == true)
        self setPerk("specialty_gambler");
    if(self.pers["SRBool"] == true)
        self setPerk("specialty_sprintrecovery");
    if(self.pers["FMRBool"] == true)
        self setPerk("specialty_fastmeleerecovery");
    if(self.pers["HBBool"] == true)
        self setPerk("specialty_holdbreath");
    if(self.pers["FRBool"] == true)
        self setPerk("specialty_fastreload");
    if(self.pers["TGBool"] == true)
        self setPerk("specialty_twogrenades");
    if(self.pers["LSBool"] == true)
        self setPerk("specialty_longersprint");
    if(self.pers["USBool"] == true)
        self setPerk("specialty_unlimitedsprint");
    if(self.pers["quietBool"] == true)
        self setPerk("specialty_quieter");
    if(self.pers["LEBool"] == true)
        self setPerk("specialty_loudenemies");
    if(self.pers["SEEBool"] == true)
        self setPerk("specialty_showenemyequipment");
    if(self.pers["DEBool"] == true)
        self setPerk("specialty_detectexplosive");
    if(self.pers["disarmBool"] == true)
        self setPerk("specialty_disarmexplosive");
    if(self.pers["NMBool"] == true)
        self setPerk("specialty_nomotionsensor");
    if(self.pers["ShadesBool"] == true)
        self setPerk("specialty_shades");
    if(self.pers["SPBool"] == true)
        self setPerk("specialty_stunprotection");
    if(self.pers["PDBool"] == true)
        self setPerk("specialty_pistoldeath");
    if(self.pers["FSBool"] == true)
        self setPerk("specialty_finalstand");
    if(self.pers["FADSBool"] == true)
        self setPerk("specialty_fastads");          // was unsetPerk (typo)
    if(self.pers["FWSBool"] == true)
        self setPerk("specialty_fastweaponswitch"); // was specialty_fastads (typo)

    // trickshot
    if(self.pers["UpsideDownBool"] == true)
        self setPlayerAngles(self.angles + (0, 0, 180));
    if(self.pers["doingMala"] == true)
        self startMala(); // H8: rmala comes back each round
    if(self.pers["AfterHitWeap"] != "not saved")
    {
        self notify("afterhit");
        self thread doAfterHit(self.pers["AfterHitWeap"]);
    }

    // admin
    if(self.pers["ProneAH"] == true)
    {
        self notify("stop_proning");
        self thread WaitToProne();
    }
    if(self.pers["adminGrav"] != 800)
    {
        gravity = (getDvarInt("bg_gravity"));
        setDvar("bg_gravity", gravity);
    }
}


perrounds()
{
    if(isDefined(self.pers["resetroundpers"]) && self.pers["resetroundpers"] == true)
    {
        self thread ResetRounds();
    }
    self thread botlookfix();
    self thread mw2afterfix();
    self thread BotSetStanceOnRoundStart();
}

buttonWatch()
{
    self endon("disconnect");
	for(;;)
	{
        if(self meleebuttonpressed())
        {
            self notify("knife5");
            //self iprintln("MELEE");
            wait 0.05;
        }
        if(self usebuttonpressed() || self changeseatbuttonpressed())
        {
            self notify("usereload6");
            //self iprintln("USE");
            wait 0.05;
        }
		wait 0.05;
	}
}

barriers()
{
	// cleanup: only needs to run once per round, not once per connecting player
	if(isDefined(level.revoltBarriersDone))
		return;
	if(level.revolt_deathBarriers == "stock") // settings block
		return;
	level.revoltBarriersDone = true;

	// "lowered" only lowers kill zones that sit BELOW the map (their centre is
	// lower than the lowest spawn point): those catch players who fall off.
	// Kill zones at or above map level (out-of-bounds walls, zones above
	// roofs) are removed like before - lowering those dropped them onto the
	// spawns and caused a death loop (MOD_TRIGGER_HURT on every respawn).
	floorZ = undefined;
	if(level.revolt_deathBarriers == "lowered")
		floorZ = revoltLowestSpawnZ();
	if(isDefined(floorZ))
		logPrint("REVOLT barriers: mode lowered, lowest spawn z " + floorZ + ", drop " + level.revolt_deathBarrierDrop + "\n");
	else
		logPrint("REVOLT barriers: mode " + level.revolt_deathBarriers + " (no spawn height, removing all)\n");

	lowered = 0;
	removed = 0;
	ents = getEntArray();
	for ( index = 0; index < ents.size; index++ )
	{
		if(!isSubStr(ents[index].classname, "trigger_hurt"))
			continue;
		before = ents[index].origin;
		if(isDefined(floorZ) && before[2] < floorZ)
		{
			ents[index].origin = before - (0, 0, level.revolt_deathBarrierDrop);
			lowered++;
			logPrint("REVOLT barrier lowered: " + before + "\n");
		}
		else
		{
			ents[index].origin = (0, 0, 9999999);
			removed++;
			logPrint("REVOLT barrier removed: " + before + "\n");
		}
    }
	logPrint("REVOLT barriers: " + lowered + " lowered, " + removed + " removed\n");
}

// Safety net under the map (settings: revolt_voidKillDepth). Kills anyone who
// falls more than that far below the lowest spawn point, so players and bots
// can't get stuck under the map. Skips players in UFO mode.
revoltVoidKill()
{
	level endon("game_ended");
	wait 1; // spawn points are set up during the first frames
	floorZ = revoltLowestSpawnZ();
	if(!isDefined(floorZ))
		return;
	killZ = floorZ - level.revolt_voidKillDepth;
	for(;;)
	{
		for(i = 0; i < level.players.size; i++)
		{
			p = level.players[i];
			if(!isAlive(p) || p.sessionstate != "playing")
				continue;
			if(isDefined(p.ufomode) && p.ufomode == 1)
				continue;
			if(p.origin[2] < killZ)
				p suicide();
		}
		wait 0.5;
	}
}

// Lowest z of any MP spawn point on the map, or undefined if none are found.
revoltLowestSpawnZ()
{
	classnames = [];
	classnames[classnames.size] = "mp_dm_spawn";
	classnames[classnames.size] = "mp_tdm_spawn";
	classnames[classnames.size] = "mp_tdm_spawn_allies_start";
	classnames[classnames.size] = "mp_tdm_spawn_axis_start";
	classnames[classnames.size] = "mp_sd_spawn_attacker";
	classnames[classnames.size] = "mp_sd_spawn_defender";
	lowest = undefined;
	for(c = 0; c < classnames.size; c++)
	{
		spawns = getEntArray(classnames[c], "classname");
		for(s = 0; s < spawns.size; s++)
		{
			if(!isDefined(lowest) || spawns[s].origin[2] < lowest)
				lowest = spawns[s].origin[2];
		}
	}
	return lowest;
}

PlayerLoop()
{
    self endon("disconnect"); // cleanup: loop used to keep running after the player left
    for(;;)
    {
        self SetMoveSpeedScale( 1 );
		wait 0.1;
    }
}