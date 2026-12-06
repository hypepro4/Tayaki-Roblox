local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local tutorial = playerGui:WaitForChild("Tutorial")
local hud = playerGui:WaitForChild("HUD")
local plots = workspace:WaitForChild("TycoonPlots")
local buttons = workspace:WaitForChild("TycoonButtons")
local box = tutorial.Box

local highlight = Instance.new("Highlight")
highlight.FillColor = Color3.fromRGB(255, 220, 60)
highlight.OutlineColor = Color3.new(1, 1, 1)
highlight.FillTransparency = 0.3
highlight.Enabled = false
highlight.Parent = workspace

-- a highlight with no adornee lights up its parent, so switch it off instead
local function glow(target)
	highlight.Adornee = target
	highlight.Enabled = target ~= nil
end

-- bumped on every play/skip so an older run knows to stop
local run = 0

local function myPlot()
	for _, plot in plots:GetChildren() do
		if plot:GetAttribute("OwnerUserId") == player.UserId then return plot end
	end
end

local function nearestFreePlot()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local best, bestDistance

	for _, plot in plots:GetChildren() do
		if not plot:GetAttribute("OwnerUserId") and root then
			local distance = (plot.Position - root.Position).Magnitude
			if not best or distance < bestDistance then best, bestDistance = plot, distance end
		end
	end
	return best
end

local function say(message, needsOk)
	box.Message.Text = message
	box.Ok.Visible = needsOk
	if needsOk then box.Ok.Activated:Wait() end
end

local function play()
	run += 1
	local id = run
	tutorial.Enabled = true

	say("Hey, welcome to Tayaki Tycoon! I'll show you how to get started.", true)
	if id ~= run then return end

	if not myPlot() then
		say("First, claim a plot! Walk to the glowing pad, press E and pick YES.", false)
		repeat
			glow(nearestFreePlot())
			task.wait(0.25)
		until id ~= run or myPlot()
		if id ~= run then return end
	end

	local plot = myPlot()
	if not plot:GetAttribute("BoughtDropper") then
		glow(buttons[plot.Name .. "Button"])
		say("This plot is yours! You get coins every second. When you have 10, press E on the glowing button to buy your first dropper.", false)
		repeat task.wait(0.25) until id ~= run or plot:GetAttribute("BoughtDropper")
		if id ~= run then return end
	end

	glow(nil)
	say("Awesome! Your dropper makes Tayaki that ride the belt and pay you coins. Keep buying upgrades and visit the Boost and Weapon shops!", true)
	if id ~= run then return end

	tutorial.Enabled = false
end

local function stop()
	run += 1
	glow(nil)
	tutorial.Enabled = false
end

box.Skip.Activated:Connect(stop)

hud.Info.Activated:Connect(function()
	task.spawn(play)
end)

task.spawn(play)
