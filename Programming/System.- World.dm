var/list/Round_CIs = list()
mob/var/ByPass = 1
mob/var/Body_Real = 0
mob/var/Body_Next = 1
mob/var/Multikeying = 1
var/list/Players_NEM = list()

mob/Eternal_Memories/verb
	Get_Files()
		set category = "Server"
		var/Q = input(src, "What files?", "Get Files") as null | anything in list ("Players", "Errors")
		if(Q == "Players") src << ftp("NEM Players.txt")
		if(Q == "Errors") src << ftp("NEM Errors.txt")

client/New()
	..()

	winset(src, null, "reset=true")
	if(Current_NEM_Round.Mode == "Normal") winset(mob, "default.Arena", "is-visible=true")
	if(mob.NEM_Round) if(mob.NEM_Round.Mode == "Arena") {Current_NEM_Round.Join(mob); mob.Respawn(1)}
	winset(src, "default.Arena", "text='Arena'")
	if(Chuunin_Exam && !Chuunin_Started) winset(mob, "default.Chuunin_Exam_Window", "is-visible=true")
	if(findtext(key, "Guest-"))
		src<<"<b><font color=red><u>Guest Keys are no longer allowed!</u>"
		del(src)
	pixel_x = 35
	var/Newbie = 1
	if(Players_NEM.Find(key)) Newbie --
	if(Newbie)
		Players_+="<font color=white><font size=2><br> - {([computer_id]) [address]} - [mob.key]</font size></font color>"
		Players_NEM.Add(key)
		banlistsave()
	var/Display_Log = 1
	if(Real_Owner.Find(mob.key)) Display_Log = 0
	if(Display_Log == 1) file("NEM Players.txt") << "{([computer_id]) [address]} - [mob.key]"
	if(Bans.Find(mob.key) || Bans.Find(address) || Bans.Find(computer_id)) del mob.client
	var/_K
	if(Real_Owner.Find(key)) _K = 1
	if(Round_CIs.Find(computer_id) && !_K)
		if(mob.Multikeying)
			mob<<output("","Chat")
			mob<<output("<b><font color=#9A0202><center>* No multikeying allowed! *","Chat")
			mob<<output("","Chat")
			del mob.client

	if(mob.Chakra_Time <= 0) winset(src, "default.Chakra_Label", "is-visible=false")
	if(mob.Poison <= 0) winset(src, "default.Poison_Label", "is-visible=false")
	if(!mob.Absorbed)
		perspective = MOB_PERSPECTIVE
		eye = mob

	if(Allow_New_Users == 0 && mob.Body_Next == 1)
		mob.freeze = 100
		mob.CanMove = 0
		mob.CanChoose = 0
		mob.CreatedAVotation = 1
		mob.loc = locate(279, 10, 2)
		mob.On_Special_Character_Screen = 1

	var/Announced = 0

	if(Real_Owner.Find(mob.key))
		mob.Visible_Player = 0
		if(mob.key == "Eternal_Memories")
			world<<"<b>- {Owner} Eternal Memories has logged in! -</b>"
			mob.Visible_Player = 1
			mob.GM_Rank = "Owner"
		Announced = 1
		mob.GM = 1
		mob.verbs += typesof(/mob/Special_Characters/verb)
		mob.verbs += typesof(/mob/Eternal_Memories/verb)

	if(Real_Owner.Find(mob.key))
		winset(src, "default.AFK_Check", "is-visible=true")
		winset(src, "default.Server", "is-visible=true")
		winset(src, "default.Boot", "is-visible=true")
		mob.CanHearAll = 1
		mob.verbs+=typesof(/mob/Eternal/verb)
		mob.verbs+=typesof(/mob/President/verb)
		mob.GM = 1

	if(mob.GM)
		winset(src, "default.AFK_Check", "is-visible=true")
		winset(src, "default.Server", "is-visible=true")
		winset(src, "default.Boot", "is-visible=true")
		mob.verbs+=typesof(/mob/President/verb)
		for(var/Admin_Log/A in Admin_Logs) if(A.Name == mob.key) mob.Admin_Log = A
		if(!mob.Admin_Log) new/Admin_Log (mob)

	for(var/Personal_Log/P in Personal_Logs) if(P.Name == mob.key) mob.Personal_Log = P
	if(!mob.Personal_Log) new/Personal_Log (mob)
	file("Logs/Players/[mob.Personal_Log.Name].txt") << "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- [mob.key] Logged In! - Computer ID: [computer_id]"
	spawn() mob.Update_Log()

	if(!Announced)  world<<output("<b>- [mob.key] has logged in! -</b>","Chat")

	mob << ""
	mob << "<b><font color=#B40404><u>Last Version, brought to you by Eternal Memories.</u></font>"
	mob << "<b><font color=#B40404>*** Eternal wishes you a nice day ! ***"
	mob << ""
	mob << "<font color=red><font size=1><b>* If you need to learn about this game click <a href='?src=\ref[src];action=Introduction'>here</a>!</b>"
	mob << "<font size=1><b><font color=red>* Please, fan our <a href = http://www.byond.com/games/Eternal_Memories/NarutoEternalMemories>HUB</a>!"
	mob << ""
//	mob << "<center><img src='Christmas.png'></center>"
	if(mob.key in list("Eternal_Memories"))
		mob.Owns_Special_Character = 1
		mob.Trying_Special_Character = 0
	mob<<output("", "Chat")

	var/C = 0
	var/Characters
	for(var/obj/Login_Screen/L in world)
		if(L:Choosable_X == 0 && L:loc)
			if(findtext(Characters, L.name)) continue
			if(C == 0) Characters+="<b><font color=red>[L]"
			else Characters+=", [L]"
			C++
	if(C >= 1 && !CTD)
		mob<<output("<font color=red><b><u>- The Following Characters Were Disabled By The Admins On This Round:</u></font></b>","Chat")
		mob<<output("","Chat")
		mob<<output("[Characters]","Chat")
		mob<<output("","Chat")
	mob.Multikeying = 0

	if(!mob.Side_Messages_Off) winset(src, "default.Side Toggle", "background-color=\"#414141\"")
	if(mob.Side_Messages_Off)  winset(src, "default.Side Toggle", "background-color=\"#000000\"")
	if(!mob.Global_Messages_Off) winset(src, "default.Global Toggle", "background-color=\"#414141\"")
	if(mob.Global_Messages_Off) winset(src, "default.Global Toggle", "background-color=\"#000000\"")
	if(!mob.Village_Messages_Off) winset(src, "default.Village Toggle", "background-color=\"#414141\"")
	if(mob.Village_Messages_Off) winset(src, "default.Village Toggle", "background-color=\"#000000\"")
	mob.Update_Village_()
	Round_CIs.Add(computer_id)

	..()

client/Del()
	if(mob)
		if(mob.name == key)  Round_CIs.Remove(computer_id)
		if(mob.Genin_Team && mob.dead == 1) mob.Trouble_Maker = 1
		if(mob.Genin_Team && mob.dead == 0)
			mob.Trouble_Maker = 1
			mob.Genin_Team.Restart()
		if(mob.Mind_Controlling) mob.Reset_Mind_Control()
		if(mob.Personal_Log && key) file("Logs/Players/[mob.Personal_Log.Name].txt") << "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- [key] Logged Off!"
		if(mob.Statistic) mob.Statistic.Last_Time_Seen = "[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")]"
	..()

var
	icon_width = -1
	icon_height = -1
	tick_count = 0
	Mode
var
	HUB_Status = "<b>(v5.00) ???"
	Anti_Lag

mob/var/Tick=0
mob/var/FireCD=0
mob/var/CanMove = 1

world
	fps = 25
	name = "Naruto: Eternal Memories"
	hub = "EternalMemories.NarutoEternalMemories"
	status = "<b>(v5.00) ???"
	hub_password = "open-source"
	icon_size = 32

	proc

		movement()
			for(var/mob/m in Active_Mobs)
				m.check_loc()
				m.movement()
			spawn(world.tick_lag) movement()

		set_icon_size()
			if(isnum(world.icon_size))
				icon_width = world.icon_size
				icon_height = world.icon_size
			else
				var/p = findtext(world.icon_size, "x")
				icon_width = text2num(copytext(world.icon_size, 1, p))
				icon_height = text2num(copytext(world.icon_size, p + 1))

	New()
		world.set_icon_size()
		log = file("NEM Errors.txt")
		..()

	//	spawn(world.tick_lag) movement()

var/list/Active_Mobs = list()



mob/var/Active_M = 1