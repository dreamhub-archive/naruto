var/Genin_Exam = 0
var/Genin_Exam_Next = 0
var/list
	Exams = list()
	Active_Genins = list()
	Kakashis_Available = list()



mob/var
	Choose_Character_Genin
	Genin_Exam/Genin_Team
	Observing_Genin
	Kakashi_Genin
	Observe_Alert


turf
	Ninja_Academy
		layer = 3
		icon = 'Ninja Academy.dmi'
	Ninja_Academy_Background icon = 'Ninja Academy Background.dmi'
	Academy_Wall
		pheight = 16

obj
	Player_Kakashi_Spawn_1
	Player_Kakashi_Spawn_2
	Player_Kakashi_Spawn_3
	Player_Spawn_1
	Player_Spawn_2
	Player_Spawn_3

mob/Eternal/verb
	Chuunin_Exam_Next()
		set category = "Modes"
		if(alert(src, "Are you sure?", "Chuunin Exam?", "No", "Yes") == "Yes")
			src<<"<b><font color=[admin_color]><font size=2><u>First you have to display the characters, then, after everybody's choosen, you start the Chuunin Exam, and when everybody who was meant to pass to 2nd part has finished, use Chuunin Second Part!</u>"
			Next_Mode = "Chuunin Exam"
			Current_Log.Add("*[key] is hosting a Chuunin Exam on next round!", 1)
			world<<"<b><font color=[admin_color]><u><center><font size=3>A Chuunin Exam will be hosted on next round!</u></center></font>"


var/Genin_Teams = 1
mob/var/Trouble_Maker = 0



Genin_Exam

	var
		ID
		Checked
		list/Players = list()
		list/Ninjas_Choosen = list()
		mob/Kakashi
		Exam_Round
		Team

	New(_ID)
		..()
		Exams.Add(src)
		ID = _ID
		spawn()
			State()
			World()


	proc

		World()
			..()
			loop
				if(Kakashi)
					for(var/mob/C in Players)
						if(!C.client) continue
						if(C.Genin_Team || C.Kakashi_Genin)
							if(C.Controlling_Object || C.dead) continue
							C.client.perspective = MOB_PERSPECTIVE
							C.client.eye = C
							continue
				spawn(30) goto loop

		State()
			..()
			var/P2
			var/P3

			for(var/mob/M in Players)
				P3++
				if(M.dead) P2++

			if(P2 >= 3) Check_Winner_ ()
			else if(Kakashi)
				if(Kakashi.dead) Check_Winner_()

			else if(!P3)
				Team = Genin_Teams
				Genin_Teams ++
				Exam_Round ++
				Elect_Fighters (1, 3)

			spawn(15) State()


		Restart()
			..()
			world<<"<font color=#6AFB92><b><font size=3><u>Something went wrong during Team [Team]'s Genin Exam, restarting!</u>"

			for(var/mob/M in Players)
				if(M.Trouble_Maker)
					Active_Genins.Remove(M)
					world<<"<font color=#6AFB92><b>[M.key] has been kicked out of the Genin Exam!"
				if(!M.Trouble_Maker)
					Active_Genins.Remove(M)
					Active_Genins.Add(M)
				M.Genin_Team = null
				M.Auto_Spawn()

			if(Kakashi)
				Kakashi.Kakashi_Genin = null
				Kakashi.Genin_Team = null
				Kakashi.Auto_Spawn()
				Kakashi = null

			Players = list()
			Exam_Round++


		Start()
			for(var/mob/K in world)
				if(Kakashi) continue

				if(Kakashis_Available.Find(K.key) && !K.Kakashi_Genin)
					Kakashi = K
					K.Genin_Team = src
					K.Kakashi_Genin = 1
					K.Auto_Spawn()

			if(!Kakashi) Restart()

			if(Kakashi)

				for(var/mob/M in Players)
					M.Attacking = 0
					M.CanMove = 1
					M.freeze = 0
					M.stop()

				Kakashi.CanMove = 1
				Kakashi.freeze = 0
				Kakashi.stop()

				world<<"<font color=#6AFB92><b><font size=3><u>[Kakashi.key] has started Team [Team]'s Genin Exam!</u>"


		Check_Winner_()

			var/Active
			for(var/mob/M in Players) if(!M.dead) Active++

			if(!Active)
				world<<"<font color=#6AFB92><b><font size=2><u>Team [Team] has not managed to defeat Kakashi!</u>"

				for(var/mob/Player in Players)
					Player.Trouble_Maker = 1
					Active_Genins.Remove(Player)
					Player.Genin_Team = null
					Player.Auto_Spawn()

				Players = list()
				Kakashi.Ryo_Reward(25, 1)
				Kakashi.Genin_Team = null
				Kakashi.Kakashi_Genin = null
				Kakashi.Auto_Spawn()
				Kakashi = null

			else if(Active)
				if(Kakashi.dead)
					world<<"<font color=#6AFB92><b><font size=2><u>Team [Team] has successfully defeated Kakashi!</u>"

					for(var/mob/Player in Players)
						Player.Trouble_Maker = 1
						Active_Genins.Remove(Player)
						Player.Genin_Team = null
						Player.Auto_Spawn()
						if(Player.Statistic.Rank == "Academy Student")
							world<<"<font color=#6AFB92><b>* [Player.name] is now a Genin!"
							Player.Statistic.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Promoted To Genin! *"
							Player.Statistic.Rank = "Genin"
							Player.Ryo_Reward(25)
							Player.Auto_Spawn()

						else Player.Ryo_Reward(35)

					Players = list()
					Kakashi.Genin_Team = null
					Kakashi.Kakashi_Genin = null
					Kakashi.Auto_Spawn()
					Kakashi = null


		Elect_Fighters(Active, P)
			Exam_Round ++
			var/_Exam_Round = Exam_Round
			Ninjas_Choosen = list()

			for(var/mob/M in Active_Genins)
				if(!M.client) continue
				if(P == 0 || Kakashis_Available.Find(M.key) || M.Genin_Team) continue
				Active_Genins.Remove(M)
				Players.Add(M)
				M.Choose_Character_Genin = 1
				M.Genin_Team = src
				M.Auto_Spawn()
				P--

			if(P != 0)
				if(P == 3 && !Checked)
					Checked = 1
					var/E
					for(var/Genin_Exam/G in Exams) E++
					if(E == 1)
						world<<"<b><font color=[admin_color]><u><center><font size=3>The Genin Exam has ended!</u></center></font>"
						world.Reboot()
					del(src)
					return

				for(var/mob/M)
					if(!M.client || M.Trouble_Maker) continue
					if(P == 0 || Kakashis_Available.Find(M.key) || M.Genin_Team) continue
					Players.Add(M)
					M.Genin_Team = src
					M.Choose_Character_Genin = 1
					Active_Genins.Remove(M)
					M.Auto_Spawn()
					P--

			world<<"<font color=#6AFB92><b><font size=2><u>Team [Team] has 30 seconds left to choose their characters!</u>"

			spawn(300)
				var/V
				if(_Exam_Round != Exam_Round) return
				for(var/mob/Player in Players) if(Player.client && Player.Choose_Character_Genin == 0) V++
				if(V != 3)
					for(var/mob/Player in Players) if(!Player.client || Player.name == Player.key) Player.Trouble_Maker = 1
					Restart()
				else Start()

var/Last_Genin_Round