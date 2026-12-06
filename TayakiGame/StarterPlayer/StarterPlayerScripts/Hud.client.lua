local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD")
local stats = player:WaitForChild("leaderstats")
local coins = stats:WaitForChild("Coins")
local income = stats:WaitForChild("IncomePerSecond")
local multiplier = stats:WaitForChild("CoinMultiplier")
local plots = workspace:WaitForChild("TycoonPlots")
local music = SoundService:WaitForChild("BackgroundMusic")

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local function commas(number)
	local formatted = tostring(number):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return formatted
end

-- coins
local function showCoins()
	hud.CoinBar.Amount.Text = commas(coins.Value)
end

coins.Changed:Connect(showCoins)
showCoins()

-- income per second: passive income plus droppers on your plot, times any coin boost
local function showIncome()
	local dropIncome = 0
	for _, plot in plots:GetChildren() do
		if plot:GetAttribute("OwnerUserId") == player.UserId then dropIncome = plot:GetAttribute("DropIncome") end
	end

	local total = math.floor((income.Value + dropIncome) * multiplier.Value)
	hud.IncomeBar.Amount.Text = commas(total) .. "/s"
end

income.Changed:Connect(showIncome)
multiplier.Changed:Connect(showIncome)
for _, plot in plots:GetChildren() do
	plot.AttributeChanged:Connect(showIncome)
end
showIncome()

-- music
hud.Music.Activated:Connect(function()
	music.Playing = not music.Playing
	hud.Music.Label.Text = music.Playing and "STOP" or "PLAY"
end)

-- hotbar
local slots = {}
local order = {}

local function refresh()
	local character = player.Character
	local tools = {}

	for _, container in {player:FindFirstChild("Backpack"), character} do
		for _, tool in container:GetChildren() do
			if tool:IsA("Tool") then tools[tool.Name] = tool end
		end
	end

	for name in tools do
		if not table.find(order, name) then table.insert(order, name) end
	end

	for slot = 1, 3 do
		local button = hud.Hotbar["Slot" .. slot]
		local tool = tools[order[slot]]
		local equipped = tool and tool.Parent == character

		slots[slot] = tool
		button.ToolName.Text = tool and tool.Name or ""
		button.UIScale.Scale = equipped and 1.15 or 1
		button.ImageColor3 = equipped and Color3.new(1, 1, 1) or Color3.fromRGB(190, 190, 190)
	end
end

local function toggle(slot)
	local tool = slots[slot]
	local humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
	if not tool or not humanoid then return end

	if tool.Parent == player.Character then
		humanoid:UnequipTools()
	else
		humanoid:EquipTool(tool)
	end
end

for slot = 1, 3 do
	hud.Hotbar["Slot" .. slot].Activated:Connect(function()
		toggle(slot)
	end)
end

local keys = {[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3}

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not keys[input.KeyCode] then return end
	toggle(keys[input.KeyCode])
end)

local function watch(character)
	local backpack = player:WaitForChild("Backpack")
	character.ChildAdded:Connect(refresh)
	character.ChildRemoved:Connect(refresh)
	backpack.ChildAdded:Connect(refresh)
	backpack.ChildRemoved:Connect(refresh)
	refresh()
end

player.CharacterAdded:Connect(watch)
if player.Character then watch(player.Character) end
