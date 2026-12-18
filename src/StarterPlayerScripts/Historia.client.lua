-- HISTÓRIA: cena de abertura na primeira vez que o jogador entra (e pelo botão 📖)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Historia")

local CENAS = {
	{ de = Vector3.new(70, 45, 95), para = Vector3.new(40, 30, 70), olhar = Vector3.new(0, 8, -20),
		texto = "Ano 2067. Na pacata Vila Aventura, todos viviam felizes com seus Lanchinhos Malucos: doces, salgados e bebidas que ganharam vida..." },
	{ de = Vector3.new(-60, 50, -250), para = Vector3.new(60, 40, -260), olhar = Vector3.new(0, 4, -360),
		texto = "...até que o terrível SEU 67, um cientista maluco de 67 ANOS, invadiu a vila!" },
	{ de = Vector3.new(-320, 45, 80), para = Vector3.new(-350, 30, 60), olhar = Vector3.new(-400, 4, 0),
		texto = "Com sua bengala tecnológica, ele transformou os moradores em ZUMBIS e se escondeu na Arena." },
	{ de = Vector3.new(420, 55, -190), para = Vector3.new(580, 45, -190), olhar = Vector3.new(500, 0, 0),
		texto = "Só os mais corajosos podem detê-lo: vença corridas, junte moedas e fique cada vez mais forte." },
	{ de = Vector3.new(0, 26, 40), para = Vector3.new(0, 28, 10), olhar = Vector3.new(0, 28, -45),
		texto = "Proteja sua casa, colecione lanchinhos e derrote o SEU 67. Sua EXTREMA AVENTURA começa AGORA!" },
}
local TEMPO_CENA = 6

---------------------------------------------------------------- UI
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end

local gui = new("ScreenGui", { Name = "HistoriaGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50, Enabled = false }, player:WaitForChild("PlayerGui"))
local top = new("Frame", { Size = UDim2.new(1, 0, 0.13, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, gui)
local bottom = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.24, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, gui)
local fade = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5 }, gui)
local story = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(0.86, 0.7),
	BackgroundTransparency = 1, Text = "", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.FredokaOne,
	TextScaled = true, TextWrapped = true,
}, bottom)
new("UITextSizeConstraint", { MaxTextSize = 30 }, story)
local title = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.8),
	BackgroundTransparency = 1, Text = "📖 A HISTÓRIA", TextColor3 = Color3.fromRGB(255, 210, 70), Font = Enum.Font.FredokaOne, TextScaled = true,
}, top)
local skip = new("TextButton", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -12), Size = UDim2.fromOffset(130, 40),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.8, Text = "Pular ⏭",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true, ZIndex = 6,
}, bottom)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, skip)

-- botão para rever a história
local replay = new("TextButton", {
	Name = "BotaoHistoria", Position = UDim2.new(0, 16, 0, 168), Size = UDim2.new(0, 170, 0, 40),
	BackgroundColor3 = Color3.fromRGB(40, 40, 60), Text = "📖 HISTÓRIA", TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.FredokaOne, TextScaled = true,
}, new("ScreenGui", { Name = "HistoriaBotao", ResetOnSpawn = false }, player.PlayerGui))
new("UICorner", { CornerRadius = UDim.new(0, 12) }, replay)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, replay)

---------------------------------------------------------------- cinema
local playing = false
local skipped = false
skip.Activated:Connect(function() skipped = true end)
local function noLobby() return (player:GetAttribute("Modo") or "Lobby") == "Lobby" end
player:GetAttributeChangedSignal("Modo"):Connect(function() -- entrou num modo: a história sai da frente
	if not noLobby() then skipped = true end
end)

local function typeText(text: string, duration: number)
	story.Text = text
	story.MaxVisibleGraphemes = 0
	local total = utf8.len(text) or #text
	local step = math.min(0.035, (duration * 0.6) / total)
	for i = 1, total do
		if skipped then break end
		story.MaxVisibleGraphemes = i
		task.wait(step)
	end
	story.MaxVisibleGraphemes = -1
end

local function waitOrSkip(t: number)
	local start = os.clock()
	while os.clock() - start < t and not skipped do task.wait() end
end

local function play()
	if playing or not noLobby() then return end
	playing = true
	skipped = false
	gui.Enabled = true
	camera.CameraType = Enum.CameraType.Scriptable

	for i, cena in CENAS do
		if skipped then break end
		pcall(player.RequestStreamAroundAsync, player, cena.olhar, 3)
		camera.CFrame = CFrame.lookAt(cena.de, cena.olhar)
		fade.BackgroundTransparency = i == 1 and 0 or 0.2
		TweenService:Create(fade, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(camera, TweenInfo.new(TEMPO_CENA, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = CFrame.lookAt(cena.para, cena.olhar) }):Play()
		title.Text = i == #CENAS and "⚔️ EXTREMA AVENTURA E GRANDES DESAFIOS" or "📖 A HISTÓRIA"
		task.spawn(typeText, cena.texto, TEMPO_CENA)
		waitOrSkip(TEMPO_CENA)
		if not skipped and i < #CENAS then
			TweenService:Create(fade, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
			waitOrSkip(0.4)
		end
	end

	fade.BackgroundTransparency = 0
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject = hum end
	TweenService:Create(fade, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
	task.wait(0.8)
	gui.Enabled = false
	playing = false
	remote:FireServer()
end

replay.Activated:Connect(play)

-- primeira vez: espera o perfil carregar e o personagem aparecer
task.spawn(function()
	local raw = player:GetAttribute("Dados")
	while not raw do
		player:GetAttributeChangedSignal("Dados"):Wait()
		raw = player:GetAttribute("Dados")
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if ok and not data.HistoriaVista then
		if not player.Character then player.CharacterAdded:Wait() end
		task.wait(1)
		play()
	end
end)
