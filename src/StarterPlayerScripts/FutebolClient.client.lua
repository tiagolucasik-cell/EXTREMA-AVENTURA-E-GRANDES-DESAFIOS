-- Futebol (cliente): chutar, passar, seta na bola e comemoração
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Futebol")
local ctx = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("FutebolContext")
local acoes = { chute = ctx:WaitForChild("Chute"), passe = ctx:WaitForChild("Passe") }

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local gui = new("ScreenGui", { Name = "FutebolGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 15 }, player:WaitForChild("PlayerGui"))
local bSair = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 64), Size = UDim2.fromOffset(90, 34), BackgroundColor3 = Color3.fromRGB(190, 55, 55), Text = "Sair", Font = Enum.Font.FredokaOne, TextSize = 18, TextColor3 = Color3.new(1, 1, 1) }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, bSair)
bSair.Activated:Connect(function() remote:FireServer("sair") end)

local dica = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(0.5, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(15, 18, 32), BackgroundTransparency = 0.35, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = Color3.new(1, 1, 1) }, gui)
new("UISizeConstraint", { MaxSize = Vector2.new(470, 32) }, dica)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, dica)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, dica)

local function botaoToque(texto, pos, tam, cor, acao)
	local b = new("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = pos, Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = cor, BackgroundTransparency = 0.2, Text = texto, Font = Enum.Font.FredokaOne, TextSize = 17, TextColor3 = Color3.new(1, 1, 1) }, gui)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, b)
	new("InputBinding", { Name = "Toque", UIButton = b }, acao)
	return b
end
-- ao lado do botão de pular do celular
local bChute = botaoToque("CHUTE", UDim2.new(1, -120, 1, -36), 84, Color3.fromRGB(235, 90, 40), acoes.chute)
local bPasse = botaoToque("PASSE", UDim2.new(1, -120, 1, -130), 66, Color3.fromRGB(60, 160, 90), acoes.passe)
local function porDispositivo()
	local tipo = UserInputService.PreferredInput
	local toque = tipo == Enum.PreferredInput.Touch
	bChute.Visible, bPasse.Visible, dica.Visible = toque, toque, not toque
	dica.Text = tipo == Enum.PreferredInput.Gamepad and "X: chutar   •   Y: passar   •   mire com a câmera"
		or "Clique ou F: chutar   •   E: passar   •   mire com a câmera"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(porDispositivo)
porDispositivo()

for nome, acao in acoes do
	acao.Pressed:Connect(function()
		local dir = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if dir.Magnitude > 0.01 then remote:FireServer(nome, dir.Unit) end
	end)
end

-- seta flutuando sobre a bola
local bola = workspace:WaitForChild("Futebol"):WaitForChild("Bola")
local seta = new("BillboardGui", { Name = "Seta", Adornee = bola, Size = UDim2.fromOffset(30, 30), StudsOffsetWorldSpace = Vector3.new(0, 4, 0), AlwaysOnTop = true, Enabled = false, ResetOnSpawn = false }, player.PlayerGui)
new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "▼", TextScaled = true, TextColor3 = Color3.fromRGB(255, 230, 60), TextStrokeTransparency = 0 }, seta)

remote.OnClientEvent:Connect(function(tipo, pos, cor)
	if tipo == "chute" then
		local p = new("Part", { Shape = Enum.PartType.Ball, Size = Vector3.one * 2, Position = pos, Color = Color3.new(1, 1, 1), Material = Enum.Material.Neon, Transparency = 0.4, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, workspace)
		TweenService:Create(p, TweenInfo.new(0.3), { Size = Vector3.one * 8, Transparency = 1 }):Play()
		Debris:AddItem(p, 0.4)
	elseif tipo == "gol" then
		local at = new("Attachment", { WorldPosition = pos + Vector3.new(0, 4, 0) }, workspace.Terrain)
		local e = new("ParticleEmitter", { Color = ColorSequence.new(cor, Color3.fromRGB(255, 240, 120)), Size = NumberSequence.new(1.2, 0.3), Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(25, 50), SpreadAngle = Vector2.new(70, 70), Acceleration = Vector3.new(0, -50, 0), LightEmission = 0.6, Enabled = false }, at)
		e:Emit(150)
		Debris:AddItem(at, 3)
	end
end)

local function porModo()
	local on = player:GetAttribute("Modo") == "Futebol"
	gui.Enabled, ctx.Enabled, seta.Enabled = on, on, on
end
player:GetAttributeChangedSignal("Modo"):Connect(porModo)
porModo()
