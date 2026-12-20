-- ARMADILHAS DA MANSÃO: sorteadas em todos os andares a cada rodada, mais numerosas nos andares altos.
-- Toda armadilha avisa antes ou pode ser vista: espinhos, urso, lâmina, fio de dardos, fogo e livros que caem.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Util = require(script.Parent.Util)
local E = require(script.Parent.MansaoEstado)
local pontos = workspace:WaitForChild("Mansao"):WaitForChild("PontosArmadilha")
local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local DE_PE = A(0, 0, math.pi / 2)
local rng = Random.new()
local lista = {}

local function part(pai, nome, size, cf, cor, mat, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, size, cf, cor, mat or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = pai
	return p
end
local function tween(p, t, props, estilo) TweenService:Create(p, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad), props):Play() end
local FERRO, CLARO = rgb(62, 60, 68), rgb(185, 188, 200)
local ANGULO = 1.12

-- cada tipo: montar(modelo, cf) devolve os dados; agir(t, agora, alvos) roda 20 vezes por segundo quando há alguém perto
local TIPO = {}
local function dentro(a, t, meio, alto) local d = a.pos - t.pos return math.abs(d.X) < meio and math.abs(d.Z) < meio and d.Y > -1 and d.Y < (alto or 7) end

TIPO.Espinho = {
	montar = function(m, cf)
		part(m, "Placa", V(6, 0.16, 6), cf * C(0, 0.06, 0), FERRO, M.DiamondPlate)
		local t = { pontas = {} }
		for x = -1, 1 do for z = -1, 1 do
			part(m, "Furo", V(0.18, 1, 1), cf * C(x * 1.9, 0.07, z * 1.9) * DE_PE, rgb(12, 10, 14), nil, CIL)
			for k = 0, 2 do -- ponta em três degraus, escondida no chão
				local r = 0.72 - k * 0.24
				local fim = cf * C(x * 1.9, 0.7 + k * 1.2, z * 1.9)
				table.insert(t.pontas, { part(m, "Ponta", V(r, 1.3, r), fim - V(0, 4, 0), CLARO, M.Metal), fim })
			end
		end end
		return t
	end,
	agir = function(t, agora, alvos)
		if t.fase == nil then
			for _, a in alvos do
				if dentro(a, t, 3) then
					t.fase, t.ate = "clique", agora + 0.38
					Util.big(a.p, "⚠️ CLIQUE! CORRA!", 0.6)
				end
			end
		elseif t.fase == "clique" and agora > t.ate then
			t.fase, t.ate = "fora", agora + 1.1
			for _, q in t.pontas do tween(q[1], 0.08, { CFrame = q[2] }) end
		elseif t.fase == "fora" then
			for _, a in alvos do if dentro(a, t, 3) then E.ferir(a.p, "Armadilha", "📌 Espinhos!") end end
			if agora > t.ate then
				t.fase, t.ate = "volta", agora + 1.6
				for _, q in t.pontas do tween(q[1], 0.5, { CFrame = q[2] - V(0, 4, 0) }) end
			end
		elseif t.fase == "volta" and agora > t.ate then t.fase = nil end
	end,
}

TIPO.Urso = {
	montar = function(m, cf)
		part(m, "Base", V(0.2, 3, 3), cf * C(0, 0.1, 0) * DE_PE, FERRO, M.CorrodedMetal, CIL)
		part(m, "Prato", V(0.3, 1.1, 1.1), cf * C(0, 0.2, 0) * DE_PE, rgb(150, 60, 40), M.CorrodedMetal, CIL)
		local t = { bocas = {} }
		for _, s in { -1, 1 } do
			for i = -3, 3 do
				local a = i / 3 * 1.25
				local aberta = C(math.sin(a) * 1.6, 0.25, s * math.cos(a) * 1.6) * A(s * 1.35, 0, 0)
				local fechada = C(math.sin(a) * 1.6, 0.3 + math.cos(a) * 1.5, s * 0.25) * A(-s * 0.25, 0, 0)
				table.insert(t.bocas, { part(m, "Dente", V(0.42, 1, 0.25), cf * aberta, CLARO, M.Metal), cf * aberta, cf * fechada })
			end
		end
		for i = 1, 4 do part(m, "Corrente", V(0.5, 0.18, 0.3), cf * C(1.5 + i * 0.5, 0.12, 0.3 * (i % 2)), FERRO, M.Metal) end
		return t
	end,
	agir = function(t, agora, alvos)
		if t.ate then
			if agora > t.ate then
				t.ate = nil
				for _, q in t.bocas do tween(q[1], 0.6, { CFrame = q[2] }) end
			end
			return
		end
		for _, a in alvos do
			if dentro(a, t, 1.7, 4.2) and not a.p:GetAttribute("Escondido") and not a.root.Anchored then
				t.ate = agora + 9
				for _, q in t.bocas do tween(q[1], 0.07, { CFrame = q[3] }) end
				a.root.Anchored = true
				Util.big(a.p, "🪤 PRESO! Eles ouviram o barulho...", 1.8)
				task.delay(2, function()
					if a.root.Parent and not a.p:GetAttribute("Escondido") and a.p:GetAttribute("Modo") ~= "Pego" then a.root.Anchored = false end
				end)
				if not a.p:GetAttribute("NaBiblioteca") then E.barulho(t.pos) end
				break
			end
		end
	end,
}

-- a posição da lâmina sai da hora do servidor: cliente (BibliotecaClient) e servidor fazem a mesma conta
TIPO.Lamina = {
	montar = function(m, cf, altura)
		local L = altura - 2.2
		local t = { pivo = cf * C(0, altura, 0), L = L, vel = rng:NextNumber(1.6, 2), fase = rng:NextNumber(0, 6) }
		part(m, "Eixo", V(2.4, 0.8, 0.8), t.pivo * A(0, math.pi / 2, 0), FERRO, M.Metal, CIL)
		for _, q in { { "Haste", V(0.35, L, 0.35), C(0, -L / 2, 0), FERRO, M.Metal }, { "Lamina", V(0.35, 4.2, 4.2), C(0, -L + 0.3, 0) * A(0, math.pi / 2, 0), CLARO, M.Metal, CIL }, { "Cubo", V(0.8, 1.4, 1.4), C(0, -L + 0.3, 0) * A(0, math.pi / 2, 0), rgb(120, 30, 30), M.Metal, CIL } } do
			part(m, q[1], q[2], t.pivo * q[3], q[4], q[5], q[6]):SetAttribute("Off", q[3])
		end
		m:SetAttribute("Pivo", t.pivo) m:SetAttribute("Vel", t.vel) m:SetAttribute("Fase", t.fase) m:SetAttribute("Angulo", ANGULO)
		CollectionService:AddTag(m, "Pendulo")
		return t
	end,
	agir = function(t, _, alvos)
		local lado = math.sin(ANGULO * math.sin(workspace:GetServerTimeNow() * t.vel + t.fase)) * t.L
		for _, a in alvos do
			local r = t.pivo:PointToObjectSpace(a.pos)
			if math.abs(r.Z) < 1.5 and math.abs(r.X - lado) < 2.3 and r.Y < 1 and r.Y > -t.L - 4 then E.ferir(a.p, "Armadilha", "🪓 A lâmina te acertou!") end
		end
	end,
}

TIPO.Fio = { -- na altura da canela: dá para pular
	montar = function(m, cf)
		part(m, "Fio", V(8, 0.12, 0.12), cf * C(0, 0.9, 0), rgb(255, 50, 50), M.Neon)
		for _, s in { -1, 1 } do part(m, "Lancador", V(0.8, 1.4, 1.4), cf * C(s * 4, 0.9, 0), FERRO, M.DiamondPlate) part(m, "Cano", V(0.4, 0.6, 0.6), cf * C(s * 3.5, 0.9, 0), rgb(15, 12, 16), nil, CIL) end
		return { cf = cf, fio = m.Fio }
	end,
	agir = function(t, agora, alvos)
		if t.ate then
			if agora > t.ate then t.ate = nil t.fio.Transparency = 0 end
			return
		end
		for _, a in alvos do
			local r = t.cf:PointToObjectSpace(a.pos)
			if math.abs(r.X) < 4.2 and math.abs(r.Z) < 0.6 and r.Y > 0 and r.Y < 3.7 then -- em pé o corpo fica a 3 do chão; qualquer pulo passa de 3,7
				t.ate = agora + 5
				t.fio.Transparency = 1
				for _, s in { -1, 1 } do
					local d = part(t.fio.Parent, "Dardo", V(1.6, 0.2, 0.2), t.cf * C(s * 3.4, 2.4, 0), rgb(255, 210, 60), M.Metal)
					tween(d, 0.16, { CFrame = t.cf * C(-s * 3.4, 2.4, 0) }, Enum.EasingStyle.Linear)
					Debris:AddItem(d, 0.2)
				end
				E.ferir(a.p, "Armadilha", "🎯 Dardos! PULE o fio vermelho!")
				break
			end
		end
	end,
}

TIPO.Fogo = {
	montar = function(m, cf)
		local g = part(m, "Grelha", V(6, 0.16, 6), cf * C(0, 0.06, 0), rgb(40, 34, 34), M.DiamondPlate)
		local t = { brasas = {}, fogos = {}, fase = rng:NextNumber(0, 5), estado = 0 }
		for i = -1, 1 do table.insert(t.brasas, part(m, "Brasa", V(5, 0.2, 0.7), cf * C(0, 0.07, i * 1.8), rgb(70, 30, 20), M.Slate)) end
		for _, b in t.brasas do
			local f = Instance.new("ParticleEmitter")
			f.Texture, f.Enabled, f.Rate, f.Lifetime, f.Speed = "rbxasset://textures/particles/fire_main.dds", false, 45, NumberRange.new(0.4, 0.7), NumberRange.new(9, 13)
			f.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0.3) })
			f.Color, f.LightEmission, f.SpreadAngle = ColorSequence.new(rgb(255, 210, 90), rgb(255, 60, 10)), 0.8, Vector2.new(8, 8)
			f.Parent = b
			table.insert(t.fogos, f)
		end
		local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Enabled, l.Parent = rgb(255, 130, 40), 16, 2, false, g
		t.luz = l
		return t
	end,
	agir = function(t, agora, alvos)
		local c = (agora + t.fase) % 5
		local e = c < 1.9 and 2 or c > 4.1 and 1 or 0 -- 2 queimando, 1 avisando
		if e ~= t.estado then
			t.estado = e
			for _, b in t.brasas do b.Color, b.Material = e == 0 and rgb(70, 30, 20) or e == 1 and rgb(255, 110, 20) or rgb(255, 200, 80), e == 0 and M.Slate or M.Neon end
			for _, f in t.fogos do f.Enabled = e == 2 end
			t.luz.Enabled = e == 2
		end
		if e == 2 and c > 0.15 then for _, a in alvos do if dentro(a, t, 2.8, 8) then E.ferir(a.p, "Armadilha", "🔥 Que quente!") end end end
	end,
}

TIPO.Livros = {
	montar = function(m, cf)
		local t = { livros = {}, sombra = part(m, "Sombra", V(0.12, 7, 7), cf * C(0, 0.15, 0) * DE_PE, rgb(255, 40, 40), M.Neon, CIL) }
		t.sombra.Transparency = 1
		local CORES = { rgb(120, 30, 34), rgb(34, 62, 92), rgb(40, 84, 52), rgb(112, 78, 34) }
		for i = 1, 9 do
			local fim = cf * C(rng:NextNumber(-2.4, 2.4), 0.4 + i % 3 * 0.5, rng:NextNumber(-2.4, 2.4)) * A(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6), 0)
			local b = part(m, "LivroSolto", V(1.4, 0.5, 2), fim, CORES[i % 4 + 1], M.Fabric)
			b.Transparency = 1
			t.livros[i] = { b, fim }
		end
		return t
	end,
	agir = function(t, agora, alvos)
		if t.fase == nil then
			for _, a in alvos do
				if dentro(a, t, 2.6) then
					t.fase, t.ate = "aviso", agora + 0.75
					t.sombra.Transparency = 0.4
					for _, q in t.livros do q[1].CFrame = q[2] + V(0, 16, 0) q[1].Transparency = 0 tween(q[1], 0.75, { CFrame = q[2] }, Enum.EasingStyle.Cubic) end
					Util.big(a.p, "📚 OLHA PRA CIMA!", 0.8)
					break
				end
			end
		elseif t.fase == "aviso" and agora > t.ate then
			t.fase, t.ate = "caiu", agora + 6
			t.sombra.Transparency = 1
			for _, a in alvos do if dentro(a, t, 3) then E.ferir(a.p, "Armadilha", "📚 Uma chuva de livros!") end end
		elseif t.fase == "caiu" and agora > t.ate then
			t.fase = nil
			for _, q in t.livros do q[1].Transparency = 1 end
		end
	end,
}

-- coloca uma armadilha no chão (cf olha na direção em que o jogador passa)
function E.armar(tipo, cf, pasta, altura)
	local m = Instance.new("Model")
	m.Name = "Armadilha" .. tipo
	local t = TIPO[tipo].montar(m, cf, altura or 10)
	t.m, t.pos, t.agir = m, cf.Position, TIPO[tipo].agir
	m.Parent = pasta
	table.insert(lista, t)
	return t
end

local POR_ANDAR = {
	{ "Espinho", "Urso" }, { "Espinho", "Urso" }, { "Espinho", "Urso" }, { "Urso", "Espinho", "Livros" }, { "Fogo", "Espinho", "Urso" },
	{ "Espinho", "Urso", "Urso" }, { "Fogo", "Espinho", "Fogo" }, { "Fogo", "Espinho", "Urso" }, { "Espinho", "Urso" },
}
local QUANTAS = { 5, 5, 6, 6, 7, 7, 8, 9, 4 }
table.insert(E.aoRodada, function(dinamico)
	local pasta = Instance.new("Folder")
	pasta.Name = "Armadilhas"
	pasta.Parent = dinamico
	local chao, portas = {}, {}
	for _, p in pontos:GetChildren() do
		local t = p.Name == "Ponto" and chao or portas
		local f = p:GetAttribute("Andar")
		t[f] = t[f] or {}
		table.insert(t[f], p)
	end
	for f, l in chao do
		rng:Shuffle(l)
		local usados = {}
		for _, p in l do
			if #usados >= QUANTAS[f] then break end
			local ok = true
			for _, u in usados do if (u - p.Position).Magnitude < 13 then ok = false end end
			if ok then
				table.insert(usados, p.Position)
				E.armar(POR_ANDAR[f][(#usados - 1) % #POR_ANDAR[f] + 1], C(p.Position), pasta)
			end
		end
	end
	for f, l in portas do -- metade das portas fica livre: sempre há um caminho mais calmo
		rng:Shuffle(l)
		for i = 1, f >= 6 and 4 or 3 do
			local p = l[i]
			E.armar(i == 1 and "Fio" or "Lamina", C(p.Position) * A(0, p:GetAttribute("Eixo") == "x" and math.pi / 2 or 0, 0), pasta)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.05)
		local alvos = {}
		for _, p in Players:GetPlayers() do
			local _, r = Util.alive(p)
			if r and p:GetAttribute("Modo") == "Terror" and not p:GetAttribute("NoElevador") then table.insert(alvos, { p = p, root = r, pos = r.Position }) end
		end
		if #alvos == 0 then continue end
		local agora = os.clock()
		for i = #lista, 1, -1 do
			local t = lista[i]
			if not t.m.Parent then table.remove(lista, i) continue end
			local perto = false
			for _, a in alvos do if (a.pos - t.pos).Magnitude < 60 then perto = true end end
			if perto then t.agir(t, agora, alvos) end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) E.invul[p] = nil end)
