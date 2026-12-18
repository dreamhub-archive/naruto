atom/var/Special_Floor_Var

var
	list/Troll = list("OXuchihaXO", "24.102.241.94")
	list/Bans = list()
	list/Illegal_Characters = list()
	list/Illegal_Characters_X = list()
	list/Active_Rounds = list()
	Verified75 = 1
	Updated = 1
	Ninja_Alive
	Just_Finished
	Juggernaut_Goal = 30
	Boss_Mode_

proc
	Check_Winner(NEM_Round/Round)
		if(Round.Type == "King Of The Hill" || Round.Type == "Tourney") return
		if(Round.Mode != "Normal" && Round.Mode != "Juggernaut Mode" && Round.Mode != "Challenge") return

		if(Round.Mode == "Juggernaut Mode")
			if(Juggernaut.Juggernaut_Points >= Juggernaut_Goal)
				Auto_Balancer = 1
				Juggernaut.NEM_Round.Shout("<b><font color=red><font size=3><u>Juggernaut [Juggernaut.key] - [Juggernaut.name] has managed to obtain [Juggernaut_Goal] points, good job!</u>")
				Juggernaut.Statistic.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Became The Juggernaut! *"
				Juggernaut.Ryo_Reward(25, 1)
				spawn(30)
					Auto_Balancer = 1
					world.Reboot()

		if(Round.Mode == "Challenge")
			var
				Losers
				NEM_Side/Loser
				NEM_Side/Winner

			for(var/NEM_Side/S in Round.Groups)
				if(!S.Ninjas) {Loser = S; Losers++}
				if(S.Ninjas) Winner = S

			if(!Losers) return
			if(Losers == 2) Round.Ninjas<<"<b><font size=2><font color=[admin_color]><u>Both ninjas have died, so nobody's won!</u>"
			if(Round.Type != "Colosseum") world<<"<b><font color=[admin_color]><u>* Challenge.- [Winner.Name] has defeated [Loser.Name]!</u>"
			else
				var/W_Name
				var/L_Name
				var/Rep_Gained

				for(var/mob/M in Round.Ninjas) if(M.dead)
					Rep_Gained = 0.10* (M.Statistic.Reputation)
					M.Visible_Player = 1
					M.Statistic.C_Victories = 0
					M.Statistic.TD ++
					M.Statistic.Reputation_Lose (0.10* (M.Statistic.Reputation))
					M.Statistic.Reputation_Rank()
					if(M.Statistic.Reputation_Rank != "Random Ninja") L_Name = "{[M.Statistic.Reputation_Rank]} [M.key]"
					else L_Name = "Random Ninja"


				for(var/mob/M in Round.Ninjas) if(!M.dead)
					M.Visible_Player = 1
					M.Statistic.C_Victories ++
					M.Statistic.TV ++
					if(M.Statistic.C_Victories > M.Statistic.MC_Victories) M.Statistic.MC_Victories = M.Statistic.C_Victories
					M.Statistic.Reputation_Win (Rep_Gained, 1)
					M.Statistic.Reputation_Rank()
					M.Ryo_Reward (10, 1)
					if(M.Statistic.Reputation_Rank != "Random Ninja") W_Name = "{[M.Statistic.Reputation_Rank]} [M.key]"
					else W_Name = "Random Ninja"

				world<<"<b><font color=#A80000><u>* Colosseum.- [W_Name] has defeated [L_Name]!</u>"
			del(Round)
			return


		if(Round.Mode == "Normal" && !Just_Finished)
			var
				Losers
				NEM_Side/Loser
				NEM_Side/Winner

			for(var/NEM_Side/S in Round.Groups)
				if(!S.Ninjas) {Loser = S; Losers++}
				if(S.Ninjas) Winner = S

			if(!Losers) return
			if(Losers == 2) Round.Ninjas<<"<b><font size=2><font color=[admin_color]><u>Everybody's dead, so nobody's won!</u>"
			else if(Loser.Name == "Akatsuki")
				Round.Ninjas<<"<b><font size=2><font color=#00FF00><u>Allied Shinobi Forces have won, all the Akatsuki Members are dead!</u>"
				for(var/mob/M in Winner.Ninjas) M.Award("Victory! {Allied Shinobi Forces}")
			else if(Loser.Name == "Allied Shinobis Forces")
				Round.Ninjas<<"<b><font size=2><font color=#8904B1><u>Akatsuki has won, all the Alliance Shinobis are dead!</u>"
				for(var/mob/M in Winner.Ninjas) M.Award("Victory! {Akatsuki}")

			for(var/mob/M in Round.Ninjas)
				M.icon_state = "mob-standing"
				M.freeze = 777
				M.stop()
			Just_Finished = 1
			spawn(75) Just_Finished = 0
			spawn(15) Reset_World(Round)

	banlistsave()
		if(!WorldSave) return
		var/savefile/F = new("Worldsaves/Bans.sav")
		if(!AllowedPoisonX) AllowedPoison = 0
		if(AllowedPoisonX) AllowedPoison = 1
		if(!AllowedAmaterasuX) AllowedAmaterasu = 0
		if(AllowedAmaterasuX) AllowedAmaterasu = 1
		F["CTD_Leaf_Ninjas"] << CTD_Leaf_Ninjas
		F["Lucky_Number"] << Lucky_Number
		F["Colosseum_Next"] << Colosseum_Next
		F["CTD_Akatsuki_Ninjas"] << CTD_Akatsuki_Ninjas
		F["Capture_The_Flag_X"] << Capture_The_Flag_X
		F["_Reboot_Poll_"] << _Reboot_Poll_
		F["Been_Here"] << Been_Here
		F["_CTD_Timer_"] << _CTD_Timer_
		F["_Timer_"] << _Timer_
		F["Players_"] << Players_
		F["admin_color"] << admin_color
		F["Anti_Lag"] << Anti_Lag
		F["Clones"] << Clones
		F["HUB_Status"] << HUB_Status
		F["Auto_Balancer"] << Auto_Balancer
		F["WelcomeMessage"] << WelcomeMessage
		F["Current_Log"] << Current_Log
		F["Admin_Logs"] << Admin_Logs
		F["Personal_Logs"] << Personal_Logs
		F["Logs"] << Logs
		F["Players"] << Players
		F["Messages"] << Messages
		F["Rating"] << Rating
		F["PlayersWhoVoted"] << PlayersWhoVoted
		F["Tournament_On_Next_Round"] << Tournament_On_Next_Round
		F["Next_Prize"] << Next_Prize
		F["Updated"] << Updated
		F["Bans"] << Bans
		F["Players_NEM"] << Players_NEM
		F["Next_Mode"] << Next_Mode
		F["Reports"] << Reports
		F["Alliances"] << Alliances
		F["IDs"] << IDs
		F["Votations"] << Votations
		F["NextSpawn"] << NextSpawn
		F["RoundsRequired"] << RoundsRequired
		F["SpecialX"] << SpecialX
		F["AllowedPoison"] << AllowedPoison
		F["Ino_Allowed"] << Ino_Allowed
		F["AllowedAmaterasu"] << AllowedAmaterasu
		F["Genin_Exam_Next"] << Genin_Exam_Next
		F["Statistics"] << Statistics
		F["CTD_Next"] << CTD_Next
		F["Colosseum_D"] << Colosseum_D
		F["Colosseums"] << Colosseums
		F["Auctions"] << Auctions
		F["Rep_Multiplier"] << Rep_Multiplier
		F["MCKN"] << MCKN
		F["MCKNV"] << MCKNV

	banlistload()
		if(fexists("Worldsaves/Bans.sav"))
			var/savefile/load = new("Worldsaves/Bans.sav")
			load["MCKN"] >> MCKN
			if(!MCKN) MCKN = "Nobody"
			load["MCKNV"] >> MCKNV
			if(!MCKNV) MCKNV = 0
			load["CTD_Leaf_Ninjas"] >> CTD_Leaf_Ninjas
			load["CTD_Akatsuki_Ninjas"] >> CTD_Akatsuki_Ninjas
			load["CTD_Next"] >> CTD
			load["_Reboot_Poll_"] >> _Reboot_Poll_
			load["_CTD_Timer_"] >> _CTD_Timer_
			load["Colosseum_D"] >> Colosseum_D
			if(!Colosseum_D) Colosseum_D = new/Colosseum (1)
			load["Colosseums"] >> Colosseums
			load["Rep_Multiplier"] >> Rep_Multiplier
			if(!Rep_Multiplier) Rep_Multiplier = 3
			load["Auctions"] >> Auctions
			if(!Auctions) Auctions = list()
			load["_Timer_"] >> _Timer_
			CTD_Next = 0
			load["Genin_Exam_Next"] >> Genin_Exam_Next
			if(Genin_Exam_Next == 1)
				Genin_Exam_Next = 0
				Genin_Exam = 1
			load["Capture_The_Flag_X"] >> Capture_The_Flag_X
			load["Lucky_Number"] >> Lucky_Number
			if(isnull(Lucky_Number)) Lucky_Number = new/Lucky_Number (1)
			if(Capture_The_Flag_X == 1)
				Capture_The_Flag_X = 0
				Capture_The_Flag = 1
				for(var/obj/Akatsuki_Flag_Spawn/A in world) new/mob/Akatsuki_Flag (A:loc)
				for(var/obj/Leaf_Flag_Spawn/L in world) new/mob/Leaf_Flag (L:loc)
			load["Updated"] >> Updated
			load["Players_NEM"] >> Players_NEM
			if(!Players_NEM) Players_NEM = list()
			load["IDs"] >> IDs
			load["Camera_Lag_X"] >> Camera_Lag_X
			load["NextSpawn"] >> NextSpawn
			NextSpawn ++
			if(NextSpawn >= 6 || NextSpawn <= 0) {NextSpawn = 1; Spawn = 1}
			else Spawn = NextSpawn
			Current_NEM_Round = new/NEM_Round ("Normal")

			load["Reports"] >> Reports
			load["Statistics"] >> Statistics
			if(!Reports) Reports = list()
			load["Alliances"] >> Alliances
			load["Players_"] >> Players_
			if(!Players) Players = list()
			load["Clones"] >> Clones
			load["Been_Here"] >> Been_Here
			load["Players"] >> Players
			if(!Players) Players = "<html><body><font color=white><style = \"text/css\">body { background-color:black} </style></body></html><b><u><font size=3>World Log</font size></u></font><br></b>"
			load["HUB_Status"] >> HUB_Status
			world.status = HUB_Status
			load["Auto_Balancer"] >> Auto_Balancer
			load["Votations"] >> Votations
			load["WelcomeMessage"] >> WelcomeMessage
			load["Current_Log"] >> Current_Log
			load["Logs"] >> Logs
			load["Personal_Logs"] >> Personal_Logs
			load["Admin_Logs"] >> Admin_Logs
			load["Messages"] >> Messages
			load["Ino_Allowed"] >> Ino_Allowed
			load["Bans"] >> Bans
			if(!Updated)
				Bans = list()
				Updated = 1
			load["Rating"] >> Rating
			load["PlayersWhoVoted"] >> PlayersWhoVoted
			load["RoundsRequired"] >> RoundsRequired
			load["Anti_Lag"] >> Anti_Lag
			load["admin_color"] >> admin_color
			if(!admin_color)
				admin_color = "94E0FA"
			if(AllowedPoison)
				load["AllowedPoison"] >> AllowedPoison
			if(AllowedAmaterasu)
				load["AllowedAmaterasu"] >> AllowedAmaterasu
			load["SpecialX"] >> SpecialX
			if(SpecialX==1)
				Special=1
				SpecialX=0
			load["Next_Prize"] >> Next_Prize
			load["Next_Mode"] >> Next_Mode
			if(Next_Mode == "Chuunin Exam")
				Time_Left = 0
				Chuunin_Exam = 1
			Next_Mode = 0

	Characters_Load()
		if(fexists("Worldsaves/Characters.sav"))
			var/savefile/load = new("Worldsaves/Characters.sav")
			load["SoundMode"] >> SoundMode
			load["CanPlaySoundies"] >> CanPlaySoundies
			load["Illegal_Characters"] >> Illegal_Characters
			load["Illegal_Characters_X"] >> Illegal_Characters_X
			Characters_Check()

	Characters_Save()
		var/savefile/F = new("Worldsaves/Characters.sav")
		F["SoundMode"] << SoundMode
		F["IllegalMelody"] << IllegalMelody
		F["CanPlaySoundies"] << CanPlaySoundies
		F["Illegal_Characters"] << Illegal_Characters
		F["Illegal_Characters_X"] << Illegal_Characters_X

mob/var/Rounds = 0
var/_CTD_Timer_
var/_TC_Timer_
var/_Reboot_Poll_
var/_Timer_
var/Camera_Lag_X = 0
var/Players_ = "<html><body><font color=white><style = \"text/css\">body { background-color:black} </style></body></html><b><u><font size=3>World Log</font size></u></font><br></b>"
mob/var/_Player = 0