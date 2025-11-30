local LevelSection = {}

function LevelSection.ITEM_BONUS()
	local bonusAmount = math.floor(10000 * (game.CollectedItems / 150) * math.max(game.Graze, 50))

	game.Spawn(AppearText.new, ("Item Bonus %d"):format(bonusAmount), 3)
	game:AddScore(bonusAmount, game.Player:GetCenter())

	game.LevelBonusTimer = 1
	game.CollectedItems = 0
end

return LevelSection
