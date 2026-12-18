var/Colosseums
var/Colosseum_Next
var/Colosseum_Started
var/Colosseum/Colosseum_D
var/MCKN = "Nobody"
var/MCKNV = 0
Statistic/var/TV = 0
Statistic/var/TD = 0
Statistic/var/MC_Victories = 0
Statistic/var/C_Victories = 0
Statistic/var/Reputation_Rank
Statistic/var/Wasted_Cloak
Statistic/var/Next_Colosseum = 7
Statistic/var/Total_Reputation = 10
mob/var/Fought_Colosseum
var/list/Auctions = list()

Statistic/proc
	Reputation_Rank()
		if(Wasted_Cloak) Reputation_Rank = "Random Ninja"
		else if(Reputation >= 5 && Reputation < 8) Reputation_Rank = "Weak Slave"
		else if(Reputation >= 8 && Reputation < 12) Reputation_Rank = "Average Slave"
		else if(Reputation >= 12 && Reputation < 15) Reputation_Rank = "Strong Slave"
		else if(Reputation >= 15 && Reputation < 20) Reputation_Rank = "Weak Peasant"
		else if(Reputation >= 20 && Reputation < 25) Reputation_Rank = "Average Peasant"
		else if(Reputation >= 25 && Reputation < 30) Reputation_Rank = "Strong Peasant"
		else if(Reputation >= 30 && Reputation < 35) Reputation_Rank = "Weak Fighter"
		else if(Reputation >= 35 && Reputation < 40) Reputation_Rank = "Average Fighter"
		else if(Reputation >= 40 && Reputation < 45) Reputation_Rank = "Strong Fighter"
		else if(Reputation >= 45 && Reputation < 50) Reputation_Rank = "Weak Warrior"
		else if(Reputation >= 50 && Reputation < 55) Reputation_Rank = "Average Warrior"
		else if(Reputation >= 55 && Reputation < 60) Reputation_Rank = "Strong Warrior"
		else if(Reputation >= 60 && Reputation < 65) Reputation_Rank = "Weak Barbarian"
		else if(Reputation >= 65 && Reputation < 70) Reputation_Rank = "Average Barbarian"
		else if(Reputation >= 70 && Reputation < 75) Reputation_Rank = "Strong Barbarian"
		else if(Reputation >= 75 && Reputation < 80) Reputation_Rank = "Weak Knight"
		else if(Reputation >= 80 && Reputation < 85) Reputation_Rank = "Average Knight"
		else if(Reputation >= 85 && Reputation < 90) Reputation_Rank = "Strong Knight"
		else if(Reputation >= 90 && Reputation < 95) Reputation_Rank = "Weak Gladiator"
		else if(Reputation >= 95 && Reputation < 100) Reputation_Rank = "Average Gladiator"
		else if(Reputation >= 100 && Reputation < 105) Reputation_Rank = "Strong Gladiator"
		else if(Reputation >= 105 && Reputation < 115) Reputation_Rank = "Weak Champion"
		else if(Reputation >= 115 && Reputation < 130) Reputation_Rank = "Average Champion"
		else if(Reputation >= 130 && Reputation) Reputation_Rank = "Strong Champion"

	Reputation_Win (var/A, var/G)
		if(G)
			Rep_Multiplier *= A
			if(C_Victories >= 3 && C_Victories < 5) A *= 1.05
			else if(C_Victories >= 5 && C_Victories < 10) A *= 1.10
			else if(C_Victories >= 10) A *= 1.15
		Reputation += round(A, 0.05); for(var/mob/M in world) if(M.key == Ninja) M<<"<b><font color=#40D3E9><i>You've obtained [round(A, 0.05)] Reputation!</b></i></font>"
		Total_Reputation += round(A, 0.05)
		if(Reputation > 150) Reputation = 150

	Reputation_Lose (var/A)
		Reputation -= round(A, 0.05)
		for(var/mob/M in world) if(M.key == Ninja) M<<"<b><font color=#40D3E9><i>You've lost [round(A, 0.05)] Reputation!</b></i></font>"
		if(Reputation < 5) Reputation = 5

var/Rep_Multiplier = 1

Colosseum
	var
		list/Participants = list()
		_Time_

	New(var/T)
		..()

		if(T)
			Colosseums ++
			_Time_ = (world.realtime +108000) - (text2num(time2text(world.timeofday, "mm")) *600)
		Colosseum_D = src
		Time()

	proc
		Time()
			..()

			loop
				if(world.realtime >= _Time_) Start()
				spawn(600) goto loop

		Start()
			var/Clients
			for(var/mob/C in world) if(C.client) Clients++
			if(Clients < 10)
				world<<"<b><font color=#A80000><font size=3><u>Colosseum can only begin if there are more than 10 players!</u>"
				world<<"<b><font color=#A80000><font size=2>Next Colosseum will be held in 30 minutes!"
				_Time_ = world.realtime +18000
			else
				for(var/Statistic/S in Statistics) if(S.Next_Colosseum <= Colosseums) {S.Reputation_Lose (0.10 *(S.Reputation)); S.Next_Colosseum = 9 +(Colosseums)}
				_Time_ = (world.realtime +108000) - (text2num(time2text(world.timeofday, "mm")) *600)
				world<<"<b><font color=#A80000><font size=3><u>Colosseum Fights will be held in the next round!</u>"
				Next_Round = "Colosseum"
				Colosseums ++

		Go()
			var/list/_Participants_ = list()

			for(var/mob/M in world)
				if(M.Question_Alert == 2)
					M.Statistic.Reputation_Rank()
					M.Statistic.Next_Colosseum = 9 +(Colosseums)
					Participants.Add (M.client.computer_id)
					_Participants_.Add (M)
				M.Question_Alert = 0

			loop
				var/mob/F_Participant
				var/mob/S_Participant

				if(length(_Participants_) >= 1)
					F_Participant = pick(_Participants_)
					_Participants_.Remove(F_Participant)

				if(length(_Participants_) >= 1)
					S_Participant = pick(_Participants_)
					_Participants_.Remove(S_Participant)

				if(!F_Participant || !S_Participant)
					if(F_Participant)
						F_Participant << "<b><font color=#A80000><u>We couldn't find an enemy for you, but here's a reward! :3</u>"
						F_Participant.Fought_Colosseum = 1
						F_Participant.Statistic.Reputation_Win (1, 1)
						F_Participant.Ryo_Reward (15, 0)
						F_Participant.Respawn()
						Current_NEM_Round.Join(F_Participant)
						Check_Colosseum()
					return

				else
					if(F_Participant.Statistic.Cloaks && F_Participant.Statistic.Wasted_Cloak == 1)
						F_Participant.Statistic.Cloaks --
						F_Participant.Statistic.Wasted_Cloak = 1
					if(S_Participant.Statistic.Cloaks && S_Participant.Statistic.Wasted_Cloak == 1)
						S_Participant.Statistic.Cloaks --
						S_Participant.Statistic.Wasted_Cloak = 1
					F_Participant.Statistic.Reputation_Rank()
					S_Participant.Statistic.Reputation_Rank()
					var/F_Text
					var/S_Text
					if(F_Participant.Statistic.Reputation_Rank != "Random Ninja") F_Text = "{[F_Participant.Statistic.Reputation_Rank]} [F_Participant.key]"
					if(S_Participant.Statistic.Reputation_Rank != "Random Ninja") S_Text = "{[S_Participant.Statistic.Reputation_Rank]} [S_Participant.key]"
					if(F_Participant.Statistic.Reputation_Rank == "Random Ninja") F_Text = "{[F_Participant.Statistic.Reputation_Rank]} ???"
					if(S_Participant.Statistic.Reputation_Rank == "Random Ninja") S_Text = "{[S_Participant.Statistic.Reputation_Rank]} ???"
					world<<"<b><font size=3><font color=#A80000><u>* [F_Text] is about to fight [S_Text] in the Colosseum!</u>"
					var/NEM_Round/Challenge_ = new/NEM_Round ("Challenge", "Colosseum")
					F_Participant.Respawn()
					S_Participant.Respawn()
					Challenge_.Join(F_Participant)
					Challenge_.Join(S_Participant)
					F_Participant.Visible_Player = 2
					F_Participant.Fought_Colosseum = 1
					S_Participant.Fought_Colosseum = 1
					S_Participant.Visible_Player = 2
				spawn() goto loop
		Show()
			var/_Time_Remaining_ = (_Time_ - world.realtime) /600
			var/T_Hours = round(_Time_Remaining_ /60)
			_Time_Remaining_ -= T_Hours *60
			if(T_Hours == -1) {T_Hours = 0; _Time_Remaining_ = 1}

			var/Window = {"<html><body><font color=white><style = \"text/css\">body { scrollbar-DarkShadow-Color:#854040;scrollbar-Shadow-Color:#6F3636;scrollbar-base-color:#572B2B;scrollbar-arrow-color:#411F1F;background-color:#150000} #main p{text-align:right}</style></body></html><b>
<font color=#7C0000><u><font size=6><center>* Welcome to Colosseum *<br></u>
<font color=#8E0000><font size=5>[T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s)</center><br>
<font color=#A30101><font size=3><u>Here you fight to gain reputation.</u><br>
<font size=2>- If you win a fight, you gain 10% of the enemy reputation.<br>
<font size=2>- If you lose a fight, you lose 10% of your reputation.<br>
<font size=2>- If you have 3/5/10 consecutive wins, you get a bonus of 5/10/15 percent more reputation respectively which adds to the base 10% that you gain if you win a fight.<br>
<font size=2>- You can sell reputation in the Black Market for 10 ryo each reputation as a base price, people will bid ryo for the reputation and whoever bids the most wins it.<br>
<font size=2>- You can't observe other people fighting in the Colosseum.<br>
<font size=2>- Each rank has 3 adjectives, Weak, Average and Strong.<br>
<font size=2>- Ranks are as follows: Slave, Peasant, Fighter, Warrior, Barbarian, Knight, Gladiator, Champion.<br>
<font size=2>- To progress in ranks, you need to gain more reputation.<br>
<font size=2>- The max reputation you can get is 150.<br>
<font size=2>- If you don't fight once per day, you lose 10% of your reputation.<br>
<font size=2>- Colosseum can only start when there are at least 10 players, if this requirement is not met, it will try to start every 30 minutes.<br>
<font size=2>- If you don't pick a character you will lose 5% of your reputation.<br>
<font size=2>- Colosseum will automatically start every 3 hours.<br><br>
<font size=3><u>Good luck in your fights!</u><br><br><center><a href='?src=\ref[usr];action=Colosseum Shop'>Shop</a></center><div id="main"><div style="float:right"><a href='?src=\ref[usr];action=Colosseum Statistics'>Statistics</a></div><a href='?src=\ref[usr];action=Black Market'>Black Market</a>"}
			usr << output(null, "Colosseum.Colosseum")
			usr << output(Window, "Colosseum.Colosseum")
			usr.Center("Colosseum")
			winshow(usr, "Colosseum", 6)

		Black_Market()
			var/_Time_Remaining_ = (_Time_ - world.realtime) /600
			var/T_Hours = round(_Time_Remaining_ /60)
			_Time_Remaining_ -= T_Hours *60
			if(T_Hours == -1) {T_Hours = 0; _Time_Remaining_ = 1}

			var/Window = {"<html><body><font color=white><style = \"text/css\">body { scrollbar-DarkShadow-Color:#854040;scrollbar-Shadow-Color:#6F3636;scrollbar-base-color:#572B2B;scrollbar-arrow-color:#411F1F;background-color:#150000} #main p{text-align:right}</style></body></html><b>
<font color=#7C0000><u><font size=6><center>* Welcome to Colosseum *<br></u>
<font color=#8E0000><font size=5>[T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s)</center>"}
			for(var/Auction/A in Auctions)
				_Time_Remaining_ = (A.Time - world.realtime) /600
				T_Hours = round(_Time_Remaining_ /60)
				_Time_Remaining_ -= T_Hours *60
				if(T_Hours == -1) {T_Hours = 0; _Time_Remaining_ = 1}
				Window += "<br><font color=#A30101><font size=3><u>- [A.Creator.Ninja] is auctioning [A.Reputation] reputation.</u>"
				if(A.Bid_Creator) Window += {"<font color=#A30101><font size=2><div id="main"><div style="float:right">[T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s) ~[A.Highest_Bid] ryo bid by [A.Bid_Creator.Ninja]</div><br>"}
				else Window += {"<font color=#A30101><font size=2><div id="main"><div style="float:right">~ [T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s) ~[A.Highest_Bid] ryo bid</div><br>"}
				Window += {"<div id="main"><div style="float:right"><a href='?src=\ref[usr]User=\ref[usr]&&Auction=\ref[A];action=Bid Now'>Bid Now</a></div><br>"}
			Window += {"<br><br><font size=3><div id="main"><div style="float:right"><a href='?src=\ref[usr];action=Black Market'>Refresh</a></div><font color=#A30101><u><a href='?src=\ref[usr];action=Auction'>Start Auction</a></u>"}
			usr << output(null, "Colosseum.Colosseum")
			usr << output(Window, "Colosseum.Colosseum")
			winshow(usr, "Colosseum", 1)

		Auction()
			var/Reputation = input(usr, "How much reputation?", "Start Auction") as num
			if(Reputation < 10) {usr<<"<b><font color=red><u>You must auction at least 10 reputation!</u>"; return}
			Reputation = round(Reputation, 0.05)
			if(usr.Statistic.Reputation -Reputation < 5) {usr<<"<b><font color=red><u>Your reputation can't go below 5!</u>"; return}
			if(alert(usr, "Are you sure?\n\n[Reputation] Reputation will be auctioned for [Reputation*10] Ryo!", "Start Auction", "Yes", "No") == "Yes") if(alert(usr, "Really?\n\n[Reputation] Reputation will be auctioned for [Reputation*10] Ryo!", "Start Auction", "No", "Yes") == "Yes")
				if(usr.Statistic.Reputation -Reputation < 5) {usr<<"<b><font color=red><u>Your reputation can't go below 5!</u>"; return}
				usr.Statistic.Reputation -= Reputation
				new/Auction (usr.Statistic, Reputation)
				Colosseum_D.Black_Market(usr)
				world<<"<b><font color=#A80000><font size=3><u>Auctions~ [usr.key] is auctioning [Reputation] reputation!</u>"

		Statistics()
			var/_Time_Remaining_ = (_Time_ - world.realtime) /600
			var/T_Hours = round(_Time_Remaining_ /60)
			_Time_Remaining_ -= T_Hours *60
			if(T_Hours == -1) {T_Hours = 0; _Time_Remaining_ = 1}

			var/Window = {"<html><body><font color=white><style = \"text/css\">body { scrollbar-DarkShadow-Color:#854040;scrollbar-Shadow-Color:#6F3636;scrollbar-base-color:#572B2B;scrollbar-arrow-color:#411F1F;background-color:#150000} #main p{text-align:right}</style></body></html><b>
<font color=#7C0000><u><font size=6><center>* Welcome to Colosseum *<br></u>
<font color=#8E0000><font size=5>[T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s)</center>"}
			Window += {"<br><br><font size=3><u>* [MCKN] has the most consecutive kills ([MCKNV])</u><br><br>
<font size=2>Most Consecutive Wins: [usr.Statistic.MC_Victories]<br>
Current Consecutive Wins: [usr.Statistic.C_Victories]<div id="main"><div style="float:right"><font size=3><a href='?src=\ref[usr];action=Statistics'>Refresh</a></div><font size=2><br>
Total Reputation Obtained: [usr.Statistic.Total_Reputation]<br>
Total Victories: [usr.Statistic.TV]<br>
Total Defeats: [usr.Statistic.TD]<br><br>
<u>You currently have [usr.Statistic.Cloaks] cloaks.</u>"}
			usr << output(null, "Colosseum.Colosseum")
			usr << output(Window, "Colosseum.Colosseum")
			winshow(usr, "Colosseum", 1)

		Shop()
			var/_Time_Remaining_ = (_Time_ - world.realtime) /600
			var/T_Hours = round(_Time_Remaining_ /60)
			_Time_Remaining_ -= T_Hours *60
			if(T_Hours == -1) {T_Hours = 0; _Time_Remaining_ = 1}

			var/Window = {"<html><body><font color=white><style = \"text/css\">body { scrollbar-DarkShadow-Color:#854040;scrollbar-Shadow-Color:#6F3636;scrollbar-base-color:#572B2B;scrollbar-arrow-color:#411F1F;background-color:#150000} #main p{text-align:right}</style></body></html><b>
<font color=#7C0000><u><font size=6><center>* Welcome to Colosseum *<br></u>
<font color=#8E0000><font size=5>[T_Hours] Hour(s) & [round(_Time_Remaining_)] Minute(s)</center>"}
			Window += {"<br><br><font size=2>- Cloak~ Makes your name and rank appear as "Random Ninja" when fighting in the Colosseum.<div id="main"><div style="float:right"><font size=3><a href='?src=\ref[usr];action=Buy Cloak'>Buy</a></div>"}
			Window += {"<br><font size=2>- Makibishi Spikes Perk~ Unlocks Makibishi Spikes on Shop.<div id="main"><div style="float:right"><font size=3><a href='?src=\ref[usr];action=Buy Shuriken'>Buy</a></div>"}
			Window += {"<br><font size=2>- Kunai Scroll Perk~ Unlocks Kunai Scroll on Shop.<div id="main"><div style="float:right"><font size=3><a href='?src=\ref[usr];action=Buy Kunai Scroll'>Buy</a></div>"}
			usr << output(null, "Colosseum.Colosseum")
			usr << output(Window, "Colosseum.Colosseum")
			winshow(usr, "Colosseum", 1)

mob/Eternal_Memories/verb/Reward_Reputation ()
	var/list/Clients = list()
	for(var/mob/M in world) if(M.client) Clients.Add(M)
	var/mob/C = input("Who to reward reputation?", "Reward Reputation") as null | anything in Clients
	if(!C) return
	var/N = input("How much reputation?", "Reward Reputation") as num
	if(!N) return
	if(C) C.Statistic.Reputation_Win (N)


Auction
	var
		Statistic/Creator
		Reputation
		Statistic/Bid_Creator
		Highest_Bid
		Time

	New(var/S, var/R)
		..()

		if(S && R)
			Time = world.realtime +54000
			Creator = S
			Reputation = R
			Highest_Bid = 10 *(R)
			Auctions.Add(src)
		Time()

	proc
		Time()
			..()

			loop
				if(world.realtime >= Time) End()
				spawn(600) goto loop

		End()
			if(!Bid_Creator)
				world<<"<b><font color=#A80000><font size=3><u>Auctions~ [Creator.Ninja]'s [Reputation] reputation auction has been cancelled!</u>"
				for(var/Statistic/S in Statistics) if(S.Ninja == Creator.Ninja) Creator = S
				Creator.Total_Reputation += Reputation
				Creator.Reputation += Reputation
				Creator.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Failed to auction [Reputation] reputation! *"
				if(Creator.Reputation > 150)
					var/R = Creator.Reputation -150
					R *= 10
					Creator.Ryo += R
					Creator.Reputation = 150
			else
				world<<"<b><font color=#A80000><font size=3><u>Auctions~ [Creator.Ninja]'s [Reputation] reputation auction has been claimed by [Bid_Creator.Ninja] for [Highest_Bid] ryo!</u>"
				for(var/Statistic/S in Statistics)
					if(S.Ninja == Creator.Ninja) Creator = S
					if(S.Ninja == Bid_Creator.Ninja) Bid_Creator = S
				Creator.Ryo += Highest_Bid
				Creator.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Claimed [Highest_Bid] ryo from [Bid_Creator.Ninja] for [Reputation] reputation! *"
				Bid_Creator.Log += "<br><font color=#FFFAC0>[time2text(world.timeofday, "DD/MM/YYYY -hh:mm:ss")]<font color=white>- * Claimed [Reputation] reputation from [Creator.Ninja] for [Highest_Bid] ryo! *"
				Bid_Creator.Total_Reputation += Reputation
				Bid_Creator.Reputation += Reputation
				if(Bid_Creator.Reputation > 150)
					var/R = Bid_Creator.Reputation -150
					R *= 10
					Bid_Creator.Ryo += R
					Bid_Creator.Reputation = 150
			Auctions.Remove(src)
			del(src)

		Buy(mob/Ninja)
			if(Creator.Ninja == usr.key) {usr<<"<b><font color=red><u>You can't bid for your own auction!</u>"; return}
			var/Ryo = input(usr, "How much ryo would you like to bid?\n\nReputation Auctioned: [Reputation]\nCurrent Bid: [Highest_Bid]", "Bid Now") as num
			Ryo = round(Ryo, 0.05)
			if(Bid_Creator) if(Highest_Bid+10 > Ryo) {usr<<"<b><font color=red><u>Your bid must be at least [Highest_Bid+10] ryo!</u>"; return}
			else if(Highest_Bid > Ryo) {usr<<"<b><font color=red><u>Your bid must be at least [Highest_Bid] ryo!</u>"; return}
			if(usr.Statistic.Ryo < Ryo) {usr<<"<b><font color=red><u>You don't have enough ryo!</u>"; return}
			if(alert(usr, "Are you sure?\n\nBidding [Ryo] Ryo for [Reputation] Reputation!", "Bid now", "Yes", "No") == "Yes") if(alert(usr, "Really?\n\nBidding [Ryo] Ryo for [Reputation] Reputation!", "Bid now", "No", "Yes") == "Yes")
				if(Bid_Creator) if(Highest_Bid+10 > Ryo) {usr<<"<b><font color=red><u>Your bid must be at least [Highest_Bid+10] ryo!</u>"; return}
				else if(Highest_Bid > Ryo) {usr<<"<b><font color=red><u>Your bid must be at least [Highest_Bid] ryo!</u>"; return}

				if(usr.Statistic.Ryo < Ryo) {usr<<"<b><font color=red><u>You don't have enough ryo!</u>"; return}
				if(Bid_Creator)
					for(var/Statistic/S in Statistics) if(S.Ninja == Bid_Creator.Ninja) Bid_Creator = S
					Bid_Creator.Ryo += Highest_Bid
					for(var/mob/M in world) if(M.client && M.key == Bid_Creator.Ninja) M<<"<b><font color=#A80000><font size=3><u>Auctions~ [usr.key] has outbid you with [Ryo] ryo in [Creator.Ninja]'s [Reputation] reputation auction!</u>"
					usr<<"<b><font color=#A80000><font size=3><u>Auctions~ You have outbid [Bid_Creator.Ninja] with [Ryo] ryo in [Creator.Ninja]'s [Reputation] reputation auction!</u>"
				else usr<<"<b><font color=#A80000><font size=3><u>Auctions~ You have bid [Ryo] ryo in [Creator.Ninja]'s [Reputation] reputation auction!</u>"
				for(var/mob/M in world) if(M.client && M.key == Creator.Ninja) M<<"<b><font color=#A80000><font size=3><u>Auctions~ [usr.key] has bid [Ryo] ryo in your [Reputation] reputation auction!</u>"
				Bid_Creator = usr.Statistic
				Bid_Creator.Ryo -= Ryo
				Highest_Bid = Ryo
				Colosseum_D.Black_Market(usr)