local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")



		local plots = workspace:WaitForChild("TycoonPlots")

	local owners = {}
local claims = {}

				for number = 1, 4 do


	local plot = plots:WaitForChild("Plot" .. number)


	local prompt = plot:FindFirstChildWhichIsA("ProximityPrompt", true)


	if prompt then
		prompt.Enabled = true
		prompt.ActionText = "Claim Plot"
			prompt.ObjectText = "Unclaimed Plot"
		prompt.HoldDuration = 0
			prompt.MaxActivationDistance = 15
		prompt.RequiresLineOfSight = false
	
		claims[plot] = function(player)
			if owners[plot] then return end

			for _, owner in pairs(owners) do
				if owner == player then return end
		end

			owners[plot] = player


					plot:SetAttribute("OwnerUserId", player.UserId)
			prompt.Enabled = false
		end
	end
end

ReplicatedStorage:WaitForChild("ClaimPlot").OnServerEvent:Connect(function(player, plot)
	local claim = claims[plot]
	if not claim or player:DistanceFromCharacter(plot.Position) > 20 then return end
	claim(player)
end)

Players.PlayerRemoving:Connect(function(player)


						for plot, owner in pairs(owners) do
		if owner == player then

			owners[plot] = nil
			plot:SetAttribute("OwnerUserId", nil)
				plot:SetAttribute("BoughtDropper", nil)
					plot:SetAttribute("BoughtUpgrade2", nil)

			local prompt = plot:FindFirstChildWhichIsA("ProximityPrompt", true)

			if prompt then prompt.Enabled = true end
		 end
	end
end)