-- Barra de itens de fuga (Presídio, Labirinto e Mansão) e o radar
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Itens")
local ctx = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("ItensContext")
local MODOS = { Presidio = true, Labirinto = true, Terror = true }
local SETAS = { "◀", "▲", "▶", "▼" } -- direcional do controle

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local playerGui = player:WaitForChild("PlayerGui")
local gui = new("ScreenGui", { Name = "ItensGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 16 }, playerGui)
local barra = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(#Config.Itens * 66 - 8, 62), BackgroundTransparency = 1 }, gui)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, barra)

local qtd, botoes = {}, {}
local function usar(id)
	if not gui.Enabled then return end
	if (qtd[id] or 0) > 0 then
		remote:FireServer(id)
	else -- acabou: abre a loja na aba certa
		local loja = playerGui:FindFirstChild("LojaGui")
		if loja and loja:FindFirstChild("AbrirLoja") then loja.AbrirLoja:Fire("Itens") end
	end
end
for i, def in Config.Itens do
	local b = new("TextButton", { LayoutOrder = i, Size = UDim2.fromOffset(58, 62), BackgroundColor3 = Color3.fromRGB(24, 24, 34), BackgroundTransparency = 0.2, Text = "", AutoButtonColor = true }, barra)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, b)
	local borda = new("UIStroke", { Color = def.cor, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local icone = new("TextLabel", { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = def.icone, TextSize = 28, Font = Enum.Font.FredokaOne, TextColor3 = Color3.new(1, 1, 1) }, b)
	local texto = new("TextLabel", { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, TextSize = 15, Font = Enum.Font.FredokaOne, TextColor3 = Color3.new(1, 1, 1) }, b)
	local tecla = new("TextLabel", { Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(255, 230, 120) }, b)
	b.Activated:Connect(function() usar(def.id) end)
	ctx:WaitForChild("Item" .. i).Pressed:Connect(function() usar(def.id) end)
	botoes[i] = { def = def, texto = texto, icone = icone, borda = borda, tecla = tecla }
end

local function porDispositivo()
	local tipo = UserInputService.PreferredInput
	for i, b in botoes do
		b.tecla.Text = tipo == Enum.PreferredInput.Gamepad and SETAS[i] or tipo == Enum.PreferredInput.Touch and "" or tostring(i)
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(porDispositivo)
porDispositivo()

local function dados()
	local ok, d = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("Dados") or "")
	if ok and type(d) == "table" then qtd = d.Itens or {} end
end
player:GetAttributeChangedSignal("Dados"):Connect(dados)
dados()

---------------------------------------------------------------- radar
local marcas = {} -- [alvo] = Highlight
local VERMELHO, AMARELO = Color3.fromRGB(255, 50, 50), Color3.fromRGB(255, 220, 50)
local function alvosDoRadar()
	local t, modo = {}, player:GetAttribute("Modo")
	local function por(pasta)
		for _, o in pasta and pasta:GetChildren() or {} do
			if o:IsA("Model") and o.Name ~= "Paredes" then t[o] = VERMELHO
			elseif o:IsA("BasePart") and (o.Name == "Cartao" or o.Name == "Alma" or o.Name == "Ficha" or o.Name == "Peca") and o.Transparency < 1 then t[o] = AMARELO end
		end
	end
	local mapa = workspace:FindFirstChild(modo == "Terror" and "Mansao" or modo)
	if not mapa then return t end
	if modo == "Terror" then
		por(mapa:FindFirstChild("Monstros"))
		por(mapa:FindFirstChild("Fichas"))
		por(mapa:FindFirstChild("Dinamico"))
		por(mapa.Esgoto:FindFirstChild("Criaturas"))
		por(mapa.Biblioteca:FindFirstChild("Visual"))
	else
		por(mapa:FindFirstChild("Rodada"))
	end
	return t
end
local function radar(ligado)
	local alvos = ligado and alvosDoRadar() or {}
	for o, h in marcas do
		if not alvos[o] then
			h:Destroy()
			marcas[o] = nil
		end
	end
	for o, cor in alvos do
		if not marcas[o] then
			marcas[o] = new("Highlight", { Adornee = o, FillColor = cor, OutlineColor = cor, FillTransparency = 0.4, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, gui)
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.15)
		local modo = player:GetAttribute("Modo")
		local on = MODOS[modo] == true and (modo ~= "Presidio" or player:GetAttribute("PresidioEtapa") == 1)
		gui.Enabled, ctx.Enabled = on, on
		local agora = workspace:GetServerTimeNow()
		for _, b in botoes do
			local ate = player:GetAttribute("Item_" .. b.def.id)
			local ativo = ate ~= nil and ate > agora
			local n = qtd[b.def.id] or 0
			b.texto.Text = ativo and string.format("%.0fs", ate - agora) or n > 0 and "x" .. n or "loja"
			b.texto.TextColor3 = ativo and Color3.fromRGB(90, 255, 130) or Color3.new(1, 1, 1)
			b.icone.TextTransparency = (ativo or n > 0) and 0 or 0.6
			b.borda.Thickness = ativo and 4 or 2
		end
		local r = player:GetAttribute("Item_Radar")
		radar(on and r ~= nil and r > agora)
	end
end)
