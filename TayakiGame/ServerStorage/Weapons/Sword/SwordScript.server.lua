local tool = script.Parent

local damage = 25
local swinging = false
local hit = {}

tool.Activated:Connect(function()
	if swinging then return end
	swinging = true
	table.clear(hit)

	local anim = Instance.new("StringValue")
	anim.Name = "toolanim"
	anim.Value = "Slash"
	anim.Parent = tool

	task.wait(0.5)
	swinging = false
end)

tool.Blade.Touched:Connect(function(part)
	if not swinging or part:IsDescendantOf(tool.Parent) then return end

	local humanoid = part.Parent:FindFirstChildWhichIsA("Humanoid")
	if not humanoid or hit[humanoid] then return end

	hit[humanoid] = true
	humanoid:TakeDamage(damage)
end)
