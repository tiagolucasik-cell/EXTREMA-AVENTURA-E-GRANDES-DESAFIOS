-- Faixa do evento no topo da tela + céu vermelho na Lua de Sangue
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "EventoGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local faixa = Instance.new("Frame")
faixa.AnchorPoint = Vector2.new(0.5, 0)
faixa.Position = UDim2.new(0.5, 0, 0, 52)
faixa.Size = UDim2.fromOffset(380, 54)
faixa.BackgroundColor3 = Color3.fromRGB(30, 20, 50)
faixa.BackgroundTransparency = 0.15
faixa.Visible = false
faixa.Parent = gui
Instance.new("UICorner", faixa).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke")
stroke.Thickness = 3
stroke.Color = Color3.fromRGB(255, 200, 60)
stroke.Parent = faixa
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 200, 255))
grad.Parent = stroke

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -16, 0.55, 0)
titulo.Position = UDim2.fromOffset(8, 3)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.FredokaOne
titulo.TextScaled = true
titulo.TextColor3 = Color3.fromRGB(255, 230, 120)
titulo.Parent = faixa
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -16, 0.38, 0)
sub.Position = UDim2.new(0, 8, 0.58, 0)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.GothamBold
sub.TextScaled = true
sub.TextColor3 = Color3.new(1, 1, 1)
sub.Parent = faixa

-- lua de sangue: correção de cor própria (não mexe na iluminação dos outros scripts)
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "EventoCor"
cc.Parent = Lighting
local function lua(on)
	TweenService:Create(cc, TweenInfo.new(2), {
		TintColor = on and Color3.fromRGB(255, 170, 170) or Color3.new(1, 1, 1),
		Contrast = on and 0.1 or 0,
	}):Play()
end
-- eventos de terror: noite roxa e escura
local function noite(on)
	TweenService:Create(cc, TweenInfo.new(2), {
		TintColor = on and Color3.fromRGB(165, 140, 230) or Color3.new(1, 1, 1),
		Brightness = on and -0.12 or 0,
		Contrast = on and 0.2 or 0,
	}):Play()
end
workspace:GetAttributeChangedSignal("NoiteTerror"):Connect(function() noite(workspace:GetAttribute("NoiteTerror") == true) end)
if workspace:GetAttribute("NoiteTerror") then noite(true) end
workspace:GetAttributeChangedSignal("LuaDeSangue"):Connect(function() lua(workspace:GetAttribute("LuaDeSangue") == true) end)
if workspace:GetAttribute("LuaDeSangue") then lua(true) end

while true do
	local nome = workspace:GetAttribute("Evento")
	local fim = workspace:GetAttribute("EventoFim")
	if nome and fim then
		local rest = math.max(0, math.floor(fim - workspace:GetServerTimeNow()))
		faixa.Visible = true
		titulo.Text = "EVENTO: " .. nome
		sub.Text = string.format("%s  •  ⏱ %d:%02d", workspace:GetAttribute("EventoDesc") or "", rest // 60, rest % 60)
		grad.Rotation = (grad.Rotation + 12) % 360
	else
		faixa.Visible = false
	end
	task.wait(0.25)
end
