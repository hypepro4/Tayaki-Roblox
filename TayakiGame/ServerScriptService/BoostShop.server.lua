local ReplicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")

local boosts = require(ReplicatedStorage:WaitForChild("BoostPrices"))
local shop = workspace:WaitForChild("Shops"):WaitForChild("BoostShop")

local activeBoosts = {}

ReplicatedStorage:WaitForChild("BuyBoost").OnServerInvoke = function(player, kind)
	local cost = boosts.prices[kind]
	if not cost or player:DistanceFromCharacter(shop.Position) > 25 then return false end

	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Coins")
	local multiplier = stats and stats:FindFirstChild("CoinMultiplier")

	if not coins or coins.Value < cost then return false end
	if kind == "Coins" and not multiplier then return false end

	local humanoid
	if kind ~= "Coins" then
		local character = player.Character
		humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
		if not humanoid then return false end
	end

	activeBoosts[player] = activeBoosts[player] or {}
	if activeBoosts[player][kind] then return false end

	coins.Value -= cost
	activeBoosts[player][kind] = true

	local oldValue
	if kind == "Speed" then
		oldValue = humanoid.WalkSpeed
		humanoid.WalkSpeed += 10
	elseif kind == "Jump" then
		oldValue = humanoid.JumpHeight
		humanoid.JumpHeight += 10
	else
		oldValue = multiplier.Value
		multiplier.Value = 1.5
	end

	task.delay(boosts.duration, function()
		if kind == "Speed" then
			humanoid.WalkSpeed = oldValue
		elseif kind == "Jump" then
			humanoid.JumpHeight = oldValue
		else
			multiplier.Value = oldValue
		end

		if activeBoosts[player] then activeBoosts[player][kind] = nil end
	end)

	return true
end

players.PlayerRemoving:Connect(function(player)
	activeBoosts[player] = nil
end)
