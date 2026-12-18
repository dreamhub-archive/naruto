mob/var/tmp/NEM_Round/NEM_Round
mob/var/tmp/NEM_Side/NEM_Side
var/tmp/NEM_Side/Leaf
var/tmp/NEM_Side/Akatsuki

var/New_Mode
var/Question_Number
var/Question_Time
mob/var/Question_Alert

proc

	Start_New_Round()
		New_Mode = Next_Round
		Next_Round = null

		for(var/NEM_Round/R in Active_Rounds) if(Arena != R) del(R)
		for(var/mob/M in world) M.Respawn()
		Current_NEM_Round = new/NEM_Round ("Normal")

		Ask_Question()
		Characters_Check()
		//if(New_Mode == "Colosseum" || New_Mode == "Tourney") spawn() AFK_Check_Process()
		spawn()
			if(New_Mode == "King Of The Hill") {Question_Time = 1500; new/NEM_Round ("Normal", "King Of The Hill")}
			if(New_Mode == "Tourney") {Question_Time = 10; new/NEM_Round ("Normal", "Tourney")}

	Ask_Question()
		Question_Time = 45
		Question_Number = rand(1, 999999)
		var/QN = Question_Number
		for(var/client/M) spawn() M.mob.Question(QN)

		loop
			Question_Time --
			if(Question_Time) spawn(10) goto loop

			else
				Question_Number = 0
				for(var/client/C)
					winshow(C, "Round Alert", 0)
					if(C.mob.Question_Alert == 1)
						if(C.mob.key != C.mob.name && !C.mob.dead) continue
						Current_NEM_Round.Join(C.mob)
						C.mob.Respawn()
						C.mob.Question_Alert = 0
				if(New_Mode == "Colosseum") Colosseum_D.Go()

mob/proc
	Question(QN, G)
		if(!G)
			CanChoose = 0
			Question_Alert = 1
			On_Special_Character_Screen = 1
			Current_NEM_Round.Join(src)
			loc = locate(279, 10, 2)
			winset(src, "default.Arena", "text='Arena'")

		Center("Round Alert", 1)

	Center(control_id, var/G)
		var/loc_id = "default"
		var/size = winget(src, control_id, "size")
		var/pos = findtext(size,"x",1,0)
		var/w = text2num(copytext(size,1,pos))
		var/h = text2num(copytext(size,pos+1))
		var/Size = winget(src, loc_id, "size")
		var/x_pos = findtext(Size,"x",1,0)
		var/W = text2num(copytext(Size,1,x_pos))
		var/H = text2num(copytext(Size,x_pos+1))
		var/Pos = winget(src, loc_id, "pos")
		var/c_pos = findtext(Pos,",",1,0)
		var/X = text2num(copytext(Pos,1,c_pos))
		var/Y = text2num(copytext(Pos,c_pos+1))
		var/x = (W - w) / 2 + X
		var/y = (H - h) / 2 + Y
		if(!G) winset(src, control_id, "pos=[x],[y-154]")
		else if(G == 1) winset(src, control_id, "pos=[x],[y-300]")
		else if(G == 2) winset(src, control_id, "pos=[x],[y-325]")
		else if(G == 3) winset(src, control_id, "pos=[x],[y+5]")
		else if(G == 4) winset(src, control_id, "pos=[x],[y-5]")
		else if(G == 5) winset(src, control_id, "pos=[x],[y-325]")
		else if(G == 6) winset(src, control_id, "pos=[x],[y+49]")
		else if(G == 7) winset(src, control_id, "pos=[x],[y-19]")
		else if(G == 8) winset(src, control_id, "pos=[x],[y-18]")
		winshow(src, control_id, 1)
		winset(src, "Round Alert.Special_Round", "text='[New_Mode]'")
		if(New_Mode == "Colosseum") winset(src, "Round Alert.Special_Round", "command=Question-Colosseum")
		else if(New_Mode == "Tourney") winset(src, "Round Alert.Special_Round", "command=Question-Tourney")
		else winset(src, "Round Alert.Special_Round", "command=Question-KoTH")

mob/verb
	Question_Decide(S as text)
		set hidden = 1
		if(NEM_Round == Arena) {src<<"<b><font color=red><u>First you have to leave Arena.</u>"; return}
		if(NEM_Round.Mode == "Challenge" || NEM_Round.Type == "King Of The Hill") return
		Question_Alert = 1
		if(!Question_Time || Question_Alert <= 1 && name != key && !dead) return

		if(S == "Main")
			if(NEM_Round == Current_NEM_Round && loc != locate(279, 10, 2)|| NEM_Round.Type == "Tourney" && !Lost_Tourney)
				winshow(src, "Round Alert", 0)
				return
			Question_Alert = 0
			Current_NEM_Round.Join(src)
			Respawn()
		else if(S == NEM_Round.Type) return
		else if(S == "a897d4q9we1fasd") Question_Alert = 2
		else if(S == "b9asd8196ewq8r") for(var/NEM_Round/N in Active_Rounds) if(N.Type == "Tourney") {Question_Alert = 0; N.Join(src); Respawn()}
		else if(S == "zxv89c1z981qw9") for(var/NEM_Round/N in Active_Rounds) if(N.Type == "King Of The Hill") {Question_Alert = 0; N.Join(src); Respawn()}
		winshow(src, "Round Alert", 0)

	Question_Colosseum() {set hidden = 1; Question_Decide("a897d4q9we1fasd")}
	Question_Tourney() {set hidden = 1; Question_Decide("b9asd8196ewq8r")}
	Question_KoTH() {set hidden = 1; Question_Decide("zxv89c1z981qw9")}

proc
	Check_Colosseum()
		spawn(15)
			var/NC
			var/_Announced_
			for(var/NEM_Round/N in Active_Rounds) if(N.Type == "Colosseum") NC ++
			if(!NC)
				if(!_Announced_) world << "<b><font color=#A80000><font size=3><u>Colosseum is over!</u>"
				_Announced_ = 1
				MCKN = "None"
				MCKNV = 0
				for(var/Statistic/S in Statistics)
					if(S.C_Victories > MCKNV) {MCKN = S.Ninja; MCKNV = S.C_Victories}
					if(S.Wasted_Cloak)
						S.Wasted_Cloak = 0
						S.Cloaks --
				Update_Ranking()
				New_Mode = null


NEM_Round
	var
		Mode
		Type
		Time = 20
		Started
		list/Groups = list()
		list/Ninjas = list()
		list/Ninjas_ = list()
		list/Scrolls = list()
		list/Images = list()
		list/Picked_Characters = list()
		list/Shurikens = list()
		list/Puppets = list()
		Bijuu_Dama

	New(_Mode, _Type)
		..()
		Type = _Type

		if(Type == "Tourney")
			Time = 90
			Groups.Add(new/NEM_Side ("Random"))
			for(var/obj/Login_Screen/L in world) if(L.Owns_Special_Character || L.name in list("Kiba", "Hashirama Senju", "Choji", "Tayuya", "Jirobo")) Picked_Characters.Add(L)
			Tournament_GoingOn = 1
			Round_GoingOn = 0
			Next_Round = null
			Tournament_Start()
			Count_Time()
			for(var/NEM_Round/N in Active_Rounds) if(N.Mode == "Normal" && N != src) if(Spawn == 3)
				NextSpawn ++
				Spawn ++
				Groups = list()

				var/NEM_Side/_Leaf = new/NEM_Side ("Allied Shinobis Forces")
				var/NEM_Side/_Akatsuki = new/NEM_Side ("Akatsuki")
				for(var/obj/Leaf_Spawn/S in world) if(Spawn == 1 && S.z == 1 || Spawn == 2 && S.z == 4 || Spawn == 3 && S.z == 7 || Spawn == 4 && S.z == 9 || Spawn == 5 && S.z == 13) {Leaf = _Leaf; _Leaf.Spawns.Add(S)}
				for(var/obj/Akatsuki_Spawn/S in world) if(Spawn == 1 && S.z == 1 || Spawn == 2 && S.z == 4 || Spawn == 3 && S.z == 7 || Spawn == 4 && S.z == 9 || Spawn == 5 && S.z == 13) {Akatsuki = _Akatsuki; _Akatsuki.Spawns.Add(S)}
				N.Groups.Add(_Akatsuki)
				N.Groups.Add(_Leaf)
				_Leaf.Enemy = _Akatsuki
				_Akatsuki.Enemy = _Leaf


		if(Type == "King Of The Hill")
			Time = 1500
			for(var/Zones/Z) Z.Check_Status(src)
			Groups.Add(new/NEM_Side ("Random"))
			for(var/obj/Login_Screen/Pein_Face/L in world) Picked_Characters.Add(L)
			Next_Round = null
			Count_Time()

		if(_Mode == "Challenge")

			var/NEM_Side/West = new/NEM_Side ("West", "West")
			var/NEM_Side/East = new/NEM_Side ("East", "East")
			if(Type != "Colosseum")
				for(var/obj/Challenge/S in world) if(!S.Occupied && S.Direction == EAST && !West.Ready) {S.Occupied = 1; West.Ready = 1; West.Spawns.Add(S)}
				for(var/obj/Challenge/S in world) if(!S.Occupied && S.Direction == WEST && !East.Ready) {S.Occupied = 1; East.Ready = 1; East.Spawns.Add(S)}
				Next_Round = null
			else
				for(var/obj/Login_Screen/L in world) if(L.Owns_Special_Character || L.Healer) Picked_Characters.Add(L)
				for(var/obj/Challenge_Colosseum/S in world) if(!S.Occupied && S.Direction == EAST && !West.Ready) {S.Occupied = 1; West.Ready = 1; West.Spawns.Add(S)}
				for(var/obj/Challenge_Colosseum/S in world) if(!S.Occupied && S.Direction == WEST && !East.Ready) {S.Occupied = 1; East.Ready = 1; East.Spawns.Add(S)}
			Count_Time()

			West.Enemy = East
			East.Enemy = West
			Groups.Add(West)
			Groups.Add(East)

		else if(_Mode == "Arena")
			var/NEM_Side/Arena = new/NEM_Side ("Arena")
			spawn() for(var/obj/Leaf_Spawn/S in world) if(S.z == 2) Arena.Spawns.Add(S)
			Groups.Add(Arena)

		else if(_Mode == "Normal")

			if(!Type)
				if(!NextSpawn) Spawn = 1
				NextSpawn ++
				if(NextSpawn >= 6) {NextSpawn = 1; Spawn = 1}
				else Spawn = NextSpawn


				var/NEM_Side/_Leaf = new/NEM_Side ("Allied Shinobis Forces")
				var/NEM_Side/_Akatsuki = new/NEM_Side ("Akatsuki")
				for(var/obj/Leaf_Spawn/S in world) if(Spawn == 1 && S.z == 1 || Spawn == 2 && S.z == 4 || Spawn == 3 && S.z == 7 || Spawn == 4 && S.z == 9 || Spawn == 5 && S.z == 13) {Leaf = _Leaf; _Leaf.Spawns.Add(S)}
				for(var/obj/Akatsuki_Spawn/S in world) if(Spawn == 1 && S.z == 1 || Spawn == 2 && S.z == 4 || Spawn == 3 && S.z == 7 || Spawn == 4 && S.z == 9 || Spawn == 5 && S.z == 13) {Akatsuki = _Akatsuki; _Akatsuki.Spawns.Add(S)}
				Groups.Add(_Akatsuki)
				Groups.Add(_Leaf)
				_Leaf.Enemy = _Akatsuki
				_Akatsuki.Enemy = _Leaf

		Mode = _Mode
		Active_Rounds.Add(src)

	Del()
		if(Scrolls) for(var/S in Scrolls) del(S)
		if(Shurikens) for(var/S in Shurikens) del(S)
		for(var/mob/S in Scrolls) S.Del(1)

		Active_Rounds.Remove(src)
		if(Mode == "Challenge")
			for(var/NEM_Side/N in Groups) for(var/obj/Challenge/C in N.Spawns) C.Occupied = null
			for(var/NEM_Side/N in Groups) for(var/obj/Challenge_Colosseum/C in N.Spawns) C.Occupied = null

			if(Type == "Colosseum")
				Check_Colosseum()

			for(var/mob/M in Ninjas) if(M.Real)
				Current_NEM_Round.Join(M)
				M.Visible_Player = 1
				M.Respawn()

		if(Type == "King Of The Hill")
			Score_Time(src)
			New_Mode = null
			var/Points_
			var/Squad/Squad_Winning

			for(var/Squad/S in Squads) if(S.Points > Points_)
				Points_ = S.Points
				Squad_Winning = S

			for(var/mob/M in Ninjas) if(M.Real)
				if(M.Squad)
					if(M.Squad == Squad_Winning) {M.Statistic.Reputation_Win(5); M.Ryo_Reward((M.Squad.Points/length(M.Squad.Members))*2)}
					else M.Ryo_Reward(M.Squad.Points/length(M.Squad.Members))
				Current_NEM_Round.Join(M)
				M.Respawn()

			world<<"<b><font color=[admin_color]><font size=4><center><u>* King of the Hill has concluded!</u></center>"
			if(Squad_Winning) world<<"<br><br><font color=[admin_color]><font size=3><b>* The Winner Is Squad [Squad_Winning.Name]!</font>"

			for(var/Squad/S in Squads) S.Del(1)


		if(Type == "Tourney")
			Score_Time(src)
			New_Mode = null
			Tournament_GoingOn = 0
			for(var/mob/M in Ninjas) if(M.Real)
				Current_NEM_Round.Join(M)
				M.Respawn()
		..()


	proc
		Count_Time()
			..()
			loop
				spawn(10)
					Time--

					if(!Time)
						if(Type == "Tourney")
							Tournament_Verification(src)
							return
						else if(Mode == "Challenge")
							if(Started)
								for(var/mob/M in Ninjas)
									spawn()
										M.Respawn()
										if(Type != "Colosseum") M<<"<b><font color=[admin_color]><u>* Challenge.- This battle has lasted too long, restarting!</u>"
										else
											M<<"<b><font color=#A80000><u>* Colosseum.- This battle has lasted too long, restarting!</u>"
											M.Statistic.Reputation_Lose(0.05 *(M.Statistic.Reputation))
								del(src)
							else
								var/A
								for(var/NEM_Side/G in Groups) if(G.Ninjas) A++
								if(A != 2)

									if(Type == "Colosseum")
										var/Statistic/Not_Fighting
										for(var/mob/M in Ninjas) if(M.name == M.key) Not_Fighting = M.Statistic
										for(var/mob/M in Ninjas)
											if(A == 0) M.Statistic.Reputation_Lose(0.05 *(M.Statistic.Reputation))
											else
												M.Visible_Player = 1

												if(M.name != M.key)
													M.Ryo_Reward (10, 1)
													M.Statistic.Reputation_Win(0.05 *(Not_Fighting.Reputation), 1)
													M.Statistic.C_Victories ++
													M.Statistic.TV ++
													if(M.Statistic.C_Victories > M.Statistic.MC_Victories) M.Statistic.MC_Victories = M.Statistic.C_Victories
												else M.Statistic.Reputation_Lose(0.05 *(Not_Fighting.Reputation))

									for(var/mob/M in Ninjas)
										M.Respawn()
										if(Type != "Colosseum") M<<"<b><font color=[admin_color]><u>* Challenge.- Someone forgot to pick a character!</u>"
										else {M.Visible_Player = 1; M<<"<b><font color=#A80000><u>* Colosseum.- Someone forgot to pick a character!</u>"}

									spawn() del(src)
								else
									for(var/mob/M in Ninjas)
										if(Type != "Colosseum") M<<"<b><font color=[admin_color]><u>* Challenge.- It's Time To Fight! Good luck!</u>"
										else {M.Visible_Player = 1; M<<"<b><font color=#A80000><u>* Colosseum.- It's Time To Fight! Good luck!</u>"}
										M.freeze = 0
									Started = 1
									Time = 1500
									goto loop

						else del(src)

					else goto loop

		Join(mob/Ninja)
			..()
			if(!Ninja) return
			if(Type == "Tourney") Ninja.Auto_Spawn()
			if(Type == "Colosseum" || Type == "King Of The Hill")

				spawn() if(Type == "King Of The Hill")
					if(Ninja.client)
						winset(Ninja, "default.Arena", "text=Squads")
						winset(Ninja, "default.Arena", "command=Squads")

			if(Mode == "Genin Exam" || Mode == "Challenge" || Type == "Tourney") Ninja.NEM_Side = null
			if(Ninjas_.Find(Ninja.key))
				if(Type != "Colosseum") Ninja.verbs+=typesof(/mob/Dead/verb)
				Ninja.loc = locate(279, 10, 2)
				Ninja.On_Special_Character_Screen = 1
				Ninja.CreatedAVotation = 1
				Ninja.CanChoose = 0
				Ninja.freeze = 1000
			if(Ninja.NEM_Round)
				Ninja.NEM_Round.Ninjas.Remove(Ninja)
				Ninja.NEM_Side = null
			if(Ninja.client && Current_NEM_Round == src && Time_Left <= 0)
				Ninja.freeze = 100
				Ninja.CanMove = 0
				Ninja.CanChoose = 0
				Ninja.CreatedAVotation = 1
				Ninja.loc = locate(279, 10, 2)
				Ninja.On_Special_Character_Screen = 1
				if(Type != "Colosseum") Ninja.verbs+=typesof(/mob/Dead/verb)
			Ninja.NEM_Round = src
			Ninjas.Add(Ninja)
			spawn() for(var/obj/S in Ninja.NEM_Round.Picked_Characters)
				var/image/L = image('Locked.dmi', S, null, 10000000000000000000000)
				Ninja << L

		Spawn(mob/Ninja)
			if(Ninja.NEM_Round.Mode == "Challenge")
				Ninja.Village = rand(1, 1000000)
				Ninja.NEM_Round.Ninjas.Remove(Ninja)
				Ninja.NEM_Round.Ninjas.Add(Ninja)
				for(var/NEM_Side/S in Ninja.NEM_Round.Groups) if(!Ninja.NEM_Side && S.Ready == 1)
					Ninja.NEM_Side = S
					S.Ready = Ninja
					S.Name = Ninja.name
					if(Type == "Colosseum")
						if(Ninja.Statistic.Reputation_Rank != "Random Ninja") S.Name = "{[Ninja.Statistic.Reputation_Rank]} [Ninja.key]"
						else S.Name = Ninja.Statistic.Reputation_Rank
				for(var/obj/Challenge/C in Ninja.NEM_Side.Spawns)
					if(C.Direction == EAST) Ninja.dir = EAST
					else Ninja.dir = WEST
					Ninja.Teleport_(C)
				for(var/obj/Challenge_Colosseum/C in Ninja.NEM_Side.Spawns)
					if(C.Direction == EAST) Ninja.dir = EAST
					else Ninja.dir = WEST
					Ninja.Teleport_(C)

			else
				if(Ninja.NEM_Round.Mode == "Arena")
					Ninja.Village = rand(1, 1000000)
					Ninja.dir = pick(EAST, WEST)
					for(var/NEM_Side/S in Ninja.NEM_Round.Groups) Ninja.NEM_Side = S

				if(Ninja.NEM_Side) for(var/S in Ninja.NEM_Side.Spawns)
					Ninja.Teleport_(S)
					spawn()
						if(Ninja.Village == "Leaf") Ninja.dir = EAST
						if(Ninja.Village == "Akatsuki") Ninja.dir = WEST
					Ninja.NEM_Side.Spawns.Remove(S)
					Ninja.NEM_Side.Spawns.Add(S)

				else if(Time_Left <= 0 && src == Current_NEM_Round)
					Ninja.freeze = 100
					Ninja.CanMove = 0
					Ninja.CanChoose = 0
					Ninja.CreatedAVotation = 1
					Ninja.loc = locate(279, 10, 2)
					Ninja.On_Special_Character_Screen = 1
					if(Type != "Colosseum") Ninja.verbs+=typesof(/mob/Dead/verb)

		Shout(Text) Ninjas<<Text


var/_Announced_V = 0

NEM_Side
	var
		Name
		Ninjas = 0
		Healers = 0
		NEM_Side/Enemy
		list/Spawns = list()
		Direction
		Ready
		Type

	New(_Name, _Type)
		..()
		Name = _Name
		if(_Type) Type = _Type

proc

	Score_Time(NEM_Round/NEM_Round)
		fdel("Scoreboard.sav")
		for(var/mob/M in NEM_Round.Ninjas)
			M.Refund_Custom()
			if(M.client)
				M.SaveScores()
				Ranking(M)
		for(var/mob/M in NEM_Round.Ninjas) RankingDisplay(M)
		Check_Winner_Score()

obj/Challenge {var {Occupied; Direction}}
obj/Challenge_Colosseum {var {Occupied; Direction}}
obj/Genin_Exam_Spawn {var{Occupied}}
obj/Leaf_Spawn
obj/Akatsuki_Spawn
mob/var/Genin_Spawn_Area
mob/var/Leaving_Arena
mob/var/Challenge_Cooldown
var/NEM_Round/Arena = new/NEM_Round ("Arena")

mob/verb/Squads()
	set hidden = 1
	if(NEM_Round.Type != "King Of The Hill") return
	winshow(usr, "Squads", 1)

mob/verb/Arena()
	set hidden = 1
	if(Leaving_Arena) return

	var/_Page = winget(src, "default.Arena", "text")

	if(_Page == "Leave Arena")
		if(key == name) return
		if(Controlling_Object) del(Controlling_Object)
		Leaving_Arena = 1
		winset(src, "default.Arena", "text='Arena'")
		loop
			if(Dragonned || freeze) {spawn(10) goto loop}
			else
				Respawn()
				Leaving_Arena = 0
				Current_NEM_Round.Join(src)
	else

		if(NEM_Round != Current_NEM_Round || Question_Alert) return
		if(Current_NEM_Round == "Normal" && !CTD || NEM_Round.Type == "Colosseum")
			src<<"<b><font color=red><u>You can only join the Arena during normal rounds!</u>"
			return

		if(name != key && !dead)
			src<<"<b><font color=red><u>You can't join the Arena now, you have to be dead!</u>"
			return

		if(name == key || dead)
			client.images = null
			Respawn(0)
			CanChoose = 1
			Arena.Join(src)
			src<<"<b><font color=red><u>Now you have to choose the character you want to use!</u>"
			winset(src, "default.Arena", "text='Leave Arena'")

mob/verb/Challenge()
	if(NEM_Round != Current_NEM_Round || Question_Alert) return
	if(Next_Round == "Colosseum") {src<<"<b><font color=red><u>Colosseum Fights will be held in next round, so you can not challenge until it's started!</u>"; return}
	var/A = input(src, "What do you want to do?", "* Challenge *") in list("Challenge", "Ignore", "UnIgnore")
	if(A == "Ignore")
		var/list/Players = list()
		for(var/mob/M) if(M.client && M != src) {if(Ignored_Challengers.Find(M)) continue; Players.Add(M)}
		var/mob/Player = input("Who do you want to ignore?", "* Challenge.- Ignore *") as null | anything in Players
		if(!Player) return
		if(alert(src, "Are you sure?", "* Challenge.- Ignore [Player.key] *", "No", "Yes") == "Yes")
			Ignored_Challengers.Remove(Player)
			Ignored_Challengers.Add(Player)
			src<<"<b><font color=red><u>You will no longer receive [Player.key]'s Challenge Petitions.</u>"

	else if(A == "UnIgnore")
		var/list/Players = list()
		for(var/mob/M in Ignored_Challengers) if(M.client) Players.Add(M)
		var/mob/Player = input("Who do you want to unignore?", "* Challenge.- UnIgnore *") as null | anything in Players
		if(!Player) return
		if(alert(src, "Are you sure?", "* Challenge.- UnIgnore [Player.key] *", "No", "Yes") == "Yes")
			Ignored_Challengers.Remove(Player)
			src<<"<b><font color=red><u>You will now receive [Player.key]'s Challenge Petitions.</u>"

	else if(A == "Challenge")
		if(NEM_Round != Current_NEM_Round) return
		if(Challenge_Cooldown) {Announced("<font color=#609BF2><b><u>* Please, wait...", Challenge_Cooldown); return}

		var/C
		for(var/NEM_Round/N in Active_Rounds) if(N.Mode == "Challenge") C++
		if(C >= 5) {Announced("<font color=#609BF2><b><u>* There are too many challenges going on already.", 5); return}
		var/list/Players = list()
		for(var/mob/M) if(M.client && M.key == M.name && M != src || M.client && M.dead && M != src) {if(M.Ignored_Challengers.Find(src) || M.NEM_Round.Mode == "Challenge" || M.NEM_Round != Current_NEM_Round) continue; Players.Add(M)}
		var/mob/Player = input("Who do you want to challenge?", "* Challenge *") as null | anything in Players
		if(!Player) return
		if(Player.Ignored_Challengers.Find(src)) return
		if(Challenge_Cooldown) {Announced("<font color=#609BF2><b><u>* Please, wait...", Challenge_Cooldown); return}
		Challenge_Cooldown = 7
		var/Q = input(Player, "[key] wants to have a challenge with you!", "* Challenge Petition *") in list("Accept", "Reject")
		if(Q == "Reject") src<<"<b><font color=red><u>[Player.key] has rejected your challenge petition!</u>"
		else
			if(Player.NEM_Round != Current_NEM_Round || NEM_Round != Current_NEM_Round || Player.Question_Alert || Question_Alert) return
			if(Player.name != Player.key && !Player.dead) {Player<<"<b><font color=red><u>To accept the challenge you must be dead!</u>"; src<<"<b><font color=red><u>[Player.key] has to be dead to fight you!"; return}
			if(name != key && !dead) {src<<"<b><font color=red><u>To accept the challenge you must be dead!</u>"; Player<<"<b><font color=red><u>[key] has to be dead to fight you!"; return}
			world<<"<b><font color=[admin_color]><u>* Challenge.- [key] will shortly fight [Player.key]!</u>"
			C = 0
			for(var/NEM_Round/N in Active_Rounds) if(N.Mode == "Challenge") C++
			if(C >= 5) {Announced("<font color=#609BF2><b><u>* There are too many challenges going on already.", 5); return}
			var/NEM_Round/Challenge_ = new/NEM_Round ("Challenge")
			Respawn()
			Player.Respawn()
			Challenge_.Join(src)
			Challenge_.Join(Player)

mob/var/list/Ignored_Challengers = list()