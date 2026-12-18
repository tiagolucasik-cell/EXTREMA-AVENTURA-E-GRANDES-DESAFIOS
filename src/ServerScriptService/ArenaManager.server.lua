-- MODO ARENA: ondas de zumbis cada vez mais fortes, chefe a cada 5 ondas
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))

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

local ZOMBIE_DAMAGE = 12
local BOSS_DAMAGE = 30
local ZOMBIE_HIT_COOLDOWN = 1
local INTERMISSION = 5
local BOSS_EVERY = 5

local wave = 0
local zombies = {} -- [model] = {hum, root, lastHit, boss, reach}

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
		for model, z in zombies do
			if z.hum.Health > 0 then
				local offset = z.root.Position - root.Position
				local dist = offset.Magnitude - z.reach
				local inFront = dist < 3 or root.CFrame.LookVector:Dot(offset.Unit) > 0.2
				if dist <= def.alcance and (def.area or inFront) then
					model:SetAttribute("UltimoGolpe", player.UserId)
					z.hum:TakeDamage(def.dano * mult)
					if not z.boss then
						z.root.AssemblyLinearVelocity = offset.Unit * def.empurrao + Vector3.new(0, 20, 0)
					end
					if def.rouboVida and myHum then
						myHum.Health = math.min(myHum.MaxHealth, myHum.Health + def.rouboVida)
					end
					if def.congela then
						z.frozenUntil = os.clock() + 2.5
						z.hum.WalkSpeed = z.baseSpeed * 0.3
						local torso = model:FindFirstChild("Torso")
						if torso then torso.Color = Color3.fromRGB(150, 210, 255) end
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
	giveWeapon(player)
	refreshKit(player)
	Util.big(player, "🧟 SOBREVIVA!", 2)
end

local function leaveArena(player: Player)
	player:SetAttribute("Modo", "Lobby")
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
local function makeZombie(level: number, cf: CFrame, boss: boolean, seu67: boolean?, robo42: boolean?)
	local s = seu67 and 2.8 or (robo42 and 2.1 or (boss and 2.2 or 1))
	local model = Instance.new("Model")
	model.Name = seu67 and "SEU 67" or (robo42 and "ROBO 42" or (boss and "Chefe Zumbi" or "Zumbi"))

	local skin = seu67 and Color3.fromRGB(225, 200, 180) or (robo42 and Color3.fromRGB(160, 165, 178) or (boss and Color3.fromRGB(80, 130, 60) or Color3.fromRGB(110, 170, 90)))
	local cloth = seu67 and Color3.fromRGB(245, 245, 250) or (robo42 and Color3.fromRGB(55, 60, 75) or (boss and Color3.fromRGB(120, 20, 20) or Color3.fromRGB(70, 60, 120)))
	local function part(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * s
		p.Color = color
		p.CFrame = cf * CFrame.new(offset.Position * s)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end

	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(), skin)
	root.Transparency = 1
	local torso = part("Torso", Vector3.new(2, 2, 1), CFrame.new(), cloth)
	local head = part("Head", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 1.6, 0), skin)
	local limbs = {
		part("BracoE", Vector3.new(0.8, 0.8, 2.2), CFrame.new(-1.4, 0.5, -1), skin),
		part("BracoD", Vector3.new(0.8, 0.8, 2.2), CFrame.new(1.4, 0.5, -1), skin),
		part("PernaE", Vector3.new(0.9, 2, 1), CFrame.new(-0.5, -2, 0), Color3.fromRGB(60, 50, 40)),
		part("PernaD", Vector3.new(0.9, 2, 1), CFrame.new(0.5, -2, 0), Color3.fromRGB(60, 50, 40)),
	}
	for _, p in { torso, head, table.unpack(limbs) } do
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = p
		w.Parent = root
		if p ~= torso then p.CanCollide = false end
		p.Massless = true
	end
	for _, eyeX in { -0.3, 0.3 } do
		local eye = part("Olho", Vector3.new(0.25, 0.25, 0.1), CFrame.new(eyeX, 1.75, -0.6), Color3.fromRGB(255, 40, 40))
		eye.Material = Enum.Material.Neon
		eye.CanCollide = false
		eye.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = eye
		w.Parent = head
	end
	local function deco(name, size, offset, color, mat, target)
		local p = part(name, size, offset, color)
		p.Material = mat or Enum.Material.SmoothPlastic
		p.CanCollide = false
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = target or head
		w.Part1 = p
		w.Parent = p
		return p
	end
	if seu67 then
		-- cientista maluco de 67 anos: cabelo branco espetado, óculos, bigode, bengala e jaleco
		local grey = Color3.fromRGB(235, 235, 240)
		deco("CabeloE", Vector3.new(0.5, 0.9, 1.1), CFrame.new(-0.75, 1.9, 0.1), grey, Enum.Material.Fabric)
		deco("CabeloD", Vector3.new(0.5, 0.9, 1.1), CFrame.new(0.75, 1.9, 0.1), grey, Enum.Material.Fabric)
		deco("CabeloTras", Vector3.new(1.3, 0.9, 0.4), CFrame.new(0, 1.8, 0.65), grey, Enum.Material.Fabric)
		deco("Oculos", Vector3.new(1.1, 0.3, 0.1), CFrame.new(0, 1.75, -0.65), Color3.fromRGB(30, 30, 30), Enum.Material.Glass)
		deco("Bigode", Vector3.new(0.9, 0.18, 0.15), CFrame.new(0, 1.35, -0.62), grey, Enum.Material.Fabric)
		deco("Bengala", Vector3.new(0.2, 2.6, 0.2), CFrame.new(1.4, -1.2, -1.6), Color3.fromRGB(90, 55, 30), Enum.Material.Wood, root)
		deco("Gravata", Vector3.new(0.3, 1, 0.1), CFrame.new(0, 0.3, -0.55), Color3.fromRGB(200, 30, 30), nil, root)
		local badge = deco("Cracha", Vector3.new(0.8, 0.6, 0.08), CFrame.new(0.55, 0.5, -0.55), Color3.fromRGB(20, 20, 20), nil, root)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = "67"
		t.TextColor3 = Color3.fromRGB(30, 255, 200)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.Parent = sg
		sg.Parent = badge
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(30, 255, 200)
		glow.Range = 20
		glow.Brightness = 2
		glow.Parent = head
		local bb = Instance.new("BillboardGui")
		bb.Name = "Titulo"
		bb.Size = UDim2.fromOffset(260, 60)
		bb.StudsOffset = Vector3.new(0, 4, 0)
		bb.MaxDistance = 200
		local tt = Instance.new("TextLabel")
		tt.Name = "Texto"
		tt.Size = UDim2.fromScale(1, 1)
		tt.BackgroundTransparency = 1
		tt.Text = "👴 SEU 67  •  67 anos"
		tt.TextColor3 = Color3.fromRGB(30, 255, 200)
		tt.TextStrokeTransparency = 0
		tt.Font = Enum.Font.FredokaOne
		tt.TextScaled = true
		tt.Parent = bb
		bb.Parent = head
	elseif robo42 then
		-- robô assistente do SEU 67: visor vermelho, antena, canhões e o número 42
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") then p.Material = Enum.Material.DiamondPlate end
		end
		local red = Color3.fromRGB(255, 40, 40)
		deco("Visor", Vector3.new(1.1, 0.3, 0.1), CFrame.new(0, 1.7, -0.62), red, Enum.Material.Neon)
		deco("Antena", Vector3.new(0.12, 0.9, 0.12), CFrame.new(0, 2.6, 0), Color3.fromRGB(200, 200, 210), Enum.Material.Metal)
		deco("PontaAntena", Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, 3.05, 0), red, Enum.Material.Neon)
		for _, sx in { -1, 1 } do
			deco("Canhao", Vector3.new(0.5, 0.5, 1.4), CFrame.new(sx * 1.4, 0.5, -2.2), Color3.fromRGB(40, 40, 45), Enum.Material.Metal, root)
			deco("Ombreira", Vector3.new(0.9, 0.5, 1.2), CFrame.new(sx * 1.3, 1.1, 0), Color3.fromRGB(255, 170, 0), Enum.Material.Metal, root)
		end
		local badge = deco("Placa42", Vector3.new(1.2, 0.8, 0.08), CFrame.new(0, 0.3, -0.55), Color3.fromRGB(20, 20, 20), nil, root)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = "42"
		t.TextColor3 = Color3.fromRGB(255, 170, 0)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.Parent = sg
		sg.Parent = badge
		local glow = Instance.new("PointLight")
		glow.Color = red
		glow.Range = 16
		glow.Brightness = 2
		glow.Parent = head
		local trail0 = Instance.new("Attachment"); trail0.Position = Vector3.new(0, 1, 0); trail0.Parent = root
		local trail1 = Instance.new("Attachment"); trail1.Position = Vector3.new(0, -1, 0); trail1.Parent = root
		local trail = Instance.new("Trail")
		trail.Name = "RastroInvestida"
		trail.Attachment0 = trail0
		trail.Attachment1 = trail1
		trail.Color = ColorSequence.new(red, Color3.fromRGB(255, 170, 0))
		trail.LightEmission = 1
		trail.Lifetime = 0.4
		trail.Enabled = false
		trail.Parent = root
		local bb = Instance.new("BillboardGui")
		bb.Name = "Titulo"
		bb.Size = UDim2.fromOffset(240, 54)
		bb.StudsOffset = Vector3.new(0, 4, 0)
		bb.MaxDistance = 200
		local tt = Instance.new("TextLabel")
		tt.Name = "Texto"
		tt.Size = UDim2.fromScale(1, 1)
		tt.BackgroundTransparency = 1
		tt.Text = "🤖 ROBÔ 42"
		tt.TextColor3 = Color3.fromRGB(255, 170, 0)
		tt.TextStrokeTransparency = 0
		tt.Font = Enum.Font.FredokaOne
		tt.TextScaled = true
		tt.Parent = bb
		bb.Parent = head
	elseif boss then
		local crown = part("Coroa", Vector3.new(1.3, 0.4, 1.3), CFrame.new(0, 2.4, 0), Color3.fromRGB(255, 200, 40))
		crown.Material = Enum.Material.Neon
		crown.CanCollide = false
		crown.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = head
		w.Part1 = crown
		w.Parent = head
	end

	local hum = Instance.new("Humanoid")
	hum.HipHeight = 2 * s
	if seu67 then
		hum.MaxHealth = 6700 + level * 400
		hum.WalkSpeed = 13
	elseif robo42 then
		hum.MaxHealth = 4200 + level * 300
		hum.WalkSpeed = 15
	elseif boss then
		hum.MaxHealth = 600 + level * 120
		hum.WalkSpeed = 11 + level * 0.3
	else
		hum.MaxHealth = 60 + level * 20
		hum.WalkSpeed = math.min(10 + level * 1.2, 22)
	end
	hum.Health = hum.MaxHealth
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	hum.Parent = model

	model.PrimaryPart = root
	model.Parent = zombiesFolder
	root:SetNetworkOwner(nil)

	zombies[model] = { hum = hum, root = root, lastHit = 0, boss = boss, seu67 = seu67, robo42 = robo42, reach = seu67 and 3.5 or (boss and 2.5 or 0),
		lastPower = os.clock(), summoned = 0, head = head, level = level,
		baseSpeed = hum.WalkSpeed, frozenUntil = 0, cloth = cloth }

	hum.Died:Connect(function()
		zombies[model] = nil
		local killerId = model:GetAttribute("UltimoGolpe")
		local killer = killerId and Players:GetPlayerByUserId(killerId)
		local data = killer and PlayerData.get(killer)
		if data then
			data.Abates += 1
			local reward = seu67 and 670 or (robo42 and 420 or (boss and Config.Recompensas.chefe or (Config.Recompensas.abate + math.floor(wave / 2))))
			PlayerData.addCoins(killer, reward)
			if seu67 then
				data.Seu67Derrotado = (data.Seu67Derrotado or 0) + 1
			end
			if robo42 then
				Util.big(killer, "🤖 ROBÔ 42 DESTRUÍDO! +" .. reward .. " 🪙", 3)
			elseif boss and not seu67 then
				Util.big(killer, "👑 CHEFE DERROTADO! +" .. reward .. " 🪙", 3)
			end
		end
		if seu67 then
			-- todos na arena ganham, e o servidor inteiro fica sabendo
			for _, p in Players:GetPlayers() do
				if p:GetAttribute("Modo") == "Arena" and p ~= killer then PlayerData.addCoins(p, 335) end
				Util.big(p, "🏆 O SEU 67 FOI DERROTADO" .. (killer and (" POR " .. killer.DisplayName:upper()) or "") .. "!", 4)
			end
		end
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") then p.Color = Color3.fromRGB(40, 40, 40) end
		end
		task.delay(1.5, function() model:Destroy() end)
	end)
end

local function clearZombies()
	zombies = {}
	zombiesFolder:ClearAllChildren()
end

local function zombieCount()
	local n = 0
	for _ in zombies do n += 1 end
	return n
end

local function spawnWave(level: number)
	local points = spawnFolder:GetChildren()
	local count = 2 + level * 2
	local function spawnRobo()
		local pos = arrival.Position + Vector3.new(0, 8, 60)
		makeZombie(level, CFrame.lookAt(pos, Vector3.new(arrival.Position.X, pos.Y, arrival.Position.Z)), true, false, true)
	end
	if level % 10 == 0 then
		local pos = arrival.Position + Vector3.new(0, 10, -60)
		makeZombie(level, CFrame.lookAt(pos, Vector3.new(arrival.Position.X, pos.Y, arrival.Position.Z)), true, true)
		-- da onda 20 em diante, o 67 e o 42 vêm juntos
		if level >= 20 then spawnRobo() end
		count = math.floor(count / 3)
	elseif level % BOSS_EVERY == 0 and level >= 15 then
		spawnRobo()
		count = math.floor(count / 2)
	elseif level % BOSS_EVERY == 0 then
		local sp = points[math.random(1, #points)]
		local pos = sp.Position + Vector3.new(0, 7, 0)
		makeZombie(level, CFrame.lookAt(pos, Vector3.new(arrival.Position.X, pos.Y, arrival.Position.Z)), true)
		count = math.floor(count / 2)
	end
	for i = 1, count do
		local sp = points[(i - 1) % #points + 1]
		local pos = sp.Position + Vector3.new(math.random(-3, 3), 3.2, math.random(-3, 3))
		makeZombie(level, CFrame.lookAt(pos, Vector3.new(arrival.Position.X, pos.Y, arrival.Position.Z)), false)
		task.wait(0.3)
	end
end

-- IA: persegue o jogador mais próximo e morde quando encosta
task.spawn(function()
	while true do
		local targets = arenaPlayers()
		for model, z in zombies do
			-- caiu do mapa ou sumiu: tira da conta para a onda não travar
			if not z.root:IsDescendantOf(workspace) or z.root.Position.Y < -60 then
				zombies[model] = nil
				model:Destroy()
				continue
			end
			if z.hum.Health <= 0 then continue end
			if z.frozenUntil > 0 and os.clock() > z.frozenUntil then
				z.frozenUntil = 0
				z.hum.WalkSpeed = z.baseSpeed
				local torso = model:FindFirstChild("Torso")
				if torso then torso.Color = z.cloth end
			end
			local best, bestDist, bestHum = nil, math.huge, nil
			for _, p in targets do
				local hum, root = Util.alive(p)
				if root then
					local d = (root.Position - z.root.Position).Magnitude
					if d < bestDist then best, bestDist, bestHum = root, d, hum end
				end
			end
			if best then
				z.hum:MoveTo(best.Position)
				if bestDist < 4.5 + z.reach and os.clock() - z.lastHit > ZOMBIE_HIT_COOLDOWN then
					z.lastHit = os.clock()
					bestHum:TakeDamage(z.boss and BOSS_DAMAGE or ZOMBIE_DAMAGE)
				end
			else
				z.hum:MoveTo(z.root.Position)
			end
		end
		task.wait(0.2)
	end
end)

-- PODERES DO SEU 67: onda de choque, reforços e gritos
local FALAS_67 = { "SEIS... SETE!", "67 anos de MALDADE!", "Na minha época zumbi era mais forte!", "Volta aqui, moleque!", "Cadê minha bengala?!" }
local function shout(z, text)
	local bb = z.head and z.head:FindFirstChild("Titulo")
	if not bb then return end
	bb.Texto.Text = "💬 " .. text
	task.delay(2.5, function()
		if bb.Parent then bb.Texto.Text = "👴 SEU 67  •  67 anos" end
	end)
end

local function shockwave(z)
	local center = z.root.Position - Vector3.new(0, z.root.Size.Y / 2 + z.hum.HipHeight - 0.5, 0)
	local ring = Instance.new("Part")
	ring.Name = "OndaDeChoque"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.6, 4, 4)
	ring.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Material = Enum.Material.Neon
	ring.Color = Color3.fromRGB(30, 255, 200)
	ring.Transparency = 0.2
	ring.Parent = zombiesFolder
	game:GetService("TweenService"):Create(ring, TweenInfo.new(0.6), { Size = Vector3.new(0.6, 52, 52), Transparency = 1 }):Play()
	game:GetService("Debris"):AddItem(ring, 0.8)
	for _, p in arenaPlayers() do
		local hum, root = Util.alive(p)
		if root and (root.Position - center).Magnitude < 26 then
			hum:TakeDamage(25)
			root.AssemblyLinearVelocity = ((root.Position - center) * Vector3.new(1, 0, 1)).Unit * 70 + Vector3.new(0, 45, 0)
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		for model, z in zombies do
			if not z.seu67 or z.hum.Health <= 0 then continue end
			local now = os.clock()
			if now - z.lastPower > 6.7 then
				z.lastPower = now
				shout(z, FALAS_67[math.random(1, #FALAS_67)])
				shockwave(z)
			end
			-- reforços quando perde 1/3 e 2/3 da vida
			local frac = z.hum.Health / z.hum.MaxHealth
			local stage = frac < 0.33 and 2 or (frac < 0.67 and 1 or 0)
			if stage > z.summoned then
				z.summoned = stage
				shout(z, "ZUMBIS, ATAQUEM!")
				for _, p in arenaPlayers() do Util.big(p, "👴 O SEU 67 chamou reforços!", 2) end
				local points = spawnFolder:GetChildren()
				for i = 1, 4 do
					local sp = points[(i - 1) % #points + 1]
					local pos = sp.Position + Vector3.new(0, 3.2, 0)
					makeZombie(z.level, CFrame.lookAt(pos, Vector3.new(arrival.Position.X, pos.Y, arrival.Position.Z)), false)
				end
			end
		end
	end
end)

-- PODER DO ROBÔ 42: a cada 4,2s avança em disparada no jogador mais próximo
task.spawn(function()
	while true do
		task.wait(0.3)
		for model, z in zombies do
			if not z.robo42 or z.hum.Health <= 0 or z.charging then continue end
			if os.clock() - z.lastPower < 4.2 then continue end
			local target, best = nil, 80
			for _, p in arenaPlayers() do
				local _, r = Util.alive(p)
				if r and (r.Position - z.root.Position).Magnitude < best then target, best = r, (r.Position - z.root.Position).Magnitude end
			end
			if not target then continue end
			z.lastPower = os.clock()
			z.charging = true
			local tt = z.head and z.head:FindFirstChild("Titulo")
			if tt then tt.Texto.Text = "🤖 42: ALVO TRAVADO!" end
			task.spawn(function()
				task.wait(0.6) -- aviso antes de investir (dá tempo de desviar)
				local trail = z.root:FindFirstChild("RastroInvestida")
				if trail then trail.Enabled = true end
				z.hum.WalkSpeed = 55
				local dir = ((target.Position - z.root.Position) * Vector3.new(1, 0, 1)).Unit
				z.hum:MoveTo(z.root.Position + dir * 45)
				local hit = {}
				local t0 = os.clock()
				while os.clock() - t0 < 0.9 and z.hum.Health > 0 do
					for _, p in arenaPlayers() do
						local hum, r = Util.alive(p)
						if r and not hit[p] and (r.Position - z.root.Position).Magnitude < 7 then
							hit[p] = true
							hum:TakeDamage(30)
							r.AssemblyLinearVelocity = dir * 80 + Vector3.new(0, 35, 0)
						end
					end
					task.wait(0.05)
				end
				z.hum.WalkSpeed = if z.frozenUntil > os.clock() then z.baseSpeed * 0.3 else z.baseSpeed
				if trail then trail.Enabled = false end
				if tt and tt.Parent then tt.Texto.Text = "🤖 ROBÔ 42" end
				z.charging = false
			end)
		end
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
				Util.big(p, "✅ ONDA " .. wave .. " CONCLUÍDA!  +" .. bonus .. " 🪙", 2.5)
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
		for _, p in arenaPlayers() do
			if wave % 10 == 0 and wave >= 20 then
				Util.big(p, "👴🤖 ONDA " .. wave .. " — 67 E 42 JUNTOS!", 3)
			elseif wave % 10 == 0 then
				Util.big(p, "👴 ONDA " .. wave .. " — O SEU 67 CHEGOU!", 3)
			elseif wave % BOSS_EVERY == 0 and wave >= 15 then
				Util.big(p, "🤖 ONDA " .. wave .. " — O ROBÔ 42 CHEGOU!", 3)
			else
				Util.big(p, wave % BOSS_EVERY == 0 and ("👑 ONDA " .. wave .. " — CHEFE!") or ("🧟 ONDA " .. wave), 2)
			end
		end
		spawnWave(wave)
	end

	local bossAlive, seu, robo = false, nil, nil
	for _, z in zombies do
		if z.boss then bossAlive = true end
		if z.seu67 then seu = z end
		if z.robo42 then robo = z end
	end
	if seu or robo then
		local parts = {}
		if seu then table.insert(parts, string.format("👴 67: %d", math.ceil(seu.hum.Health))) end
		if robo then table.insert(parts, string.format("🤖 42: %d", math.ceil(robo.hum.Health))) end
		setHud(table.concat(parts, "  •  ") .. "  •  Onda " .. wave)
	else
		setHud("🧟 Onda " .. wave .. "  •  Zumbis restantes: " .. zombieCount() .. (bossAlive and "  •  👑 CHEFE!" or ""))
	end
end
