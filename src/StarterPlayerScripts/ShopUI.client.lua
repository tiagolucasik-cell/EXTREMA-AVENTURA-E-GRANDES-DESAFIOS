-- Interface da loja + contador de moedas
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local MarketplaceService = game:GetService("MarketplaceService")
local ROBUX = utf8.char(0xE002) -- ícone de Robux nas fontes do Roblox

local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Loja")
local player = Players.LocalPlayer

local COR_FUNDO = Color3.fromRGB(24, 24, 34)
local COR_CARD = Color3.fromRGB(40, 40, 56)
local COR_OURO = Color3.fromRGB(255, 205, 60)
local COR_VERDE = Color3.fromRGB(60, 200, 100)
local COR_AZUL = Color3.fromRGB(70, 150, 255)
local COR_CINZA = Color3.fromRGB(90, 90, 105)
local COR_VIP = Color3.fromRGB(170, 80, 255)
local COR_ROBUX = Color3.fromRGB(0, 176, 111)

local data = nil
local currentTab = "Armas"

---------------------------------------------------------------- helpers de UI
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
	return o
end

local gui = new("ScreenGui", { Name = "LojaGui", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

-- contador de moedas + botão da loja (canto esquerdo)
local coinBox = round(new("Frame", {
	Name = "Moedas", Position = UDim2.new(0, 16, 0, 64), Size = UDim2.new(0, 170, 0, 44),
	BackgroundColor3 = COR_FUNDO, BackgroundTransparency = 0.15,
}, gui), 12)
local coinLabel = new("TextLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "💰 0", TextColor3 = COR_OURO,
	Font = Enum.Font.FredokaOne, TextScaled = true,
}, coinBox)
new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, coinLabel)

local shopButton = round(new("TextButton", {
	Name = "BotaoLoja", Position = UDim2.new(0, 16, 0, 116), Size = UDim2.new(0, 170, 0, 44),
	BackgroundColor3 = COR_OURO, Text = "🛒 LOJA", TextColor3 = Color3.fromRGB(40, 30, 10),
	Font = Enum.Font.FredokaOne, TextScaled = true, AutoButtonColor = true,
}, gui), 12)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, shopButton)

local gainLabel = new("TextLabel", {
	Position = UDim2.new(0, 196, 0, 64), Size = UDim2.new(0, 120, 0, 44), BackgroundTransparency = 1,
	Text = "", TextColor3 = COR_OURO, TextStrokeTransparency = 0, Font = Enum.Font.FredokaOne, TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left,
}, gui)

-- painel principal
local panel = round(new("Frame", {
	Name = "Painel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.fromScale(0.92, 0.8), BackgroundColor3 = COR_FUNDO, Visible = false,
}, gui), 16)
new("UISizeConstraint", { MaxSize = Vector2.new(820, 540) }, panel)
new("UIStroke", { Color = COR_OURO, Thickness = 2 }, panel)

new("TextLabel", {
	Position = UDim2.new(0, 20, 0, 10), Size = UDim2.new(1, -140, 0, 40), BackgroundTransparency = 1,
	Text = "🛒 LOJA • EXTREMA AVENTURA", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.FredokaOne,
	TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
}, panel)
local panelCoins = new("TextLabel", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 14), Size = UDim2.new(0, 140, 0, 32),
	BackgroundTransparency = 1, Text = "💰 0", TextColor3 = COR_OURO, Font = Enum.Font.FredokaOne, TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Right,
}, panel)
local closeButton = round(new("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), Size = UDim2.new(0, 40, 0, 40),
	BackgroundColor3 = Color3.fromRGB(200, 60, 60), Text = "X", TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.GothamBold, TextScaled = true,
}, panel), 10)

local tabBar = new("Frame", {
	Position = UDim2.new(0, 16, 0, 60), Size = UDim2.new(1, -32, 0, 40), BackgroundTransparency = 1,
}, panel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)

local list = new("ScrollingFrame", {
	Position = UDim2.new(0, 16, 0, 110), Size = UDim2.new(1, -32, 1, -160), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, panel)
new("UIGridLayout", { CellSize = UDim2.new(0, 230, 0, 170), CellPadding = UDim2.new(0, 12, 0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, list)

local toast = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -32, 0, 32),
	BackgroundTransparency = 1, Text = "", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true,
}, panel)

local function showToast(text, ok)
	toast.Text = text
	toast.TextColor3 = ok and COR_VERDE or Color3.fromRGB(255, 90, 90)
	local mine = text
	task.delay(2.5, function() if toast.Text == mine then toast.Text = "" end end)
end

---------------------------------------------------------------- cards
local render -- forward

local function request(...)
	local ok, success, msg = pcall(remote.InvokeServer, remote, ...)
	if not ok then showToast("Erro de conexão", false) return end
	showToast(msg or "", success)
end

local function card(order, title, desc, stats, color, buttonText, buttonColor, onClick)
	local c = round(new("Frame", { BackgroundColor3 = COR_CARD, LayoutOrder = order }, list), 12)
	new("Frame", { Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = color or COR_OURO, BorderSizePixel = 0 }, c)
	new("TextLabel", {
		Position = UDim2.new(0, 10, 0, 12), Size = UDim2.new(1, -20, 0, 26), BackgroundTransparency = 1,
		Text = title, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.FredokaOne, TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, c)
	new("TextLabel", {
		Position = UDim2.new(0, 10, 0, 40), Size = UDim2.new(1, -20, 0, 34), BackgroundTransparency = 1,
		Text = desc, TextColor3 = Color3.fromRGB(200, 200, 215), Font = Enum.Font.Gotham, TextSize = 14,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, c)
	new("TextLabel", {
		Position = UDim2.new(0, 10, 0, 76), Size = UDim2.new(1, -20, 0, 36), BackgroundTransparency = 1,
		Text = stats or "", TextColor3 = Color3.fromRGB(150, 210, 255), Font = Enum.Font.GothamMedium, TextSize = 13,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, c)
	local b = round(new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -20, 0, 40),
		BackgroundColor3 = buttonColor, Text = buttonText, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.FredokaOne, TextSize = 20, AutoButtonColor = onClick ~= nil,
	}, c), 10)
	if onClick then b.Activated:Connect(onClick) end
end

-- itens que se compram uma vez e depois equipam (armas, karts, rastros)
local function ownableCards(categoria, items, ownedField, equipField, statsFn)
	for i, item in items do
		local owned = data[ownedField][item.id] == true
		local equipped = data[equipField] == item.id
		local isVip = player:GetAttribute("Passe_VIP") == true
		local text, color, action
		if item.vip and not isVip then
			text, color = "👑 SÓ VIP", COR_VIP
			action = function() currentTab = "Robux"; render() end
		elseif equipped then
			text, color = "✔ EQUIPADO", COR_CINZA
			if categoria == "Rastros" or categoria == "Terror" then
				text, color = "✔ EQUIPADO (tirar)", COR_CINZA
				action = function() request("equipar", categoria, "") end
			end
		elseif owned then
			text, color = "EQUIPAR", COR_AZUL
			action = function() request("equipar", categoria, item.id) end
		else
			local canBuy = data.Moedas >= item.preco
			text = "💰 " .. item.preco
			color = canBuy and COR_VERDE or Color3.fromRGB(120, 60, 60)
			action = function() request("comprar", categoria, item.id) end
		end
		local accent = item.cor or (item.cores and item.cores[2]) or COR_OURO
		local desc = item.desc or (categoria == "Pinturas" and (item.neon and "Pintura NEON que brilha!" or (item.cor and "Pinta a carroceria do seu kart." or "Volta para a cor de fábrica do kart.")))
			or "Deixa um rastro colorido por onde você passa."
		card(i, (item.vip and "👑 " or "") .. item.nome, desc, statsFn and statsFn(item), accent, text, color, action)
	end
end

local TABS = {
	{ id = "Armas", nome = "⚔️ Armas", fn = function()
		ownableCards("Armas", Config.Armas, "Armas", "Arma", function(a)
			return string.format("Dano %d • Alcance %d • %.1f golpes/s%s", a.dano, a.alcance, 1 / a.recarga, a.area and " • ÁREA" or "")
		end)
	end },
	{ id = "Melhorias", nome = "⬆️ Melhorias", fn = function()
		for i, m in Config.Melhorias do
			local lvl = data.Melhorias[m.id] or 0
			local bar = string.rep("■", lvl) .. string.rep("□", m.max - lvl)
			if lvl >= m.max then
				card(i, m.nome, m.desc, "Nível " .. bar .. "  MÁX", COR_AZUL, "⭐ MÁXIMO", COR_CINZA, nil)
			else
				local price = Config.precoMelhoria(m, lvl)
				card(i, m.nome, m.desc, "Nível " .. bar .. "  (" .. lvl .. "/" .. m.max .. ")", COR_AZUL,
					"MELHORAR 💰 " .. price, data.Moedas >= price and COR_VERDE or Color3.fromRGB(120, 60, 60),
					function() request("melhorar", m.id) end)
			end
		end
	end },
	{ id = "Karts", nome = "🏎️ Karts", fn = function()
		ownableCards("Karts", Config.Karts, "Karts", "Kart", function(k)
			return string.format("Velocidade %d • Aceleração %d • Curva %.1f%s", k.vel, k.acel, k.curva, k.salto and string.format(" • Salto +%d%%", (k.salto - 1) * 100) or "")
		end)
	end },
	{ id = "Combate", nome = "💥 Combate", fn = function()
		local verba = function(p) return data.Moedas >= p and COR_VERDE or Color3.fromRGB(120, 60, 60) end
		for i, a in Config.ArmasKart do
			local nivel = data.ArmasKart[a.id]
			local info = string.format("Nível %d/%d • Dano %.0f • %.1f tiros/s • Alcance %d", nivel or 1, Config.ArmaNivelMax, Config.danoArma(a, nivel or 1), 1 / a.recarga, a.alcance)
			local equipada = data.ArmaKart == a.id
			if not nivel then
				card(i * 2, a.nome, a.desc, info, a.cor, "💰 " .. a.preco, verba(a.preco), function() request("armakart", a.id) end)
			elseif not equipada then
				card(i * 2, a.nome, a.desc, info, a.cor, "EQUIPAR", COR_AZUL, function() request("armakart", a.id, "equipar") end)
			elseif nivel >= Config.ArmaNivelMax then
				card(i * 2, "✔ " .. a.nome, a.desc, info, a.cor, "⭐ NÍVEL MÁXIMO", COR_CINZA, nil)
			else
				local p = Config.precoArma(a, nivel)
				card(i * 2, "✔ " .. a.nome, a.desc, info, a.cor, "EVOLUIR 💰 " .. p, verba(p), function() request("armakart", a.id, "evoluir") end)
			end
		end
	end },
	{ id = "Pinturas", nome = "🎨 Pinturas", fn = function()
		ownableCards("Pinturas", Config.Pinturas, "Pinturas", "Pintura")
	end },
	{ id = "Rastros", nome = "✨ Rastros", fn = function()
		ownableCards("Rastros", Config.Rastros, "Rastros", "Rastro")
	end },
	{ id = "Terror", nome = "👻 Terror", fn = function()
		ownableCards("Terror", Config.Terror, "Terror", "Personagem", function(t)
			local s = string.format("+%d%% moedas na Mansão e eventos de terror", t.bonus * 100)
			if t.furtivo < 1 then s ..= string.format(" • 67 te percebe %d%% mais de perto", math.round((1 - t.furtivo) * 100)) end
			return s
		end)
	end },
	{ id = "Itens", nome = "🎒 Itens", fn = function()
		local k = Config.Kit
		local full = data.Kits >= k.max
		card(1, k.nome, k.desc, "Você tem: " .. data.Kits .. "/" .. k.max, Color3.fromRGB(220, 40, 40),
			full and "CHEIO" or ("💰 " .. k.preco), full and COR_CINZA or (data.Moedas >= k.preco and COR_VERDE or Color3.fromRGB(120, 60, 60)),
			(not full) and function() request("kit") end or nil)
		for i, d in Config.Itens do
			local n = data.Itens and data.Itens[d.id] or 0
			local cheio = n >= d.max
			card(i + 1, d.nome, d.desc, "Você tem: " .. n .. "/" .. d.max .. " • Presídio, Labirinto e Mansão", d.cor,
				cheio and "CHEIO" or ("💰 " .. d.preco), cheio and COR_CINZA or (data.Moedas >= d.preco and COR_VERDE or Color3.fromRGB(120, 60, 60)),
				(not cheio) and function() request("item", d.id) end or nil)
		end
	end },
	{ id = "Robux", nome = "💎 Robux", fn = function()
		local order = 0
		for _, pass in Config.Robux.Passes do
			order += 1
			local owned = player:GetAttribute("Passe_" .. pass.id) == true
			card(order, "🎟️ " .. pass.nome, pass.desc, "Passe permanente (compra única)", COR_VIP,
				owned and "✔ ATIVO" or (ROBUX .. " " .. pass.robux), owned and COR_CINZA or COR_ROBUX,
				(not owned) and function()
					if pass.passId == 0 then
						showToast("Disponível quando o jogo for publicado!", false)
					else
						MarketplaceService:PromptGamePassPurchase(player, pass.passId)
					end
				end or nil)
		end
		for _, prod in Config.Robux.Produtos do
			if prod.giros then continue end -- giros ficam na janela da roleta
			order += 1
			local what = prod.moedas and ("+" .. prod.moedas .. " 💰 moedas") or ("+" .. prod.kits .. " Kits Médicos")
			card(order, (prod.tag and ("⭐ " .. prod.tag .. " • ") or "") .. prod.nome, what, "Entrega na hora", COR_OURO,
				ROBUX .. " " .. prod.robux, COR_ROBUX,
				function()
					if prod.productId == 0 then
						showToast("Disponível quando o jogo for publicado!", false)
					else
						MarketplaceService:PromptProductPurchase(player, prod.productId)
					end
				end)
		end
	end },
}

local tabButtons = {}
for i, tab in TABS do
	local b = round(new("TextButton", {
		Size = UDim2.new(1 / #TABS, -7, 1, 0), BackgroundColor3 = COR_CARD, Text = tab.nome, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.FredokaOne, TextScaled = true, LayoutOrder = i,
	}, tabBar), 10)
	new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, b)
	b.Activated:Connect(function()
		currentTab = tab.id
		render()
	end)
	tabButtons[tab.id] = b
end

function render()
	for _, c in list:GetChildren() do
		if c:IsA("Frame") then c:Destroy() end
	end
	for id, b in tabButtons do
		b.BackgroundColor3 = id == currentTab and COR_OURO or COR_CARD
		b.TextColor3 = id == currentTab and Color3.fromRGB(40, 30, 10) or Color3.new(1, 1, 1)
	end
	if not data then return end
	panelCoins.Text = "💰 " .. data.Moedas
	for _, tab in TABS do
		if tab.id == currentTab then tab.fn() end
	end
end

local function open(tab)
	if tab then currentTab = tab end
	panel.Visible = true
	render()
	panel.Size = UDim2.fromScale(0.85, 0.74)
	TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = UDim2.fromScale(0.92, 0.8) }):Play()
end

shopButton.Activated:Connect(function()
	if panel.Visible then panel.Visible = false else open() end
end)
closeButton.Activated:Connect(function() panel.Visible = false end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "AbrirLoja" then
		open(prompt:GetAttribute("Aba"))
	end
end)

-- outros scripts (ex.: conversa com NPC) abrem a loja por aqui
local openEvent = Instance.new("BindableEvent")
openEvent.Name = "AbrirLoja"
openEvent.Event:Connect(open)
openEvent.Parent = gui

-- atualiza a loja quando um passe é ativado
player.AttributeChanged:Connect(function(attr)
	if string.sub(attr, 1, 6) == "Passe_" and panel.Visible then render() end
end)

---------------------------------------------------------------- dados do servidor
local lastCoins = nil
local function onData()
	local raw = player:GetAttribute("Dados")
	if not raw then return end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok then return end
	data = decoded
	coinLabel.Text = "💰 " .. data.Moedas

	if lastCoins and data.Moedas > lastCoins then
		gainLabel.Text = "+" .. (data.Moedas - lastCoins)
		gainLabel.TextTransparency = 0
		gainLabel.Position = UDim2.new(0, 196, 0, 64)
		TweenService:Create(gainLabel, TweenInfo.new(1.2), { TextTransparency = 1, Position = UDim2.new(0, 196, 0, 34) }):Play()
	end
	lastCoins = data.Moedas

	if panel.Visible then render() end
end
player:GetAttributeChangedSignal("Dados"):Connect(onData)
onData()

-- moedas da pista girando
local coinsFolder = workspace:WaitForChild("Pista"):WaitForChild("MoedasPista")
game:GetService("RunService").RenderStepped:Connect(function()
	local angle = os.clock() * 3
	for _, c in coinsFolder:GetChildren() do
		if c:IsA("BasePart") then
			c.CFrame = CFrame.new(c.Position) * CFrame.Angles(0, angle, 0)
		end
	end
end)
