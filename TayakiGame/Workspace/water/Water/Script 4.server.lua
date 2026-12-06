local animatedTexture = true
local c = 0 
local c2 = 0
local i = .05
local i2 = .01
local rs = game:GetService("RunService")

if animatedTexture then
	while true do
		wait()
		for i,v in pairs (script.Parent:GetDescendants()) do
			if v:IsA("Texture") then
				v.OffsetStudsU = c
				v.OffsetStudsV = c2
			end
		end
		c = c + i
		c2 = c2 + i2
	end
end