local mouse = game:GetService("Players").LocalPlayer:GetMouse()
local tool = script.Parent

tool.Activated:Connect(function()
	tool.Shoot:FireServer(mouse.Hit.Position)
end)
