mob/var/Exam/Current_Exam
mob/proc/Exam_(var/Task) if(Current_Exam) if(Current_Exam.Part == Task && Current_Exam._Ready_) {spawn() Current_Exam.Update(1); return 1}


Exam
	var
		mob/Ninja
		Part
		_Goal_
		_Ready_
		_Time_
		_Level_ = 0
		Stats = 0
		mob/NPC/Genin_NPC/NPC
		obj/Genin_Exam_Spawn/H_Exam_Area
		obj/Genin_Exam_Spawn/N_Exam_Area

	New(mob/_Ninja)
		..()
		for(var/obj/Genin_Exam_Spawn/G in world)
			if(!G.Occupied && !N_Exam_Area) {G.Occupied = 1; N_Exam_Area = G}
			else if(!G.Occupied && !H_Exam_Area) {G.Occupied = 1; H_Exam_Area = G}
		Ninja = _Ninja
		Ninja.CanChoose = 0
		Ninja.pixel_y = -12
		Ninja.Current_Exam = src
		var/NEM_Round/_Special_ = new/NEM_Round ("Genin Exam")
		NPC = new/mob/NPC/Genin_NPC ()
		_Special_.Join(Ninja)
		_Special_.Join(NPC)
		NPC.pixel_y = -12
		NPC.Target = Ninja
		winset(Ninja, "default.Genin_1", "is-visible=true")
		winset(Ninja, "default.Genin_2", "is-visible=true")
		winset(Ninja, "default.Genin_3", "is-visible=true")
		winset(Ninja, "default.Genin_4", "is-visible=true")
		Get_New_Goal()

	proc
		Destroy(var/S)
			if(Ninja.client)
				winset(Ninja, "default.Genin_1", "is-visible=false")
				winset(Ninja, "default.Genin_2", "is-visible=false")
				winset(Ninja, "default.Genin_3", "is-visible=false")
				winset(Ninja, "default.Genin_4", "is-visible=false")
			if(!S) world<<"<font color=#6AFB92><b><u>* [Ninja.key] has failed the Genin Exam!</u>"
			var/To_Delete = Ninja.NEM_Round
			H_Exam_Area.Occupied = 0
			N_Exam_Area.Occupied = 0
			Ninja.Current_Exam = null
			Current_NEM_Round.Join(Ninja)
			Ninja.CanChoose = 1
			Ninja.Respawn()
			del(To_Delete)
			del(NPC)
			del(src)

		Update(var/S)
			var
				Current_Part = Part
				_HP_ = Ninja.HP
				Duration

			if(!_Time_) Duration = -1
			if(S)
				winset(Ninja, "default.Genin_1", "text='* Complete the Task! [Stats]/[_Goal_] *'")
				if(Stats >= _Goal_) Get_New_Goal()
				return
			else Duration = _Time_

			loop
				if(Current_Part != Part) return
				if(Ninja.knocked) {Destroy(); return}
				if(_Goal_)
					winset(Ninja, "default.Genin_1", "text='* Complete the Task! [Stats]/[_Goal_] *'")
					if(Stats >= _Goal_) Get_New_Goal()
				else winset(Ninja, "default.Genin_1", "text='* Complete the Task! *'")
				winset(Ninja, "default.Genin_3", "text=[url_encode(" [Part]")]")
				winset(Ninja, "default.Genin_4", "text='[Duration]'")
				if(Part == "Avoid being attacked") if(Ninja.HP < _HP_) Destroy()
				if(Part == "Sprint") if(Ninja.vel_x && Ninja.running) Stats ++

				spawn(10)
					Duration --
					if(_Level_ == 5) if(NPC.dead)
						if((Ninja.HP / Ninja.MaxHP)*100 >= 50) Get_New_Goal()
						else Destroy()
						return
					if(Duration == 0)
						if(!_Goal_)
							if(_Level_ == 5) Destroy()
							else Get_New_Goal()
						else Destroy()
					else if(Current_Part == Part) goto loop

		Get_New_Goal()
			winset(Ninja, "default.Genin_4", "text='5'")
			_Level_ += 1

			if(_Level_ == 6)
				world<<"<font color=#6AFB92><b><u>* [Ninja.key] is now a Genin!</u>"
				Ninja.Statistic.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Promoted To Genin! *"
				Ninja.Statistic.Rank = "Genin"
				Ninja.Ryo_Reward(25)
				Ninja.Respawn()
				Destroy(1)
				return


			winset(Ninja, "default.Genin_1", "text='* Get Ready! *'")
			flick("teleport", Ninja)
			_Ready_ = 0
			_Goal_ = 0
			Stats = 0
			Ninja.HP = Ninja.MaxHP
			Ninja.Cha = Ninja.MaxCha
			Ninja.Energy = Ninja.MaxEnergy
			Ninja.icon_state = "mob-standing"
			Ninja.freeze = 1000
			Ninja.Dragonned = 1
			Ninja.dir = EAST
			Ninja.step_x = 0
			Ninja.step_y = 0
			Ninja.loc = H_Exam_Area.loc
			NPC.icon_state = "mob-standing"
			NPC.freeze = 1000
			NPC.Dragonned = 1
			NPC.dir = WEST
			NPC.step_x = 0
			NPC.step_y = 0
			NPC.loc = N_Exam_Area.loc
			if(Part == "Dodge Phoenix Flower") {NPC.Phoenix = 0; NPC._Check_Target()}

			if(_Level_ == 1 || _Level_ == 2)
				var/list/Tasks = list("Knockback the enemy with meele", "Dodge the enemy", "Avoid being attacked", "Meele attack the enemy", "Use Substitution", "Double Jump", "Sprint", "Don't press SPACE", "Don't press D", "Don't press X")
				if(Part) Tasks.Remove(Part)
				Part = pick(Tasks)

				if(Part == "Knockback the enemy with meele") {_Goal_ = 5; _Time_ = 60}
				if(Part == "Dodge the enemy") {_Goal_ = 10; _Time_ = 60}
				if(Part == "Meele attack the enemy") {_Goal_ = 10; _Time_ = 60}
				if(Part == "Use Substitution") {_Goal_ = 3; _Time_ = 60}
				if(Part == "Double Jump") {_Goal_ = 10; _Time_ = 60}
				if(Part == "Sprint") {_Goal_ = 15; _Time_ = 30}
				if(Part == "Don't press SPACE") {_Time_ = 15}
				if(Part == "Don't press D") {_Time_ = 30}
				if(Part == "Don't press X") {_Time_ = 30}
				if(Part == "Avoid being attacked") {_Time_ = 15}

			else if(_Level_ == 3 || _Level_ == 4)
				var/list/Tasks = list("Land Explosive Kunai", "Land Raiton Sphere", "Land Chidori", "Land Giant FireBall", "Use upward meele on the enemy", "Dodge Phoenix Flower")
				if(Part) Tasks.Remove(Part)
				Part = pick(Tasks)

				if(Part == "Land Explosive Kunai") {_Goal_ = 7; _Time_ = 60}
				if(Part == "Land Raiton Sphere") {_Goal_ = 4; _Time_ = 60}
				if(Part == "Land Chidori") {_Goal_ = 2; _Time_ = 60}
				if(Part == "Land Giant FireBall") {_Goal_ = 1; _Time_ = 60}
				if(Part == "Use upward meele on the enemy") {_Goal_ = 3; _Time_ = 60}
				if(Part == "Dodge Phoenix Flower") {_Goal_ = 10; _Time_ = 60; spawn(50) NPC.Phoenix()}

			else if(_Level_ == 5)
				Part = "Defeat the enemy with >50% HP"
				_Time_ = 250
				NPC.HP = 175
				NPC.MaxHP = 175

			if(_Goal_) winset(Ninja, "default.Genin_1", "text='* Get Ready! 0/[_Goal_] *'")
			winset(Ninja, "default.Genin_3", "text=[url_encode(" [Part]")]")
			winset(Ninja, "default.Genin_4", "text='5'")
			spawn(10) winset(Ninja, "default.Genin_4", "text='4'")
			spawn(20) winset(Ninja, "default.Genin_4", "text='3'")
			spawn(30) winset(Ninja, "default.Genin_4", "text='2'")
			spawn(40) winset(Ninja, "default.Genin_4", "text='1'")
			spawn(50)
				_Ready_ = 1
				Ninja.dir = EAST
				Ninja.Dragonned = 0
				Ninja.freeze = 0
				Ninja.stop()
				NPC.dir = WEST
				NPC.Dragonned = 0
				NPC.freeze = 0
				NPC.stop()
				Update()