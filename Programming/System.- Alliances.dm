var/list/Alliances = list()
var/Nothing = 'Graphics/Nothing.dmi'
mob/var/Alliance
	Alliance
	Alliance_R
	_Genin_Exam_On_

area/Black
	icon = 'Graphics/Ultra Black.dmi'
	layer = 100000000

Alliance
	var
		Statistic/Leader
		Name
		Type
		Victories = 0
		Loss = 0
		Tax = 5
		Ryo = 3000
		Logo
		In_War
		Storyline
		Created_On
		Required_Reputation = 10
		Required_Ryo = 150
		tmp/Rank
		tmp/Score
		tmp/list/Genins = list()
		tmp/Genin_Exam_Current
		tmp/Promote_Delay
		tmp/Invite_Delay
		tmp/Taxes_Delay
		tmp/Exam_Delay
		tmp/R_Ryo_Delay
		tmp/R_Reputation_Delay
		Today_Pill
		Current_Pill
		tmp/list/_Members = list()
		Pills_In_List = list()
		list/Members = list()

	New(_Name, _Type, mob/_Leader, Date)
		..()

		Genins = list()
		spawn() for(var/Statistic/S in Members) if(S.Last_Time_Seen == "Now") S.Last_Time_Seen = "[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")]"
		if(_Name) Name = _Name
		if(_Type) Type = _Type
		if(Date)
			Created_On = Date
			Storyline += "<font color=#3681E3><u>[Created_On] - <font color=#4A8BE1>Formed by [_Leader.key]!</u><br>"
		if(_Leader)
			Update_Village()
			Members.Add(_Leader.Statistic)
			_Members.Add(_Leader)
			Leader = _Leader.Statistic
			_Leader.Statistic.Village = src
			_Leader.Alliance_R = src
			_Leader.Current_Village()
			Show(_Leader)
			Alliances.Add(src)
		else
			if(!Required_Reputation) Required_Reputation = 10
			if(!Required_Ryo) Required_Ryo = 150

	proc
		Update_Village()
			var/list/Pills_ = list()
			var/list/Pills = list("Height", "Blood", "Delay", "Energy", "Golden", "Stealth", "Immunity")
			for(var/P in Pills) if(P == Current_Pill) Pills.Remove(P)

			loop
				for(var/P in Pills)
					if(length(Pills_) == 2 || Pills_.Find(P)) continue
					if(prob(100/length(Pills))) Pills_.Add(P)
				if(length(Pills_) < 2) goto loop

			Pills_In_List = Pills_
			Current_Pill = null
			Today_Pill = null

		Start_Genin()
			Genin_Exam_Current = 1
			spawn(18000)
				Genin_Exam_Current = 0
				for(var/mob/M in _Members)
					M.Announced("<font color=#609BF2><b><u>* The Genin Exam has ended!", 15)
					if(M.Statistic.Rank == "Academy Student") M.Invite_To_Exam(0)

		Delay(Var, Value)

			if(Var == "Exam")
				Exam_Delay = Value
				loop
					spawn(10)
						Exam_Delay --
						if(Exam_Delay) goto loop

			if(Var == "Invite")
				Invite_Delay = Value
				loop
					spawn(10)
						Invite_Delay --
						if(Invite_Delay) goto loop

			else if(Var == "Taxes")
				Taxes_Delay = Value
				loop
					spawn(10)
						Taxes_Delay --
						if(Taxes_Delay) goto loop

			else if(Var == "Promote")
				Promote_Delay = Value
				loop
					spawn(10)
						Promote_Delay --
						if(Promote_Delay) goto loop

			else if(Var == "Required Reputation")
				R_Reputation_Delay = Value
				loop
					spawn(10)
						R_Reputation_Delay --
						if(R_Reputation_Delay) goto loop

			else if(Var == "Required Ryo")
				R_Ryo_Delay = Value
				loop
					spawn(10)
						R_Ryo_Delay --
						if(R_Ryo_Delay) goto loop

		Organize()
			var/list/Players = Members
			Members = list()
			for(var/Statistic/S in Players) if(S == Leader) {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank != "ANBU" && S.Rank != "Jounin" && S.Rank != "Chuunin" && S.Rank != "Genin" && S.Rank != "Academy Student") {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank == "ANBU") {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank == "Jounin") {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank == "Chuunin") {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank == "Genin") {Members.Add(S); Players.Remove(S)}
			for(var/Statistic/S in Players) if(S.Rank == "Academy Student") {Members.Add(S); Players.Remove(S)}

		Show(mob/Player)
			Update(Player)
			Player.Center("Village", 4)
			winshow(Player, "Village", 1)
			Player.Alliance_R = src

		Update(mob/Player)
			if(Logo) winset(Player, "Village.Village Logo", "image=\ref[Logo]")
			else winset(Player, "Village.Village Logo", "image=\ref[Nothing]")
			winset(Player, "Village.Ranking", "text='[Rank]'")
			winset(Player, "Village.Village Text", "text='[Type]'")
			winset(Player, "Village.Village Name", "text='* [Name] *'")
			var/Window = "<html><body><font color=#2F81FE><style = \"text/css\">body { background-color:#1A1E2E} </style><b><font size=3><u>[Leader.Rank]: <font color=#438EFE>[Leader.Ninja]</u><font size=2><br><font color=#5799FC><i>Ryo: <font color=#6CA5FA>[Ryo]<br><font color=#5799FC>Taxes: <font color=#6CA5FA>[Tax]%<br><br>"
			if(!Player.Statistic.Village) Window += "<a href='?src=\ref[src];action=Join Village I'>Join</a>"
			if(Player.Statistic.Village == src) Window += "<a href='?src=\ref[src];action=Donate Ryo'>Donate Ryo</a>"
			if(Real_Owner.Find(Player.key)) Window += " <a href='?src=\ref[src];action=Change Leader;User=\ref[src]&&Village=\ref[src]'>[Leader.Rank]</a> <a href='?src=\ref[src];action=Disband;User=\ref[src]&&Village=\ref[src]'>Disband</a> <a href='?src=\ref[src];action=Logo'>Logo</a></a> <a href='?src=\ref[src];action=Special Village Command;User=\ref[src]&&Village=\ref[src]'>Special</a> "
			if(Player.Statistic == Leader) Window += " <a href='?src=\ref[src];action=Village Settings'>Settings</a> <a href='?src=\ref[src];action=Taxes'>Taxes</a> <a href='?src=\ref[src];action=Invite To Village'>Invite</a> <a href='?src=\ref[src];action=Kick From Village'>Kick</a> <a href='?src=\ref[src];action=Promote'>Promote</a> <a href='?src=\ref[src];action=Demote'>Demote</a>"
			if(Player.Statistic == Leader && Type == "Village") Window += " <a href='?src=\ref[src];action=Host Genin Exam'>Genin Exam</a>"
			if(Player.Statistic.Village == src && Player.Statistic != Leader) Window += " <a href='?src=\ref[src];action=Leave Village'>Leave</a>"
			Player << output(null, "Village.Village Browse")
			Player << output(Window, "Village.Village Browse")


mob/proc
	Village_Settings(var/S)
		if(!Statistic.Village || Statistic.Village.Leader != Statistic) return

		if(!S)
			var/Window = "<html><body><font color=#FFF7C4><style = \"text/css\">body { background-color:#232A3F} </style><b>"
			Window += "<font color=#5779D0><font size=3><u>* Settings *</u><br><br>"
			Window += "<font color=#6A87D1><font size=2>- Required Reputation: [Alliance_R.Required_Reputation] <a href='?src=\ref[src];action=Village Settings Reputation'>~Edit</a><br>"
			Window += "<font color=#6A87D1><font size=2>- Ryo To Pay: [Alliance_R.Required_Ryo] <a href='?src=\ref[src];action=Village Settings Ryo'>~Edit</a>"
			src << output(null, "Village.Notes Browse")
			src << output(Window, "Village.Notes Browse")

		else if(S == "Reputation")
			if(!Statistic.Village || Statistic.Village.Leader != Statistic) return
			if(Statistic.Village.R_Reputation_Delay) {Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.R_Reputation_Delay); return}
			var/R = input(src, "Set the required reputation to join the village", "Required Reputation") as num
			if(!R) return
			if(R > 150) {Announced("<font color=#609BF2><b><u>* Required Reputation can't go above 150!", 7); return}
			if(R < 5) {Announced("<font color=#609BF2><b><u>* Required Reputation can't go below 5!", 7); return}
			R = round(R, 0.1)
			if(alert(src, "Are you sure? You're setting the required reputation to [R]", "* Confirmation*", "No", "Yes") == "Yes")
				if(!Statistic.Village || Statistic.Village.Leader != Statistic) return
				if(Statistic.Village.R_Reputation_Delay) {Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.R_Reputation_Delay); return}
				Announced("<font color=#609BF2><b><u>* You've successfully set the required reputation to [R]!", 7)
				Statistic.Village.Required_Reputation = R
				Statistic.Village.Delay("Required Reputation", 300)
				Village_Settings()

		else if(S == "Ryo")
			if(!Statistic.Village || Statistic.Village.Leader != Statistic) return
			if(Statistic.Village.R_Ryo_Delay) {Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.R_Ryo_Delay); return}
			var/R = input(src, "Set the ryo to pay to join the village", "Ryo To Pay") as num
			if(!R) return
			if(R > 1000) {Announced("<font color=#609BF2><b><u>* Required Ryo can't go above 1000!", 7); return}
			if(R < 100) {Announced("<font color=#609BF2><b><u>* Required Ryo can't be below 100!", 7); return}
			R = round(R, 0.05)
			if(alert(src, "Are you sure? You're setting the required ryo to [R]", "* Confirmation*", "No", "Yes") == "Yes")
				if(!Statistic.Village || Statistic.Village.Leader != Statistic) return
				if(Statistic.Village.R_Ryo_Delay) {Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.R_Ryo_Delay); return}
				Announced("<font color=#609BF2><b><u>* You've successfully set the required ryo to [R]!", 7)
				Statistic.Village.Required_Ryo = R
				Statistic.Village.Delay("Required Ryo", 300)
				Village_Settings()


	Join_Village(var/V)
		if(Statistic.Village) return

		if(!V)
			var/Window = "<html><body><font color=#FFF7C4><style = \"text/css\">body { background-color:#232A3F} </style><b>"
			Window += "<font color=#5779D0><font size=3><u>* Join [Alliance_R.Type] [Alliance_R.Name] *</u><br><br>"
			Window += "<font color=#6A87D1><font size=2>- Required Reputation: [Alliance_R.Required_Reputation]<br>"
			Window += "<font color=#6A87D1><font size=2>- Ryo To Pay: [Alliance_R.Required_Ryo]<br><br>"
			Window += "<font color=#8A9ED0><font size=2><a href='?src=\ref[src];action=Join Village II'>Confirm</a>"
			src << output(null, "Village.Notes Browse")
			src << output(Window, "Village.Notes Browse")
		else
			if(Statistic.Ryo < Alliance_R.Required_Ryo)
				Announced("<font color=#609BF2><b><u>* You don't have enough ryo! Obtain [Alliance_R.Required_Ryo-Statistic.Ryo]", 5)
				return
			if(Statistic.Reputation < Alliance_R.Required_Reputation)
				Announced("<font color=#609BF2><b><u>* You don't have enough reputation! Obtain [Alliance_R.Required_Reputation-Statistic.Reputation]", 5)
				return
			Statistic.Ryo -= Alliance_R.Required_Ryo
			Statistic.Village = Alliance_R
			Statistic.Village.Ryo += Statistic.Village.Required_Ryo
			Announced("")
			Announcement_Time = -7
			Statistic.Rogue = 0
			Statistic.Village_KOs = 1
			Statistic.Village_KOds = 1
			Statistic.Village_Damage_Received = 1
			Statistic.Village_Damage_Done = 1
			if(Statistic.Village.Type == "Organization") Statistic.Rank_Update("Akatsuki")
			else Statistic.Rank_Update("Normal")
			Statistic.Village._Members.Add (src)
			Statistic.Village.Members.Add (Statistic)
			Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[key] joined [Statistic.Village.Type] [Statistic.Village.Name]!<br>"
			Statistic.Village.Organize()
			for(var/mob/M in Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [key] has joined [Statistic.Village.Type] [Statistic.Village.Name]!", 10)
			if(Statistic.Rank == "Academy Student") Invite_To_Exam(1)
			Update_Village_()

	Genin_Exam_Guide()
		if(Statistic.Village.Leader != Statistic) return
		var/Window = "<html><body><font color=#FFF7C4><style = \"text/css\">body { background-color:#232A3F} </style><b>"
		Window += "<font color=#5779D0><font size=3><u>* Host Genin Exam!</u><br><br>"
		Window += "<font color=#6A87D1><font size=2>* Costs 200 ryo.<br>"
		Window += "<font color=#6A87D1><font size=2>* Only usable once per hour.<br><br>"
		Window += "<font color=#7891D1><font size=2>- Academy Students are allowed to join for 30 minutes.<br>"
		Window += "<font color=#7891D1><font size=2>- The ninjas that decide to fight have to complete 4 random tasks while fighting {Jounin} Yondaime, and then they have to defeat him while their health is over 50%.<br><br>"
		Window += "<font color=#8A9ED0><font size=2>- If you invite a new person, he gets the invitation aswell.<br>"
		Window += "<font color=#8A9ED0><font size=2>- If someone relogs without trying the exam he'll be reinvited.<br><br><br>"
		Window += "<font color=#8A9ED0><font size=2><a href='?src=\ref[src];action=Host Genin Exam X'>Host Genin Exam</a>"
		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Pills_Guide()
		var/Window = "<html><body><font color=#FFF7C4><style = \"text/css\">body { background-color:#232A3F} </style><b>"
		Window += "<font color=#5779D0><font size=3><u>* To consume a pill press P!</u><br>"
		Window += "<font color=#6A87D1><font size=2>- Lv.1 = 0~25 Reputation.<br>"
		Window += "<font color=#6A87D1><font size=2>- Lv.2 = 25~50 Reputation.<br>"
		Window += "<font color=#6A87D1><font size=2>- Lv.3 = >50 Reputation.<br>"
		Window += "<font color=#7891D1><font size=2><u>- Formula to calculate reputation</u><br><i>((Damage Done /Damage Received * KOs & Kills /Times KO'd + Deaths) *5) /Villagers or Members.</i><br>"
		Window += "<font color=#8A9ED0><font size=2><u>* Once a player leaves or gets kicked, his stats get erased!</u><br><br>"
		Window += "<font color=#AAF7FE><font size=2><i>* The Affiliation with highest reputation gets 1 extra pill.</i><br>"
		Window += "<font color=#7CF3FF><font size=2>� Kage or Leaders - 3 pills.<br>"
		Window += "<font color=#7CF3FF><font size=2>� Special Rank - 2 pills and 50% chance to get 1 more.<br>"
		Window += "<font color=#7CF3FF><font size=2>� Anbu - 2 pills and 25% chance to get 1 more.<br>"
		Window += "<font color=#7CF3FF><font size=2>� Jounin - 2 pills.<br>"
		Window += "<font color=#7CF3FF><font size=2>� Chuunin - 1 pill.<br>"
		Window += "<font color=#7CF3FF><font size=2>� Genin - 50% chance to get 1 pill.<br><br>"
		Window += "<font color=#AAF7FE><font size=2><u>- You can only change the pill once a day, and you can't have the same pill for the next day.</u><br><br><br>"
		Window += "<font color=#AC0000><font size=3><u>* Blood Pill *</u><br>"
		Window += "<font color=#C20000><font size=2>Lv. 1 ~+25% HP Regeneration, lasts 15 seconds.<br>"
		Window += "<font color=#C20000><font size=2>Lv. 2 ~+35% HP Regeneration, lasts 20 seconds.<br>"
		Window += "<font color=#C20000><font size=2>Lv. 3 ~+45% HP Regeneration, lasts 25 seconds.<br><br>"
		Window += "<font color=#C18700><font size=3><u>* Energy Pill *</u><br>"
		Window += "<font color=#E6A100><font size=2>Lv. 1 ~+15% Movement Speed & +15 Stamina, lasts 10 seconds.<br>"
		Window += "<font color=#E6A100><font size=2>Lv. 2 ~+25% Movement Speed & +25 Stamina, lasts 15 seconds.<br>"
		Window += "<font color=#E6A100><font size=2>Lv. 3 ~+35% Movement Speed & +25 Stamina, lasts 20 seconds.<br><br>"
		Window += "<font color=#3493D3><font size=3><u>* Height Pill *</u><br>"
		Window += "<font color=#3CB1FF><font size=2>Lv. 1 ~+1 Extra Jump, lasts 30 seconds.<br>"
		Window += "<font color=#3CB1FF><font size=2>Lv. 2 ~+1 Extra Jump, lasts 40 seconds.<br>"
		Window += "<font color=#3CB1FF><font size=2>Lv. 3 ~+1 Extra Jump, lasts 50 seconds.<br><br>"
		Window += "<font color=#C2C2C2><font size=3><u>* Stealth Pill *</u><br>"
		Window += "<font color=#FFFFFF><font size=2>Lv. 1 ~Substitution lasts +0.5 second(s) & -15% delay, lasts 45 seconds.<br>"
		Window += "<font color=#FFFFFF><font size=2>Lv. 2 ~Substitution lasts +1.0 second(s) & -20% delay, lasts 60 seconds.<br>"
		Window += "<font color=#FFFFFF><font size=2>Lv. 3 ~Substitution lasts +1.5 second(s) & -25% delay, lasts 75 seconds.<br><br>"
		Window += "<font color=#9326CE><font size=3><u>* Immunity Pill *</u><br>"
		Window += "<font color=#B52AFF><font size=2>Lv. 1 ~Immune to Amaterasu & Immune to Poison, lasts 20 seconds.<br>"
		Window += "<font color=#B52AFF><font size=2>Lv. 2 ~Immune to Amaterasu & Immune to Poison, lasts 25 seconds.<br>"
		Window += "<font color=#B52AFF><font size=2>Lv. 3 ~Immune to Amaterasu & Immune to Poison, lasts 30 seconds.<br><br>"
		Window += "<font color=#5FDC35><font size=3><u>* Delay Pill *</u><br>"
		Window += "<font color=#6AF53B><font size=2>Lv. 1 ~-25% Cooldown on Jutsus, lasts 20 seconds.<br>"
		Window += "<font color=#6AF53B><font size=2>Lv. 2 ~-25% Cooldown on Jutsus, lasts 40 seconds.<br>"
		Window += "<font color=#6AF53B><font size=2>Lv. 3 ~-25% Cooldown on Jutsus, lasts 60 seconds.<br><br>"
		Window += "<font color=#DAD600><font size=3><u>* Golden Pill *</u><br>"
		Window += "<font color=#EEEA00><font size=2>Lv. 1 ~+50% Ryo Rewards, lasts forever.<br>"
		Window += "<font color=#EEEA00><font size=2>Lv. 2 ~+100% Ryo Rewards, lasts forever.<br>"
		Window += "<font color=#EEEA00><font size=2>Lv. 3 ~+150% Ryo Rewards, lasts forever.<br><br>"

		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Invite_To_Exam(var/H)
		if(H)
			if(client)
				_Genin_Exam_On_ = 1
				winset(src, "default.Genin_1", "text='* Join Genin Exam? *'")
				winset(src, "default.Genin_1", "is-visible=true")
				winset(src, "default.Genin_2", "is-visible=true")
				winset(src, "default.Accept_Exam", "is-visible=true")
				winset(src, "default.Reject_Exam", "is-visible=true")
		else
			_Genin_Exam_On_ = 0
			if(client)
				winset(src, "default.Genin_1", "is-visible=false")
				winset(src, "default.Genin_2", "is-visible=false")
				winset(src, "default.Accept_Exam", "is-visible=false")
				winset(src, "default.Reject_Exam", "is-visible=false")


	Go_Genin_Exam()
		icon = 'Graphics/Characters/Yondaime.dmi'
		Statistic.Village.Genins.Add(src)
		Village = "Leaf"
		if(!Moving) Movement()
		var/Avatar = 'Graphics/Faces/LilKakashiFaceAlive.dmi'
		winset(src, "default.Avatar","image=\ref[Avatar]")
		icon = 'Graphics/Characters/LilKakashi.dmi'
		name = "{PS} Kakashi"
		winset(src, "default.Avatar_Name","text-color=[Text_Color]")
		winset(src, "default.Avatar_Name","text='[name]'")
		client.view = "32x15"
		Avatar = icon
		Check_Jutsu()
		CanChoose = 0
		speed_multiplier = 1.60
		MaxHP = 120
		HP = MaxHP
		MaxCha = 125
		Cha = MaxCha
		MaxEnergy = 150
		Energy = MaxEnergy
		Str = 12.5
		Def = 7
		freeze = 0
		new/Exam (src)

	Host_Genin_Exam()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Exam_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Exam_Delay)
			return
		if(alert(src, "Are you sure? It costs 200 ryo to host a Genin Exam!", "* Confirmation*", "No", "Yes") == "Yes")
			if(Statistic.Village.Exam_Delay)
				Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Exam_Delay)
				return
			if(Statistic.Village.Ryo < 200)
				Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Exam_Delay)
				return
			if(Statistic.Village.Ryo < 200) {Announced("<font color=#609BF2><b><u>* [Statistic.Village.Type] [Statistic.Village.Name] needs [200-Statistic.Village.Ryo] Ryo!", 5); return}
			Statistic.Village.Ryo -= 200
			Statistic.Village.Delay("Exam", 3600)
			Statistic.Village.Start_Genin()
			Alliance_R.Update(src)
			for(var/mob/M in Statistic.Village._Members)
				M.Announced("<font color=#609BF2><b><u>* [Statistic.Rank] [key] is hosting a Genin Exam!", 15)
				if(M.Statistic.Rank == "Academy Student") M.Invite_To_Exam(1)

	Select_Pill()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Today_Pill)
			src<<"<b><font color=red><u>You have already selected a pill today!</u>"
			return
		var/Type = input(src, "What pill would you like to select?","Select Pill") as null | anything in Statistic.Village.Pills_In_List
		if(!Type) return
		else if(alert(src, "Are you sure? You can only do this once per day!", "Selecting [Type] Pill", "No", "Yes") == "Yes")
			if(Statistic.Village.Today_Pill)
				src<<"<b><font color=red><u>You have already selected a pill today!</u>"
				return
			Statistic.Village.Current_Pill = Type
			Statistic.Village.Today_Pill = 1
			for(var/mob/M in Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [Type] Pill has been selected as our daily pill!", 15)

	Promote()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Promote_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Promote_Delay)
			return
		Statistic.Village.Update(src)
		var/Window = "<html><body><font color=#3774D1><style = \"text/css\">body { background-color:#232A3F} </style><b><font size=4><u>* Promote Ninja *</u><font size=2><br><br>"
		for(var/Statistic/S in Statistic.Village.Members)
			var/Color
			if(S == Statistic || S.Rank == "Academy Student" || S.Rank == "Genin") continue
			if(S.Rank == "Chuunin") Color = "#3B7ED4"
			else if(S.Rank == "Jounin") Color = "#4989DD"
			else if(S.Rank == "ANBU" || S.Rank == "Member") Color = "#5591DF"
			else Color = "#639AE2"
			Window += "<font color=[Color]>- [S.Rank], <a href='?src=\ref[S];action=Promote User;User=\ref[S]'>[S.Ninja]</a><br>"
		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Demote()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Promote_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Promote_Delay)
			return
		Statistic.Village.Update(src)
		var/Window = "<html><body><font color=#3774D1><style = \"text/css\">body { background-color:#232A3F} </style><b><font size=4><u>* Demote Ninja *</u><font size=2><br><br>"
		for(var/Statistic/S in Statistic.Village.Members)
			var/Color
			if(S == Statistic || S.Rank == "Chuunin" || S.Rank == "Academy Student" || S.Rank == "Genin") continue
			if(S.Rank == "Jounin") Color = "#4989DD"
			else if(S.Rank == "ANBU" || S.Rank == "Member") Color = "#5591DF"
			else Color = "#639AE2"
			Window += "<font color=[Color]>- [S.Rank], <a href='?src=\ref[S];action=Demote User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Ninja]</a><br>"
		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Promote_Ninja(Statistic/Player, Rank_, Prize_)
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Promote_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Promote_Delay)
			return
		if(Statistic.Village.Ryo < text2num(Prize_))
			Announced("<font color=#609BF2><b><u>* [Statistic.Village.Type] [Statistic.Village.Name] needs [text2num(Prize_)-Statistic.Village.Ryo] Ryo!", 5)
			return
		for(var/mob/M in Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [Player.Ninja] has been promoted to [Rank_]!", 7)
		Player.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * [Player.Ninja] has been promoted to [Rank_]! *"
		Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[Player.Ninja] was promoted to [Rank_]!<br>"
		Statistic.Village.Delay("Promote", 90)
		Player.Rank = Rank_
		Statistic.Village.Organize()
		Statistic.Village.Update(src)
		Statistic.Village.Ryo -= text2num(Prize_)
		Statistic.Village.Update(src)
		winset(src, "Village.Village Notes", "text='- Members -'")
		Current_Village()

	Demote_Ninja(Statistic/Player, Rank_, Prize_)
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Promote_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Promote_Delay)
			return
		if(Statistic.Village.Ryo < text2num(Prize_))
			Announced("<font color=#609BF2><b><u>* [Statistic.Village.Type] [Statistic.Village.Name] needs [text2num(Prize_)-Statistic.Village.Ryo] Ryo!", 5)
			return
		for(var/mob/M in Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [Player.Ninja] has been demoted to [Rank_]!", 7)
		Player.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * [Player.Ninja] has been demoted to [Rank_]! *"
		Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[Player.Ninja] was demoted to [Rank_]!<br>"
		Statistic.Village.Delay("Promote", 90)
		Player.Rank = Rank_
		Statistic.Village.Organize()
		Statistic.Village.Update(src)
		Statistic.Village.Ryo -= text2num(Prize_)
		Statistic.Village.Update(src)
		winset(src, "Village.Village Notes", "text='- Members -'")
		Current_Village()

	Taxes()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Taxes_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Taxes_Delay)
			return
		var/Previous_Taxes = Statistic.Village.Tax
		var/Tax = input(src, "What taxes do you want to set to your village?", "Taxes") as num
		Tax = round(Tax, 1)
		if(Tax == Previous_Taxes) Announced("<font color=#609BF2><b><u>* These are the previous taxes!", 5)
		else if(Tax > 15) Announced("<font color=#609BF2><b><u>* Taxes Limit is 15%!", 5)
		else if(Tax < 1 && key != "Eternal_Memories") Announced("<font color=#609BF2><b><u>* Taxes Minium is 1%!", 5)
		else if(alert(src, "Are you sure?", "Setting Taxes To [Tax]%", "No", "Yes") == "Yes")
			if(Statistic.Village.Taxes_Delay) Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Taxes_Delay)
			else
				if(Tax > Previous_Taxes) Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>Taxes were increased from [Previous_Taxes]% to [Tax]%!<br>"
				if(Tax < Previous_Taxes) Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>Taxes were decreased from [Previous_Taxes]% to [Tax]%!<br>"
				Statistic.Village.Delay("Taxes", 300)
				Statistic.Village.Tax = Tax
				Statistic.Village.Update(src)
				for(var/mob/M in Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* Taxes have been set to [Tax]%!", 7)


	Kick_From_Village()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Ryo < 300)
			Announced("<font color=#609BF2><b><u>* [Statistic.Village.Type] [Statistic.Village.Name] needs [300-Statistic.Village.Ryo] Ryo!", 5)
			return
		Statistic.Village.Update(src)
		var/Window = "<html><body><font color=#3774D1><style = \"text/css\">body { background-color:#232A3F} </style><b><font size=4><u>* Kick Ninja *</u><font size=2><br><i>* [Statistic.Village.Type] [Statistic.Village.Name] will lose 300 Ryo if a ninja gets kicked.</i><br><br>"
		for(var/Statistic/S in Statistic.Village.Members)
			var/Color
			if(S == Statistic) continue
			else if(S.Rank == "Academy Student") Color = "#2467C0"
			else if(S.Rank == "Genin") Color = "#3073CB"
			if(S.Rank == "Chuunin") Color = "#3B7ED4"
			else if(S.Rank == "Jounin") Color = "#4989DD"
			else if(S.Rank == "ANBU" || S.Rank == "Member") Color = "#5591DF"
			else Color = "#639AE2"
			Window += "<font color=[Color]>- [S.Rank], <a href='?src=\ref[S];action=Kick From Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Ninja]</a><br>"
		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Invite_Village()
		if(Statistic.Village.Leader != Statistic) return
		if(Statistic.Village.Invite_Delay)
			Announced("<font color=#609BF2><b><u>* Please, wait...", Statistic.Village.Invite_Delay)
			return
		if(Statistic.Village.Ryo < 150)
			Announced("<font color=#609BF2><b><u>* [Statistic.Village.Type] [Statistic.Village.Name] needs [150-Statistic.Village.Ryo] Ryo!", 5)
			return
		Statistic.Village.Update(src)
		var/Window = "<html><body><font color=#3774D1><style = \"text/css\">body { background-color:#232A3F} </style><b><font size=4><u>* Invite Ninja *</u><font size=2><br><i>* [Statistic.Village.Type] [Statistic.Village.Name] will lose 150 Ryo if a ninja joins.</i><br><br>"
		var/Color
		for(var/mob/S in world) if(S.client && !S.Statistic.Village && S.Statistic.Rank == "S Rank Missing-Nin") {Color = "#5591DF"; Window += "<font color=[Color]>- [S.Statistic.Rank], <a href='?src=\ref[S];action=Invite To Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Statistic.Ninja]</a><br>"}
		for(var/mob/S in world) if(S.client && !S.Statistic.Village && S.Statistic.Rank == "A Rank Missing-Nin") {Color = "#4989DD"; Window += "<font color=[Color]>- [S.Statistic.Rank], <a href='?src=\ref[S];action=Invite To Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Statistic.Ninja]</a><br>"}
		for(var/mob/S in world) if(S.client && !S.Statistic.Village && S.Statistic.Rank == "B Rank Missing-Nin") {Color = "#3073CB"; Window += "<font color=[Color]>- [S.Statistic.Rank], <a href='?src=\ref[S];action=Invite To Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Statistic.Ninja]</a><br>"}
		for(var/mob/S in world) if(S.client && !S.Statistic.Village && S.Statistic.Rank == "C Rank Missing-Nin") {Color = "#3B7ED4"; Window += "<font color=[Color]>- [S.Statistic.Rank], <a href='?src=\ref[S];action=Invite To Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Statistic.Ninja]</a><br>"}
		for(var/mob/S in world) if(S.client && !S.Statistic.Village && S.Statistic.Rank == "D Rank Missing-Nin") {Color = "#2467C0"; Window += "<font color=[Color]>- [S.Statistic.Rank], <a href='?src=\ref[S];action=Invite To Village User;User=\ref[S]&&Village=\ref[Statistic.Village]'>[S.Statistic.Ninja]</a><br>"}
		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

	Invite_Village_Player(mob/M, Alliance/Village_)
		if(Village_.Leader != Statistic) return
		M.Announced("<font color=#609BF2><b><u>* You've been invited to [Village_.Type] [Village_.Name]!</u> <a href='?src=\ref[M];action=Accept Village Invitation;Village=\ref[Village_]'>Accept</a> or <a href='?src=\ref[M];action=Reject Village Invitation;Village=\ref[Village_]'>Reject</a>", 15)

	Edit_Logo()
		var/F = input(src, "Please, select the new logo.", "Logo") as null | icon
		var/icon/I = new(F)
		I.Scale(100, 100)
		Alliance_R.Logo = fcopy_rsc(I)
		Alliance_R.Update(src)

	Donate_Ryo()
		if(!Statistic.Village) return
		var/Donation = input(src, "How much ryo would you like to donate?", "Donate Ryo") as num
		Donation = round(Donation, 0.05)
		if(Donation <= 0) return
		if(Statistic.Ryo < Donation)
			src<<"<b><font color=#40D3E9><i>You don't have enough ryo!</b></i></font>"
			return
		if(alert(src, "Are you sure?", "Donate [Donation] Ryo", "No", "Yes") == "Yes")
			if(Statistic.Ryo < Donation)
				src<<"<b><font color=#40D3E9><i>You don't have enough ryo!</b></i></font>"
				return
			Announced("<font color=#609BF2><b><u>* You've successfully donated [Donation] Ryo!", 7)
			Statistic.Ryo -= Donation
			Statistic.Village.Ryo += Donation
			Statistic.Village.Update(src)

	Current_Village()
		var/_Page = winget(src, "Village.Village Notes", "text")
		Alliance_R.Update(src)
		var/Window = "<html><body><font color=#FFF7C4><style = \"text/css\">body { background-color:#232A3F} </style><b>"
		if(_Page == "- Storyline -") Window += "<font size=2>[Alliance_R.Storyline]"
		else if(_Page == "- Members -")
			var/Active
			var/UnActive
			for(var/Statistic/S in Alliance_R.Members)
				var/Color
				if(S.Rank == "Academy Student") Color = "#2467C0"
				else if(S.Rank == "Genin") Color = "#3073CB"
				else if(S.Rank == "Chuunin") Color = "#3B7ED4"
				else if(S.Rank == "Jounin") Color = "#4989DD"
				else if(S.Rank == "ANBU" || S.Rank == "Member") Color = "#5591DF"
				else if(S != S.Village.Leader) Color = "#639AE2"
				else Color = "#70A2E4"
				if(S.Last_Time_Seen == "Now") Active += "<font color=[Color]>{[S.Reputation]}- [S.Rank], [S.Ninja]<br>"
				else UnActive += "<font color=[Color]>{[S.Reputation]}- [S.Rank], [S.Ninja]<br>"
			if(Active) Window += "<font color=#5089DF><font size=4><u>* Active *</u><font size=2><br><br>[Active]<br>"
			if(UnActive) Window += "<font color=#4C80D0><font size=4><u>* UnActive *</u><font size=2><br><br>[UnActive]"
		else if(_Page == "- Statistics -")
			var/Population
			var/Reputation
			for(var/Statistic/S in Alliance_R.Members) {Population ++; Reputation += S.Reputation}
			Window += "<font size=3><font color=#4B7FCC><u>* Population: <font color=#5B88CB>[Population]</u><font size=2><br><br>"
			if(Alliance_R.Current_Pill) Window += "<font color=#4367C2>- Currently Using: <font color=#5472C1>[Alliance_R.Current_Pill] Pill<br>"
			else Window += "<font color=#4367C2>- Currently Using: <font color=#5472C1>None<br>"
			Window += "<font color=#4367C2>- Reputation: <font color=#5472C1>[round(Reputation/Population, 0.1)]<br>"
			if(Alliance_R.Leader == Statistic) Window += "<br><font color=#4367C2><font size=3><a href='?src=\ref[src];action=Select Pill'>Select Pill</a>"
			Window += "<br><font color=#4367C2><font size=3><a href='?src=\ref[src];action=Pills Guide'>Pills Guide</a>"

		src << output(null, "Village.Notes Browse")
		src << output(Window, "Village.Notes Browse")

Statistic/proc
	Calculate_Reputation(var/T)
		var/To_Return
		if(T == "Village") To_Return = ((Village_Damage_Done/Village_Damage_Received) * (Village_KOs/Village_KOds)) * 5
		if(T == "User") To_Return = ((Damage_Done/Damage_Received) * ((KOs+Kills) /KOds)) * 5
		if(To_Return >= 40) To_Return = 40
		return round(To_Return, 0.1)

mob/proc/Update_Affiliation()
	if(Statistic.Village)
		winset(src, "Search.button1", "is-visible=true")
		winset(src, "Search.label28", "is-visible=true")
	else
		winset(src, "Search.button1", "is-visible=false")
		winset(src, "Search.label28", "is-visible=false")

mob/verb

	Accept_Genin_Exam()
		set hidden = 1
		if(!_Genin_Exam_On_) return
		if(name != key && !dead) {src<<"<b><font color=red><u>To join the Genin Exam you must be dead!</u>"; return}
		if(dead) Respawn()
		world<<"<font color=#6AFB92><b><u>* [key] has joined the Genin Exam!</u>"
		Invite_To_Exam(0)
		Go_Genin_Exam()

	Reject_Genin_Exam()
		set hidden = 1
		if(!_Genin_Exam_On_) return
		world<<"<font color=#6AFB92><b><u>* [key] has decided not to join the Genin Exam!</u>"
		Invite_To_Exam(0)

	My_Statistics()
		set hidden = 1
		Statistics(key)
		Search()

	Affiliation()
		set hidden = 1
		if(!Statistic.Village) return
		Alliance_R = Statistic.Village
		Alliance_R.Update(src)
		Alliance_R.Show(src)
		Current_Village()

	Another()
		set hidden = 1
		Search()

	Check()
		set hidden = 1
		spawn()
			var/_Page = winget(src, "Search.Statistics", "text")
			if(_Page == "Statistics")
				var/Key = winget(src, "Search.Myself", "text")
				var/S = Statistics(Key)
				if(S == 7) Search()
			if(_Page == "Organizations" || _Page == "Villages")
				if(Alliance_R)
					Alliance_R.Update(src)
					Alliance_R.Show(src)
					Current_Village()

	Search_Name(T as text)
		set hidden = 1
		if(!T) return
		winset(src, "Search.Background 5", "is-visible=true")
		winset(src, "Search.Another", "is-visible=true")
		winset(src, "Search.Check", "is-visible=true")
		winset(src, "Search.Background 4", "is-visible=true")
		winset(src, "Search.Statistics Input", "is-visible=false")
		winset(src, "Search.Myself", "text='[T]'")
		winset(src, "Search.Myself", "is-visible=true")

	Next_Button_II()
		set hidden = 1
		Update_Affiliation()
		var/_Page = winget(src, "Search.Statistics", "text")

		if(_Page == "Villages")
			for(var/Alliance/V in Alliances)
				if(V.Type == "Organization") continue
				if(!Alliance_R)
					Alliance_R = V
					winset(src, "Search.Myself", "text='[V.Name]'")
					return
				if(V == Alliance_R) Alliance_R = null
			if(!Alliance_R) for(var/Alliance/V in Alliances) if(V.Type == "Village" && !Alliance_R) Alliance_R = V
			if(Alliance_R) winset(src, "Search.Myself", "text='[Alliance_R.Name]'")

		else if(_Page == "Organizations")
			for(var/Alliance/V in Alliances)
				if(V.Type == "Village") continue
				if(!Alliance_R)
					Alliance_R = V
					winset(src, "Search.Myself", "text='[V.Name]'")
					return
				if(V == Alliance_R) Alliance_R = null
			if(!Alliance_R) for(var/Alliance/V in Alliances) if(V.Type == "Organization" && !Alliance_R) Alliance_R = V
			if(Alliance_R) winset(src, "Search.Myself", "text='[Alliance_R.Name]'")

	Previous_Button_II()
		set hidden = 1
		Update_Affiliation()
		var/_Page = winget(src, "Search.Statistics", "text")
		if(_Page == "Villages")

			var/Alliance/P_Alliance

			for(var/Alliance/V in Alliances)
				if(V.Type == "Organization") continue
				if(V == Alliance_R)
					if(P_Alliance)
						Alliance_R = P_Alliance
						winset(src, "Search.Myself", "text='[P_Alliance.Name]'")
					else
						for(var/Alliance/Last in Alliances) if(Last.Type == "Village") P_Alliance = Last
						Alliance_R = P_Alliance
						winset(src, "Search.Myself", "text='[P_Alliance.Name]'")
					return

				else P_Alliance = V

		else if(_Page == "Organizations")

			var/Alliance/P_Alliance

			for(var/Alliance/V in Alliances)
				if(V.Type == "Village") continue
				if(V == Alliance_R)
					if(P_Alliance)
						Alliance_R = P_Alliance
						winset(src, "Search.Myself", "text='[P_Alliance.Name]'")
					else
						for(var/Alliance/Last in Alliances) if(Last.Type == "Organization") P_Alliance = Last
						Alliance_R = P_Alliance
						winset(src, "Search.Myself", "text='[P_Alliance.Name]'")
					return

				else P_Alliance = V

	Next_Button_I()
		set hidden = 1
		Update_Affiliation()
		winset(src, "Search.Check", "is-visible=true")
		winset(src, "Search.Background 5", "is-visible=false")
		winset(src, "Search.Another", "is-visible=false")
		winset(src, "Search.Background 4", "is-visible=true")
		winset(src, "Search.Statistics Input", "is-visible=false")
		winset(src, "Search.Left Button II", "is-visible=true")
		winset(src, "Search.Right Button II", "is-visible=true")
		winset(src, "Search.Myself", "is-visible=true")
		var/_Page = winget(src, "Search.Statistics", "text")
		if(_Page == "Statistics")
			winset(src, "Search.Statistics", "text='Villages'")
			Alliance_R = null
			for(var/Alliance/V in Alliances)
				if(V.Type == "Village" && !Alliance_R)
					Alliance_R = V
					winset(src, "Search.Myself", "text='[Alliance_R.Name]'")

		else if(_Page == "Villages")
			winset(src, "Search.Statistics", "text='Organizations'")
			Alliance_R = null
			for(var/Alliance/V in Alliances)
				if(V.Type == "Organization" && !Alliance_R)
					Alliance_R = V
					winset(src, "Search.Myself", "text='[Alliance_R.Name]'")

		else if(_Page == "Organizations")
			winset(src, "Search.Statistics", "text='Statistics'")
			winset(src, "Search.Statistics Input", "is-visible=true")
			winset(src, "Search.Left Button II", "is-visible=false")
			winset(src, "Search.Right Button II", "is-visible=false")
			winset(src, "Search.Myself", "is-visible=false")
			winset(src, "Search.Check", "is-visible=false")
			winset(src, "Search.Background 4", "is-visible=false")

	Previous_Button_I()
		set hidden = 1
		Update_Affiliation()
		winset(src, "Search.Background 5", "is-visible=false")
		winset(src, "Search.Another", "is-visible=false")
		winset(src, "Search.Check", "is-visible=true")
		winset(src, "Search.Background 4", "is-visible=true")
		winset(src, "Search.Statistics Input", "is-visible=false")
		winset(src, "Search.Left Button II", "is-visible=true")
		winset(src, "Search.Right Button II", "is-visible=true")
		winset(src, "Search.Myself", "is-visible=true")
		var/_Page = winget(src, "Search.Statistics", "text")
		if(_Page == "Statistics")
			winset(src, "Search.Statistics", "text='Organizations'")
			for(var/Alliance/V in Alliances)
				if(V.Type == "Organization")
					Alliance_R = V
					winset(src, "Search.Myself", "text='[Alliance_R.Name]'")
					return

		else if(_Page == "Villages")
			winset(src, "Search.Statistics", "text='Statistics'")
			winset(src, "Search.Statistics Input", "is-visible=true")
			winset(src, "Search.Left Button II", "is-visible=false")
			winset(src, "Search.Right Button II", "is-visible=false")
			winset(src, "Search.Check", "is-visible=false")
			winset(src, "Search.Background 4", "is-visible=false")
			winset(src, "Search.Myself", "is-visible=false")

		else if(_Page == "Organizations")
			winset(src, "Search.Statistics", "text='Villages'")
			for(var/Alliance/V in Alliances)
				if(V.Type == "Village")
					Alliance_R = V
					winset(src, "Search.Myself", "text='[Alliance_R.Name]'")
					return

	Previous_Default()
		set hidden = 1
		Update_Affiliation()
		var/_Page = winget(src, "default.Default Button", "text")
		if(_Page == "Statistics") winset(src, "Village.Village Notes", "text='Statistics'")
		else if(_Page == "Villages") winset(src, "Village.Village Notes", "text='Villages'")
		else if(_Page == "Organizations") winset(src, "Village.Village Notes", "text='Organizations'")
		winset(src, "default.Default Button","command=[winget(src, "default.Default Button", "text")]")

	Next_Village()
		set hidden = 1
		Update_Affiliation()
		var/_Page = winget(src, "Village.Village Notes", "text")
		if(_Page == "- Storyline -") winset(src, "Village.Village Notes", "text='- Members -'")
		else if(_Page == "- Members -") winset(src, "Village.Village Notes", "text='- Statistics -'")
		else if(_Page == "- Statistics -") winset(src, "Village.Village Notes", "text='- Storyline -'")
		Current_Village()

	Previous_Village()
		set hidden = 1
		Update_Affiliation()
		var/_Page = winget(src, "Village.Village Notes", "text")
		if(_Page == "- Storyline -") winset(src, "Village.Village Notes", "text='- Statistics -'")
		else if(_Page == "- Members -") winset(src, "Village.Village Notes", "text='- Storyline -'")
		else if(_Page == "- Statistics -") winset(src, "Village.Village Notes", "text='- Members -'")
		Current_Village()

mob/Eternal_Memories/verb
	Create_Alliance()
		var/Name = input("Please, type below the Alliance's name.", "Create Alliance") as text
		if(!Name) return
		var/Type = input(src, "What kind of Alliance?","Create Alliance") in list("Village", "Organization")
		if(!Type) return
		var/list/Players = list()
		for(var/mob/M) if(M.client) Players.Add(M)
		var/mob/Leader = input("Please, select the Alliance's Leader.", "Create Alliance") as null | anything in Players
		if(!Leader) return
		var/Rank = input("Please, type below [Leader.key]'s New Rank.", "Create Alliance") as text
		if(!Rank || !Leader) return
		Leader.Statistic.Rank = Rank
		Leader.Statistic.Village_KOs = 1
		Leader.Statistic.Village_KOds = 1
		Leader.Statistic.Village_Damage_Done = 1
		Leader.Statistic.Village_Damage_Received = 1
		new/Alliance (Name, Type, Leader, "[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")]")

mob/verb/Search()
	Update_Affiliation()
	Center("Search", 2)
	winset(src, "Search.Statistics", "text='Statistics'")
	winset(src, "Search.Background 5", "is-visible=false")
	winset(src, "Search.Another", "is-visible=false")
	winset(src, "Search.Statistics Input", "is-visible=true")
	winset(src, "Search.Check", "is-visible=false")
	winset(src, "Search.Background 4", "is-visible=false")
	winset(src, "Search.Left Button II", "is-visible=false")
	winset(src, "Search.Right Button II", "is-visible=false")
	winset(src, "Search.Myself", "is-visible=false")
	winshow(src, "Search", 1)