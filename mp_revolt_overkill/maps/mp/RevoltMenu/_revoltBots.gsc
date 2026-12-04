#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility;
#include maps\mp\RevoltMenu\_revoltMenuFuncs;
#include maps\mp\RevoltMenu\_revoltStructure;
#include maps\mp\RevoltMenu\_revoltFuncs;
#include maps\mp\gametypes\_clientids;

spawnEnemyBot()
{
    if(!isDefined(revolt_addBot(getOtherTeam(self.pers["team"]))))
        self iprintln("^1no free slot for a bot");
}

spawnFriendlyBot()
{
    if(!isDefined(revolt_addBot(self.pers["team"])))
        self iprintln("^1no free slot for a bot");
}

// Adds one bot on `team`. Returns the bot, or undefined when the server is full
// (addtestclient() fails). pers["isBot"] is set in the same frame, so the
// connect code knows to skip the human-only threads.
revolt_addBot(team)
{
    bot = addtestclient();
    if(!isDefined(bot))
        return undefined;
    bot.pers["isBot"] = true;
    bot thread revolt_freezeBotOnSpawn();
    bot thread maps\mp\gametypes\_bot::bot_spawn_think(team);
    bot thread modelcfgtest();
    bot thread revolt_botLoadout();
    return bot;
}

revolt_botLoadout()
{
    self endon("disconnect");
    wait 0.2;
    self setRank(49,15);
    wait 0.6;
    self takeAllWeapons();
    self giveweapon("rottweil72_mp");
    self switchToWeapon("rottweil72_mp");
    self.CurStance = "standing";
}

// Host's first spawn of a match (settings: revolt_autoBots, revolt_ffaKeepSlots,
// revolt_sdBots). FFA: fill every free slot. SnD: top the enemy team up to
// revolt_sdBots. Other modes: one enemy bot, like before.
revoltAutoBots()
{
    self endon("disconnect");
    gametype = getDvar("g_gametype");
    enemyTeam = getOtherTeam(self.pers["team"]);

    if(gametype == "dm")
    {
        maxClients = getDvarInt("sv_maxclients");
        if(maxClients <= 0)
            maxClients = 18;
        free = maxClients - level.players.size - level.revolt_ffaKeepSlots;
        added = 0;
        for(i = 0; i < free; i++)
        {
            if(!isDefined(revolt_addBot(enemyTeam)))
                break; // server full
            added++;
            wait 0.25;
        }
        self iprintln("^?" + added + "^7 bots added");
    }
    else if(gametype == "sd")
    {
        have = 0;
        for(i = 0; i < level.players.size; i++)
        {
            p = level.players[i];
            if(isDefined(p.pers["isBot"]) && p.pers["isBot"] && isDefined(p.pers["team"]) && p.pers["team"] == enemyTeam)
                have++;
        }
        for(i = have; i < level.revolt_sdBots; i++)
        {
            if(!isDefined(revolt_addBot(enemyTeam)))
                break;
            wait 0.25;
        }
    }
    else
        self spawnEnemyBot();
}

freezeAllBots()
{
    players = level.players;

    if (self.pers["frozenbots"] == false)
    {
        for (i = 0; i < players.size; i++)
        {
            player = players[i];
            if (isDefined(player.pers["isBot"]) && player.pers["isBot"])
                player freezeControls(true);

            wait 0.025;
        }

        self.pers["frozenbots"] = true;
        level.freeze_bots_on_spawn = true; // keep bots frozen when they respawn
        self iprintln("bots ^?frozen");
    }
    else
    {
        for (i = 0; i < players.size; i++)
        {
            player = players[i];
            if (isDefined(player.pers["isBot"]) && player.pers["isBot"])
                player freezeControls(false);
        }

        self.pers["frozenbots"] = false;
        level.freeze_bots_on_spawn = false; // allow bots to respawn unfrozen
        self iprintln("bots ^?unfrozen");
    }
}


TeleportAllBots()
{
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {   
        player = players[i];
        if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
        {
            player setorigin(bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 1000000, 0, self)["position"]);

        }
    }
}

BotSpawns()
{
    self endon ("disconnect");
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];
        if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
        {
            player.pers["savedLocation"] = player.origin;
            player.pers["savedAngles"] = player.angles;
            self iprintln("bot location saved ^?" + player.pers["savedLocation"]);
        }
    }
}

kickAllBots()
{
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];    
        if(IsDefined(player.pers[ "isBot" ]) && player.pers["isBot"])
        {   
            kick( player getEntityNumber());
        }
    }  
}

MakeAllBotsLookAtYou()
{
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {   
        player = players[i];
        if(isDefined(player.pers["isBot"]) && player.pers["isBot"])
        {
            player setplayerangles(VectorToAngles((self.origin + (0,0,30)) - (player getTagOrigin("j_head"))));

        }
    }
}

BotChangeStance()
{
    if(self.pers["BotStanceStr"] == "standing")
    {
        players = level.players;
        for ( i = 0; i < players.size; i++ )
        {   
            player = players[i];
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
            {
                player setstance("crouch");
            }
        }
        self.pers["BotStanceStr"] = "crouch";
    }
    else if(self.pers["BotStanceStr"] == "crouch")
    {
        players = level.players;
        for ( i = 0; i < players.size; i++ )
        {   
            player = players[i];
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
            {
                player setstance("prone");
            }
        }
        self.pers["BotStanceStr"] = "prone";
    }
    else if(self.pers["BotStanceStr"] == "prone")
    {
        players = level.players;
        for ( i = 0; i < players.size; i++ )
        {   
            player = players[i];
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
            {
                player setstance("stand");
            }
        }
        self.pers["BotStanceStr"] = "standing";
    }
}

BotSetStanceOnRoundStart() 
{
    if(isDefined(self.pers["BotStanceStr"]) && self.pers["BotStanceStr"] != "")
    {
    wait 1; // Keep 2-second delay as you tested

        players = level.players;
        for ( i = 0; i < players.size; i++ )
        {   
            player = players[i];
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
            {
                player setstance(self.pers["BotStanceStr"]);
            }
        }   
    }
}

GetBotLocation()
{
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {
        player = players[i];
        if(isDefined(player.pers["isBot"])&& player.pers["isBot"])
        {
            self iPrintLn("^?" + player getOrigin());
        }
    }
}


modelcfgtest()
{
    // Ensure team is defined; default to "allies" if undefined
    if(!isDefined(self.pers["team"]) || (self.pers["team"] != "allies" && self.pers["team"] != "axis"))
    {
        self.pers["team"] = "allies";
        self.team = "allies"; // Sync team properties
    }
    // Set body type
    self.cac_body_type = "standard_mp";
    // Apply faction-specific model adjustments
    if(isDefined(game["cac_faction_allies"]) && game["cac_faction_allies"] == "cub_rebels" && self.pers["team"] == "allies")
    {
        self.cac_body_type = "standard_mp"; // Use a different model for cub_rebels
    }
    // Set head and hat
    self.cac_head_type = self maps\mp\gametypes\_armor::get_default_head();
    self.cac_hat_type = "none";
    // Calculate and apply render options (minimized for performance)
    playerRenderOptions = self calcPlayerOptions(1, 1);
    self SetPlayerRenderOptions(int(playerRenderOptions));
    // Apply model
    self maps\mp\gametypes\_armor::set_player_model();
    // Keep print text as requested
    //self iprintln("changed");
}

telePlayer(player)
{
    player setorigin(bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 1000000, 0, self)["position"]);
}

revivePlayer(player)
{
    if (!isAlive(player))
    {
        if (!isDefined(player.pers["class"]))
        {
            player.pers["class"] = "CLASS_CUSTOM1";
            player.class = player.pers["class"];
            player maps\mp\gametypes\_class::setClass(player.pers["class"]);
        }
        
        if (player.hasSpawned)
        {
            player.pers["lives"]++;
        }
        else 
        {
            player.hasSpawned = true;
        }

        if (player.sessionstate != "playing")
        {
            player.sessionstate = "playing";
        }
        
        player thread [[level.spawnClient]]();
        player thread modelcfgtest();
        self iprintln(player.name + " ^?revived");
        wait 0.3;
        player takeAllWeapons();
        player giveweapon("rottweil72_mp");
        player switchToWeapon("rottweil72_mp");
        player.CurStance = "standing";
    }
}

freezeClient(player)
{
    // H4: frozen state is stored on the target, so each player toggles on its own
    // (it used to be stored on the host, shared by every target).
    if(!isDefined(player))
        return;
    if(!isDefined(player.revoltFrozen) || !player.revoltFrozen)
    {
        player freezeControls(true);
        player.revoltFrozen = true;
        self iprintln(player.name + " ^?frozen");
    }
    else
    {
        player freezeControls(false);
        player.revoltFrozen = false;
        self iprintln(player.name + " ^?unfrozen");
    }
}

SpawnSavePlayer(player)
{
    player.pers["savedLocation"] = player.origin;
    player.pers["savedAngles"] = player.angles;
    self iprintln("bot location saved ^?" + player.pers["savedLocation"]);
}

CyclePlayerStance(player)
{
    // H5: only the chosen player changes stance (it used to change every bot).
    if(!isDefined(player))
        return;
    if(!isDefined(player.CurStance))
        player.CurStance = "standing";

    if(player.CurStance == "standing")
    {
        player setstance("crouch");
        player.CurStance = "crouch";
    }
    else if(player.CurStance == "crouch")
    {
        player setstance("prone");
        player.CurStance = "prone";
    }
    else
    {
        player setstance("stand");
        player.CurStance = "standing";
    }
    self iprintln(player.name + " stance: ^?" + player.CurStance);
}

movePlayerN(player)
{
    NewOrigin = player.origin + (0,1,0);
    player setorigin(NewOrigin);
}

movePlayerS(player)
{
    NewOrigin = player.origin + (0,-1,0);
    player setorigin(NewOrigin);
}

movePlayerE(player)
{
    NewOrigin = player.origin + (1,0,0);
    player setorigin(NewOrigin);
}

movePlayerW(player)
{
    NewOrigin = player.origin + (-1,0,0);
    player setorigin(NewOrigin);
}

killPlayer(player)
{
    player suicide();
}

kickPlayer(player)
{
    kick( player getEntityNumber());
}




botalwayslookinnoteam(t)
{

    if(t == "noteam")
    {
        if(self.pers["bot_noteam_looking"] == 0)
        {
            self.pers["bot_noteam_looking"] = 1;
            self thread botalwayslook(t);
        }
        else
        {
            self.pers["bot_noteam_looking"] = 0;
        }
    }
    else
    {
        if(self.pers["bot_team_looking"] == 0)
        {
            self.pers["bot_team_looking"] = 1;
            self thread botalwayslook(t);
        }
        else if(self.pers["bot_team_looking"] == 1 )
        {
            self.pers["bot_team_looking"] = 0;
        }
    }
}

botalwayslook(t)
{
    team = self.pers["team"];
    players = level.players;
    for ( i = 0; i < players.size; i++ )
    {   
        player = players[i];
        if(t == "noteam")
        {
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"] && player.pers["team"] != team)
            {
                while(self.pers["bot_noteam_looking"] == 1)
                {
                    newang = VectorToAngles((self.origin + (0,0,30)) - (player getTagOrigin("j_head")));
                    player setplayerangles(newang);
                    player savebotpos(player, newang);
                    wait 0.05;
                }
            }
        }
        else
        {
            if(isDefined(player.pers["isBot"])&& player.pers["isBot"] && player.pers["team"] == team)
            {
                while(self.pers["bot_team_looking"] == 1)
                {
                    newang = VectorToAngles((self.origin + (0,0,30)) - (player getTagOrigin("j_head")));
                    player setplayerangles(newang);
                    player savebotpos(player, newang);
                    wait 0.05;
                }
            }
        }
    }
}

savebotpos(player, angles, both)
{
    if(!isDefined(angles))
        player.pers["botLocation"] = player getOrigin(); 
    else if(isDefined(angles))
        player.pers["location_angles"] = angles;
    else
    {
        player.pers["location_angles"] = angles;
        player.pers["botLocation"] = player getOrigin(); 

    }    
} 

botlookfix()
{
    self thread botalwayslookinnoteam();
    wait 0.25;
    self thread botalwayslookinnoteam();
}

// =========================================================
// Spawn-freeze fix:
// - Humans: always unfreeze on spawn
// - Bots: freeze on spawn (only if level.freeze_bots_on_spawn is true)
// =========================================================

freezeFixInit()
{
    if (isDefined(level._revolt_freezeFixInit))
        return;

    level._revolt_freezeFixInit = true;

    // default behavior: bots frozen on spawn
    if (!isDefined(level.freeze_bots_on_spawn))
        level.freeze_bots_on_spawn = true;

    level thread freezeFix_onConnect();
}

freezeFix_onConnect()
{
    for (;;)
    {
        level waittill("connected", player);
        if (!isDefined(player))
            continue;

        player thread freezeFix_watchSpawn();
    }
}

freezeFix_watchSpawn()
{
    self endon("disconnect");
    level endon("game_ended");

    for (;;)
    {
        self waittill("spawned_player");

        // Always ensure real players can move
        if (!isDefined(self.pers["isBot"]) || !self.pers["isBot"])
        {
            self freezeControls(false);
            self freezeControlsAllowLook(false);
            continue;
        }

        // Bots: freeze on spawn (if enabled)
        if (isDefined(level.freeze_bots_on_spawn) && level.freeze_bots_on_spawn)
        {
            wait 0.05; // small delay helps after spawnClient()
            self freezeControls(true);
        }
    }
}

revolt_freezeBotOnSpawn()
{
    self endon("disconnect");
    level endon("game_ended");

    for (;;)
    {
        self waittill("spawned_player");
        wait 0.05;

        if (isDefined(self.pers["isBot"]) && self.pers["isBot"] && revolt_botsFrozen())
            self freezeControls(true);
    }
}

// Should bots be frozen? Follows the host's "freeze all bots" toggle (bots menu),
// which defaults to the revolt_freezeBots setting (false = bots move freely).
revolt_botsFrozen()
{
    for (i = 0; i < level.players.size; i++)
    {
        p = level.players[i];
        if (p isHost() && isDefined(p.pers["frozenbots"]))
            return p.pers["frozenbots"];
    }
    if (isDefined(level.revolt_freezeBots))
        return level.revolt_freezeBots;
    return false;
}


sniperTrickshotAimbot(player)
{
    // H6: toggles a sniper trickshot aimbot for the CHOSEN player (it used to run
    // on the host, ignore the choice, and add another endless thread every click).
    if(!isDefined(player))
        return;
    player notify("end_player_sniper_trickshot_aimbot");
    if(isDefined(player.revoltTSAimbot) && player.revoltTSAimbot)
    {
        player.revoltTSAimbot = false;
        self iprintln(player.name + " trickshot aimbot ^?off");
        return;
    }
    player.revoltTSAimbot = true;
    player thread sniperTrickshotAimbotLoop();
    self iprintln(player.name + " trickshot aimbot ^?on");
}

sniperTrickshotAimbotLoop()
{
    self endon("disconnect");
    self endon("end_player_sniper_trickshot_aimbot");
    for (;;)
    {
        self waittill("weapon_fired");
        weapon = self getCurrentWeapon();
        if(!isSniper(weapon))
            continue;
        start = self getTagOrigin("j_head");
        end = start + anglesToForward(self getPlayerAngles()) * 1000000; // was missing "start +"
        destination = bulletTrace(start, end, true, self)["position"];
        for (i = 0; i < level.players.size; i++)
        {
            target = level.players[i];
            if(target == self || !isAlive(target))
                continue;
            if(level.teamBased && target.pers["team"] == self.pers["team"])
                continue;
            if(distance(target.origin, destination) < 600)
                target thread [[level.callbackPlayerDamage]](self, self, 2147483600, 8, "MOD_RIFLE_BULLET", weapon, (0, 0, 0), (0, 0, 0), "pelvis", 0);
        }
    }
}
