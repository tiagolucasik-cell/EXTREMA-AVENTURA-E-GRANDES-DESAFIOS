-- MODO ARENA: ondas de zumbis cada vez mais fortes. Tipos, chefões e em que onda aparecem: MonstroConfig
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local MonstroConfig = require(ReplicatedStorage:WaitForChild("MonstroConfig"))
local MonstroBuilder = require(script.Parent.MonstroBuilder)
local Poderes = require(script.Parent.ChefePoderes)

local arena = workspace:WaitForChild("Arena")
local spawnFolder = arena:WaitForChild("SpawnsZumbi")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalArena")
local exitPad = arena:WaitForChild("Saida")
local arrival = arena:WaitForChild("Chegada")
local weaponFolder = ServerStorage:WaitForChild("Armas")
local kitTemplate = ServerStorage:WaitForChild("Kit Médico")

local zombiesFolder = Instance.new("Folder")
zombiesFolder.Name = "Zumbis"
zombiesFolder.Parent = workspace

local ZOMBIE_HIT_COOLDOWN = 1
local INTERMISSION = 5
local CHAO = 2 -- topo da grama (o terreno cobre a placa do chão)

-- monstros atravessam uns aos outros e os jogadores: sem isso os grandes sobem na cabeça de todo mundo
local PhysicsService = game:GetService("PhysicsService")
PhysicsService:RegisterCollisionGroup("Monstros")
PhysicsService:RegisterCollisionGroup("NaArena")
PhysicsService:CollisionGroupSetCollidable("Monstros", "Monstros", false)
PhysicsService:CollisionGroupSetCollidable("Monstros", "NaArena", false)
-- lápides e postes só seguram jogador: monstro atravessa, senão a horda enrosca
PhysicsService:RegisterCollisionGroup("Tumulos")
PhysicsService:CollisionGroupSetCollidable("Monstros", "Tumulos", false)
-- fantasma também atravessa as criptas (só o muro e o chão seguram)
PhysicsService:RegisterCollisionGroup("Fantasmas")
PhysicsService:RegisterCollisionGroup("Criptas")
for _, g in { "Fantasmas", "Monstros", "NaArena", "Tumulos", "Criptas" } do
	PhysicsService:CollisionGroupSetCollidable("Fantasmas", g, false)
end
for _, p in arena:GetChildren() do
	if p.Name == "Pilar" then p.CollisionGroup = "Criptas" end
end
task.spawn(function()
	for _, p in arena:WaitForChild("Cemiterio"):WaitForChild("Tumulos"):GetChildren() do
		if p:IsA("BasePart") then p.CollisionGroup = "Tumulos" end
	end
end)
local function grupoDeColisao(player: Player, grupo: string)
	for _, p in player.Character and player.Character:GetDescendants() or {} do
		if p:IsA("BasePart") then p.CollisionGroup = grupo end
	end
end

local wave = 0
local zombies = {} -- [model] = estado do zumbi (ver makeZombie)

---------------------------------------------------------------- jogadores
local function arenaPlayers()
	local list = {}
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Modo") == "Arena" and Util.alive(p) then
			table.insert(list, p)
		end
	end
	return list
end

local function removeItems(player: Player)
	for _, container in { player:FindFirstChild("Backpack"), player.Character } do
		if container then
			for _, t in container:GetChildren() do
				if t:IsA("Tool") and t:GetAttribute("DaArena") then t:Destroy() end
			end
		end
	end
	player:SetAttribute("ArmaAtual", nil)
end

local function giveWeapon(player: Player)
	local data = PlayerData.get(player)
	if not data then return end
	local def = Config.find(Config.Armas, data.Arma) or Config.Armas[1]
	if def.vip and not PlayerData.hasPass(player, "VIP") then def = Config.Armas[1] end
	local template = weaponFolder:FindFirstChild(def.id)
	if not template then return end

	-- remove a arma anterior (mantém o kit)
	for _, container in { player:FindFirstChild("Backpack"), player.Character } do
		if container then
			for _, t in container:GetChildren() do
				if t:IsA("Tool") and t:GetAttribute("Arma") then t:Destroy() end
			end
		end
	end

	local tool = template:Clone()
	tool:SetAttribute("DaArena", true)
	tool:SetAttribute("Arma", true)
	local baseGrip = template.Grip
	local lastSwing = 0
	tool.Activated:Connect(function()
		local now = os.clock()
		if now - lastSwing < def.recarga then return end
		lastSwing = now
		local _, root = Util.alive(player)
		if not root then return end

		tool.Grip = baseGrip * CFrame.Angles(math.rad(-80), 0, 0)
		task.delay(math.min(0.2, def.recarga * 0.6), function() tool.Grip = baseGrip end)

		local profile = PlayerData.get(player)
		local mult = 1 + 0.12 * (profile and profile.Melhorias.Dano or 0)
		local myHum = Util.alive(player)
		for model, z in table.clone(zombies) do
			if z.hum.Health > 0 then
				local offset = z.root.Position - root.Position
				local dist = offset.Magnitude - z.reach
				local inFront = dist < 3 or root.CFrame.LookVector:Dot(offset.Unit) > 0.2
				if dist <= def.alcance and (def.area or inFront) then
					model:SetAttribute("UltimoGolpe", player.UserId)
					z.hum:TakeDamage(def.dano * mult)
					if not z.pesado then
						z.root.AssemblyLinearVelocity = offset.Unit * def.empurrao + Vector3.new(0, 20, 0)
					end
					if def.rouboVida and myHum then
						myHum.Health = math.min(myHum.MaxHealth, myHum.Health + def.rouboVida)
					end
					if def.congela then
						z.frozenUntil = os.clock() + 2.5
						if not z.ocupado then z.hum.WalkSpeed = z.baseSpeed * (z.boss and 0.6 or 0.3) end
						model:SetAttribute("Congelado", true)
					end
				end
			end
		end
	end)
	tool.Parent = player:WaitForChild("Backpack")
	player:SetAttribute("ArmaAtual", def.id)
end

local function refreshKit(player: Player)
	local data = PlayerData.get(player)
	local existing = nil
	for _, container in { player:FindFirstChild("Backpack"), player.Character } do
		if container then
			for _, t in container:GetChildren() do
				if t:IsA("Tool") and t:GetAttribute("Kit") then existing = t end
			end
		end
	end
	local count = data and data.Kits or 0
	if count <= 0 then
		if existing then existing:Destroy() end
		return
	end
	if existing then
		existing.ToolTip = "Curar (" .. count .. " restantes)"
		return
	end
	local kit = kitTemplate:Clone()
	kit:SetAttribute("DaArena", true)
	kit:SetAttribute("Kit", true)
	kit.ToolTip = "Curar (" .. count .. " restantes)"
	kit.Activated:Connect(function()
		local profile = PlayerData.get(player)
		local hum = Util.alive(player)
		if not profile or not hum or profile.Kits <= 0 then return end
		if hum.Health >= hum.MaxHealth then
			Util.big(player, "Vida já está cheia!", 1)
			return
		end
		profile.Kits -= 1
		hum.Health = math.min(hum.MaxHealth, hum.Health + Config.Kit.cura)
		Util.big(player, "💚 +" .. Config.Kit.cura .. " de vida", 1)
		PlayerData.replicate(player)
		if profile.Kits <= 0 then kit:Destroy() else kit.ToolTip = "Curar (" .. profile.Kits .. " restantes)" end
	end)
	kit.Parent = player:WaitForChild("Backpack")
end

local function enterArena(player: Player)
	local data = PlayerData.get(player)
	if not data then return end
	player:SetAttribute("Modo", "Arena")
	local hum = Util.alive(player)
	if hum then
		hum.MaxHealth = 100 + 20 * (data.Melhorias.Vida or 0)
		hum.Health = hum.MaxHealth
	end
	Util.teleport(player, arrival.CFrame + Vector3.new(math.random(-8, 8), 3, math.random(-8, 8)))
	grupoDeColisao(player, "NaArena")
	giveWeapon(player)
	refreshKit(player)
	Util.big(player, "🪦 CEMITÉRIO MALDITO: SOBREVIVA!", 2.5)
end

local function leaveArena(player: Player)
	player:SetAttribute("Modo", "Lobby")
	grupoDeColisao(player, "Default")
	removeItems(player)
	local hum = Util.alive(player)
	if hum then
		hum.MaxHealth = 100
		hum.Health = 100
	end
	Util.teleport(player, Util.LOBBY_CF)
end

local portalDebounce = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or portalDebounce[player] then return end
	if not Util.isReady(player) or player:GetAttribute("Modo") ~= "Lobby" then return end
	portalDebounce[player] = true
	enterArena(player)
	task.delay(1, function() portalDebounce[player] = nil end)
end)

exitPad.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if player and player:GetAttribute("Modo") == "Arena" then
		leaveArena(player)
	end
end)

Players.PlayerRemoving:Connect(function(p) portalDebounce[p] = nil end)

---------------------------------------------------------------- zumbis
local efeitos = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("ArenaFX") or Instance.new("RemoteEvent")
efeitos.Name = "ArenaFX"
efeitos.Parent = ReplicatedStorage.Remotes

local function fx(...)
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Modo") == "Arena" then efeitos:FireClient(p, ...) end
	end
end

local function zombieCount()
	local n = 0
	for _ in zombies do n += 1 end
	return n
end

local function grito(z, texto)
	z.model:SetAttribute("Fala", texto)
	task.delay(2.5, function()
		if z.model.Parent and z.model:GetAttribute("Fala") == texto then z.model:SetAttribute("Fala", nil) end
	end)
end

local function premiar(model, z)
	local killerId = model:GetAttribute("UltimoGolpe")
	local killer = killerId and Players:GetPlayerByUserId(killerId)
	local data = killer and PlayerData.get(killer)
	local reward = z.def.moedas or 0
	if not z.boss then reward += Config.Recompensas.abate + math.floor(wave / 2) end
	if data then
		data.Abates += 1
		PlayerData.addCoins(killer, reward)
		if z.tipo == "seu67" then data.Seu67Derrotado = (data.Seu67Derrotado or 0) + 1 end
	end
	if not z.boss then return end
	-- chefe é trabalho de equipe: quem está na arena ganha metade
	for _, p in Players:GetPlayers() do
		local naArena = p:GetAttribute("Modo") == "Arena"
		if naArena and p ~= killer then PlayerData.addCoins(p, math.floor(reward / 2)) end
		if z.tipo == "seu67" or z.tipo == "tita" then
			Util.big(p, "🏆 " .. z.def.nome .. " FOI DERROTADO" .. (killer and (" POR " .. killer.DisplayName:upper()) or "") .. "!", 4)
		elseif naArena then
			Util.big(p, z.def.icone .. " " .. z.def.nome .. ": VITÓRIA! +" .. (p == killer and reward or math.floor(reward / 2)) .. " 💰", 3)
		end
	end
end

-- o zumbi-bomba avisa no chão e explode: machuca jogadores e também outros zumbis
local function explodir(model, z)
	local pos = Vector3.new(z.root.Position.X, CHAO, z.root.Position.Z)
	fx("aviso", pos, 10, 0.7)
	task.wait(0.7)
	if #arenaPlayers() == 0 then return end
	fx("impacto", pos, 10, "fogo")
	Poderes.ferirArea(pos, 10, z.dano, 50)
	for outro, o in table.clone(zombies) do
		if o.hum.Health > 0 and (o.root.Position - pos).Magnitude < 12 + o.reach then
			outro:SetAttribute("UltimoGolpe", model:GetAttribute("UltimoGolpe"))
			o.hum:TakeDamage(90)
		end
	end
end

-- tipo: chave de MonstroConfig.Comuns ou MonstroConfig.Chefes
local function makeZombie(tipo: string, level: number, cf: CFrame)
	local boss = MonstroConfig.Chefes[tipo] ~= nil
	local def = MonstroConfig.Chefes[tipo] or MonstroConfig.Comuns[tipo]
	local s = def.escala * (boss and 1 or 0.94 + math.random() * 0.12)
	local model, root, head = MonstroBuilder.criar(tipo, cf, s, boss and def.nome or "Zumbi")
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then p.CollisionGroup = (def.fantasma or def.flutua) and "Fantasmas" or "Monstros" end
	end

	local hum = Instance.new("Humanoid")
	hum.RequiresNeck = false
	hum.BreakJointsOnDeath = false
	hum.HipHeight = 2 * s + (def.fantasma and 1 or def.flutua or 0)
	hum.MaxHealth = def.vida + level * def.porNivel
	if boss then hum.MaxHealth *= 1 + 0.6 * math.max(0, #arenaPlayers() - 1) end
	hum.WalkSpeed = boss and def.vel or math.min(def.vel + level * def.velNivel, def.velMax)
	hum.Health = hum.MaxHealth
	hum.DisplayName = " "
	hum.HealthDisplayType = boss and Enum.HumanoidHealthDisplayType.AlwaysOff or Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
	for _, estado in { "Climbing", "Swimming", "FallingDown", "Ragdoll", "Seated" } do
		hum:SetStateEnabled(Enum.HumanoidStateType[estado], false)
	end
	hum.Parent = model
	if boss then model:SetAttribute("Chefe", def.icone .. " " .. def.nome) end
	model.Parent = zombiesFolder
	root:SetNetworkOwner(nil)

	local z = { tipo = tipo, def = def, model = model, hum = hum, root = root, head = head, boss = boss, pesado = boss or def.pesado,
		reach = def.reach or 0, dano = def.dano, escala = s, cor = def.cor, level = level, lastHit = 0, lastPower = os.clock(),
		summoned = 0, baseSpeed = hum.WalkSpeed, frozenUntil = 0, desvio = 0, lado = 1, angulo = math.random() * math.pi * 2, ultimaPos = root.Position, checado = os.clock() }
	zombies[model] = z

	-- sai de baixo da terra (a subida é animada no cliente); aranhas já nascem do ovo
	if tipo ~= "aranhinha" then
		z.ocupado = true
		model:SetAttribute("Surge", boss and 1.6 or 1)
		fx("terra", Vector3.new(root.Position.X, CHAO, root.Position.Z), s)
		task.delay(boss and 1.6 or 1, function() z.ocupado = false end)
	end

	hum.Died:Connect(function()
		if zombies[model] ~= z then return end
		zombies[model] = nil
		premiar(model, z)
		task.delay(0.35, function() -- deixa o empurrão do golpe terminar e para o corpo (a queda é animada no cliente)
			if root.Parent then root.Anchored = true end
		end)
		task.delay(boss and 3.5 or 2, function() model:Destroy() end)
		if tipo == "explosivo" then explodir(model, z) end
	end)
	return z
end

local function clearZombies()
	zombies = {}
	zombiesFolder:ClearAllChildren()
end

-- teia e gancho deixam o jogador lento por um tempo
local lentoAte = {}
local function lento(player: Player, segundos: number)
	local novo = not lentoAte[player]
	lentoAte[player] = os.clock() + segundos
	if not novo then return end
	task.spawn(function()
		while player.Parent and lentoAte[player] and os.clock() < lentoAte[player] and player:GetAttribute("Modo") == "Arena" do
			local hum = Util.alive(player)
			if hum then hum.WalkSpeed = 7 end
			task.wait(0.1)
		end
		lentoAte[player] = nil
		local hum = Util.alive(player)
		if hum then hum.WalkSpeed = game.StarterPlayer.CharacterWalkSpeed end
	end)
end

do
	local paredes = {}
	for _, p in arena:GetChildren() do
		if p.Name == "Muro" or p.Name == "Pilar" then table.insert(paredes, p) end
	end
	Poderes.definirParedes(paredes)
end

Poderes.iniciar({
	fx = fx,
	fxPara = function(p, ...) efeitos:FireClient(p, ...) end,
	jogadores = arenaPlayers,
	criar = makeZombie,
	vivo = function(z) return zombies[z.model] == z and z.hum.Health > 0 end,
	-- golpe já lançado ainda cai se o chefe acabou de morrer, mas não depois de a arena ser limpa
	naArena = function(z) return z.model.Parent ~= nil end,
	total = zombieCount,
	lento = lento,
	grito = grito,
	centro = arrival.Position,
	chao = CHAO,
	pontos = spawnFolder:GetChildren(),
})

local atualizarHud -- definida no ciclo de ondas

local MAX_VIVOS = 18 -- o resto da onda espera a vez (deixa o jogo leve)
local function spawnWave(level: number)
	local points = spawnFolder:GetChildren()
	local centro = arrival.Position
	local chefes = MonstroConfig.chefesDaOnda(level)
	for i, tipo in chefes do
		local def = MonstroConfig.Chefes[tipo]
		local a = (i - 1) * math.pi * 2 / #chefes
		local pos = Vector3.new(centro.X + math.sin(a) * 55, CHAO + 0.5 + 3 * def.escala, centro.Z - math.cos(a) * 55)
		makeZombie(tipo, level, CFrame.lookAt(pos, Vector3.new(centro.X, pos.Y, centro.Z)))
	end
	local count = math.min(2 + level * 2, 46)
	if #chefes > 0 then count = math.floor(count / (level >= 10 and 3 or 2)) end
	for i = 1, count do
		while zombieCount() >= MAX_VIVOS do
			atualizarHud(count - i + 1)
			task.wait(0.5)
			if #arenaPlayers() == 0 or wave ~= level then return end
		end
		if #arenaPlayers() == 0 or wave ~= level then return end
		local sp = points[(i - 1) % #points + 1]
		local pos = sp.Position + Vector3.new(math.random(-3, 3), 4, math.random(-3, 3))
		-- toda onda tem pelo menos um arqueiro e uma cabeça de abóbora
		local tipo, arqueiros = i == 1 and "arqueiro" or i == 2 and "abobora" or MonstroConfig.sortear(level), 0
		for _, z in zombies do
			if z.def.arco then arqueiros += 1 end
		end
		if MonstroConfig.Comuns[tipo].arco and arqueiros >= MonstroConfig.MAX_ARQUEIROS then tipo = "esqueleto" end
		makeZombie(tipo, level, CFrame.lookAt(pos, Vector3.new(centro.X, pos.Y, centro.Z)))
		atualizarHud(count - i)
		task.wait(0.3)
	end
end

local function atacou(model)
	model:SetAttribute("Ataque", (model:GetAttribute("Ataque") or 0) + 1)
end

-- IA: persegue o jogador mais próximo, contorna pilares, morde quando encosta
local function pensar(model, z, targets)
	local now = os.clock()
	if z.frozenUntil > 0 and now > z.frozenUntil then
		z.frozenUntil = 0
		z.hum.WalkSpeed = z.baseSpeed
		model:SetAttribute("Congelado", nil)
	end
	if z.ocupado then return end
	local best, bestDist, bestHum = nil, math.huge, nil
	for _, p in targets do
		local hum, root = Util.alive(p)
		if root then
			local d = (root.Position - z.root.Position).Magnitude
			if d < bestDist then best, bestDist, bestHum = root, d, hum end
		end
	end
	if not best then
		z.hum:MoveTo(z.root.Position)
		return
	end
	if z.tipo == "explosivo" and bestDist < 6 then
		z.hum.Health = 0
		return
	end
	-- arqueiro: atira de longe, recua se o jogador chega perto, e anda quando uma cripta tapa a visão
	if z.def.arco and bestDist < z.def.alcance and Poderes.visao(z.root.Position, best.Position) then
		z.checado, z.ultimaPos = now, z.root.Position
		if now - z.lastPower > z.def.recarga then
			z.lastPower = now - math.random() * 0.8
			Poderes.flechas(z, best)
		elseif bestDist < 13 then
			local fuga = (z.root.Position - best.Position) * Vector3.new(1, 0, 1)
			z.hum:MoveTo(z.root.Position + (fuga.Magnitude > 0.1 and fuga.Unit or Vector3.xAxis) * 12)
		else
			z.hum:MoveTo(z.root.Position)
			Poderes.encarar(z, best.Position)
		end
		return
	end
	if z.def.fantasma and bestDist > 7 and bestDist < 32 and now - z.lastPower > z.def.recarga then
		z.lastPower = now + math.random() * 2
		Poderes.susto(z, best)
		return
	end
	if z.def.flutua and bestDist > 6 and bestDist < 24 and now - z.lastPower > z.def.recarga then
		z.lastPower = now + math.random() * 2
		Poderes.mergulho(z, best)
		return
	end
	if z.def.alcance and not z.def.arco and bestDist < z.def.alcance then
		z.hum:MoveTo(z.root.Position)
		z.checado = now
		if now - z.lastPower > 3.2 then
			z.lastPower = now
			atacou(model)
			Poderes.cuspe(z, best)
		end
	else
		-- parado contra um pilar: anda de lado por um instante
		if now - z.checado > 0.8 then
			if bestDist > 8 + z.reach and (z.root.Position - z.ultimaPos).Magnitude < 1.5 then
				z.desvio = now + 0.9
				z.lado = -z.lado
			end
			z.ultimaPos = z.root.Position
			z.checado = now
		end
		-- cada um mira um lado do jogador, para cercar em vez de empilhar
		local alvo = best.Position + Vector3.new(math.cos(z.angulo), 0, math.sin(z.angulo)) * math.min(bestDist * 0.35, 2.5 + z.reach * 0.3)
		if now < z.desvio then
			local d = ((alvo - z.root.Position) * Vector3.new(1, 0, 1)).Unit
			alvo = z.root.Position + (d * 0.3 + Vector3.new(-d.Z, 0, d.X) * z.lado) * 14
		end
		z.hum:MoveTo(alvo)
	end
	if bestDist < 4.5 + z.reach and now - z.lastHit > ZOMBIE_HIT_COOLDOWN then
		z.lastHit = now
		atacou(model)
		Poderes.encarar(z, best.Position)
		bestHum:TakeDamage(z.dano)
	end
end

local FALAS_67 = { "SEIS... SETE!", "67 anos de MALDADE!", "Na minha época zumbi era mais forte!", "Volta aqui, moleque!", "Cadê minha bengala?!" }
local function chefePensa(z)
	local now = os.clock()
	local frac = z.hum.Health / z.hum.MaxHealth
	if frac < 0.35 and not z.furia then
		z.furia = true
		z.baseSpeed *= 1.25
		if z.frozenUntil == 0 then z.hum.WalkSpeed = z.baseSpeed end
		z.model:SetAttribute("Furia", true)
		for _, p in arenaPlayers() do Util.big(p, "🔥 " .. z.def.nome .. " ENTROU EM FÚRIA!", 2) end
	end
	-- o 67 chama reforços quando perde 1/3 e 2/3 da vida
	if z.tipo == "seu67" then
		local stage = frac < 0.33 and 2 or (frac < 0.67 and 1 or 0)
		if stage > z.summoned then
			z.summoned = stage
			grito(z, "ZUMBIS, ATAQUEM!")
			for _, p in arenaPlayers() do Util.big(p, "👴 O SEU 67 chamou reforços!", 2) end
			local points = spawnFolder:GetChildren()
			for i = 1, 4 do
				makeZombie(MonstroConfig.sortear(z.level), z.level, CFrame.new(points[(i - 1) % #points + 1].Position + Vector3.new(0, 4, 0)))
			end
		end
	end
	if z.ocupado or now - z.lastPower < z.def.recarga * (z.furia and 0.7 or 1) or #arenaPlayers() == 0 then return end
	z.ocupado = true
	z.hum:MoveTo(z.root.Position)
	if z.tipo == "seu67" then grito(z, FALAS_67[math.random(#FALAS_67)]) end
	task.spawn(function()
		Poderes.usar(z)
		z.lastPower = os.clock()
		z.ocupado = false
	end)
end

task.spawn(function()
	while true do
		local targets = arenaPlayers()
		for model, z in table.clone(zombies) do
			-- caiu do mapa ou sumiu: tira da conta para a onda não travar
			if not z.root:IsDescendantOf(workspace) or z.root.Position.Y < -60 then
				zombies[model] = nil
				model:Destroy()
				continue
			end
			if z.hum.Health <= 0 then continue end
			pensar(model, z, targets)
			if z.boss and z.hum.Health > 0 then chefePensa(z) end
		end
		task.wait(0.2)
	end
end)

-- mantém arma/kit sincronizados com o que foi comprado/equipado na loja
task.spawn(function()
	while true do
		for _, p in arenaPlayers() do
			local data = PlayerData.get(p)
			if data then
				if p:GetAttribute("ArmaAtual") ~= data.Arma then giveWeapon(p) end
				refreshKit(p)
			end
		end
		task.wait(1)
	end
end)

-- TESTE (só no Studio): workspace:SetAttribute("DevOnda", 10) pula para a onda 10
if game:GetService("RunService"):IsStudio() then
	workspace:GetAttributeChangedSignal("DevOnda"):Connect(function()
		local n = tonumber(workspace:GetAttribute("DevOnda"))
		if n and n >= 1 then
			clearZombies()
			wave = n - 1
		end
	end)
end

---------------------------------------------------------------- ciclo de ondas
local function setHud(text: string)
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Modo") == "Arena" then
			p:SetAttribute("Hud", text)
		end
	end
end

function atualizarHud(faltam: number?)
	local chefe = false
	for _, z in zombies do chefe = chefe or z.boss end
	setHud("🧟 Onda " .. wave .. "  •  Monstros restantes: " .. zombieCount() + (faltam or 0) .. (chefe and "  •  👑 CHEFÃO!" or ""))
end

while true do
	task.wait(0.5)
	local players = arenaPlayers()

	if #players == 0 then
		if wave > 0 then
			wave = 0
			clearZombies()
		end
		continue
	end

	if zombieCount() == 0 then
		if wave > 0 then
			local bonus = Config.Recompensas.ondaPorNivel * wave
			for _, p in arenaPlayers() do
				PlayerData.addCoins(p, bonus)
				Util.big(p, "✅ ONDA " .. wave .. " CONCLUÍDA!  +" .. bonus .. " 💰", 2.5)
			end
		end
		for t = INTERMISSION, 1, -1 do
			setHud("Próxima onda em " .. t .. "...  (dica: compre melhorias no lobby!)")
			task.wait(1)
		end
		if #arenaPlayers() == 0 then continue end
		wave += 1
		for _, p in arenaPlayers() do
			local data = PlayerData.get(p)
			if data and data.MelhorOnda < wave then
				data.MelhorOnda = wave
				PlayerData.replicate(p)
			end
			local hum = Util.alive(p)
			if hum then hum.Health = math.min(hum.MaxHealth, hum.Health + 30) end
		end
		local nomes = {}
		for _, tipo in MonstroConfig.chefesDaOnda(wave) do
			table.insert(nomes, MonstroConfig.Chefes[tipo].icone .. " " .. MonstroConfig.Chefes[tipo].nome)
		end
		for _, p in arenaPlayers() do
			if #nomes == 0 then Util.big(p, "🧟 ONDA " .. wave, 2)
			elseif MonstroConfig.PorOnda[wave] then Util.big(p, "ONDA " .. wave .. " — " .. table.concat(nomes, " + "), 3)
			else Util.big(p, "💀 ONDA " .. wave .. " — CHEFÕES!", 3) end -- depois da 25 a dupla é sorteada
		end
		spawnWave(wave)
	end

	atualizarHud()
end
