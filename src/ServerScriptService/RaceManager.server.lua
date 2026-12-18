-- MODO CORRIDA: contra o relógio, 3 voltas com checkpoints
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("ShopConfig"))

local pista = workspace:WaitForChild("Pista")
local cpFolder = pista:WaitForChild("Checkpoints")
local gridFolder = pista:WaitForChild("Grid")
local exitPad = pista:WaitForChild("Saida")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalCorrida")
local KartBuilder = require(script.Parent.KartBuilder)

local karts = Instance.new("Folder")
karts.Name = "Karts"
karts.Parent = workspace

-- Ajustes do kart
local LAPS = 3
local REVERSE_SPEED = 25
local BRAKE = 90
local COAST = 20
local BOOST_SPEED = 45
local BOOST_TIME = 1.6
local COIN_RESPAWN = 12
local NUM_CP = #cpFolder:GetChildren()

local races = {} -- [player] = estado da corrida

---------------------------------------------------------------- helpers
local function freeGridSlot()
	local used = {}
	for _, r in races do used[r.slot] = true end
	for i = 1, #gridFolder:GetChildren() do
		if not used[i] then return i end
	end
	return nil
end

local function endRace(player: Player, toLobby: boolean)
	local r = races[player]
	if not r then return end
	races[player] = nil
	for _, c in r.conns do c:Disconnect() end
	if r.kart then r.kart:Destroy() end
	if player.Parent and toLobby then
		player:SetAttribute("Modo", "Lobby")
		task.defer(Util.teleport, player, Util.LOBBY_CF)
	end
end

local function startRace(player: Player)
	local hum = Util.alive(player)
	local data = PlayerData.get(player)
	if not hum or not data then return end
	local slot = freeGridSlot()
	if not slot then
		Util.big(player, "Pista cheia! Tente de novo.", 2)
		return
	end
	player:SetAttribute("Modo", "Corrida")

	local mark = gridFolder:FindFirstChild("Grid" .. slot)
	-- kart escolhido na garagem + pintura + melhorias
	local def = Config.find(Config.Karts, data.Kart) or Config.Karts[1]
	if def.vip and not PlayerData.hasPass(player, "VIP") then def = Config.Karts[1] end
	local paint = Config.find(Config.Pinturas, data.Pintura)
	if paint and paint.vip and not PlayerData.hasPass(player, "VIP") then paint = nil end
	local motor = data.Melhorias.Motor or 0
	local pneus = data.Melhorias.Pneus or 0

	local kart = KartBuilder.build(def, paint and paint.cor)
	kart.Name = "Kart_" .. player.Name
	if paint and (paint.neon or paint.metal) then
		for _, p in kart:GetDescendants() do
			if p:IsA("BasePart") and p:GetAttribute("Pintura") then
				p.Material = paint.neon and Enum.Material.Neon or Enum.Material.Metal
				if paint.metal then p.Reflectance = 0.25 end
			end
		end
	end
	-- placa com o nome do piloto
	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromOffset(160, 28)
	tag.StudsOffset = Vector3.new(0, 7, 0)
	tag.MaxDistance = 120
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.Text = player.DisplayName
	tl.TextColor3 = Color3.new(1, 1, 1)
	tl.TextStrokeTransparency = 0.3
	tl.Font = Enum.Font.FredokaOne
	tl.TextScaled = true
	tl.Parent = tag
	tag.Parent = kart.PrimaryPart

	kart:PivotTo(mark.CFrame * CFrame.new(0, 0.6, 0))
	kart.PrimaryPart.Anchored = true
	kart.Parent = karts

	local seat = kart.Banco
	Util.teleport(player, seat.CFrame + Vector3.new(0, 3, 0))
	seat:Sit(hum)

	local r = {
		kart = kart,
		seat = seat,
		slot = slot,
		speed = 0,
		lap = 1,
		nextCp = 1,
		started = false,
		startTime = 0,
		lapStart = 0,
		bestLap = nil,
		conns = {},
		maxSpeed = def.vel + 6 * motor,
		accel = def.acel + 5 * pneus,
		turn = def.curva + 0.25 * pneus,
		boostUntil = 0,
	}
	races[player] = r

	-- sair do banco (pular) abandona a corrida
	table.insert(r.conns, seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if seat.Occupant == nil and races[player] == r then
			Util.big(player, "Corrida abandonada", 2)
			endRace(player, true)
		end
	end))
	table.insert(r.conns, hum.Died:Connect(function()
		endRace(player, false)
	end))

	-- contagem regressiva
	task.spawn(function()
		for _, txt in { "3", "2", "1" } do
			if races[player] ~= r then return end
			Util.big(player, txt)
			player:SetAttribute("Hud", "🏎️ Prepare-se! W/S acelera e freia, A/D vira, Espaço sai")
			task.wait(1)
		end
		if races[player] ~= r then return end
		Util.big(player, "VAI! 🏁", 1.2)
		kart.PrimaryPart.Anchored = false
		r.started = true
		r.startTime = os.clock()
		r.lapStart = r.startTime
	end)
end

local function finishLap(player: Player, r)
	local now = os.clock()
	local lapTime = now - r.lapStart
	r.lapStart = now
	if not r.bestLap or lapTime < r.bestLap then r.bestLap = lapTime end

	-- recorde pessoal (fica salvo no perfil)
	local data = PlayerData.get(player)
	if data and (not data.RecordeVolta or lapTime < data.RecordeVolta) then
		if data.RecordeVolta then r.newRecord = true end
		data.RecordeVolta = lapTime
		PlayerData.replicate(player)
	end

	if r.lap >= LAPS then
		local total = now - r.startTime
		r.started = false
		r.finished = true
		local R = Config.Recompensas
		local reward = R.corrida + (total < 45 and R.corridaRapida or 0) + (r.newRecord and R.recorde or 0)
		PlayerData.addCoins(player, reward)
		Util.big(player, "🏆 CHEGADA! " .. Util.formatTime(total) .. "  +" .. reward .. " 🪙" .. (r.newRecord and "  NOVO RECORDE!" or ""), 4)
		player:SetAttribute("Hud", "Tempo total: " .. Util.formatTime(total) .. "  •  Melhor volta: " .. Util.formatTime(r.bestLap))
		task.delay(4, function()
			if races[player] == r then endRace(player, true) end
		end)
	else
		r.lap += 1
		Util.big(player, "Volta " .. r.lap .. "/" .. LAPS .. "  (" .. Util.formatTime(lapTime) .. ")", 1.5)
	end
end

---------------------------------------------------------------- checkpoints
for _, cp in cpFolder:GetChildren() do
	local index = tonumber(cp.Name)
	cp.Touched:Connect(function(hit)
		local kart = hit:FindFirstAncestorOfClass("Model")
		if not kart or kart.Parent ~= karts then return end
		for player, r in races do
			if r.kart == kart and r.started and index == r.nextCp then
				if index == 0 then
					r.nextCp = 1
					finishLap(player, r)
				else
					r.nextCp = (index + 1) % NUM_CP
				end
			end
		end
	end)
end

---------------------------------------------------------------- turbos e moedas
local function raceOfHit(hit: BasePart)
	local kart = hit:FindFirstAncestorOfClass("Model")
	if not kart or kart.Parent ~= karts then return nil end
	for player, r in races do
		if r.kart == kart and r.started then return player, r end
	end
	return nil
end

for _, pad in pista:WaitForChild("Turbos"):GetChildren() do
	pad.Touched:Connect(function(hit)
		local player, r = raceOfHit(hit)
		if not r or os.clock() < r.boostUntil - BOOST_TIME + 0.5 then return end
		r.boostUntil = os.clock() + BOOST_TIME
		r.speed = math.max(r.speed, r.maxSpeed) + 20
		Util.big(player, "🔥 TURBO!", 0.8)
	end)
end

for _, coin in pista:WaitForChild("MoedasPista"):GetChildren() do
	coin.Touched:Connect(function(hit)
		if coin.Transparency > 0 then return end
		local player = raceOfHit(hit)
		if not player then return end
		coin.Transparency = 1
		PlayerData.addCoins(player, Config.Recompensas.moedaPista)
		task.delay(COIN_RESPAWN, function() coin.Transparency = 0 end)
	end)
end

---------------------------------------------------------------- portais
local debounce = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or debounce[player] then return end
	if not Util.isReady(player) or player:GetAttribute("Modo") ~= "Lobby" then return end
	debounce[player] = true
	startRace(player)
	task.delay(2, function() debounce[player] = nil end)
end)

exitPad.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if player and not races[player] then
		player:SetAttribute("Modo", "Lobby")
		Util.teleport(player, Util.LOBBY_CF)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	debounce[player] = nil
	endRace(player, false)
end)

---------------------------------------------------------------- física do kart
RunService.Heartbeat:Connect(function(dt)
	for player, r in races do
		local chassis = r.kart.PrimaryPart
		if not chassis then continue end
		local throttle = r.started and r.seat.ThrottleFloat or 0
		local steer = r.started and r.seat.SteerFloat or 0

		-- velocidade com aceleração / freio / inércia
		local s = r.speed
		local boosting = os.clock() < r.boostUntil
		local top = r.maxSpeed + (boosting and BOOST_SPEED or 0)
		if s > top then
			s = math.max(s - COAST * 2 * dt, top)
		elseif throttle > 0 or boosting then
			s = math.min(s + r.accel * (boosting and 2 or 1) * dt, top)
		elseif throttle < 0 then
			s = if s > 0 then math.max(s - BRAKE * dt, 0) else math.max(s - r.accel * 0.6 * dt, -REVERSE_SPEED)
		else
			s = if s > 0 then math.max(s - COAST * dt, 0) else math.min(s + COAST * dt, 0)
		end
		-- bateu na barreira: perde velocidade
		local actual = chassis.AssemblyLinearVelocity
		local actualFwd = Vector3.new(actual.X, 0, actual.Z).Magnitude
		if r.started and math.abs(s) > actualFwd + 25 then
			s = math.sign(s) * (actualFwd + 25)
		end
		r.speed = s

		local look = chassis.CFrame.LookVector
		local fwd = Vector3.new(look.X, 0, look.Z).Unit
		chassis.Tracao.PlaneVelocity = Vector2.new(fwd.X * s, fwd.Z * s)

		local grip = math.clamp(math.abs(s) / 20, 0, 1) * (if s >= 0 then 1 else -1)
		chassis.Direcao.AngularVelocity = Vector3.new(0, -steer * r.turn * grip, 0)

		local smoke = chassis.Escape.Fumaca
		smoke.Rate = if boosting then 80 elseif throttle > 0 then 25 else 0
		smoke.Color = ColorSequence.new(if boosting then Color3.fromRGB(255, 120, 0) else Color3.fromRGB(180, 180, 180))
		local flameRate = if boosting then 120 elseif throttle > 0 and s > r.maxSpeed * 0.8 then 30 else 0
		if r.flameRate ~= flameRate then
			r.flameRate = flameRate
			for _, d in r.kart:GetDescendants() do
				if d.Name == "Chamas" and d:IsA("ParticleEmitter") then
					-- karts sem chamas de fábrica só soltam fogo no turbo
					d.Rate = if d.Enabled or boosting then flameRate else 0
					if boosting then d.Enabled = true end
				end
			end
		end

		if r.started then
			local now = os.clock()
			player:SetAttribute("Hud", string.format("🏎️ Volta %d/%d  •  %s  •  %d km/h",
				r.lap, LAPS, Util.formatTime(now - r.startTime), math.floor(math.abs(s) * 1.6)))
		end
	end
end)
