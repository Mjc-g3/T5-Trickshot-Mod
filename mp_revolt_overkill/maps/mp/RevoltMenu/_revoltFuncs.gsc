#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;
#include common_scripts\utility;
#include maps\mp\RevoltMenu\_revoltMenuFuncs;
#include maps\mp\RevoltMenu\_revoltStructure;
#include maps\mp\RevoltMenu\_revoltWeapons;
#include maps\mp\gametypes\_clientids;
#include maps\mp\RevoltMenu\_revoltBinds;
#include maps\mp\gametypes\_globallogic_player;

test()
{
    iPrintLn("KILL YOURSELF");
}
// main menu

ToggleGod()
{   
    if( self.pers["GodBool"] == false )
    {
        self enableInvulnerability();
        self.pers["GodBool"] = !self.pers["GodBool"];
    }
    else if( self.pers["GodBool"] == true )
    {  
        self disableInvulnerability();
        self.pers["GodBool"] = !self.pers["GodBool"];
    }
}

toggle_invs()
{
    if(self.pers["invisBool"]==false)
    {
        
        self hide();
        self.pers["invisBool"] = !self.pers["invisBool"];
    }
   else if( self.pers["invisBool"] == true )
    {
        self show();
        self.pers["invisBool"] = !self.pers["invisBool"];
        
    }
}

ToggleNoclip()
{
    if(self.ufomode == 0)
    {
        self iprintln("press [{+speed_throw}] to go upwards");
        self iprintln("press [{+attack}] to go down");
        self iprintln("press [{+smoke}] to go where you're looking");
        self iprintln("press [{+melee}] to get out of ufo");
        self thread noclip();
        self.ufomode = 1;
    }
}

noclip()
{
    self endon("stop_noclip");
    self endon("disconnect");
    self.noclipobj = spawn("script_origin", self.origin);
    self.noclipobj.angles = self.angles;
    self linkto(self.noclipobj);
    self disableweapons();
    for(;;)
    {
        if(self secondaryoffhandbuttonpressed() && self.ufomode == 1) 
        {
            noclipAngles = anglesToForward(self getPlayerAngles());
            move = vectorscale(noclipAngles, 50);
            movePos = self.origin + move;
            self.noclipobj.origin = movePos;
        }
        if(self meleebuttonpressed() && self.ufomode == 1)
        {
            self enableweapons();
            self iprintln("ufo off");
            self unlink();
            self.noclipobj delete();
            self.ufomode = 0;
            self notify("stop_noclip");
        }
        if(self adsButtonPressed() && self.ufomode == 1)
        {
            self.UpUFO = self.noclipobj.origin;
            self.noclipobj.origin = self.UpUFO + (0,0,20);
        }
        if(self attackbuttonpressed() && self.ufomode == 1)
        {
            self.UpUFO = self.noclipobj.origin;
            self.noclipobj.origin = self.UpUFO + (0,0,-20);
        }
        wait .1;
    }
}

vectorscale(vec, scale)
{
    vec = (vec[0] * scale,vec[1] * scale,vec[2] * scale);
    return vec;
}

ToggleAmmo()
{
    if(self.pers["AmmoBool"]==false)
    {
      self.pers["AmmoBool"] = !self.pers["AmmoBool"];
      self thread unlimited_ammo();
    }
    else if( self.pers["AmmoBool"] == true )
    {
      self.pers["AmmoBool"] = !self.pers["AmmoBool"];
      self notify("stop_unlimitedammo");
    }
}

unlimited_ammo()
{
    self endon("stop_unlimitedammo");
    self endon("death");
    ///self iPrintLn("a");
    for(;;)
    {
        currentWeapon = self getcurrentweapon();
        if ( currentWeapon != "none" )
        {
            self setweaponammoclip( currentWeapon, weaponclipsize(currentWeapon) );
            self givemaxammo( currentWeapon );
        }
        currentoffhand = self getcurrentoffhand();
        if ( currentoffhand != "none" )
        {
            self givemaxammo( currentoffhand );
        }
        wait .1;
    }
}

ToggleInfEquipment()
{
    if(self.pers["EquipBool"]==false)
    {
        self.pers["EquipBool"] = !self.pers["EquipBool"];
        self thread InfEquipment();
    }
    else if( self.pers["EquipBool"] == true )
    {
        self.pers["EquipBool"] = !self.pers["EquipBool"];
        self notify("noMoreInfEquip");
        
    }
}
 
InfEquipment()
{
    self endon("noMoreInfEquip");
    for(;;)
    {
        wait 0.1;
        currentoffhand = self getcurrentoffhand();
        if ( currentoffhand != "none" )
            self givemaxammo( currentoffhand );
    }
}

ToggleFOV()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["fovBool"]==false)
    {
        self.pers["fovBool"] = !self.pers["fovBool"];
        setDvar("cg_fov", "75");
    }
    else if( self.pers["fovBool"] == true )
    {
        self.pers["fovBool"] = !self.pers["fovBool"];
        setDvar("cg_fov", "65");
    }
}

Third()
{
    if(self.pers["thirdBool"]==false)
    {
        self.pers["thirdBool"] = !self.pers["thirdBool"];
        self setClientDvar( "cg_thirdPerson", "1" );
        self setClientDvar( "cg_thirdPersonRange", "250" );
    }
    else if( self.pers["thirdBool"] == true )
    {
        self.pers["thirdBool"] = !self.pers["thirdBool"];
        self setClientDvar( "cg_thirdPerson", "0" );
    }
}

superSpeed()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["speedBool"]==false)
    {
    
        self.pers["speedBool"] = !self.pers["speedBool"];
        setDvar("g_speed", "700");
    }
    else if( self.pers["speedBool"] == true )
    {
    
        self.pers["speedBool"] = !self.pers["speedBool"];
        setDvar("g_speed", "190");
    }
}

togglemovinggun()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["movingBool"]==false)
    {
        self.pers["movingBool"] = !self.pers["movingBool"];
        self thread movegun();
    }
    else if( self.pers["movingBool"] == true )
    {
        self.pers["movingBool"] = !self.pers["movingBool"];
        self notify( "endon_MoveGun" );
        setdvar( "cg_gun_y", 0 );
        setdvar( "cg_gun_x", 0 );
    }
}

movegun()
{
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "endon_MoveGun" );
    self endon( "NewSetActivate" );
    setdvar( "cg_gun_y", 0 );
    setdvar( "cg_gun_x", 10 );
    i = -30;
    for(;;)
    {
        i++;
        setdvar( "cg_gun_y", i );
        if( getdvar( "cg_gun_y" ) == "30" )
        {
            i = -30;
        }
        wait 0.1;
    }
}

disableWeapon()
{
    if(self.pers["DWeapBool"] == false)
    {
        self disableWeapons();
        self.pers["DWeapBool"] = !self.pers["DWeapBool"];
    }
    else if( self.pers["DWeapBool"] == true )
    {
        self enableWeapons();
        self.pers["DWeapBool"] = !self.pers["DWeapBool"];
    }
}

takegun()
{
    x = self GetCurrentWeapon();
    self TakeWeapon(x);
}

nogunC()
{
    if(self.pers["InvisWeapBool"] == false)
    {
        self.pers["InvisWeapBool"] = !self.pers["InvisWeapBool"];
        self setClientDvar( "cg_drawgun", 0 );
    }
    else if( self.pers["InvisWeapBool"] == true )
    {
        self.pers["InvisWeapBool"] = !self.pers["InvisWeapBool"];
        self setClientDvar( "cg_drawgun", 1 );
    }
}

RapidFire()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["RapidBool"] == false)
    {
        wait 0.04;
        self thread rapidfire_reload();
        self setperk( "specialty_fastreload" );
        setdvar( "perk_weapReloadMultiplier", 0.001 );
        self.pers["RapidBool"] = !self.pers["RapidBool"];
    }
    else if( self.pers["RapidBool"] == true )
    {
        setDvar("perk_weapReloadMultiplier",0.5);
        self.pers["RapidBool"] = !self.pers["RapidBool"];
        self notify("end_rapidfire");
    }
}

rapidfire_reload()
{
    self endon("end_rapidfire");
    self endon("disconnect");
    level endon("game_ended");
    for(;;)
    {
        self waittill( "weapon_fired" );
        waittillframeend;
        weapon = self getcurrentweapon();
        self setweaponammoclip(weapon, weaponclipsize(weapon));
        self givemaxammo(weapon);

    }
}

autodropshot()
{
    if( self.pers["DropBool"] == false )
    {
        self thread dropthebase();
        self.pers["DropBool"] = !self.pers["DropBool"];
    }
    else if( self.pers["DropBool"] == true )
    {
        self notify( "stop_drop" );
        self.pers["DropBool"] = !self.pers["DropBool"];
    }
}

dropthebase()
{
    self endon( "disconnect" );
    self endon( "stop_drop" );
    for(;;)
    {
        self waittill( "weapon_fired" );
        self setstance( "prone" );
    }
}

KYS()
{
    self suicide();
}

// aimbot

ToggleAimbot()
{
    if(self.pers["aimbotToggle"] == false)
    {
        self.pers["aimbotToggle"] = !self.pers["aimbotToggle"];
        self thread doRadiusAimbot();
    }
    else if( self.pers["aimbotToggle"] == true )
    {
        self.pers["aimbotToggle"] = !self.pers["aimbotToggle"];
        self notify("Stop_trickshot");
    }
}

doRadiusAimbot()
{
    self endon("disconnect");
    self endon("Stop_trickshot");
    while(self.pers["aimbotToggle"] == 1)
    {   
        self waittill( "weapon_fired" );
        forward = self getTagOrigin("j_head");
        end = self thread vector_scal(anglestoforward(self getPlayerAngles()), 100000);
        bulletImpact = BulletTrace( forward, end, 0, self )[ "position" ];
        for(i=0;i<level.players.size;i++)
        {
            if(isDefined(self.pers["AimbotWeapon"]) && self getcurrentweapon() == self.pers["AimbotWeapon"])
            {
                player = level.players[i];
                playerorigin = player getorigin();
                if(level.teamBased && self.pers["team"] == level.players[i].pers["team"] && level.players[i] && level.players[i] == self)
                    continue;

                if(distance(bulletImpact, playerorigin) < self.pers["aimbotRadius"] && isAlive(level.players[i]))
                {
                    if(isDefined(self.pers["aimbotDelay"]))
                        wait (self.pers["aimbotDelay"]);
                    level.players[i] thread [[level.callbackPlayerDamage]]( self, self, 1000, 8, "MOD_RIFLE_BULLET", self getCurrentWeapon(), (0,0,0), (0,0,0), "body", 0 );
                }
            }
            if(!isDefined(self.pers["AimbotWeapon"]))
            {
                player = level.players[i];
                playerorigin = player getorigin();
                if(level.teamBased && self.pers["team"] == level.players[i].pers["team"] && level.players[i] && level.players[i] == self)
                    continue;

                if(distance(bulletImpact, playerorigin) < self.pers["aimbotRadius"] && isAlive(level.players[i]))
                {
                    if(isDefined(self.pers["aimbotDelay"]))
                        wait (self.pers["aimbotDelay"]);
                    level.players[i] thread [[level.callbackPlayerDamage]]( self, self, 1000, 8, "MOD_RIFLE_BULLET", self getCurrentWeapon(), (0,0,0), (0,0,0), "body", 0 );
                }
            }
        }
    wait .1;    
    }
}

AimbotWeapon()
{
    if(self.pers["AimbotWeapon"] == "not saved")
    {
        self.SavedAimWeap = self getCurrentWeapon();
        self.pers["AimbotWeapon"] = self.SavedAimWeap;
    }
    else if (self.pers["AimbotWeapon"] != "not saved")
    {
        self.pers["AimbotWeapon"] = "not saved";
    }
}

aimbotRadius(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["aimbotRadius"] = revolt_stepList(revolt_list4(100, 500, 1500, 5000), self.pers["aimbotRadius"], dir);
    self.pers["aimbotRadiusPrint"] = "" + self.pers["aimbotRadius"];
}

aimbotDelay(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["aimbotDelay"] = revolt_stepRange(self.pers["aimbotDelay"], 0, 0.5, 0.1, dir);
    self.pers["aimbotDelayPrint"] = "" + self.pers["aimbotDelay"];
}


hitmarkerAimbot()
{
    if(self.pers["hitmarkerToggle"] == false)
    {
        self.pers["hitmarkerToggle"] = !self.pers["hitmarkerToggle"];
        self thread HmAimbot();
    }
    else if( self.pers["hitmarkerToggle"] == true )
    {
        self.pers["hitmarkerToggle"] = !self.pers["hitmarkerToggle"];
        self notify("Stop_trickshot");
    }
}

HmAimbot()
{
    self endon("disconnect");
    self endon("Stop_trickshot");
    while(self.pers["hitmarkerToggle"] == true)
    {   
        self waittill( "weapon_fired" );
        forward = self getTagOrigin("j_head");
        end = self thread vector_scal(anglestoforward(self getPlayerAngles()), 100000);
        bulletImpact = BulletTrace( forward, end, 0, self )[ "position" ];
        for(i=0;i<level.players.size;i++)
        {
            if(isDefined(self.pers["hitmarkerWeapon"]) && self getcurrentweapon() == self.pers["hitmarkerWeapon"])
            {
                player = level.players[i];
                playerorigin = player getorigin();
                if(level.teamBased && self.pers["team"] == level.players[i].pers["team"] && level.players[i] && level.players[i] == self)
                    continue;

                if(distance(bulletImpact, playerorigin) < self.pers["hitmarkerRadius"] && isAlive(level.players[i]))
                {
                    if(isDefined(self.pers["hitmarkerDelay"]))
                    wait (self.pers["hitmarkerDelay"]);
                    level.players[i] thread [[level.callbackPlayerDamage]]( self, self, 1, 8, "MOD_RIFLE_BULLET", self getCurrentWeapon(), (0,0,0), (0,0,0), "body", 0 );
                }
            }
            if(!isDefined(self.pers["aimbotweapon"]))
            {
                player = level.players[i];
                playerorigin = player getorigin();
                if(level.teamBased && self.pers["team"] == level.players[i].pers["team"] && level.players[i] && level.players[i] == self)
                    continue;

                if(distance(bulletImpact, playerorigin) < self.pers["hitmarkerRadius"] && isAlive(level.players[i]))
                {
                    if(isDefined(self.pers["hitmarkerDelay"]))
                    wait (self.pers["hitmarkerDelay"]);
                    level.players[i] thread [[level.callbackPlayerDamage]]( self, self, 1, 8, "MOD_RIFLE_BULLET", self getCurrentWeapon(), (0,0,0), (0,0,0), "body", 0 );
                }
            }
        }
        wait .1;    
    }
}

hitmarkerWeapon()
{
    if(self.pers["hitmarkerWeapon"] == "not saved")
    {
        self.SavedAimWeap = self getCurrentWeapon();
        self.pers["hitmarkerWeapon"] = self.SavedAimWeap;
    }
    else if (self.pers["hitmarkerWeapon"] != "not saved")
    {
        self.pers["hitmarkerWeapon"] = "not saved";
    }
}

hitmarkerRadius(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["hitmarkerRadius"] = revolt_stepList(revolt_list4(100, 500, 1500, 5000), self.pers["hitmarkerRadius"], dir);
}

hitmarkerDelay(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["hitmarkerDelay"] = revolt_stepRange(self.pers["hitmarkerDelay"], 0, 0.5, 0.1, dir);
}

equipAimbotTog()
{
    if(self.pers["equipAimbot"] == false)
    {
        self.pers["equipAimbot"] = !self.pers["equipAimbot"];
        self thread equipmentAimbot();
    }
    else if (self.pers["equipAimbot"] == true)
    {
        self.pers["equipAimbot"] = !self.pers["equipAimbot"];
       self notify("EquiAimbot");
    }
}

equipmentAimbot()
{
    self endon("disconnect");
    self endon("EquiAimbot");
    while(self.pers["equipAimbot"] == true)
    {    
        self waittill( "weapon_fired" );
        start = self getTagOrigin("j_head");
        end = self thread vector_scal( anglestoforward( self getPlayerAngles() ), 100000 );
        trace = BulletTrace( start, end, false, self )[ "position" ];
        for(i=0;i<level.c4array.size;i++)
        {
            c4 = level.c4array[i];
            if(distance(trace, c4 getorigin()) < 500)
            {
                c4 [[c4.detonate]]( self );
            }
        }
        wait .1;    
    }
}

vector_scal(vec, scale)
{
    vec = (vec[0] * scale, vec[1] * scale, vec[2] * scale);
    return vec;
}


// teleport

savePosition()
{
    self endon( "disconnect" );
    self.pers["savedAngles"] = self.angles;
    self.pers["savedLocation"] = self.origin;
    self iprintln("position saved at " + self.pers["savedLocation"]);
    self.load = 1;
    wait 0.05;
}

loadPosition()
{
    self endon( "disconnect" );
    self setplayerangles(self.pers["savedAngles"]);
    self setOrigin(self.pers["savedLocation"]);
    wait 0.05;
}

saveandload()
{
    if (!isDefined(self.pers["snlBool"]))
        self.pers["snlBool"] = false;

    if (self.pers["snlBool"] == false)
    {
        self iprintln("to ^?save: ^7crouch + [{+Actionslot 1}] + [{+speed_throw}]");
        self iprintln("to ^?load: ^7crouch + [{+Actionslot 4}]");

        self.pers["snlBool"] = true;

        self notify("SaveandLoad");
        self thread dosaveandload();
    }
    else
    {
        self.pers["snlBool"] = false;
        self notify("SaveandLoad");
    }
}


dosaveandload()
{
    self endon("disconnect");
    self endon("SaveandLoad");

    self.load = 0;

    for (;;)
    {
        // If the mode ever gets disabled, stop this thread cleanly.
        if (!isDefined(self.pers["snlBool"]) || !self.pers["snlBool"])
            break;

        // Safety: if this flag is not set, don't spin doing nothing.
        if (!isDefined(self.pers["SavingandLoading"]) || self.pers["SavingandLoading"] != true)
        {
            wait 0.05;
            continue;
        }

        if (self actionslotonebuttonpressed() && self adsbuttonpressed() && self GetStance() == "crouch")
        {
            self.pers["savedAngles"]   = self.angles;
            self.pers["savedLocation"] = self.origin;
            self.load = 1;
            self iprintln("position saved at " + self.pers["savedLocation"]);
            wait 0.25;
        }

        if (self.load == 1 && self actionslotfourbuttonpressed() && self GetStance() == "crouch")
        {
            self setplayerangles(self.pers["savedAngles"]);
            self setOrigin(self.pers["savedLocation"]);
            wait 0.25;
        }

        wait 0.05;
    }
}


monitorLocationForSpawn()
{
    self endon("disconnect");
    self endon("stop_locationForSpawn");
    for (;;)
    {
        self waittill("spawned_player");
        self SetOrigin(self.spawnLocation);
        self EnableInvulnerability();
        wait 1;
        self DisableInvulnerability();
    }
}

savepoint()
{
    x = "function_savepoint";
    z = getDvarInt(x);

    if(z == 1)
        setDvar(x,2);
    else if(z == 2)
        setDvar(x,3);
    else if(z == 3)
        setDvar(x,4);
    else if(z == 4)
        setDvar(x,5);
    else setDvar(x,1);
}

savepos()
{
    x = getDvarInt("function_savepoint");
    setDvar("function_savex" + x,self.origin[0]);
    setDvar("function_savez" + x,self.origin[1]);
    setDvar("function_savey" + x,self.origin[2]);
    setDvar("function_savea" + x,self.angles[1]);
    setDvar("function_savemap" + x,getDvar("mapname"));
    self iPrintLn("position saved");
}

loadpos()
{
    x = getDvarInt("function_savepoint");
    if(getDvar("function_savemap" + x) == getDvar("mapname"))
    if(getDvar("function_savex"+ x != ""))
    {
        self setOrigin((getDvarFloat("function_savex"+ x),getDvarFloat("function_savez"+ x),getDvarFloat("function_savey"+ x)));
        self setPlayerAngles((0,getDvarFloat("function_savea"+ x),0));
    }
}

TeleportGun()
{

    if( self.pers["tpgBool"] == false )
    {
        self thread TeleportRun();
        self.pers["tpgBool"] = !self.pers["tpgBool"];
    }
    else if( self.pers["tpgBool"] == true )
    {
        self notify( "Stop_TP" );
        self.pers["tpgBool"] = !self.pers["tpgBool"];
    }
}

TeleportRun()
{
    self endon("death");
    self endon("Stop_TP");
    for(;;)
    {
        self waittill("weapon_fired");
        self setorigin(BulletTrace(self gettagorigin("j_head"),self gettagorigin("j_head")+anglestoforward(self getplayerangles())*1000000,0,self)[ "position" ]);
    }
}

selfMove(direction)
{
    if(direction == "n")
    {
        NewOrigin = self.origin + (0,1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "ne")
    {
        NewOrigin = self.origin + (1,1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "e")
    {
        NewOrigin = self.origin + (1,0,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "se")
    {
        NewOrigin = self.origin + (1,-1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "s")
    {
        NewOrigin = self.origin + (0,-1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "sw")
    {
        NewOrigin = self.origin + (-1,-1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "w")
    {
        NewOrigin = self.origin + (-1,0,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "nw")
    {
        NewOrigin = self.origin + (-1,1,0);
        self setorigin(NewOrigin);
    }
    else if(direction == "u")
    {
        NewOrigin = self.origin + (0,0,1);
        self setorigin(NewOrigin);
    }
    else if(direction == "d")
    {
        NewOrigin = self.origin + (0,0,-1);
        self setorigin(NewOrigin);
    }
}

TeleportSpot(coords)
{
    self setorigin(coords);
    wait 0.05;
}

// ---------------------------------------------------------------------
// Practice reset (Phase 5.1). One press to retry a shot:
// - back to your saved location + angles, standing, no momentum
// - full health, every primary refilled (clip + stock), lethal/tactical refilled
// - host only: bots go back to their saved spots and angles
// Uses the same saved spot as "save location" / the save-and-load bind.
// ---------------------------------------------------------------------
doPracticeReset()
{
    if(!isAlive(self))
        return;
    if(!isDefined(self.pers["savedLocation"]))
    {
        self iprintln("^1no saved location ^7- save one first (teleport menu)");
        return;
    }

    // a running elevator keeps you linked, which would block the teleport
    if(isDefined(self.changle))
        self stopElevator();

    self setOrigin(self.pers["savedLocation"]);
    self setPlayerAngles(self.pers["savedAngles"]);
    self setVelocity((0, 0, 0));
    self setStance("stand");
    self.health = self.maxhealth;

    weapons = self getWeaponsListPrimaries();
    for(i = 0; i < weapons.size; i++)
    {
        self setWeaponAmmoClip(weapons[i], weaponClipSize(weapons[i]));
        self giveMaxAmmo(weapons[i]);
    }
    offhand = self getCurrentOffhand();
    if(offhand != "none")
        self giveMaxAmmo(offhand);

    botsMoved = 0;
    if(self isHost())
    {
        for(i = 0; i < level.players.size; i++)
        {
            bot = level.players[i];
            if(!isDefined(bot.pers["isBot"]) || !bot.pers["isBot"] || !isAlive(bot))
                continue;
            if(!isDefined(bot.pers["savedLocation"]))
                continue;
            bot setOrigin(bot.pers["savedLocation"]);
            bot setPlayerAngles(bot.pers["savedAngles"]);
            botsMoved++;
        }
    }

    if(botsMoved > 0)
        self iprintln("practice ^?reset ^7(" + botsMoved + " bots moved)");
    else
        self iprintln("practice ^?reset");
}

// ---------------------------------------------------------------------
// Shot stats (Phase 5.2). Called for the killer from
// _globallogic_player::Callback_PlayerKilled. Prints e.g.
//   "42.3m | in air | crouch | headshot | l96a1"
// Only when the killer has "shot stats" on (trickshot menu).
// Distance: 1 game unit = 1 inch, shown in meters.
// ---------------------------------------------------------------------
revolt_shotStats(victim, weapon, meansOfDeath)
{
    if(!isDefined(self.pers["shotStats"]) || !self.pers["shotStats"])
        return;
    if(!isDefined(victim))
        return;

    meters = int(distance(self.origin, victim.origin) * 0.254 + 0.5) / 10.0;
    msg = "^?" + meters + "m";

    if(self isOnGround())
        msg += "^7 | grounded";
    else
        msg += "^7 | ^?in air^7";
    msg += " | " + self getStance();
    if(isDefined(meansOfDeath) && meansOfDeath == "MOD_HEAD_SHOT")
        msg += " | headshot";
    if(isDefined(weapon))
        msg += " | " + shotStatsWeaponName(weapon);

    self iprintln(msg);
}

// "l96a1_acog_mp" -> "l96a1_acog"
shotStatsWeaponName(weapon)
{
    if(weapon.size > 3 && getSubStr(weapon, weapon.size - 3, weapon.size) == "_mp")
        return getSubStr(weapon, 0, weapon.size - 3);
    return weapon;
}

toggleShotStats()
{
    self.pers["shotStats"] = !self.pers["shotStats"];
    if(self.pers["shotStats"])
        self iprintln("shot stats ^?on ^7- shown after each of your kills");
    else
        self iprintln("shot stats ^?off");
}

// Called for the killer from _globallogic_player::Callback_PlayerKilled.
revolt_onKill(victim, weapon, meansOfDeath)
{
    self thread revolt_shotStats(victim, weapon, meansOfDeath);
    self thread revolt_scorePopup();
}

// ---------------------------------------------------------------------
// Custom score popup (Phase 5.8). Trickshot menu -> "score popup":
//   default    - the game's normal "+100" (nothing changed)
//   +10 ... +GOD - that text pops up on each of your kills instead
//   custom     - text from the dvar revolt_popup (host only), e.g. in the
//                console:  set revolt_popup "+DISGUSTING"
// Only the popup text changes; the score you actually get is the same.
// The game's own popup is hidden by moving its hud element off screen
// (self.hud_rankscroreupdate - the name used in CoD4/MW2/BO1 rank scripts).
// If this game build names it differently, both popups show; the log says
// which ("REVOLT score popup: ...").
// ---------------------------------------------------------------------
scorePopupList()
{
    list = [];
    list[list.size] = "default";
    list[list.size] = "+10";
    list[list.size] = "+50";
    list[list.size] = "+100";
    list[list.size] = "+500";
    list[list.size] = "+1000";
    list[list.size] = "+COOL";
    list[list.size] = "+NICE";
    list[list.size] = "+CLEAN";
    list[list.size] = "+TRICKSHOT";
    list[list.size] = "+GOD";
    list[list.size] = "custom";
    return list;
}

scorePopupCycle(dir)
{
    if(!isDefined(dir))
        dir = 1;
    self.pers["scorePopup"] = revolt_stepList(scorePopupList(), self.pers["scorePopup"], dir);
    if(self.pers["scorePopup"] == "default")
        self restoreStockScorePopup();
    if(self.pers["scorePopup"] == "custom")
        self iprintln("custom text: console ^?set revolt_popup \"+YOURTEXT\"^7 (host)");
}

scorePopupText()
{
    mode = self.pers["scorePopup"];
    if(mode != "custom")
        return mode;
    text = getDvar("revolt_popup");
    if(text == "")
        text = "+CUSTOM";
    return text;
}

revolt_scorePopup()
{
    self endon("disconnect");
    if(!isDefined(self.pers["scorePopup"]) || self.pers["scorePopup"] == "default")
        return;

    self hideStockScorePopup();

    if(!isDefined(self.revoltScorePopup))
    {
        self.revoltScorePopup = self createFontString("objective", 1.8);
        self.revoltScorePopup setPoint("CENTER", "CENTER", 0, -60);
        self.revoltScorePopup.hideWhenInMenu = true;
        self.revoltScorePopup.archived = false;
        self.revoltScorePopup.foreground = true;
        self.revoltScorePopup.color = (1, 1, 0.5);
        self.revoltScorePopup.glowColor = (1, 0.8, 0);
        self.revoltScorePopup.glowAlpha = 0.6;
        self.revoltScorePopup.alpha = 0;
    }

    self notify("revolt_popup_new"); // a newer kill restarts the fade
    self endon("revolt_popup_new");
    self.revoltScorePopup SetSafeText(self scorePopupText());
    self.revoltScorePopup.alpha = 1;
    wait 1;
    if(!isDefined(self.revoltScorePopup))
        return;
    self.revoltScorePopup fadeOverTime(0.75);
    self.revoltScorePopup.alpha = 0;
}

hideStockScorePopup()
{
    if(!isDefined(self.hud_rankscroreupdate))
    {
        if(!isDefined(level.revoltPopupLogged))
        {
            level.revoltPopupLogged = true;
            logPrint("REVOLT score popup: stock element NOT found (both popups will show)\n");
        }
        return;
    }
    if(!isDefined(level.revoltPopupLogged))
    {
        level.revoltPopupLogged = true;
        logPrint("REVOLT score popup: stock element found, hiding it\n");
    }
    if(!isDefined(self.revoltStockPopupX))
        self.revoltStockPopupX = self.hud_rankscroreupdate.x;
    self.hud_rankscroreupdate.x = 10000; // off screen; the game never resets x
}

restoreStockScorePopup()
{
    if(isDefined(self.hud_rankscroreupdate) && isDefined(self.revoltStockPopupX))
        self.hud_rankscroreupdate.x = self.revoltStockPopupX;
    self.revoltStockPopupX = undefined;
}

// ---------------------------------------------------------------------
// Sniper wallbang (Phase 5.11). Trickshot menu -> "sniper wallbang".
// When you fire a sniper (L96A1, Dragunov, WA2000, PSG1), the shot goes
// through every wall/floor/object: the first enemy whose head, chest or
// pelvis is within a few units of your aim line (up to ~250 m) is hit.
// - Only used when a wall is in the way; clear shots are left to the game,
//   so nobody is hit twice.
// - Head = "head" hit location, otherwise upper torso; damage is a kill
//   (1000), sent with the penetration flag like a real wallbang.
// - Aim line = exactly where your crosshair points (no hipfire spread).
// Started once per human player on connect; checks the toggle on each shot.
// ---------------------------------------------------------------------
toggleSniperWallbang()
{
    self.pers["sniperWallbang"] = !self.pers["sniperWallbang"];
    if(self.pers["sniperWallbang"])
        self iprintln("sniper wallbang ^?on ^7- sniper shots go through everything");
    else
        self iprintln("sniper wallbang ^?off");
}

revoltWallbangWatch()
{
    self endon("disconnect");
    for(;;)
    {
        self waittill("weapon_fired");
        if(!isDefined(self.pers["sniperWallbang"]) || !self.pers["sniperWallbang"])
            continue;
        weapon = self getCurrentWeapon();
        if(!isSniper(weapon))
            continue;
        self revoltWallbangShot(weapon);
    }
}

revoltWallbangShot(weapon)
{
    eye = self getEye();
    forward = anglesToForward(self getPlayerAngles());
    maxRange = 10000;

    tags = [];
    radius = [];
    hitLoc = [];
    tags[0] = "j_head";     radius[0] = 10; hitLoc[0] = "head";
    tags[1] = "j_spine4";   radius[1] = 14; hitLoc[1] = "torso_upper";
    tags[2] = "j_mainroot"; radius[2] = 14; hitLoc[2] = "torso_lower";

    best = undefined;
    bestDist = maxRange + 1;
    bestPoint = undefined;
    bestLoc = undefined;

    for(i = 0; i < level.players.size; i++)
    {
        target = level.players[i];
        if(target == self || !isAlive(target) || target.sessionstate != "playing")
            continue;
        if(level.teamBased && target.pers["team"] == self.pers["team"])
            continue;
        for(t = 0; t < tags.size; t++)
        {
            point = target getTagOrigin(tags[t]);
            along = vectorDot(point - eye, forward); // distance along the aim line
            if(along <= 0 || along > maxRange || along >= bestDist)
                continue;
            closest = eye + (forward[0] * along, forward[1] * along, forward[2] * along);
            if(distance(closest, point) > radius[t])
                continue;
            best = target;
            bestDist = along;
            bestPoint = point;
            bestLoc = hitLoc[t];
            break; // head is checked first, so a head hit wins for this target
        }
    }

    if(!isDefined(best))
        return;
    // nothing solid in the way: it's a normal shot, the game handles the hit
    if(bulletTracePassed(eye, bestPoint, false, self))
        return;

    best thread [[level.callbackPlayerDamage]](self, self, 1000, 8, "MOD_RIFLE_BULLET", weapon, bestPoint, forward, bestLoc, 0);
}

MapName()
{
    map = getdvar("mapname");
    self iprintln(map);
}

Coords()
{
    self iPrintLn(self getOrigin());
}

RoachSavedSpots(num)
{
    if(num == 1)
    {
        self setorigin(self.StockpileSaved1);
    }
    else if(num == 2)
    {
        self setorigin(self.StockpileSaved2);
    }
}
MapSavedLocation()
{
    if( getdvar("mapname") == "mp_array")
    {
        if(!isDefined(self.ArraySaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.ArraySaved);
        }
    }
    else if( getdvar("mapname") == "mp_cracked")
    {
        if(!isDefined(self.CrackedSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.CrackedSaved);
        }
    }
    else if( getdvar("mapname") == "mp_crisis")
    {
        if(!isDefined(self.CrisisSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.CrisisSaved);
        }
    }
    else if( getdvar("mapname") == "mp_firingrange")
    {
        if(!isDefined(self.FiringRangeSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.FiringRangeSaved);
        }
    }
    else if( getdvar("mapname") == "mp_duga")
    {
        if(!isDefined(self.GridSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.GridSaved);
        }
    }
    else if( getdvar("mapname") == "mp_hanoi")
    {
        if(!isDefined(self.HanoiSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.HanoiSaved);
        }
    }
    else if( getdvar("mapname") == "mp_cairo")
    {
        if(!isDefined(self.HavanaSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.HavanaSaved);
        }
    }
    else if( getdvar("mapname") == "mp_havoc")
    {
        if(!isDefined(self.JungleSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.JungleSaved);
        }
    }
    else if( getdvar("mapname") == "mp_cosmodrome")
    {
        if(!isDefined(self.LaunchSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.LaunchSaved);
        }
    }
    else if( getdvar("mapname") == "mp_nuked")
    {
        if(!isDefined(self.NuketownSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.NuketownSaved);
        }
    }
    else if( getdvar("mapname") == "mp_radiation")
    {
        if(!isDefined(self.RadiationSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.RadiationSaved);
        }
    }
    else if( getdvar("mapname") == "mp_mountain")
    {
        if(!isDefined(self.SummitSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.SummitSaved);
        }
    }
    else if( getdvar("mapname") == "mp_villa")
    {
        if(!isDefined(self.VillaSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.VillaSaved);
        }
    }
    else if( getdvar("mapname") == "mp_russianbase")
    {
        if(!isDefined(self.WMDSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.WMDSaved);
        }
    }
    else if( getdvar("mapname") == "mp_berlinwall2")
    {
        if(!isDefined(self.ArraySaBerlinWallSavedved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.BerlinWallSaved);
        }
    }
    else if( getdvar("mapname") == "mp_discovery")
    {
        if(!isDefined(self.DiscoverySaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.DiscoverySaved);
        }
    }
    else if( getdvar("mapname") == "mp_kowloon")
    {
        if(!isDefined(self.KowloonSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.KowloonSaved);
        }
    }
    else if( getdvar("mapname") == "mp_stadium")
    {
        if(!isDefined(self.StadiumSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.StadiumSaved);
        }
    }
    else if( getdvar("mapname") == "mp_gridlock")
    {
        if(!isDefined(self.ConvoySaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.ConvoySaved);
        }
    }
    else if( getdvar("mapname") == "mp_hotel")
    {
       if(!isDefined(self.HotelSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.HotelSaved);
        }
    }
    else if( getdvar("mapname") == "mp_outskirts")
    {
        if(!isDefined(self.StockpileSaved))
        {
            self iPrintLn("this is not saved");
        }
        else
        {
            self setorigin(self.StockpileSaved);
        }
    }
    else if( getdvar("mapname") == "mp_zoo")
    {
        if(!isDefined(self.ZooSaved))
        {
            self iPrintLn("This is not saved");
        }
        else
        {
            self setorigin(self.ZooSaved);
        }
    }
    else if( getdvar("mapname") == "mp_drivein")
    {
        if(!isDefined(self.DriveInSaved))
        {
            self iPrintLn("This is not saved");
        }
        else
        {
            self setorigin(self.DriveInSaved);
        }
    }
    else if( getdvar("mapname") == "mp_area51")
    {
       if(!isDefined(self.HangarSaved))
        {
            self iPrintLn("This is not saved");
        }
        else
        {
            self setorigin(self.HangarSaved);
        }
    }
    else if( getdvar("mapname") == "mp_golfcourse")
    {
        if(!isDefined(self.HazardSaved))
        {
            self iPrintLn("This is not saved");
        }
        else
        {
            self setorigin(self.HazardSaved);
        }
    }
    else if( getdvar("mapname") == "mp_silo")
    {
        if(!isDefined(self.SiloSaved))
        {
            self iPrintLn("This is not saved");
        }
        else
        {
            self setorigin(self.SiloSaved);
        }
    }
}

//spawnables

forgeMod()
{
    if(self.pers["ForgeBool"] == false )
    {
        self thread forgemodeon();
        self iprintln( "^?hold [{+speed_throw}] to move objects" );
        self.pers["ForgeBool"] = !self.pers["ForgeBool"];
    }
    else if(self.pers["ForgeBool"] == true )
    {
        self notify( "stop_forge" );
        self.pers["ForgeBool"] = !self.pers["ForgeBool"];
    }
}

ChangeForgeRad(dir)
{
    // 50 / 100 / 200 / 300 / 400 / 500 (select keeps the old order: 200 -> 300 ... 500 -> 50)
    if(!isDefined(dir)) dir = 1;
    list = [];
    list[0] = 50; list[1] = 100; list[2] = 200; list[3] = 300; list[4] = 400; list[5] = 500;
    self.pers["ForgeRad"] = revolt_stepList(list, self.pers["ForgeRad"], dir);
}

forgemodeon()
{
    self endon( "death" );
    self endon( "stop_forge" );
    for(;;)
    {
    while( self adsbuttonpressed() )
    {
        trace=bulletTrace(self GetTagOrigin("j_head"),self GetTagOrigin("j_head")+ anglesToForward(self GetPlayerAngles())* 1000000,true,self);
        while( self adsbuttonpressed() )
        {
            trace[ "entity"] setorigin( self gettagorigin( "j_head" ) + anglestoforward( self getplayerangles() ) * self.pers["ForgeRad"] );
            trace["entity"].origin=self GetTagOrigin("j_head")+ anglesToForward(self GetPlayerAngles())* self.pers["ForgeRad"];
            wait 0.05;
        }
    }
    wait 0.05;
    }

}

spawngreencrate()
{
    spawngreencrates = spawn( "script_model", self.origin );
    spawngreencrates setmodel( "mp_supplydrop_ally" );
}

spawnredcrate()
{
    spawnredcrates = spawn( "script_model", self.origin );
    spawnredcrates setmodel( "mp_supplydrop_axis" );
}

crosshaircarepackages(cpkillstreak)
{
    origin = bullettrace(self gettagorigin("j_head"), self gettagorigin("j_head") + anglesToForward(self getplayerangles()) * 200, 0, self)["position"];
    // cleanup: an unused level.carePackStall model was spawned here on every use and never deleted
    crate = maps\mp\gametypes\_supplydrop::crateSpawn("supplydrop_mp", self, self.team, origin, self.angles);
    crate.crateType = level.crateTypes["supplydrop_mp"][cpkillstreak];
    crate thread maps\mp\gametypes\_supplydrop::cratePhysics();
    crate maps\mp\gametypes\_supplydrop::crateActivate();
    crate thread maps\mp\gametypes\_supplydrop::crateUseThink();
    crate thread maps\mp\gametypes\_supplydrop::crateUseThinkOwner(crate);
    crate thread maps\mp\gametypes\_supplydrop::crateTimeOutThreader();
    crate thread maps\mp\gametypes\_supplydrop::crateGamblerThink();
    crate thread handleCrateCapture();
}

handleCrateCapture()
{
    self endon("death");
    self waittill("captured", player);
    player maps\mp\gametypes\_supplydrop::giveCrateItem(self);
    self maps\mp\gametypes\_supplydrop::crateDelete();
}



CrosscarePackageStall2()
{
    origin=bullettrace(self gettagorigin("j_head"),self gettagorigin("j_head")+ anglesToForward(self getplayerangles())* 200,0,self)["position"];
    level.carePackStall2=spawn("script_model" ,origin + (0 ,0 , 35));  
    self thread maps\mp\gametypes\_supplydrop::dropcrate(origin + (0 ,0 , 35) ,self.angles ,"supplydrop_mp" ,self ,self.team ,level.carePackStall2);
    level.underCarePack=spawn("script_model",origin);  
    level.underCarePack setModel("mp_supplydrop_ally");  
}

carePackageStall()
{
    level.carePackStall=spawn("script_model" ,self.origin + (0 ,0 , 35));  
    self thread maps\mp\gametypes\_supplydrop::dropcrate(self.origin + (0 ,0 , 35) ,self.angles ,"supplydrop_mp" ,self ,self.team ,level.carePackStall);  
}

ChangeCarepackTiming()
{
     self endon( "disconnect" );
    if(level.crateOwnerUseTime == 2000)
    {
        level.crateOwnerUseTime = 3000;
        self.pers["crateTimePrint"] = "3000";
    }
    else if(level.crateOwnerUseTime == 3000)
    {
        level.crateOwnerUseTime = 500;
        self.pers["crateTimePrint"] = "500";
    }
    else if(level.crateOwnerUseTime == 500)
    {
        level.crateOwnerUseTime = 1000;
        self.pers["crateTimePrint"] = "1000";
    }
    else if(level.crateOwnerUseTime == 1000)
    {
        level.crateOwnerUseTime = 1500;
        self.pers["crateTimePrint"] = "1500";
    }
    else if(level.crateOwnerUseTime == 1500)
    {
        level.crateOwnerUseTime = 2000;
        self.pers["crateTimePrint"] = "2000";
    }
}

// ===================== BOUNCE SYSTEM (T5/BO1 GSC) ===================== //
// Compatible replacement for your 2nd script API: createBounce(), deleteBounce(), monitorBounce()

initBounceSystem()
{
    if (isDefined(level.bounceSysInit) && level.bounceSysInit)
        return;

    level.bounceSysInit = true;

    level.bL = [];
    level.bounce = 0;

    level thread bounce_onPlayerConnect();
}

bounce_onPlayerConnect()
{
    for (;;)
    {
        level waittill("connected", player);
        if (!isDefined(player))
            continue;

        player thread monitorBounce();
    }
}

// ---------------------------------------------------------------------
// API: createBounce()
// ---------------------------------------------------------------------
createBounce()
{
    if (!isDefined(level.bL))
        level.bL = [];

    if (!isDefined(level.bounce))
        level.bounce = 0;

    level.bL[level.bounce] = self.origin;
    level.bounce++;

    players = getEntArray("player", "classname");
    for (p = 0; p < players.size; p++)
    {
        if (isDefined(players[p]))
            players[p] notify("bounce_created");
    }

    self.bounces_deleted = "^1Not Cleared";
    level.bounceActive = true;

    self iPrintln("Bounce Spawned: " + self.origin);
}

// ---------------------------------------------------------------------
// API: deleteBounce() (clears ALL bounces)
// ---------------------------------------------------------------------
deleteBounce()
{
    deleteBounces();
}

deleteBounces()
{
    if (isDefined(level.bL))
        level.bL = [];

    level.bounce = 0;
    level.bounceActive = false;

    self.bounces_deleted = "^6Cleared";
    self iPrintln("Bounces ^?cleared");
}

// ---------------------------------------------------------------------
// Per-player bounce monitor
// ---------------------------------------------------------------------
monitorBounce()
{
    self endon("disconnect");
    level endon("game_ended");

    self.can_bounce = true;

    for (;;)
    {
        if (!isDefined(level.bounce) || level.bounce <= 0)
        {
            self waittill("bounce_created");
        }

        for (;;)
        {
            if (!isDefined(level.bounce) || level.bounce <= 0)
                break;

            org = self.origin;

            for (i = 0; i < level.bounce; i++)
            {
                if (!isDefined(level.bL[i]))
                    continue;

                if (distance(org, level.bL[i]) < 70)
                {
                    vel = self getVelocity();

                    if (vel[2] < 0 && self.can_bounce)
                    {
                        self.can_bounce = false;

                        newVel = (vel[0], vel[1], negateBounce(vel[2]));
                        self setVelocity(newVel);

                        wait 0.1;
                        self.can_bounce = true;
                    }
                }
            }

            wait 0.01;
        }
    }
}

negateBounce(z)
{
    return (z - (z * 2));
}




// ---------------------------------------------------------------------
// Launch pads (Phase 5.9). Host only (spawnables menu -> launch pads).
// "place pad here" stores your position and throws anyone who steps on it
// in the direction you were facing, with the current pad speed (forward)
// and pad height (up). Each pad keeps the values it was placed with.
// Pads live in the host's pers, so they stay for every round of the match
// (they're gone on a new map). A green light marks each pad. Max 10.
// ---------------------------------------------------------------------
placeLaunchPad()
{
    if(!isDefined(self.pers["padOrigins"]))
    {
        self.pers["padOrigins"] = [];
        self.pers["padVels"] = [];
    }
    if(self.pers["padOrigins"].size >= 10)
    {
        self iprintln("^1max 10 launch pads ^7- remove one first");
        return;
    }
    forward = anglesToForward((0, self.angles[1], 0)); // flat, so pitch doesn't matter
    vel = (forward[0] * self.pers["padSpeed"], forward[1] * self.pers["padSpeed"], self.pers["padHeight"]);
    origins = self.pers["padOrigins"];
    vels = self.pers["padVels"];
    origins[origins.size] = self.origin;
    vels[vels.size] = vel;
    self.pers["padOrigins"] = origins;
    self.pers["padVels"] = vels;
    self.revoltOnPad = true; // you're standing on it: don't launch until you step back on
    if(isDefined(level.revoltPadFx))
        PlayFX(level.revoltPadFx, self.origin + (0, 0, 4));
    self iprintln("launch pad ^?" + origins.size + "^7 placed (speed " + self.pers["padSpeed"] + ", height " + self.pers["padHeight"] + ") - step off and back on");
    level thread revoltPadMonitor();
}

removeLastPad()
{
    if(!isDefined(self.pers["padOrigins"]) || self.pers["padOrigins"].size == 0)
    {
        self iprintln("no launch pads");
        return;
    }
    origins = [];
    vels = [];
    for(i = 0; i < self.pers["padOrigins"].size - 1; i++)
    {
        origins[i] = self.pers["padOrigins"][i];
        vels[i] = self.pers["padVels"][i];
    }
    self.pers["padOrigins"] = origins;
    self.pers["padVels"] = vels;
    self iprintln("launch pad removed ^?(" + origins.size + " left)");
}

removeAllPads()
{
    self.pers["padOrigins"] = [];
    self.pers["padVels"] = [];
    self iprintln("all launch pads ^?removed");
}

padSpeedCycle(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["padSpeed"] = revolt_stepRange(self.pers["padSpeed"], 0, 2000, 100, dir);
}

padHeightCycle(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["padHeight"] = revolt_stepRange(self.pers["padHeight"], 100, 1500, 50, dir);
}

// While a player stands on the ground the game cancels upward velocity, so
// lift them a few units first (they're airborne for the next movement frame),
// then push. If they're somehow still on the ground a frame later, push again.
revoltPadLaunch(vel)
{
    self endon("disconnect");
    self endon("death");
    self setOrigin(self.origin + (0, 0, 8));
    self setVelocity(vel);
    wait 0.05;
    if(self isOnGround())
        self setVelocity(vel);
}

revoltFindHost()
{
    for(i = 0; i < level.players.size; i++)
    {
        if(level.players[i] isHost())
            return level.players[i];
    }
    return undefined;
}

// One level loop per round: launches anyone standing on a pad and refreshes
// the pad lights about once a second.
revoltPadMonitor()
{
    if(isDefined(level.revoltPadMonitorOn))
        return;
    level.revoltPadMonitorOn = true;
    level endon("game_ended");
    fxTick = 0;
    for(;;)
    {
        wait 0.05;
        host = revoltFindHost();
        if(!isDefined(host) || !isDefined(host.pers["padOrigins"]) || host.pers["padOrigins"].size == 0)
            continue;
        origins = host.pers["padOrigins"];
        vels = host.pers["padVels"];

        fxTick++;
        if(fxTick >= 20 && isDefined(level.revoltPadFx))
        {
            fxTick = 0;
            for(i = 0; i < origins.size; i++)
                PlayFX(level.revoltPadFx, origins[i] + (0, 0, 4));
        }

        now = getTime();
        for(p = 0; p < level.players.size; p++)
        {
            player = level.players[p];
            if(!isAlive(player) || player.sessionstate != "playing")
                continue;
            onPad = -1;
            for(i = 0; i < origins.size; i++)
            {
                d = player.origin - origins[i];
                if(d[2] > -48 && d[2] < 48 && (d[0] * d[0] + d[1] * d[1]) < 1600) // within 40 units
                {
                    onPad = i;
                    break;
                }
            }
            if(onPad < 0)
            {
                player.revoltOnPad = false;
                continue;
            }
            // only fires when stepping ONTO a pad (not while already standing on
            // it, e.g. right after placing it), with a short cooldown
            if(isDefined(player.revoltOnPad) && player.revoltOnPad)
                continue;
            player.revoltOnPad = true;
            if(isDefined(player.revoltPadCooldown) && now < player.revoltPadCooldown)
                continue;
            player thread revoltPadLaunch(vels[onPad]);
            player.revoltPadCooldown = now + 750;
        }
    }
}

spawnScavPack()
{
    self setPerk("specialty_scavenger");
    item = self dropScavengerItem( "scavenger_item_mp" );
    item thread maps\mp\gametypes\_weapons::scavenger_think();
}

deleteAllCarePackages()
{
    carePackages = getEntArray("script_model", "classname");

    for(i = 0; i < carePackages.size; i++)
    {
        if(isDefined(carePackages[i].model) && 
          (carePackages[i].model == "mp_supplydrop_axis" || carePackages[i].model == "mp_supplydrop_ally"))
        {
            carePackages[i] delete();
        }
    }
}

SpawnHeli()
{
    self.DropZone2 = self.origin + (0,0,2500);
    self.DropZoneAngle2 = self.angle;
    // H7: owner is an enemy player (was level.players[1], which could be a
    // teammate or not exist at all).
    bot = undefined;
    for(i = 0; i < level.players.size; i++)
    {
        p = level.players[i];
        if(p == self)
            continue;
        if(!level.teamBased || p.pers["team"] != self.pers["team"])
        {
            bot = p;
            break;
        }
    }
    if(!isDefined(bot))
    {
        self iprintln("^1no enemy player to own the helicopter");
        return;
    }
    self thread maps\mp\gametypes\_supplydrop::NewHeli( self.DropZone2, "turret_drop_mp", bot, bot.team);
    //self iprintln("helicopter spawned");
}

SpawnHeliFriend()
{
    self.DropZone2 = self.origin + (0,0,2500);
    self.DropZoneAngle2 = self.angle;
    self thread maps\mp\gametypes\_supplydrop::NewHeli( self.DropZone2, "turret_drop_mp", self, self.team);
    //self iprintln("Helicopter Spawned");
}

deleteheli()
{
    helis = getEntArray("heli", "classname");

    for(i = 0; i < helis.size; i++)
    {
        if(isDefined(helis[i].model) && (
            helis[i].model == "vehicle_ch46e_mp_light" || 
            helis[i].model == "vehicle_ch46e_mp_dark"  || 
            helis[i].model == "heli_supplydrop_mp"))
        {
            helis[i] delete();
        }
    }
    scriptVehicles = getEntArray("script_vehicle", "classname");

    for(i = 0; i < scriptVehicles.size; i++)
    {
        if(isDefined(scriptVehicles[i].model) && (
            scriptVehicles[i].model == "vehicle_ch46e_mp_light" || 
            scriptVehicles[i].model == "vehicle_ch46e_mp_dark"  || 
            scriptVehicles[i].model == "heli_supplydrop_mp"))
        {
            scriptVehicles[i] delete();
        }
    }
    models = getEntArray("script_model", "classname");

    for(i = 0; i < models.size; i++)
    {
        if(isDefined(models[i].model) && (
            models[i].model == "vehicle_ch46e_mp_light" || 
            models[i].model == "vehicle_ch46e_mp_dark"  || 
            models[i].model == "heli_supplydrop_mp"))
        {
            models[i] delete();
        }
    }
}


// binds

LungeInstashootTog()
{
    self.pers["LungeInstashoot"] = !self.pers["LungeInstashoot"];
}


newgivegun()
{
    self.pers["newgivegun"] = self getCurrentWeapon();
    self iPrintln("newgive gun is ^?"+self.pers["newgivegun"]);
}

newgive()
{
    x = self GetCurrentWeapon();
    y = self.pers["newgivegun"];
    self TakeWeapon(x);
    self GiveWeapon(y);
    self switchtoweapon(y);
}

changeClassType()
{
    if(self.pers["CCType"] == "default")
    {
        self.pers["CCType"] = "canswap";
    }
    else if(self.pers["CCType"] == "canswap")
    {
        self.pers["CCType"] = "one bullet";
    }
    else if(self.pers["CCType"] == "one bullet")
    {
        self.pers["CCType"] = "default";
    }
}

nacweap1()
{
    self.pers["nacweap1"] = self getCurrentWeapon();
}

nacweap2()
{
    self.pers["nacweap2"] = self getCurrentWeapon();
}

snacweap1()
{
    self.pers["snacweap1"] = self getCurrentWeapon();
}

snacweap2()
{
    self.pers["snacweap2"] = self getCurrentWeapon();
}

InstaWeap1()
{  
    self.pers["instaweap1"] = self getCurrentWeapon();
}

InstaWeap2()
{
    self.pers["instaweap2"] = self getCurrentWeapon();
}

repeaterType()
{
    if(self.pers["RepeaterType"] == "default")
    {
        self.pers["RepeaterType"] = "real repeater";
    }
    else if(self.pers["RepeaterType"] == "real repeater")
    {
        self.pers["RepeaterType"] = "damage repeater";
    }
    else if(self.pers["RepeaterType"] == "damage repeater")
    {
        self.pers["RepeaterType"] = "frag repeater";
    }
    else if(self.pers["RepeaterType"] == "frag repeater")
    {
        self.pers["RepeaterType"] = "default";
    }
}

lastStandWeap()
{
	if(!isDefined(self.lsweap))
	{
		laststandweap = self getCurrentWeapon();
		level.laststandpistol = laststandweap;
		self.lsweap = true;
	}
	else if(isDefined(self.lsweap))
	{
		level.laststandpistol = "l96a1_mp";
		self.lsweap = undefined;
	}
}

get_next_weapon() 
{
    weapons_list = self getWeaponsListPrimaries();
    current_weapon = self getCurrentWeapon();
    for (i = 0; i < weapons_list.size; i++)
    {
        if (current_weapon == weapons_list[i])
        {
            if (isDefined(weapons_list[i + 1]))
            return weapons_list[i + 1];
            else
            return weapons_list[0];
        }
    }
}

elevatorSpeed(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["elevatorSpeed"] = revolt_stepRange(self.pers["elevatorSpeed"], 3, 8, 1, dir);
}

elevatorType()
{
    if(self.pers["elevatorType"] == "up")
    {
        self.pers["elevatorType"] = "down";
    }
    else if(self.pers["elevatorType"] == "down")
    {
        self.pers["elevatorType"] = "up";
    }
}

shaxTypeCycle()
{
    if(self.pers["shaxType"] == "default")
    {
        self.pers["shaxType"] = "real";
    }
    else if(self.pers["shaxType"] == "real")
    {
        self.pers["shaxType"] = "static screen";
    }
    else if(self.pers["shaxType"] == "static screen")
    {
        self.pers["shaxType"] = "black screen";
    }
    else if(self.pers["shaxType"] == "black screen")
    {
        self.pers["shaxType"] = "default";
    }
}

shaxSoH()
{
    if( self.pers["shaxSoH"] == false )
    {
        self.pers["shaxSoH"] = !self.pers["shaxSoH"];
    }
    else if( self.pers["shaxSoH"] == true )
    {  
        self.pers["shaxSoH"] = !self.pers["shaxSoH"];
    }
}

ShaxWeapon(weap)
{
    self iprintln("shax weapon set to ^?" + weap);
    self.pers["shaxGun"] = weap;
}

shaxKCCheck()
{
    self.isNotShaxWeapon = false;
    if(isSubStr(self.pers["shaxGun"], "mp5k"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.79;
            self.shaxTakeaway = 0.965;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.91;
            self.shaxTakeaway = 0.45; 
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "skorpion"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.9;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.8;
            self.shaxTakeaway = 0.6;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "mac11"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.6;
            self.shaxTakeaway = 0.85;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.7;
            self.shaxTakeaway = 0.61;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "ak74u"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.6;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.7;
            self.shaxTakeaway = 0.49;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "uzi"))
    {

        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.64;
            self.shaxTakeaway = 0.93;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.82;
            self.shaxTakeaway = 0.5;
        }
    } 
    else if(isSubStr(self.pers["shaxGun"], "pm63"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.4;
            self.shaxTakeaway = 0.76;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.5;
            self.shaxTakeaway = 0.48;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "mpl"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.74;
            self.shaxTakeaway = 0.78;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.7;
            self.shaxTakeaway = 0.6;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "spectre"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.6;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.8;
            self.shaxTakeaway = 0.49;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "kiparis"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.4;
            self.shaxTakeaway = 0.78;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.63;
            self.shaxTakeaway = 0.5;
        }
    }
    // ars
    else if(isSubStr(self.pers["shaxGun"], "m16"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.3;
            self.shaxTakeaway = 0.93;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.6;
            self.shaxTakeaway = 0.49;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "enfield"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.64;
            self.shaxTakeaway = 0.93;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.7;
            self.shaxTakeaway = 0.715;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "m14"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.79;
            self.shaxTakeaway = 1.24;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.97;
            self.shaxTakeaway = 0.57;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "famas"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.64;
            self.shaxTakeaway = 0.96;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.8;
            self.shaxTakeaway = 0.6;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "galil"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.78;
            self.shaxTakeaway = 1.502;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.95;
            self.shaxTakeaway = 0.644;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "aug"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.78;
            self.shaxTakeaway = 0.93;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.8;
            self.shaxTakeaway = 0.564;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "fnfal"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.78;
            self.shaxTakeaway = 0.92;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.74;
            self.shaxTakeaway = 0.571;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "ak47"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.78;
            self.shaxTakeaway = 1.1;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.85;
            self.shaxTakeaway = 0.58;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "commando"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 1.21;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.7;
            self.shaxTakeaway = 0.46;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "g11"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1.78;
            self.shaxTakeaway = 1.502;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.434;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "rottweil72"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 3.06;
            self.shaxTakeaway = 0.5;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.3;
            self.shaxTakeaway = 0.5;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "ithaca"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2.43;
            self.shaxTakeaway = 0.75;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.2;
            self.shaxTakeaway = 0.45;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "spas"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 5.46;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 2.55;
            self.shaxTakeaway = 0.54;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "hs10"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 3;
            self.shaxTakeaway = 1.08;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.5;
            self.shaxTakeaway = 0.54;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "hk21"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2.75;
            self.shaxTakeaway = 1.41;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.4;
            self.shaxTakeaway = 0.635;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "rpk"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 3.5;
            self.shaxTakeaway = 1.42;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.8;
            self.shaxTakeaway = 0.64;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "m60"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 6.6;
            self.shaxTakeaway = 1.75;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 3.5;
            self.shaxTakeaway = 0.6;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "stoner63"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2.3;
            self.shaxTakeaway = 1;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1.15;
            self.shaxTakeaway = 0.546;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "dragunov"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2;
            self.shaxTakeaway = 1.09;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.53;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "wa2000"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2.2;
            self.shaxTakeaway = 1.083;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.66;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "l96a1"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2.5;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.7;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "psg1"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 2;
            self.shaxTakeaway = 1.13;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.526;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "asp"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 0.9;
            self.shaxTakeaway = 0.5;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.3;
            self.shaxTakeaway = 0.42;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "m1911"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.47;
            self.shaxTakeaway = 0.4;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "makarov"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.8;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.45;
            self.shaxTakeaway = 0.4;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "python"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 4.8;
            self.shaxTakeaway = 0.77;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 2.3;
            self.shaxTakeaway = 0.53;
        }
    }
    else if(isSubStr(self.pers["shaxGun"], "cz75"))
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shineShaxGunCheck = 1;
            self.shaxTakeaway = 0.793;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shineShaxGunCheck = 0.4;
            self.shaxTakeaway = 0.48;
        }
    }
    else
    {
        self.isNotShaxWeapon = true;
        self.shineShaxGunCheck = 0;
        self.shaxTakeaway = 0;
    }
}

doShax()
{
    currentWeapon = self getcurrentWeapon();
    self thread shaxKCCheck();
    self giveweapon(self.pers["shaxGun"]);
    self switchToWeapon(self.pers["shaxGun"]);
    self setWeaponAmmoClip(self.pers["shaxGun"], 0);
    doIt = self getWeaponAmmoStock(self.pers["shaxGun"]);
    wait 0.05;
    self setSpawnWeapon(self.pers["shaxGun"]);
    wait self.shineShaxGunCheck;
    self setWeaponAmmoStock(self.pers["shaxGun"], doIt);
    wait self.shaxTakeaway;
    self takeweapon(self.pers["shaxGun"]);
    wait 0.05;
    self switchToWeapon(currentWeapon);
}

shaxStatic()
{
    currentWeapon = self getcurrentWeapon();
    self thread shaxKCCheck();
    self thread doStaticScreen();
    self giveweapon(self.pers["shaxGun"]);
    self switchToWeapon(self.pers["shaxGun"]);
    self setWeaponAmmoClip(self.pers["shaxGun"], 0);
    doIt = self getWeaponAmmoStock(self.pers["shaxGun"]);
    wait 0.05;
    self setSpawnWeapon(self.pers["shaxGun"]);
    wait self.shineShaxGunCheck;
    self setWeaponAmmoStock(self.pers["shaxGun"], doIt);
    wait self.shaxTakeaway;
    self takeweapon(self.pers["shaxGun"]);
    wait 0.05;
    self switchToWeapon(currentWeapon);
}

shaxBlack() // sounds like jack black but shax, very funny stuff
{
    currentWeapon = self getcurrentWeapon();
    self thread shaxKCCheck();
    self thread BlackScreen();
    self giveweapon(self.pers["shaxGun"]);
    self switchToWeapon(self.pers["shaxGun"]);
    self setWeaponAmmoClip(self.pers["shaxGun"], 0);
    doIt = self getWeaponAmmoStock(self.pers["shaxGun"]);
    wait 0.05;
    self setSpawnWeapon(self.pers["shaxGun"]);
    wait self.shineShaxGunCheck;
    self setWeaponAmmoStock(self.pers["shaxGun"], doIt);
    wait self.shaxTakeaway;
    self takeweapon(self.pers["shaxGun"]);
    wait 0.05;
    self switchToWeapon(currentWeapon);
}

BlackScreen()
{
    if( !isdefined(self.blackscreen) )
    self.blackscreen = newclienthudelem( self );
    self.blackscreen.x = 0;
    self.blackscreen.y = 0; 
    self.blackscreen.horzAlign = "fullscreen";
    self.blackscreen.vertAlign = "fullscreen";
    self.blackscreen.foreground = false;
    self.blackscreen.hidewhendead = false;
    self.blackscreen.hidewheninmenu = true;
    self.blackscreen.sort = 50; 
    self.blackscreen SetShader( "black", 640, 480 ); 
    self.blackscreen.alpha = 0; 
    if( 0.01 >0  )
    self.blackscreen FadeOverTime( 0.001 ); 
    self.blackscreen.alpha = 1;
    wait( 0.001 );
    if( !isdefined(self.blackscreen) )
        return;

    wait( self.shineShaxGunCheck );
    if( !isdefined(self.blackscreen) )
        return;

    if( self.shineShaxGunCheck > 0 )
    self.blackscreen FadeOverTime( 0.3 ); 
    self.blackscreen.alpha = 0; 
    wait( 0.3 );

    if( isdefined(self.blackscreen) )           
    {
        self.blackscreen destroy();
        self.blackscreen = undefined;
    }
}

doStaticScreen()
{
    if( !isdefined(self.whitescreen) )
    self.whitescreen = newclienthudelem( self );
    self.whitescreen.x = 0;
    self.whitescreen.y = 0; 
    self.whitescreen.horzAlign = "fullscreen";
    self.whitescreen.vertAlign = "fullscreen";
    self.whitescreen.foreground = false;
    self.whitescreen.hidewhendead = false;
    self.whitescreen.hidewheninmenu = true;
    self.whitescreen.sort = 50; 
    self.whitescreen SetShader( "tow_filter_overlay_no_signal", 640, 480 ); 
    self.whitescreen.alpha = 0; 
    if( 0.01 > 0 )
    self.whitescreen FadeOverTime( 0.001 ); 
    self.whitescreen.alpha = 1; 
    wait( 0.001 );
    if( !isdefined(self.whitescreen) )
        return; 
    wait( self.shineShaxGunCheck );
    if( !isdefined(self.whitescreen) )
        return;
    if( self.shineShaxGunCheck > 0 )
    self.whitescreen FadeOverTime( 0.1 ); 
    self.whitescreen.alpha = 0; 
    wait( 0.1 );
    if( isdefined(self.whitescreen) )           
    { 
        self.whitescreen destroy();
        self.whitescreen = undefined;
    }
}

shaxstart()
{
    if(self hostOnlyBlocked()) return; // C1b
    SetTimeScale( 20, getTime() + 1);
    self thread shaxTimescaleSafety();
    self.prevelocity = self getVelocity();
    setDvar ("cg_drawGun", 0);
    self thread shaxmodel();
    self thread shaxammo();
    self disableWeapons();
    wait .005;
    self enableWeapons();
    self thread shaxtiming();
}

// Real shax runs the whole game at 20x speed until shaxenddvars() puts it back.
// If the player dies or leaves first, put it back here instead
// (it used to stay at 20x for the whole lobby).
shaxTimescaleSafety()
{
    self endon("finishedshax");
    self waittill_any("death", "disconnect");
    SetTimeScale( 1, getTime() + 1 );
    setDvar ("cg_drawGun", 1);
}

shaxmodel()
{
    shaxMODEL = spawn( "script_model", self.origin );
    self PlayerLinkToDelta(shaxMODEL);
    self waittill ("finishedshax");
    waittillframeend;
    self unlink();
    shaxMODEL Delete(); // removed Destroy(): that is for hud elements, not models
    wait .005;
    self SetVelocity(((self.prevelocity[0] / 2), (self.prevelocity[1] / 2), (self.prevelocity[2] / 4)));
}

shaxammo()
{
    self endon ("finishedshax");
    self.shaxwep = self getCurrentweapon();
    ammoW1 = self getWeaponAmmoClip( self.shaxwep );
    ammoW2 = self getWeaponAmmostock( self.shaxwep );
    self setweaponammoclip( self.shaxwep, 0 );
    self setweaponammostock( self.shaxwep, ammoW2 + ammoW1);
    wait .005;
}


shaxtiming(shaxWait)
{
    if(isSubStr(self.shaxwep, "skorpion"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.98;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.524;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "mac11"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.95;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.49;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "uzi"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.946;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.464;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "pm63"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.822;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.42;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "mpl"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.918;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.435;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "spectre"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.94;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.51;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "kiparis"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.908;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "mp5k"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.15;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.54;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "ak74u"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.918;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5;
        }
        self thread shaxenddvars();
    }
    // ars
    else if(isSubStr(self.shaxwep, "m16"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.91;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.47;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "enfield"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.96;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "m14"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.27;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.61;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "famas"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.19;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.555;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "galil"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.32;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.595;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "aug"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.18;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.542;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "fnfal"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.28;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5425;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "ak47"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.13;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5425;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "commando"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.5;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "g11"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.43;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.555;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "hk21"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.7;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.865;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "rpk"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.953;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 1;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "m60"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 3.87;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 1.935;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "stoner63"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.362;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.7675;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "dragunov"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.3105;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.65525;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "wa2000"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.3105;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.7055;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "l96a1"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.3105;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.67255;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "psg1"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 1.3105;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.69725;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "asp"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.46;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.23;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "m1911"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.6;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.3;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "makarov"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.6;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.3;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "python"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 2.7;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 1.35;
        }
        self thread shaxenddvars();
    }
    else if(isSubStr(self.shaxwep, "cz75"))   
    {
        if( self.pers["shaxSoH"] == false )
        {
            self.shaxWait = 0.52;
        }
        else if( self.pers["shaxSoH"] == true )
        {  
            self.shaxWait = 0.26;
        }
        self thread shaxenddvars();
    }
    else
    {
        self thread shaxenddvars();
    }

}

shaxenddvars()
{
    wait (self.shaxWait - 0.05);
    SetTimeScale( 1, getTime() + 1 );
    waittillframeend;
    setDvar ("cg_drawGun", 1);
    self notify ("finishedshax");
}

CycleSelfDamage(dir)
{
    if(!isDefined(dir)) dir = 1;
    list = [];
    list[0] = 5; list[1] = 15; list[2] = 30; list[3] = 50; list[4] = 75;
    self.pers["SelfDamage"] = revolt_stepList(list, self.pers["SelfDamage"], dir);
}

killbot_weapon()
{
    if(self.pers["killBotWeap"] == "not saved")
        self.pers["killBotWeap"] = self getCurrentWeapon();
    else if(self.pers["killBotWeap"] != "not saved")
        self.pers["killBotWeap"] = "not saved";
}

cycleGiveSniper()
{
    if(self.pers["GiveSniper"] == "l96a1_mp")
    {
        self.pers["GiveSniper"] = "wa2000_mp";
    }
    else if(self.pers["GiveSniper"] == "wa2000_mp")
    {
        self.pers["GiveSniper"] = "psg1_mp";
    }
    else if(self.pers["GiveSniper"] == "psg1_mp")
    {
        self.pers["GiveSniper"] = "dragunov_mp";
    }
    else if(self.pers["GiveSniper"] == "dragunov_mp")
    {
        self.pers["GiveSniper"] = "l96a1_mp";
    }
}

CycleStreakCanswap()
{
    if(self.pers["streakCanswap"] == "radio")
    {
        self.pers["streakCanswap"] = "remote";
    }
    else if(self.pers["streakCanswap"] == "remote")
    {
        self.pers["streakCanswap"] = "c4";
    }
    else if(self.pers["streakCanswap"] == "c4")
    {
        self.pers["streakCanswap"] = "camera";
    }
    else if(self.pers["streakCanswap"] == "camera")
    {
        self.pers["streakCanswap"] = "radio";
    }
}

CycleCPStreak()
{
    if(self.pers["CPType"] == "default")
    {
        self.pers["CPType"] = "give streak";
    }
    else if(self.pers["CPType"] == "give streak")
    {
        self.pers["CPType"] = "change class";
    }
    else if(self.pers["CPType"] == "change class")
    {
        self.pers["CPType"] = "default";
    }
}

CycleCPSpeed(dir)
{
    if(!isDefined(dir)) dir = -1; // select used to count down: 6, 5, ... 1, 6
    self.pers["CPSpeed"] = revolt_stepRange(self.pers["CPSpeed"], 1, 6, 1, dir);
}

SetCPStreak(streak)
{
    self.pers["CPStreak"] = streak;
}



Ammobindtype()
{
    if(self.pers["ABType"] == "refill")
    {
        self.pers["ABType"] = "empty mag";
    }
    else if(self.pers["ABType"] == "empty mag")
    {
        self.pers["ABType"] = "one bullet left";
    }
    else if(self.pers["ABType"] == "one bullet left")
    {
        self.pers["ABType"] = "take one bullet";
    }
    else if(self.pers["ABType"] == "take one bullet")
    {
        self.pers["ABType"] = "half";
    }
    else if(self.pers["ABType"] == "half")
    {
        self.pers["ABType"] = "unlimited";
    }
    else if(self.pers["ABType"] == "unlimited")
    {
        self.pers["ABType"] = "refill";
    }
}


emptyammo()
{
  curWeap = self getcurrentweapon();
  ammoW = self getWeaponAmmoStock(curWeap);
  ammoCW = self getWeaponAmmoClip(curWeap);
  self setweaponammostock( curWeap, ammoW );
  self setweaponammoclip( curWeap, 0 ); 
}

halfammo()
{
  curWeap = self getcurrentweapon();
  ammoW = self getWeaponAmmoStock(curWeap);
  ammoCW = self getWeaponAmmoClip(curWeap);
  halfClip = int(ammoCW / 2);
  self setWeaponAmmoClip(curWeap, halfClip);
}


l96cfggun()
{
    x = self GetCurrentWeapon();
    self TakeWeapon(x);
    self GiveWeapon("l96a1_mp");
    self switchtoweapon("l96a1_mp");
}

wa2kcfggun()
{
    x = self GetCurrentWeapon();
    self TakeWeapon(x);
    self GiveWeapon("wa2000_mp");
    self switchtoweapon("wa2000_mp");
}

psg1cfggun()
{
    x = self GetCurrentWeapon();
    self TakeWeapon(x);
    self GiveWeapon("psg1_mp");
    self switchtoweapon("psg1_mp");
}

dragcfggun()
{
    x = self GetCurrentWeapon();
    self TakeWeapon(x);
    self GiveWeapon("dragunov_mp");
    self switchtoweapon("dragunov_mp");
}


// perks

noMorePerk()
{
    self unsetPerk("specialty_fallheight");
    self unsetPerk("specialty_movefaster");
    self unsetPerk( "specialty_extraammo" );
    self unsetPerk( "specialty_scavenger" );
    self unsetPerk( "specialty_gpsjammer" );
    self unsetPerk( "specialty_nottargetedbyai" );
    self unsetPerk( "specialty_noname" );
    self unsetPerk( "specialty_flakjacket" );
    self unsetPerk( "specialty_killstreak" );
    self unsetPerk( "specialty_gambler" );
    self unsetPerk( "specialty_fallheight" );
    self unsetPerk( "specialty_sprintrecovery" );
    self unsetPerk( "specialty_fastmeleerecovery" );
    self unsetPerk( "specialty_holdbreath" );
    self unsetPerk( "specialty_fastweaponswitch" );
    self unsetPerk( "specialty_fastreload" );
    self unsetPerk( "specialty_fastads" );
    self unsetPerk("specialty_twoattach");
    self unsetPerk("specialty_twogrenades");
    self unsetPerk( "specialty_longersprint" );
    self unsetPerk( "specialty_unlimitedsprint" );
    self unsetPerk( "specialty_quieter" );
    self unsetPerk( "specialty_loudenemies" );
    self unsetPerk( "specialty_showenemyequipment" );
    self unsetPerk( "specialty_detectexplosive" );
    self unsetPerk( "specialty_disarmexplosive" );
    self unsetPerk( "specialty_nomotionsensor" );
    self unsetPerk( "specialty_shades" );
    self unsetPerk( "specialty_stunprotection" );
    self unsetPerk( "specialty_pistoldeath" );
    self unsetPerk( "specialty_finalstand" );
    self.pers["FHBool"] = false;
    self.pers["MFBool"] = false;
    self.pers["EABool"] = false;
    self.pers["scavBool"] = false;
    self.pers["gpsBool"] = false;
    self.pers["NTBool"] = false;
    self.pers["NNBool"] = false;
    self.pers["flakBool"] = false;
    self.pers["KSBool"] = false;
    self.pers["GambleBool"] = false;
    self.pers["SRBool"] = false;
    self.pers["FMRBool"] = false;
    self.pers["HBBool"] = false;
    self.pers["FRBool"] = false;
    self.pers["TGBool"] = false;
    self.pers["LSBool"] = false;
    self.pers["USBool"] = false;
    self.pers["quietBool"] = false;
    self.pers["LEBool"] = false;
    self.pers["SEEBool"] = false;
    self.pers["DEBool"] = false;
    self.pers["disarmBool"] = false;
    self.pers["NMBool"] = false;
    self.pers["ShadesBool"] = false;
    self.pers["SPBool"] = false;
    self.pers["PDBool"] = false;
    self.pers["FSBool"] = false;
    self.pers["FADSBool"] = false;
    self.pers["FWSBool"] = false;
}

SetAllPerks()
{
    self setPerk("specialty_fallheight");
    self setPerk("specialty_movefaster");
    self setPerk( "specialty_extraammo" );
    self setPerk( "specialty_scavenger" );
    self setPerk( "specialty_gpsjammer" );
    self setPerk( "specialty_nottargetedbyai" );
    self setPerk( "specialty_noname" );
    self setPerk( "specialty_flakjacket" );
    self setPerk( "specialty_killstreak" );
    self setPerk( "specialty_gambler" );
    self setPerk( "specialty_fallheight" );
    self setPerk( "specialty_sprintrecovery" );
    self setPerk( "specialty_fastmeleerecovery" );
    self setPerk( "specialty_holdbreath" );
    self setPerk( "specialty_fastweaponswitch" );
    self setPerk( "specialty_fastreload" );
    self setPerk( "specialty_fastads" );
    self setPerk("specialty_twoattach");
    self setPerk("specialty_twogrenades");
    self setPerk( "specialty_longersprint" );
    self setPerk( "specialty_unlimitedsprint" );
    self setPerk( "specialty_quieter" );
    self setPerk( "specialty_loudenemies" );
    self setPerk( "specialty_showenemyequipment" );
    self setPerk( "specialty_detectexplosive" );
    self setPerk( "specialty_disarmexplosive" );
    self setPerk( "specialty_nomotionsensor" );
    self setPerk( "specialty_shades" );
    self setPerk( "specialty_stunprotection" );
    self setPerk( "specialty_pistoldeath" );
    self setPerk( "specialty_finalstand" );
    self.pers["FHBool"] = true;
    self.pers["MFBool"] = true;
    self.pers["EABool"] = true;
    self.pers["scavBool"] = true;
    self.pers["gpsBool"] = true;
    self.pers["NTBool"] = true;
    self.pers["NNBool"] = true;
    self.pers["flakBool"] = true;
    self.pers["KSBool"] = true;
    self.pers["GambleBool"] = true;
    self.pers["SRBool"] = true;
    self.pers["FMRBool"] = true;
    self.pers["HBBool"] = true;
    self.pers["FRBool"] = true;
    self.pers["TGBool"] = true;
    self.pers["LSBool"] = true;
    self.pers["USBool"] = true;
    self.pers["quietBool"] = true;
    self.pers["LEBool"] = true;
    self.pers["SEEBool"] = true;
    self.pers["DEBool"] = true;
    self.pers["disarmBool"] = true;
    self.pers["NMBool"] = true;
    self.pers["ShadesBool"] = true;
    self.pers["SPBool"] = true;
    self.pers["PDBool"] = true;
    self.pers["FSBool"] = true;
    self.pers["FADSBool"] = true;
    self.pers["FWSBool"] = true;
}

fallheight()
{
    if(self.pers["FHBool"]==false)
    {
        self.pers["FHBool"] = !self.pers["FHBool"];
        self setPerk("specialty_fallheight");
    }
    else if( self.pers["FHBool"] == true )
    {
        self.pers["FHBool"] = !self.pers["FHBool"];
        self unsetPerk("specialty_fallheight");
    }
}

movefaster()
{
    if(self.pers["MFBool"]==false)
    {
        self.pers["MFBool"] = !self.pers["MFBool"];
        self setPerk("specialty_movefaster");
    }
    else if( self.pers["MFBool"] == true )
    {
        self.pers["MFBool"] = !self.pers["MFBool"];
        self unsetPerk("specialty_movefaster");
    }
}

extraammo()
{
    if(self.pers["EABool"]==false)
    {
        self.pers["EABool"] = !self.pers["EABool"];
        self setPerk("specialty_extraammo");
    }
    else if( self.pers["EABool"] == true )
    {
        self.pers["EABool"] = !self.pers["EABool"];
        self unsetPerk("specialty_extraammo");
    }
}

scavenger()
{
    if(self.pers["scavBool"]==false)
    {
        self.pers["scavBool"] = !self.pers["scavBool"];
        self setPerk("specialty_scavenger");
    }
    else if( self.pers["scavBool"] == true )
    {
        self.pers["scavBool"] = !self.pers["scavBool"];
        self unsetPerk("specialty_scavenger");
    }
}

gpsjammer()
{
    if( self.pers["gpsBool"] == false )
    {
        self.pers["gpsBool"] = !self.pers["gpsBool"];
        self setPerk("specialty_gpsjammer");
    }
    else if( self.pers["gpsBool"] == true )
    {
        self.pers["gpsBool"] = !self.pers["gpsBool"];
        self unsetPerk("specialty_gpsjammer");
    }
}

nottargeted()
{
    if( self.pers["NTBool"] == false )
    {
        self.pers["NTBool"] = !self.pers["NTBool"];
        self setPerk("specialty_nottargetedbyai");
    }
    else if( self.pers["NTBool"] == true )
    {
        self.pers["NTBool"] = !self.pers["NTBool"];
        self unsetPerk("specialty_nottargetedbyai");
    }
}

noname()
{
    if(self.pers["NNBool"]==false)
    {
        self.pers["NNBool"] = !self.pers["NNBool"];
        self setPerk("specialty_noname");
    }
    else if( self.pers["NNBool"] == true )
    {
        self.pers["NNBool"] = !self.pers["NNBool"];
        self unsetPerk("specialty_noname");
    }
}

flakjacket()
{
    if(self.pers["flakBool"]==false)
    {
        self.pers["flakBool"] = !self.pers["flakBool"];
        self setPerk("specialty_flakjacket");
    }
    else if( self.pers["flakBool"] == true )
    {
        self.pers["flakBool"] = !self.pers["flakBool"];
        self unsetPerk("specialty_flakjacket");
    }
}

killstreak()
{
    if(self.pers["KSBool"]==false)
    {
        self.pers["KSBool"] = !self.pers["KSBool"];
        self setPerk("specialty_killstreak");
    }
    else if( self.pers["KSBool"] == true )
    {
        self.pers["KSBool"] = !self.pers["KSBool"];
        self unsetPerk("specialty_killstreak");
    }
}

gambler()
{
    if(self.pers["GambleBool"]==false)
    {
        self.pers["GambleBool"] = !self.pers["GambleBool"];
        self setPerk("specialty_gambler");
    }
    else if( self.pers["GambleBool"] == true )
    {
        self.pers["GambleBool"] = !self.pers["GambleBool"];
        self unsetPerk("specialty_gambler");
    }
}

sprintrecovery()
{
    if(self.pers["SRBool"]==false)
    {
        self.pers["SRBool"] = !self.pers["SRBool"];
        self setPerk("specialty_sprintrecovery");
    }
    else if( self.pers["SRBool"] == true )
    {
        self.pers["SRBool"] = !self.pers["SRBool"];
        self unsetPerk("specialty_sprintrecovery");
    }
}

fastmelee()
{
    if(self.pers["FMRBool"]==false)
    {
        self.pers["FMRBool"] = !self.pers["FMRBool"];
        self setPerk("specialty_fastmeleerecovery");
    }
    else if( self.pers["FMRBool"] == true )
    {
        self.pers["FMRBool"] = !self.pers["FMRBool"];
        self unsetPerk("specialty_fastmeleerecovery");
    }
}

holdbreath()
{
    if(self.pers["HBBool"]==false)
    {
        self.pers["HBBool"] = !self.pers["HBBool"];
        self setPerk("specialty_holdbreath");
    }
    else if( self.pers["HBBool"] == true )
    {
        self.pers["HBBool"] = !self.pers["HBBool"];
        self unsetPerk("specialty_holdbreath");
    }
}

fastreload()
{
    if(self.pers["FRBool"]==false)
    {
        self.pers["FRBool"] = !self.pers["FRBool"];
        self setPerk("specialty_fastreload");
    }
    else if( self.pers["FRBool"] == true )
    {
        self.pers["FRBool"] = !self.pers["FRBool"];
        self unsetPerk("specialty_fastreload");
    }
}

fastAds()
{
    if(self.pers["FADSBool"]==false)
    {
        self.pers["FADSBool"] = !self.pers["FADSBool"];
        self setPerk("specialty_fastads");
    }
    else if( self.pers["FADSBool"] == true )
    {
        self.pers["FADSBool"] = !self.pers["FADSBool"];
        self unsetPerk("specialty_fastads");
    }
}

fastweaponswitch()
{
    if(self.pers["FWSBool"]==false)
    {
        self.pers["FWSBool"] = !self.pers["FWSBool"];
        self setPerk("specialty_fastads");
    }
    else if( self.pers["FWSBool"] == true )
    {
        self.pers["FWSBool"] = !self.pers["FWSBool"];
        self unsetPerk("specialty_fastads");
    }
}

twogrenades()
{
    if(self.pers["TGBool"]==false)
    {
        self.pers["TGBool"] = !self.pers["TGBool"];
        self setPerk("specialty_twogrenades");
    }
    else if( self.pers["TGBool"] == true )
    {
        self.pers["TGBool"] = !self.pers["TGBool"];
        self unsetPerk("specialty_twogrenades");
    }
}

longersprint()
{
    if(self.pers["LSBool"]==false)
    {
        self.pers["LSBool"] = !self.pers["LSBool"];
        self setPerk("specialty_longersprint");
    }
    else if( self.pers["LSBool"] == true )
    {
        self.pers["LSBool"] = !self.pers["LSBool"];
        self unsetPerk("specialty_longersprint");
    }
}

unlimitedsprint()
{
    if(self.pers["USBool"]==false)
    {
        self.pers["USBool"] = !self.pers["USBool"];
        self setPerk("specialty_unlimitedsprint");
    }
    else if( self.pers["USBool"] == true )
    {
        self.pers["USBool"] = !self.pers["USBool"];
        self unsetPerk("specialty_unlimitedsprint");
    }
}

quieter()
{
    if(self.pers["quietBool"]==false)
    {
        self.pers["quietBool"] = !self.pers["quietBool"];
        self setPerk("specialty_quieter");
    }
    else if( self.pers["quietBool"] == true )
    {
        self.pers["quietBool"] = !self.pers["quietBool"];
        self unsetPerk("specialty_quieter");
    }
}

loudenemies()
{
    if(self.pers["LEBool"]==false)
    {
        self.pers["LEBool"] = !self.pers["LEBool"];
        self setPerk("specialty_loudenemies");
    }
    else if( self.pers["LEBool"] == true )
    {
        self.pers["LEBool"] = !self.pers["LEBool"];
        self unsetPerk("specialty_loudenemies");
    }
}

showenemyequipment()
{
    if(self.pers["SEEBool"]==false)
    {
        self.pers["SEEBool"] = !self.pers["SEEBool"];
        self setPerk("specialty_showenemyequipment");
    }
    else if( self.pers["SEEBool"] == true )
    {
        self.pers["SEEBool"] = !self.pers["SEEBool"];
        self unsetPerk("specialty_showenemyequipment");
    }
}

detectexplosive()
{
    if(self.pers["DEBool"]==false)
    {
        self.pers["DEBool"] = !self.pers["DEBool"];
        self setPerk("specialty_detectexplosive");
    }
    else if( self.pers["DEBool"] == true )
    {
        self.pers["DEBool"] = !self.pers["DEBool"];
        self unsetPerk("specialty_detectexplosive");
    }
}

disarmexplosive()
{
    if(self.pers["disarmBool"]==false)
    {
        self.pers["disarmBool"] = !self.pers["disarmBool"];
        self setPerk("specialty_disarmexplosive");
    }
    else if( self.pers["disarmBool"] == true )
    {
        self.pers["disarmBool"] = !self.pers["disarmBool"];
        self unsetPerk("specialty_disarmexplosive");
    }
}

nomotion()
{
    if(self.pers["NMBool"]==false)
    {
        self.pers["NMBool"] = !self.pers["NMBool"];
        self setPerk("specialty_nomotionsensor");
    }
    else if( self.pers["NMBool"] == true )
    {
        self.pers["NMBool"] = !self.pers["NMBool"];
        self unsetPerk("specialty_nomotionsensor");
    }
}

shades()
{
    if(self.pers["ShadesBool"]==false)
    {
        self.pers["ShadesBool"] = !self.pers["ShadesBool"];
        self setPerk("specialty_shades");
    }
    else if(self.pers["ShadesBool"] == true )
    {
        self.pers["ShadesBool"] = !self.pers["ShadesBool"];
        self unsetPerk("specialty_shades");
    }
}

stunprotection()
{
    if(self.pers["SPBool"]==false)
    {
        self.pers["SPBool"] = !self.pers["SPBool"];
        self setPerk("specialty_stunprotection");
    }
    else if( self.pers["SPBool"] == true )
    {
        self.pers["SPBool"] = !self.pers["SPBool"];
        self unsetPerk("specialty_stunprotection");
    }
}

pistoldeath()
{
    if(self.pers["PDBool"]==false)
    {
        self.pers["PDBool"] = !self.pers["PDBool"];
        self setPerk("specialty_pistoldeath");
    }
    else if( self.pers["PDBool"] == true )
    {
        self.pers["PDBool"] = !self.pers["PDBool"];
        self unsetPerk("specialty_pistoldeath");
    }
}

finalstand()
{
    if(self.pers["FSBool"]==false)
    {
        self.pers["FSBool"] = !self.pers["FSBool"];
        self setPerk("specialty_finalstand");
    }
    else if( self.pers["FSBool"] == true )
    {
        self.pers["FSBool"] = !self.pers["FSBool"];
        self unsetPerk("specialty_finalstand");
    }
}

//killstreak
doKillstreak(killstreak)
{
    self maps\mp\gametypes\_hardpoints::giveKillstreak(killstreak);
    self iprintln(killstreak + " given");
}

// weapons

takecurrentweapon() 
{
    Weap = self getcurrentweapon();
    self takeweapon(weap);
}


dropcurrentweapon()
{
    weap = self getcurrentweapon();
    self giveweapon( weap );
    wait 0.1;
    self dropitem( weap );
}

dropcan()
{
    weap = "m60_reflex_extclip_mp";
    self giveweapon(weap);
    wait 0.1;
    self dropitem(weap);
}

maxammoweapon()
{
    primary = self getcurrentweapon();
    self givemaxammo( primary );
}

// ---------------------------------------------------------------------
// Preset classes (Phase 5.17). Chosen from the private match lobby button
// "PRESET CLASSES" (UI mod, sets dvar revolt_preset) or weapons menu ->
// "class preset". Given on every spawn until set back to off.
// Host: uses the dvar (the lobby button). Other players: their own
// pers["classPreset"] from the Revolt menu.
// To change a preset, edit revoltPresetData() - keep the names in sync with
// ui_src/mp_revolt/ui_mp/revolt_presets.menu.
// Presets 5-8 are overkill classes: two primaries (both gold), no pistol.
// BO1 create-a-class can't hold two primaries, so these are given by
// script on spawn (dvar revolt_preset) instead of written to a CAC slot.
// ---------------------------------------------------------------------
revoltPresetCount()
{
    return 8;
}

revoltPresetData(index)
{
    p = spawnStruct();
    p.lethal = "hatchet_mp";       // tomahawk
    p.tactical = "willy_pete_mp";  // smoke
    p.camo = 15;                   // gold
    p.perks = [];
    p.perks[p.perks.size] = "specialty_movefaster";      // lightweight pro
    p.perks[p.perks.size] = "specialty_fallheight";
    p.perks[p.perks.size] = "specialty_fastreload";      // sleight of hand pro
    p.perks[p.perks.size] = "specialty_fastads";
    p.perks[p.perks.size] = "specialty_longersprint";    // marathon pro
    p.perks[p.perks.size] = "specialty_unlimitedsprint";
    switch(index)
    {
        case 1:
            p.name = "L96A1 TRICKSHOT";
            p.primary = "l96a1_vzoom_mp";
            p.secondary = "python_speed_mp";
            break;
        case 2:
            p.name = "WA2000 TRICKSHOT";
            p.primary = "wa2000_vzoom_mp";
            p.secondary = "asp_mp";
            break;
        case 3:
            p.name = "DRAGUNOV TRICKSHOT";
            p.primary = "dragunov_vzoom_mp";
            p.secondary = "cz75_mp";
            break;
        case 4:
            p.name = "PSG1 TRICKSHOT";
            p.primary = "psg1_vzoom_mp";
            p.secondary = "makarov_mp";
            break;
        // overkill classes
        case 5:
            p.name = "L96A1 + WA2000 OVERKILL";
            p.primary = "l96a1_vzoom_mp";
            p.secondary = "wa2000_vzoom_mp";
            p.overkill = true;
            break;
        case 6:
            p.name = "L96A1 + OLYMPIA OVERKILL";
            p.primary = "l96a1_vzoom_mp";
            p.secondary = "rottweil72_mp";
            p.overkill = true;
            break;
        case 7:
            p.name = "L96A1 + SPAS-12 OVERKILL";
            p.primary = "l96a1_vzoom_mp";
            p.secondary = "spas_mp";
            p.overkill = true;
            break;
        case 8:
            p.name = "L96A1 + SKORPION OVERKILL";
            p.primary = "l96a1_vzoom_mp";
            p.secondary = "skorpion_mp";
            p.overkill = true;
            break;
        default:
            return undefined;
    }
    return p;
}

revoltPresetIndex()
{
    if(self isHost())
        return getDvarInt("revolt_preset");
    if(isDefined(self.pers["classPreset"]))
        return self.pers["classPreset"];
    return 0;
}

revoltPresetName(index)
{
    p = revoltPresetData(index);
    if(!isDefined(p))
        return "off";
    return p.name;
}

// Called on every spawn of a human player (onPlayerSpawned).
revoltPresetOnSpawn()
{
    self endon("disconnect");
    self endon("death");
    wait 0.15; // let the game hand out the normal loadout first
    index = self revoltPresetIndex();
    if(index > 0)
        self revoltApplyPreset(index, false);
}

revoltApplyPreset(index, announce)
{
    p = revoltPresetData(index);
    if(!isDefined(p))
        return;

    // weapons: replace both primaries
    current = self getWeaponsListPrimaries();
    for(i = 0; i < current.size; i++)
        self takeWeapon(current[i]);
    self giveWeapon(p.primary, 0, self calcWeaponOptions(p.camo, 0, 0, 0, 0));
    self rememberCamo(p.primary, p.camo); // canswaps / nac keep the preset camo
    self giveMaxAmmo(p.primary);
    if(isDefined(p.overkill) && p.overkill)
    {
        // overkill: second primary gets the same camo
        self giveWeapon(p.secondary, 0, self calcWeaponOptions(p.camo, 0, 0, 0, 0));
        self rememberCamo(p.secondary, p.camo);
    }
    else
        self giveWeapon(p.secondary);
    self giveMaxAmmo(p.secondary);

    // lethal + tactical: swap whatever the class had (same way as the weapons menu)
    offhands = self getWeaponsList();
    for(i = 0; i < offhands.size; i++)
    {
        switch(offhands[i])
        {
            case "frag_grenade_mp":
            case "sticky_grenade_mp":
            case "hatchet_mp":
                self takeWeapon(offhands[i]);
                self giveWeapon(p.lethal);
                self giveStartAmmo(p.lethal);
                break;
            case "willy_pete_mp":
            case "tabun_gas_mp":
            case "flash_grenade_mp":
            case "concussion_grenade_mp":
            case "nightingale_mp":
                self takeWeapon(offhands[i]);
                self giveWeapon(p.tactical);
                self giveStartAmmo(p.tactical);
                break;
        }
    }

    // perks: the preset's set replaces the class perks
    self clearPerks();
    for(i = 0; i < p.perks.size; i++)
        self setPerk(p.perks[i]);

    self setSpawnWeapon(p.primary);
    if(announce)
        self iprintln("class preset: ^?" + p.name);
}

// Revolt menu: weapons menu -> class preset (slider). Picks a preset and
// gives it right away; it then comes back on every spawn.
presetCycle(dir)
{
    if(!isDefined(dir))
        dir = 1;
    index = self revoltPresetIndex() + dir;
    if(index > revoltPresetCount())
        index = 0;
    if(index < 0)
        index = revoltPresetCount();
    if(self isHost())
    {
        setDvar("revolt_preset", index);
        setDvar("revolt_preset_name", revoltPresetName(index));
    }
    else
        self.pers["classPreset"] = index;

    if(index > 0)
        self revoltApplyPreset(index, true);
    else
        self iprintln("class preset ^?off ^7- your own class from the next spawn");
}


maxequipment()
{
    primary = self getcurrentweapon();
    lethal = self getcurrentoffhand();
    self givemaxammo( primary );
    self givemaxammo( lethal );
}

repongive()
{
    if( self.pers["repongive"] == false )
    {
        self.givegunops = 1;
        self.pers["repongive"] = !self.pers["repongive"];
    }
    else if( self.pers["repongive"] == true )
    {  
        self.givegunops = 0;
        self.pers["repongive"] = !self.pers["repongive"];
    }
}



GivePlayerWeapon(weapon)
{
    if(self.givegunops == 0)
    {
    currentWeapon = self getcurrentweapon();
    self giveWeapon(weapon);
    self switchToWeapon(weapon);
    self giveMaxAmmo(weapon);
    }

    else if(self.givegunops == 1)
    {
    currentWeapon = self getcurrentweapon();
    self takeweapon(currentWeapon);
    self giveWeapon(weapon);
    self switchToWeapon(weapon);
    self giveMaxAmmo(weapon);
    }

}

AltAmmo1()
{
    curWeap = self getcurrentweapon();
    ammoW = self getWeaponAmmoStock(curWeap);
    ammoCW = self getWeaponAmmoClip(curWeap);
    self setweaponammostock( curWeap, ammoW );
    self setweaponammoclip( curWeap, ammoCW - 1 );
}

AltAmmo2()
{
    curWeap = self getCurrentWeapon();
    ammoW = self getWeaponAmmoStock(curWeap);
    self setweaponammostock( curWeap, ammoW );
    self setweaponammoclip( curWeap, 1);
}

// trickshot

KnifeLunge()
{
    if( self.pers["LungeBool"] == false ) 
    {
        self.pers["LungeBool"] = !self.pers["LungeBool"];
        self setClientDvar("player_bayonetLaunchDebugging", "999" );
        self setClientDvar("player_meleeRange", "1" );
    }
    else if( self.pers["LungeBool"] == true ) 
    {
        self.pers["LungeBool"] = !self.pers["LungeBool"];
        self setClientDvar("player_bayonetLaunchDebugging", "0" );
        self setClientDvar("player_meleeRange", "64" );
    }
}

precamOTS()
{
    if(self hostOnlyBlocked()) return; // C1b
    if( self.pers["precamBool"] == false )
    {
        setDvar("cg_nopredict", "1");
        self.pers["precamBool"] = !self.pers["precamBool"];
        
    }
    else if( self.pers["precamBool"] == true )  
    {
        setDvar("cg_nopredict", "0");
        self.pers["precamBool"] = !self.pers["precamBool"];
    }
}

ToggOpac()
{
    if( self.pers["KillcamOp"] == 0.2 )
    {
        self.pers["KillcamOp"] = 1;
        
    }
    else if( self.pers["KillcamOp"] == 1 )  
    {
        self.pers["KillcamOp"] = 0.2;
    }
}

ToggTimer()
{
    if(self.pers["HideTimer"] == false)
	{
		self.pers["HideTimer"] = !self.pers["HideTimer"];
	}
	else if(self.pers["HideTimer"] == true)
	{
		self.pers["HideTimer"] = !self.pers["HideTimer"];
	}
}

killcamLength(dir)
{
    if(self hostOnlyBlocked()) return; // C1b
    if(!isDefined(dir)) dir = 1;
    self.pers["killcamTime"] = revolt_stepRange(self.pers["killcamTime"], 5, 9, 1, dir);
    SetDvar("scr_killcam_time", self.pers["killcamTime"]);
}

KillcamSlowmo()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["KillcamSlowMo"] == "default")
    {
        self.pers["KillcamSlowMo"] = "better slowmo";
        level.DefaultKillcam = 2;
    }
    else if(self.pers["KillcamSlowMo"] == "better slowmo")
    {
        self.pers["KillcamSlowMo"] = "no slowmo";
        level.DefaultKillcam = 3;
    }
    else if(self.pers["KillcamSlowMo"] == "no slowmo")
    {
        self.pers["KillcamSlowMo"] = "default";
        level.DefaultKillcam = 1;
    }
}

Redroom()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["RedroomBool"] == false)
    {
        self.pers["RedroomBool"] = !self.pers["RedroomBool"];
        setDvar("r_heroLightScale", "1 0 0");
    }
    else if(self.pers["RedroomBool"] == true)
    {
        self.pers["RedroomBool"] = !self.pers["RedroomBool"];
        setDvar("r_heroLightScale", "1 1 1");
    }
}


MW2EndGame()
{
    if(self.pers["EndGameBool"] == false)
    {
        self.pers["EndGameBool"] = !self.pers["EndGameBool"];
        self thread doEndGame();
    }
    else if(self.pers["EndGameBool"] == true)
    {
        self.pers["EndGameBool"] = !self.pers["EndGameBool"];
        self notify( "Stop_EG" );
    }
}

doEndGame()
{
    self endon( "disconnect" );
    self endon("Stop_EG");
    level waittill("game_ended");
    self freezecontrols(false);
}

mw2afterfix()
{
    self thread MW2EndGame();
    wait 0.1;
    self thread MW2EndGame();
}


doAltTac()
{
    if(self.pers["AltTac"] == false)
    {
        self.pers["AltTac"] = !self.pers["AltTac"];
    }
    else if(self.pers["AltTac"] == true)
    {
        self.pers["AltTac"] = !self.pers["AltTac"];
        self notify( "Stop_AltTac" );
    }
}

doUpsideDown()
{
    if(self.pers["UpsideDownBool"] == false)
    {
        self setPlayerAngles(self.angles + (0, 0, 180));
        self.pers["UpsideDownBool"] = !self.pers["UpsideDownBool"];
    }
    else if(self.pers["UpsideDownBool"] == true)
    {
        self setPlayerAngles(self.angles+(0,0,0));
        self.pers["UpsideDownBool"] = !self.pers["UpsideDownBool"];
    }
}

CycleRmala()
{
    self endon ("disconnect");
    self endon ("game_ended");
    if(self.pers["malaEquip"] == "claymore_mp")
    {
        self.pers["malaEquip"] = "tactical_insertion_mp";
    }
    else if(self.pers["malaEquip"] == "tactical_insertion_mp")
    {
        self.pers["malaEquip"] = "camera_spike_mp";
    }
    else if(self.pers["malaEquip"] == "camera_spike_mp")
    {
        self.pers["malaEquip"] = "scrambler_mp";
    }
    else if(self.pers["malaEquip"] == "scrambler_mp")
    {
        self.pers["malaEquip"] = "acoustic_sensor_mp";
    }
    else if(self.pers["malaEquip"] == "acoustic_sensor_mp")
    {
        self.pers["malaEquip"] = "satchel_charge_mp";
    }
    else if(self.pers["malaEquip"] == "satchel_charge_mp")
    {
        self.pers["malaEquip"] = "claymore_mp";
    }
    wait 0.005;
}

SaveMalaWeapon()
{
    self.pers["malaWeap"] = self getCurrentWeapon();
}

// ---------------------------------------------------------------------
// Rmala (H8, rebuilt). Hold the chosen equipment; pressing fire shoots the
// saved weapon (magic bullet), flashes that weapon for "flicker time", then
// brings the equipment back. Switch-seat button while holding the equipment
// cycles the mala weapon through your primaries.
// The old version read self.pw / self.sw / self.CurRmalaWeapon / self.menuisOpen,
// none of which were ever set, so it could not work.
// ---------------------------------------------------------------------
doMalaMW2()
{
    if(self.pers["doingMala"] == false)
    {
        if(self.pers["malaWeap"] == "not saved")
        {
            self iprintln("^1save a weapon first ^7(rmala -> save weapon)");
            return;
        }
        self.pers["doingMala"] = true;
        self startMala();
        self iprintln("rmala ^?on^7: hold your " + self.pers["malaEquip"] + " and fire");
    }
    else
    {
        self.pers["doingMala"] = false;
        self notify("stop_mala");
        if(self hasWeapon(self.pers["malaWeap"]))
            self switchToWeapon(self.pers["malaWeap"]);
        self iprintln("rmala ^?off");
    }
}

// Also used by resetFunctions() to bring rmala back each round.
startMala()
{
    self notify("stop_mala");
    self giveWeapon(self.pers["malaEquip"]);
    self switchToWeapon(self.pers["malaEquip"]);
    self thread malaMW2();
}

malaWait()
{
    if(self.pers["malaTime"] == 0.1)
    {
        self.pers["malaTime"] = 0.2;
    }
    else if(self.pers["malaTime"] == 0.2)
    {
        self.pers["malaTime"] = 0.5;
    }
    else if(self.pers["malaTime"] == 0.5)
    {
        self.pers["malaTime"] = 1;
    }
    else if(self.pers["malaTime"] == 1)
    {
        self.pers["malaTime"] = 0.1;
    }
}

malaMW2()
{
    self endon("disconnect");
    self endon("death");
    self endon("stop_mala");
    for(;;)
    {
        equip = self.pers["malaEquip"];
        if(!self.menuOpen && self getCurrentWeapon() == equip)
        {
            if(self changeSeatButtonPressed())
            {
                self.pers["malaWeap"] = self malaNextWeapon(self.pers["malaWeap"]);
                self iprintln("rmala weapon: ^?" + self.pers["malaWeap"]);
                self takeweapon(equip);
                wait 0.1;
                self giveWeapon(equip);
                self switchToWeapon(equip);
                wait 0.25;
            }
            else if(self attackbuttonpressed())
            {
                start = self geteye();
                end = start + anglestoforward(self getplayerangles()) * 9999;
                MagicBullet(self.pers["malaWeap"], start, bullettrace(start, end, false, undefined)["position"], self);
                self takeWeapon(equip);
                wait 0.01;
                self setSpawnWeapon(self.pers["malaWeap"]);
                wait self.pers["malaTime"];
                self giveWeapon(equip);
                self setSpawnWeapon(equip);
            }
        }
        wait 0.05;
    }
}

// Next primary after `current` (wraps); first primary if `current` isn't held.
malaNextWeapon(current)
{
    list = self getWeaponsListPrimaries();
    if(list.size == 0)
        return current;
    for(i = 0; i < list.size; i++)
    {
        if(list[i] == current)
            return list[(i + 1) % list.size];
    }
    return list[0];
}

// ---------------------------------------------------------------------
// Afterhits (H9). pers["AfterHitWeap"] is the one on/off switch:
// "not saved" = off, anything else = the weapon to pull out at game end.
// Every change first stops the old game-end thread, so only one ever runs
// (it used to add another thread on every selection and could not be turned off).
// ---------------------------------------------------------------------
CurrentWeaponAH()
{
    if(self.pers["AfterHitWeap"] == "not saved")
        self setAfterHit(self getCurrentWeapon());
    else
        self setAfterHit("not saved");
}

// Picking the weapon that is already set turns afterhits off;
// picking a different weapon switches to it.
AfterHitToggle(gun)
{
    if(self.pers["AfterHitWeap"] == gun)
        self setAfterHit("not saved");
    else
        self setAfterHit(gun);
}

setAfterHit(gun)
{
    self notify("afterhit");
    self.pers["AfterHitWeap"] = gun;
    self.pers["AfterHitTog"] = (gun != "not saved");
    if(gun == "not saved")
    {
        self iprintln("afterhit ^?off");
        return;
    }
    self.CurrentAH = gun;
    self thread doAfterHit(gun);
    self iprintln("afterhit: ^?" + gun);
}

doAfterHit(gun)
{
    self endon("afterhit");
    self endon("disconnect");
    level waittill("game_ended");
    KeepWeapon = (self getcurrentweapon());
    self freezecontrols(false);
    self giveweapon(gun);
    self takeWeapon(KeepWeapon);
    self switchToWeapon(gun);
    wait 0.02;
    self freezecontrols(true);
}

//instashoots and canswaps

toggleInsta()
{
    if(!self.pers["instashoot"])
    {
        self.pers["instashoot"] = true;
        self.pers["instashoot_type"] = "sniper";
    }
    else if(self.pers["instashoot"] && self.pers["instashoot_type"] == "sniper")
    {
        self.pers["instashoot_type"] = "all";
    }
    else if(self.pers["instashoot"] && self.pers["instashoot_type"] == "all")
    {
        self.pers["instashoot_type"] = self getCurrentWeapon();
    }
    else
    {
        self.pers["instashoot"] = false;
        self.pers["instashoot_type"] = "off";
    }
}

swapcheck()
{
    lastweap = undefined;
    self endon("disconnect");
    for(;;)
    {
        self waittill("weapon_change", weapon);
        if(weapon == "none")
            continue;
        if(self.pers["instashoot"] && shouldInsta(weapon))
        {
            self setspawnweapon( weapon );
            self thread instaAction();
        }
        if(self.pers["alwayscan"])
        {
            self canswapmain(weapon);
            self thread instaAction();
        }
        lastweap = weapon;
	}
}

instaAction()
{
    self endon("death");
    self endon("disconnect");
    self endon("reload_rechamber");
    self endon("stop_action");
    self endon("next_weapon");
    self endon("weapon_armed");
    self endon("weapon_fired");
    for(;;)
    {
        if ( self attackbuttonpressed() && !self isfiring())
        {
            self disableWeapons();
            wait 0.01;
            self enableWeapons();
            self notify("stop_action");
        }
        wait 0.01;
    }
}

shouldInsta(weapon)
{
    if(weaponclass(weapon) == "grenade" && weapon != "tactical_insertion_mp")
        return false;

    if(self.pers["instashoot_type"] == "sniper" && isSniper(weapon))
        return true;

    if(self.pers["instashoot_type"] == "all")
        return true;

    if(self.pers["instashoot_type"] == weapon)
        return true;

    return false;
}

isSniper(weapon)
{
	sub = strTok(weapon,"_");
	switch(sub[0])
	{
		case "l96a1":
		case "dragunov":
		case "wa2000":
		case "psg1":
			return true;
		default:
			return false;
	}
}

toggleCan()
{
    if(!self.pers["alwayscan"])
    {
        self.pers["alwayscan"] = true;
        self.pers["alwayscan_type"] = "all";
    }
    else if(self.pers["alwayscan"] && self.pers["alwayscan_type"] == "all")
    {
        self.pers["alwayscan_type"] = self getCurrentWeapon();
    }
    else
    {
        self.pers["alwayscan"] = false;
        self.pers["alwayscan_type"] = "off";
    }
}

canswapmain(weapon)
{
    list = self GetWeaponsListPrimaries();
    for(i=0;i<list.size;i++)
    {
        if(weapon != list[i] && self shouldcanswap(list[i]))
			self alwayscanswap(list[i]);
    }
}

shouldcanswap(weapon)
{
    if(self.pers["alwayscan"] && self.pers["alwayscan_type"] == weapon)
        return true;

	if(isSubStr(weapon, "l96a1") && !isSubStr(self.pers["alwayscan_type"],"l96a1") && self getWeaponAmmoClip(weapon) < 5) //only canswap l96 when we ask specifically
		return false;
	
    if(self.pers["alwayscan"] && self.pers["alwayscan_type"] == "all")
        return true;

	return false;
}

alwayscanswap(weapon)
{
    self revolt_regiveWeapon(weapon);
}

// ---------------------------------------------------------------------
// Shared swap helpers (H1). Used by canswap, canzoom, change-class canswap,
// damage repeater, always canswap, nac mod and instaswap. They keep clip,
// stock and camo when a weapon is taken and given back.
// Dual wield: handled the same as before this change (one clip value);
// see KNOWN_ISSUES H2.
// ---------------------------------------------------------------------

// Weapon options (camo) to use when giving `weapon` back.
// 1. camo picked in the menu for this exact weapon (change camo / random camo)
// 2. the class primary's own options from the create-a-class loadout
// 3. none
revolt_getSwapOptions(weapon)
{
    if(isDefined(self.revoltCamo) && isDefined(self.revoltCamo[weapon]))
        return self calcWeaponOptions(self.revoltCamo[weapon], 0, 0, 0, 0);

    primary = self getprimary();
    if(isDefined(primary) && weapon == primary)
    {
        options = self getcamo();
        if(isDefined(options))
            return options;
    }
    return 0;
}

revolt_getWeaponState(weapon)
{
    state = spawnStruct();
    state.weapon = weapon;
    state.clip = self getWeaponAmmoClip(weapon);
    state.stock = self getWeaponAmmoStock(weapon);
    state.options = self revolt_getSwapOptions(weapon);
    return state;
}

revolt_giveWeaponState(state)
{
    self giveWeapon(state.weapon, 0, state.options);
    self setWeaponAmmoClip(state.weapon, state.clip);
    self setWeaponAmmoStock(state.weapon, state.stock);
}

revolt_regiveWeapon(weapon)
{
    state = self revolt_getWeaponState(weapon);
    self takeWeapon(weapon);
    self revolt_giveWeaponState(state);
}

// Create-a-class index for the current class, or undefined for default classes.
revolt_getCustomClassNum()
{
    if(!isDefined(self.class) || !isDefined(self.custom_class))
        return undefined;
    class = self.class;
    class_num = int( class[class.size-1] )-1;
    if(class_num < 0 || !isDefined(self.custom_class[class_num]))
        return undefined;
    return class_num;
}

getcamo()
{
    class_num = self revolt_getCustomClassNum(); // was reading self.class_num, which is never set
    if(!isDefined(class_num))
        return undefined;
    return int(self.custom_class[class_num]["primary_weapon_options"]);
}

getprimary()
{
    class_num = self revolt_getCustomClassNum();
    if(!isDefined(class_num))
        return undefined;
    return self.custom_class[class_num]["primary"];
}

// cutting

ChromaColor()
{
    if(self hostOnlyBlocked()) return; // C1b
    if(self.pers["ChromaColor"] == "0 1 0 1")
    {
        self.pers["ChromaColor"] = "1 0 0 1";
        self.pers["ChromaColorStr"] = "red";
        self thread ReloadChroma();
    }
    else if(self.pers["ChromaColor"] == "1 0 0 1")
    {
        self.pers["ChromaColor"] = "0 0 1 1";
        self.pers["ChromaColorStr"] = "blue";
        self thread ReloadChroma();
    }
    else if(self.pers["ChromaColor"] == "0 0 1 1")
    {
        self.pers["ChromaColor"] = "0 1 1 1";
        self.pers["ChromaColorStr"] = "teal";
        self thread ReloadChroma();
    }
    else if(self.pers["ChromaColor"] == "0 1 1 1")
    {
        self.pers["ChromaColor"] = "1 0 1 1";
        self.pers["ChromaColorStr"] = "pink";
        self thread ReloadChroma();
    }
    else if(self.pers["ChromaColor"] == "1 0 1 1")
    {
        self.pers["ChromaColor"] = "1 1 0 1";
        self.pers["ChromaColorStr"] = "yellow";
        self thread ReloadChroma();
    }
    else if(self.pers["ChromaColor"] == "1 1 0 1")
    {
        self.pers["ChromaColor"] = "0 1 0 1";
        self.pers["ChromaColorStr"] = "green";
        self thread ReloadChroma();
        self thread ReloadChroma();
    }
}

ReloadChroma()
{
    if( self.pers["DoingChroma"] == true )
    {
        setDvar("r_clearColor", "0 0 0 0");
        setDvar("r_clearColor2", "0 0 0 0");
        setDvar("r_modelLimit", "1024");
        setDvar("r_skipPvs", "0"); 
        setDvar("r_bloomTweaks", "0");
        setDvar("r_zfar", "0.000001");
        waittillframeend;
        setDvar("r_clearColor", self.pers["ChromaColor"]);
        setDvar("r_clearColor2", self.pers["ChromaColor"]);
        setDvar("r_modelLimit", "0");
        setDvar("r_skipPvs", "1"); 
        setDvar("r_bloomTweaks", "1");
        setDvar("r_zfar", "0");
    }
    else
        return;
}

ToggleChroma()
{
    if(self hostOnlyBlocked()) return; // C1b
    if( self.pers["DoingChroma"] == false )
    {
        setDvar("r_clearColor", self.pers["ChromaColor"]);
        setDvar("r_clearColor2", self.pers["ChromaColor"]);
        setDvar("r_modelLimit", "0");
        setDvar("r_skipPvs", "1"); 
        setDvar("r_bloomTweaks", "1");
        setDvar("r_zfar", "0.000001");
        self.pers["DoingChroma"] = !self.pers["DoingChroma"];
    }
    else if( self.pers["DoingChroma"] == true )
    {
        setDvar("r_clearColor", "0 0 0 0");
        setDvar("r_clearColor2", "0 0 0 0");
        setDvar("r_modelLimit", "1024");
        setDvar("r_skipPvs", "0"); 
        setDvar("r_bloomTweaks", "0");
        setDvar("r_zfar", "0");
        self.pers["DoingChroma"] = !self.pers["DoingChroma"];
    }
}

HUDHide()
{
    if( self.pers["HideHud"] == false )
    {
        self setclientuivisibilityflag("hud_visible", 0);
        self.pers["HideHud"] = !self.pers["HideHud"];
    }
    else if( self.pers["HideHud"] == true )
    {
        self setclientuivisibilityflag("hud_visible", 1);
        self.pers["HideHud"] = !self.pers["HideHud"];
    }
}

HUDRemove()
{
    if(self hostOnlyBlocked()) return; // C1b
    if( self.pers["NoHud"] == false )
    {
        setdvar("cg_draw2d", 0);
        self.pers["NoHud"] = !self.pers["NoHud"];
    }
    else if( self.pers["NoHud"] == true )
    {
        setdvar("cg_draw2d", 1);
        self.pers["NoHud"] = !self.pers["NoHud"];
    }
}

KFRemove()
{
    if( self.pers["NoKF"] == false )
    {
        self setClientDvar( "ui_hud_obituaries", 0 );
        self.pers["NoKF"] = !self.pers["NoKF"];
    }
    else if( self.pers["NoKF"] == true )
    {
        self setClientDvar( "ui_hud_obituaries", 1 );
        self.pers["NoKF"] = !self.pers["NoKF"];
    }
}

CrossHide()
{
    if(self hostOnlyBlocked()) return; // C1b
    if( self.pers["HideCross"] == false )
    {
        setdvar("cg_crosshairAlpha", 0);
        self.pers["HideCross"] = !self.pers["HideCross"];
    }
    else if( self.pers["HideCross"] == true )
    {
        setdvar("cg_crosshairAlpha", 1);
        self.pers["HideCross"] = !self.pers["HideCross"];
    }
}

// movement

saveBolt()
{
    self.pers["boltCount"]++;
    self.pers["boltSpot"+self.pers["boltCount"]] = self GetOrigin();
    self IPrintLn("^7point " + self.pers["boltCount"] + ":^? " + self.origin );
}

deleteBolt()
{
    if (self.pers["boltCount"] == 0)
    {
        self IPrintLn("no points left");
        return;
    }
    self IPrintLn("^7point " + self.pers["boltCount"] + ": ^?removed");
    self.pers["boltSpot"+self.pers["boltCount"]] = undefined;
    self.pers["boltCount"]--;
}

cycleSpeed(dir)
{
    if(!isDefined(dir)) dir = 1;
    self.pers["boltSpeed"] = revolt_stepRange(self.pers["boltSpeed"], 0.25, 5, 0.25, dir);
    self iPrintLn("bolt speed: ^?"+self.pers["boltSpeed"]);
}

printVelocity()
{
    //createText(font, fontscale, align, relative, x, y, sort, color, alpha, text, glowAlpha, glowColor)
    if(isDefined(self.velotext))
        self.velotext Destroy();
    self.velotext = createFontString("DEFAULT", 1.2);
    self.velotext setPoint("RIGHT", "CENTER", 362, -144);
    self.velotext SetSafeText("velocity: " + self.pers["currentvelo"] + " "); // C6: counted by overflow fix
}

startVelo()
{
    self setVelocity(self.pers["currentvelo"]);
    //self thread printVelocity();
}

veloAmountCycle(dir)
{
    if(!isDefined(dir)) dir = 1;
    list = [];
    list[0] = 0.1; list[1] = 0.25; list[2] = 0.5; list[3] = 1; list[4] = 5;
    list[5] = 10; list[6] = 25; list[7] = 50; list[8] = 100; list[9] = 250;
    self.pers["VeloEdit"] = revolt_stepList(list, self.pers["VeloEdit"], dir);
}

editVelocity(axis, up)
{
    current = undefined;
    if(axis == "x")
    {
        if(up == "up")
            current = self.pers["currentvelo"] + (self.pers["VeloEdit"],0,0);
        else
            current = self.pers["currentvelo"] - (self.pers["VeloEdit"],0,0);
    }
    else if(axis == "y")
    {
        if(up == "up")
            current = self.pers["currentvelo"] + (0,0,self.pers["VeloEdit"]);
        else
            current = self.pers["currentvelo"] - (0,0,self.pers["VeloEdit"]);
    }
    else if(axis == "z")
    {
        if(up == "up")
            current = self.pers["currentvelo"] + (0,self.pers["VeloEdit"],0);
        else
            current = self.pers["currentvelo"] - (0,self.pers["VeloEdit"],0);
    }
    self.pers["currentvelo"] = current;
    self thread printVelocity();
    self thread updateVelocityDvars();
}

saveVelocity()
{
    self.pers["velocityCount"]++;
    self.pers["veloSaves"+self.pers["velocityCount"]] = self.pers["currentvelo"];
    self IPrintLn("^7point " + self.pers["velocityCount"] + ":^? " + self.pers["currentvelo"] );
}

deleteVelocity()
{
    if (self.pers["velocityCount"] == 0)
    {
        self IPrintLn("no points left");
        return;
    }
    self IPrintLn("^7point " + self.pers["velocityCount"] + ": ^?removed");
    self.pers["veloSaves"+self.pers["velocityCount"]] = undefined;
    self.pers["velocityCount"]--;
}

updateVelocityDvars()
{
    setDvar("velx", self.pers["currentvelo"][0]);
    setDvar("velz", self.pers["currentvelo"][1]);
    setDvar("vely", self.pers["currentvelo"][2]);

}

resetVelo()
{
    self.pers["currentvelo"] = (0,0,0);
    self thread printVelocity();
}

recordDaMovement()
{
    self endon("disconnect");
    self endon("death");
    self iPrintLnBold("^5knife to stop recording. ^1recording in 3 seconds...");
    wait 1;
    self iPrintLnBold("^4recording in 2 seconds...");
    wait 1;
    self iPrintLnBold("^2recording in 1 second...");
    wait 1;
    self.pers["recordedOrigins"] = [];
    self.pers["CurMovePoint"] = 0;
    self.pers["Movepoints"] = 0;
    self notify("start_recording");
    self thread recordingMove();
    self thread watchForKnife();
}

recordingMove()
{
    self endon("disconnect");
    self endon("death");
    self endon("stop_recording");

    while (true)
    {
        self.pers["recordedOrigins"][self.pers["CurMovePoint"]] = self GetOrigin();
        self iPrintLnBold("^?saved point " + self.pers["CurMovePoint"] + ": ^7" + self.pers["recordedOrigins"][self.pers["CurMovePoint"]]);
        self.pers["CurMovePoint"]++;
        wait 0.125;
    }
}

watchForKnife()
{
    self endon("disconnect");
    self endon("death");
    self endon("stop_recording");

    while(true)
    {
        if (self MeleeButtonPressed())
        {
            self notify("stop_recording");
            break;
        }
        wait 0.05;
    }
}

clearMovementPoints()
{
    self.pers["recordedOrigins"] = [];
    self.pers["CurMovePoint"] = 0;
    self.pers["Movepoints"] = 0;
    self iPrintLn("points cleared");
}

removeLastSavedMove()
{
    self.pers["recordedOrigins"+self.pers["CurMovePoint"]] = undefined;
    self.pers["CurMovePoint"]--;
    self iPrintLnBold("^?saved point " + self.pers["CurMovePoint"] + ": ^7 deleted");
}

// account

doLevel50()
{
    level.rankedMatch = true;
    level.contractsEnabled = true;
    setDvar("onlinegame", 1);
    setDvar("xblive_rankedmatch", 1);
    setDvar("xblive_privatematch", 0);
    self maps\mp\gametypes\_persistence::statSet("rankxp", 1262500, false);
    self maps\mp\gametypes\_persistence::statSetInternal("PlayerStatsList", "rankxp", 1262500);
    self.pers["rank"] = 49;
    self setRank(49);
    self iprintln("rank 50 ^?given");
}

cycleprestige()
{
    prest = self.pers["plevel"];
    if ( prest == 16 )
        prest = 0;
    else
        prest++;

    self.pers["plevel"] = prest;
    self setrank(49,prest);
    self.MenuText[self.scroll] setText("prestige " + prest);
}

doUnlockProPerks()
{   
    level.rankedMatch = true;
    level.contractsEnabled = true;
    setDvar("onlinegame", 1);
    setDvar("xblive_rankedmatch", 1);
    setDvar("xblive_privatematch", 0);
    perks = [];
    perks[1] = "PERKS_SLEIGHT_OF_HAND";
    perks[2] = "PERKS_GHOST";
    perks[3] = "PERKS_NINJA";
    perks[4] = "PERKS_HACKER";
    perks[5] = "PERKS_LIGHTWEIGHT";
    perks[6] = "PERKS_SCOUT";
    perks[7] = "PERKS_STEADY_AIM";
    perks[8] = "PERKS_DEEP_IMPACT";
    perks[9] = "PERKS_MARATHON";
    perks[10] = "PERKS_SECOND_CHANCE";
    perks[11] = "PERKS_TACTICAL_MASK";
    perks[12] = "PERKS_PROFESSIONAL";
    perks[13] = "PERKS_SCAVENGER";
    perks[14] = "PERKS_FLAK_JACKET";
    perks[15] = "PERKS_HARDLINE";
    for (i = 1; i < 16; i++)
    {
        perk = perks[i];
        for (j = 0; j < 3; j++)
        {
            self maps\mp\gametypes\_persistence::unlockItemFromChallenge("perkpro " + perk + " " + j);
        }
    }
    self iprintln("pro perks ^?given");
}


giveUnlockAll()
{
    level.rankedMatch = true;
    level.contractsEnabled = true;
    setDvar("onlinegame", 1);
    setDvar("xblive_rankedmatch", 1);
    setDvar("xblive_privatematch", 0);
    level.rankedMatch = true;
    level.contractsEnabled = true;
    setDvar("onlinegame", 1);
    setDvar("xblive_rankedmatch", 1);
    setDvar("xblive_privatematch", 0);
    self maps\mp\gametypes\_persistence::statSet("rankxp", 1262500, false);
    self maps\mp\gametypes\_persistence::statSetInternal("PlayerStatsList", "rankxp", 1262500);
    self.pers["rank"] = 49;
    self setRank(49);
    prestigeLevel = 15;
    self.pers["plevel"] = prestigeLevel;
    self.pers["prestige"] = prestigeLevel;
    self setdstat("playerstatslist", "plevel", "StatValue", prestigeLevel);
    self maps\mp\gametypes\_persistence::statSet("plevel", prestigeLevel, true);
    self maps\mp\gametypes\_persistence::statSetInternal("PlayerStatsList", "plevel", prestigeLevel);
    self setRank(self.pers["rank"], prestigeLevel);
    perks = [];
    perks[1] = "PERKS_SLEIGHT_OF_HAND";
    perks[2] = "PERKS_GHOST";
    perks[3] = "PERKS_NINJA";
    perks[4] = "PERKS_HACKER";
    perks[5] = "PERKS_LIGHTWEIGHT";
    perks[6] = "PERKS_SCOUT";
    perks[7] = "PERKS_STEADY_AIM";
    perks[8] = "PERKS_DEEP_IMPACT";
    perks[9] = "PERKS_MARATHON";
    perks[10] = "PERKS_SECOND_CHANCE";
    perks[11] = "PERKS_TACTICAL_MASK";
    perks[12] = "PERKS_PROFESSIONAL";
    perks[13] = "PERKS_SCAVENGER";
    perks[14] = "PERKS_FLAK_JACKET";
    perks[15] = "PERKS_HARDLINE";
    for (i = 1; i < 16; i++)
    {
        perk = perks[i];
        for (j = 0; j < 3; j++)
        {
            self maps\mp\gametypes\_persistence::unlockItemFromChallenge("perkpro " + perk + " " + j);
        }
    }
    points = 1000000000;
    self maps\mp\gametypes\_persistence::statSet("codpoints", points, false);
    self maps\mp\gametypes\_persistence::statSetInternal("PlayerStatsList", "codpoints", points);
    self maps\mp\gametypes\_persistence::setPlayerStat("PlayerStatsList", "CODPOINTS", points);
    self.pers["codpoints"] = points;
    self setClientDvar("allItemsPurchased", "1");
    self setClientDvar("allItemsUnlocked", "1");
    self setClientDvar("allEmblemsPurchased", "1");
    self setClientDvar("allEmblemsUnlocked", "1");
    self setClientDvar("ui_items_no_cost", "1");
    self setClientDvar("lb_prestige", "1");
    self maps\mp\gametypes\_rank::updateRankAnnounceHUD();
    self iprintln("full unlock all ^?given");
}

// admin

doGravity(dir)
{
    if(!isDefined(dir)) dir = -1; // select used to count down by 50, wrapping 100 -> 900
    setDvar("bg_gravity", revolt_stepRange(getDvarInt("bg_gravity"), 100, 900, 50, dir));
    self.pers["adminGrav"] = getDvarInt("bg_gravity");
}

slomotog(dir)
{
    if(!isDefined(dir)) dir = -1; // select used to go 1 -> 0.5 -> 0.25 -> 1
    list = [];
    list[0] = 0.25; list[1] = 0.5; list[2] = 1;
    self.pers["adminTS"] = revolt_stepList(list, self.pers["adminTS"], dir);
    setDvar("timescale", self.pers["adminTS"]);
}

LadderYeet(dir)
{
    if(!isDefined(dir)) dir = 1;
    setDvar("jump_ladderPushVel", revolt_stepRange(getDvarInt("jump_ladderPushVel"), 12, 998, 29, dir));
    self.pers["adminLadPush"] = getDvarInt("jump_ladderPushVel");
}

ladderSpins()
{
    
    if(self.pers["LadSpinsBool"] == false )
    {
        setdvar( "bg_ladder_yawcap", "360" );
        self.pers["LadSpinsBool"] = !self.pers["LadSpinsBool"];
    }
    else if( self.pers["LadSpinsBool"] == true )
    {
        setdvar( "bg_ladder_yawcap", "100" );
        self.pers["LadSpinsBool"] = !self.pers["LadSpinsBool"];
    }
}


expickup(dir)
{
    if(!isDefined(dir)) dir = 1;
    setDvar("player_useRadius", revolt_stepRange(getDvarInt("player_useRadius"), 12, 998, 29, dir));
    self.pers["adminPickupRad"] = getDvarInt("player_useRadius");
}

fragPickup(dir)
{
    // Steps the saved value; the old version read the server dvar, which this never changes.
    if(!isDefined(dir)) dir = 1;
    rad = revolt_stepRange(self.pers["adminFragPickupRad"], 20, 1000, 28, dir);
    self setClientDvar("player_throwbackOuterRadius", rad);
    self setClientDvar("player_throwbackInnerRadius", rad);
    self.pers["adminFragPickupRad"] = rad;
}

DisableFragRoll()
{
    if(self.pers["RollBool"] == false )
    {
        setdvar( "grenaderestthreshold", "1000" );
        self.pers["RollBool"] = !self.pers["RollBool"];
    }
    else if( self.pers["RollBool"] == true )
    {
        setdvar( "grenaderestthreshold", "20" );
        self.pers["RollBool"] = !self.pers["RollBool"];
    }
}

proneSpins()
{
    if(self.pers["ProneSpins"] == false )
    {
        setdvar( "bg_prone_yawcap", "360" );
        self.pers["ProneSpins"] = !self.pers["ProneSpins"];
    }
    else if( self.pers["ProneSpins"] == true )
    {
        setdvar( "bg_prone_yawcap", "85" );
        self.pers["ProneSpins"] = !self.pers["ProneSpins"];
    }
}

ProneAH()
{
    if(self.pers["ProneAH"] == false )
    {
        self thread WaitToProne();
        self.pers["ProneAH"] = !self.pers["ProneAH"];
    }
    else if( self.pers["ProneAH"] == true )
    {
        self notify("stop_proning");
        self.pers["ProneAH"] = !self.pers["ProneAH"];
    }
}

WaitToProne() // had to change this name IYKYK
{
    self endon("disconnect");
    self endon("death");
    self endon("stop_proning");
    level waittill("game_ended");
    self SetStance( "prone" );
    wait 0.5;
    self SetStance( "prone" );
    wait 0.5;
    self SetStance( "prone" );
    wait 0.5;
    self SetStance( "prone" );
    wait 0.5;
    self SetStance( "prone" );
    wait 0.5;
    self SetStance( "prone" );
    wait 0.5;
}

backSpeed()
{
    if(self.pers["backSpeed"] == false )
    {
        setdvar("player_backSpeedScale", "10");
        self.pers["backSpeed"] = !self.pers["backSpeed"];
    }
    else if( self.pers["backSpeed"] == true )
    {
        setdvar("player_backSpeedScale", "1");
        self.pers["backSpeed"] = !self.pers["backSpeed"];
    }
}

meleeRange()
{
    if(self.pers["meleeRange"] == false )
    {
        setDvar("player_meleeRange", "999");
        self.pers["meleeRange"] = !self.pers["meleeRange"];
    }
    else if( self.pers["meleeRange"] == true )
    {
        setdvar("player_meleeRange", "50");
        self.pers["meleeRange"] = !self.pers["meleeRange"];
    }
}

Playercard()
{
    if(self.pers["playerCard"] == true )
    {
        setDvar("killcam_final", "0");
        self.pers["playerCard"] = !self.pers["playerCard"];
    }
    else if( self.pers["playerCard"] == false )
    {
        setDvar("killcam_final", "1");
        self.pers["playerCard"] = !self.pers["playerCard"];
    }
}

jumpfatigue()
{
    if(self.pers["JumpFati"] == false )
    {
        setDvar ("jump_slowdownEnable", 0);
        self.pers["JumpFati"] = !self.pers["JumpFati"];
    }
    else if( self.pers["JumpFati"] == true )
    {
        setDvar ("jump_slowdownEnable", 1);
        self.pers["JumpFati"] = !self.pers["JumpFati"];
    }
}

toggleTimer()
{
    if(self.pers["timerPause"] == false )
    {
        maps\mp\gametypes\_globallogic_utils::pausetimer();
        self.pers["timerPause"] = !self.pers["timerPause"];
    }
    else if( self.pers["timerPause"] == true ) 
    {
        self maps\mp\gametypes\_globallogic_utils::resumetimer();
        self.pers["timerPause"] = !self.pers["timerPause"];
    }
}



ResetRoundTog()
{
    if( self.pers["ResetRoundBool"] == false )
    {
        self.pers["resetroundpers"] = true;
        self ResetRounds();
        self.pers["ResetRoundBool"] = !self.pers["ResetRoundBool"];
    }
    else if( self.pers["ResetRoundBool"] == true )
    {  
        self.pers["resetroundpers"] = false;
        self.pers["ResetRoundBool"] = !self.pers["ResetRoundBool"];
        return;
    }
}



ResetRounds()
{
    if(getDvar("g_gametype") != "sd")
		return;
    
    if( self.pers["resetroundpers"] == true)
    {
    scoreaxis = 0;
    scoreallies = 0;
    total = scoreaxis + scoreallies;
    wait 0.1;
    game["roundsWon"]["axis"] = scoreaxis;
    game["roundsWon"]["allies"] = scoreallies;
    game["roundsWon"]["roundsPlayed"] = total;
    game["teamScores"]["allies"] = scoreaxis;
	game["teamScores"]["axis"] = scoreallies;
    maps\mp\gametypes\_globallogic_score::resetTeamScores();
    wait 0.1;	
	maps\mp\gametypes\_globallogic_score::updateTeamScores("axis");
	maps\mp\gametypes\_globallogic_score::updateTeamScores("allies");
    }
    else if( self.pers["resetroundpers"] == false)
    {
        blank();
    }
}

OneAxisRound()
{
    if(getDvar("g_gametype") != "sd")
		return;

    scoreaxis = 1;
    scoreallies = 0;
    total = 1;
    wait 0.1;
    game["roundsWon"]["axis"] = scoreaxis;
    game["roundsWon"]["roundsPlayed"] = total;
	game["teamScores"]["allies"] = scoreallies;
    wait 0.1;	
	maps\mp\gametypes\_globallogic_score::updateTeamScores("axis");
	maps\mp\gametypes\_globallogic_score::updateTeamScores("allies");
}

OneAlliesRound()
{
    if(getDvar("g_gametype") != "sd")
		return;

    scoreaxis = 0;
    scoreallies = 1;
    total = 1;
    wait 0.1;
    game["roundsWon"]["allies"] = scoreallies;
    game["roundsWon"]["roundsPlayed"] = total;
    game["teamScores"]["axis"] = scoreaxis;
    wait 0.1;	
	maps\mp\gametypes\_globallogic_score::updateTeamScores("axis");
	maps\mp\gametypes\_globallogic_score::updateTeamScores("allies");
}

makeLastRound()
{
    if(getDvar("g_gametype") != "sd")
		return;

    scoreaxis = 3;
    scoreallies = 3;
    total = scoreaxis + scoreallies;
    wait 0.1;
    game["roundsWon"]["axis"] = scoreaxis;
    game["roundsWon"]["allies"] = scoreallies;
    game["roundsWon"]["roundsPlayed"] = total;
    game["teamScores"]["allies"] = scoreaxis;
	game["teamScores"]["axis"] = scoreallies;
    wait 0.1;	
	maps\mp\gametypes\_globallogic_score::updateTeamScores("axis");
	maps\mp\gametypes\_globallogic_score::updateTeamScores("allies");
}

// TESTING SHIT
FakeTimer()
{
    self.kc_timer2 = createFontString( "extrabig", 3.0 );
    self.kc_timer2 setPoint( "TOP", undefined, 0, 45 );
    self.kc_timer2.archived = false;
    self.kc_timer2.foreground = true;
	self.kc_timer2.alpha = 0.2;
    self thread close_menu();
    wait 0.7;
    self.kc_timer2 setTenthsTimer(9.0);
    wait 9.1;
    self.kc_timer2 destroy();
}

softlands()
{
    if(self.pers["softLands"] == false )
    {
        setDvar( "bg_falldamageminheight", 1);
        self notify("endsoftland");
        self thread DoSoftland();
        self.pers["softLands"] = !self.pers["softLands"];
    }
    else if( self.pers["softLands"] == true ) 
    {
        setDvar("bg_falldamageminheight", 0);
        self notify("endsoftland");
        self.pers["softLands"] = !self.pers["softLands"];
    }
}

DoSoftland()
{
    self endon("endsoftland");
    self endon("disconnect");
    softland = spawn( "script_origin", self.origin );
    self thread softlandCleanup(softland); // cleanup: entity used to be left behind
    for(;;)
    {
        groundPosition = BulletTrace( self.origin, self.origin - (0, 0, 5000), false, self )[ "position" ];
        softland.origin = groundPosition;

        origin = self.origin[2]+5;   // Range to 
        gpos = groundPosition[2]+20; // active the link and unlinck

        if( self getVelocity()[2] <= -165 && ( origin <= gpos) )
        {
            self.CurVelo = self getVelocity();
            softland setVelocity( (self.curVelo[0], self.curVelo[1], 0) );
            self PlayerLinkToDelta( softland );
            wait 0.005;
            self unlink();
        }
       wait 0.01;
    }
}

softlandCleanup(ent)
{
    self waittill_any("endsoftland", "disconnect");
    if(isDefined(ent))
        ent delete();
}

novagastime(dir)
{
    // H12: steps 1..7 seconds (was a chain that never moved, because
    // pers["NovagasDuration"] started out unset). Now a slider too.
    if(!isDefined(dir)) dir = 1;
    if(!isDefined(self.pers["NovagasDuration"]))
        self.pers["NovagasDuration"] = 1;
    self.pers["NovagasDuration"] = revolt_stepRange(self.pers["NovagasDuration"], 1, 7, 1, dir);
    self.pers["NovagasDurationPrint"] = "" + self.pers["NovagasDuration"];
}



unlimitedlivestog()
{
    if (self.pers["unlimitedlives"] == false)
    {
        self.pers["unlimitedlives"] = true;
        self thread unlimitedlives();
    } 
    else if (self.pers["unlimitedlives"] == true)
    {
        self.pers["unlimitedlives"] = false;
        self.pers["lives"] = 1;
        self notify("endunlimitedlives");
    }
}

unlimitedlives() 
{
    self endon("disconnect");
    self endon("endunlimitedlives");
    if ( self.pers["unlimitedlives"] == true ) 
    {
        self.pers["lives"] = 999;
    }
}

changeLethal(lethal)
{
    lethal = self.pers["GrenadeType"];
    primary_weapons = self getWeaponsListPrimaries();
    offhand_weapons = array_exclude(self getWeaponsList(), primary_weapons);
    offhand_weapons = array_remove(offhand_weapons, "knife_mp");
    for (i = 0; i < offhand_weapons.size; i++)
    {
        weapon = offhand_weapons[i];
        switch (weapon)
        {
            case "frag_grenade_mp":
            case "sticky_grenade_mp":
            case "hatchet_mp":
                self takeWeapon(weapon);
                self giveWeapon(lethal);
                self giveStartAmmo(lethal);
                break;
            default:
                break;
        }
    }
}

lethalType()
{
    if(self.pers["GrenadeType"] == "frag_grenade_mp")
    {
        self.pers["GrenadeType"] = "sticky_grenade_mp";
        self.pers["GrenadeTypePrint"] = "semtex";
        self thread changeLethal();
    }
    else if(self.pers["GrenadeType"] == "sticky_grenade_mp")
    {
        self.pers["GrenadeType"] = "hatchet_mp";
        self.pers["GrenadeTypePrint"] = "tomahawk";
        self thread changeLethal();
    }
    else if(self.pers["GrenadeType"] == "hatchet_mp")
    {
        self.pers["GrenadeType"] = "frag_grenade_mp";
        self.pers["GrenadeTypePrint"] = "frag";
        self thread changeLethal();
    }
}

changeTactical(tactical)
{
    tactical = self.pers["SpecialGrenadeType"];
    primary_weapons = self getWeaponsListPrimaries();
    offhand_weapons = array_exclude(self getWeaponsList(), primary_weapons);
    for (i = 0; i < offhand_weapons.size; i++)
    {
        weapon = offhand_weapons[i];
        switch (weapon)
        {
            case "willy_pete_mp":
            case "tabun_gas_mp":
            case "flash_grenade_mp":
            case "concussion_grenade_mp":
            case "nightingale_mp":
                self takeWeapon(weapon);
                self giveWeapon(tactical);
                self giveStartAmmo(tactical);
                break;
            default:
                break;
        }
    }
}

specialGrenadeType()
{
    if(self.pers["SpecialGrenadeType"] == "willy_pete_mp")
    {
        self.pers["SpecialGrenadeType"] = "tabun_gas_mp";
        self.pers["SpecialGrenadeTypePrint"] = "nova gas";
        self thread changeTactical();
    }
    else if(self.pers["SpecialGrenadeType"] == "tabun_gas_mp")
    {
        self.pers["SpecialGrenadeType"] = "flash_grenade_mp";
        self.pers["SpecialGrenadeTypePrint"] = "flashbang";
        self thread changeTactical();
    }
    else if(self.pers["SpecialGrenadeType"] == "flash_grenade_mp")
    {
        self.pers["SpecialGrenadeType"] = "concussion_grenade_mp";
        self.pers["SpecialGrenadeTypePrint"] = "concussion";
        self thread changeTactical();
    }
    else if(self.pers["SpecialGrenadeType"] == "concussion_grenade_mp")
    {
        self.pers["SpecialGrenadeType"] = "nightingale_mp";
        self.pers["SpecialGrenadeTypePrint"] = "decoy";
        self thread changeTactical();
    }
    else if(self.pers["SpecialGrenadeType"] == "nightingale_mp")
    {
        self.pers["SpecialGrenadeType"] = "willy_pete_mp";
        self.pers["SpecialGrenadeTypePrint"] = "willy pete";
        self thread changeTactical();
    }
}

equipmentType()
{
    if(self.pers["equipmentHandling"] == false)
    {
        self IPrintLn("^?turn on equipment in menu");
    }
    else if(self.pers["EquipmentType"] == "camera_spike_mp")
    {
        self.pers["EquipmentType"] = "satchel_charge_mp";
        self.pers["EquipmentTypePrint"] = "c4";
        self thread changeEquipment();
    }
    else if(self.pers["EquipmentType"] == "satchel_charge_mp")
    {
        self.pers["EquipmentType"] = "tactical_insertion_mp";
        self.pers["EquipmentTypePrint"] = "tactical insertion";
        self thread changeEquipment();
    }
    else if(self.pers["EquipmentType"] == "tactical_insertion_mp")
    {
        self.pers["EquipmentType"] = "scrambler_mp";
        self.pers["EquipmentTypePrint"] = "jammer";
        self thread changeEquipment();
    }
    else if(self.pers["EquipmentType"] == "scrambler_mp")
    {
        self.pers["EquipmentType"] = "acoustic_sensor_mp";
        self.pers["EquipmentTypePrint"] = "motion sensor";
        self thread changeEquipment();
    }
    else if(self.pers["EquipmentType"] == "acoustic_sensor_mp")
    {
        self.pers["EquipmentType"] = "claymore_mp";
        self.pers["EquipmentTypePrint"] = "claymore";
        self thread changeEquipment();
    }
    else if(self.pers["EquipmentType"] == "claymore_mp")
    {
        self.pers["EquipmentType"] = "camera_spike_mp";
        self.pers["EquipmentTypePrint"] = "camera spike";
        self thread changeEquipment();
    }
}

changeEquipment()
{
    if(self.pers["equipmentHandling"] == false)
    {
        self iPrintLn("turn on equipment handling in menu");
    }
    else
    {
        class = self.class;
        class_num = int(class[class.size-1]) - 1;
        oldEquipment = self.custom_class[class_num]["equipment"];
        equipmentchange = self.pers["EquipmentType"];
        self takeWeapon(oldEquipment);
        self.custom_class[class_num]["equipment"] = equipmentchange;
        self.pers["oldequip"] = self getWeaponAmmoStock(equipmentchange);
        self giveWeapon(equipmentchange);
        self SetActionSlot(1, "weapon", equipmentchange);
    }
}

lockMenu()
{
    self.menuLocked = true;
    self thread close_menu();
    self iPrintln("menu locked ^?prone + [{+speed_throw}] + melee ^7to unlock menu");
}

toggleCoords()
{
    self.coordsVisible = !self.coordsVisible;
    if(self.coordsVisible)
    {
        self.hud.currentLocation.alpha = 1;
        if(isDefined(self.hud.currentLocation))
        {
            self.hud.currentLocation SetSafeText(coordsText(self.origin));
        }
        if(self.menuOpen)
        {
            self notify("stop_coords_update");
            self thread updateLocation();
        }
    } 
    else 
    {
        self.hud.currentLocation.alpha = 0;
        self notify("stop_coords_update");
    }
}

printSavedVelocities()
{
    if(!isDefined(self.pers["velocityCount"]) || self.pers["velocityCount"] == 0){
        self iPrintLn("no saved velocity");
        return;
    }

    self iPrintLn("saved velocities:");
    for(i = 1; i <= self.pers["velocityCount"]; i++){
        if(isDefined(self.pers["veloSaves" + i])){
            velocity = self.pers["veloSaves" + i];
            self iPrintLn("^7point " + i + ": ^?(" + velocity[0] + ", " + velocity[1] + ", " + velocity[2] + ")");
        }
    }
}

changeHudColor()
{
    // Define colors array
    colors = [];
    colors[0] = (0.2431372549019608, 0.196078431372549, 0.5607843137254902); // Purple
    colors[1] = (1, 0, 0); // Red
    colors[2] = (0, 1, 0); // Green
    colors[3] = (0, 0, 1); // Blue
    colors[4] = (0.4117647058823529, 0.4705882352941176, 0.7098039215686275); // Alt Bloo (damn he left FaZe)
    colors[5] = (0.8705882352941176, 0.6156862745098039, 0.1725490196078431); // Orange
    colors[6] = (0.1725490196078431, 0.8705882352941176, 0.8588235294117647); // Cyan
    colors[7] = (0.7098039215686275, 0.4117647058823529, 0.6274509803921569); // Boof

    currentColor = self.pers["hudColor"];
    nextIndex = 0;
    for(i = 0; i < colors.size; i++)
    {
        if(currentColor == colors[i])
        {
            nextIndex = (i + 1) % colors.size;
            break;
        }
    }
    self.pers["hudColor"] = colors[nextIndex];
    if(self.menuOpen)
    {
        self.hud.vertright.color = self.pers["hudColor"];
        self.hud.vertleft.color = self.pers["hudColor"];
        self.hud.TopBanner.color = self.pers["hudColor"];
        self.hud.horztop.color = self.pers["hudColor"];
        self.hud.horzmid.color = self.pers["hudColor"];
        self.hud.horzbott.color = self.pers["hudColor"];
        self.hud.title.color = self.pers["hudColor"];
        self.hud.currentLocation.color = self.pers["hudColor"];
    }
}