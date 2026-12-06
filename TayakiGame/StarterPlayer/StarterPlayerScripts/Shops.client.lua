local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local anchors = workspace:WaitForChild("Shops")
local boosts = require(ReplicatedStorage:WaitForChild("BoostPrices"))

local function commas(number)
	local formatted = tostring(number):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return formatted
end

local shops = {
	{name = "WeaponShop", remote = "BuyWeapon", bought = "Owned", prices = require(ReplicatedStorage:WaitForChild("WeaponPrices"))},
	{name = "BoostShop", remote = "BuyBoost", bought = "Active", resetAfter = boosts.duration, prices = boosts.prices},
}

for _, shop in shops do
	local gui = playerGui:WaitForChild(shop.name)
	local prompt = anchors:WaitForChild(shop.name):WaitForChild("ProximityPrompt")
	local remote = ReplicatedStorage:WaitForChild(shop.remote)
	local main = gui.Main

	prompt.PromptHidden:Connect(function()
		gui.Enabled = false
	end)

	prompt.Triggered:Connect(function()
		gui.Enabled = true
	end)

	main.Exit.Activated:Connect(function()
		gui.Enabled = false
	end)

	for name, price in shop.prices do
		local item = main.Content[name]
		item.PriceRow.Price.Text = commas(price)

		item.Buy.Activated:Connect(function()
			if not remote:InvokeServer(name) then return end
			item.Buy.Label.Text = shop.bought

			if shop.resetAfter then
				task.delay(shop.resetAfter, function()
					item.Buy.Label.Text = "BUY"
				end)
			end
		end)
	end
end
