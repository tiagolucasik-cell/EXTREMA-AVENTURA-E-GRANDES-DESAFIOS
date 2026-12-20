-- GRANDE CIRCUITO: corrida de 3 voltas com até 8 karts (os robôs completam as vagas), armas e caixas de itens
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local P = require(ReplicatedStorage:WaitForChild("PistaConfig"))
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Combate = require(script.Parent.KartCombate)

local pista = workspace:WaitForChild("Pista")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalCorrida")
local ESPERA, TEMPO_MAX, FIM_APOS = 8, 480, 75
local META = P.N * P.VOLTAS

local corredores = {} -- ents desta corrida
local fase, faseEm, inicio, primeiroEm, chegadas = "vazio", 0, 0, nil, 0
local pegarCaixas = Combate.caixas(pista:WaitForChild("Caixas"), "corrida")
local moedas = {}
for _, c in pista:WaitForChild("MoedasPista"):GetChildren() do table.insert(moedas, { peca = c, pos = c.Position, volta = 0 }) end

local function vaga(n)
	local pos, dir = P.em(P.TOTAL - 16 - 15 * math.floor((n - 1) / 2) - (n % 2 == 0 and 6 or 0), n % 2 == 1 and -13 or 13)
	return CFrame.lookAt(pos, pos + dir)
end
local function naPista(g, lado) -- g: contador de pontos (não zera a cada volta)
	local pos, dir = P.em((g % P.N) * P.PASSO, lado or 0)
	return CFrame.lookAt(pos, pos + dir)
end
local function pessoas()
	local n = 0
	for _, e in corredores do if e.player then n += 1 end end
	return n
end
local function tirar(e)
	local i = table.find(corredores, e)
	if i then table.remove(corredores, i) end
	Combate.remover(e)
end
local function limpar()
	for i = #corredores, 1, -1 do tirar(corredores[i]) end
	fase, primeiroEm, chegadas = "vazio", nil, 0
end

local function aoSair(e, vivo)
	local player = e.player
	tirar(e)
	if player.Parent then
		player:SetAttribute("Modo", "Lobby")
		if vivo then Util.voltarLobby(player) end
		if vivo and not e.chegou then Util.big(player, "Corrida abandonada", 2) end
	end
	if pessoas() == 0 then limpar() end
end
local function aoZerar(e) -- ficou sem vida: roda, conserta e continua
	Combate.tonto(e, 2)
	task.delay(2, function()
		if not Combate.ents[e.id] then return end
		Combate.curar(e, e.vidaMax * 2)
		e.vida = e.vidaMax
		e.invulAte = os.clock() + 4
	end)
end
local function preparar(e, g)
	e.g, e.volta, e.voltaEm, e.foraEm = g, 1, os.clock(), nil
	e.aoSair, e.aoZerar = aoSair, aoZerar
	e.aoVoltar = function(x) Combate.mover(x, naPista(x.g)) end
	table.insert(corredores, e)
end
local function novoRobo(n, i)
	local cf = vaga(n)
	local e = Combate.robo(i, cf, "corrida", 2)
	preparar(e, -1 - math.floor((n - 1) / 2))
	e.d = -16 - 15 * math.floor((n - 1) / 2) - (n % 2 == 0 and 6 or 0)
	e.lado = n % 2 == 1 and -13 or 13
	e.ladoAlvo, e.v, e.garra = e.lado, 0, 0.9 + 0.022 * ((i * 3) % 8)
	Combate.estadoRobo(e, true)
end

local function entrar(player)
	if #corredores >= P.VAGAS and fase ~= "vazio" then
		-- corrida em andamento ou grade cheia: assume o lugar do último robô
		local pior
		for _, e in corredores do if e.robo and not e.chegou and (not pior or e.g < pior.g) then pior = e end end
		if not pior or (primeiroEm and fase == "corrida") then Util.big(player, "🏁 A corrida está acabando. Volte em instantes!", 2.5) return end
		local cf = fase == "espera" and CFrame.lookAt(pior.pos, pior.pos + pior.dir) or naPista(pior.g)
		local g, volta = pior.g, pior.volta
		tirar(pior)
		player:SetAttribute("Modo", "Corrida")
		local e = Combate.jogador(player, cf, "corrida", aoSair)
		if not e then player:SetAttribute("Modo", "Lobby") return end
		preparar(e, g)
		e.volta = volta
		if fase == "corrida" then
			task.wait(1)
			if Combate.ents[e.id] then Combate.ligar(e) Util.big(player, "🏁 CORRIDA EM ANDAMENTO! VAI!", 1.5) end
		end
		return
	end
	fase, faseEm = "espera", os.clock()
	player:SetAttribute("Modo", "Corrida")
	local e = Combate.jogador(player, vaga(P.VAGAS), "corrida", aoSair) -- larga no fundo, como nas boas histórias
	if not e then player:SetAttribute("Modo", "Lobby") fase = "vazio" return end
	for n = 1, P.VAGAS - 1 do novoRobo(n, n) end
	preparar(e, -4)
	Util.big(player, "🏎️ GRANDE CIRCUITO\n3 voltas • atire, pule as rampas e pegue as caixas!", 4)
end

---------------------------------------------------------------- chegada e voltas
local function chegou(e, agora)
	chegadas += 1
	e.chegou, e.lugar = agora - inicio, chegadas
	primeiroEm = primeiroEm or agora
	e.atirando = false
	if not e.player then return end
	local player = e.player
	local R = Config.Recompensas
	local premio = (R.corrida[e.lugar] or 50) + (e.recorde and R.recorde or 0)
	PlayerData.addCoins(player, premio)
	Util.big(player, (e.lugar <= 3 and ({ "🥇", "🥈", "🥉" })[e.lugar] or "🏁") .. " " .. e.lugar .. "º LUGAR! " .. Util.formatTime(e.chegou) .. "\n+" .. premio .. " 💰" .. (e.recorde and "  RECORDE DE VOLTA!" or ""), 5)
	player:SetAttribute("Hud", "🏁 Melhor volta: " .. Util.formatTime(e.melhorVolta or 0))
	task.delay(5, function() if Combate.ents[e.id] then aoSair(e, true) end end)
end
local function avancar(e, g, agora)
	e.g = g
	if e.chegou then return end
	local volta = math.floor(math.max(g, 0) / P.N) + 1
	if volta > e.volta then
		local tempo = agora - e.voltaEm
		e.voltaEm, e.volta = agora, volta
		if e.player and volta > 1 then
			if not e.parcial then
				e.melhorVolta = math.min(e.melhorVolta or math.huge, tempo)
				local data = PlayerData.get(e.player)
				if data and tempo > 20 and (not data.RecordeF1 or tempo < data.RecordeF1) then
					data.RecordeF1, e.recorde = tempo, true
					PlayerData.replicate(e.player)
				end
			end
			e.parcial = false
			if volta <= P.VOLTAS then Util.big(e.player, (volta == P.VOLTAS and "🔥 ÚLTIMA VOLTA!" or "Volta " .. volta .. "/" .. P.VOLTAS) .. "  (" .. Util.formatTime(tempo) .. ")", 1.8) end
		end
	end
	if g >= META then chegou(e, agora) end
end

---------------------------------------------------------------- robôs
local function velBase()
	local s, n = 0, 0
	for _, e in corredores do if e.player then s += e.velMax n += 1 end end
	return n > 0 and s / n or 90
end
local function robo(e, dt, agora, base, lider)
	local raio = P.raio[(e.g + 2) % P.N + 1]
	local alvo = base * e.garra * math.clamp(raio / 110, 0.72, 1)
	if lider then alvo *= 1 - math.clamp((e.g - lider) / 60, -1, 1) * 0.12 end -- corrida sempre disputada
	if agora < e.turboAte then alvo += 35 end
	if agora < e.tontoAte or e.vida <= 0 then alvo = 0 end
	if e.chegou then alvo = 40 end
	e.v += math.clamp(alvo - e.v, -130 * dt, 55 * dt)
	e.d += e.v * dt
	if agora > (e.trocaEm or 0) then
		e.trocaEm = agora + e.rng:NextNumber(1.5, 4)
		e.ladoAlvo = (e.rng:NextNumber() < 0.5 and -1 or 1) * e.rng:NextNumber(16, 23) -- o meio tem rampas
	end
	local podeCruzar = math.sign(e.ladoAlvo) == math.sign(e.lado) or P.raio[(e.g + 1) % P.N + 1] < 250
	if podeCruzar then e.lado += math.clamp(e.ladoAlvo - e.lado, -14 * dt, 14 * dt) end
	local pos, dir = P.em(e.d % P.TOTAL, e.lado)
	e.pos, e.dir, e.vel = pos + Vector3.new(0, 0.6, 0), dir, dir * e.v
	avancar(e, math.floor(e.d / P.PASSO), agora)
	-- armas e itens
	if not e.chegou then
		if agora > (e.olhaEm or 0) then
			e.olhaEm = agora + 0.5
			e.atirando = e.rng:NextNumber() < 0.45 and Combate.alvo(e, e.arma.alcance * 0.7, e.arma.volta) ~= nil
		end
		if e.item and agora - e.itemEm > 3 + e.robo % 4 then Combate.usarItem(e) end
	end
end

---------------------------------------------------------------- laço
local acum, hudEm = 0, 0
RunService.Heartbeat:Connect(function(dt)
	if fase == "vazio" then return end
	local agora = os.clock()
	if fase == "espera" then
		local falta = ESPERA - (agora - faseEm)
		for _, e in corredores do if e.player then e.player:SetAttribute("Hud", string.format("🏎️ Largada em %d  •  %d/%d pilotos", math.max(0, math.ceil(falta)), #corredores, P.VAGAS)) end end
		if falta <= 0 then
			fase = "contagem"
			task.spawn(function()
				for _, t in { "3", "2", "1" } do
					for _, e in corredores do if e.player then Util.big(e.player, t) end end
					task.wait(1)
					if fase ~= "contagem" then return end
				end
				inicio = os.clock()
				for _, e in corredores do
					e.voltaEm = inicio
					Combate.ligar(e)
					if e.player then Util.big(e.player, "VAI! 🏁", 1.2) end
				end
				fase = "corrida"
			end)
		end
		return
	end
	if fase ~= "corrida" then return end

	local base, lider = velBase(), nil
	for _, e in corredores do if e.player and not e.chegou then lider = math.max(lider or -99, e.g) end end
	for _, e in corredores do if e.robo then robo(e, dt, agora, base, lider) end end

	acum += dt
	if acum < 0.08 then return end
	acum = 0
	pegarCaixas()
	for _, e in corredores do if e.robo then Combate.estadoRobo(e) end end
	for _, e in table.clone(corredores) do
		if not e.player then continue end
		local g, longe = P.perto(e.pos, e.g, 4, 12)
		avancar(e, g, agora)
		if longe > 75 or e.pos.Y < P.CENTRO.Y - 25 then -- saiu da pista
			e.foraEm = e.foraEm or agora
			if agora - e.foraEm > 1.5 then
				e.foraEm = nil
				e.aoVoltar(e)
			end
		else
			e.foraEm = nil
		end
		for _, c in moedas do
			if agora > c.volta then
				if c.sumida then c.sumida, c.peca.Transparency = false, 0 end
				if (c.pos - e.pos).Magnitude < 6 then
					c.volta, c.sumida, c.peca.Transparency = agora + 12, true, 1
					PlayerData.addCoins(e.player, Config.Recompensas.moedaPista)
				end
			end
		end
	end
	if agora > hudEm then
		hudEm = agora + 0.2
		local ordem = table.clone(corredores)
		table.sort(ordem, function(a, b)
			if a.lugar or b.lugar then return (a.lugar or 99) < (b.lugar or 99) end
			if a.g ~= b.g then return a.g > b.g end
			return a.id < b.id
		end)
		for i, e in ordem do
			e.modelo:SetAttribute("Lugar", i)
			if e.player and not e.chegou then
				e.player:SetAttribute("Hud", string.format("🏎️ %dº de %d  •  Volta %d/%d  •  %s", i, #ordem, math.min(e.volta, P.VOLTAS), P.VOLTAS, Util.formatTime(agora - inicio)))
			end
		end
	end
	if agora - inicio > TEMPO_MAX or (primeiroEm and agora - primeiroEm > FIM_APOS) then -- quem ainda corre recebe pela posição
		for _, e in table.clone(corredores) do
			if e.player and not e.chegou then chegou(e, agora) end
		end
		primeiroEm = agora + 999
	end
end)

local espera = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or espera[player] then return end
	if not Util.isReady(player) or player:GetAttribute("Modo") ~= "Lobby" then return end
	espera[player] = true
	task.delay(2, function() espera[player] = nil end)
	entrar(player)
end)
Players.PlayerRemoving:Connect(function(player)
	espera[player] = nil
	for _, e in corredores do if e.player == player then aoSair(e, false) break end end
end)
