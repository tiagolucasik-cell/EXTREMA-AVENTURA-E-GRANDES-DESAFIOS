-- Conversa com os NPCs: caixa de diálogo com texto digitado e opções
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local NPCConfig = require(ReplicatedStorage:WaitForChild("NPCConfig"))
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 12) }, o)
	return o
end

local gui = new("ScreenGui", { Name = "DialogoGui", ResetOnSpawn = false, DisplayOrder = 5 }, playerGui)

local box = round(new("Frame", {
	Name = "Caixa", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -20),
	Size = UDim2.new(0.94, 0, 0, 230), BackgroundColor3 = Color3.fromRGB(22, 22, 32), BackgroundTransparency = 0.05,
	Visible = false,
}, gui), 18)
new("UISizeConstraint", { MaxSize = Vector2.new(760, 230) }, box)
local stroke = new("UIStroke", { Thickness = 3, Color = Color3.new(1, 1, 1) }, box)

local portrait = round(new("TextLabel", {
	Position = UDim2.new(0, 16, 0, 16), Size = UDim2.new(0, 84, 0, 84), BackgroundColor3 = Color3.fromRGB(45, 45, 62),
	Text = "🙂", TextScaled = true, Font = Enum.Font.GothamBold,
}, box), 42)
local nameLabel = new("TextLabel", {
	Position = UDim2.new(0, 112, 0, 14), Size = UDim2.new(1, -170, 0, 30), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.FredokaOne, TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left,
}, box)
local textLabel = new("TextLabel", {
	Position = UDim2.new(0, 112, 0, 48), Size = UDim2.new(1, -128, 0, 72), BackgroundTransparency = 1,
	Text = "", TextColor3 = Color3.fromRGB(230, 230, 240), Font = Enum.Font.GothamMedium, TextSize = 18,
	TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, box)
local closeBtn = round(new("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.new(0, 36, 0, 36),
	BackgroundColor3 = Color3.fromRGB(200, 60, 60), Text = "✕", TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextScaled = true,
}, box), 10)

local options = new("Frame", {
	Position = UDim2.new(0, 16, 1, -100), Size = UDim2.new(1, -32, 0, 88), BackgroundTransparency = 1,
}, box)
new("UIGridLayout", { CellSize = UDim2.new(0.5, -6, 0, 40), CellPadding = UDim2.new(0, 12, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, options)

local currentNpc = nil
local typing = 0

local function typeText(text: string)
	typing += 1
	local myId = typing
	textLabel.Text = text
	textLabel.MaxVisibleGraphemes = 0
	local total = utf8.len(text) or #text
	for i = 1, total do
		if typing ~= myId then return end
		textLabel.MaxVisibleGraphemes = i
		task.wait(0.018)
	end
	textLabel.MaxVisibleGraphemes = -1
end

local function close()
	currentNpc = nil
	typing += 1
	box.Visible = false
end

local function openShop(tab)
	local shopGui = playerGui:FindFirstChild("LojaGui")
	local ev = shopGui and shopGui:FindFirstChild("AbrirLoja")
	if ev then ev:Fire(tab) end
end

local showOptions

local function openDialog(id: string)
	local cfg = NPCConfig.Lista[id]
	if not cfg then return end
	currentNpc = id
	portrait.Text = cfg.emoji
	portrait.BackgroundColor3 = cfg.cor:Lerp(Color3.fromRGB(30, 30, 40), 0.6)
	nameLabel.Text = cfg.nome .. "  •  " .. cfg.titulo
	nameLabel.TextColor3 = cfg.cor
	stroke.Color = cfg.cor
	box.Visible = true
	box.Position = UDim2.new(0.5, 0, 1, 40)
	TweenService:Create(box, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 1, -20) }):Play()
	showOptions(cfg)
	typeText(cfg.saudacoes[math.random(1, #cfg.saudacoes)])
end

function showOptions(cfg)
	for _, c in options:GetChildren() do
		if c:IsA("TextButton") then c:Destroy() end
	end
	for i, opt in cfg.opcoes do
		local b = round(new("TextButton", {
			LayoutOrder = i, BackgroundColor3 = opt.acao == "fechar" and Color3.fromRGB(70, 70, 85) or cfg.cor:Lerp(Color3.fromRGB(40, 40, 55), 0.35),
			Text = opt.texto, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.FredokaOne, TextSize = 18,
		}, options), 10)
		b.Activated:Connect(function()
			if opt.acao == "fechar" then
				close()
			elseif opt.acao == "loja" then
				close()
				openShop(opt.aba)
			elseif opt.acao == "fala" then
				task.spawn(typeText, opt.falas[math.random(1, #opt.falas)])
			end
		end)
	end
end

closeBtn.Activated:Connect(close)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "Conversar" then
		openDialog(prompt:GetAttribute("NPC"))
	end
end)

-- fecha a conversa se o jogador se afastar
task.spawn(function()
	while true do
		task.wait(0.5)
		if currentNpc then
			local npc = workspace:FindFirstChild("Personagens") and workspace.Personagens:FindFirstChild(NPCConfig.Lista[currentNpc].nome)
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if npc and hrp and (npc:GetPivot().Position - hrp.Position).Magnitude > 25 then
				close()
			end
		end
	end
end)

-- moradores aleatórios: mostram o que falam em balões
task.spawn(function()
	local moradores = workspace:WaitForChild("Moradores")
	local function watch(m)
		m:GetAttributeChangedSignal("Fala"):Connect(function()
			local head = m:FindFirstChild("Head")
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if head and hrp and (head.Position - hrp.Position).Magnitude < 60 then
				pcall(TextChatService.DisplayBubble, TextChatService, head, m:GetAttribute("Fala"))
			end
		end)
	end
	moradores.ChildAdded:Connect(watch)
	for _, m in moradores:GetChildren() do watch(m) end
end)

-- balõezinhos: NPCs chamam o jogador de vez em quando
task.spawn(function()
	while true do
		task.wait(math.random(7, 12))
		local folder = workspace:FindFirstChild("Personagens")
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if folder and hrp and not currentNpc then
			for _, cfg in NPCConfig.Lista do
				local npc = folder:FindFirstChild(cfg.nome)
				local head = npc and npc:FindFirstChild("Head")
				if head and (head.Position - hrp.Position).Magnitude < 45 and math.random() < 0.5 then
					pcall(TextChatService.DisplayBubble, TextChatService, head, cfg.chamadas[math.random(1, #cfg.chamadas)])
				end
			end
		end
	end
end)
