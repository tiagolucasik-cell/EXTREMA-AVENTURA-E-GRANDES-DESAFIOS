-- Janelas das ROLETAS e dos CÓDIGOS
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Extras")
local player = Players.LocalPlayer
local ROBUX = utf8.char(0xE002)

local FUNDO, OURO, VERDE, CINZA = Color3.fromRGB(24, 24, 34), Color3.fromRGB(255, 205, 60), Color3.fromRGB(60, 200, 100), Color3.fromRGB(90, 90, 105)
local FONTE = Enum.Font.FredokaOne
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o) return o end
local function texto(props, parent)
	props.BackgroundTransparency = 1
	props.Font = props.Font or FONTE
	props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
	return new("TextLabel", props, parent)
end

local gui = new("ScreenGui", { Name = "ExtrasGui", ResetOnSpawn = false, DisplayOrder = 12 }, player:WaitForChild("PlayerGui"))

-- botões abaixo do botão da loja
local function atalho(nome, txt, x, cor)
	local b = round(new("TextButton", { Name = nome, Position = UDim2.new(0, x, 0, 216), Size = UDim2.fromOffset(81, 40), BackgroundColor3 = cor, Text = txt, TextColor3 = Color3.new(1, 1, 1), Font = FONTE, TextScaled = true }, gui), 10)
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, b)
	return b
end
local bRoleta = atalho("BotaoRoleta", "🎡 Roleta", 16, Color3.fromRGB(170, 80, 255))
local bCodigo = atalho("BotaoCodigo", "🎁 Código", 105, Color3.fromRGB(240, 90, 130))

local function janela(nome, tam, titulo)
	local f = round(new("Frame", { Name = nome, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(tam.X, tam.Y), BackgroundColor3 = FUNDO, Visible = false }, gui), 16)
	new("UIStroke", { Color = OURO, Thickness = 2 }, f)
	local escala = new("UIScale", {}, f) -- cabe em tela de celular
	local cam = workspace.CurrentCamera
	local function ajustar() escala.Scale = math.min(1, cam.ViewportSize.X * 0.94 / tam.X, cam.ViewportSize.Y * 0.86 / tam.Y) end
	cam:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
	ajustar()
	local t = texto({ Name = "Titulo", Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -80, 0, 34), Text = titulo, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left }, f)
	local x = round(new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.fromRGB(200, 60, 60), Text = "X", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextScaled = true }, f), 8)
	x.Activated:Connect(function() f.Visible = false end)
	return f, t
end

---------------------------------------------------------------- roletas
local jan, titulo = janela("Roleta", Vector2.new(640, 440), "🎡 ROLETA")
local tipo, girando, dados = "Gratis", false, nil

local abas = {}
for i, id in { "Gratis", "Premium" } do
	local b = round(new("TextButton", { Position = UDim2.fromOffset(16 + (i - 1) * 170, 52), Size = UDim2.fromOffset(160, 34), Font = FONTE, TextSize = 18, Text = Config.Roletas[id].nome, TextColor3 = Color3.new(1, 1, 1) }, jan), 8)
	abas[id] = b
end

local palco = new("Frame", { Position = UDim2.fromOffset(16, 104), Size = UDim2.fromOffset(310, 310), BackgroundTransparency = 1 }, jan)
local disco = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(50, 40, 80) }, palco)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disco)
new("UIStroke", { Color = OURO, Thickness = 6 }, disco)
local ponteiro = texto({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(40, 40), Text = "▼", TextScaled = true, TextColor3 = Color3.fromRGB(255, 70, 70), TextStrokeTransparency = 0, ZIndex = 10 }, palco)
local miolo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = OURO, ZIndex = 5 }, palco)
new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, miolo)

local tabela = texto({ Position = UDim2.fromOffset(346, 100), Size = UDim2.fromOffset(280, 236), Font = Enum.Font.GothamMedium, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, RichText = true, TextWrapped = true }, jan)
local aviso = texto({ Position = UDim2.fromOffset(346, 336), Size = UDim2.fromOffset(280, 34), Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true, Text = "" }, jan)
local botao = round(new("TextButton", { Position = UDim2.fromOffset(346, 374), Size = UDim2.fromOffset(278, 48), Font = FONTE, TextSize = 22, TextColor3 = Color3.new(1, 1, 1) }, jan), 12)

local function curto(p)
	if p.moedas then return "💰\n" .. p.moedas end
	if p.kits then return "💚\n" .. p.kits .. " kit" end
	return (p.nome or ""):match("^%S+") or "🎁"
end
local function montarDisco()
	disco.Rotation = 0
	for _, c in disco:GetChildren() do if c:IsA("TextLabel") then c:Destroy() end end
	local premios = Config.Roletas[tipo].premios
	local txt = "<b>Chances de cada prêmio</b>\n"
	for i, p in premios do
		local ang = (i - 1) / #premios * 360
		local rad = math.rad(ang - 90)
		local l = texto({
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.cos(rad) * 0.36, 0.5 + math.sin(rad) * 0.36),
			Size = UDim2.fromOffset(74, 58), Rotation = ang, Text = curto(p), TextScaled = true,
		}, disco)
		l.BackgroundTransparency = 0
		l.BackgroundColor3 = Color3.fromHSV((i - 1) / #premios, 0.65, 0.75)
		round(l, 10)
		txt ..= string.format("%s  —  <b>%s%%</b>\n", p.nome, tostring(p.chance):gsub("%.", ","))
	end
	tabela.Text = txt
end

local function tempo(s) return string.format("%dh %02dm %02ds", s // 3600, s // 60 % 60, s % 60) end
local function produtoGiro() return Config.find(Config.Robux.Produtos, "Giro1") end
local function atualizar()
	for id, b in abas do b.BackgroundColor3 = id == tipo and Color3.fromRGB(170, 80, 255) or CINZA end
	titulo.Text = Config.Roletas[tipo].titulo
	if not dados or girando then
		botao.Text = girando and "GIRANDO..." or "..."
		botao.BackgroundColor3 = CINZA
		return
	end
	aviso.Text = ""
	if tipo == "Gratis" then
		local falta = dados.RoletaEm - os.time()
		local pode = falta <= 0 or dados.GirosGratis > 0
		botao.Text = pode and "GIRAR GRÁTIS!" or ("⏱ " .. tempo(falta))
		botao.BackgroundColor3 = pode and VERDE or CINZA
		if dados.GirosGratis > 0 then aviso.Text = "Giros bônus: " .. dados.GirosGratis end
	elseif player:GetAttribute("RoletaPremium") ~= true then
		botao.Text, botao.BackgroundColor3 = "INDISPONÍVEL", CINZA
		aviso.Text = "Sorteio pago não disponível na sua região. Use a roleta grátis!"
	elseif dados.GirosPremium > 0 then
		botao.Text, botao.BackgroundColor3 = "GIRAR! (" .. dados.GirosPremium .. ")", VERDE
	else
		botao.Text, botao.BackgroundColor3 = "1 GIRO  " .. ROBUX .. " " .. produtoGiro().robux, Color3.fromRGB(0, 176, 111)
		if produtoGiro().productId == 0 then aviso.Text = "Disponível quando o jogo for publicado." end
	end
end
local function trocar(id)
	if girando or not Config.Roletas[id] then return end
	tipo = id
	montarDisco()
	atualizar()
end
for id, b in abas do b.Activated:Connect(function() trocar(id) end) end

botao.Activated:Connect(function()
	if girando or not dados then return end
	if tipo == "Premium" and dados.GirosPremium <= 0 then
		local prod = produtoGiro()
		if player:GetAttribute("RoletaPremium") == true and prod.productId ~= 0 then
			MarketplaceService:PromptProductPurchase(player, prod.productId)
		end
		return
	end
	girando = true
	atualizar()
	local ok, sucesso, msg, indice = pcall(remote.InvokeServer, remote, "girar", tipo)
	if ok and sucesso then
		local n = #Config.Roletas[tipo].premios
		disco.Rotation %= 360
		local alvo = 360 * 6 - (indice - 1) / n * 360
		local tw = TweenService:Create(disco, TweenInfo.new(4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Rotation = alvo })
		tw:Play()
		tw.Completed:Wait()
		girando = false
		atualizar()
		aviso.Text = "🎉 " .. msg
		aviso.TextColor3 = VERDE
		task.wait(3)
		aviso.TextColor3 = Color3.new(1, 1, 1)
	else
		girando = false
		atualizar()
		aviso.Text = ok and msg or "Erro de conexão"
	end
end)

---------------------------------------------------------------- códigos
local jc = janela("Codigos", Vector2.new(420, 230), "🎁 CÓDIGOS")
texto({ Position = UDim2.fromOffset(16, 52), Size = UDim2.new(1, -32, 0, 22), Font = Enum.Font.Gotham, TextSize = 15, Text = "Digite um código para ganhar moedas e bônus:", TextXAlignment = Enum.TextXAlignment.Left }, jc)
local caixa = round(new("TextBox", { Position = UDim2.fromOffset(16, 82), Size = UDim2.new(1, -32, 0, 46), BackgroundColor3 = Color3.fromRGB(45, 45, 62), PlaceholderText = "CÓDIGO", Text = "", Font = FONTE, TextSize = 24, TextColor3 = OURO, ClearTextOnFocus = false }, jc), 10)
local usar = round(new("TextButton", { Position = UDim2.fromOffset(16, 138), Size = UDim2.new(1, -32, 0, 42), BackgroundColor3 = VERDE, Text = "RESGATAR", Font = FONTE, TextSize = 20, TextColor3 = Color3.new(1, 1, 1) }, jc), 10)
local resp = texto({ Position = UDim2.fromOffset(16, 186), Size = UDim2.new(1, -32, 0, 34), Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true, Text = "" }, jc)
local enviando = false
local function resgatar()
	if enviando or caixa.Text == "" then return end
	enviando = true
	local ok, sucesso, msg = pcall(remote.InvokeServer, remote, "codigo", caixa.Text)
	resp.Text = ok and msg or "Erro de conexão"
	resp.TextColor3 = ok and sucesso and VERDE or Color3.fromRGB(255, 100, 100)
	if ok and sucesso then caixa.Text = "" end
	enviando = false
end
usar.Activated:Connect(resgatar)
caixa.FocusLost:Connect(function(enter) if enter then resgatar() end end)

---------------------------------------------------------------- abrir
local function abrirRoleta(id)
	jc.Visible = false
	jan.Visible = true
	trocar(id or tipo)
end
bRoleta.Activated:Connect(function() if jan.Visible then jan.Visible = false else abrirRoleta() end end)
bCodigo.Activated:Connect(function() jan.Visible = false jc.Visible = not jc.Visible end)
ProximityPromptService.PromptTriggered:Connect(function(p)
	if p.Name == "AbrirRoleta" then abrirRoleta(p:GetAttribute("Tipo")) end
end)
-- some nos outros modos para não atrapalhar
local function porModo()
	local lobby = (player:GetAttribute("Modo") or "Lobby") == "Lobby"
	bRoleta.Visible, bCodigo.Visible = lobby, lobby
	if not lobby then jan.Visible, jc.Visible = false, false end
end
player:GetAttributeChangedSignal("Modo"):Connect(porModo)
porModo()

local function ler()
	local ok, d = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("Dados") or "")
	if ok then dados = d end
	if jan.Visible then atualizar() end
end
player:GetAttributeChangedSignal("Dados"):Connect(ler)
player:GetAttributeChangedSignal("RoletaPremium"):Connect(ler)
ler()
montarDisco()
while true do
	task.wait(1)
	if jan.Visible and tipo == "Gratis" and not girando and aviso.TextColor3 ~= VERDE then atualizar() end
end
