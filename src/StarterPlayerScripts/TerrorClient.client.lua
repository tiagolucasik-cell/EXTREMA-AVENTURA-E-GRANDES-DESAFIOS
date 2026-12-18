-- Terror (cliente): clima sombrio na área da mansão, velas piscando,
-- vinheta de perseguição e o susto quando o 67 te pega.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")

local CENTRO = Vector3.new(-450, 0, -440)
local RAIO = 125

---------------------------------------------------------------- clima
local atm = Lighting:FindFirstChildOfClass("Atmosphere")
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local normal = {
	ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	atmDensity = atm and atm.Density, atmColor = atm and atm.Color, atmDecay = atm and atm.Decay, atmHaze = atm and atm.Haze,
	ccSat = cc and cc.Saturation, ccTint = cc and cc.TintColor,
}
local TERROR = {
	ClockTime = 0.3, Brightness = 0.6, Ambient = Color3.fromRGB(8, 8, 14), OutdoorAmbient = Color3.fromRGB(25, 25, 40),
	atmDensity = 0.55, atmColor = Color3.fromRGB(40, 45, 60), atmDecay = Color3.fromRGB(20, 20, 30), atmHaze = 2.5,
	ccSat = -0.35, ccTint = Color3.fromRGB(200, 215, 255),
}

local function apply(set, time)
	local info = TweenInfo.new(time or 1.5)
	TweenService:Create(Lighting, info, { ClockTime = set.ClockTime, Brightness = set.Brightness, Ambient = set.Ambient, OutdoorAmbient = set.OutdoorAmbient }):Play()
	if atm then TweenService:Create(atm, info, { Density = set.atmDensity, Color = set.atmColor, Decay = set.atmDecay, Haze = set.atmHaze }):Play() end
	if cc then TweenService:Create(cc, info, { Saturation = set.ccSat, TintColor = set.ccTint }):Play() end
end

local inside = false
task.spawn(function()
	while true do
		task.wait(0.4)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local now = false
		if root then
			local d = (root.Position - CENTRO) * Vector3.new(1, 0, 1)
			now = math.abs(d.X) < RAIO and math.abs(d.Z) < RAIO
		end
		-- a história mexe na câmera; só aplica pelo personagem
		if now ~= inside then
			inside = now
			apply(inside and TERROR or normal)
		end
	end
end)

-- velas piscando
local velas = workspace:WaitForChild("Mansao"):WaitForChild("Velas")
local lights = {}
for _, d in velas:GetDescendants() do
	if d:IsA("PointLight") then table.insert(lights, { light = d, base = d.Brightness }) end
end
RunService.Heartbeat:Connect(function()
	if not inside then return end
	for _, l in lights do
		l.light.Brightness = l.base * (0.6 + math.random() * 0.6)
	end
end)

---------------------------------------------------------------- vinheta de perseguição
local gui = Instance.new("ScreenGui")
gui.Name = "TerrorGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 60
gui.Parent = player:WaitForChild("PlayerGui")

local vignette = Instance.new("Frame")
vignette.Size = UDim2.fromScale(1, 1)
vignette.BackgroundTransparency = 1
vignette.Parent = gui
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(200, 0, 0)
stroke.Thickness = 0
stroke.Transparency = 0.3
stroke.Parent = vignette

RunService.RenderStepped:Connect(function()
	local chased = player:GetAttribute("Perseguido") == true and player:GetAttribute("Modo") == "Terror"
	if chased then
		local beat = (math.sin(os.clock() * 9) + 1) / 2
		stroke.Thickness = 30 + beat * 40
		camera.CFrame *= CFrame.Angles((math.random() - 0.5) * 0.004, (math.random() - 0.5) * 0.004, 0)
	else
		stroke.Thickness = 0
	end
end)

---------------------------------------------------------------- SUSTO
local scare = Instance.new("Frame")
scare.Size = UDim2.fromScale(1, 1)
scare.BackgroundColor3 = Color3.new(0, 0, 0)
scare.Visible = false
scare.ZIndex = 10
scare.Parent = gui

local face = Instance.new("Frame")
face.AnchorPoint = Vector2.new(0.5, 0.5)
face.Position = UDim2.fromScale(0.5, 0.5)
face.Size = UDim2.fromScale(0.9, 0.9)
face.BackgroundColor3 = Color3.fromRGB(200, 215, 230)
face.ZIndex = 11
face.Parent = scare
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio = 0.85
ratio.Parent = face
local round = Instance.new("UICorner")
round.CornerRadius = UDim.new(0.3, 0)
round.Parent = face

local function feature(pos, size, color, z)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = color
	f.ZIndex = z or 12
	f.Parent = face
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	return f
end
feature(UDim2.fromScale(0.3, 0.35), UDim2.fromScale(0.26, 0.22), Color3.new(0, 0, 0))
feature(UDim2.fromScale(0.7, 0.35), UDim2.fromScale(0.26, 0.22), Color3.new(0, 0, 0))
local eyeL = feature(UDim2.fromScale(0.3, 0.36), UDim2.fromScale(0.08, 0.07), Color3.fromRGB(255, 0, 0), 13)
local eyeR = feature(UDim2.fromScale(0.7, 0.36), UDim2.fromScale(0.08, 0.07), Color3.fromRGB(255, 0, 0), 13)
local mouth = feature(UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.5, 0.3), Color3.fromRGB(15, 0, 0))
mouth:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.2, 0)
for i = 0, 6 do
	local tooth = Instance.new("Frame")
	tooth.AnchorPoint = Vector2.new(0.5, 0)
	tooth.Position = UDim2.fromScale(0.08 + i * 0.14, 0)
	tooth.Size = UDim2.fromScale(0.09, 0.25)
	tooth.BackgroundColor3 = Color3.fromRGB(235, 230, 210)
	tooth.Rotation = 45
	tooth.ZIndex = 14
	tooth.Parent = mouth
end
local num = Instance.new("TextLabel")
num.AnchorPoint = Vector2.new(0.5, 0.5)
num.Position = UDim2.fromScale(0.5, 0.1)
num.Size = UDim2.fromScale(0.6, 0.18)
num.BackgroundTransparency = 1
num.Text = "67"
num.TextColor3 = Color3.fromRGB(200, 0, 0)
num.Font = Enum.Font.Creepster
num.TextScaled = true
num.ZIndex = 15
num.Parent = face

local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
flash.BackgroundTransparency = 1
flash.ZIndex = 20
flash.Parent = scare

susto.OnClientEvent:Connect(function(tipo)
	local ant = tipo == "formiga"
	face.BackgroundColor3 = ant and Color3.fromRGB(70, 15, 10) or Color3.fromRGB(200, 215, 230)
	mouth.BackgroundColor3 = ant and Color3.fromRGB(230, 110, 130) or Color3.fromRGB(15, 0, 0)
	num.Text = ant and "🐜" or "67"
	scare.Visible = true
	face.Size = UDim2.fromScale(0.2, 0.2)
	TweenService:Create(face, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1.1, 1.1) }):Play()
	local t0 = os.clock()
	while os.clock() - t0 < 1.4 do
		face.Position = UDim2.new(0.5, math.random(-25, 25), 0.5, math.random(-25, 25))
		face.Rotation = math.random(-6, 6)
		local s = 0.07 + math.random() * 0.04
		eyeL.Size = UDim2.fromScale(s, s)
		eyeR.Size = UDim2.fromScale(s, s)
		flash.BackgroundTransparency = math.random() < 0.3 and 0.5 or 1
		task.wait(0.03)
	end
	TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
	scare.Visible = false
end)
