mob/var/Thanked_Times = 0
mob/var/Thanked = 0
mob/var/Defense = 0
mob/var/Guess_Whats = 0

client/Topic(href,href_list[])
	switch(href_list["action"])
		if("Donate Ryo") mob.Donate_Ryo()
		if("Join Village I") mob.Join_Village()
		if("Join Village II") mob.Join_Village(1)
		if("Village Settings") mob.Village_Settings()
		if("Village Settings Reputation") mob.Village_Settings("Reputation")
		if("Village Settings Ryo") mob.Village_Settings("Ryo")
		if("Logo") mob.Edit_Logo()
		if("Taxes") mob.Taxes()
		if("Host Genin Exam X") mob.Host_Genin_Exam()
		if("Host Genin Exam") mob.Genin_Exam_Guide()
		if("Invite To Village") mob.Invite_Village()
		if("Kick From Village") mob.Kick_From_Village()
		if("Promote") mob.Promote()
		if("Demote") mob.Demote()
		if("Select Pill") mob.Select_Pill()
		if("Pills Guide") mob.Pills_Guide()
		if("Buy Lucky Number") Lucky_Number.Check(mob, 1)
		if("Black Market") Colosseum_D.Black_Market(mob)
		if("Colosseum Shop") Colosseum_D.Shop(mob)
		if("Colosseum Statistics") Colosseum_D.Statistics(mob)
		if("Auction") Colosseum_D.Auction(mob)
		if("Reputation Auction") Colosseum_D.Auction(mob)
		if("No Buy Lucky Number") Lucky_Number.Check(mob)
		if("Check Who Plays") Lucky_Number.Who_Plays(mob)
		if("Previous Winners") Lucky_Number.Previous_Winners(mob)
		if("Kick From Village User No")
			mob.Announced("")
			mob.Announcement_Time = -7
		if("Buy Cloak")
			var/C = input(mob, "How many cloaks would you like to buy?", "Buy Cloak") as num
			if(!C || C <= 0) return
			C = round(C, 1)
			if(alert(mob, "Are you sure?\n\nBuying [C] cloaks for [C*25] ryo", "Buy Cloak", "Yes", "No") == "Yes") if(alert(src, "Really?\n\nBuying [C] cloaks for [C*25] ryo", "Buy Cloak", "No", "Yes") == "Yes")
				if(mob.Statistic.Ryo < C*25) {mob<<"<b><font color=red><u>You don't have enough ryo!"; return}
				mob.Statistic.Ryo -= C *25
				mob.Statistic.Cloaks = C
				mob<<"<b><font color=red><u>You've successfully bought [C] cloak(s)!</u>"
				if(mob.NEM_Round.Type == "Colosseum" && !mob.Fought_Colosseum)
					mob.Statistic.Wasted_Cloak = 1
					mob.Statistic.Reputation_Rank()
		if("Buy Shuriken")
			if(mob.Statistic.Shuriken_Perk) {mob<<"<b><font color=red><u>You already have this perk!</u>"; return}
			if(mob.Statistic.Reputation < 30) {mob<<"<b><font color=red><u>You require [30-mob.Statistic.Reputation] more reputation to buy this!</u>"; return}
			if(alert(mob, "This perk requires 30 reputation, are you sure?", "Buy Makibishi Spike Perk", "Yes", "No") == "Yes") if(alert(mob, "Really?\n\nBuying Makibishi Spike Perk for 25 reputation", "Buy Makibishi Spike Perk", "No", "Yes") == "Yes")
				if(mob.Statistic.Shuriken_Perk) {mob<<"<b><font color=red><u>You already have this perk!</u>"; return}
				if(mob.Statistic.Reputation < 30) {mob<<"<b><font color=red><u>You require [30-mob.Statistic.Reputation] more reputation to buy this!</u>"; return}
				mob.Statistic.Reputation -= 25
				mob.Statistic.Shuriken_Perk = 1
				mob<<"<b><font color=red><u>You can now buy Makibishi Spikes!</u>"
		if("Buy Kunai Scroll")
			if(mob.Statistic.Scroll_Perk) {mob<<"<b><font color=red><u>You already have this perk!</u>"; return}
			if(mob.Statistic.Reputation < 30) {mob<<"<b><font color=red><u>You require [30-mob.Statistic.Reputation] more reputation to buy this!</u>"; return}
			if(alert(mob, "This perk requires 30 reputation, are you sure?", "Buy Kunai Scroll Perk", "Yes", "No") == "Yes") if(alert(mob, "Really?\n\nBuying Kunai Scroll Perk for 25 reputation", "Buy Kunai Scroll Perk", "No", "Yes") == "Yes")
				if(mob.Statistic.Scroll_Perk) {mob<<"<b><font color=red><u>You already have this perk!</u>"; return}
				if(mob.Statistic.Reputation < 30) {mob<<"<b><font color=red><u>You require [30-mob.Statistic.Reputation] more reputation to buy this!</u>"; return}
				mob.Statistic.Reputation -= 25
				mob.Statistic.Scroll_Perk = 1
				mob<<"<b><font color=red><u>You can now buy Kunai Scrolls!</u>"
		if("Kick From Village User Yes")
			var/Statistic/User = locate(href_list["User"])
			if(User.Village == mob.Statistic.Village)
				if(mob.Statistic.Village.Ryo < 300) mob.Announced("<font color=#609BF2><b><u>* [mob.Statistic.Village.Type] [mob.Statistic.Village.Name] needs [300-mob.Statistic.Village.Ryo] Ryo!", 5)
				for(var/mob/M in mob.Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [User.Ninja] has been kicked off [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!", 7)
				mob.Statistic.Village.Ryo -= 300
				mob.Statistic.Village.Members.Remove(User)
				mob.Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[User.Ninja] was kicked off [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!<br>"
				User.Rank_Update("Missing-Nin")
				User.Village = null
				User.Rogue = 1
				for(var/mob/M in world) if(M.client & M.key == User.Ninja)
					mob.Statistic.Village._Members.Remove(M)
					if(M._Genin_Exam_On_) M.Invite_To_Exam(0)
					M.Update_Village_()

		if("Promote Ninja")
			var/Statistic/Ninja = locate(href_list["User"])
			var/Rank_ = href_list["Rank"]
			var/Cost_ = href_list["Prize_"]
			mob.Promote_Ninja(Ninja, Rank_, Cost_)

		if("Yes Buy Lucky Number")
			var/_Price_ = text2num(href_list["Price"])
			Lucky_Number.Buy_Ticket(mob, mob.Statistic, _Price_)


		if("Leave Village")
			if(!mob.Statistic.Village) return
			if(mob.Statistic.Ryo < 75) mob.Announced("<font color=#609BF2><b><u>* You need [75-mob.Statistic.Ryo] Ryo to leave [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!", 5)
			else mob.Announced("<font color=#609BF2><b><u>* Pay 75 Ryo to leave [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]?</u> <a href='?src=\ref[src];action=Leave Village Yes'>Yes</a> or <a href='?src=\ref[src];action=Kick From Village User No;User=\ref[src]'>No</a>", 10)

		if("Leave Village Yes")
			if(!mob.Statistic.Village) return
			if(mob.Statistic.Ryo < 75) mob.Announced("<font color=#609BF2><b><u>* You need [75-mob.Statistic.Ryo] Ryo to leave [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!", 5)
			else
				mob.Statistic.Rank_Update("Missing-Nin")
				mob.Statistic.Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[mob.Statistic.Ninja] left [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!<br>"
				for(var/mob/M in mob.Statistic.Village._Members) M.Announced("<font color=#609BF2><b><u>* [mob.Statistic.Ninja] left [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!", 7)
				mob.Statistic.Village.Ryo += 75
				mob.Statistic.Ryo -= 75
				mob.Statistic.Village._Members.Remove(mob)
				mob.Statistic.Village.Members.Remove(mob.Statistic)
				mob.Statistic.Village = null
				if(mob._Genin_Exam_On_) mob.Invite_To_Exam(0)
				mob.Statistic.Rogue = 1
				mob.Update_Village_()

		if("Demote Ninja")
			var/Statistic/Ninja = locate(href_list["User"])
			var/Rank_ = href_list["Rank"]
			var/Cost_ = href_list["Prize_"]
			mob.Demote_Ninja(Ninja, Rank_, Cost_)

		if("Bid Now")
			var/mob/User = locate(href_list["User"])
			var/Auction/Auction = locate(href_list["Auction"])
			if(!Auction) {User<<"<b><font color=red><u>This auction no longer exists!</u>"; return}
			else Auction.Buy(mob)

		if("Demote User")
			var/Statistic/User = locate(href_list["User"])
			if(!User.Village || User.Village != mob.Statistic.Village) return

			var
				Prize_
				Promotion

			if(User.Rank == "Member") return
			else if(User.Rank == "Jounin")
				Promotion = "Chuunin"
				Prize_ = 150
			else if(User.Rank == "ANBU")
				Promotion = "Jounin"
				Prize_ = 250
			else
				Promotion = "ANBU"
				Prize_ = 750

			mob.Announced("<font color=#609BF2><b><u>* Demote [User.Ninja] to [Promotion] for [Prize_] Ryo?</u> <a href='?src=\ref[src];action=Demote Ninja;User=\ref[User]&&Rank=[Promotion]&&Prize_=[Prize_]'>Yes</a> or <a href='?src=\ref[src];action=Kick From Village User No;User=\ref[User]'>No</a>", 5)
			winset(mob, "Village.Village Notes", "text='- Members -'")
			mob.Current_Village()

		if("Promote User")
			var/Statistic/User = locate(href_list["User"])
			if(!User.Village || User.Village != mob.Statistic.Village) return

			var
				Prize_
				Promotion

			if(User.Rank == "Chuunin")
				Promotion = "Jounin"
				Prize_ = 300
			else if(User.Rank == "Jounin")
				Promotion = "ANBU"
				Prize_ = 500
			else if(User.Rank == "ANBU" || User.Rank == "Member")
				Promotion = input(mob, "Please, type below the rank.","Special Rank") as text
				mob.Announced("<font color=#609BF2><b><u>Admin Ranks are illegal!", 5)
				if(Promotion == mob.Statistic.Village.Leader.Rank)
					mob.Announced("<font color=#609BF2><b><u>You can't share your rank!", 5)
					return
				if(length(Promotion) > 15)
					mob.Announced("<font color=#609BF2><b><u>Too long! Limit: 15 characters.", 5)
					return
				if(length(Promotion) < 3)
					mob.Announced("<font color=#609BF2><b><u>Too short! Minium: 3 characters.", 5)
					return
				Prize_ = 1500

			mob.Announced("<font color=#609BF2><b><u>* Promote [User.Ninja] to [Promotion] for [Prize_] Ryo?</u> <a href='?src=\ref[src];action=Promote Ninja;User=\ref[User]&&Rank=[Promotion]&&Prize_=[Prize_]'>Yes</a> or <a href='?src=\ref[src];action=Kick From Village User No;User=\ref[User]'>No</a>", 5)
			winset(mob, "Village.Village Notes", "text='- Members -'")
			mob.Current_Village()

		if("Kick From Village User")
			var/Statistic/User = locate(href_list["User"])
			if(!User.Village || User.Village != mob.Statistic.Village) return
			if(mob.Statistic.Village.Ryo < 300) mob.Announced("<font color=#609BF2><b><u>* [mob.Statistic.Village.Type] [mob.Statistic.Village.Name] needs [300-mob.Statistic.Village.Ryo] Ryo!", 5)
			mob.Announced("<font color=#609BF2><b><u>* Are you sure you want to kick [User.Ninja]?</u> <a href='?src=\ref[src];action=Kick From Village User Yes;User=\ref[User]'>Yes</a> or <a href='?src=\ref[src];action=Kick From Village User No;User=\ref[User]'>No</a>", 5)
			mob.Current_Village()

		if("Change Leader")
			var/Alliance/Village = locate(href_list["Village"])
			var/Person = input(mob, "Who'll be the New [Village.Leader.Rank]?", "* [Village.Leader.Rank] *") as text
			if(!Person) return
			for(var/Statistic/S in Statistics) if(S.Ninja == Person)
				S.Rank = Village.Leader.Rank
				Village.Leader.Rank = "ANBU"
				Village.Leader = S
				Village.Storyline += "<u><font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[S.Ninja] is now the [S.Rank]!</u><br>"
				for(var/mob/M in Village._Members) M.Announced("<font color=#609BF2><b><u>* [S.Ninja] is now the [S.Rank]!", 7)
				return


		if("Special Village Command")
			var/Alliance/Village = locate(href_list["Village"])
			var/Q= input(src, "What would you like to do?", "Special") in list ("Delete Member")
			if(Q == "Delete Member")
				var/list/Players = list()
				for(var/Statistic/M in Village.Members) Players.Add(M.Ninja)
				var/S = input("Who would you like to delete off [Village.Type] [Village.Name]?", "Selection") as null | anything in Players
				if(alert(src, "Are you sure?", "Confirmation", "No", "Yes") == "Yes")
					for(var/Statistic/D in Village.Members) if(D.Ninja == S)
						if(D.Village == Village) D.Village = null
						Village.Members.Remove(D)
						Village.Organize()
						D.Rank_Update("Missing-Nin")


		if("Disband")
			var/Alliance/Village = locate(href_list["Village"])
			if(alert(src, "Are you sure?", "Disband [Village.Type] [Village.Name]", "No", "Yes") == "Yes")
				if(alert(src, "Are you sure?", "Disband [Village.Type] [Village.Name]", "Yes", "No") == "Yes")
					for(var/Statistic/S in Village.Members)
						S.Rank_Update("Missing-Nin")
						S.Village = null
					Alliances.Remove(Village)
					del(Village)

		if("Invite To Village User")
			var/mob/User = locate(href_list["User"])
			var/Alliance/Village = locate(href_list["Village"])
			if(mob.Statistic.Village.Invite_Delay) mob.Announced("<font color=#609BF2><b><u>* Please, wait...", mob.Statistic.Village.Invite_Delay)
			else if(mob.Statistic.Village.Ryo < 150) mob.Announced("<font color=#609BF2><b><u>* [mob.Statistic.Village.Type] [mob.Statistic.Village.Name] needs [150-mob.Statistic.Village.Ryo] Ryo!", 5)
			else if(User.Statistic.Village) mob.Announced("<font color=#609BF2><b><u>* This player is already in [User.Statistic.Village.Type] [User.Statistic.Village.Name]!", 5)
			else if(!User.client) mob.Announced("<font color=#609BF2><b><u>* This player is currently offline!", 5)

			else
				mob.Announced("<font color=#609BF2><b><u>* You've successfully invited [User.key] to your Village!", 7)
				mob.Statistic.Village.Delay("Invite", 15)
				mob.Invite_Village_Player(User, Village)
				mob.Current_Village()

		if("Accept Village Invitation")
			var/Alliance/Village = locate(href_list["Village"])
			if(mob.Statistic.Village)
				mob.Announced("<font color=#609BF2><b><u>* You are already in [mob.Statistic.Village.Type] [mob.Statistic.Village.Name]!", 5)
				return
			if(Village.Ryo < 150)
				mob.Announced("<font color=#609BF2><b><u>* [Village.Type] [Village.Name] needs [150-Village.Ryo] Ryo!", 5)
				for(var/mob/M in world) if(M.Statistic == Village.Leader) M.Announced("<font color=#609BF2><b><u>* [Village.Type] [Village.Name] needs [150-Village.Ryo] Ryo!", 5)
				return
			mob.Statistic.Village = Village
			mob.Announced("")
			mob.Announcement_Time = -7
			mob.Statistic.Rogue = 0
			mob.Statistic.Village_KOs = 1
			mob.Statistic.Village_KOds = 1
			mob.Statistic.Village_Damage_Received = 1
			mob.Statistic.Village_Damage_Done = 1
			if(mob.Statistic.Village.Type == "Organization") mob.Statistic.Rank_Update("Akatsuki")
			else mob.Statistic.Rank_Update("Normal")
			Village.Ryo -= 150
			Village._Members.Add(mob)
			Village.Members.Add(mob.Statistic)
			Village.Storyline += "<font color=#3681E3>[time2text(world.timeofday, "~Month, Day #DD -hh:mm:ss")] - <font color=#4A8BE1>[key] joined [Village.Type] [Village.Name]!<br>"
			Village.Organize()
			for(var/mob/M in Village._Members) M.Announced("<font color=#609BF2><b><u>* [key] has joined [Village.Type] [Village.Name]!", 10)
			if(mob.Statistic.Rank == "Academy Student") mob.Invite_To_Exam(1)
			mob.Update_Village_()

		if("Reject Village Invitation")
			var/Alliance/Village = locate(href_list["Village"])
			mob.Announced("")
			mob.Announcement_Time = -7
			for(var/mob/M in world) if(M.client && Village.Leader == M.Statistic) M.Announced("<font color=#609BF2><b><u>* [key] has rejected your invitation!", 7)

		if("Vote Poll")
			var/Option = locate(href_list["Option"])
			var/Poll/Poll = locate(href_list["Poll"])
			if(Poll.Voted.Find(key)) return
			Poll.Voted_Options.Add(Option)
			Poll.Voted.Add(key)
			mob<<"<b><font color=#B00000><u>You've successfully voted [Option]</u>"
			for(var/mob/C) if(C.CanHearAll==1) C<<output("<b><font color=#D73D3D>* [key] Poll Voted: [Option]","Chat")
		if("Contact") mob.Contact_Eternal()
		if("Un_AFK") mob.Un_AFK()
		if("Introduction") mob.Introduction()
		if("Admin Help") mob.Admin_Help()
		if("Investigate")
			var/Personal_Log/M = locate(href_list["Log"])
			for(var/I in M.CIs) for(var/Personal_Log/P in Personal_Logs) if(P.Name != M.Name && P.CIs.Find(I)) src<<"<u><b><font color=[admin_color]>[P.Name] and [M.Name] share the same Computer ID {[I]}!</u>"
			for(var/I in M.IPs) for(var/Personal_Log/P in Personal_Logs) if(P.Name != M.Name && P.IPs.Find(I)) src<<"<u><b><font color=[admin_color]>[P.Name] and [M.Name] share the same IP {[I]}!</u>"

		if("Thank You")
			if(mob.Thanked)
				var/Time = 300 - mob.Thanked
				if(Time != 1) src<<"<b><font color=red><u><center>You will be able to use * Thank You * in [Time] seconds!</center></font></u>"
				if(Time == 1) src<<"<b><font color=red><u><center>You will be able to use * Thank You * in [Time] second!</center></font></u>"
				return
			var/M = href_list["User"]
			var/Checked = 0
			for(var/mob/P)
				if(P.key == M)
					Current_Log.Add("[mob.key] gave [M] a Thank You Point!")
					Checked = 1
					mob.Thanked = 1
					P.Thanked_Times ++
					P.Ryo_Reward(10)
					if(!P.Thanked_Times) P.Thanked_Times = 1
			if(!Checked) src<<"<b><font color=[admin_color]><font size=2><i><u>[M] is currently offline, so we couldn't than him his help! :(</i></u></font>"
			if(Checked) world<<"<b><font color=[admin_color]><font size=2><i><u>[M] has received a Thank You Point for helping [mob.key]!</b><i></u></font>"

		if("Reply Admin Help")
			var/M = href_list["User"]
			var/T = input(src, "Please, type below your message.","Reply [M]") as text
			if(!T) return
			var/Checked = 0
			for(var/mob/P)
				if(P.key == M)
					Checked = 1
					var/Admin = mob.key
					if(!P.Thanked) P<<output("<u><font color=[admin_color]><b>[src.key] - Replied</u> [html_encode(copytext(T,1,750))] <br><a href='?src=\ref[src];action=Admin Help'><i>* Ask More!</a> <a href='?src=\ref[src];action=Thank You;User=[Admin]'><i>* Thank You!</i></a></b></font>", "Chat")
					if(P.Thanked) P<<output("<u><font color=[admin_color]><b>[src.key] - Replied</u> [html_encode(copytext(T,1,750))] <br><a href='?src=\ref[src];action=Admin Help'><i>* Ask More!</a></i></b></font>", "Chat")
					for(var/mob/C in world) if(C.GM_Rank || Real_Owner.Find(C.key)) C<<"<u><font color=[admin_color]><b>[src.key] - Admin Helped [M]</u> [html_encode(copytext(T,1,750))]"
			if(Checked) src<<"<b><font color=[admin_color]><font size=2><i>You've successfully sent your message to [M].</i>"
			if(!Checked) src<<"<b><font color=[admin_color]><font size=2><i>You've failed to send your message to [M].</i>"
		if("Reply")
			var/M = href_list["User"]
			var/T = input(src, "Please, type below your message.","Reply [M]") as text
			if(!T) return
			var/Checked = 0
			for(var/mob/P)
				if(P.key == M)
					Checked = 1
					P<<"<b><font color=#5CB3FF>[T] ~by Eternal Memories. <i><a href='?src=\ref[src];action=Contact'>Reply</a></i></b></font>"
			if(Checked) src<<"<b><font color=#8EFCF9><font size=2><i>You've successfully sent your message to [M].</i>"
			if(!Checked) src<<"<b><font color=#8EFCF9><font size=2><i>You've failed to send your message to [M].</i>"