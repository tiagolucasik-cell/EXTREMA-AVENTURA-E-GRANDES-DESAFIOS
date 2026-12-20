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

local CENTRO = Vector3.new(-450, 0, -455)
local RAIO = 135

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
	ClockTime = 0.3, Brightness = 0.6, Ambient = Color3.fromRGB(42, 40, 54), OutdoorAmbient = Color3.fromRGB(34, 34, 50),
	atmDensity = 0.35, atmColor = Color3.fromRGB(40, 45, 60), atmDecay = Color3.fromRGB(20, 20, 30), atmHaze = 2.5,
	ccSat = -0.35, ccTint = Color3.fromRGB(200, 215, 255),
}

local BUEIRO = table.clone(TERROR) -- embaixo da mansão: névoa verde fina, para enxergar as criaturas de longe
BUEIRO.Ambient, BUEIRO.OutdoorAmbient = Color3.fromRGB(58, 74, 54), Color3.fromRGB(58, 74, 54)
BUEIRO.atmDensity, BUEIRO.atmHaze, BUEIRO.ccSat = 0.12, 0.6, -0.1
BUEIRO.ccTint = Color3.fromRGB(225, 255, 225)

local LABIRINTO = table.clone(TERROR) -- um pouco mais claro, para dar para achar o caminho
LABIRINTO.Ambient = Color3.fromRGB(40, 38, 54)
LABIRINTO.atmDensity = 0.3

local PRESIDIO = table.clone(LABIRINTO) -- noite de fuga: escuro, mas com cor
PRESIDIO.Ambient, PRESIDIO.Brightness = Color3.fromRGB(105, 108, 130), 1
PRESIDIO.atmDensity, PRESIDIO.atmHaze = 0.12, 0.5
PRESIDIO.ccSat = 0
PRESIDIO.ccTint = Color3.fromRGB(255, 250, 240)

local OBBY = table.clone(PRESIDIO) -- etapas de pulo: amanhecer claro, para enxergar onde pisar
OBBY.ClockTime, OBBY.Brightness = 6.6, 2
OBBY.Ambient, OBBY.OutdoorAmbient = Color3.fromRGB(125, 120, 135), Color3.fromRGB(150, 140, 150)
OBBY.atmDensity, OBBY.atmHaze = 0.25, 1
OBBY.atmColor, OBBY.atmDecay = Color3.fromRGB(220, 190, 190), Color3.fromRGB(150, 110, 120)

local CEMITERIO = table.clone(PRESIDIO) -- noite de lua esverdeada, clara o bastante para ver as flechas
CEMITERIO.ClockTime, CEMITERIO.Brightness = 0, 1.6
CEMITERIO.Ambient, CEMITERIO.OutdoorAmbient = Color3.fromRGB(84, 96, 112), Color3.fromRGB(84, 100, 116)
CEMITERIO.atmDensity, CEMITERIO.atmHaze = 0.3, 1.6
CEMITERIO.atmColor, CEMITERIO.atmDecay = Color3.fromRGB(90, 125, 120), Color3.fromRGB(40, 60, 64)
CEMITERIO.ccTint = Color3.fromRGB(226, 242, 240)

local function apply(set, time)
	local info = TweenInfo.new(time or 1.5)
	TweenService:Create(Lighting, info, { ClockTime = set.ClockTime, Brightness = set.Brightness, Ambient = set.Ambient, OutdoorAmbient = set.OutdoorAmbient }):Play()
	if atm then TweenService:Create(atm, info, { Density = set.atmDensity, Color = set.atmColor, Decay = set.atmDecay, Haze = set.atmHaze }):Play() end
	if cc then TweenService:Create(cc, info, { Saturation = set.ccSat, TintColor = set.ccTint }):Play() end
end

local inside = nil
task.spawn(function()
	while true do
		task.wait(0.4)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local now = nil
		if root then
			local d = (root.Position - CENTRO) * Vector3.new(1, 0, 1)
			if player:GetAttribute("Modo") == "Labirinto" then
				now = LABIRINTO
			elseif player:GetAttribute("Modo") == "Arena" then
				now = CEMITERIO
			elseif player:GetAttribute("Modo") == "Presidio" then
				now = (player:GetAttribute("PresidioEtapa") or 1) >= 2 and OBBY or PRESIDIO
			elseif player:GetAttribute("Modo") == "Terror" or math.abs(d.X) < RAIO and math.abs(d.Z) < RAIO then
				now = root.Position.Y < -28 and BUEIRO or TERROR
			end
		end
		-- a história mexe na câmera; só aplica pelo personagem
		if now ~= inside then
			inside = now
			apply(inside or normal)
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
	local modo = player:GetAttribute("Modo")
	local chased = player:GetAttribute("Perseguido") == true and (modo == "Terror" or modo == "Labirinto" or modo == "Presidio")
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

-- cara de cada bicho: { pele, boca, texto }
local CARAS = {
	formiga = { Color3.fromRGB(70, 15, 10), Color3.fromRGB(230, 110, 130), "🐜" },
	Formiguinha = { Color3.fromRGB(70, 15, 10), Color3.fromRGB(230, 110, 130), "🐜" },
	Olho = { Color3.fromRGB(245, 225, 225), Color3.fromRGB(120, 0, 20), "👁️" },
	Bruxinha = { Color3.fromRGB(90, 150, 60), Color3.fromRGB(40, 0, 50), "🧙" },
	Fantasminha = { Color3.fromRGB(225, 235, 255), Color3.fromRGB(10, 10, 25), "👻" },
	Abobora = { Color3.fromRGB(230, 110, 15), Color3.fromRGB(255, 220, 60), "🎃" },
	Sombra67 = { Color3.fromRGB(18, 16, 26), Color3.fromRGB(120, 0, 10), "67" },
	Jacare = { Color3.fromRGB(160, 175, 130), Color3.fromRGB(120, 20, 25), "🐊" },
	Rato = { Color3.fromRGB(80, 68, 62), Color3.fromRGB(60, 10, 15), "🐀" },
	Tentaculo = { Color3.fromRGB(130, 45, 115), Color3.fromRGB(40, 0, 40), "🐙" },
	Boneco = { Color3.fromRGB(244, 232, 222), Color3.fromRGB(60, 6, 14), "🔪" },
	Boneca = { Color3.fromRGB(250, 225, 215), Color3.fromRGB(150, 22, 44), "🎀" },
	Armadilha = { Color3.fromRGB(120, 112, 118), Color3.fromRGB(30, 10, 14), "⚠️" },
	Mae = { Color3.fromRGB(96, 130, 70), Color3.fromRGB(70, 5, 20), "👁️" },
}
local PADRAO = { Color3.fromRGB(200, 215, 230), Color3.fromRGB(15, 0, 0), "67" }
susto.OnClientEvent:Connect(function(tipo, curto)
	local cara = CARAS[tipo] or PADRAO
	face.BackgroundColor3 = cara[1]
	mouth.BackgroundColor3 = cara[2]
	num.Text = cara[3]
	scare.Visible = true
	face.Size = UDim2.fromScale(0.2, 0.2)
	TweenService:Create(face, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1.1, 1.1) }):Play()
	local t0 = os.clock()
	while os.clock() - t0 < (curto and 0.7 or 1.4) do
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
