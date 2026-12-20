-- ARENA DE DESTRUIÇÃO: 3 minutos, 8 karts (robôs completam), ganha quem destruir mais
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local P = require(ReplicatedStorage:WaitForChild("PistaConfig"))
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Combate = require(script.Parent.KartCombate)

local A = P.ARENA
local arena = workspace:WaitForChild("Destruicao")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalDestruicao")
local PREPARO, RENASCE = 6, 3
local PLANO = Vector3.new(1, 0, 1)
-- obstáculos que os robôs contornam: x, z, raio
local OBST = { { 0, 0, 62 }, { 105, 85, 24 }, { -105, 85, 24 }, { 105, -85, 24 }, { -105, -85, 24 }, { 150, 0, 14 }, { -150, 0, 14 }, { 0, 112, 14 }, { 0, -112, 14 } }

local lutadores = {}
local fase, faseEm = "vazio", 0
local pegarCaixas = Combate.caixas(arena:WaitForChild("Caixas"), "destruicao")
local caixotes = {}
for _, c in arena:WaitForChild("Caixotes"):GetChildren() do table.insert(caixotes, { peca = c, pos = c.Position, volta = 0 }) end
local rng = Random.new()

local function ponto(n)
	local a = (n - 0.5) / A.VAGAS * math.pi * 2
	local p = A.CENTRO + Vector3.new(math.cos(a) * (A.X - 22), 0, math.sin(a) * (A.Z - 18))
	return CFrame.lookAt(p, A.CENTRO)
end
local function pontoLivre() -- o mais longe dos inimigos
	local melhor, qual = -1, nil
	for n = 1, A.VAGAS do
		local cf, perto = ponto(n), math.huge
		for _, e in lutadores do if e.vida > 0 then perto = math.min(perto, (e.pos - cf.Position).Magnitude) end end
		if perto > melhor then melhor, qual = perto, cf end
	end
	return qual
end
local function pessoas()
	local n = 0
	for _, e in lutadores do if e.player then n += 1 end end
	return n
end
local function tirar(e)
	local i = table.find(lutadores, e)
	if i then table.remove(lutadores, i) end
	Combate.remover(e)
end
local function limpar()
	for i = #lutadores, 1, -1 do tirar(lutadores[i]) end
	fase = "vazio"
end
local function aoSair(e, vivo)
	local player = e.player
	tirar(e)
	if player.Parent then
		player:SetAttribute("Modo", "Lobby")
		if vivo then Util.voltarLobby(player) end
	end
	if pessoas() == 0 then limpar() end
end
local function aoZerar(e, autor)
	e.modelo:SetAttribute("Quebrado", true)
	if autor and autor ~= e and Combate.ents[autor.id] then
		autor.feitos += 1
		if autor.player then
			PlayerData.addCoins(autor.player, Config.Recompensas.destruido)
			local d = PlayerData.get(autor.player)
			if d then d.KartsDestruidos = (d.KartsDestruidos or 0) + 1 end
			Util.big(autor.player, "💥 DESTRUIU " .. e.nome .. "! +" .. Config.Recompensas.destruido, 1.5)
		end
	end
	if e.player then Util.big(e.player, "💥 SEU KART FOI DESTRUÍDO!", 2) end
	task.delay(RENASCE, function()
		if not Combate.ents[e.id] then return end
		Combate.mover(e, pontoLivre())
		e.vida = e.vidaMax
		e.modelo:SetAttribute("Vida", e.vida)
		e.modelo:SetAttribute("Quebrado", nil)
		e.ultimoAutor = nil
		Combate.proteger(e, 2.5)
	end)
end
local function preparar(e)
	e.aoSair, e.aoZerar, e.batidaEm = aoSair, aoZerar, {}
	e.aoVoltar = function(x) Combate.mover(x, pontoLivre()) end
	table.insert(lutadores, e)
end
local function novoRobo(n)
	local cf = ponto(n)
	local e = Combate.robo(n, cf, "destruicao", 1 + n % 3)
	e.v, e.yaw = 0, math.atan2(-cf.LookVector.X, -cf.LookVector.Z)
	preparar(e)
	Combate.estadoRobo(e, true)
	if fase == "luta" then Combate.ligar(e) end
end

local function entrar(player)
	if fase == "fim" then Util.big(player, "💥 A luta está acabando. Volte em instantes!", 2) return end
	if pessoas() >= A.VAGAS then Util.big(player, "💥 Arena cheia! Volte em instantes.", 2) return end
	if fase == "vazio" then
		fase, faseEm = "preparo", os.clock()
		for n = 2, A.VAGAS do novoRobo(n) end
	else -- entra no lugar de um robô
		for _, e in lutadores do if e.robo then tirar(e) break end end
	end
	player:SetAttribute("Modo", "Destruicao")
	local e = Combate.jogador(player, pontoLivre(), "destruicao", aoSair)
	if not e then
		player:SetAttribute("Modo", "Lobby")
		if pessoas() == 0 then limpar() end
		return
	end
	preparar(e)
	if fase == "luta" then Combate.ligar(e) Combate.proteger(e, 3) end
	Util.big(player, "💥 ARENA DE DESTRUIÇÃO\nDestrua o máximo de karts em 3 minutos!", 3.5)
end

---------------------------------------------------------------- robôs
local function robo(e, dt, agora)
	if e.vida <= 0 then
		e.v, e.vel = 0, Vector3.zero
		return
	end
	if agora > (e.pensaEm or 0) then
		e.pensaEm = agora + e.rng:NextNumber(0.7, 1.6)
		local melhor, q = math.huge, nil
		for _, o in lutadores do
			if o ~= e and o.vida > 0 then
				local d = (o.pos - e.pos).Magnitude * (o.player and 0.85 or 1) * e.rng:NextNumber(0.7, 1.3)
				if d < melhor then melhor, q = d, o end
			end
		end
		e.alvo = q
		e.desvio = Vector3.new(e.rng:NextNumber(-28, 28), 0, e.rng:NextNumber(-28, 28))
		e.atirando = e.rng:NextNumber() < 0.7
		if e.item and agora - e.itemEm > 2 then Combate.usarItem(e) end
	end
	local destino = e.alvo and Combate.ents[e.alvo.id] and e.alvo.pos + e.desvio or A.CENTRO + Vector3.new(80, 0, 0)
	local quero = (destino - e.pos) * PLANO
	quero = quero.Magnitude > 1 and quero.Unit or e.dir
	for _, o in OBST do -- contorna
		local d = (e.pos - A.CENTRO - Vector3.new(o[1], 0, o[2])) * PLANO
		local m = d.Magnitude
		if m < o[3] + 26 and m > 0.1 then
			local lado = d.Unit:Cross(Vector3.yAxis)
			if lado:Dot(quero) < 0 then lado = -lado end
			quero += (d.Unit + lado) * (1 - math.max(0, m - o[3]) / 26) * 2
		end
	end
	local r = e.pos - A.CENTRO
	if math.abs(r.X) > A.X - 24 then quero += Vector3.new(-math.sign(r.X) * 2, 0, 0) end
	if math.abs(r.Z) > A.Z - 24 then quero += Vector3.new(0, 0, -math.sign(r.Z) * 2) end
	local yaw = math.atan2(-quero.X, -quero.Z)
	local dif = (yaw - e.yaw + math.pi) % (2 * math.pi) - math.pi
	local tonto = agora < e.tontoAte
	e.yaw += math.clamp(dif, -2.4 * dt, 2.4 * dt)
	local alvo = tonto and 0 or (agora < e.turboAte and 105 or 68) * (math.abs(dif) > 1.2 and 0.6 or 1)
	e.v += math.clamp(alvo - e.v, -110 * dt, 50 * dt)
	e.dir = Vector3.new(-math.sin(e.yaw), 0, -math.cos(e.yaw))
	local pos = e.pos + e.dir * e.v * dt
	for _, o in OBST do -- nunca entra no obstáculo
		local c = A.CENTRO + Vector3.new(o[1], 0, o[2])
		local d = (pos - c) * PLANO
		if d.Magnitude < o[3] and d.Magnitude > 0.1 then pos = c + d.Unit * o[3] end
	end
	r = pos - A.CENTRO
	e.pos = A.CENTRO + Vector3.new(math.clamp(r.X, 7 - A.X, A.X - 7), 0.6, math.clamp(r.Z, 7 - A.Z, A.Z - 7))
	e.vel = e.dir * e.v
end

-- batida: quem vem mais rápido de frente machuca o outro
local function batidas(agora)
	for i, a in lutadores do
		for j = i + 1, #lutadores do
			local b = lutadores[j]
			if a.vida <= 0 or b.vida <= 0 or (a.pos - b.pos).Magnitude > 10 or agora < (a.batidaEm[b.id] or 0) then continue end
			local d = (b.pos - a.pos) * PLANO
			d = d.Magnitude > 0.1 and d.Unit or a.dir
			local fa, fb = math.max(0, a.vel:Dot(d)), math.max(0, -b.vel:Dot(d))
			if fa + fb < 45 then continue end
			a.batidaEm[b.id] = agora + 0.9
			if fa >= fb then Combate.dano(b, (fa + fb) * 0.22, a) else Combate.dano(a, (fa + fb) * 0.22, b) end
			for _, x in { { a, -d }, { b, d } } do
				if x[1].player then ReplicatedStorage.Remotes.Kart:FireClient(x[1].player, "batida", x[2]) else x[1].v *= 0.2 end
			end
		end
	end
end

---------------------------------------------------------------- laço
local function ranking()
	local t = table.clone(lutadores)
	table.sort(t, function(a, b) if a.feitos ~= b.feitos then return a.feitos > b.feitos end return a.id < b.id end)
	return t
end
local acum, hudEm = 0, 0
RunService.Heartbeat:Connect(function(dt)
	if fase == "vazio" then return end
	local agora = os.clock()
	if fase == "preparo" then
		local falta = PREPARO - (agora - faseEm)
		for _, e in lutadores do if e.player then e.player:SetAttribute("Hud", "💥 A luta começa em " .. math.max(0, math.ceil(falta))) end end
		if falta <= 0 then
			fase, faseEm = "luta", agora
			for _, e in lutadores do
				Combate.ligar(e)
				if e.player then Util.big(e.player, "DESTRUIÇÃO! 💥", 1.3) end
			end
		end
		return
	end
	if fase ~= "luta" then return end
	for _, e in lutadores do if e.robo then robo(e, dt, agora) end end
	acum += dt
	if acum < 0.08 then return end
	acum = 0
	pegarCaixas()
	batidas(agora)
	for _, e in lutadores do
		if e.robo then Combate.estadoRobo(e) end
		if e.player and (e.pos.Y < A.CENTRO.Y - 25) then e.aoVoltar(e) end
		if e.vida > 0 and e.vida < e.vidaMax and agora - (e.ultimoDano or 0) > 6 then Combate.curar(e, 0.8) end -- conserta sozinho
	end
	for _, c in caixotes do
		if agora < c.volta then continue end
		if c.sumida then c.sumida, c.peca.Transparency = false, 0 end
		for _, e in lutadores do
			if (e.pos - c.pos).Magnitude < 8 then
				c.volta, c.sumida, c.peca.Transparency = agora + 15, true, 1
				ReplicatedStorage.Remotes.Kart:FireAllClients("caixote", c.pos)
				if e.player then PlayerData.addCoins(e.player, 4) end
				break
			end
		end
	end
	if agora > hudEm then
		hudEm = agora + 0.25
		local resta = math.max(0, A.TEMPO - (agora - faseEm))
		local r = ranking()
		for i, e in r do
			e.modelo:SetAttribute("Lugar", i)
			if e.player then e.player:SetAttribute("Hud", string.format("💥 %dº lugar  •  %d destruídos  •  Líder: %s (%d)  •  %d:%02d", i, e.feitos, r[1].nome, r[1].feitos, resta // 60, math.floor(resta % 60))) end
		end
		if resta <= 0 then
			fase = "fim"
			for i, e in r do
				e.atirando = false
				e.invulAte = agora + 60
				if e.player then
					local premio = Config.Recompensas.destruicao[i] or 50
					PlayerData.addCoins(e.player, premio)
					Util.big(e.player, (i <= 3 and ({ "🥇", "🥈", "🥉" })[i] or "💥") .. " " .. i .. "º LUGAR com " .. e.feitos .. " destruídos!\n+" .. premio .. " 💰", 5)
				end
			end
			task.delay(5, function()
				for _, e in table.clone(lutadores) do if e.player then aoSair(e, true) end end
				limpar()
			end)
		end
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
	for _, e in lutadores do if e.player == player then aoSair(e, false) break end end
end)
