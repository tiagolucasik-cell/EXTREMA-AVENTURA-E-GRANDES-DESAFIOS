-- MONSTROS DA MANSÃO: andam pelas salas seguindo a Rota do mapa e perseguem quem enxergam.
-- Cada toque tira 1 dos 3 corações; no último, o TerrorManager encerra a fuga do jogador.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Itens = require(script.Parent.Itens)
local Personagens = require(script.Parent.PersonagensTerror)
local E = require(script.Parent.MansaoEstado)
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")

local mansao = workspace:WaitForChild("Mansao")
local rota = mansao:WaitForChild("Rota")
local TIPOS = { "Olho", "Formiguinha", "Bruxinha", "Fantasminha", "Abobora", "Olho", "Bruxinha", "Formiguinha", "Fantasminha", "Abobora", "Sombra67", "Sombra67", "Olho", "Bruxinha" }
local VEL_ANDAR, VEL_CACAR = 7, 12.5 -- o jogador corre a 16
local VISAO, ALCANCE, PACIENCIA = 32, 4.2, 5

local rng = Random.new()
local pasta = Instance.new("Folder")
pasta.Name = "Monstros"
pasta.Parent = mansao
local monstros = {}
local invul = E.invul -- [player] = até quando

local vizinhos, nomes = {}, {}
for _, n in rota:GetChildren() do vizinhos[n] = {} table.insert(nomes, n) end
for _, n in rota:GetChildren() do
	for _, l in string.split(n:GetAttribute("Liga") or "", ",") do
		local o = rota:FindFirstChild(l)
		if l ~= "" and o then
			table.insert(vizinhos[n], o)
			table.insert(vizinhos[o], n)
		end
	end
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
do -- só o que tapa a visão
	local t = {}
	for _, d in mansao:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Parede" or d.Name == "Verga" or d.Name == "Piso" or d.Name == "Teto" or d.Name == "PortaInterna" or d.Name == "Estante") then table.insert(t, d) end
	end
	params.FilterDescendantsInstances = t
end
local function livre(a, b) return workspace:Raycast(a, b - a, params) == nil end

local function noMaisPerto(pos)
	local melhor, d = nil, math.huge
	for _, n in nomes do
		local dist = (n.Position - pos).Magnitude
		if dist < d and livre(pos, n.Position) then melhor, d = n, dist end
	end
	return melhor
end

local function longe(min) -- nó sem jogador por perto
	local quem = {}
	for _, p in Players:GetPlayers() do
		local _, r = Util.alive(p)
		if r and p:GetAttribute("Modo") == "Terror" then table.insert(quem, r.Position.Y) end
	end
	local perto = {} -- só andares onde tem alguém (ou vizinhos): com 8 andares, espalhar deixaria tudo vazio
	local y = #quem > 0 and quem[rng:NextInteger(1, #quem)] or 5
	for _, n in nomes do if math.abs(n.Position.Y - y) < 18 then table.insert(perto, n) end end
	if #perto == 0 then perto = nomes end
	for _ = 1, 30 do
		local n = perto[rng:NextInteger(1, #perto)]
		local ok = true
		for _, p in Players:GetPlayers() do
			local _, r = Util.alive(p)
			if r and (r.Position - n.Position).Magnitude < min then ok = false end
		end
		if ok then return n end
	end
	return rota.SHB
end

local function criar()
	for i, tipo in TIPOS do
		local chefe = tipo == "Sombra67"
		local m = Personagens.build(tipo, chefe and 2 or 1.7)
		m.PrimaryPart.Anchored = true
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 50, 40), chefe and 18 or 12, 1.4
		l.Parent = m.PrimaryPart
		local n = longe(45)
		m:PivotTo(CFrame.new(n.Position))
		m.Parent = pasta
		monstros[i] = { m = m, tipo = tipo, no = n, pos = n.Position, vel = chefe and 1.1 or rng:NextNumber(0.85, 1.05), olhar = Vector3.zAxis }
	end
end

local function mover(b, destino, vel, dt)
	local d = destino - b.pos
	local passo = vel * b.vel * dt
	if d.Magnitude > 0.05 then
		local plano = d * Vector3.new(1, 0, 1)
		if plano.Magnitude > 0.05 then b.olhar = plano.Unit end
	end
	local chegou = d.Magnitude <= passo
	b.pos = chegou and destino or b.pos + d.Unit * passo
	local p = b.pos + Vector3.new(0, math.sin(os.clock() * 4 + b.vel * 40) * 0.35, 0)
	b.m:PivotTo(CFrame.lookAt(p, p + b.olhar))
	return chegou
end

local function acertar(p, b)
	invul[p] = os.clock() + 4
	local vidas = (p:GetAttribute("VidasTerror") or 3) - 1
	p:SetAttribute("MonstroTipo", b.tipo)
	p:SetAttribute("VidasTerror", vidas)
	if vidas > 0 then
		susto:FireClient(p, b.tipo, true)
		Util.big(p, vidas == 1 and "💔 ÚLTIMO CORAÇÃO! CORRA!" or "💔 Um monstro te pegou! Restam 2 corações", 2)
	end
	b.no = longe(45) -- o monstro some e volta em outra sala
	b.pos, b.ant, b.prox, b.alvo = b.no.Position, nil, nil, nil
end

task.spawn(function()
	local dentro = {}
	while true do
		local dt = task.wait(0.05)
		local agora = os.clock()
		local alvos, tem, alturas = {}, false, {}
		for _, p in Players:GetPlayers() do
			if p:GetAttribute("Modo") ~= "Terror" then dentro[p] = nil continue end
			tem = true
			if not dentro[p] then
				dentro[p] = true
				invul[p] = agora + 8
			end
			local _, r = Util.alive(p)
			if r and r.Position.Y > -20 then table.insert(alturas, r.Position.Y) end
			if r and not p:GetAttribute("Escondido") and not p:GetAttribute("NoElevador") and not p:GetAttribute("NaBiblioteca") and not Itens.invisivel(p) and agora > (invul[p] or 0) then alvos[p] = r.Position end
		end
		if not tem then
			if #monstros > 0 then
				pasta:ClearAllChildren()
				monstros = {}
			end
			continue
		end
		if #monstros == 0 then criar() end

		for _, b in monstros do
			if Itens.tonto(b.pos) then continue end
			local perto = false
			for _, y in alturas do if math.abs(y - b.pos.Y) < 20 then perto = true end end
			if not perto then -- ninguém neste andar: fica parado e depois muda para onde há gente
				b.so = b.so or agora + rng:NextNumber(2, 7)
				if #alturas > 0 and agora > b.so then
					b.so, b.no = nil, longe(45)
					b.pos, b.ant, b.prox, b.alvo, b.perdido = b.no.Position, nil, nil, nil, nil
				end
				continue
			end
			b.so = nil
			if agora > (b.olharT or 0) then -- procura alguém 5 vezes por segundo
				b.olharT = agora + 0.2
				local melhor, d = nil, VISAO
				for p, pos in alvos do
					local comp = PlayerData.companheiro(p)
					local dist = (pos - b.pos).Magnitude / (comp and comp.furtivo or 1)
					if dist < d and math.abs(pos.Y - b.pos.Y) < 6 and livre(b.pos, pos) then melhor, d = p, dist end
				end
				if melhor and agora > (b.cansado or 0) then
					if b.alvo ~= melhor then b.desde = agora end
					b.alvo = melhor
					if agora - b.desde > PACIENCIA then b.alvo, b.cansado = nil, agora + 4 end -- cansa: dá para despistar
				else
					b.alvo = nil
				end
			end
			local pos = b.alvo and alvos[b.alvo]
			if pos then
				b.prox, b.perdido = nil, true
				mover(b, Vector3.new(pos.X, pos.Y + 1, pos.Z), VEL_CACAR * (1 + math.max(0, pos.Y) / 900), dt) -- mais rápidos nos andares altos
			else
				b.alvo = nil
				if b.perdido then -- volta para a rota
					b.perdido = nil
					b.prox = noMaisPerto(b.pos) or b.no
				end
				if not b.prox then
					local op = {}
					for _, v in vizinhos[b.no] do if v ~= b.ant or #vizinhos[b.no] == 1 then table.insert(op, v) end end
					b.prox = op[rng:NextInteger(1, #op)]
				end
				if mover(b, b.prox.Position, VEL_ANDAR, dt) then b.ant, b.no, b.prox = b.no, b.prox, nil end
			end
			for p, r in alvos do
				if (r - b.pos).Magnitude < ALCANCE then
					alvos[p] = nil
					acertar(p, b)
					break
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) invul[p] = nil end)
