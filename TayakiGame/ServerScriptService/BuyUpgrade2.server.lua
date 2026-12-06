
local buttons = workspace:WaitForChild("TycoonButtons")

	local plots = workspace:WaitForChild("TycoonPlots")

	 local cost = 25
	     local incomeBonus = 3
	
			for number = 1, 4 do
	local button = buttons:WaitForChild("Plot" .. number .. "Upgrade2Button")

	local plot = plots:WaitForChild("Plot" .. number)
	 local prompt = button:WaitForChild("ProximityPrompt")

	prompt.ActionText = "Buy Upgrade 2"
	  prompt.ObjectText = "Cost: " .. cost .. " Coins"
	prompt.HoldDuration = 0
 
	prompt.Triggered:Connect(function(player)


		local stats = player:FindFirstChild("leaderstats")

	local coins = stats and stats:FindFirstChild("Coins")
		local income = stats and stats:FindFirstChild("IncomePerSecond")

		if plot:GetAttribute("OwnerUserId") ~= player.UserId then return end


				if plot:GetAttribute("BoughtUpgrade2") then return end
		if not plot:GetAttribute("BoughtDropper") then return end

		if not coins or not income or coins.Value < cost then return end

	        	coins.Value -= cost

		income.Value += incomeBonus
		plot:SetAttribute("BoughtUpgrade2", true)
	 end)
end