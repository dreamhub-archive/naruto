obj
	var/Ocuppied

	Chuunin_Spawn_Team
	Chuunin_Spawn_Rogues

	Heaven_Scroll
	Earth_Scroll

	Platform
		icon = 'Platform.dmi'
		layer = 165
		pixel_x = 32
		New()
			..()
			Activate()

		proc/Activate()
			..()
			bound_x = -16
			bound_height = 96
			bound_width = 96

			loop
				Flick("Go", src)
				spawn(2.5) for(var/mob/M in obounds(src)) if(M.Real == 1 && !M.Dragonned && !M.knocked) M.vel_y = 40
				spawn(12) goto loop


	Chuunin_Player_Right_Spawn_1
	Chuunin_Player_Right_Spawn_2
	Chuunin_Player_Right_Spawn_3
	Chuunin_Player_Left_Spawn_1
	Chuunin_Player_Left_Spawn_2
	Chuunin_Player_Left_Spawn_3

mob/Eternal_Memories/verb/Create_Scroll()
	set category = "Modes"
	if(!Chuunin_Exam) return
	var/Heaven_Scrolls
	var/Earth_Scrolls
	for(var/Chuunin_Team/C in Chuunin_Teams)
		Heaven_Scrolls += C.Heaven_Scrolls
		Earth_Scrolls += C.Earth_Scrolls

	if(Earth_Scrolls > Heaven_Scrolls)
		var/mob/H = new/mob/Scrolls/Heaven_Scroll (loc)
		H.vel_x = rand(-10, 10)
		spawn(5) H.vel_x = 0

	else if(Earth_Scrolls < Heaven_Scrolls)
		var/mob/H = new/mob/Scrolls/Earth_Scroll (loc)
		H.vel_x = rand(-10, 10)
		spawn(5) H.vel_x = 0

turf/Chuunin_Exam_Area
	Entered(mob/Ninja)
		..()

		if(ismob(Ninja))
			if(Ninja.Chuunin_Team)
				if(!Chuunin_Hokage)
					if(Ninja.on_ground && Ninja.Chuunin_Team.Earth_Scrolls && Ninja.Chuunin_Team.Heaven_Scrolls)
						Chuunin_Hokage = 1
						var/obj/H = new/mob/Chuunin_Hokage (Ninja.loc)
						if(Ninja.dir == EAST)
							H.x += 2
							H.dir = WEST
						else
							H.x -= 2
							H.dir = EAST
						spawn(10) Ninja.Chuunin_Classify()

mob/proc/Chuunin_Classify()
	if(Chuunin_Second_Part.Find(src)) return
	if(Chuunin_Team.Earth_Scrolls >= 1 && Chuunin_Team.Heaven_Scrolls >= 1)
		Chuunin_Second_Part.Add(src)
		Chuunin_Points = 1
		for(var/obj/Effects/Aura/A) if(A.Creator == src) del(A)
		Checked_X = 0
		CanMove = 0
		freeze ++
		loc = null
		world<<"<b><font color=#FD3838><u><font size=2>* [key] - [name] has managed to pass the first round of the Chunnin Exam!</u>"
		src<<"<b><font color=#FD3838>Please wait while the rest of the contestants finish!"

mob
	Scrolls
		layer = 200
		HP = 1000000000000000000000000000000000000000000000000000000000000000000000000000000000
		Dragonned = 1
		pixel_x = -4
		knocked = 1
		dead = 0
		No_Icon = 1
		icon = 'Scrolls.dmi'
		pheight = 10
		Dodge_Next = 1
		Earth_Scroll icon_state = "Earth"
		Heaven_Scroll icon_state = "Heaven"



mob
	Chuunin_Hokage
		No_Icon = 1
		icon = 'Graphics/Hokage.dmi'
		knocked = 1
		Dragonned = 1
		layer = 250
		icon_state = ""
		New()
			..()
			Flick("Go", src)
turf
	var/Is_Water = 0

	Chuunin_Last_Stage_East
		layer = 32
		pixel_y = -12
		icon = 'Chuunin Last Stage East.dmi'

	Chuunin_Last_Stage_West
		layer = 32
		pixel_x = -24
		pixel_y = -12
		icon = 'Chuunin Last Stage West.dmi'

	Chuunin_Exam
		pixel_y = 0
		layer = 32
		icon = 'Graphics/Stage Chuunin.dmi'

	Chuunin_Exam_Bottom_East
		pixel_y = 0
		layer = 32
		icon = 'Graphics/Chuunin Bottom East.dmi'

	Chuunin_Exam_Bottom_West
		pixel_y = 0
		layer = 32
		icon = 'Graphics/Chuunin Bottom West.dmi'

	Chuunin_Exam_Water_East
		Is_Water = 1
		pixel_y = -25
		layer = 32
		icon = 'Graphics/Chuunin Water East.dmi'

	Chuunin_Exam_Water_West
		Is_Water = 1
		pixel_y = -25
		layer = 32
		icon = 'Graphics/Chuunin Water West.dmi'

	Chunin_Exam_Platforms

		pixel_y = 0
		layer = 35
		First icon = 'Graphics/Stage Chuunin A.dmi'
		First_West icon = 'Graphics/Stage Chuunin A West.dmi'
		Second icon = 'Graphics/Stage Chuunin B.dmi'
		Second_West icon = 'Graphics/Stage Chuunin B West.dmi'
		Third icon = 'Graphics/Stage Chuunin C.dmi'

	Snow
		layer = 35
		Air icon = 'Graphics/Snow Platform Air.dmi'
		Wall icon = 'Graphics/Snow Platform Wall.dmi'
		Corner icon = 'Graphics/Snow Platform Corner.dmi'
		Corner_Wall icon = 'Graphics/Snow Platform Corner Wall.dmi'
		Platform_I icon = 'Graphics/Snow Platform I.dmi'
		Platform_II icon = 'Graphics/Snow Platform II.dmi'

	Sand
		layer = 36
		Floor icon = 'Graphics/Sand Platform.dmi'
		Wall {icon = 'Graphics/Sand Platform Wall.dmi'; pixel_y = 17; layer = 40}
		Wall_Corner_L {icon = 'Graphics/Sand Platform Corner.dmi'; layer = 41}
		Wall_Corner {icon = 'Graphics/Sand Platform Corner.dmi'; pixel_y = -4; layer = 35}
		Wall_I {icon = 'Graphics/Sand Platform I.dmi'; pixel_y = -28; layer = 34}
		Wall_I_ {icon = 'Graphics/Sand Platform I.dmi'; pixel_y = -47; layer = 34}
		Wall_I__ {icon = 'Graphics/Sand Platform I.dmi'; pixel_y = -66; layer = 34}
		Wall_I___ {icon = 'Graphics/Sand Platform I.dmi'; pixel_y = -85; layer = 34}
		Wall_II {icon = 'Graphics/Sand Platform II.dmi'; pixel_y = 17}
		Wall_II_ {icon = 'Graphics/Sand Platform III.dmi'; pixel_y = 17}
		Wall_III {icon = 'Graphics/Sand Platform Big.dmi'; layer = 37}
area

	Background_Snow {icon = 'Graphics/background4.dmi'; layer = 30}
	Background_Sand {icon = 'Graphics/Sand Platform Background.dmi'; layer = 30}
	Background_Sand_Sky {icon = 'Graphics/Sand Platform Sky.dmi'; layer = 30}
	Background_Sand_Floor {icon = 'Graphics/Sand Platform Sky.dmi'; layer = 50}
	Forest_Chuunin
		layer = 15
		icon = 'Graphics/Stage Chuunin.dmi'
		icon_state = "M"
	Water_Chuunin
		layer = 15
		East icon = 'Graphics/Chuunin Background Bottom East.dmi'
		West icon = 'Graphics/Chuunin Background Bottom West.dmi'

var
	list/Chuunin_Second_Part = list()
	list/Chuunin_Colors = list("#C90000", "#414DFF", "#00DEFF", "#56F977", "#FFFA4E", "#FF00EB", "#DD8C00", "#7F7F7F", "#CCE6F1", "#4C3A1C", "#679264", "#755777", "#954F12", "#B5FFBA", "#D4D4FB", "#FFDFA1", "#0D4212", "#C6DCDC2", "#BFE353")
	list/Chuunin_Teams = list()
	Chuunin_Exam_Display
	Chuunin_Started
	Chuunin_Hokage
	Chuunin_Exam
	Chuunin_Part
	Next_Mode


mob/var
	Chuunin_Team/Chuunin_Team
	Chuunin_Battles
	Chuunin_Points
	Chuunin_Leader
	Teams_Created
	Teams_Delay


Chuunin_VS
	var
		list/Players = list()
		Round
		ID

	New(_ID)
		..()
		Chuunin_Teams.Add(src)
		ID = _ID
		Check_Fight()

	proc
		Check_Fight()
			Round ++
			var/list/Players_ = Players
			Players = list()
			for(var/mob/M in Players_)
				if(M.Chuunin_Battles >= 2 && M.Chuunin_Points == 2) world<<"<b><font color=#FD3838><font size=2><u>[M.key] - [M.name] only managed to win once, should he become a Chuunin?!</u>"
				if(M.client && M.Chuunin_Points != 3 && M.Chuunin_Battles < 2) Chuunin_Second_Part.Add(M)
				M.Auto_Spawn()
			var/_Players
			for(var/mob/M in Chuunin_Second_Part)
				if(!M.client || _Players == 2) continue
				_Players ++
				Players.Add(M)
				Chuunin_Second_Part.Remove(M)

			if(_Players == 1)
				for(var/mob/M)
					if(_Players == 2 || M.name == M.key || M.Checked_X == 1) continue
					_Players ++
					Players.Add(M)
					Chuunin_Second_Part.Remove(M)

			else if(!_Players) del(src)
			spawn(15) Fight()

		Fight()
			var/Text
			for(var/mob/M in Players)
				M.Chuunin_Battles ++
				M.Attacking = 0
				M.dead = 0
				M.knocked = 0
				M.CanMove = 1
				M.freeze = 0
				M.Substitution = 0
				M.Village = rand(0, 100000)
				M.Check_Jutsu()
				M.Auto_Spawn()
				M.Checked_X = 1
				M.HP = M.MaxHP
				M.Cha = M.MaxCha
				M.Energy = M.MaxEnergy
				if(M.client)
					M.client.perspective = MOB_PERSPECTIVE
					M.client.eye = M

				if(!Text) Text += "* [M.name]"
				else Text += " Vs [M.name] *"

			world<<"<b><font color=#FD3838><u><font size=3><center>[Text]</u>"
			world<<"<b><font color=#FD3838><font size=3><center>FIGHT!</center>"
			Check_Winner_()

		Check_Winner_()
			var/_Round = Round
			loop
				if(_Round != Round) return
				var/mob/Winner
				var/mob/Loser

				for(var/mob/M in Players)
					if(M.dead) Loser = M
					else Winner = M

				if(Loser)
					world<<"<b><font color=#FD3838><u><font size=3><center>[Winner.name] has defeated [Loser.name]!</u></center>"
					Winner.Chuunin_Points ++
					if(Winner.Chuunin_Points >= 3)
						world<<"<b><font color=#FD3838><font size=2><u>[Winner.key] - [Winner.name] is now a Chuunin!</u>"
						Winner.Statistic.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Promoted To Chuunin! *"
						Winner.Statistic.Rank = "Chuunin"
						Winner.Ryo_Reward(200)
					Check_Fight()

				else spawn(15) goto loop


Chuunin_Team
	var
		list/Players = list()
		mob/Leader
		Earth_Scrolls
		Heaven_Scrolls
		Color
		Name
		ID

	New(_Name, _Leader)
		..()
		Leader = _Leader
		Players.Add(Leader)
		Leader.Chuunin_Team = src
		Leader.Chuunin_Leader = 1
		Leader.Update_Chuunin_Window()
		Name = _Name
		ID = _Name
		for(var/C in Chuunin_Colors) if(!Color)
			Color = C
			Chuunin_Colors.Remove(C)
		Chuunin_Teams.Add(src)

	proc

		Add_Member(mob/Ninja)
			Players.Add(Ninja)
			Ninja.Village = Name
			Ninja.Chuunin_Team = src
			for(var/mob/Ninjas in Players) Ninjas<<"<b><font color=#FD3838><u><font size=2>[Ninja.key] has joined Team [ID]!</u>"
			Ninja.Update_Chuunin_Window()

		Remove_Member(mob/Ninja)
			Ninja.Chuunin_Leader = 0
			Ninja.Chuunin_Team = null
			Ninja.Village = null
			for(var/mob/Ninjas in Players) Ninjas<<"<b><font color=#FD3838><u><font size=2>[Ninja.key] has left Team [ID]!</u>"
			Players.Remove(Ninja)
			Ninja.Update_Chuunin_Window()

		Disband()
			for(var/mob/Ninja in Players) Remove_Member(Ninja)
			Chuunin_Colors.Add(Color)
			del(src)

mob/proc

	Update_Chuunin_Window()
		if(Chuunin_Leader)
			winset(src,"Chuunin_Exam.Create_Team","text='Disband  Team'")
			winset(src,"Chuunin_Exam.Create_Team","command=Disband-Team")
			winset(src,"Chuunin_Exam.Request_Invitation","text='Invite'")
			winset(src,"Chuunin_Exam.Request_Invitation","command=Invite")
			winset(src,"Chuunin_Exam.Leave_Team","text='Kick'")
			winset(src,"Chuunin_Exam.Leave_Team","command=Kick")
		else
			if(!Chuunin_Team)
				winset(src,"Chuunin_Exam.Create_Team","text='Create  Team'")
				winset(src,"Chuunin_Exam.Create_Team","command=Create-Team")
				winset(src,"Chuunin_Exam.Request_Invitation","text='Request  Invitation'")
				winset(src,"Chuunin_Exam.Request_Invitation","command=Request-Invitation")
				winset(src,"Chuunin_Exam.Leave_Team","text=''")
				winset(src,"Chuunin_Exam.Leave_Team","command=Nothing")

			if(Chuunin_Team)
				winset(src,"Chuunin_Exam.Create_Team","text=''")
				winset(src,"Chuunin_Exam.Create_Team","command=Nothing")
				winset(src,"Chuunin_Exam.Request_Invitation","text=''")
				winset(src,"Chuunin_Exam.Request_Invitation","command=Nothing")
				winset(src,"Chuunin_Exam.Leave_Team","text='Leave  Team'")
				winset(src,"Chuunin_Exam.Leave_Team","command=Leave-Team")

mob/verb

	Chuunin_Exam()
		set hidden = 1
		if(Chuunin_Started) return
		Update_Chuunin_Window()
		winshow(src, "Chuunin_Exam", 1)
		if(Statistic.Rank != "Genin") src<<"<b><font color=#FD3838><u>You aren't a Genin, so you can't join any Team, but you can play alone as a rogue ninja.</u>"

	Create_Team()
		set hidden = 1
		if(Chuunin_Started) return

		if(Teams_Created >= 5)
			src<<"<b><font color=#FD3838><u><font size=2>You already created 5 Teams, so you've lost your privilege to use this command!</u>"
			return
		if(Statistic.Rank != "Genin")
			src<<"<b><font color=#FD3838><u>Only Genins are allowed to create teams!</u>"
			return

		if(Chuunin_Team)
			src<<"<b><font color=#FD3838><u>You're already on Team [Chuunin_Team.ID]!</u>"
			return
		var/Name = input("What will be your Team's Name?\n\nCharacters Limit: 18", "Create Team") as text
		if(!Name || length(Name) <= 3 || length(Name) >= 18 || FilterText(Name, ADList)) return
		if(Teams_Created >= 3)
			src<<"<b><font color=#FD3838><u><font size=2>You already created 3 Teams, so you've lost your privilege to use this command!</u>"
			return

		if(Chuunin_Team)
			src<<"<b><font color=#FD3838><u>You're already on Team [Chuunin_Team.ID]!</u>"
			return

		for(var/Chuunin_Team/C in Chuunin_Teams)
			if(C.Name == Name)
				src<<"<b><font color=#FD3838><u>This name is already being used by another Team!</u>"
				return

		Teams_Created ++
		world<<"<b><font color=#FD3838><u><font size=2>[key] has created The Team [Name]!</u></font>"
		new/Chuunin_Team (Name, src)

	Request_Invitation()
		set hidden = 1
		if(Chuunin_Started) return

		if(Statistic.Rank != "Genin")
			src<<"<b><font color=#FD3838><u>Only Genins are allowed to request invitations!</u>"
			return

		if(Chuunin_Team)
			src<<"<b><font color=#FD3838><u>You're already on Team [Chuunin_Team.ID]!</u>"
			return

		var/list/Teams = list()
		for(var/Chuunin_Team/C in Chuunin_Teams) Teams.Add(C.Name)
		var/Chuunin_Team/Chuunin = input("Which will team will receive your request?", "Request Invitation") as null | anything in Teams
		if(!Chuunin || Chuunin_Started) return
		if(Chuunin_Team)
			src<<"<b><font color=#FD3838><u>You're already on Team [Chuunin_Team.ID]!</u>"
			return
		var/P
		for(var/Chuunin_Team/C2 in Chuunin_Teams) if(C2.Name == C)
			for(var/mob/M in C2) P++
			if(P == 3)
				src<<"<b><font color=#FD3838><u>Team [C2.ID] is already full!</u>"
				return
			src<<"<b><font color=#FD3838><u>You've successfully sent your request to [Chuunin.Leader], [Chuunin.ID]'s Leader.</u>"
			C2.Leader<<"<b><font color=#FD3838><u>[key] would like to join your team!</u>"

	Invite()
		set hidden = 1
		if(Chuunin_Started || !Chuunin_Leader) return
		var/In_Team
		for(var/mob/M in Chuunin_Team.Players) In_Team ++
		if(In_Team >= 3)
			src<<"<b><font color=#FD3838><u>Your team is currently full!</u>"
			return
		var/list/Ninjas = list()
		for(var/mob/Ninja in world) if(Ninja.client && !Ninja.Chuunin_Team && Ninja.Statistic.Rank == "Genin") Ninjas.Add(Ninja)
		var/mob/Player = input("Who would you like to invite to your team?", "Invite") as null | anything in Ninjas
		if(!Chuunin_Leader || Chuunin_Started || !Player) return
		if(Player.Chuunin_Team)
			src<<"<b><font color=#FD3838><u>[Player] is already on a Team!</u>"
			return
		var/Confirmation = input(Player, "Would you like to join Team [Chuunin_Team.ID]?", "[Chuunin_Team.ID]'s Invitation") in list("Yes", "No")
		if(!Chuunin_Leader || Chuunin_Started) return
		if(Confirmation == "Yes")
			var/In_TeamX
			for(var/mob/M in Chuunin_Team.Players) In_TeamX ++
			if(In_TeamX >= 3)
				src<<"<b><font color=#FD3838><u>Your team is currently full!</u>"
				return

			if(!Chuunin_Team)
				Player<<"<b><font color=#FD3838><u>The Team which invited you no longer exists!</u>"
				return

			if(Player.Chuunin_Team)
				src<<"<b><font color=#FD3838><u>[Player] is already on a Team!</u>"
				Player<<"<b><font color=#FD3838><u>You're already on a Team!</u>"
				return

			Chuunin_Team.Add_Member(Player)

		if(Confirmation == "No")
			src<<"<b><font color=#FD3838><u>[Player] declined your invitation!</u>"
			Player<<"<b><font color=#FD3838><u>You've declined Team [Chuunin_Team.ID]'s Invitation!</u>"

	Disband_Team()
		set hidden = 1
		if(Chuunin_Started || !Chuunin_Leader) return
		if(alert(src, "Do you really want to disband Team [Chuunin_Team.ID]?", "Disband Team", "No", "Yes") == "Yes")
			if(!Chuunin_Leader || Chuunin_Started) return
			Chuunin_Team.Disband()

	Kick()
		set hidden = 1
		if(Chuunin_Started || !Chuunin_Leader) return
		var/list/Ninjas = list()
		for(var/mob/Ninja in Chuunin_Team.Players) if(Ninja != Chuunin_Team.Leader) Ninjas.Add(Ninja)
		var/mob/Player = input("Who would you like to kick off your team?", "Kick") as null | anything in Ninjas
		if(!Chuunin_Leader || Chuunin_Started || !Player) return
		if(alert(src, "Do you really want to kick [Player] off your team?", "Leave Team", "No", "Yes") == "Yes")

			if(!Chuunin_Leader || Chuunin_Started) return
			if(Player.Chuunin_Team != Chuunin_Team)
				src<<"<b><font color=#FD3838><u>[Player] isn't on your Team!</u>"
				return

			Chuunin_Team.Remove_Member(Player)

	Leave_Team()
		set hidden = 1
		if(Chuunin_Started || !Chuunin_Team) return
		if(alert(src, "Do you really want to leave Team [Chuunin_Team.ID]", "Leave Team", "No", "Yes") == "Yes") if(Chuunin_Team && !Chuunin_Started) Chuunin_Team.Remove_Member(src)

	Check_Teams()
		set hidden = 1
		if(Teams_Delay)
			src<<"<b><font color=#FD3838>Try again in some seconds."
			return
		Teams_Delay = 1
		spawn(30) Teams_Delay = 0
		for(var/Chuunin_Team/Chuunin in Chuunin_Teams)
			src<<"<b><font color=[Chuunin.Color]><u><font size=2>* Team [Chuunin.ID]</u><br>"
			for(var/mob/Ninja in Chuunin.Players)
				if(Ninja.Chuunin_Leader) src<<"<b><font color=[Chuunin.Color]>- Leader [Ninja.key]"
				else src<<"<b><font color=[Chuunin.Color]>- Member [Ninja.key]"