local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local weapons = ServerStorage:WaitForChild("Weapons")
local prices = require(ReplicatedStorage:WaitForChild("WeaponPrices"))
local shop = workspace:WaitForChild("Shops"):WaitForChild("WeaponShop")

ReplicatedStorage:WaitForChild("BuyWeapon").OnServerInvoke = function(player, name)
	local price = prices[name]
	if not price or player:DistanceFromCharacter(shop.Position) > 25 then return false end
	if player.StarterGear:FindFirstChild(name) then return true end

	local coins = player.leaderstats.Coins
	if coins.Value < price then return false end

	coins.Value -= price
	weapons[name]:Clone().Parent = player.Backpack
	weapons[name]:Clone().Parent = player.StarterGear
	return true
end
