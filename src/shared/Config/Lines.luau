--!strict
-- Pre-written customer lines. {item} and {price} are filled in by the game.
-- The greeting always hints at what the customer likes. These lines stay as the
-- fallback when AI lines are added later.

local lines: { [string]: { [string]: { string } } } = {
	slime = {
		greeting = {
			"Blub! I had a boring day. Cheer me up and sell me that {item}! {price} coins?",
			"Hee hee, {item}! I giggle at everything. {price} coins? Please no shouting.",
		},
		raised = { "Ooh, okay. {price}!", "Blub... fine, {price}." },
		jokeLanded = { "BLUBAHAHA! I spilled myself! {price}!", "Hee hee hee! Worth {price} just for that!" },
		jokeFlopped = { "I do not get it. Blub.", "Was that the funny part?" },
		hated = { "Eep! So stern! {price}, I guess...", "You are making me wobble. {price}." },
		cameBack = { "Wait wait wait! Come back! {price}!" },
		walkedOut = { "Oh. Bye then. Blub." },
		stormedOut = { "I am oozing out of here!" },
		atLimit = { "{price} is all the coins I have swallowed!" },
		sold = { "Mine! I shall absorb it with love." },
	},
	vampire = {
		greeting = {
			"Good evening. You may admire my cape. I offer {price} for the {item}.",
			"I am terribly elegant, as you surely noticed. {price} coins. I do not do silly.",
		},
		raised = { "Very well. {price}.", "Hmph. {price}, peasant." },
		loved = { "You noticed my hair! {price}, darling!", "Finally, someone with taste. {price}!" },
		jokeLanded = { "Ha. I despise that I laughed. {price}." },
		jokeFlopped = { "I have lived 900 years and that was the worst joke.", "How dreadfully silly." },
		cameBack = { "Nobody walks away from ME! {price}!" },
		walkedOut = { "Then I shall drift off dramatically." },
		stormedOut = { "I have never been so insulted! Farewell!" },
		atLimit = { "{price}. My coffin has no more pockets." },
		sold = { "Splendid. It matches my cape." },
	},
	skeleton = {
		greeting = {
			"No sweet talk. {item}. {price} coins. Straight to the bone.",
			"I respect folks with a spine. {price} for the {item}.",
		},
		raised = { "Fine. {price}.", "Rattle... {price}." },
		loved = { "Now THAT is backbone! {price}!", "Tough. I like it. {price}." },
		hated = { "Flattery? I have no skin to blush. {price}.", "Quit buttering my bones. {price}." },
		jokeLanded = { "Heh. That tickled my funny bone. {price}." },
		jokeFlopped = { "I have no stomach for jokes.", "My jaw did not drop. It fell off. Of boredom." },
		cameBack = { "Hold on, hold on! {price}!" },
		walkedOut = { "Suit yourself. I am bone tired." },
		stormedOut = { "That is it. I am rattled. Bye!" },
		atLimit = { "{price}. You have picked me clean." },
		sold = { "Good deal. Shake my hand. Keep it if you like." },
	},
}

return lines
