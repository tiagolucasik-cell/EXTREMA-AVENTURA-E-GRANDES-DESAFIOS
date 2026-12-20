-- MANSÃO DO 67 (terror): ache as 7 Fichas 67 no escuro e fuja.
-- O Fantasma do 67 patrulha, vê você com a lanterna e persegue. Esconda-se nos armários!
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Itens = require(script.Parent.Itens)
local E = require(script.Parent.MansaoEstado)

local mansao = workspace:WaitForChild("Mansao")
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalTerror")
local entrada = mansao:WaitForChild("Entrada")
local saida = mansao:WaitForChild("Saida")
local porta = mansao:WaitForChild("Porta")
local covil = mansao:WaitForChild("Covil")
local pontos = mansao:WaitForChild("PontosFicha")
local armarios = mansao:WaitForChild("Armarios")
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")

local FICHAS = 7
local RECOMPENSA_FUGA = 900 -- a mansão cresceu: 8 andares, 3 sótãos e o bueiro
local RECOMPENSA_FICHA = 40
local VEL_PATRULHA = 9
local VEL_CACA = 15
local VISAO = 70
local AUDICAO = 12
local TEMPO_ESCONDIDO = 10
local ESPERA_INICIAL = 6 -- o fantasma espera um pouco antes de começar a caçar

local fichasFolder = Instance.new("Folder")
fichasFolder.Name = "Fichas"
fichasFolder.Parent = mansao

local coletadas = 0
local rodadaAtiva = false
local inicioRodada = 0
local pessoais = {} -- [player] = fichas que ele pegou
local escondidos = {} -- [player] = { armario, ate }
local rng = Random.new()
local MC = Vector3.new(-450, 0, -440)
local holding = {} -- [player] = { id, part }
local alertaAte = 0
local barulho -- forward
local soltarItem -- forward

---------------------------------------------------------------- jogadores
local function terrorPlayers()
	local list = {}
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Modo") == "Terror" and Util.alive(p) then table.insert(list, p) end
	end
	return list
end

local function setFlashlight(player, on)
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then return end
	local old = head:FindFirstChild("Lanterna")
	if old then old:Destroy() end
	if on then
		local l = Instance.new("SpotLight")
		l.Name = "Lanterna"
		l.Face = Enum.NormalId.Front
		l.Range = 48
		l.Angle = 55
		l.Brightness = 2.5
		l.Color = Color3.fromRGB(255, 245, 220)
		l.Shadows = true
		l.Parent = head
		local glow = Instance.new("PointLight")
		glow.Name = "Lanterna"
		glow.Range = 7
		glow.Brightness = 0.4
		glow.Parent = head
	end
end

local function hud()
	for _, p in terrorPlayers() do
		local h = holding[p]
		local txt = string.format("%s  •  👻 Fichas 67: %d/%d  •  🖐️ %s", string.rep("❤️", math.max(0, p:GetAttribute("VidasTerror") or 3)), coletadas, FICHAS, h and h.nome or "mãos vazias")
		if coletadas >= FICHAS then
			txt = "🚪 A PORTA ABRIU! FUJA PELA FRENTE, NO TÉRREO!"
		elseif escondidos[p] then
			txt ..= string.format("  •  🚪 Escondido (%ds)", math.max(0, math.ceil(escondidos[p].ate - os.clock())))
		else
			for _, f in E.hud do
				local extra = f(p)
				if extra ~= "" then txt ..= "  •  " .. extra end
			end
		end
		p:SetAttribute("Hud", txt)
	end
end

local function sairDoEsconderijo(player)
	local e = escondidos[player]
	if not e then return end
	escondidos[player] = nil
	local hum, root = Util.alive(player)
	if root and player:GetAttribute("Modo") == "Terror" then
		root.Anchored = false
		local front = e.armario.CFrame * CFrame.new(0, -1, -3.5)
		Util.teleport(player, CFrame.lookAt(front.Position, front.Position + e.armario.CFrame.LookVector * -1))
	end
	player:SetAttribute("Escondido", false)
end

local function sairDaMansao(player, motivo)
	sairDoEsconderijo(player)
	if soltarItem then soltarItem(player, nil) end
	for _, f in E.aoSair do f(player) end
	setFlashlight(player, false)
	pessoais[player] = nil
	local modo = player:GetAttribute("Modo")
	if modo == "Terror" or modo == "Pego" then
		player:SetAttribute("Modo", "Lobby")
		Util.teleport(player, Util.LOBBY_CF)
	end
	if motivo then Util.big(player, motivo, 3) end
end

---------------------------------------------------------------- fichas e porta
local function fecharPorta(fechar)
	porta.CanCollide = fechar
	porta.Transparency = fechar and 0 or 0.85
	saida.Transparency = fechar and 1 or 0.3
end

local function criarFichas()
	fichasFolder:ClearAllChildren()
	local lista = pontos:GetChildren()
	for i = #lista, 2, -1 do
		local j = rng:NextInteger(1, i)
		lista[i], lista[j] = lista[j], lista[i]
	end
	for i = 1, FICHAS do
		local f = Instance.new("Part")
		f.Name = "Ficha"
		f.Shape = Enum.PartType.Cylinder
		f.Size = Vector3.new(0.4, 2.2, 2.2)
		f.Color = Color3.fromRGB(30, 255, 200)
		f.Material = Enum.Material.Neon
		f.Anchored = true
		f.CanCollide = false
		f.CFrame = CFrame.new(lista[i].Position)
		local l = Instance.new("PointLight")
		l.Color = f.Color
		l.Range = 8
		l.Brightness = 1.5
		l.Parent = f
		for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
			local sg = Instance.new("SurfaceGui")
			sg.Face = face
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.Text = "67"
			t.TextScaled = true
			t.Font = Enum.Font.FredokaOne
			t.TextColor3 = Color3.fromRGB(10, 40, 30)
			t.Parent = sg
			sg.Parent = f
		end
		f.Touched:Connect(function(hit)
			local player = Util.fromHit(hit)
			if not player or player:GetAttribute("Modo") ~= "Terror" or not f.Parent then return end
			f:Destroy()
			coletadas += 1
			pessoais[player] = (pessoais[player] or 0) + 1
			for _, p in terrorPlayers() do
				Util.big(p, coletadas >= FICHAS and "🚪 TODAS AS FICHAS! A PORTA ABRIU, CORRA!" or ("👻 Ficha " .. coletadas .. "/" .. FICHAS), 2)
			end
			if coletadas >= FICHAS then fecharPorta(false) end
			hud()
		end)
		f.Parent = fichasFolder
	end
end

---------------------------------------------------------------- o fantasma
local ghost, ghostHum, ghostRoot
local function criarFantasma()
	if ghost then ghost:Destroy() end
	ghost = Instance.new("Model")
	ghost.Name = "Fantasma do 67"
	local pale = Color3.fromRGB(190, 210, 230)
	local function part(name, size, offset, color, mat)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color or pale
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Transparency = name == "HumanoidRootPart" and 1 or 0.25
		p.CFrame = covil.CFrame * offset
		p.CanCollide = name == "HumanoidRootPart"
		p.Parent = ghost
		return p
	end
	local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new())
	local parts = {
		part("Tronco", Vector3.new(2.4, 3, 1.2), CFrame.new(0, 0.5, 0), Color3.fromRGB(230, 235, 240)),
		part("Head", Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, 2.9, 0)),
		part("Manto", Vector3.new(2.8, 3.5, 1.6), CFrame.new(0, -2.2, 0), Color3.fromRGB(150, 170, 190)),
		part("BracoE", Vector3.new(0.7, 0.7, 3.2), CFrame.new(-1.6, 1.2, -1.4)),
		part("BracoD", Vector3.new(0.7, 0.7, 3.2), CFrame.new(1.6, 1.2, -1.4)),
		part("Cabelo", Vector3.new(1.9, 0.7, 1.4), CFrame.new(0, 3.6, 0.2), Color3.fromRGB(240, 240, 245), Enum.Material.Fabric),
	}
	for _, ex in { -0.35, 0.35 } do
		table.insert(parts, part("Olho", Vector3.new(0.35, 0.25, 0.1), CFrame.new(ex, 3.05, -0.8), Color3.fromRGB(255, 0, 0), Enum.Material.Neon))
	end
	table.insert(parts, part("Boca", Vector3.new(0.9, 0.35, 0.1), CFrame.new(0, 2.45, -0.8), Color3.fromRGB(10, 0, 0)))
	local badge = part("Numero", Vector3.new(1.2, 0.8, 0.1), CFrame.new(0, 0.9, -0.65), Color3.fromRGB(20, 20, 20))
	table.insert(parts, badge)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "67"
	t.TextScaled = true
	t.Font = Enum.Font.Creepster
	t.TextColor3 = Color3.fromRGB(255, 30, 30)
	t.Parent = sg
	sg.Parent = badge
	for _, p in parts do
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = p
		w.Parent = p
	end
	local eyeLight = Instance.new("PointLight")
	eyeLight.Color = Color3.fromRGB(255, 0, 0)
	eyeLight.Range = 10
	eyeLight.Brightness = 2
	eyeLight.Parent = ghost.Head
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
	mist.Rate = 10
	mist.Lifetime = NumberRange.new(1, 1.6)
	mist.Size = NumberSequence.new(2, 4)
	mist.Transparency = NumberSequence.new(0.7, 1)
	mist.Speed = NumberRange.new(0.5, 1)
	mist.Color = ColorSequence.new(Color3.fromRGB(180, 200, 230))
	mist.Parent = ghost.Manto

	ghostHum = Instance.new("Humanoid")
	ghostHum.HipHeight = 4
	ghostHum.WalkSpeed = VEL_PATRULHA
	ghostHum.MaxHealth = math.huge
	ghostHum.Health = math.huge
	ghostHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	ghostHum.Parent = ghost
	ghost.PrimaryPart = root
	ghost.Parent = mansao
	root:SetNetworkOwner(nil)
	ghostRoot = root
end

local function podeVer(alvo: BasePart): boolean
	local head = ghost and ghost:FindFirstChild("Head")
	if not head then return false end
	local delta = alvo.Position - head.Position
	if delta.Magnitude > VISAO then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ghost, alvo.Parent, fichasFolder }
	local hit = workspace:Raycast(head.Position, delta, params)
	return hit == nil
end

local path = PathfindingService:CreatePath({ AgentRadius = 2.5, AgentHeight = 8, AgentCanJump = false, WaypointSpacing = 6 })
local function andarAte(destino: Vector3)
	local ok = pcall(path.ComputeAsync, path, ghostRoot.Position, destino)
	if ok and path.Status == Enum.PathStatus.Success then
		local wps = path:GetWaypoints()
		local nextWp = wps[3] or wps[2] or wps[1]
		if nextWp then ghostHum:MoveTo(nextWp.Position) end
	else
		ghostHum:MoveTo(destino)
	end
end

local patrolTarget = nil
-- ponto no mesmo andar de y, a pelo menos min de distância de quem está jogando
local function pontoNoAndar(y, min)
	local op = {}
	for _, o in pontos:GetChildren() do
		if math.abs(o.Position.Y - y) < 8 then
			local ok = true
			for _, p in terrorPlayers() do
				local _, r = Util.alive(p)
				if r and (r.Position - o.Position).Magnitude < min then ok = false end
			end
			if ok then table.insert(op, o.Position) end
		end
	end
	return #op > 0 and op[rng:NextInteger(1, #op)] or nil
end
local function novoPontoPatrulha()
	return pontoNoAndar(ghostRoot.Position.Y - 1, 0) or ghostRoot.Position
end
-- com 8 andares, o 67 some e reaparece no andar de algum jogador quando fica sozinho por muito tempo
local sozinhoDesde = nil
local function seguirAndar()
	local lista = terrorPlayers()
	for _, p in lista do
		local _, r = Util.alive(p)
		if r and math.abs(r.Position.Y - ghostRoot.Position.Y) < 12 then
			sozinhoDesde = nil
			return
		end
	end
	sozinhoDesde = sozinhoDesde or os.clock()
	if #lista == 0 or os.clock() - sozinhoDesde < 9 then return end
	sozinhoDesde = nil
	local _, r = Util.alive(lista[rng:NextInteger(1, #lista)])
	local destino = r and pontoNoAndar(r.Position.Y - 1, 45)
	if destino then
		ghost:PivotTo(CFrame.new(destino + Vector3.new(0, 4, 0)))
		patrolTarget = nil
	end
end

local function pegou(player, tipo)
	if soltarItem then soltarItem(player, nil) end
	susto:FireClient(player, tipo or "fantasma")
	task.delay(1.6, function()
		if player.Parent then sairDaMansao(player, (player:GetAttribute("VidasTerror") or 3) <= 0 and "💀 OS MONSTROS TE PEGARAM!" or "💀 O 67 TE PEGOU!") end
	end)
	-- tira o jogador da rodada na hora para o fantasma procurar outro
	player:SetAttribute("Modo", "Pego")
	local _, root = Util.alive(player)
	if root then root.Anchored = true end
	task.delay(1.7, function()
		local _, r = Util.alive(player)
		if r then r.Anchored = false end
	end)
end

task.spawn(function()
	while true do
		task.wait(0.35)
		if not rodadaAtiva or not ghost or not ghostRoot then continue end
		if os.clock() - inicioRodada < ESPERA_INICIAL then continue end
		if Itens.tonto(ghostRoot.Position) then -- bomba de fumaça
			ghostHum.WalkSpeed = 0
			continue
		end
		seguirAndar()
		-- procura alguém visível ou muito perto (barulho)
		local alvo, alvoDist = nil, math.huge
		for _, p in terrorPlayers() do
			if escondidos[p] or p:GetAttribute("Escondido") or p:GetAttribute("NoElevador") or p:GetAttribute("NaBiblioteca") or Itens.invisivel(p) then continue end
			local _, r = Util.alive(p)
			if r then
				local d = (r.Position - ghostRoot.Position).Magnitude
				local comp = PlayerData.companheiro(p)
				local f = comp and comp.furtivo or 1 -- companheiro ajuda a passar despercebido
				if (d < AUDICAO * f or (d < VISAO * f and podeVer(r))) and d < alvoDist then alvo, alvoDist = p, d end
			end
		end
		if alvo then
			local _, r = Util.alive(alvo)
			ghostHum.WalkSpeed = VEL_CACA
			if alvo:GetAttribute("Perseguido") ~= true then
				alvo:SetAttribute("Perseguido", true)
				Util.big(alvo, "👁️ ELE TE VIU! CORRA!", 1.5)
			end
			if alvoDist < 4.5 then
				pegou(alvo)
			else
				andarAte(r.Position)
			end
			patrolTarget = r.Position -- último lugar onde viu
		else
			ghostHum.WalkSpeed = os.clock() < alertaAte and VEL_CACA or VEL_PATRULHA
			for _, p in Players:GetPlayers() do p:SetAttribute("Perseguido", false) end
			if not patrolTarget or (ghostRoot.Position - patrolTarget).Magnitude < 6 then
				patrolTarget = novoPontoPatrulha()
			end
			andarAte(patrolTarget)
		end
	end
end)

---------------------------------------------------------------- FUGA: itens, portas, porão, garagem, túnel
local dinamico = Instance.new("Folder")
dinamico.Name = "Dinamico"
dinamico.Parent = mansao
local pontosItens = mansao:WaitForChild("PontosItens")
local porao = mansao:WaitForChild("Porao")
local garagem = mansao:WaitForChild("Garagem")
local tunel = mansao:WaitForChild("Tunel")
local portasFolder = mansao:WaitForChild("Portas")

local estado = { alcapao = false, garagem = false, fusivel = false }

function barulho(pos: Vector3)
	patrolTarget = pos
	alertaAte = os.clock() + 7
	for _, p in terrorPlayers() do
		local _, r = Util.alive(p)
		if r and (r.Position - pos).Magnitude < 60 then Util.big(p, "🔊 BARULHO! O 67 ouviu...", 1.5) end
	end
end

local function W(model, part, cf)
	part.CFrame = cf
	part.Anchored = false
	part.CanCollide = false
	part.Massless = true
	part.Parent = model
	local w = Instance.new("WeldConstraint")
	w.Part0 = model
	w.Part1 = part
	w.Parent = part
end
local function mk(size, color, mat, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local ITENS = {
	Chave = { nome = "🔑 Chave do Porão", pool = "Casa", cor = Color3.fromRGB(255, 200, 40) },
	Martelo = { nome = "🔨 Martelo", pool = "Casa", cor = Color3.fromRGB(200, 200, 210) },
	Alicate = { nome = "✂️ Alicate", pool = "Alicate", cor = Color3.fromRGB(230, 40, 40) },
	Fusivel = { nome = "⚙️ Fusível", pool = "Fusivel", cor = Color3.fromRGB(60, 200, 255) },
	ChaveSotao = { nome = "🗝️ Chave do Sótão", pool = "Meio", cor = Color3.fromRGB(190, 90, 255) },
	PeDeCabra = { nome = "🪝 Pé de Cabra", pool = "Casa", cor = Color3.fromRGB(255, 110, 40) },
}

local function buildItem(id)
	local cfg = ITENS[id]
	local main
	if id == "Chave" or id == "ChaveSotao" then
		main = mk(Vector3.new(0.3, 0.3, 1.8), cfg.cor, Enum.Material.Metal)
		W(main, mk(Vector3.new(0.25, 1.1, 1.1), cfg.cor, Enum.Material.Metal, Enum.PartType.Cylinder), main.CFrame * CFrame.new(0, 0, 1.3) * CFrame.Angles(0, math.rad(90), 0))
		W(main, mk(Vector3.new(0.3, 0.6, 0.3), cfg.cor, Enum.Material.Metal), main.CFrame * CFrame.new(0, -0.35, -0.7))
		W(main, mk(Vector3.new(0.3, 0.4, 0.3), cfg.cor, Enum.Material.Metal), main.CFrame * CFrame.new(0, -0.25, -0.3))
	elseif id == "PeDeCabra" then
		main = mk(Vector3.new(0.35, 3, 0.35), cfg.cor, Enum.Material.Metal)
		W(main, mk(Vector3.new(0.35, 0.35, 1), cfg.cor, Enum.Material.Metal), main.CFrame * CFrame.new(0, 1.5, -0.35) * CFrame.Angles(0.4, 0, 0))
	elseif id == "Martelo" then
		main = mk(Vector3.new(0.35, 2.4, 0.35), Color3.fromRGB(120, 80, 45), Enum.Material.Wood)
		W(main, mk(Vector3.new(1.5, 0.6, 0.6), cfg.cor, Enum.Material.Metal), main.CFrame * CFrame.new(0, 1.2, 0))
	elseif id == "Alicate" then
		main = mk(Vector3.new(0.4, 0.8, 0.3), Color3.fromRGB(150, 150, 160), Enum.Material.Metal)
		for _, s in { -1, 1 } do
			W(main, mk(Vector3.new(0.3, 1.6, 0.3), cfg.cor, Enum.Material.SmoothPlastic), main.CFrame * CFrame.new(s * 0.3, -1.1, 0) * CFrame.Angles(0, 0, s * 0.25))
		end
	else
		main = mk(Vector3.new(1.6, 0.7, 0.7), Color3.fromRGB(200, 230, 255), Enum.Material.Glass, Enum.PartType.Cylinder)
		main.Transparency = 0.3
		W(main, mk(Vector3.new(1.2, 0.3, 0.3), cfg.cor, Enum.Material.Neon, Enum.PartType.Cylinder), main.CFrame)
		for _, s in { -1, 1 } do
			W(main, mk(Vector3.new(0.3, 0.8, 0.8), Color3.fromRGB(180, 180, 190), Enum.Material.Metal, Enum.PartType.Cylinder), main.CFrame * CFrame.new(s * 0.85, 0, 0))
		end
	end
	main.Name = "Item"
	main:SetAttribute("ItemId", id)
	main.Anchored = true
	main.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = cfg.cor
	light.Range = 7
	light.Brightness = 1.2
	light.Parent = main
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(140, 30)
	bb.StudsOffset = Vector3.new(0, 2, 0)
	bb.MaxDistance = 25
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = cfg.nome
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.3
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Parent = bb
	bb.Parent = main
	return main
end

local function pontoAleatorio(pool)
	local f = pontosItens:FindFirstChild(pool)
	local list = f:GetChildren()
	local pos
	for _ = 1, 10 do -- evita dois itens no mesmo lugar
		pos = list[rng:NextInteger(1, #list)].Position
		local livre = true
		for _, o in dinamico:GetChildren() do
			if o:IsA("BasePart") and (o.Name == "Item" or o.Name == "Peca") and (o.Position - pos).Magnitude < 4 then livre = false end
		end
		if livre then break end
	end
	return pos
end

local spawnItem
local function colocarNoChao(part, pos)
	for _, d in part:GetDescendants() do
		if d:IsA("WeldConstraint") and d.Name == "NaMao" then d:Destroy() end
	end
	part.Anchored = true
	part.CFrame = CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6.28), math.rad(90))
	part.BillboardGui.Enabled = true
	part.Pegar.Enabled = true
	part.Parent = dinamico
end

function soltarItem(player, pos)
	local h = holding[player]
	if not h then return end
	holding[player] = nil
	player:SetAttribute("ItemTerror", nil)
	if h.part.Parent and rodadaAtiva then
		colocarNoChao(h.part, pos or pontoAleatorio(ITENS[h.id].pool))
	else
		h.part:Destroy()
		-- o item sumiu junto com o personagem: reaparece em outro lugar
		if rodadaAtiva then spawnItem(h.id, pontoAleatorio(ITENS[h.id].pool)) end
	end
end

local function usarItem(player, id): boolean
	local h = holding[player]
	return h ~= nil and h.id == id
end

local function consumir(player)
	local h = holding[player]
	if not h then return end
	holding[player] = nil
	player:SetAttribute("ItemTerror", nil)
	h.part:Destroy()
end

function spawnItem(id, pos)
	local part = buildItem(id)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Pegar"
	prompt.ActionText = "Pegar"
	prompt.ObjectText = ITENS[id].nome
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	prompt.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or part.Anchored == false then return end
		local char = player.Character
		local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		if not hand then return end
		local spot = part.Position
		soltarItem(player, spot) -- troca: o item antigo fica onde estava o novo
		prompt.Enabled = false
		part.BillboardGui.Enabled = false
		part.Anchored = false
		for _, d in part:GetDescendants() do
			if d:IsA("BasePart") then d.Massless = true d.CanCollide = false end
		end
		part.Massless = true
		part.CFrame = hand.CFrame * CFrame.new(0, -0.9, -0.4)
		local w = Instance.new("WeldConstraint")
		w.Name = "NaMao"
		w.Part0 = hand
		w.Part1 = part
		w.Parent = part
		part.Parent = char
		holding[player] = { id = id, part = part, nome = ITENS[id].nome }
		player:SetAttribute("ItemTerror", id)
		Util.big(player, "Você pegou: " .. ITENS[id].nome, 1.5)
		hud()
	end)
	colocarNoChao(part, pos)
	return part
end

-- helpers de prompt
local function prompt(parent, action, object, hold, dist)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold or 0
	p.MaxActivationDistance = dist or 9
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end
local function part(name, size, pos, color, mat, rot)
	local p = mk(size, color, mat)
	p.Name = name
	p.Anchored = true
	p.CFrame = CFrame.new(MC + pos) * (rot or CFrame.new())
	p.Parent = dinamico
	return p
end
local function estilhacar(parts, origem)
	for _, p in parts do
		p.Anchored = false
		p.CanCollide = true
		p.AssemblyLinearVelocity = (p.Position - origem).Unit * 18 + Vector3.new(0, 14, 0)
		p.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
		Debris:AddItem(p, 4)
	end
end
local function precisa(player, id)
	Util.big(player, "Você precisa de: " .. ITENS[id].nome, 1.6)
end

-- caixa de fusível (fixa)
local luzFusivel = porao:WaitForChild("LuzFusivel")
local fusePrompt = prompt(porao:WaitForChild("CaixaFusivel"), "Colocar fusível", "Caixa de Luz", 0.8, 8)

local grade -- portão do túnel
local function luzesTunel(on)
	for _, d in tunel:GetDescendants() do
		if d:IsA("PointLight") and d.Name == "Luz" then
			d.Brightness = on and 1.2 or 0
			d.Parent.Material = on and Enum.Material.Neon or Enum.Material.Glass
		end
	end
end

fusePrompt.Triggered:Connect(function(player)
	if player:GetAttribute("Modo") ~= "Terror" or estado.fusivel then return end
	if not usarItem(player, "Fusivel") then return precisa(player, "Fusivel") end
	consumir(player)
	estado.fusivel = true
	fusePrompt.Enabled = false
	luzFusivel.Color = Color3.fromRGB(40, 255, 80)
	luzesTunel(true)
	if grade then
		for _, b in grade:GetChildren() do
			TweenService:Create(b, TweenInfo.new(2.5), { CFrame = b.CFrame - Vector3.new(0, 11, 0) }):Play()
		end
	end
	E.energia = true
	Util.big(player, "⚡ A luz voltou! O ELEVADOR ligou e o TÚNEL abriu!", 3)
	barulho(luzFusivel.Position)
end)

local function montarFuga()
	dinamico:ClearAllChildren()
	estado = { alcapao = false, garagem = false, fusivel = false }
	E.energia = false
	fusePrompt.Enabled = true
	luzFusivel.Color = Color3.fromRGB(255, 30, 30)
	luzesTunel(false)

	-- itens
	for id, cfg in ITENS do
		spawnItem(id, pontoAleatorio(cfg.pool))
	end

	-- alçapão do porão (trancado)
	local alc = part("Alcapao", Vector3.new(6, 0.6, 18), Vector3.new(-25, 1.2, -17), Color3.fromRGB(70, 45, 30), Enum.Material.WoodPlanks)
	local cadeado = part("Cadeado", Vector3.new(1, 1.2, 0.6), Vector3.new(-25, 1.9, -9), Color3.fromRGB(200, 170, 40), Enum.Material.Metal)
	local pa = prompt(cadeado, "Destrancar", "Alçapão do Porão", 0.6)
	pa.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or estado.alcapao then return end
		if not usarItem(player, "Chave") then return precisa(player, "Chave") end
		consumir(player)
		estado.alcapao = true
		cadeado:Destroy()
		TweenService:Create(alc, TweenInfo.new(0.8, Enum.EasingStyle.Bounce), {
			CFrame = CFrame.new(MC + Vector3.new(-28.5, 4.5, -17)) * CFrame.Angles(0, 0, math.rad(90)),
		}):Play()
		Util.big(player, "🔓 O PORÃO está aberto... desça com cuidado.", 2.5)
	end)

	-- tábuas pregadas na passagem da cozinha para a garagem
	local tabuas = {}
	for i = 0, 3 do
		table.insert(tabuas, part("Tabua", Vector3.new(0.6, 2.2, 9), Vector3.new(45.6, 2.2 + i * 2.5, -22), Color3.fromRGB(120, 85, 50), Enum.Material.WoodPlanks, CFrame.Angles(math.rad(rng:NextNumber(-6, 6)), 0, 0)))
	end
	local pt = prompt(tabuas[2], "Quebrar", "Tábuas Pregadas", 1.2)
	pt.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or not tabuas[1].Parent then return end
		if not usarItem(player, "Martelo") then return precisa(player, "Martelo") end
		pt:Destroy()
		estilhacar(tabuas, MC + Vector3.new(44, 5, -22))
		Util.big(player, "💥 Tábuas quebradas! A GARAGEM está livre!", 2.5)
		barulho(MC + Vector3.new(44, 3, -22))
	end)

	-- portão da garagem com corrente
	local portao = part("PortaoGaragem", Vector3.new(1, 13, 22), Vector3.new(134, 7.5, 15), Color3.fromRGB(150, 150, 155), Enum.Material.CorrodedMetal)
	local corrente = {}
	for i = -3, 3 do
		table.insert(corrente, part("Corrente", Vector3.new(0.3, 0.6, 1.4), Vector3.new(133.2, 5 + (i % 2) * 0.2, 15 + i * 1.1), Color3.fromRGB(110, 110, 115), Enum.Material.DiamondPlate, CFrame.Angles(math.rad(i % 2 == 0 and 0 or 90), 0, 0)))
	end
	local cad2 = part("CadeadoGaragem", Vector3.new(0.6, 1.4, 1.1), Vector3.new(133, 4.4, 15), Color3.fromRGB(200, 170, 40), Enum.Material.Metal)
	table.insert(corrente, cad2)
	local pc = prompt(cad2, "Cortar corrente", "Portão da Garagem", 1.5)
	pc.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or estado.garagem then return end
		if not usarItem(player, "Alicate") then return precisa(player, "Alicate") end
		consumir(player)
		estado.garagem = true
		pc:Destroy()
		estilhacar(corrente, MC + Vector3.new(136, 5, 15))
		TweenService:Create(portao, TweenInfo.new(3), { Size = Vector3.new(1, 1, 22), CFrame = portao.CFrame + Vector3.new(0, 6, 0) }):Play()
		Util.big(player, "🚗 O PORTÃO DA GARAGEM ABRIU! FUJA!", 3)
		barulho(MC + Vector3.new(120, 3, 15))
	end)
	E.arrombar = function() -- o carro atravessa o portão
		if not estado.garagem then
			estado.garagem = true
			pc:Destroy()
			estilhacar(corrente, MC + Vector3.new(130, 5, 15))
		end
		local pedacos = {}
		for i = 0, 5 do
			local t = part("PedacoPortao", Vector3.new(0.8, 6, 6.6), Vector3.new(134, 4.5 + (i // 3) * 6, 8 + (i % 3) * 7), portao.Color, portao.Material)
			table.insert(pedacos, t)
		end
		portao:Destroy()
		for _, t in pedacos do
			t.Anchored, t.CanCollide = false, false
			t.AssemblyLinearVelocity = Vector3.new(rng:NextNumber(50, 80), rng:NextNumber(20, 50), rng:NextNumber(-25, 25))
			t.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-8, 8), rng:NextNumber(-8, 8), rng:NextNumber(-8, 8))
			Debris:AddItem(t, 4)
		end
	end

	-- tampa do bueiro da garagem: por cima só com pé de cabra; por baixo é só empurrar
	local tampa = part("TampaBueiro", Vector3.new(0.6, 7.6, 7.6), Vector3.new(119, 1, 1), Color3.fromRGB(74, 72, 78), Enum.Material.DiamondPlate, CFrame.Angles(0, 0, math.rad(90)))
	tampa.Shape = Enum.PartType.Cylinder
	local pb = prompt(tampa, "Abrir", "Tampa do Bueiro", 1, 10)
	pb.Triggered:Connect(function(player)
		local _, r = Util.alive(player)
		if not r or player:GetAttribute("Modo") ~= "Terror" then return end
		if r.Position.Y > tampa.Position.Y and not usarItem(player, "PeDeCabra") then return precisa(player, "PeDeCabra") end
		pb:Destroy()
		tampa.CanCollide = false
		TweenService:Create(tampa, TweenInfo.new(0.8), { CFrame = tampa.CFrame + Vector3.new(0, 0.4, -8.5) }):Play()
		Util.big(player, "🕳️ O BUEIRO está aberto! Coisas horríveis vivem lá embaixo...", 3)
		barulho(tampa.Position)
	end)

	-- sótão trancado: fica com a chave do carro
	local ts = part("TampaSotao", Vector3.new(6.4, 0.8, 6.4), Vector3.new(-20, 120.6, -117), Color3.fromRGB(110, 60, 130), Enum.Material.WoodPlanks)
	local cs = part("CadeadoSotao", Vector3.new(1, 1.2, 0.6), Vector3.new(-20, 119.6, -117), Color3.fromRGB(190, 90, 255), Enum.Material.Metal)
	local pts = prompt(cs, "Destrancar", "Sótão Trancado", 0.6, 15)
	pts.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" or not cs.Parent then return end
		if not usarItem(player, "ChaveSotao") then return precisa(player, "ChaveSotao") end
		consumir(player)
		cs:Destroy()
		ts.CanCollide = false
		TweenService:Create(ts, TweenInfo.new(0.8, Enum.EasingStyle.Bounce), { CFrame = ts.CFrame * CFrame.new(-5.5, 3, 0) * CFrame.Angles(0, 0, math.rad(80)) }):Play()
		Util.big(player, "🗝️ O último SÓTÃO está aberto!", 2.5)
		barulho(MC + Vector3.new(-20, 107, -117))
	end)

	-- kits: devolvem 1 coração
	local kits = pontosItens.Kit:GetChildren()
	for _ = 1, 8 do -- a casa está cheia de armadilhas
		local onde = table.remove(kits, rng:NextInteger(1, #kits)).Position
		local k = mk(Vector3.new(2, 1.4, 1.4), Color3.fromRGB(240, 240, 240))
		k.Name, k.Anchored, k.CanCollide, k.CFrame = "KitVida", true, false, CFrame.new(onde)
		for _, s in { Vector3.new(1.1, 1.5, 0.35), Vector3.new(0.35, 1.5, 1.1) } do
			local c = mk(s, Color3.fromRGB(230, 30, 40), Enum.Material.Neon)
			c.Anchored, c.CanCollide, c.CanTouch, c.CFrame, c.Parent = true, false, false, k.CFrame, k
		end
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Parent = Color3.fromRGB(255, 80, 80), 9, k
		k.Touched:Connect(function(hit)
			local player = Util.fromHit(hit)
			if not player or player:GetAttribute("Modo") ~= "Terror" or not k.Parent then return end
			local v = player:GetAttribute("VidasTerror") or 3
			if v <= 0 or v >= 3 then return end
			k:Destroy()
			player:SetAttribute("VidasTerror", v + 1)
			Util.big(player, "❤️ Recuperou 1 coração!", 1.5)
		end)
		k.Parent = dinamico
	end

	-- grade do túnel (abre com o fusível)
	grade = Instance.new("Folder")
	grade.Name = "Grade"
	grade.Parent = dinamico
	for z = -24.5, -15.5, 1.5 do
		local b = part("Barra", Vector3.new(0.4, 10, 0.4), Vector3.new(-46.2, -9, z), Color3.fromRGB(60, 60, 65), Enum.Material.CorrodedMetal)
		b.Parent = grade
	end
	for _, y in { -13, -5 } do
		local b = part("Barra", Vector3.new(0.4, 0.5, 10), Vector3.new(-46.2, y, -20), Color3.fromRGB(60, 60, 65), Enum.Material.CorrodedMetal)
		b.Parent = grade
	end

	-- caixas quebráveis (moedas extras, mas fazem barulho)
	local cps = pontosItens.Caixa:GetChildren()
	for _, cp in cps do
		if rng:NextNumber() < 0.75 then
			local cx = mk(Vector3.new(3, 3, 3), Color3.fromRGB(140, 100, 60), Enum.Material.WoodPlanks)
			cx.Name = "Caixa"
			cx.Anchored = true
			cx.CFrame = CFrame.new(cp.Position + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			cx.Parent = dinamico
			local pq = prompt(cx, "Quebrar", "Caixa Velha", 1.5, 8)
			pq.Triggered:Connect(function(player)
				if player:GetAttribute("Modo") ~= "Terror" or not cx.Parent then return end
				local pos = cx.Position
				local pieces = {}
				for i = 1, 6 do
					local pc2 = mk(Vector3.new(rng:NextNumber(0.6, 1.6), 0.3, rng:NextNumber(1, 2.6)), cx.Color, Enum.Material.WoodPlanks)
					pc2.CFrame = CFrame.new(pos + Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)))
					pc2.Parent = dinamico
					table.insert(pieces, pc2)
				end
				cx:Destroy()
				estilhacar(pieces, pos - Vector3.new(0, 1, 0))
				local bonus = rng:NextInteger(10, 30)
				PlayerData.addCoins(player, bonus)
				Util.big(player, "📦 Caixa quebrada! +" .. bonus .. " 💰", 1.5)
				-- o martelo quebra em silêncio; na mão faz barulho
				if not usarItem(player, "Martelo") then barulho(pos) end
			end)
		end
	end
end

-- portas internas: abrir/fechar (o fantasma abre sozinho)
local doors = {}
for _, d in portasFolder:GetChildren() do
	local closed = d.CFrame
	local opened = closed * CFrame.new(-4, 0, 0) * CFrame.Angles(0, math.rad(95), 0) * CFrame.new(4, 0, 0)
	local info = { part = d, closed = closed, opened = opened, aberta = false }
	doors[d] = info
	local pp = prompt(d, "Abrir", "Porta", 0, 8)
	pp.KeyboardKeyCode = Enum.KeyCode.F
	pp.GamepadKeyCode = Enum.KeyCode.ButtonY
	info.prompt = pp
	local function set(aberta)
		info.aberta = aberta
		pp.ActionText = aberta and "Fechar" or "Abrir"
		d.CanCollide = not aberta
		TweenService:Create(d, TweenInfo.new(0.45), { CFrame = aberta and opened or closed }):Play()
	end
	info.set = set
	pp.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" then return end
		set(not info.aberta)
	end)
end
task.spawn(function()
	while true do
		task.wait(0.25)
		if ghostRoot and ghostRoot.Parent then
			for _, info in doors do
				if not info.aberta and (info.closed.Position - ghostRoot.Position).Magnitude < 8 then info.set(true) end
			end
		end
	end
end)

-- saídas extras
local function fugiu(player, como, premio)
	if player:GetAttribute("Modo") ~= "Terror" then return end
	local reward = premio + RECOMPENSA_FICHA * (pessoais[player] or 0)
	local data = PlayerData.get(player)
	if data then data.Fugas = (data.Fugas or 0) + 1 end
	PlayerData.addCoins(player, reward)
	sairDaMansao(player, "🏃 FUGIU " .. como .. "! +" .. reward .. " 💰")
end
garagem:WaitForChild("SaidaGaragem").Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if player and estado.garagem and not player:GetAttribute("NoCarro") then fugiu(player, "PELA GARAGEM", 450) end
end)
tunel:WaitForChild("SaidaTunel").Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if player and estado.fusivel then fugiu(player, "PELO TÚNEL", 600) end
end)

E.barulho, E.fugiu, E.tem, E.consumir, E.precisa = barulho, fugiu, usarItem, consumir, precisa

---------------------------------------------------------------- A FORMIGA-COBRA do túnel
-- cabeça de formiga com dentes humanos e corpo de cobra. Vive no túnel; esconda-se nos nichos!
local formiga = Instance.new("Model")
formiga.Name = "Formiga-Cobra"
local fHead = mk(Vector3.new(4, 3.4, 4.2), Color3.fromRGB(70, 15, 10), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
fHead.Name = "Cabeca"
fHead.Anchored = true
fHead.CanCollide = false
fHead.Parent = formiga
local function fw(size, off, color, mat, shape)
	local p = mk(size, color, mat, shape)
	W(fHead, p, fHead.CFrame * off)
	p.Parent = formiga
	return p
end
for _, s in { -1, 1 } do
	fw(Vector3.new(1.4, 1.4, 1.4), CFrame.new(s * 1.3, 0.6, -1.2), Color3.fromRGB(10, 10, 10), Enum.Material.Glass, Enum.PartType.Ball)
	fw(Vector3.new(0.3, 0.3, 0.3), CFrame.new(s * 1.4, 0.9, -1.85), Color3.fromRGB(255, 255, 255), Enum.Material.Neon, Enum.PartType.Ball)
	fw(Vector3.new(0.2, 0.2, 3), CFrame.new(s * 0.7, 2.2, -1.2) * CFrame.Angles(math.rad(-40), s * 0.3, 0), Color3.fromRGB(40, 10, 5))
	fw(Vector3.new(0.5, 0.5, 2.2), CFrame.new(s * 1, -0.9, -2.4) * CFrame.Angles(0, s * -0.5, 0), Color3.fromRGB(50, 10, 5)) -- mandíbulas
end
-- boca humana: gengiva e dentes
fw(Vector3.new(2.4, 1.3, 0.4), CFrame.new(0, -0.5, -2.05), Color3.fromRGB(230, 110, 130), Enum.Material.SmoothPlastic)
fw(Vector3.new(2, 0.6, 0.3), CFrame.new(0, -0.5, -2.2), Color3.fromRGB(30, 0, 0))
for i = -3, 3 do
	fw(Vector3.new(0.27, 0.42, 0.22), CFrame.new(i * 0.29, -0.16, -2.3), Color3.fromRGB(245, 240, 220), Enum.Material.SmoothPlastic)
	fw(Vector3.new(0.27, 0.42, 0.22), CFrame.new(i * 0.29, -0.84, -2.3), Color3.fromRGB(240, 235, 210), Enum.Material.SmoothPlastic)
end
local fLight = Instance.new("PointLight")
fLight.Color = Color3.fromRGB(255, 60, 40)
fLight.Range = 9
fLight.Brightness = 1
fLight.Parent = fHead
local segs = {}
for i = 1, 14 do
	local r = 3.2 - i * 0.16
	local s = mk(Vector3.one * r, i % 2 == 0 and Color3.fromRGB(70, 90, 40) or Color3.fromRGB(90, 70, 30), Enum.Material.Slate, Enum.PartType.Ball)
	s.Name = "Corpo"
	s.Anchored = true
	s.CanCollide = false
	s.Parent = formiga
	table.insert(segs, s)
end
formiga.PrimaryPart = fHead
formiga.Parent = tunel

local X_MIN, X_MAX = MC.X - 100, MC.X - 52 -- o poço da saída (x -109..-117) fica fora do alcance
local FY, FZ = MC.Y - 11.5, MC.Z - 20
local fx, fdir = X_MAX, -1
local trail = {}
for i = 1, 200 do trail[i] = Vector3.new(fx + i * 0.5, FY, FZ) end

local function noTunel(root)
	local lp = root.Position - MC
	return lp.X < -47 and lp.Y < -4 and lp.Y > -18 and lp.Z > -25.5 and lp.Z < -14.6
end

local fCooldown = 0
RunService.Heartbeat:Connect(function(dt)
	local alvo, alvoRoot = nil, nil
	if rodadaAtiva then
		local best = 45
		for _, p in terrorPlayers() do
			local _, r = Util.alive(p)
			if r and noTunel(r) and math.abs(r.Position.X - fx) < best then
				alvo, alvoRoot, best = p, r, math.abs(r.Position.X - fx)
			end
		end
	end
	local speed
	if alvoRoot then
		fdir = alvoRoot.Position.X < fx and -1 or 1
		speed = 13
	else
		speed = 6
		if fx <= X_MIN then fdir = 1 elseif fx >= X_MAX then fdir = -1 end
	end
	fx = math.clamp(fx + fdir * speed * dt, X_MIN, X_MAX)
	local wob = math.sin(os.clock() * 7) * 1.2
	local headPos = Vector3.new(fx, FY + math.abs(math.sin(os.clock() * 3)) * 0.6, FZ + wob)
	table.insert(trail, 1, headPos)
	if #trail > 220 then table.remove(trail) end
	fHead.CFrame = CFrame.lookAt(headPos, headPos + Vector3.new(fdir, 0, 0))
	-- cada segmento segue o caminho da cabeça
	local idx, acc = 1, 0
	for i, s in segs do
		local want = i * 1.9
		while idx < #trail and acc < want do
			acc += (trail[idx + 1] - trail[idx]).Magnitude
			idx += 1
		end
		local pos = trail[idx] - Vector3.new(0, i * 0.08, 0)
		s.CFrame = CFrame.new(pos)
	end
	if alvoRoot and os.clock() > fCooldown and (alvoRoot.Position - headPos).Magnitude < 5.5 then
		fCooldown = os.clock() + 2
		pegou(alvo, "formiga")
	end
end)

---------------------------------------------------------------- rodada
local function novaRodada()
	montarFuga()
	for _, f in E.aoRodada do f(dinamico) end
	for _, info in doors do info.set(false) end
	coletadas = 0
	pessoais = {}
	criarFichas()
	fecharPorta(true)
	criarFantasma()
	patrolTarget = nil
	inicioRodada = os.clock()
	rodadaAtiva = true
end

local function entrar(player)
	if not rodadaAtiva then novaRodada() end
	player:SetAttribute("Modo", "Terror")
	player:SetAttribute("Perseguido", false)
	player:SetAttribute("VidasTerror", 3)
	pessoais[player] = 0
	Util.teleport(player, entrada.CFrame)
	setFlashlight(player, true)
	Util.big(player, "🔦 Cuidado com as ARMADILHAS! Fuja com 7 FICHAS, pelo TÚNEL ou MONTE O CARRO na garagem", 5)
	hud()
end

local debounce = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or debounce[player] or not Util.isReady(player) then return end
	if player:GetAttribute("Modo") ~= "Lobby" then return end
	debounce[player] = true
	entrar(player)
	task.delay(2, function() debounce[player] = nil end)
end)

-- fugiu!
saida.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or player:GetAttribute("Modo") ~= "Terror" or coletadas < FICHAS then return end
	local reward = RECOMPENSA_FUGA + RECOMPENSA_FICHA * (pessoais[player] or 0)
	local data = PlayerData.get(player)
	if data then data.Fugas = (data.Fugas or 0) + 1 end
	PlayerData.addCoins(player, reward)
	sairDaMansao(player, "🏃 VOCÊ FUGIU DA MANSÃO! +" .. reward .. " 💰")
end)

-- armários para se esconder
for _, a in armarios:GetChildren() do
	local prompt = a:FindFirstChild("Esconder")
	prompt.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" then return end
		if escondidos[player] then
			sairDoEsconderijo(player)
			return
		end
		for _, e in escondidos do
			if e.armario == a then
				Util.big(player, "Já tem alguém aí dentro!", 1.2)
				return
			end
		end
		local _, root = Util.alive(player)
		if not root then return end
		escondidos[player] = { armario = a, ate = os.clock() + TEMPO_ESCONDIDO }
		player:SetAttribute("Escondido", true)
		Util.teleport(player, a.CFrame)
		root.Anchored = true
		Util.big(player, "🤫 Escondido... (aperte E de novo para sair)", 2)
	end)
end

-- laço: tempo no armário, HUD e fim de rodada
task.spawn(function()
	while true do
		task.wait(0.5)
		-- morreu/reiniciou com item na mão: o item volta para a casa
		for p, h in holding do
			if p:GetAttribute("Modo") ~= "Terror" or not h.part.Parent then soltarItem(p, nil) end
		end
		for p, e in escondidos do
			if not p.Parent or p:GetAttribute("Modo") ~= "Terror" or os.clock() > e.ate then
				if p.Parent and p:GetAttribute("Modo") == "Terror" then Util.big(p, "😰 Não dá pra ficar aí pra sempre!", 1.5) end
				sairDoEsconderijo(p)
			end
		end
		if rodadaAtiva then
			for _, p in terrorPlayers() do -- perdeu os 3 corações para os monstros
				if (p:GetAttribute("VidasTerror") or 3) <= 0 then pegou(p, p:GetAttribute("MonstroTipo")) end
			end
			hud()
			if #terrorPlayers() == 0 then
				-- ninguém mais na mansão: reseta
				rodadaAtiva = false
				if ghost then ghost:Destroy() ghost = nil end
				fichasFolder:ClearAllChildren()
				fecharPorta(true)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(p)
	for _, f in E.aoSair do f(p) end
	soltarItem(p, nil)
	escondidos[p] = nil
	pessoais[p] = nil
	debounce[p] = nil
end)

fecharPorta(true)
