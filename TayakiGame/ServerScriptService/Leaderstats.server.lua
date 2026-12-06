local Players = game:GetService("Players")


   Players.PlayerAdded:Connect(function(player)
 				local leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
	leaderstats.Parent = player



		local coins = Instance.new("IntValue")

	coins.Name = "Coins"

	coins.Value = 0
	coins.Parent = leaderstats

		local income = Instance.new("IntValue")
	income.Name = "IncomePerSecond"
	income.Value = 1
	income.Parent = leaderstats

	local multiplier = Instance.new("NumberValue")

	multiplier.Name = "CoinMultiplier"
	
	multiplier.Value = 1
	multiplier.Parent = leaderstats

	while player.Parent do
		task.wait(1)
		coins.Value += math.floor(income.Value * multiplier.Value)

	 end
end)