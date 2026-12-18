-- COMBATE DE NAVES: arena separada no espaço, até 4 naves por partida.
-- Vagas sem jogador são pilotadas por robôs. O servidor decide todos os tiros e danos.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)

local arena = workspace:WaitForChild("Naves")
local CENTRO = arena:WaitForChild("Centro").Position
local asteroides = arena:WaitForChild("Asteroides")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalNaves")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Naves")

local MAX_NAVES = 4
local RAIO = 210
local PREPARO = 8
local DURACAO = 150
local META = 20 -- pontos para vencer antes do tempo
local VIDA = 100
local VEL, VEL_TURBO, ACEL, GIRO = 62, 95, 70, 2.1
local TIRO = { vel = 280, dano = 10, espera = 0.22, vida = 0.9, raio = 6 }
local MISSIL = { vel = 120, dano = 40, espera = 7, vida = 4, raio = 8, giro = 3.2 }
local PREMIOS = { 250, 150, 100, 60 }
local CORES = {
	Color3.fromRGB(70, 170, 255), Color3.fromRGB(255, 80, 80), Color3.fromRGB(90, 230, 110), Color3.fromRGB(255, 200, 60),
}

local frota = Instance.new("Folder")
frota.Name = "Frota"
frota.Parent = arena
local objetos = Instance.new("Folder")
objetos.Name = "Objetos"
objetos.Parent = arena

local rng = Random.new()
local fase, faseFim = "vazio", 0
local naves = {} -- lista de naves na partida
local piloto = {} -- [player] = nave
local tiros, misseis, bonus = {}, {}, {}
local proxBonus = 0
local rochas = {}
for _, a in asteroides:GetChildren() do table.insert(rochas, { pos = a.Position, raio = a.Size.X / 2 }) end

local function plano(v: Vector3) return Vector3.new(v.X, 0, v.Z) end
local function frente(h: number) return Vector3.new(-math.sin(h), 0, -math.cos(h)) end
local function paraTodos(...)
	for p in piloto do remote:FireClient(p, ...) end
end
local function avisar(texto, dur)
	for p in piloto do Util.big(p, texto, dur) end
end
local function viva(n) return n.morto == nil and n.core.Parent ~= nil end
local function pontoNasc(slot)
	local a = (slot - 1) * math.pi / 2 + math.pi / 4
	return CENTRO + Vector3.new(math.cos(a), 0, math.sin(a)) * (RAIO * 0.75)
end

---------------------------------------------------------------- montar nave
local function montar(slot: number, nome: string, comBanco: boolean)
	local cor = CORES[slot]
	local model = Instance.new("Model")
	model.Name = "Nave" .. slot
	local core = Instance.new("Part")
	core.Name = "Casco"
	core.Size = Vector3.new(6, 2, 10)
	core.Color = Color3.fromRGB(225, 230, 240)
	core.Material = Enum.Material.Metal
	core.Anchored = true
	core.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0, 0.3)
	core.Parent = model
	model.PrimaryPart = core
	local function peca(size, cf, c, mat, classe)
		local p = Instance.new(classe or "Part")
		p.Size = size
		p.Color = c
		p.Material = mat or Enum.Material.Metal
		p.CFrame = core.CFrame * cf
		p.CanCollide = false
		p.Massless = true
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = core
		w.Part1 = p
		w.Parent = p
		return p
	end
	peca(Vector3.new(4, 1.8, 6), CFrame.new(0, 0, -8), cor, nil, "WedgePart")
	for _, s in { -1, 1 } do
		peca(Vector3.new(8, 0.5, 5), CFrame.new(s * 6, -0.2, 2) * CFrame.Angles(0, s * -0.35, 0), cor)
		peca(Vector3.new(0.6, 0.6, 6), CFrame.new(s * 9, 0, -0.5), Color3.fromRGB(60, 60, 70))
		peca(Vector3.new(0.5, 3, 3), CFrame.new(s * 2.6, 2, 4) * CFrame.Angles(0, 0, s * -0.3), cor)
		local motor = peca(Vector3.new(1.6, 1.6, 1), CFrame.new(s * 1.8, 0, 5.4), Color3.fromRGB(120, 220, 255), Enum.Material.Neon)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = Vector3.new(-0.7, 0, 0.5), Vector3.new(0.7, 0, 0.5)
		a0.Parent, a1.Parent = motor, motor
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Lifetime = 0.35
		t.LightEmission = 1
		t.Color = ColorSequence.new(cor)
		t.Transparency = NumberSequence.new(0.2, 1)
		t.Parent = motor
	end
	local vidro = peca(Vector3.new(3.4, 2.4, 4), CFrame.new(0, 1.8, -1), Color3.fromRGB(120, 200, 255), Enum.Material.Glass)
	vidro.Transparency = 0.55
	local escudo = peca(Vector3.new(22, 22, 22), CFrame.new(), Color3.fromRGB(90, 200, 255), Enum.Material.ForceField)
	escudo.Shape = Enum.PartType.Ball
	escudo.Name = "Escudo"
	escudo.Transparency = 1
	escudo.CastShadow = false

	local att = Instance.new("Attachment")
	att.Parent = core
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = core
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = math.huge
	ao.Responsiveness = 25
	ao.Parent = core

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(130, 24)
	bb.StudsOffset = Vector3.new(0, 8, 0)
	bb.AlwaysOnTop = true
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.Text = nome
	tl.TextColor3 = cor
	tl.TextStrokeTransparency = 0.2
	tl.Font = Enum.Font.FredokaOne
	tl.TextScaled = true
	tl.Parent = bb
	bb.Parent = core

	local seat
	if comBanco then
		seat = Instance.new("VehicleSeat")
		seat.Name = "Banco"
		seat.Size = Vector3.new(2, 0.6, 2)
		seat.CFrame = core.CFrame * CFrame.new(0, 1.2, 0)
		seat.Transparency = 1
		seat.CanCollide = false
		seat.Massless = true
		seat.MaxSpeed = 0
		seat.Torque = 0
		seat.HeadsUpDisplay = false
		seat.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = core
		w.Part1 = seat
		w.Parent = seat
	end
	return model, core, lv, ao, seat, escudo
end

local function placar(n)
	n.model:SetAttribute("Vida", math.max(0, math.ceil(n.hp)))
	n.model:SetAttribute("Pontos", n.pontos)
end

local function criar(slot: number, player: Player?)
	local nome = player and player.DisplayName or ("🤖 Robô " .. slot)
	local model, core, lv, ao, seat, escudo = montar(slot, nome, player ~= nil)
	local pos = pontoNasc(slot)
	local dir = plano(CENTRO - pos)
	local n = {
		model = model, core = core, lv = lv, ao = ao, seat = seat, escudo = escudo, slot = slot, player = player,
		nome = nome, cor = CORES[slot], hp = VIDA, pontos = 0, heading = math.atan2(-dir.X, -dir.Z), speed = 0, roll = 0,
		invul = 0, escudoAte = 0, triploAte = 0, turboAte = 0, ultTiro = 0, ultMissil = 0, conns = {},
	}
	model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, n.heading, 0))
	ao.CFrame = CFrame.Angles(0, n.heading, 0)
	model:SetAttribute("Nome", nome)
	model:SetAttribute("Cor", n.cor)
	model:SetAttribute("UserId", player and player.UserId or 0)
	placar(n)
	model.Parent = frota
	table.insert(naves, n)
	return n
end

local function tirarNave(n)
	for _, c in n.conns do c:Disconnect() end
	local i = table.find(naves, n)
	if i then table.remove(naves, i) end
	n.model:Destroy()
end

local function slotLivre(soJogadores: boolean)
	for s = 1, MAX_NAVES do
		local ocupado = false
		for _, n in naves do
			if n.slot == s and (n.player or not soJogadores) then ocupado = true end
		end
		if not ocupado then return s end
	end
	return nil
end

local function contarPilotos()
	local c = 0
	for _ in piloto do c += 1 end
	return c
end

local function limpar()
	for i = #naves, 1, -1 do tirarNave(naves[i]) end
	tiros, misseis, bonus = {}, {}, {}
	objetos:ClearAllChildren()
	fase = "vazio"
end

---------------------------------------------------------------- entrar e sair
local function sair(player: Player, morreu: boolean?)
	local n = piloto[player]
	if not n then return end
	piloto[player] = nil
	tirarNave(n)
	if player.Parent and not morreu then
		player:SetAttribute("Modo", "Lobby")
		task.defer(Util.teleport, player, Util.LOBBY_CF)
	end
	if contarPilotos() == 0 then
		limpar()
	elseif fase ~= "fim" then
		criar(n.slot, nil) -- um robô assume a vaga
	end
end

local function entrar(player: Player)
	if piloto[player] then return end
	if fase == "fim" then
		Util.big(player, "🚀 Partida terminando... tente de novo em instantes!", 2)
		return
	end
	local slot = slotLivre(true)
	if not slot then
		Util.big(player, "🚀 Combate cheio (4/4)! Tente daqui a pouco.", 2)
		return
	end
	local hum = Util.alive(player)
	if not hum or not PlayerData.get(player) then return end

	for _, n in naves do
		if n.slot == slot then tirarNave(n) break end
	end
	if fase == "vazio" then
		fase, faseFim = "preparo", os.clock() + PREPARO
		proxBonus = os.clock() + PREPARO + 5
	end
	local n = criar(slot, player)
	piloto[player] = n
	player:SetAttribute("Modo", "Naves")
	for s = 1, MAX_NAVES do
		local tem = false
		for _, o in naves do if o.slot == s then tem = true end end
		if not tem then criar(s, nil) end
	end

	Util.teleport(player, n.seat.CFrame + Vector3.new(0, 3, 0))
	n.seat:Sit(hum)
	table.insert(n.conns, n.seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if n.seat.Occupant == nil and piloto[player] == n then sair(player) end
	end))
	table.insert(n.conns, hum.Died:Connect(function() sair(player, true) end))
	Util.big(player, "🚀 COMBATE DE NAVES! " .. META .. " pontos vencem", 3)
end

---------------------------------------------------------------- combate
local function pontuar(autor, alvo)
	if not autor or autor == alvo or not table.find(naves, autor) then return end
	local p = alvo.player and 3 or 2
	autor.pontos += p
	placar(autor)
	if autor.player then Util.big(autor.player, "💥 " .. alvo.nome .. " destruído! +" .. p, 1.2) end
end

local function dano(alvo, valor, autor)
	local agora = os.clock()
	if fase ~= "luta" or not viva(alvo) or agora < alvo.invul then return end
	if agora < alvo.escudoAte then valor *= 0.25 end
	alvo.hp -= valor
	placar(alvo)
	if autor and autor.player then remote:FireClient(autor.player, "acerto") end
	if alvo.player then remote:FireClient(alvo.player, "dano") end
	if alvo.hp > 0 then return end
	paraTodos("explosao", alvo.core.Position, alvo.cor)
	pontuar(autor, alvo)
	-- renasce: fica presa no ponto de partida por 2,5 s
	alvo.morto = agora + 2.5
	alvo.speed = 0
	alvo.core.Anchored = true
	local pos = pontoNasc(rng:NextInteger(1, MAX_NAVES))
	local dir = plano(CENTRO - pos)
	alvo.heading = math.atan2(-dir.X, -dir.Z)
	alvo.ao.CFrame = CFrame.Angles(0, alvo.heading, 0)
	alvo.model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, alvo.heading, 0))
	if alvo.player then Util.big(alvo.player, "💥 Sua nave explodiu! Voltando...", 2) end
end

-- mira assistida: se tem inimigo perto da frente da nave, mira onde ele vai estar
local function mirar(n, cone, alcance, velTiro)
	local pos, dir = n.core.Position, frente(n.heading)
	local melhor, melhorAng, achado = dir, cone, nil
	for _, o in naves do
		if o ~= n and viva(o) then
			local d = plano(o.core.Position - pos)
			if d.Magnitude > 1 and d.Magnitude < alcance then
				local futuro = d + plano(o.core.AssemblyLinearVelocity) * (d.Magnitude / velTiro)
				local ang = math.acos(math.clamp(dir:Dot(d.Unit), -1, 1))
				if ang < melhorAng then melhor, melhorAng, achado = futuro.Unit, ang, o end
			end
		end
	end
	return melhor, achado
end

local function atirar(n)
	local agora = os.clock()
	if fase ~= "luta" or not viva(n) or agora - n.ultTiro < (n.player and TIRO.espera or 0.55) then return end
	n.ultTiro = agora
	local base = mirar(n, math.rad(14), 220, TIRO.vel)
	local leque = agora < n.triploAte and { -0.14, 0, 0.14 } or { 0 }
	for _, a in leque do
		local dir = CFrame.Angles(0, a, 0):VectorToWorldSpace(base)
		local pos = n.core.Position + dir * 12
		pos = Vector3.new(pos.X, CENTRO.Y, pos.Z)
		table.insert(tiros, { pos = pos, dir = dir, fim = agora + TIRO.vida, dono = n, dano = n.player and TIRO.dano or 6 })
		paraTodos("tiro", pos, dir, n.cor)
	end
end

local function lancarMissil(n)
	local agora = os.clock()
	if fase ~= "luta" or not viva(n) or agora - n.ultMissil < MISSIL.espera then return end
	n.ultMissil = agora
	n.model:SetAttribute("Missil", workspace:GetServerTimeNow() + MISSIL.espera)
	local dir, alvo = mirar(n, math.rad(50), 320, MISSIL.vel)
	local p = Instance.new("Part")
	p.Name = "Missil"
	p.Size = Vector3.new(1.2, 1.2, 4)
	p.Color = n.cor
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	local pos = n.core.Position + dir * 12
	p.CFrame = CFrame.lookAt(pos, pos + dir)
	local fogo = Instance.new("Fire")
	fogo.Size = 5
	fogo.Parent = p
	p.Parent = objetos
	table.insert(misseis, { part = p, pos = pos, dir = dir, alvo = alvo, fim = agora + MISSIL.vida, dono = n })
end

remote.OnServerEvent:Connect(function(player, acao)
	local n = piloto[player]
	if not n then return end
	if acao == "tiro" then atirar(n)
	elseif acao == "missil" then lancarMissil(n)
	elseif acao == "sair" then sair(player) end
end)

-- distância do ponto p ao segmento a-b (para tiros rápidos não atravessarem)
local function distSeg(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (p - (a + ab * t)).Magnitude
end
local function bateu(a, b, raio, dono)
	for _, o in naves do
		if o ~= dono and viva(o) and distSeg(o.core.Position, a, b) < raio then return o end
	end
	for _, r in rochas do
		if distSeg(r.pos, a, b) < r.raio then return "rocha" end
	end
	return nil
end

---------------------------------------------------------------- itens de bônus
local BONUS = {
	{ id = "vida", icone = "🔧", cor = Color3.fromRGB(80, 255, 120), texto = "🔧 Nave consertada! +50" },
	{ id = "escudo", icone = "🛡️", cor = Color3.fromRGB(90, 200, 255), texto = "🛡️ ESCUDO por 8 s!" },
	{ id = "triplo", icone = "⚡", cor = Color3.fromRGB(255, 220, 60), texto = "⚡ TIRO TRIPLO por 10 s!" },
	{ id = "turbo", icone = "🔥", cor = Color3.fromRGB(255, 120, 40), texto = "🔥 TURBO por 6 s!" },
}
local function soltarBonus()
	local def = BONUS[rng:NextInteger(1, #BONUS)]
	local pos
	for _ = 1, 12 do
		local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, RAIO * 0.8)
		pos = CENTRO + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local livre = true
		for _, k in rochas do
			if (k.pos - pos).Magnitude < k.raio + 8 then livre = false end
		end
		if livre then break end
	end
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.one * 6
	p.Position = pos
	p.Color = def.cor
	p.Material = Enum.Material.Neon
	p.Transparency = 0.35
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(44, 44)
	bb.AlwaysOnTop = true
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = def.icone
	t.TextScaled = true
	t.Parent = bb
	bb.Parent = p
	p.Parent = objetos
	table.insert(bonus, { part = p, pos = pos, def = def })
end
local function pegarBonus(n, def)
	local agora = os.clock()
	if def.id == "vida" then n.hp = math.min(VIDA, n.hp + 50) placar(n)
	elseif def.id == "escudo" then n.escudoAte = agora + 8
	elseif def.id == "triplo" then n.triploAte = agora + 10
	else n.turboAte = agora + 6 end
	if n.player then Util.big(n.player, def.texto, 1.2) end
end

---------------------------------------------------------------- robôs
local function pilotarRobo(n)
	local pos = n.core.Position
	local alvo, dist = nil, math.huge
	for _, o in naves do
		if o ~= n and viva(o) then
			local d = plano(o.core.Position - pos).Magnitude
			if d < dist then alvo, dist = o, d end
		end
	end
	local querer = alvo and plano(alvo.core.Position - pos) or plano(CENTRO - pos)
	-- desvia do asteroide que estiver na frente
	local f = frente(n.heading)
	for _, r in rochas do
		local d = plano(r.pos - pos)
		if d.Magnitude < r.raio + 30 and d.Magnitude > 0.1 and f:Dot(d.Unit) > 0.6 then
			local lado = Vector3.new(-d.Z, 0, d.X)
			querer = lado * (lado:Dot(f) >= 0 and 1 or -1)
		end
	end
	if plano(pos - CENTRO).Magnitude > RAIO * 0.95 then querer = plano(CENTRO - pos) end
	local dif = math.atan2(-querer.X, -querer.Z) - n.heading
	dif = (dif + math.pi) % (2 * math.pi) - math.pi
	if alvo and dist < 150 and math.abs(dif) < 0.2 then
		atirar(n)
		if rng:NextNumber() < 0.01 then lancarMissil(n) end
	end
	return (dist < 35 and 0.3 or 0.8), math.clamp(-dif * 2.5, -1, 1)
end

---------------------------------------------------------------- simulação
RunService.Heartbeat:Connect(function(dt)
	if fase == "vazio" then return end
	local agora = os.clock()
	for _, n in table.clone(naves) do
		if not n.core.Parent then
			if n.player then sair(n.player) else tirarNave(n) end
			continue
		end
		n.escudo.Transparency = (agora < n.escudoAte or agora < n.invul) and 0 or 1
		if n.morto then
			if agora < n.morto then continue end
			n.morto = nil
			n.hp = VIDA
			n.invul = agora + 2
			placar(n)
		end
		if fase ~= "luta" then
			n.core.Anchored = true
			continue
		end
		if n.core.Anchored then
			n.core.Anchored = false
			if not n.player then n.core:SetNetworkOwner(nil) end
		end

		local acel, curva
		if n.player then
			acel, curva = n.seat.ThrottleFloat, n.seat.SteerFloat
		else
			acel, curva = pilotarRobo(n)
		end
		local max = agora < n.turboAte and VEL_TURBO or VEL
		local querer = acel >= 0 and (0.35 + 0.65 * acel) * max or 0.1 * max -- nunca para de vez
		n.speed += math.clamp(querer - n.speed, -ACEL * dt, ACEL * dt)
		n.heading -= curva * GIRO * dt
		n.roll += (-curva * 0.55 - n.roll) * math.min(1, dt * 6)

		local pos = n.core.Position
		local v = frente(n.heading) * n.speed
		local fora = plano(pos - CENTRO)
		if fora.Magnitude > RAIO then v -= fora.Unit * (40 + (fora.Magnitude - RAIO) * 4) end
		n.lv.VectorVelocity = Vector3.new(v.X, (CENTRO.Y - pos.Y) * 4, v.Z)
		n.ao.CFrame = CFrame.Angles(0, n.heading, 0) * CFrame.Angles(0, 0, n.roll)

		for i = #bonus, 1, -1 do
			if (bonus[i].pos - pos).Magnitude < 11 then
				pegarBonus(n, bonus[i].def)
				bonus[i].part:Destroy()
				table.remove(bonus, i)
			end
		end
	end

	for i = #tiros, 1, -1 do
		local t = tiros[i]
		local novo = t.pos + t.dir * TIRO.vel * dt
		local alvo = bateu(t.pos, novo, TIRO.raio, t.dono)
		t.pos = novo
		if alvo or agora > t.fim then
			table.remove(tiros, i)
			if alvo and alvo ~= "rocha" then dano(alvo, t.dano, t.dono) end
		end
	end
	for i = #misseis, 1, -1 do
		local m = misseis[i]
		if m.alvo and viva(m.alvo) then
			local d = plano(m.alvo.core.Position - m.pos)
			if d.Magnitude > 0.1 then m.dir = m.dir:Lerp(d.Unit, math.min(1, MISSIL.giro * dt)).Unit end
		end
		local novo = m.pos + m.dir * MISSIL.vel * dt
		local alvo = bateu(m.pos, novo, MISSIL.raio, m.dono)
		m.pos = novo
		if alvo or agora > m.fim then
			table.remove(misseis, i)
			m.part:Destroy()
			paraTodos("explosao", m.pos, m.dono.cor)
			if alvo and alvo ~= "rocha" then dano(alvo, MISSIL.dano, m.dono) end
		else
			m.part.CFrame = CFrame.lookAt(m.pos, m.pos + m.dir)
		end
	end
	if fase == "luta" and agora > proxBonus then
		proxBonus = agora + 7
		if #bonus < 5 then soltarBonus() end
	end
end)

---------------------------------------------------------------- partida
local function terminar()
	fase, faseFim = "fim", os.clock() + 6
	local ordem = table.clone(naves)
	table.sort(ordem, function(a, b)
		if a.pontos ~= b.pontos then return a.pontos > b.pontos end
		return a.slot < b.slot
	end)
	for lugar, n in ordem do
		if n.player then
			local premio = PREMIOS[lugar] + n.pontos * 5
			local data = PlayerData.get(n.player)
			if data and lugar == 1 then data.NavesVitorias = (data.NavesVitorias or 0) + 1 end
			PlayerData.addCoins(n.player, premio)
			Util.big(n.player, (lugar == 1 and "🏆 VITÓRIA! " or ("🚀 " .. lugar .. "º lugar!  Venceu: " .. ordem[1].nome .. "  ")) .. "+" .. premio .. " 💰", 5)
		end
	end
end

task.spawn(function()
	local ultimo = nil
	while true do
		task.wait(0.2)
		if fase == "vazio" then continue end
		local resta = math.max(0, math.ceil(faseFim - os.clock()))
		local maior = 0
		for _, n in naves do maior = math.max(maior, n.pontos) end
		if fase == "preparo" then
			if resta ~= ultimo and resta <= 3 and resta > 0 then avisar(tostring(resta), 0.9) end
			ultimo = resta
			if resta == 0 then
				fase, faseFim = "luta", os.clock() + DURACAO
				avisar("🚀 LUTEM!", 1.2)
			end
		elseif fase == "luta" then
			if resta == 0 or maior >= META then terminar() end
		elseif resta == 0 then
			local lista = {}
			for p in piloto do table.insert(lista, p) end
			for _, p in lista do sair(p) end
			limpar()
			continue
		end
		for p, n in piloto do
			local txt = fase == "preparo" and ("🚀 Começa em " .. resta .. "s  •  pilotos " .. contarPilotos() .. "/4")
				or fase == "luta" and string.format("🚀 %d:%02d  •  Pontos %d/%d", resta // 60, resta % 60, n.pontos, META)
				or "🏁 Fim de combate! Voltando ao lobby..."
			p:SetAttribute("Hud", txt)
		end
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
	sair(p, true)
end)

-- TESTE (só no Studio): workspace:SetAttribute("DevNaves", "fim") encerra a partida na hora
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("DevNaves"):Connect(function()
		if workspace:GetAttribute("DevNaves") == "fim" and fase == "luta" then terminar() end
		workspace:SetAttribute("DevNaves", nil)
	end)
end
