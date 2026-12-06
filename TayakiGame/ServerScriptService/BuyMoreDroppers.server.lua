local buttons = workspace:WaitForChild("TycoonButtons")
local plots = workspace:WaitForChild("TycoonPlots")

local costs = {[3] = 75, [4] = 200, [5] = 500}

for number = 1, 4 do
	local plot = plots:WaitForChild("Plot" .. number)

	for upgrade, cost in costs do
		local key = "BoughtUpgrade" .. upgrade
		local needs = "BoughtUpgrade" .. (upgrade - 1)
		local prompt = buttons:WaitForChild("Plot" .. number .. "Upgrade" .. upgrade .. "Button"):WaitForChild("ProximityPrompt")

		prompt.ActionText = "Buy Upgrade " .. upgrade
		prompt.ObjectText = "Cost: " .. cost .. " Coins"

		prompt.Triggered:Connect(function(player)
			if plot:GetAttribute("OwnerUserId") ~= player.UserId then return end
			if plot:GetAttribute(key) or not plot:GetAttribute(needs) then return end

			local coins = player.leaderstats.Coins
			if coins.Value < cost then return end

			coins.Value -= cost
			plot:SetAttribute(key, true)
		end)
	end

	plot:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		if plot:GetAttribute("OwnerUserId") then return end

		for upgrade in costs do
			plot:SetAttribute("BoughtUpgrade" .. upgrade, nil)
		end
	end)
end
