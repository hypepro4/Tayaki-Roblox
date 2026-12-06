local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")

local plots = workspace:WaitForChild("TycoonPlots")
local buttons = workspace:WaitForChild("TycoonButtons")
local factories = workspace:WaitForChild("Factories")
local templates = ServerStorage:WaitForChild("Droppers")
local tayaki = ServerStorage:WaitForChild("TayakiDrop")

local beltSpeed = 8

local function runDropper(factory, template)
	local dropper = template:Clone()
	local point = dropper:FindFirstChild("DropPoint", true)
	local base = CFrame.new(point.WorldPosition.X, template:GetAttribute("BottomY"), point.WorldPosition.Z)
	local spot = factory["Spot" .. template:GetAttribute("Spot")]
	dropper:PivotTo(spot.CFrame * base:ToObjectSpace(dropper:GetPivot()))
	dropper.Parent = factory

	while dropper.Parent do
		local drop = tayaki:Clone()
		drop:PivotTo(CFrame.new(point.WorldPosition))
		drop:SetAttribute("Value", template:GetAttribute("DropValue"))
		drop.Parent = factory
		drop.PrimaryPart:SetNetworkOwner(nil)
		Debris:AddItem(drop, 20)

		task.wait(template:GetAttribute("DropRate"))
	end
end

for number = 1, 4 do
	local plot = plots:WaitForChild("Plot" .. number)
	local factory = factories:WaitForChild("Plot" .. number)

	factory.Conveyor.AssemblyLinearVelocity = Vector3.new(beltSpeed, 0, 0)

	factory.Collector.Touched:Connect(function(hit)
		local value = hit.Parent:GetAttribute("Value")
		if not value then return end
		hit.Parent:Destroy()

		local owner = plot:GetAttribute("OwnerUserId")
		local player = owner and Players:GetPlayerByUserId(owner)
		if not player then return end

		local stats = player.leaderstats
		stats.Coins.Value += math.floor(value * stats.CoinMultiplier.Value)
	end)

	local order = templates:GetChildren()
	table.sort(order, function(a, b) return a:GetAttribute("Spot") < b:GetAttribute("Spot") end)

	local buttonFor = {}
	for _, template in order do
		buttonFor[template] = buttons:WaitForChild("Plot" .. number .. template:GetAttribute("Button"))
	end

	-- only the next unbought dropper's button is shown
	local function updateButtons()
		for index, template in order do
			local previous = order[index - 1]
			local ready = not previous or plot:GetAttribute(previous:GetAttribute("Unlock")) == true
			local shown = ready and not plot:GetAttribute(template:GetAttribute("Unlock"))
			local button = buttonFor[template]

			button.Transparency = shown and 0 or 1
			button.CanCollide = shown
			button.CanQuery = shown
			button.ProximityPrompt.Enabled = shown
		end
	end

	-- coins per second from bought droppers, shown on the income counter
	local function updateIncome()
		local total = 0
		for _, template in order do
			if plot:GetAttribute(template:GetAttribute("Unlock")) then
				total += template:GetAttribute("DropValue") / template:GetAttribute("DropRate")
			end
		end
		plot:SetAttribute("DropIncome", total)
	end

	for _, template in order do
		local unlock = template:GetAttribute("Unlock")

		plot:GetAttributeChangedSignal(unlock):Connect(function()
			local bought = plot:GetAttribute(unlock) == true
			local current = factory:FindFirstChild(template.Name)

			updateButtons()
			updateIncome()

			if bought and not current then
				task.spawn(runDropper, factory, template)
			elseif not bought and current then
				current:Destroy()
			end
		end)
	end

	updateButtons()
	updateIncome()
end
