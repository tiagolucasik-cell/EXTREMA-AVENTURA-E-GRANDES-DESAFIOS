-- FUGA DO PRESÍDIO: labirinto com guardas, alarmes a laser e 5 cartões, depois um obby difícil e a sala dos robôs a laser.
-- O portal do obby leva direto para a etapa 2 (sem labirinto), com prêmio menor.
-- Lasers e plataformas do obby rodam no cliente (PresidioClient); aqui o servidor confere a ordem das etapas e paga.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Bonecos = require(script.Parent.Bonecos)
local Malha = require(script.Parent.Malha)
local Itens = require(script.Parent.Itens)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Presidio")

local presidio = workspace:WaitForChild("Presidio")
local CENTRO = presidio:WaitForChild("Centro").Position
local etapas = presidio:WaitForChild("Etapas")
local lobby = workspace:WaitForChild("Lobby")

local N, CELULA, ALTURA = 11, 14, 12
local NUM_GUARDAS, NUM_CARTOES, NUM_ALARMES = 10, 5, 8
local VEL_RONDA, VEL_CACAR = 10, 14 -- o jogador corre a 16
local VISAO, TEMPO_CACA = 4, 4.5
local RADIO, SIRENE = 3, 6 -- até quantas casas os colegas ouvem o guarda e o alarme
local CICLO, LIGADO = 3.6, 2.1 -- alarme a laser (igual no PresidioClient)
local PREMIO, PREMIO_CARTAO, PREMIO_ETAPA = 1500, 30, 50
local BONUS_TEMPO, TEMPO_RAPIDO = 750, 420
presidio:SetAttribute("NumCartoes", NUM_CARTOES)
local OBBY_PREMIO, OBBY_BONUS, OBBY_RAPIDO = 600, 300, 180
local ULTIMA = 7 -- pátio final
local MIN_ETAPA = 4 -- segundos: ninguém passa uma etapa mais rápido que isso

local rng = Random.new()
local rodada = Instance.new("Folder")
rodada.Name = "Rodada"
rodada.Parent = presidio
local INICIO, SAIDA = (N - 1) * N + 6, 6
local malha, guardas, cartoes, alarmes = nil, {}, {}, {}
local jogadores = {} -- [player] = { etapa, etapaT, inicio, cartoes, num, invul }
local ativo, gerado = false, false -- gerado: o labirinto desta rodada existe

---------------------------------------------------------------- gerar
local function peca(nome, size, cf, cor, mat, pai, extra)
	local o = Instance.new("Part")
	o.Name, o.Size, o.CFrame, o.Color, o.Material, o.Anchored = nome, size, cf, cor, mat, true
	o.TopSurface, o.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in extra or {} do o[k] = v end
	o.Parent = pai
	return o
end
local SEM_TOQUE = { CanCollide = false, CanTouch = false, CanQuery = false }

local function proibida(c) -- começo e saída são zonas seguras
	local x, z = malha:xz(c)
	local ix, iz = malha:xz(INICIO)
	return c == SAIDA or math.abs(x - ix) + math.abs(z - iz) <= 1
end

local function gerar()
	rodada:ClearAllChildren()
	guardas, cartoes, alarmes = {}, {}, {}
	malha = Malha.nova(N, CELULA, CENTRO, INICIO, 34)
	local paredes = Instance.new("Model")
	paredes.Name = "Paredes"
	for _, w in malha:paredes() do
		local a, b = malha:pos(w[1], ALTURA / 2), malha:pos(w[2], ALTURA / 2)
		local cf = CFrame.lookAt((a + b) / 2, b)
		if rng:NextNumber() < 0.3 then -- grade de cela: dá para espiar os guardas
			peca("Grade", Vector3.new(CELULA + 1, ALTURA, 0.6), cf, Color3.new(), Enum.Material.Metal, paredes, { Transparency = 1 })
			for i = 0, 7 do
				peca("Barra", Vector3.new(0.4, ALTURA, 0.4), cf * CFrame.new((i - 3.5) * 1.95, 0, 0), Color3.fromRGB(95, 98, 108), Enum.Material.Metal, paredes, SEM_TOQUE)
			end
			for _, y in { -3, 3 } do
				peca("Travessa", Vector3.new(CELULA + 1, 0.5, 0.5), cf * CFrame.new(0, y, 0), Color3.fromRGB(75, 78, 88), Enum.Material.Metal, paredes, SEM_TOQUE)
			end
		else
			peca("Parede", Vector3.new(CELULA + 1, ALTURA, 1), cf, Color3.fromRGB(128, 130, 134), Enum.Material.Concrete, paredes)
			peca("Faixa", Vector3.new(CELULA + 1.04, 1.2, 1.06), cf * CFrame.new(0, -2.5, 0), Color3.fromRGB(230, 130, 30), Enum.Material.SmoothPlastic, paredes, SEM_TOQUE)
		end
	end
	paredes.Parent = rodada

	local perto = malha:distancias(INICIO, 4)
	local livres = {}
	for c = 1, N * N do
		if not perto[c] and not proibida(c) then table.insert(livres, c) end
	end
	rng:Shuffle(livres)
	for i = 1, NUM_CARTOES do -- um cartão em cada faixa do labirinto
		for k, c in livres do
			local x = malha:xz(c)
			if math.ceil(x / N * NUM_CARTOES) == i then
				table.remove(livres, k)
				local p = peca("Cartao", Vector3.new(2.2, 1.4, 0.25), CFrame.new(malha:pos(c, 3)), Color3.fromRGB(255, 215, 40), Enum.Material.Neon, rodada, SEM_TOQUE)
				p:SetAttribute("Num", i)
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness = p.Color, 14, 2
				l.Parent = p
				cartoes[i] = p.Position
				break
			end
		end
	end
	local passagens = {}
	for c = 1, N * N do
		for _, v in malha.aberto[c] do
			if v > c and not perto[c] and not perto[v] and not proibida(c) and not proibida(v) then table.insert(passagens, { c, v }) end
		end
	end
	rng:Shuffle(passagens)
	for i = 1, math.min(NUM_ALARMES, #passagens) do -- laser atravessado no corredor: liga e desliga
		local a, b = malha:pos(passagens[i][1], 0), malha:pos(passagens[i][2], 0)
		local cf, fase = CFrame.lookAt((a + b) / 2, b), rng:NextNumber(0, CICLO)
		alarmes[i] = { cf = cf, fase = fase }
		for _, y in { 1.5, 4, 6.5, 9 } do
			local f = peca("Alarme", Vector3.new(CELULA - 1, 0.25, 0.25), cf * CFrame.new(0, y, 0), Color3.fromRGB(255, 40, 40), Enum.Material.Neon, rodada, SEM_TOQUE)
			f:SetAttribute("Fase", fase)
		end
	end
	for i = 1, NUM_GUARDAS do
		local c = table.remove(livres)
		local m = Bonecos.criar("Guarda", { corpo = Color3.fromRGB(35, 50, 95), perna = Color3.fromRGB(22, 26, 40), pele = Color3.fromRGB(225, 180, 140), olhos = Color3.fromRGB(20, 20, 20), bone = Color3.fromRGB(25, 35, 75) })
		local root = m.PrimaryPart
		root.Anchored = true
		local l = Instance.new("SpotLight")
		l.Name = "Lanterna"
		l.Face, l.Angle, l.Range, l.Brightness, l.Color = Enum.NormalId.Front, 50, 45, 5, Color3.fromRGB(255, 240, 170)
		l.Parent = root
		local p = malha:pos(c, 3)
		m:PivotTo(CFrame.new(p))
		m.Parent = rodada
		guardas[i] = { m = m, luz = l, pos = p, celula = c, olhar = Vector3.zAxis, cacaAte = 0 }
	end
end

---------------------------------------------------------------- jogadores
local function celaCF()
	local p = malha:pos(INICIO, 4)
	return CFrame.lookAt(p, p - Vector3.zAxis)
end

local function sair(player, msg)
	if not jogadores[player] then return end
	jogadores[player] = nil
	player:SetAttribute("Perseguido", false)
	if player:GetAttribute("Modo") == "Presidio" then
		player:SetAttribute("Modo", "Lobby")
		Util.teleport(player, Util.LOBBY_CF)
	end
	if msg then Util.big(player, msg, 4) end
end

local function padCF(n)
	local p = etapas[tostring(n)].Position + Vector3.new(0, 5, 0)
	return CFrame.lookAt(p, p - Vector3.zAxis)
end

local function entrar(player, obby)
	if not PlayerData.get(player) then return end
	if not obby and not gerado then
		gerar()
		gerado = true
	end
	ativo = true
	local agora = os.clock()
	jogadores[player] = { etapa = obby and 2 or 1, etapaT = agora, inicio = agora, cartoes = {}, ordem = {}, pago = {}, num = 0, invul = agora + 3, obby = obby }
	player:SetAttribute("PresidioCartoes", "")
	player:SetAttribute("PresidioEtapa", obby and 2 or 1)
	player:SetAttribute("Modo", "Presidio")
	Util.teleport(player, obby and padCF(2) or celaCF())
	if obby then
		Util.big(player, "🏃 OBBY RADICAL\n5 etapas! Caiu, volta para o último ponto.", 4)
		return
	end
	Util.big(player, "🚔 FUGA DO PRESÍDIO\nAche " .. NUM_CARTOES .. " cartões. Se for pego, perde um!", 4)
end

remote.OnServerEvent:Connect(function(player, acao)
	if acao == "sair" then sair(player, "Você desistiu da fuga.") end
end)

---------------------------------------------------------------- guardas
local function chamar(p, celula, raio, tempo) -- manda os guardas próximos atrás do jogador
	local dist = malha:distancias(celula, raio)
	for _, g in guardas do
		if dist[g.celula] then g.alvo, g.cacaAte = p, math.max(g.cacaAte, os.clock() + tempo) end
	end
end

local function andar(g, dt, alvos)
	local agora = os.clock()
	for p, a in alvos do -- enxerga em linha reta para a frente, ou escuta bem de perto
		local d = (a.pos - g.pos) * Vector3.new(1, 0, 1)
		local frente = d.Magnitude < 0.1 or d.Unit:Dot(g.olhar) > 0.4
		if (frente and malha:ve(g.celula, a.celula, VISAO)) or (d.Magnitude < 9 and malha:ve(g.celula, a.celula, 1)) then
			if g.alvo ~= p and agora > g.cacaAte then
				Util.big(p, "🚨 UM GUARDA TE VIU!", 1.2)
				chamar(p, g.celula, RADIO, TEMPO_CACA)
			end
			g.alvo, g.cacaAte = p, agora + TEMPO_CACA
		end
	end
	local alvo = agora < g.cacaAte and alvos[g.alvo] or nil
	if not alvo then g.alvo, g.cacaAte = nil, 0 end
	g.luz.Color = alvo and Color3.fromRGB(255, 50, 40) or Color3.fromRGB(255, 240, 170)

	if not g.prox then
		if alvo and alvo.celula ~= g.celula then
			local dist = malha:distancias(alvo.celula, 10)
			local melhor = dist[g.celula] or math.huge
			for _, v in malha.aberto[g.celula] do
				if dist[v] and dist[v] < melhor and not proibida(v) then g.prox, melhor = v, dist[v] end
			end
		end
		if not g.prox then
			local op = {}
			for _, v in malha.aberto[g.celula] do
				if v ~= g.anterior and not proibida(v) then table.insert(op, v) end
			end
			g.prox = #op > 0 and op[rng:NextInteger(1, #op)] or g.anterior or g.celula
		end
	end
	local destino = malha:pos(g.prox, 3)
	local d = destino - g.pos
	local passo = (alvo and VEL_CACAR or VEL_RONDA) * dt
	if d.Magnitude <= passo then
		g.pos = destino
		if g.prox ~= g.celula then g.anterior = g.celula end
		g.celula, g.prox = g.prox, nil
	else
		g.olhar = d.Unit
		g.pos += d.Unit * passo
	end
	g.m:PivotTo(CFrame.lookAt(g.pos, g.pos + g.olhar))
end

local function mostrarCartoes(p, j)
	j.num = #j.ordem
	p:SetAttribute("PresidioCartoes", table.concat(j.ordem, ","))
end

local function tocarAlarme(p, j, pos, agora)
	if agora < (j.alarmeT or 0) then return end
	for _, a in alarmes do
		local k = (workspace:GetServerTimeNow() + a.fase) % CICLO
		if k > 0.2 and k < LIGADO - 0.15 then -- folga para o atraso da internet
			local l = a.cf:PointToObjectSpace(pos)
			if math.abs(l.Z) < 1 and math.abs(l.X) < CELULA / 2 then
				j.alarmeT = agora + 4
				remote:FireClient(p, "alarme")
				Util.big(p, "🚨 ALARME! Os guardas sabem onde você está!", 1.8)
				chamar(p, malha:celulaDe(pos), SIRENE, TEMPO_CACA + 2)
				return
			end
		end
	end
end

local function pego(p, j)
	j.invul = os.clock() + 4
	local perdido = table.remove(j.ordem) -- perde o último cartão, que volta para o lugar
	if perdido then
		j.cartoes[perdido] = nil
		mostrarCartoes(p, j)
	end
	p:SetAttribute("Perseguido", false)
	remote:FireClient(p, "pego")
	Util.teleport(p, celaCF())
	Util.big(p, perdido and "🚔 PEGO! Você perdeu um cartão!" or "🚔 PEGO! De volta para a cela!", 2)
end

---------------------------------------------------------------- laço principal
local function contaTempo(t) return string.format("%d:%02d", t // 60, math.floor(t % 60)) end

local function progresso(p, j, root, agora)
	if j.etapa == 1 then
		for i, pos in cartoes do
			if not j.cartoes[i] and (pos - root.Position).Magnitude < 5 then
				j.cartoes[i] = true
				table.insert(j.ordem, i)
				mostrarCartoes(p, j)
				if not j.pago[i] then -- cada cartão só paga uma vez
					j.pago[i] = true
					PlayerData.addCoins(p, PREMIO_CARTAO)
				end
				Util.big(p, j.num == NUM_CARTOES and "🔓 PORTÃO ABERTO! Corra para a luz verde!" or ("💳 Cartão " .. j.num .. "/" .. NUM_CARTOES), 2.5)
			end
		end
		if j.num < NUM_CARTOES then return end
	end
	local pad = etapas[tostring(j.etapa + 1)]
	local d = root.Position - pad.Position
	if agora - j.etapaT < MIN_ETAPA or math.abs(d.X) > pad.Size.X / 2 or math.abs(d.Z) > pad.Size.Z / 2 or d.Y < 0 or d.Y > 14 then return end
	j.etapa += 1
	j.etapaT = agora
	p:SetAttribute("PresidioEtapa", j.etapa)
	if j.etapa < ULTIMA then
		PlayerData.addCoins(p, PREMIO_ETAPA)
		Util.big(p, "✅ PONTO SALVO!\n" .. pad:GetAttribute("Titulo"), 2.5)
		return
	end
	local tempo = agora - j.inicio
	local rapido = tempo <= (j.obby and OBBY_RAPIDO or TEMPO_RAPIDO)
	local data = PlayerData.get(p)
	local antes = data.Moedas
	if j.obby then
		PlayerData.addCoins(p, OBBY_PREMIO + (rapido and OBBY_BONUS or 0))
		sair(p, "🏆 OBBY COMPLETO em " .. contaTempo(tempo) .. "! +" .. (data.Moedas - antes) .. " 💰" .. (rapido and "\n⚡ Bônus de velocidade!" or ""))
		return
	end
	data.Fugas = (data.Fugas or 0) + 1
	PlayerData.addCoins(p, PREMIO + (rapido and BONUS_TEMPO or 0))
	sair(p, "🚁 VOCÊ FUGIU DO PRESÍDIO em " .. contaTempo(tempo) .. "! +" .. (data.Moedas - antes) .. " 💰" .. (rapido and "\n⚡ Bônus de fuga rápida!" or ""))
end

task.spawn(function()
	local proxHud = 0
	while true do
		local dt = task.wait(0.05)
		if not ativo then continue end
		local agora = os.clock()
		local alvos, tem = {}, false
		for p, j in jogadores do
			if not p.Parent or p:GetAttribute("Modo") ~= "Presidio" then
				sair(p)
				continue
			end
			tem = true
			local _, root = Util.alive(p)
			j.root = root
			if not root then continue end
			if j.etapa == 1 and agora > j.invul and root.Position.Z > CENTRO.Z - N * CELULA / 2 then
				local c = malha:celulaDe(root.Position)
				if not proibida(c) and not Itens.invisivel(p) then
					alvos[p] = { celula = c, pos = root.Position }
					tocarAlarme(p, j, root.Position, agora)
				end
			end
		end
		if not tem then
			ativo, gerado = false, false
			rodada:ClearAllChildren()
			guardas, cartoes, alarmes = {}, {}, {}
			continue
		end
		local perseguido = {}
		for _, g in guardas do
			if Itens.tonto(g.pos) then -- bomba de fumaça
				g.alvo, g.cacaAte = nil, 0
				continue
			end
			andar(g, dt, alvos)
			if g.alvo then perseguido[g.alvo] = true end
			for p, a in alvos do
				if ((a.pos - g.pos) * Vector3.new(1, 0, 1)).Magnitude < 3.6 then
					alvos[p] = nil
					g.alvo, g.cacaAte = nil, 0
					perseguido[p] = nil
					pego(p, jogadores[p])
				end
			end
		end
		for p, j in jogadores do
			if not j.root then continue end
			p:SetAttribute("Perseguido", perseguido[p] == true)
			progresso(p, j, j.root, agora)
			if agora > proxHud and jogadores[p] then
				local t = contaTempo(agora - j.inicio)
				p:SetAttribute("Hud", j.etapa == 1 and string.format("🚔 Cartões %d/%d  •  %s  •  %s", j.num, NUM_CARTOES, t, j.num == NUM_CARTOES and "Ache o portão verde!" or "Cuidado com as lanternas")
					or string.format("%s: etapa %d de %d  •  %s", j.obby and "🏃 Obby" or "🚔 Fuga", j.etapa - 1, ULTIMA - 2, t))
			end
		end
		if agora > proxHud then proxHud = agora + 0.4 end
	end
end)

local debounce = {}
for nome, obby in { PortalPresidio = false, PortalObby = true } do
	lobby:WaitForChild(nome).Touched:Connect(function(hit)
		local player = Util.fromHit(hit)
		if not player or debounce[player] or not Util.isReady(player) then return end
		if player:GetAttribute("Modo") ~= "Lobby" then return end
		debounce[player] = true
		entrar(player, obby)
		task.delay(2, function() debounce[player] = nil end)
	end)
end
Players.PlayerRemoving:Connect(function(p)
	debounce[p] = nil
	jogadores[p] = nil
end)
