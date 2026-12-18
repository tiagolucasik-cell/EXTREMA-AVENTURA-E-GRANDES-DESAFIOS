-- LABIRINTO DO MEDO: paredes sorteadas a cada rodada, bichos que perseguem e armadilhas de susto.
-- Ache a saída verde com 3 vidas. Cada alma azul no caminho vale moedas.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Itens = require(script.Parent.Itens)
local Personagens = require(script.Parent.PersonagensTerror)
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")

local labirinto = workspace:WaitForChild("Labirinto")
local CENTRO = labirinto:WaitForChild("Centro").Position -- nível do chão
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalLabirinto")

local N, CELULA, ALTURA = 13, 12, 12
local VIDAS = 3
local PREMIO, PREMIO_ALMA = 400, 15
local NUM_ALMAS, NUM_ARMADILHAS = 14, 7
local VISAO = 4 -- a quantas casas de caminho o bicho percebe você
local VEL_ANDAR, VEL_CACAR = 7.5, 12
local BICHOS = { "Olho", "Formiguinha", "Bruxinha", "Fantasminha", "Abobora", "Olho", "Formiguinha", "Sombra67" }

local rng = Random.new()
local rodada = Instance.new("Folder")
rodada.Name = "Rodada"
rodada.Parent = labirinto
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local aberto = {} -- [célula] = { células vizinhas sem parede }
local bichos, almas, armadilhas = {}, {}, {}
local jogadores = {} -- [player] = { vidas, invul, almas }
local ativo = false
local saidaPos = Vector3.zero

local function id(x, z) return (z - 1) * N + x end
local function xz(c) return (c - 1) % N + 1, (c - 1) // N + 1 end
local function pos(c, y)
	local x, z = xz(c)
	return CENTRO + Vector3.new((x - (N + 1) / 2) * CELULA, y or 0, (z - (N + 1) / 2) * CELULA)
end
local function celulaDe(p)
	local d = p - CENTRO
	return id(math.clamp(math.round(d.X / CELULA + (N + 1) / 2), 1, N), math.clamp(math.round(d.Z / CELULA + (N + 1) / 2), 1, N))
end
local INICIO, FIM = id(1, 1), id(N, N)

---------------------------------------------------------------- gerar
local function peca(nome, size, p, cor, mat, pai)
	local o = Instance.new("Part")
	o.Name = nome
	o.Size = size
	o.Position = p
	o.Color = cor
	o.Material = mat
	o.Anchored = true
	o.TopSurface = Enum.SurfaceType.Smooth
	o.BottomSurface = Enum.SurfaceType.Smooth
	o.Parent = pai
	return o
end

-- distância em casas a partir de uma célula (até um limite)
local function distancias(de, limite)
	local dist, fila, i = { [de] = 0 }, { de }, 1
	while fila[i] do
		local c = fila[i]
		i += 1
		if dist[c] < limite then
			for _, v in aberto[c] do
				if not dist[v] then
					dist[v] = dist[c] + 1
					table.insert(fila, v)
				end
			end
		end
	end
	return dist
end

local function gerar()
	rodada:ClearAllChildren()
	bichos, almas, armadilhas, aberto = {}, {}, {}, {}
	for c = 1, N * N do aberto[c] = {} end
	local function ligar(a, b)
		if table.find(aberto[a], b) then return end
		table.insert(aberto[a], b)
		table.insert(aberto[b], a)
	end
	-- caminho garantido até todas as casas (busca em profundidade)
	local visto, pilha = { [INICIO] = true }, { INICIO }
	while #pilha > 0 do
		local c = pilha[#pilha]
		local x, z = xz(c)
		local op = {}
		for _, d in DIRS do
			local nx, nz = x + d[1], z + d[2]
			if nx >= 1 and nx <= N and nz >= 1 and nz <= N and not visto[id(nx, nz)] then table.insert(op, id(nx, nz)) end
		end
		if #op == 0 then
			table.remove(pilha)
		else
			local prox = op[rng:NextInteger(1, #op)]
			visto[prox] = true
			ligar(c, prox)
			table.insert(pilha, prox)
		end
	end
	-- abre atalhos: sem eles todo beco seria morte certa
	for _ = 1, 34 do
		local x, z = rng:NextInteger(1, N), rng:NextInteger(1, N)
		local d = DIRS[rng:NextInteger(1, 4)]
		local nx, nz = x + d[1], z + d[2]
		if nx >= 1 and nx <= N and nz >= 1 and nz <= N then ligar(id(x, z), id(nx, nz)) end
	end

	local paredes = Instance.new("Model")
	paredes.Name = "Paredes"
	local PEDRA, MUSGO = Color3.fromRGB(62, 60, 72), Color3.fromRGB(50, 66, 52)
	for c = 1, N * N do
		local x, z = xz(c)
		for _, d in { DIRS[1], DIRS[3] } do -- direita e baixo: cada parede uma vez só
			local nx, nz = x + d[1], z + d[2]
			if nx <= N and nz <= N and not table.find(aberto[c], id(nx, nz)) then
				local meio = (pos(c, ALTURA / 2) + pos(id(nx, nz), ALTURA / 2)) / 2
				local size = d[1] == 1 and Vector3.new(1, ALTURA, CELULA + 1) or Vector3.new(CELULA + 1, ALTURA, 1)
				peca("Parede", size, meio, rng:NextNumber() < 0.25 and MUSGO or PEDRA, Enum.Material.Cobblestone, paredes)
			end
		end
	end
	paredes.Parent = rodada

	-- casas livres embaralhadas, longe do começo
	local perto = distancias(INICIO, 4)
	local livres = {}
	for c = 1, N * N do
		if not perto[c] and c ~= FIM then table.insert(livres, c) end
	end
	rng:Shuffle(livres)
	local function tirar() return table.remove(livres) end

	for _ = 1, NUM_ALMAS do
		local c = tirar()
		local a = peca("Alma", Vector3.one * 1.8, pos(c, 3), Color3.fromRGB(90, 200, 255), Enum.Material.Neon, rodada)
		a.Shape = Enum.PartType.Ball
		a.CanCollide, a.CanTouch, a.CanQuery = false, false, false
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = a.Color, 10, 1.2
		l.Parent = a
		table.insert(almas, { part = a, pos = a.Position })
	end
	for _ = 1, NUM_ARMADILHAS do
		table.insert(armadilhas, { celula = tirar(), tipo = BICHOS[rng:NextInteger(1, #BICHOS)], usado = {} })
	end
	for _, tipo in BICHOS do
		local c = tirar()
		local chefe = tipo == "Sombra67"
		local m = Personagens.build(tipo, chefe and 2 or 1.6)
		m.PrimaryPart.Anchored = true
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 40, 40), chefe and 20 or 12, 1.5
		l.Parent = m.PrimaryPart
		local altura = chefe and 5 or 4.5
		m:PivotTo(CFrame.new(pos(c, altura)))
		m.Parent = rodada
		table.insert(bichos, { m = m, tipo = tipo, altura = altura, celula = c, prox = nil, anterior = nil, pos = pos(c, altura), vel = chefe and 1.12 or 1 })
	end

	saidaPos = pos(FIM)
	local s = peca("SaidaLuz", Vector3.new(8, 0.4, 8), pos(FIM, 0.3), Color3.fromRGB(60, 255, 120), Enum.Material.Neon, rodada)
	local feixe = peca("Feixe", Vector3.new(6, ALTURA, 6), pos(FIM, ALTURA / 2), s.Color, Enum.Material.Neon, rodada)
	feixe.Transparency = 0.75
	feixe.CanCollide = false
	feixe.CanQuery = false
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = s.Color, 26, 3
	l.Parent = s
end

---------------------------------------------------------------- jogadores
local function lanterna(player, on)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local velha = root:FindFirstChild("LanternaLab")
	if velha then velha:Destroy() end
	if on then
		local a = Instance.new("Part") -- lanterna na frente do corpo
		a.Name = "LanternaLab"
		a.Size = Vector3.one * 0.2
		a.Transparency = 1
		a.CanCollide, a.CanTouch, a.CanQuery, a.Massless, a.CastShadow = false, false, false, true, false
		a.CFrame = root.CFrame * CFrame.new(0, 2.5, -2)
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = root, a
		w.Parent = a
		a.Parent = root
		local l = Instance.new("SpotLight")
		l.Face = Enum.NormalId.Front
		l.Range, l.Angle, l.Brightness = 50, 75, 5
		l.Color = Color3.fromRGB(255, 240, 210)
		l.Parent = a
		local brilho = Instance.new("PointLight") -- ilumina o chão e as paredes em volta
		brilho.Range, brilho.Brightness = 30, 2.2
		brilho.Color = l.Color
		brilho.Parent = a
	end
end

local function hud(player, j, root)
	local d = root and math.floor((root.Position - saidaPos).Magnitude / 3) or 0
	player:SetAttribute("Hud", string.format("🌀 %s  •  Almas %d  •  Saída verde a %dm", string.rep("❤️", j.vidas), j.almas, d))
end

local function sair(player, msg)
	if not jogadores[player] then return end
	jogadores[player] = nil
	player:SetAttribute("Perseguido", false)
	lanterna(player, false)
	if player:GetAttribute("Modo") == "Labirinto" then
		player:SetAttribute("Modo", "Lobby")
		Util.teleport(player, Util.LOBBY_CF)
	end
	if msg then Util.big(player, msg, 3.5) end
end

local function entrar(player)
	if not PlayerData.get(player) then return end
	if not ativo then
		gerar()
		ativo = true
	end
	jogadores[player] = { vidas = VIDAS, invul = os.clock() + 4, almas = 0 }
	player:SetAttribute("Modo", "Labirinto")
	local _, alvo = next(aberto[INICIO])
	Util.teleport(player, CFrame.lookAt(pos(INICIO, 4), pos(alvo, 4)))
	lanterna(player, true)
	Util.big(player, "🌀 LABIRINTO DO MEDO\nAche a saída VERDE. Fuja dos bichos!", 4)
end

local function pego(player, j, b)
	j.vidas -= 1
	j.invul = os.clock() + 5
	susto:FireClient(player, b.tipo)
	if j.vidas <= 0 then
		task.delay(1.4, function()
			if jogadores[player] == j then sair(player, "💀 Os bichos te pegaram! Tente de novo.") end
		end)
	else
		Util.teleport(player, CFrame.new(pos(INICIO, 4)))
		Util.big(player, (j.vidas == 1 and "💔 Última vida!" or "💔 Restam " .. j.vidas .. " vidas!"), 2)
	end
end

---------------------------------------------------------------- laço principal
local function moverBicho(b, dt, alvos)
	-- escolhe a próxima casa quando chega no centro de uma
	if not b.prox then
		local dist = distancias(b.celula, VISAO)
		local alvo, melhor = nil, math.huge
		for p, a in alvos do
			local d = dist[a.celula]
			if d and d < melhor then alvo, melhor = a, d end
		end
		b.cacando = alvo and alvo.player or nil
		if alvo and melhor > 0 then
			local volta = distancias(alvo.celula, VISAO + 1)
			for _, v in aberto[b.celula] do
				if volta[v] and volta[v] < melhor then b.prox = v end
			end
		end
		if not b.prox then
			local op = {}
			for _, v in aberto[b.celula] do
				if v ~= b.anterior or #aberto[b.celula] == 1 then table.insert(op, v) end
			end
			b.prox = op[rng:NextInteger(1, #op)]
		end
		-- o começo é zona segura
		local ix, iz = xz(b.prox)
		if ix + iz <= 3 then b.prox = b.anterior or b.celula end
	end
	local destino = pos(b.prox, b.altura)
	local d = destino - b.pos
	local passo = (b.cacando and VEL_CACAR or VEL_ANDAR) * b.vel * dt
	if d.Magnitude <= passo then
		b.pos = destino
		b.anterior, b.celula, b.prox = b.celula, b.prox, nil
	else
		b.pos += d.Unit * passo
		local p = b.pos + Vector3.new(0, math.sin(os.clock() * 5 + b.altura) * 0.35, 0)
		b.m:PivotTo(CFrame.lookAt(p, p + d.Unit))
	end
end

task.spawn(function()
	local proxHud = 0
	while true do
		local dt = task.wait(0.05)
		if not ativo then continue end
		local agora = os.clock()
		local alvos, tem = {}, false
		for p, j in jogadores do
			if not p.Parent or p:GetAttribute("Modo") ~= "Labirinto" then -- saiu ou renasceu no lobby
				sair(p)
				continue
			end
			tem = true
			local _, root = Util.alive(p)
			if root and j.vidas > 0 then
				j.root = root
				if agora > j.invul and not Itens.invisivel(p) then alvos[p] = { player = p, celula = celulaDe(root.Position), pos = root.Position } end
			else
				j.root = nil
			end
		end
		if not tem then
			ativo = false
			rodada:ClearAllChildren()
			bichos, almas, armadilhas = {}, {}, {}
			continue
		end

		local perseguido = {}
		for _, b in bichos do
			if Itens.tonto(b.pos) then continue end
			moverBicho(b, dt, alvos)
			if b.cacando then perseguido[b.cacando] = true end
			for p, a in alvos do
				if ((a.pos - b.pos) * Vector3.new(1, 0, 1)).Magnitude < 4.2 then
					alvos[p] = nil
					pego(p, jogadores[p], b)
				end
			end
		end

		for p, j in jogadores do
			local root = j.root
			if not root then continue end
			p:SetAttribute("Perseguido", perseguido[p] == true)
			local c = celulaDe(root.Position)
			for _, t in armadilhas do
				if t.celula == c and not t.usado[p] then
					t.usado[p] = true
					susto:FireClient(p, t.tipo, true) -- só susto, não tira vida
				end
			end
			for i = #almas, 1, -1 do
				if (almas[i].pos - root.Position).Magnitude < 5 then
					almas[i].part:Destroy()
					table.remove(almas, i)
					j.almas += 1
					PlayerData.addCoins(p, PREMIO_ALMA)
				end
			end
			if ((root.Position - saidaPos) * Vector3.new(1, 0, 1)).Magnitude < 4.5 then
				local antes = PlayerData.get(p).Moedas
				PlayerData.addCoins(p, PREMIO)
				sair(p, "🏃 VOCÊ ESCAPOU DO LABIRINTO! +" .. (PlayerData.get(p).Moedas - antes) .. " 💰")
			elseif agora > proxHud then
				hud(p, j, root)
			end
		end
		if agora > proxHud then proxHud = agora + 0.4 end
	end
end)

local debounce = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or debounce[player] or not Util.isReady(player) then return end
	if player:GetAttribute("Modo") ~= "Lobby" then return end
	debounce[player] = true
	entrar(player)
	task.delay(2, function() debounce[player] = nil end)
end)
Players.PlayerRemoving:Connect(function(p)
	debounce[p] = nil
	jogadores[p] = nil
end)
