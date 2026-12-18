mob/var/Achievements = 0
mob/var/New_ = 1
mob/var/Doujutsu_Usages_Required = 30
mob/var/Medical_Usages_Required = 100
mob/var/Evasion_Usages_Required = 125
mob/var/Survival_Usages_Required = 10
mob/var/Murderer_Usages_Required = 25
mob/var/Precise_Aim_Usages_Required = 125
mob/var/Doujutsu_Mastery = 0
mob/var/Doujutsu_Usages = 0
mob/var/Medical_Mastery = 0
mob/var/Medical_Usages = 0
mob/var/Evasion_Mastery = 0
mob/var/Evasion_Usages = 0
mob/var/Survival_Mastery = 0
mob/var/Survival_Usages = 0
mob/var/Murderer_Mastery = 0
mob/var/Murderer_Usages = 0
mob/var/Precise_Aim_Mastery = 0
mob/var/Precise_Aim_Usages = 0
mob/var/list/Mastery = list()

mob/proc/Award(var/Award)
	spawn()
		if(!findtext(src.key, "Guest-"))
			if(client)
				if(world.GetMedal(Award, src) == 0)
					var/Reward = 0
					if(findtext(Award, "Mastery III"))
						Ryo_Reward(30)
						Reward = 1
					if(!Reward && findtext(Award, "Mastery II"))
						Ryo_Reward(10)
						Reward = 1
					if(!Reward && findtext(Award, "Mastery I"))
						Ryo_Reward(5)
						Reward = 1

					src<<"<b><font color=#40D3E9><u>{[key]} - [name] has unlocked [Award] Medal!</u></font></b>"
					for(var/mob/M)
						if(M != src && !M.Achievements) M<<"<b><font color=#40D3E9><u>{[key]} - [name] has unlocked [Award] Medal!</u></b></font>"
					world.SetMedal(Award, src)

mob/proc
	Ryo_Reward(var/N, var/C)
		if(!client) return

		if(C)
			if(Statistic.Village)
				if(Statistic.Rank == "Genin") N *= (1.25*Ryo_Boost)
				else if(Statistic.Rank == "Chuunin") N *= (2*Ryo_Boost)
				else if(Statistic.Rank == "Jounin") N *= (2.25*Ryo_Boost)
				else if(Statistic.Rank != "Academy Student") N *= (2.5*Ryo_Boost)
				else if(Statistic.Village.Leader == Statistic) N *= (3*Ryo_Boost)
			else
				if(Statistic.Rank == "B Rank Criminal") N *= (1.15*Ryo_Boost)
				if(Statistic.Rank == "A Rank Criminal") N *= (1.30*Ryo_Boost)
				if(Statistic.Rank == "S Rank Criminal") N *= (1.50*Ryo_Boost)

		Statistic.Ryo += round(N, 0.05)
		src<<"<b><font color=#40D3E9><i>You've been rewarded with [round(N, 0.05)] Ryo!</b></i></font>"
		src.Update_Scores()

	Check_Ryo()
		spawn()
			if(!findtext(src.key, "Guest-"))
				var/Scores = world.GetScores(key)
				if(Scores)
					var/list/params = params2list(Scores)
					if(params["Ryo"]) Statistic.Ryo = text2num(params["Ryo"])
					if(params["Rounds Played"]) Statistic.Rounds_Played = text2num(params["Rounds Played"])
					if(params["Ninjas Killed"]) Statistic.Kills = text2num(params["Ninjas Killed"])
					if(params["Ninjas Ko'd"]) Statistic.KOs = text2num(params["Ninjas Ko'd"])
					if(params["Times Ko'd"]) Statistic.KOds = text2num(params["Times Ko'd"])
	Check_Special_Medals(var/To_Be_Checked)
		spawn()
			if(!findtext(src.key, "Guest-"))

				if(To_Be_Checked == "Assist") if(prob(1.5)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Doujutsu") if(prob(0.50)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Medical") if(prob(1.50)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Evasion") if(prob(0.75)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Murderer") if(prob(10)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Survival") if(prob(4)) Ryo_Reward(3, 1)
				else if(To_Be_Checked == "Precise Aim") if(prob(0.75)) Ryo_Reward(3, 1)

				else if(To_Be_Checked == "Characters")
					var/list/Characters_Shown = list()
					for(var/Character in Statistic.Characters_Used)
						if(!Characters_Shown.Find(Character))
							Characters_Shown.Add(Character)
							var/S = 0
							for(var/C in Statistic.Characters_Used)
								if(C == Character) S++
							if(S >= 10 && S < 30) src.Award("Character Mastery I")
							if(S >= 30 && S < 75) src.Award("Character Mastery II")
							if(S >= 75 && S < 150) src.Award("Character Mastery III")

	Update_Scores()
		if(!client) return
		if(Statistic && Statistic.Obtained_Ryo)
			if(findtext(key, "Guest-")) return
			spawn()
				var/params = list("Ryo" = Statistic.Ryo, "Rounds Played" = Statistic.Rounds_Played, "Ninjas Killed" = Statistic.Kills, "Ninjas Ko'd" = Statistic.KOs, "Times Ko'd" = Statistic.KOds, "Times Assisted" = Statistic.Assists)
				world.SetScores(key, list2params(params))

	Get_Scores()
		if(findtext(key, "Guest-")) return
		spawn()
			var/Check[] = params2list(world.GetScores(key, ""))
			Statistic.Ryo = text2num(Check["Ryo"])
			Statistic.Rounds_Played = text2num(Check["Rounds Played"])
			Statistic.Kills = text2num(Check["Ninjas Killed"])
			Statistic.KOs = text2num(Check["Ninjas Ko'd"])
			Statistic.KOds = text2num(Check["Times Ko'd"])

var
	Ryo_Wasted_On_Tourney
	Ryo_Gained_On_Tourney
	Ryo_Wasted_On_Customs

mob/var
	Ryo_Gained_On_Tourney_
	Ryo_Wasted_On_Tourney_