-- Poderes dos chefões da Arena. Todo ataque avisa no chão (círculo ou faixa vermelha) antes de machucar.
-- ctx vem do ArenaManager: fx, fxPara, jogadores, criar, vivo, total, lento, centro, chao, pontos
local RunService = game:GetService("RunService")
local Util = require(script.Parent.Util)
local MonstroConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("MonstroConfig"))

local P = {}
local ctx
local V = Vector3.new
local PLANO = V(1, 0, 1)
local MEIO = 74 -- metade da arena, com folga dos muros

function P.iniciar(c) ctx = c end

---------------------------------------------------------------- ajudas
local function plano(v) return v * PLANO end
local function direcao(de, para)
	local d = plano(para - de)
	return d.Magnitude > 0.1 and d.Unit or V(0, 0, -1)
end
local function noChao(p) return V(p.X, ctx.chao, p.Z) end

local function dentro(p)
	local c = ctx.centro
	return V(math.clamp(p.X, c.X - MEIO, c.X + MEIO), p.Y, math.clamp(p.Z, c.Z - MEIO, c.Z + MEIO))
end

-- lugar onde cabe um chefe de raio r: dentro dos muros e fora dos pilares (6x6 em ±30, ±30)
local function livre(p, r)
	local c = ctx.centro
	local lim = MEIO + 4 - r
	local x, z = math.clamp(p.X - c.X, -lim, lim), math.clamp(p.Z - c.Z, -lim, lim)
	for _, px in { -30, 30 } do
		for _, pz in { -30, 30 } do
			local dx, dz, m = x - px, z - pz, 3 + r
			if math.abs(dx) < m and math.abs(dz) < m then
				if math.abs(dx) > math.abs(dz) then x = px + (dx >= 0 and m or -m) else z = pz + (dz >= 0 and m or -m) end
			end
		end
	end
	return V(c.X + x, p.Y, c.Z + z)
end

local function maisPerto(z)
	local melhor, dist = nil, math.huge
	for _, p in ctx.jogadores() do
		local _, r = Util.alive(p)
		if r then
			local d = plano(r.Position - z.root.Position).Magnitude
			if d < dist then melhor, dist = r, d end
		end
	end
	return melhor, dist
end

local function golpear(p, hum, dano, vel)
	hum:TakeDamage(dano)
	if vel then ctx.fxPara(p, "empurrao", vel) end
end

-- machuca quem está no círculo. Devolve quantos acertou
local function ferirArea(pos, raio, dano, forca, pulaEscapa)
	local n = 0
	for _, p in ctx.jogadores() do
		local hum, r = Util.alive(p)
		if r and plano(r.Position - pos).Magnitude < raio then
			if pulaEscapa and r.Position.Y > ctx.chao + 5.5 then continue end
			n += 1
			golpear(p, hum, dano, forca and direcao(pos, r.Position) * forca + V(0, forca * 0.55, 0))
		end
	end
	return n
end
P.ferirArea = ferirArea

-- distância de um ponto até o segmento a-b, no chão
local function distLinha(p, a, b)
	local ab, ap = plano(b - a), plano(p - a)
	local t = math.clamp(ap:Dot(ab) / math.max(ab:Dot(ab), 0.01), 0, 1)
	return (ap - ab * t).Magnitude
end

local function encarar(z, pos)
	local r = z.root.Position
	if plano(pos - r).Magnitude > 0.5 then z.model:PivotTo(CFrame.lookAt(r, V(pos.X, r.Y, pos.Z))) end
end

P.encarar = encarar

-- espera, mas desiste se o chefe morrer ou a onda for limpa
local function esperar(z, t)
	local t0 = os.clock()
	while os.clock() - t0 < t do
		if not ctx.vivo(z) then return false end
		task.wait()
	end
	return ctx.vivo(z)
end

-- poça no chão: lava machuca, teia deixa lento
local function poca(tipo, pos, raio, dur)
	ctx.fx("poca", tipo, noChao(pos), raio, dur)
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < dur do
			for _, p in ctx.jogadores() do
				local hum, r = Util.alive(p)
				if r and plano(r.Position - pos).Magnitude < raio and r.Position.Y < ctx.chao + 5 then
					if tipo == "teia" then ctx.lento(p, 1.2) else hum:TakeDamage(6) end
				end
			end
			task.wait(0.5)
		end
	end)
end

-- algo cai do céu ou é atirado em arco num ponto marcado
local function cair(z, tipo, alvo, raio, tempo, dano, depois)
	alvo = noChao(dentro(alvo))
	ctx.fx("aviso", alvo, raio, tempo)
	ctx.fx("projetil", tipo, z.root.Position + V(0, 2 * z.escala, 0), alvo, tempo, z.escala)
	task.delay(tempo, function()
		if not ctx.naArena(z) then return end
		ctx.fx("impacto", alvo, raio, tipo)
		ferirArea(alvo, raio, dano, dano > 15 and 45 or nil)
		if depois then depois(alvo) end
	end)
end

---------------------------------------------------------------- poderes
local poder = {}

function poder.salto(z)
	local alvo, dist = maisPerto(z)
	if not alvo or dist > 110 then return end
	local destino = livre(alvo.Position, 1.2 * z.escala)
	local raio, tempo = 7 + 2.8 * z.escala, 1.15
	encarar(z, destino)
	ctx.fx("aviso", noChao(destino), raio, tempo + 0.25)
	if not esperar(z, 0.25) then return end
	z.root.Anchored = true
	local ini = z.root.Position
	local fim = V(destino.X, ctx.chao + 3 * z.escala, destino.Z)
	local rot = z.root.CFrame.Rotation
	local t0 = os.clock()
	while true do
		local t = math.min((os.clock() - t0) / tempo, 1)
		if not ctx.vivo(z) then return end
		z.model:PivotTo(CFrame.new(ini:Lerp(fim, t) + V(0, math.sin(t * math.pi) * 24, 0)) * rot)
		if t >= 1 then break end
		RunService.Heartbeat:Wait()
	end
	z.root.Anchored = false
	z.root.AssemblyLinearVelocity = Vector3.zero
	ctx.fx("impacto", noChao(fim), raio, "terra")
	ferirArea(fim, raio, z.dano + 5, 60)
	esperar(z, 0.7) -- fica tonto: hora de bater
end

function poder.choque(z)
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	local pos = noChao(z.root.Position)
	ctx.fx("aviso", pos, 26, 0.8)
	if not esperar(z, 0.8) then return end
	ctx.fx("onda", pos, 26, z.cor)
	ferirArea(pos, 26, 25, 70, true) -- dá para escapar pulando
end

function poder.reforcos(z)
	ctx.grito(z, "LEVANTEM, MEUS ZUMBIS!")
	if not esperar(z, 0.6) then return end
	for i = 1, 3 do
		if ctx.total() >= 26 then return end
		local sp = ctx.pontos[(i - 1) % #ctx.pontos + 1]
		ctx.criar(MonstroConfig.sortear(z.level), z.level, CFrame.new(sp.Position + V(0, 4, 0)))
	end
end

function poder.cutelos(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	encarar(z, alvo.Position)
	local de = z.root.Position
	local dir = direcao(de, alvo.Position)
	local linhas = {}
	for _, g in (z.furia and { -32, -16, 0, 16, 32 } or { -18, 0, 18 }) do
		local ate = de + CFrame.Angles(0, math.rad(g), 0):VectorToWorldSpace(dir) * 62
		table.insert(linhas, ate)
		ctx.fx("linha", noChao(de), noChao(ate), 5, 0.75)
	end
	if not esperar(z, 0.75) then return end
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	for _, ate in linhas do ctx.fx("reto", "cutelo", noChao(de) + V(0, 3, 0), noChao(ate) + V(0, 3, 0), 0.7) end
	local atingido, t0 = {}, os.clock()
	while os.clock() - t0 < 0.7 do
		if not ctx.vivo(z) then return end
		local t = (os.clock() - t0) / 0.7
		for _, p in ctx.jogadores() do
			local hum, r = Util.alive(p)
			if not r or atingido[p] then continue end
			for _, ate in linhas do
				if plano(r.Position - de:Lerp(ate, t)).Magnitude < 4 then
					atingido[p] = true
					golpear(p, hum, 22, direcao(de, ate) * 35 + V(0, 20, 0))
					break
				end
			end
		end
		task.wait()
	end
end

function poder.gancho(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	encarar(z, alvo.Position)
	local de = z.root.Position
	local ate = de + direcao(de, alvo.Position) * 58
	ctx.fx("linha", noChao(de), noChao(ate), 6, 0.85)
	if not esperar(z, 0.85) then return end
	ctx.fx("gancho", noChao(de) + V(0, 4, 0), noChao(ate) + V(0, 4, 0))
	for _, p in ctx.jogadores() do
		local hum, r = Util.alive(p)
		if r and distLinha(r.Position, de, ate) < 3.8 then
			local d = plano(de - r.Position)
			golpear(p, hum, 14, d.Magnitude > 6 and d.Unit * math.min(d.Magnitude * 2, 100) + V(0, 35, 0))
			ctx.lento(p, 1.2)
		end
	end
	esperar(z, 0.5)
end

function poder.teia(z)
	for i, p in ctx.jogadores() do
		if i > 3 then break end
		local _, r = Util.alive(p)
		if r then cair(z, "teia", r.Position, 9, 0.95, 8, function(pos) poca("teia", pos, 9, 4) end) end
	end
	esperar(z, 1)
end

function poder.ovos(z)
	if ctx.total() >= 24 then return poder.teia(z) end
	ctx.grito(z, "Comam, filhotes!")
	for i = 1, z.furia and 6 or 4 do
		local a = i * math.pi / 2 + 0.4
		local pos = livre(z.root.Position + V(math.cos(a), 0, math.sin(a)) * 12, 3)
		cair(z, "ovo", pos, 4, 0.8, 6, function(q) ctx.criar("aranhinha", z.level, CFrame.new(q + V(0, 3, 0))) end)
	end
	esperar(z, 0.9)
end

function poder.caveiras(z)
	for _ = 1, z.furia and 8 or 5 do
		local alvo = maisPerto(z)
		if not alvo then return end
		encarar(z, alvo.Position)
		cair(z, "caveira", alvo.Position, 7, 0.9, 18)
		if not esperar(z, 0.38) then return end
	end
end

function poder.esqueletos(z)
	if ctx.total() >= 24 then return poder.caveiras(z) end
	ctx.grito(z, "A MORTE não é o fim...")
	for i = 1, 3 do
		local a = i * math.pi * 2 / 3
		local pos = noChao(livre(z.root.Position + V(math.cos(a), 0, math.sin(a)) * 11, 3))
		ctx.fx("fumaca", pos, Color3.fromRGB(120, 255, 90))
		ctx.criar("esqueleto", z.level, CFrame.new(pos + V(0, 3.2, 0)))
	end
	esperar(z, 0.5)
end

function poder.sumir(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	ctx.fx("fumaca", noChao(z.root.Position), z.cor)
	local atras = livre(alvo.Position - plano(alvo.CFrame.LookVector) * 13, 2.5)
	z.model:PivotTo(CFrame.lookAt(V(atras.X, ctx.chao + 3 * z.escala, atras.Z), V(alvo.Position.X, ctx.chao + 3 * z.escala, alvo.Position.Z)))
	ctx.fx("fumaca", noChao(atras), z.cor)
	ctx.fx("aviso", noChao(atras), 14, 0.9)
	if not esperar(z, 0.9) then return end
	ctx.fx("onda", noChao(atras), 14, z.cor)
	ferirArea(atras, 14, 24, 50, true)
end

-- robô 42 avança em disparada
function poder.investida(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	ctx.grito(z, "ALVO TRAVADO!")
	encarar(z, alvo.Position)
	local dir = direcao(z.root.Position, alvo.Position)
	local de = z.root.Position
	ctx.fx("linha", noChao(de), noChao(dentro(de + dir * 50)), 11, 0.65)
	if not esperar(z, 0.65) then return end
	local rastro = z.root:FindFirstChild("RastroInvestida")
	if rastro then rastro.Enabled = true end
	z.hum.WalkSpeed = 55
	local atingido, t0 = {}, os.clock()
	while os.clock() - t0 < 0.9 and ctx.vivo(z) do
		z.hum:MoveTo(dentro(de + dir * 50))
		for _, p in ctx.jogadores() do
			local hum, r = Util.alive(p)
			if r and not atingido[p] and plano(r.Position - z.root.Position).Magnitude < 7 then
				atingido[p] = true
				golpear(p, hum, 30, dir * 80 + V(0, 35, 0))
			end
		end
		task.wait(0.05)
	end
	if rastro then rastro.Enabled = false end
	z.hum.WalkSpeed = z.frozenUntil > os.clock() and z.baseSpeed * 0.6 or z.baseSpeed
end

function poder.misseis(z)
	ctx.grito(z, "CHUVA DE MÍSSEIS!")
	local vivos = ctx.jogadores()
	if #vivos == 0 then return end
	for i = 1, z.furia and 12 or 8 do
		local _, r = Util.alive(vivos[(i - 1) % #vivos + 1])
		if r then
			local a, d = math.random() * math.pi * 2, i <= #vivos and 0 or math.random(6, 20)
			cair(z, "missil", r.Position + V(math.cos(a), 0, math.sin(a)) * d, 6.5, 1.1, 20)
		end
		if not esperar(z, 0.12) then return end
	end
end

function poder.rocha(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	encarar(z, alvo.Position)
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	for i = 1, z.furia and 3 or 1 do
		cair(z, "rocha", alvo.Position + (i > 1 and V(math.random(-18, 18), 0, math.random(-18, 18)) or Vector3.zero), 11, 1.3, 32,
			function(pos) poca("lava", pos, 8, 5) end)
	end
	esperar(z, 1)
end

function poder.fissura(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	encarar(z, alvo.Position)
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	local de, dir = z.root.Position, direcao(z.root.Position, alvo.Position)
	for passo = 1, 7 do
		for _, g in { -28, 0, 28 } do
			local pos = de + CFrame.Angles(0, math.rad(g), 0):VectorToWorldSpace(dir) * (4 + passo * 7.5)
			if (pos - dentro(pos)).Magnitude < 0.1 then
				pos = noChao(pos)
				ctx.fx("aviso", pos, 5, 0.85)
				task.delay(0.85, function()
					if not ctx.naArena(z) then return end
					ctx.fx("impacto", pos, 5, "lava")
					ferirArea(pos, 5, 24, 40)
				end)
			end
		end
		if not esperar(z, 0.11) then return end
	end
	esperar(z, 0.6)
end

-- rei abóbora
function poder.bombas(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	encarar(z, alvo.Position)
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	for i = 1, z.furia and 6 or 4 do
		local a, d = math.random() * math.pi * 2, i == 1 and 0 or math.random(6, 15)
		cair(z, "abobora", alvo.Position + V(math.cos(a), 0, math.sin(a)) * d, 6, 1.1, 15)
		if not esperar(z, 0.18) then return end
	end
	esperar(z, 0.8)
end

function poder.aboboras(z)
	if ctx.total() >= 22 then return poder.bombas(z) end
	ctx.grito(z, "DOCES OU TRAVESSURAS?!")
	for i = 1, z.furia and 4 or 3 do
		local a = i * math.pi * 2 / 3
		ctx.criar("abobora", z.level, CFrame.new(noChao(livre(z.root.Position + V(math.cos(a), 0, math.sin(a)) * 10, 3)) + V(0, 5, 0)))
	end
	esperar(z, 0.5)
end

-- general caveira
function poder.leque(z)
	local alvo = maisPerto(z)
	if not alvo then return end
	P.flechas(z, alvo, z.furia and 9 or 5)
	esperar(z, 1.1)
end

function poder.chuva(z)
	ctx.grito(z, "ARQUEIROS... SOLTAR!")
	z.model:SetAttribute("Mira", (z.model:GetAttribute("Mira") or 0) + 1)
	for i = 1, z.furia and 14 or 9 do
		local alvo = maisPerto(z)
		if not alvo then return end
		local a, d = math.random() * math.pi * 2, i % 3 == 1 and 0 or math.random(5, 16)
		cair(z, "flechaFogo", alvo.Position + V(math.cos(a), 0, math.sin(a)) * d, 4.5, 1.15, 14)
		if not esperar(z, 0.14) then return end
	end
	esperar(z, 0.8)
end

---------------------------------------------------------------- uso
-- roda o próximo poder da lista do chefe; chamado em task.spawn
function P.usar(z)
	local lista = z.def.poderes
	z.vez = (z.vez or 0) % #lista + 1
	local ok, erro = pcall(poder[lista[z.vez]], z)
	if not ok then warn("[Chefe] " .. lista[z.vez] .. ": " .. tostring(erro)) end
	if z.root.Parent and z.hum.Health > 0 then z.root.Anchored = false end
end

-- muros e criptas param flechas (e tapam a visão do arqueiro)
local paredes = RaycastParams.new()
paredes.FilterType = Enum.RaycastFilterType.Include
paredes.FilterDescendantsInstances = {}
function P.definirParedes(lista) paredes.FilterDescendantsInstances = lista end
function P.visao(de, para)
	return workspace:Raycast(noChao(de) + V(0, 3, 0), plano(para - de), paredes) == nil
end

-- esqueleto arqueiro: puxa a corda com a mira já travada (dá para sair da linha) e solta
local FLECHA_VEL, FLECHA_MAX, MIRA = 80, 66, 0.8
function P.flechas(z, alvo, n)
	n = n or z.def.arco
	z.ocupado = true
	z.hum:MoveTo(z.root.Position)
	encarar(z, alvo.Position)
	z.model:SetAttribute("Mira", (z.model:GetAttribute("Mira") or 0) + 1)
	local de = noChao(z.root.Position) + V(0, 3, 0)
	local dir = direcao(de, alvo.Position)
	local tiros = {}
	for i = 1, n do
		local d = CFrame.Angles(0, math.rad((i - (n + 1) / 2) * 13), 0):VectorToWorldSpace(dir)
		local r = workspace:Raycast(de, d * FLECHA_MAX, paredes)
		local ate = r and r.Position or de + d * FLECHA_MAX
		table.insert(tiros, { ate = ate, dir = d, dist = (ate - de).Magnitude })
		ctx.fx("linha", noChao(de), noChao(ate), 1.4, MIRA)
	end
	task.spawn(function()
		local soltou = esperar(z, MIRA)
		z.ocupado = false
		if not soltou then return end
		for _, t in tiros do ctx.fx("flecha", de, t.ate, t.dist / FLECHA_VEL, n > 1) end
		local atingido, t0 = {}, os.clock()
		while true do
			local andou = (os.clock() - t0) * FLECHA_VEL
			if andou > FLECHA_MAX or not ctx.naArena(z) then return end
			for _, t in tiros do
				if t.acertou or andou > t.dist then continue end
				local ponta = de + t.dir * andou
				for _, p in ctx.jogadores() do
					local hum, r = Util.alive(p)
					if r and not atingido[p] and math.abs(r.Position.Y - de.Y) < 4 and plano(r.Position - ponta).Magnitude < 2.3 then
						atingido[p], t.acertou = true, true
						golpear(p, hum, z.dano, t.dir * 18 + V(0, 10, 0))
						break
					end
				end
			end
			task.wait()
		end
	end)
end

-- fantasma: some, reaparece atrás do jogador e agarra. O círculo marca onde ele vai surgir
function P.susto(z, alvo)
	z.ocupado = true
	z.hum:MoveTo(z.root.Position)
	z.model:SetAttribute("Sumido", true)
	ctx.fx("fumaca", noChao(z.root.Position), Color3.fromRGB(150, 220, 240))
	task.spawn(function()
		if esperar(z, 0.6) and alvo.Parent then
			local pos = livre(alvo.Position - plano(alvo.CFrame.LookVector) * 5, 1.5)
			ctx.fx("aviso", noChao(pos), 6, 0.9)
			if esperar(z, 0.35) then
				z.model:PivotTo(CFrame.lookAt(V(pos.X, z.root.Position.Y, pos.Z), V(alvo.Position.X, z.root.Position.Y, alvo.Position.Z) + V(0, 0, 0.01)))
				z.model:SetAttribute("Sumido", nil)
				if esperar(z, 0.55) then
					z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
					ferirArea(pos, 6, z.dano, 30)
				end
			end
		end
		z.model:SetAttribute("Sumido", nil)
		z.ocupado = false
	end)
end

-- cabeça de abóbora: mira, dá uma risada e mergulha em linha reta
function P.mergulho(z, alvo)
	z.ocupado = true
	z.hum:MoveTo(z.root.Position)
	encarar(z, alvo.Position)
	local de = z.root.Position
	local ate = dentro(de + direcao(de, alvo.Position) * 30)
	ctx.fx("linha", noChao(de), noChao(ate), 4, 0.7)
	z.model:SetAttribute("Ataque", (z.model:GetAttribute("Ataque") or 0) + 1)
	task.spawn(function()
		if esperar(z, 0.7) then
			z.root.Anchored = true
			local atingido, t0, rot = {}, os.clock(), z.root.CFrame.Rotation
			while ctx.vivo(z) do
				local t = math.min((os.clock() - t0) / 0.55, 1)
				local pos = de:Lerp(ate, t) - V(0, math.sin(t * math.pi) * 1.6, 0)
				z.model:PivotTo(CFrame.new(pos) * rot)
				for _, p in ctx.jogadores() do
					local hum, r = Util.alive(p)
					if r and not atingido[p] and plano(r.Position - pos).Magnitude < 3.2 and math.abs(r.Position.Y - pos.Y) < 5 then
						atingido[p] = true
						golpear(p, hum, z.dano, direcao(de, ate) * 35 + V(0, 18, 0))
					end
				end
				if t >= 1 then break end
				RunService.Heartbeat:Wait()
			end
			if ctx.vivo(z) then
				z.root.Anchored = false
				z.root.AssemblyLinearVelocity = Vector3.zero
				esperar(z, 0.5) -- fica zonza: hora de bater
			end
		end
		z.ocupado = false
	end)
end

-- zumbi cuspidor
function P.cuspe(z, alvo)
	encarar(z, alvo.Position)
	cair(z, "acido", alvo.Position, 5, 0.95, z.dano)
end

return P
