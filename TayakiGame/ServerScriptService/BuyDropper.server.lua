local buttonsFolder = workspace:WaitForChild("TycoonButtons")

	local plotsFolder = workspace:WaitForChild("TycoonPlots")
	
	local cost = 10
		local incomeBonus = 1
	
				for number = 1, 4 do


	local plotName = "Plot" .. number
	local button = buttonsFolder:WaitForChild(plotName .. "Button")
	local plot = plotsFolder:WaitForChild(plotName)
	local prompt = button:WaitForChild("ProximityPrompt")

					prompt.Enabled = true
				prompt.ActionText = "Buy Dropper"
			prompt.ObjectText = "Cost: " .. cost .. " Coins"
			prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 15
		prompt.RequiresLineOfSight = false



	prompt.Triggered:Connect(function(player)
		if plot:GetAttribute("OwnerUserId") ~= player.UserId then return end

	if plot:GetAttribute("BoughtDropper") then return end


		local stats = player:FindFirstChild("leaderstats")

				local coins = stats and stats:FindFirstChild("Coins")

		local income = stats and stats:FindFirstChild("IncomePerSecond")

						if not coins or not income or coins.Value < cost then return end

		coins.Value -= cost
			income.Value += incomeBonus
			plot:SetAttribute("BoughtDropper", true)
	 end)
end