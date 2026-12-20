-- Karts (de jogadores e robôs), armas, itens das caixas e dano. Usado pela corrida e pela Arena de Destruição.
-- Cada kart vira um "ent" em M.ents. O kart do jogador é dirigido no cliente dele (KartDirecao);
-- o robô anda só por conta: o servidor manda posição, direção e velocidade em atributos e o cliente desenha.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local KartBuilder = require(script.Parent.KartBuilder)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Util)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Kart")

local M = { ents = {} }
local PLANO = Vector3.new(1, 0, 1)
local VIDA = 100
M.ITENS = { "Nitro", "Foguete", "Mina", "Oleo", "Escudo", "Reparo" }

local karts = Instance.new("Folder")
karts.Name = "Karts"
karts.Parent = workspace
local objetos = Instance.new("Folder") -- minas e óleo na pista
objetos.Name = "KartObjetos"
objetos.Parent = workspace
M.pasta = karts

local rng = Random.new()
local proxId = 0
local misseis, armadilhas = {}, {}
local mira = RaycastParams.new()
mira.FilterType = Enum.RaycastFilterType.Include
mira.FilterDescendantsInstances = { workspace:WaitForChild("Pista"), workspace:WaitForChild("Destruicao") }

---------------------------------------------------------------- criar e tirar karts
local function novoEnt(modelo, campos)
	proxId += 1
	local e = { id = proxId, modelo = modelo, chassis = modelo.PrimaryPart, pos = modelo.PrimaryPart.Position, dir = modelo.PrimaryPart.CFrame.LookVector, vel = Vector3.zero, prox = 0, tontoAte = 0, invulAte = 0, escudoAte = 0, turboAte = 0, feitos = 0 }
	for k, v in campos do e[k] = v end
	e.vida = e.vidaMax
	modelo:SetAttribute("Vida", e.vida)
	modelo:SetAttribute("VidaMax", e.vidaMax)
	modelo:SetAttribute("Nome", e.nome)
	modelo:SetAttribute("Cena", e.modo)
	modelo:SetAttribute("Arma", e.arma.id)
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	modelo.Parent = karts
	M.ents[e.id] = e
	return e
end

function M.jogador(player, cf, modo, aoSair)
	local hum, data = Util.alive(player), PlayerData.get(player)
	if not hum or not data then return nil end
	local vip = PlayerData.hasPass(player, "VIP")
	local def = Config.find(Config.Karts, data.Kart) or Config.Karts[1]
	if def.vip and not vip then def = Config.Karts[1] end
	local tinta = Config.find(Config.Pinturas, data.Pintura)
	if tinta and tinta.vip and not vip then tinta = nil end
	local kart = KartBuilder.build(def, tinta and tinta.cor)
	kart.Name = "Kart_" .. player.Name
	if tinta and (tinta.neon or tinta.metal) then
		for _, p in kart:GetDescendants() do
			if p:IsA("BasePart") and p:GetAttribute("Pintura") then
				p.Material = tinta.neon and Enum.Material.Neon or Enum.Material.Metal
				if tinta.metal then p.Reflectance = 0.25 end
			end
		end
	end
	local arma = Config.find(Config.ArmasKart, data.ArmaKart) or Config.ArmasKart[1]
	local nivel = data.ArmasKart[arma.id] or 1
	KartBuilder.arma(kart, arma, nivel)
	local mel = data.Melhorias
	local velMax = def.vel + 6 * (mel.Motor or 0)
	kart:SetAttribute("Dono", player.UserId)
	kart:SetAttribute("Vel", velMax)
	kart:SetAttribute("Acel", def.acel + 5 * (mel.Pneus or 0))
	kart:SetAttribute("Curva", def.curva + 0.15 * (mel.Pneus or 0))
	kart:SetAttribute("Salto", def.salto or 1)
	kart:PivotTo(cf * CFrame.new(0, 0.7, 0))
	kart.PrimaryPart.Anchored = true
	task.spawn(pcall, player.RequestStreamAroundAsync, player, cf.Position, 5)

	local e = novoEnt(kart, { player = player, nome = player.DisplayName, modo = modo, vidaMax = VIDA + 20 * (mel.Blindagem or 0), arma = arma, nivel = nivel, velMax = velMax })
	e.conns = {}
	Util.teleport(player, kart.Banco.CFrame + Vector3.new(0, 3, 0))
	kart.Banco:Sit(hum)
	table.insert(e.conns, kart.Banco:GetPropertyChangedSignal("Occupant"):Connect(function()
		if kart.Banco.Occupant == nil and M.ents[e.id] then aoSair(e, true) end
	end))
	table.insert(e.conns, hum.Died:Connect(function()
		if M.ents[e.id] then aoSair(e, false) end
	end))
	return e
end

local ROBOS = {
	{ "Faísca", Color3.fromRGB(255, 190, 30), "Turbo", "Metralhadora" }, { "Parafuso", Color3.fromRGB(140, 150, 165), "Monstro", "Plasma" },
	{ "Pimenta", Color3.fromRGB(225, 35, 35), "Foguete", "Metralhadora" }, { "Bolota", Color3.fromRGB(70, 180, 80), "Monstro", "Serra" },
	{ "Cometa", Color3.fromRGB(90, 90, 240), "F1", "Plasma" }, { "Chiclete", Color3.fromRGB(255, 110, 190), "Padrao", "Raio" },
	{ "Trovão", Color3.fromRGB(150, 60, 230), "Vulcao", "Foguetes" }, { "Gelinho", Color3.fromRGB(90, 220, 240), "Turbo", "Metralhadora" },
}
function M.robo(n, cf, modo, nivel)
	local r = ROBOS[(n - 1) % #ROBOS + 1]
	local def = Config.find(Config.Karts, r[3])
	local kart = KartBuilder.build(def, r[2])
	kart.Name = "Robo_" .. r[1]
	KartBuilder.piloto(kart, r[2])
	local arma = Config.find(Config.ArmasKart, r[4])
	KartBuilder.arma(kart, arma, nivel)
	for _, l in kart:GetDescendants() do if l:IsA("SpotLight") then l:Destroy() end end
	kart.PrimaryPart.Anchored = true
	kart.PrimaryPart.CanCollide = false
	kart:PivotTo(cf * CFrame.new(0, 0.7, 0))
	kart:SetAttribute("Robo", true)
	return novoEnt(kart, { robo = n, nome = "🤖 " .. r[1], modo = modo, vidaMax = VIDA, arma = arma, nivel = nivel, rng = Random.new() })
end

function M.remover(e)
	if not M.ents[e.id] then return end
	M.ents[e.id] = nil
	for _, c in e.conns or {} do c:Disconnect() end
	e.modelo:Destroy()
end

function M.ligar(e) -- solta o kart na largada
	e.ligado = true
	if e.player then
		e.chassis.Anchored = false
		pcall(function() e.chassis:SetNetworkOwner(e.player) end)
	end
	e.modelo:SetAttribute("Ligado", true)
end

function M.mover(e, cf) -- teleporta o kart (voltar para a pista, renascer)
	e.pos, e.dir, e.vel = cf.Position, cf.LookVector, Vector3.zero
	if e.player then
		e.modelo:PivotTo(cf * CFrame.new(0, 1.2, 0))
		e.chassis.AssemblyLinearVelocity = Vector3.zero
		e.modelo:SetAttribute("Volta", (e.modelo:GetAttribute("Volta") or 0) + 1)
	else
		M.estadoRobo(e, true)
	end
end

function M.estadoRobo(e, ja)
	e.modelo:SetAttribute("P", e.pos)
	e.modelo:SetAttribute("D", e.dir)
	e.modelo:SetAttribute("V", e.vel.Magnitude)
	if ja then e.modelo:SetAttribute("Volta", (e.modelo:GetAttribute("Volta") or 0) + 1) end
end

---------------------------------------------------------------- dano e efeitos
local function agoraSrv() return workspace:GetServerTimeNow() end
function M.turbo(e, t)
	e.turboAte = os.clock() + t
	e.modelo:SetAttribute("Turbo", agoraSrv() + t)
end
function M.tonto(e, t)
	if os.clock() < e.invulAte or os.clock() < e.escudoAte then return end
	e.tontoAte = os.clock() + t
	e.modelo:SetAttribute("Tonto", agoraSrv() + t)
end
function M.proteger(e, t)
	e.escudoAte = os.clock() + t
	e.modelo:SetAttribute("Escudo", agoraSrv() + t)
end
function M.curar(e, n)
	e.vida = math.min(e.vidaMax, e.vida + n)
	e.modelo:SetAttribute("Vida", math.ceil(e.vida))
end
function M.dano(e, n, autor)
	local agora = os.clock()
	if not M.ents[e.id] or e.vida <= 0 or agora < e.invulAte or agora < e.escudoAte or not e.ligado then return false end
	if autor and autor.robo then n *= 0.45 end -- robô bate mais fraco
	e.vida -= n
	e.ultimoDano = agora
	if autor then e.ultimoAutor = autor end
	e.modelo:SetAttribute("Vida", math.max(0, math.ceil(e.vida)))
	if autor and autor.player then remote:FireClient(autor.player, "acerto", e.pos, math.ceil(n)) end
	if e.player then remote:FireClient(e.player, "dano") end
	if e.vida <= 0 and e.aoZerar then
		remote:FireAllClients("explosao", e.pos, 16)
		e.aoZerar(e, autor or e.ultimoAutor)
	end
	return true
end
function M.explodir(pos, raio, n, autor, modo)
	remote:FireAllClients("explosao", pos, raio)
	for _, e in M.ents do
		if e.modo == modo and e ~= autor and (e.pos - pos).Magnitude < raio then
			if M.dano(e, n, autor) and modo == "corrida" and e.vida > 0 then M.tonto(e, 0.7) end
		end
	end
end

---------------------------------------------------------------- mira e tiro
local function livre(a, b) -- sem parede no caminho
	a, b = a + Vector3.yAxis * 3, b + Vector3.yAxis * 3
	return workspace:Raycast(a, b - a, mira) == nil
end
local function alvo(e, alcance, volta, menos)
	local melhor, qual = math.huge, nil
	for _, o in M.ents do
		if o ~= e and o.modo == e.modo and o.vida > 0 and o.ligado and not (menos and menos[o]) then
			local d = o.pos - e.pos
			local m = d.Magnitude
			local frente = m < 1 and 1 or (d * PLANO).Unit:Dot((e.dir * PLANO).Unit)
			if m < alcance and (volta or frente > 0.9) and m * (2 - frente) < melhor and livre(e.pos, o.pos) then melhor, qual = m * (2 - frente), o end
		end
	end
	return qual
end
M.alvo = alvo

local function lancar(e, dano, quem)
	local id = rng:NextInteger(1, 2 ^ 30)
	local m = { id = id, pos = e.pos + e.dir * 6 + Vector3.yAxis * 2, dir = e.dir, alvo = quem, autor = e, dano = dano, ate = os.clock() + 2.2, vel = math.max(190, e.vel.Magnitude + 90) }
	table.insert(misseis, m)
	remote:FireAllClients("missil", id, m.pos, m.dir, m.vel, quem and quem.modelo)
end

local function atirar(e)
	local a, agora = e.arma, os.clock()
	if agora < e.prox or agora < e.tontoAte or e.vida <= 0 then return end
	local q = alvo(e, a.alcance, a.volta)
	if a.volta and not q then return end
	e.prox = agora + a.recarga * (e.robo and 1.6 or 1)
	local dano = Config.danoArma(a, e.nivel)
	if a.missil then lancar(e, dano, q) return end
	if a.corrente and q then
		local feitos, de = {}, e
		for _ = 1, a.corrente do
			local x = de == e and q or alvo({ pos = de.pos, dir = e.dir, modo = e.modo }, 60, true, feitos)
			if not x or x == e then break end
			feitos[x] = true
			remote:FireAllClients("tiro", a.id, e.modelo, x.pos, de ~= e and de.pos or nil)
			M.dano(x, dano, e)
			de = x
		end
		return
	end
	remote:FireAllClients("tiro", a.id, e.modelo, q and q.pos or e.pos + e.dir * a.alcance)
	if q then M.dano(q, dano, e) end
end

---------------------------------------------------------------- itens das caixas
function M.darItem(e)
	if e.item then return end
	e.item = M.ITENS[rng:NextInteger(1, #M.ITENS)]
	if e.item == "Reparo" and e.vida >= e.vidaMax then e.item = "Nitro" end
	e.itemEm = os.clock()
	e.modelo:SetAttribute("Item", e.item)
end
local function largar(e, tipo)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = tipo, true, false, false, false
	p.Shape = Enum.PartType.Cylinder
	p.Size = tipo == "Mina" and Vector3.new(1, 4, 4) or Vector3.new(0.15, 13, 13)
	p.Color = tipo == "Mina" and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(25, 22, 35)
	p.Material = tipo == "Mina" and Enum.Material.Neon or Enum.Material.Glass
	p.CFrame = CFrame.new(e.pos - e.dir * 11 - Vector3.yAxis * (tipo == "Mina" and 0.2 or 0.5)) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = objetos
	table.insert(armadilhas, { peca = p, tipo = tipo, pos = p.Position, autor = e, modo = e.modo, em = os.clock() })
end
function M.usarItem(e)
	local i = e.item
	if not i or not e.ligado or e.vida <= 0 or os.clock() < e.tontoAte then return end
	e.item = nil
	e.modelo:SetAttribute("Item", nil)
	if i == "Nitro" then M.turbo(e, 2.6)
	elseif i == "Foguete" then lancar(e, 45, alvo(e, 280))
	elseif i == "Escudo" then M.proteger(e, 7)
	elseif i == "Reparo" then M.curar(e, 60)
	else largar(e, i) end
end

-- caixas de itens de uma pasta: quem encosta ganha um item
function M.caixas(pasta, modo)
	local lista = {}
	for _, c in pasta:GetChildren() do table.insert(lista, { peca = c, miolo = c:FindFirstChild("Miolo"), pos = c.Position, volta = 0 }) end
	return function()
		local agora = os.clock()
		for _, c in lista do
			if agora < c.volta then continue end
			if c.sumida then
				c.sumida = false
				c.peca.Transparency, c.miolo.Transparency = 0, 0
			end
			for _, e in M.ents do
				if e.modo == modo and not e.item and (e.pos - c.pos).Magnitude < 8 then
					c.volta, c.sumida = agora + 5, true
					c.peca.Transparency, c.miolo.Transparency = 1, 1
					M.darItem(e)
					break
				end
			end
		end
	end
end

---------------------------------------------------------------- laço e pedidos do cliente
RunService.Heartbeat:Connect(function(dt)
	local agora = os.clock()
	for _, e in M.ents do
		if e.player and e.chassis.Parent then
			e.pos, e.dir, e.vel = e.chassis.Position, e.chassis.CFrame.LookVector, e.chassis.AssemblyLinearVelocity
		end
		if e.atirando and e.ligado then atirar(e) end
	end
	for i = #misseis, 1, -1 do
		local m = misseis[i]
		local q = m.alvo
		if q and M.ents[q.id] and q.vida > 0 then
			m.dir = m.dir:Lerp((q.pos + Vector3.yAxis - m.pos).Unit, math.min(1, dt * 7)).Unit
		end
		m.pos += m.dir * m.vel * dt
		local bateu = agora > m.ate
		for _, e in M.ents do
			if e ~= m.autor and e.modo == m.autor.modo and (e.pos - m.pos).Magnitude < 7 then bateu = true end
		end
		if bateu then
			table.remove(misseis, i)
			remote:FireAllClients("fimMissil", m.id)
			M.explodir(m.pos, 15, m.dano, m.autor, m.autor.modo)
		end
	end
	for i = #armadilhas, 1, -1 do
		local t = armadilhas[i]
		local fim = agora - t.em > 45
		for _, e in M.ents do
			if not fim and e.modo == t.modo and (e ~= t.autor or agora - t.em > 2) and (e.pos - t.pos).Magnitude < (t.tipo == "Mina" and 7 or 9) then
				fim = true
				if t.tipo == "Mina" then
					M.explodir(t.pos, 14, 40, e ~= t.autor and t.autor or nil, t.modo)
				else
					M.tonto(e, 1.3)
				end
			end
		end
		if fim then
			t.peca:Destroy()
			table.remove(armadilhas, i)
		end
	end
end)

function M.de(player)
	for _, e in M.ents do if e.player == player then return e end end
	return nil
end
remote.OnServerEvent:Connect(function(player, acao, v)
	local e = M.de(player)
	if not e then return end
	if acao == "tiro" then e.atirando = v == true
	elseif acao == "item" then M.usarItem(e)
	elseif acao == "sair" then e.aoSair(e, true)
	elseif acao == "voltar" and e.ligado and e.aoVoltar and os.clock() - (e.voltouEm or 0) > 3 then
		e.voltouEm = os.clock()
		e.aoVoltar(e)
	end
end)

return M
