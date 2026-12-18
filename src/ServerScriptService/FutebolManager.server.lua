-- FUTEBOL: 3 contra 3, até 5 pessoas por partida; robôs ocupam as vagas livres.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Bonecos = require(script.Parent.Bonecos)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Futebol")

local campo = workspace:WaitForChild("Futebol")
local CENTRO = campo:WaitForChild("Centro").Position -- nível da grama
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalFutebol")

local MEIO_Z = 65 -- linha do gol
local GOL_X, GOL_Y = 11, 10 -- meia largura e altura do gol
local RAIO = 1.8
local MAX_PESSOAS, DURACAO, META, PREPARO = 5, 180, 5, 12
local VEL_JOGADOR, VEL_ROBO, VEL_GOLEIRO = 20, 16.5, 17
local CHUTE, SUBIDA = 88, 20
local PREMIO = { vitoria = 300, empate = 150, derrota = 100, gol = 40 }
local TIMES = {
	{ nome = "AZUL", cor = Color3.fromRGB(50, 120, 255), lado = -1 }, -- lado do gol que defende (z)
	{ nome = "VERMELHO", cor = Color3.fromRGB(235, 55, 55), lado = 1 },
}
local POSTOS = { Vector3.new(0, 0, 60), Vector3.new(-16, 0, 22), Vector3.new(16, 0, 22) } -- 1 = goleiro
local PLANO = Vector3.new(1, 0, 1)

-- a bola não esbarra nos corpos: quem manda nela é o domínio, feito aqui
for _, g in { "Bola", "Boleiros" } do PhysicsService:RegisterCollisionGroup(g) end
PhysicsService:CollisionGroupSetCollidable("Bola", "Boleiros", false)

local rng = Random.new()
local fase, faseFim = "vazio", 0 -- vazio, preparo, jogo, gol, fim
local restante = 0 -- segundos de jogo
local placar = { 0, 0 }
local vagas = {} -- { time, n, player?, robo?, hum, root }
local dono, donoT, ultimoToque = nil, 0, nil
local robos = Instance.new("Folder")
robos.Name = "Robos"
robos.Parent = campo

local bola = Instance.new("Part")
bola.Name, bola.Shape, bola.Size = "Bola", Enum.PartType.Ball, Vector3.one * RAIO * 2
bola.Color, bola.Material = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic
bola.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.4, 0.65, 1, 1)
bola.CollisionGroup = "Bola"
bola.CanTouch, bola.Anchored = false, true
bola.CFrame = CFrame.new(CENTRO + Vector3.new(0, RAIO, 0))
for _, d in { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis } do -- gomos pretos
	local g = Instance.new("Part")
	g.Name, g.Shape, g.Size, g.Color = "Gomo", Enum.PartType.Ball, Vector3.one * 1.5, Color3.fromRGB(25, 25, 30)
	g.CanCollide, g.CanTouch, g.CanQuery, g.Massless = false, false, false, true
	g.CFrame = bola.CFrame + d * 1.12
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = bola, g
	w.Parent = g
	g.Parent = bola
end
bola.Parent = campo

---------------------------------------------------------------- vagas
local function posto(v)
	local lado = TIMES[v.time].lado
	local p = CENTRO + POSTOS[v.n] * Vector3.new(1, 0, lado) + Vector3.new(0, 3.2, 0)
	return CFrame.lookAt(p, p - Vector3.zAxis * lado)
end
local function pessoas()
	local n = { 0, 0 }
	for _, v in vagas do if v.player then n[v.time] += 1 end end
	return n[1] + n[2], n
end
local function cada(fn) for _, v in table.clone(vagas) do if v.player then fn(v.player, v) end end end
local function avisar(txt, t) cada(function(p) Util.big(p, txt, t) end) end

local function porRobo(v)
	local t = TIMES[v.time]
	local m = Bonecos.criar("Robo", { corpo = t.cor, perna = Color3.fromRGB(240, 240, 245), pele = Color3.fromRGB(165, 172, 185), olhos = Color3.fromRGB(90, 255, 230), metal = true, humanoide = true, numero = tostring(v.n == 1 and 1 or v.n + 7) })
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = "Boleiros" end end
	m:PivotTo(posto(v))
	m.Parent = robos
	v.robo, v.hum, v.root = m, m.Humanoid, m.PrimaryPart
	v.hum.WalkSpeed = v.n == 1 and VEL_GOLEIRO or VEL_ROBO
	v.root:SetNetworkOwner(nil)
end
local function tirarRobo(v)
	if v.robo then v.robo:Destroy() end
	v.robo, v.hum, v.root = nil, nil, nil
	if dono == v then dono = nil end
end

local function vestir(player, time)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then p.CollisionGroup = time and "Boleiros" or "Default" end
	end
	hum.WalkSpeed = time and VEL_JOGADOR or game.StarterPlayer.CharacterWalkSpeed
	local h = char:FindFirstChild("CorDoTime")
	if h then h:Destroy() end
	if time then
		h = Instance.new("Highlight")
		h.Name, h.FillColor, h.OutlineColor = "CorDoTime", TIMES[time].cor, TIMES[time].cor
		h.FillTransparency, h.DepthMode = 0.75, Enum.HighlightDepthMode.Occluded
		h.Parent = char
	end
end

local function parar(v)
	if v.robo then v.hum:Move(Vector3.zero) end
end

local function saque()
	dono, ultimoToque = nil, nil
	bola.Anchored = true
	bola.CFrame = CFrame.new(CENTRO + Vector3.new(0, RAIO, 0))
	for _, v in vagas do
		v.semBolaAte = 0
		if v.player then Util.teleport(v.player, posto(v)) elseif v.robo then
			v.robo:PivotTo(posto(v))
			parar(v)
		end
	end
end
local function soltarBola()
	bola.Anchored = false
	bola:SetNetworkOwner(nil)
	bola.AssemblyLinearVelocity = Vector3.zero
	bola.AssemblyAngularVelocity = Vector3.zero
end

local function limpar()
	fase = "vazio"
	for _, v in vagas do tirarRobo(v) end
	vagas, dono = {}, nil
	bola.Anchored = true
	bola.CFrame = CFrame.new(CENTRO + Vector3.new(0, RAIO, 0))
end

local function sair(player, msg)
	for _, v in vagas do
		if v.player == player then
			v.player, v.hum, v.root = nil, nil, nil
			if dono == v then dono = nil end
			vestir(player, nil)
			player:SetAttribute("Time", nil)
			if player:GetAttribute("Modo") == "Futebol" then
				player:SetAttribute("Modo", "Lobby")
				Util.teleport(player, Util.LOBBY_CF)
			end
			if msg then Util.big(player, msg, 3) end
			if pessoas() == 0 then limpar() else porRobo(v) end
			return
		end
	end
end

local function entrar(player)
	if not PlayerData.get(player) then return end
	if fase == "fim" then Util.big(player, "⚽ A partida está acabando. Volte em instantes!", 2) return end
	local total, por = pessoas()
	if total >= MAX_PESSOAS then Util.big(player, "⚽ Campo cheio (5/5)! Espere a partida acabar.", 2) return end
	if fase == "vazio" then
		placar = { 0, 0 }
		restante = DURACAO
		for t = 1, 2 do
			for n = 1, 3 do
				local v = { time = t, n = n, semBolaAte = 0, chuteT = 0 }
				table.insert(vagas, v)
				porRobo(v)
			end
		end
		fase, faseFim = "preparo", os.clock() + PREPARO
		por = { 0, 0 }
	end
	local time = por[1] <= por[2] and 1 or 2
	local vaga
	for _, n in { 2, 3, 1 } do
		for _, v in vagas do
			if not vaga and v.time == time and v.n == n and not v.player then vaga = v end
		end
	end
	tirarRobo(vaga)
	vaga.player, vaga.entrou, vaga.gols = player, os.clock(), 0
	player:SetAttribute("Time", time)
	player:SetAttribute("Modo", "Futebol")
	vestir(player, time)
	Util.teleport(player, posto(vaga))
	Util.big(player, "⚽ VOCÊ É DO TIME " .. TIMES[time].nome .. "!\nChute no gol " .. TIMES[3 - time].nome, 4)
end

---------------------------------------------------------------- bola
local function chutar(v, vel)
	dono = nil
	v.semBolaAte = os.clock() + 0.45
	v.chuteT = os.clock()
	ultimoToque = v
	bola.AssemblyLinearVelocity = vel
	bola.AssemblyAngularVelocity = Vector3.new(vel.Z, 0, -vel.X) / RAIO
	cada(function(p) remote:FireClient(p, "chute", bola.Position) end)
end

-- mira: se a direção passa perto do gol adversário, ajuda a acertar dentro dele
local function chuteNoGol(v, dir)
	local lado = -TIMES[v.time].lado
	local z = CENTRO.Z + MEIO_Z * lado
	if dir.Z * lado > 0.15 then
		local t = (z - bola.Position.Z) / dir.Z
		local x = bola.Position.X + dir.X * t - CENTRO.X
		if math.abs(x) < GOL_X + 9 then
			dir = (Vector3.new(CENTRO.X + math.clamp(x, -GOL_X + 3, GOL_X - 3), 0, z) - bola.Position * PLANO).Unit
		end
	end
	return dir * CHUTE + Vector3.new(0, SUBIDA, 0)
end

local function passe(v, dir)
	local alvo, melhor = nil, -2
	for _, o in vagas do
		if o ~= v and o.time == v.time and o.root then
			local d = (o.root.Position - bola.Position) * PLANO
			local nota = d.Magnitude > 4 and d.Unit:Dot(dir) - (o.n == 1 and 0.8 or 0) or -3
			if nota > melhor then alvo, melhor = o, nota end
		end
	end
	if not alvo then return nil end
	local d = (alvo.root.Position + alvo.root.AssemblyLinearVelocity * 0.5 - bola.Position) * PLANO
	return d.Unit * math.clamp(d.Magnitude * 1.5 + 18, 35, 80) + Vector3.new(0, 8, 0)
end

remote.OnServerEvent:Connect(function(player, acao, dir)
	local v
	for _, o in vagas do if o.player == player then v = o end end
	if not v then return end
	if acao == "sair" then sair(player) return end
	if fase ~= "jogo" or not v.root or os.clock() - v.chuteT < 0.35 then return end
	if typeof(dir) ~= "Vector3" or dir.X ~= dir.X or dir.Z ~= dir.Z then return end
	dir *= PLANO
	if dir.Magnitude < 0.01 or dir.Magnitude > 2 then return end
	dir = dir.Unit
	if dono ~= v and (bola.Position - v.root.Position).Magnitude > 7.5 then return end
	if acao == "chute" then
		chutar(v, chuteNoGol(v, dir))
	elseif acao == "passe" then
		local vel = passe(v, dir)
		if vel then chutar(v, vel) end
	end
end)

local function dominio(agora)
	local pb, vb = bola.Position, bola.AssemblyLinearVelocity
	local rapida = vb.Magnitude > 60
	local perto, menor = nil, math.huge
	for _, v in vagas do
		if v.root and agora > v.semBolaAte and v.hum and v.hum.Health > 0 then
			local alcance = (v.robo and v.n == 1) and 4.6 or (rapida and 2.8 or 4.2)
			local d = ((v.root.Position - pb) * PLANO).Magnitude
			if v == dono then d -= 1.2 end -- quem já está com ela tem vantagem
			if d < alcance and d < menor and pb.Y - CENTRO.Y < 8 then perto, menor = v, d end
		end
	end
	if perto ~= dono then
		if dono and perto then dono.semBolaAte = agora + 0.7 end -- perdeu na dividida
		dono, donoT = perto, agora
	end
	if not dono then return end
	ultimoToque = dono
	local vel = dono.root.AssemblyLinearVelocity * PLANO
	local dir = vel.Magnitude > 2 and vel.Unit or dono.root.CFrame.LookVector * PLANO
	local alvo = dono.root.Position + vel * (dono.player and 0.12 or 0) + dir * 3
	local quer = vel + (alvo - pb) * PLANO * 9
	if quer.Magnitude > 45 then quer = quer.Unit * 45 end
	bola.AssemblyLinearVelocity = Vector3.new(quer.X, math.min(vb.Y, 0), quer.Z)
	bola.AssemblyAngularVelocity = Vector3.new(quer.Z, 0, -quer.X) / RAIO
end

---------------------------------------------------------------- robôs
local function pensar(v, agora, cacador)
	local t = TIMES[v.time]
	local pr, pb = v.root.Position, bola.Position
	local frente = -Vector3.zAxis * t.lado
	local golDeles = CENTRO + frente * MEIO_Z
	v.alcance = v.alcance or rng:NextNumber(25, 48)
	v.paciencia = v.paciencia or rng:NextNumber(1.5, 4)
	local alvo
	if dono == v then
		local dist = ((golDeles - pr) * PLANO).Magnitude
		local segurou = agora - donoT
		if v.n == 1 then
			if segurou > 0.8 then chutar(v, passe(v, frente) or frente * 70 + Vector3.new(0, 20, 0)) return end
			alvo = pr + frente * 4
		elseif segurou > 0.5 and dist < v.alcance then
			local mira = golDeles + Vector3.new(rng:NextNumber(-GOL_X - 3, GOL_X + 3), 0, 0) -- às vezes erra
			v.alcance = nil
			chutar(v, ((mira - pb) * PLANO).Unit * rng:NextNumber(60, 80) + Vector3.new(0, rng:NextNumber(5, 20), 0))
			return
		elseif segurou > v.paciencia then
			v.paciencia = nil
			local vel = passe(v, frente)
			if vel then chutar(v, vel) return end
		end
		alvo = alvo or golDeles + Vector3.new(math.clamp(pr.X - CENTRO.X, -14, 14), 0, 0)
	elseif v.n == 1 then -- goleiro: fica na frente do gol e sai só em bola perto
		local perto = math.abs(pb.Z - (CENTRO.Z + t.lado * MEIO_Z)) < 18 and math.abs(pb.X - CENTRO.X) < 18
		alvo = perto and not (dono and dono.time == v.time) and pb
			or Vector3.new(CENTRO.X + math.clamp((pb.X - CENTRO.X) * 0.7, -8, 8), 0, CENTRO.Z + t.lado * (MEIO_Z - 4))
	elseif cacador[v.time] == v and not (dono and dono.time == v.time) then
		alvo = pb + bola.AssemblyLinearVelocity * PLANO * 0.25
	else -- abre para receber ou volta para marcar
		local ataque = dono and dono.time == v.time
		alvo = Vector3.new(CENTRO.X + (v.n == 2 and -18 or 18), 0, math.clamp(pb.Z - t.lado * (ataque and 20 or -14), CENTRO.Z - 48, CENTRO.Z + 48))
	end
	local d = (alvo - pr) * PLANO
	v.hum:Move(d.Magnitude > 1.2 and d.Unit or Vector3.zero)
end

---------------------------------------------------------------- partida
local function gol(time)
	placar[time] += 1
	local v = ultimoToque
	local autor = v and v.time == time and (v.player and v.player.DisplayName or "Robô " .. (v.n == 1 and 1 or v.n + 7)) or nil
	if autor and v.player then
		v.gols += 1
		PlayerData.addCoins(v.player, PREMIO.gol)
	end
	fase, faseFim = "gol", os.clock() + 3
	dono = nil
	for _, o in vagas do parar(o) end
	avisar("⚽ GOOOL DO " .. TIMES[time].nome .. "!" .. (autor and "\n" .. autor or ""), 2.6)
	cada(function(p) remote:FireClient(p, "gol", bola.Position, TIMES[time].cor) end)
end

local function terminar()
	fase, faseFim = "fim", os.clock() + 5
	dono = nil
	bola.Anchored = true
	for _, o in vagas do parar(o) end
	local venceu = placar[1] > placar[2] and 1 or placar[2] > placar[1] and 2 or 0
	cada(function(p, v)
		local tipo = venceu == 0 and "empate" or venceu == v.time and "vitoria" or "derrota"
		local texto = ({ empate = "🤝 EMPATE!", vitoria = "🏆 SEU TIME VENCEU!", derrota = "😢 Seu time perdeu." })[tipo] .. " " .. placar[1] .. " x " .. placar[2]
		local data = PlayerData.get(p)
		if data and os.clock() - v.entrou >= 30 then -- entrou no último segundo não ganha
			local antes = data.Moedas
			if tipo == "vitoria" then data.FutebolVitorias = (data.FutebolVitorias or 0) + 1 end
			PlayerData.addCoins(p, PREMIO[tipo])
			texto ..= "\n+" .. (data.Moedas - antes) .. " 💰"
		end
		Util.big(p, texto, 5)
	end)
end

RunService.Heartbeat:Connect(function(dt)
	if fase == "vazio" then return end
	local agora = os.clock()
	for _, v in table.clone(vagas) do
		if v.player then
			if not v.player.Parent or v.player:GetAttribute("Modo") ~= "Futebol" then
				sair(v.player) -- caiu, renasceu ou saiu
				if fase == "vazio" then return end
			else
				v.hum, v.root = Util.alive(v.player)
			end
		end
	end
	if fase == "preparo" then
		if agora > faseFim then
			saque()
			soltarBola()
			fase = "jogo"
			avisar("⚽ COMEÇOU!", 1.2)
		end
	elseif fase == "gol" then
		if agora > faseFim then
			if placar[1] >= META or placar[2] >= META or restante <= 0 then terminar() return end
			saque()
			soltarBola()
			fase = "jogo"
		end
	elseif fase == "fim" then
		if agora > faseFim then
			cada(function(p) sair(p) end)
			if fase ~= "vazio" then limpar() end
		end
	else
		restante -= dt
		if restante <= 0 then terminar() return end
		local rel = bola.Position - CENTRO
		if math.abs(rel.Z) > MEIO_Z + RAIO and math.abs(rel.X) < GOL_X + 1 and rel.Y < GOL_Y + 1 then
			gol(rel.Z > 0 and 1 or 2) -- entrou no gol do lado +Z (vermelho): ponto do azul
			return
		end
		if rel.Y < -6 or rel.Y > 60 or math.abs(rel.X) > 48 or math.abs(rel.Z) > 80 then -- escapou: volta ao meio
			bola.CFrame = CFrame.new(CENTRO + Vector3.new(0, 4, 0))
			bola.AssemblyLinearVelocity = Vector3.zero
		end
		dominio(agora)
		if not dono and rel.Y < RAIO + 0.4 then -- a grama freia a bola
			local vb = bola.AssemblyLinearVelocity
			local f = math.exp(-0.75 * dt)
			bola.AssemblyLinearVelocity = Vector3.new(vb.X * f, vb.Y, vb.Z * f)
		end
		local cacador, menor = {}, { math.huge, math.huge }
		for _, v in vagas do
			if v.robo and v.n ~= 1 then
				local d = (v.root.Position - bola.Position).Magnitude
				if d < menor[v.time] then cacador[v.time], menor[v.time] = v, d end
			end
		end
		for _, v in vagas do if v.robo then pensar(v, agora, cacador) end end
	end
end)

task.spawn(function()
	local ultimo
	while true do
		task.wait(0.25)
		if fase == "vazio" then continue end
		local txt
		if fase == "preparo" then
			local r = math.max(0, math.ceil(faseFim - os.clock()))
			txt = "⚽ Começa em " .. r .. "s  •  pessoas " .. (pessoas()) .. "/" .. MAX_PESSOAS
			if r ~= ultimo and r <= 3 and r > 0 then avisar(tostring(r), 0.9) end
			ultimo = r
		else
			local r = math.max(0, math.ceil(restante))
			txt = string.format("🔵 AZUL %d  x  %d VERMELHO 🔴  •  %d:%02d", placar[1], placar[2], r // 60, r % 60)
		end
		cada(function(p) p:SetAttribute("Hud", txt) end)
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
	sair(p)
end)

-- TESTE (só no Studio): workspace:SetAttribute("DevFutebol", "fim") encerra a partida
if RunService:IsStudio() then
	workspace:GetAttributeChangedSignal("DevFutebol"):Connect(function()
		if workspace:GetAttribute("DevFutebol") == "fim" and fase == "jogo" then terminar() end
		workspace:SetAttribute("DevFutebol", nil)
	end)
end
