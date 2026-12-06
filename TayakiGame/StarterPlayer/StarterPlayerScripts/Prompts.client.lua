local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local template = ReplicatedStorage:WaitForChild("PromptTemplate")
local claimPlot = ReplicatedStorage:WaitForChild("ClaimPlot")
local plots = workspace:WaitForChild("TycoonPlots")
local dialog = playerGui:WaitForChild("ClaimDialog")

local shown = {}
local pendingPlot

ProximityPromptService.PromptShown:Connect(function(prompt)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end

	local billboard = template:Clone()
	billboard.Adornee = prompt.Parent
	billboard.Back.Action.Text = prompt.ActionText
	billboard.Back.Object.Text = prompt.ObjectText
	billboard.Key.Activated:Connect(function()
		prompt:InputHoldBegin()
		prompt:InputHoldEnd()
	end)
	billboard.Parent = playerGui
	shown[prompt] = billboard
end)

ProximityPromptService.PromptHidden:Connect(function(prompt)
	if shown[prompt] then
		shown[prompt]:Destroy()
		shown[prompt] = nil
	end

	if prompt.Parent == pendingPlot then dialog.Enabled = false end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Parent.Parent ~= plots then return end
	pendingPlot = prompt.Parent
	dialog.Enabled = true
end)

dialog.Box.Yes.Activated:Connect(function()
	dialog.Enabled = false
	claimPlot:FireServer(pendingPlot)
end)

dialog.Box.No.Activated:Connect(function()
	dialog.Enabled = false
end)
