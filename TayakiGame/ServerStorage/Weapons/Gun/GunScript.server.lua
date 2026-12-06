local Debris = game:GetService("Debris")

local tool = script.Parent
local muzzle = tool.Body.Muzzle

local damage = 20
local range = 200
local cooldown = 0.35
local lastShot = 0

tool.Shoot.OnServerEvent:Connect(function(player, target)
	local character = tool.Parent
	if character ~= player.Character or typeof(target) ~= "Vector3" then return end
	if os.clock() - lastShot < cooldown then return end
	lastShot = os.clock()

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}

	local origin = muzzle.WorldPosition
	local direction = (target - origin).Unit * range
	local result = workspace:Raycast(origin, direction, params)
	local finish = result and result.Position or origin + direction

	local model = result and result.Instance:FindFirstAncestorOfClass("Model")
	local humanoid = model and model:FindFirstChildWhichIsA("Humanoid")
	if humanoid then humanoid:TakeDamage(damage) end

	local length = (finish - origin).Magnitude
	local tracer = Instance.new("Part")
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.CanQuery = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = Color3.fromRGB(255, 220, 120)
	tracer.Size = Vector3.new(0.1, 0.1, length)
	tracer.CFrame = CFrame.lookAt(origin, finish) * CFrame.new(0, 0, -length / 2)
	tracer.Parent = workspace
	Debris:AddItem(tracer, 0.05)
end)
