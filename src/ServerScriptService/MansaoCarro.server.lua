-- CARRO DE FUGA: 7 peças espalhadas pela mansão, quadro na garagem, montagem e fuga dirigindo.
-- Cada jogador carrega até 3 peças na mochila (a mão fica livre para chaves e ferramentas).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Util)
local E = require(script.Parent.MansaoEstado)
local mansao = workspace:WaitForChild("Mansao")
local pontos = mansao:WaitForChild("PontosItens")
local quadro = mansao:WaitForChild("Garagem"):WaitForChild("QuadroPecas")

local PREMIO, MAX_MOCHILA, MAX_PASSAGEIROS, TEMPO_PARTIDA = 1500, 3, 4, 6
local PECAS = {
	{ id = "Motor", nome = "⚙️ Motor", pool = "Motor" },
	{ id = "Bateria", nome = "🔋 Bateria", pool = "Biblioteca" },
	{ id = "Roda1", nome = "🛞 Roda da frente", pool = "Meio" },
	{ id = "Roda2", nome = "🛞 Roda de trás", pool = "Alto" },
	{ id = "Volante", nome = "🎯 Volante", pool = "Bonecas" },
	{ id = "Gasolina", nome = "⛽ Gasolina", pool = "Meio" },
	{ id = "ChaveCarro", nome = "🔑 Chave do carro", pool = "Ritual" },
}
local PORID = {}
for _, d in PECAS do PORID[d.id] = d end

local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local rng = Random.new()
local pastaCarro = Instance.new("Folder")
pastaCarro.Name = "CarroFuga"
pastaCarro.Parent = mansao

local dinamico, carro, prompt, seats
local postas, mochila, onde = {}, {}, {} -- onde[id] = texto do quadro
local saindo = false
local rodada = 0

local function part(pai, nome, size, cf, cor, mat, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, size, cf, cor, mat or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Parent = pai
	return p
end

-- desenho de cada peça, na origem: usado no chão (item) e no carro
local RODA = A(0, 0, 0)
local DESENHO = {}
function DESENHO.Motor(f)
	f("Bloco", V(3.4, 2, 3.6), C(), rgb(120, 124, 132), M.DiamondPlate)
	f("Tampa", V(2.4, 0.7, 3), C(0, 1.3, 0), rgb(200, 40, 35), M.Metal)
	for i = -1, 1 do f("Cano", V(4.6, 0.5, 0.5), C(0, 0.4, i * 1.1), rgb(190, 190, 198), M.Metal, CIL) end
	f("Filtro", V(0.7, 1.8, 1.8), C(0, 1.9, 0) * A(0, 0, math.pi / 2), rgb(30, 30, 34), M.Metal, CIL)
end
function DESENHO.Bateria(f)
	f("Caixa", V(2, 1.4, 1.2), C(), rgb(28, 28, 32))
	f("Faixa", V(2.05, 0.4, 1.25), C(0, 0.1, 0), rgb(255, 205, 40))
	f("Polo", V(0.3, 0.35, 0.3), C(-0.6, 0.85, 0), rgb(230, 40, 40), M.Metal)
	f("Polo", V(0.3, 0.35, 0.3), C(0.6, 0.85, 0), rgb(170, 170, 175), M.Metal)
end
local function roda(f)
	f("Pneu", V(1.3, 3.7, 3.7), RODA, rgb(26, 26, 28), M.Rubber, CIL)
	f("Aro", V(1.4, 2.1, 2.1), RODA, rgb(200, 200, 208), M.Metal, CIL)
	f("Cubo", V(1.5, 0.7, 0.7), RODA, rgb(60, 60, 66), M.Metal, CIL)
end
DESENHO.Roda1, DESENHO.Roda2 = roda, roda
function DESENHO.Volante(f)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		f("Aro", V(0.62, 0.26, 0.26), C(math.cos(a) * 1.05, math.sin(a) * 1.05, 0) * A(0, 0, a + math.pi / 2), rgb(40, 26, 20))
	end
	f("Raio", V(2, 0.2, 0.2), C(), rgb(180, 180, 188), M.Metal)
	f("Centro", V(0.7, 0.7, 0.3), C(), rgb(200, 40, 35))
end
function DESENHO.Gasolina(f)
	f("Galao", V(1.6, 2.2, 0.9), C(), rgb(210, 40, 30))
	f("Alca", V(0.9, 0.25, 0.3), C(0, 1.4, 0), rgb(150, 25, 20))
	f("Bico", V(0.4, 0.8, 0.4), C(0.7, 1.3, 0) * A(0, 0, -0.6), rgb(30, 30, 30))
	f("Rotulo", V(1, 0.8, 0.95), C(0, -0.1, 0), rgb(255, 205, 40))
end
function DESENHO.ChaveCarro(f)
	f("Haste", V(0.25, 1.4, 0.15), C(0, -0.7, 0), rgb(220, 220, 228), M.Metal)
	f("Dente", V(0.35, 0.2, 0.15), C(0.2, -1.1, 0), rgb(220, 220, 228), M.Metal)
	f("Cabo", V(0.9, 0.9, 0.3), C(0, 0.4, 0), rgb(30, 30, 34))
	f("Chaveiro", V(0.6, 0.6, 0.6), C(0.5, 0.9, 0), rgb(255, 60, 60), M.Neon, BOLA)
end
local ESCALA_ITEM = { Motor = 0.8, ChaveCarro = 1.3 }

local function nomesMochila(player)
	local t = {}
	for _, id in mochila[player] or {} do table.insert(t, PORID[id].nome) end
	return table.concat(t, ", ")
end
local function total()
	local n = 0
	for _ in postas do n += 1 end
	return n
end

local linhas = {}
do
	local g = Instance.new("SurfaceGui")
	g.Face, g.LightInfluence, g.CanvasSize = Enum.NormalId.Right, 0.2, Vector2.new(850, 500)
	local function linha(y, h, cor)
		local t = Instance.new("TextLabel")
		t.Position, t.Size, t.BackgroundTransparency = UDim2.fromOffset(30, y), UDim2.fromOffset(790, h), 1
		t.Font, t.TextScaled, t.TextColor3, t.TextXAlignment = Enum.Font.FredokaOne, true, cor, Enum.TextXAlignment.Left
		t.Parent = g
		return t
	end
	linha(12, 60, rgb(255, 220, 110)).Text = "🚗 MONTE O CARRO E FUJA"
	for i in PECAS do linhas[i] = linha(30 + i * 57, 46, rgb(235, 240, 235)) end
	g.Parent = quadro
end
local function atualizarQuadro()
	for i, d in PECAS do
		linhas[i].Text = postas[d.id] and ("✅ " .. d.nome) or string.format("⬜ %s  —  %s", d.nome, onde[d.id] or "?")
		linhas[i].TextColor3 = postas[d.id] and rgb(110, 255, 140) or rgb(235, 240, 235)
	end
end
local function lugar(pos)
	if pos.Y < -20 then return "no ESGOTO" end
	if pos.Y > 120 then return "num SÓTÃO" end
	if pos.X > -374 and pos.Z < -477 then return "na BIBLIOTECA" end
	return (math.floor((pos.Y - 1) / 15) + 1) .. "º andar"
end

local function espalhar(id, pos)
	local d = PORID[id]
	if not pos then
		local l = pontos:WaitForChild(d.pool):GetChildren()
		pos = l[rng:NextInteger(1, #l)].Position
		for _ = 1, 8 do -- não empilha duas peças no mesmo ponto
			local livre = true
			for _, o in dinamico:GetChildren() do if (o.Name == "Peca" or o.Name == "Item") and (o.Position - pos).Magnitude < 4 then livre = false end end
			if livre then break end
			pos = l[rng:NextInteger(1, #l)].Position
		end
	end
	onde[id] = lugar(pos)
	local base = part(nil, "Peca", V(1.5, 1.5, 1.5), C(pos), rgb(255, 210, 60), M.Neon, BOLA)
	base.Transparency = 0.8
	local e = ESCALA_ITEM[id] or 1
	DESENHO[id](function(nome, size, cf, cor, mat, shape)
		part(base, nome, size * e, C(pos) * C(cf.Position * e) * cf.Rotation, cor, mat, shape)
	end)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 210, 60), 10, 1.5, base
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.fromOffset(170, 30), V(0, 3, 0), 30
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled = UDim2.fromScale(1, 1), 1, d.nome, true
	t.Font, t.TextColor3, t.TextStrokeTransparency, t.Parent = Enum.Font.GothamBold, rgb(255, 230, 130), 0.3, bb
	bb.Parent = base
	local pp = Instance.new("ProximityPrompt")
	pp.Name, pp.ActionText, pp.ObjectText, pp.HoldDuration, pp.MaxActivationDistance, pp.RequiresLineOfSight = "Pegar", "Pegar peça", d.nome, 0.4, 9, false
	pp.Parent = base
	pp.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or not base.Parent then return end
		local m = mochila[player] or {}
		if #m >= MAX_MOCHILA then return Util.big(player, "🎒 Mochila cheia! Leve as peças ao carro, na GARAGEM", 2) end
		mochila[player] = m
		table.insert(m, id)
		base:Destroy()
		onde[id] = "com " .. player.DisplayName
		atualizarQuadro()
		Util.big(player, "Você pegou: " .. d.nome .. "! Leve até a GARAGEM", 2)
	end)
	base.Parent = dinamico
end

local function largar(player, pos) -- quem saiu devolve as peças para a casa
	local m = mochila[player]
	mochila[player] = nil
	if not m or not dinamico then return end
	for _, id in m do if not postas[id] then espalhar(id) end end
	atualizarQuadro()
end

local ENCAIXE = { -- onde cada peça fica no carro (frente = -Z)
	Motor = C(0, 3.4, -6.6), Bateria = C(2.6, 3.4, -8.6), Roda1 = C(-4.3, 1.85, -6.2), Roda2 = C(4.3, 1.85, 6.2),
	Volante = C(-1.9, 4.9, -2.3) * A(-0.5, 0, 0), Gasolina = C(3, 5.9, 8.2), ChaveCarro = C(-0.9, 4.3, -3),
}
local function desenharPeca(id)
	local velho = carro:FindFirstChild(id)
	if velho then velho:Destroy() end
	local m = Instance.new("Model")
	m.Name = id
	local base, ok = carro:GetPivot() * ENCAIXE[id], postas[id]
	DESENHO[id](function(nome, size, cf, cor, mat, shape)
		local p = part(m, nome, size, base * cf, ok and cor or rgb(90, 190, 255), ok and mat or M.ForceField, shape)
		if not ok then p.Transparency = 0.2 p.CastShadow = false end
	end)
	m.Parent = carro
end

local function construirCarro()
	pastaCarro:ClearAllChildren()
	carro = Instance.new("Model")
	carro.Name = "Carro"
	local pos = V(-365, 1.25, -425)
	local B = CFrame.lookAt(pos, pos + Vector3.xAxis)
	local VERM, CROMO, PRETO, VIDRO = rgb(150, 24, 30), rgb(205, 208, 215), rgb(24, 24, 28), rgb(150, 190, 205)
	local function f(nome, size, cf, cor, mat, shape) return part(carro, nome, size, B * cf, cor, mat, shape) end
	local chassi = f("Chassi", V(7.6, 0.7, 19), C(0, 2, 0), PRETO, M.Metal)
	carro.PrimaryPart = chassi
	chassi.PivotOffset = C(0, -2, 0)
	for _, s in { -1, 1 } do
		f("Porta", V(0.5, 2.8, 8), C(s * 4.2, 3.7, 0.2), VERM, M.SmoothPlastic)
		f("Friso", V(0.2, 0.25, 8), C(s * 4.5, 3.9, 0.2), CROMO, M.Metal)
		f("Macaneta", V(0.2, 0.25, 1), C(s * 4.5, 4.5, 2.4), CROMO, M.Metal)
		f("Paralama", V(1, 1.1, 5.4), C(s * 4.2, 4.6, -6.4), VERM) f("Paralama", V(1, 1.1, 5.4), C(s * 4.2, 4.6, 6.4), VERM)
		f("LadoMotor", V(0.4, 1.8, 6), C(s * 3.6, 3.4, -6.8), rgb(120, 20, 26))
		f("Coluna", V(0.35, 3.4, 0.35), C(s * 3.8, 6.6, -3.2) * A(-0.35, 0, 0), VERM) f("Coluna", V(0.35, 3.2, 0.5), C(s * 3.8, 6.6, 4.6) * A(0.3, 0, 0), VERM)
		f("Farol", V(0.5, 1.5, 1.5), C(s * 3, 4, -10.2) * A(0, math.pi / 2, 0), rgb(255, 240, 190), M.Glass, CIL)
		f("Lanterna", V(1.3, 0.8, 0.3), C(s * 3.2, 4, 10.1), rgb(200, 20, 20), M.Neon)
		f("Retrovisor", V(0.9, 0.6, 0.3), C(s * 4.9, 5.4, -2.8), CROMO, M.Metal)
	end
	f("Frente", V(8.6, 2.4, 0.6), C(0, 3.5, -9.8), VERM) f("Grade", V(4.2, 1.3, 0.3), C(0, 3.6, -10.1), PRETO, M.DiamondPlate)
	f("Mala", V(8.2, 2.4, 5), C(0, 3.7, 7.4), VERM)
	f("Parachoque", V(9, 0.7, 0.8), C(0, 2.4, -10.4), CROMO, M.Metal) f("Parachoque", V(9, 0.7, 0.8), C(0, 2.4, 10.3), CROMO, M.Metal)
	f("Teto", V(7.8, 0.4, 7.4), C(0, 8.2, 0.7), VERM)
	f("Vidro", V(7.2, 3.2, 0.15), C(0, 6.6, -3.3) * A(-0.35, 0, 0), VIDRO, M.Glass).Transparency = 0.6
	f("Vidro", V(7.2, 2.8, 0.15), C(0, 6.6, 4.7) * A(0.3, 0, 0), VIDRO, M.Glass).Transparency = 0.6
	f("Painel", V(7.4, 1, 1), C(0, 4.5, -3.3), PRETO)
	f("Placa", V(2.4, 0.9, 0.1), C(0, 3.2, 10.15), rgb(235, 235, 225))
	seats = {}
	for i, q in { { -1.9, -0.4 }, { 1.9, -0.4 }, { -1.9, 3.2 }, { 1.9, 3.2 } } do
		f("Banco", V(2.8, 0.7, 2.4), C(q[1], 3, q[2]), rgb(70, 46, 34), M.Leather) f("Encosto", V(2.8, 2.6, 0.5), C(q[1], 4.4, q[2] + 1.2), rgb(70, 46, 34), M.Leather)
		local s = Instance.new("Seat")
		s.Name, s.Size, s.CFrame, s.Transparency, s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery = "Assento", V(2, 0.4, 2), B * C(q[1], 3.5, q[2]), 1, true, false, false, false
		s.Parent = carro
		seats[i] = s
	end
	f("Capo", V(7.6, 0.35, 6.2), C(0, 7.1, -5) * A(0.95, 0, 0), VERM) -- aberto até o carro ficar pronto
	for _, q in { { 4.3, -6.2 }, { -4.3, 6.2 } } do DESENHO.Roda1(function(n, size, cf, cor, mat, shape) f("RodaFixa" .. n, size, C(q[1], 1.85, q[2]) * cf, cor, mat, shape) end) end
	local solido = f("Solido", V(8.4, 4, 19.6), C(0, 3.6, 0), PRETO)
	solido.Transparency, solido.CanCollide = 1, true
	for _, d in PECAS do desenharPeca(d.id) end
	local alvo = f("Alvo", V(1, 1, 1), C(0, 4.5, -6), PRETO)
	alvo.Transparency = 1
	prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Colocar peças", "Carro de Fuga", 1.2, 14, false
	prompt.Parent = alvo
	carro.Parent = pastaCarro
end

local function fugir(player)
	if saindo then return end
	local minha = rodada
	local gente = {}
	local centro = carro:GetPivot().Position
	local lista = Players:GetPlayers()
	table.sort(lista, function(a, b) return a == player and b ~= player end)
	for _, p in lista do
		local hum, r = Util.alive(p)
		if hum and p:GetAttribute("Modo") == "Terror" and not p:GetAttribute("Escondido") and (r.Position - centro).Magnitude < 28 and #gente < MAX_PASSAGEIROS then table.insert(gente, p) end
	end
	if #gente == 0 then return end
	saindo = true
	prompt.Enabled = false
	for i, p in gente do
		local hum = Util.alive(p)
		p:SetAttribute("NoCarro", true)
		hum.JumpPower, hum.JumpHeight = 0, 0
		seats[i].Disabled = false
		seats[i]:Sit(hum)
	end
	E.barulho(centro)
	for t = TEMPO_PARTIDA, 1, -1 do
		for _, p in gente do if p.Parent then Util.big(p, (t % 2 == 0 and "🚗 O motor está tossindo... " or "😱 ELES ESTÃO VINDO! ") .. t, 1.1) end end
		task.wait(1)
	end
	if rodada ~= minha then return end
	for _, p in gente do if p:GetAttribute("Modo") == "Terror" then p:SetAttribute("Escondido", true) Util.big(p, "💨 PEGOU! SEGURA FIRME!", 2) end end
	for _, f in carro:GetChildren() do if f.Name == "Farol" then f.Material = M.Neon local l = Instance.new("SpotLight") l.Range, l.Angle, l.Brightness, l.Face, l.Parent = 50, 70, 3, Enum.NormalId.Right, f end end
	local inicio, t0, arrombou = carro:GetPivot(), os.clock(), false
	while rodada == minha do
		local t = os.clock() - t0
		local x = math.min(105, 9 * t * t)
		carro:PivotTo(inicio * C(0, math.min(1, x / 60) * 0.9 + math.abs(math.sin(t * 14)) * 0.15, -x))
		if x > 36 and not arrombou then arrombou = true E.arrombar() end
		if x >= 105 then break end
		RunService.Heartbeat:Wait()
	end
	for i, p in gente do
		seats[i].Disabled = true
		if not p.Parent then continue end
		local hum = Util.alive(p)
		if hum then hum.Sit = false hum.JumpPower, hum.JumpHeight = game.StarterPlayer.CharacterJumpPower, game.StarterPlayer.CharacterJumpHeight end
		p:SetAttribute("Escondido", false)
		E.fugiu(p, "DE CARRO", PREMIO)
		p:SetAttribute("NoCarro", nil)
		Util.voltarLobby(p)
	end
	carro:Destroy()
end

local function usar(player)
	if player:GetAttribute("Modo") ~= "Terror" or saindo then return end
	if total() >= #PECAS then return fugir(player) end
	local m = mochila[player] or {}
	if #m == 0 then return Util.big(player, "🔧 Faltam " .. (#PECAS - total()) .. " peças. Veja o QUADRO na parede!", 2.5) end
	for _, id in m do
		postas[id] = true
		desenharPeca(id)
	end
	local nomes = nomesMochila(player)
	mochila[player] = nil
	atualizarQuadro()
	E.barulho(carro:GetPivot().Position)
	if total() >= #PECAS then
		TweenService:Create(carro.Capo, TweenInfo.new(0.6, Enum.EasingStyle.Bounce), { CFrame = carro:GetPivot() * C(0, 5.1, -6.6) }):Play()
		prompt.ActionText, prompt.HoldDuration = "LIGAR E FUGIR", 1.5
		for _, p in Players:GetPlayers() do if p:GetAttribute("Modo") == "Terror" then Util.big(p, "🚗 O CARRO ESTÁ PRONTO! TODOS PARA A GARAGEM!", 4) end end
	else
		Util.big(player, "🔧 Colocou: " .. nomes, 2)
	end
end

table.insert(E.aoRodada, function(pasta)
	rodada += 1
	dinamico, postas, mochila, onde, saindo = pasta, {}, {}, {}, false
	construirCarro()
	prompt.Triggered:Connect(usar)
	for _, d in PECAS do espalhar(d.id) end
	atualizarQuadro()
end)
table.insert(E.aoSair, function(p)
	largar(p)
	p:SetAttribute("NoCarro", nil)
end)
table.insert(E.hud, function(p)
	local m = mochila[p]
	return string.format("🚗 Carro %d/%d%s", total(), #PECAS, m and #m > 0 and "  •  🎒 " .. #m .. "/" .. MAX_MOCHILA or "")
end)
