-- Monta os monstros da Arena. Só aparência e juntas: a animação é no cliente (MonstroFX), a luta no ArenaManager.
-- Juntas são Welds "Junta"; peças com o atributo "Pivo" são as que o cliente mexe.
local M = {}
local V, rgb, MAT = Vector3.new, Color3.fromRGB, Enum.Material
local rad = math.rad

local OSSO, SANGUE, ESCURO = rgb(232, 222, 190), rgb(120, 15, 15), rgb(25, 18, 20)

-- devolve a função que cria peças presas umas nas outras. Posições em relação ao centro do tronco.
local function montador(model, cf, s)
	local cfs = {}
	local function peca(nome, pai, tam, pos, cor, op)
		op = op or {}
		local rel = typeof(pos) == "Vector3" and CFrame.new(pos * s) or (CFrame.new(pos.Position * s) * pos.Rotation)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = nome, tam * s, cor
		p.Material = op.mat or MAT.SmoothPlastic
		p.Transparency = op.trans or 0
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanCollide, p.CanTouch, p.CanQuery = pai == nil, false, false
		p.Massless = pai ~= nil
		p.CastShadow = tam.X * tam.Y * tam.Z * s ^ 3 > 1.5 -- só as peças grandes: sombra pesa
		p.CFrame = cf * rel
		if op.forma then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType[op.forma]
			if op.forma == "Head" and nome ~= "Head" then m.Scale = V(1.25, 1.25, 1.25) end
			m.Parent = p
		end
		if op.pivo then p:SetAttribute("Pivo", op.pivo * s) end
		cfs[p] = rel
		if pai then
			local w = Instance.new("Weld")
			w.Name, w.Part0, w.Part1, w.C0 = "Junta", pai, p, cfs[pai]:Inverse() * rel
			w.Parent = p
		end
		p.Parent = model
		return p
	end
	return peca
end

local function luz(pai, cor, alcance, brilho)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = cor, alcance, brilho or 2
	l.Parent = pai
end

local function particulas(pai, cor, op)
	local e = Instance.new("ParticleEmitter")
	e.Texture = op.textura or "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(cor, op.cor2 or cor)
	e.Size = NumberSequence.new(op.tam or 1, 0)
	e.Transparency = NumberSequence.new(0.35, 1)
	e.Lifetime = NumberRange.new(0.6, op.vida or 1.2)
	e.Rate = op.taxa or 8
	e.Speed = NumberRange.new(1, 3)
	e.SpreadAngle = Vector2.new(40, 40)
	e.Acceleration = V(0, op.sobe or 3, 0)
	e.LightEmission = op.luz or 0
	e.Parent = pai
end

local function letreiro(pai, texto, cor, face)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face or Enum.NormalId.Front
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, texto, cor
	t.Font, t.TextScaled = Enum.Font.FredokaOne, true
	t.Parent = sg
	sg.Parent = pai
end

-- corpo humano podre. c: pele, roupa, calca, olho, larg (largura), gordo, costelas, mat, limpo, garras, braco
local function humano(P, root, c)
	local L = c.larg or 1
	local escura = c.pele:Lerp(Color3.new(0, 0, 0), 0.3)
	local b = {}
	b.torso = P("Torso", root, V(2 * L, 2, 1.05), V(0, 0, 0), c.roupa, { mat = c.mat or MAT.Fabric, pivo = V(0, -1, 0) })
	P("Ombros", b.torso, V(2.5 * L, 0.8, 1.15), V(0, 0.75, 0), c.roupa, { mat = c.mat or MAT.Fabric, forma = "Sphere" })
	P("Pescoco", b.torso, V(0.6, 0.6, 0.6), V(0, 1.1, 0), escura)
	if c.gordo then
		P("Barriga", b.torso, V(2.2 * L, 1.9, 2.1), V(0, -0.25, -0.35), c.corBarriga or c.roupa, { mat = c.mat or MAT.Fabric, forma = "Sphere" })
	end
	P("Cinto", b.torso, V(2.06 * L, 0.25, 1.12), V(0, -0.88, 0), ESCURO, { mat = MAT.Leather })
	if c.costelas then
		P("Ferida", b.torso, V(0.95, 1.05, 0.12), V(0.4, -0.05, -0.5), SANGUE, { mat = MAT.Slate })
		for i = 0, 2 do
			P("Costela", b.torso, V(0.8, 0.11, 0.14), CFrame.new(0.4, 0.28 - i * 0.3, -0.56) * CFrame.Angles(0, 0, rad(8)), OSSO)
		end
	end
	if not c.limpo then
		for i, x in { -0.75, -0.2, 0.55 } do
			P("Rasgo", b.torso, V(0.42, 0.5 + i * 0.08, 0.08), CFrame.new(x * L, -1.1, -0.5) * CFrame.Angles(rad(8), 0, rad(i * 9 - 18)), c.roupa, { mat = MAT.Fabric })
		end
		P("Mancha", b.torso, V(0.7, 0.45, 0.06), CFrame.new(-0.5 * L, 0.4, -0.52) * CFrame.Angles(0, 0, rad(25)), SANGUE)
	end

	b.head = P("Head", b.torso, V(1.3, 1.3, 1.3), V(0, 1.72, -0.1), c.pele, { mat = c.matPele, forma = "Head", pivo = V(0, -0.6, 0) })
	P("Testa", b.head, V(1.15, 0.22, 0.3), CFrame.new(0, 2.02, -0.66) * CFrame.Angles(rad(15), 0, 0), escura, { forma = "Sphere" })
	for _, x in { -0.3, 0.3 } do
		P("Orbita", b.head, V(0.44, 0.4, 0.22), V(x, 1.82, -0.66), ESCURO, { forma = "Sphere" })
		P("Olho", b.head, V(0.24, 0.24, 0.16), V(x, 1.82, -0.74), c.olho or rgb(255, 60, 40), { mat = MAT.Neon, forma = "Sphere" })
		P("Orelha", b.head, V(0.16, 0.36, 0.28), V(x * 2.3, 1.72, -0.05), escura, { forma = "Sphere" })
	end
	P("Nariz", b.head, V(0.2, 0.26, 0.24), V(0, 1.6, -0.76), escura, { forma = "Sphere" })
	P("Boca", b.head, V(0.8, 0.34, 0.12), V(0, 1.33, -0.68), rgb(50, 5, 8))
	P("DentesCima", b.head, V(0.66, 0.11, 0.08), V(0, 1.45, -0.75), OSSO)
	b.mandibula = P("Mandibula", b.head, V(0.86, 0.26, 0.6), V(0, 1.1, -0.48), c.pele, { mat = c.matPele, pivo = V(0, 0.1, 0.3) })
	for _, x in { -0.28, 0, 0.28 } do
		P("Dente", b.mandibula, V(0.12, 0.18, 0.08), V(x, 1.26, -0.74), OSSO)
	end

	for nome, lado in { BracoE = -1, BracoD = 1 } do
		local x = lado * (0.98 * L + 0.42)
		local g = c.braco or 0.72
		local br = P(nome, b.torso, V(g, 2, g), V(x, 0, 0), c.pele, { mat = c.matPele, forma = "Head", pivo = V(0, 0.85, 0) })
		b[nome] = br
		P("Manga", br, V(g * 1.22, 0.85, g * 1.22), V(x, 0.62, 0), c.roupa, { mat = c.mat or MAT.Fabric, forma = "Head" })
		P("Mao", br, V(g * 1.1, 0.55, g * 1.15), V(x, -1.1, 0), escura, { forma = "Sphere" })
		if c.garras then
			for _, dx in { -0.22, 0, 0.22 } do
				P("Garra", br, V(0.12, 0.5, 0.14), CFrame.new(x + dx, -1.45, -0.12) * CFrame.Angles(rad(12), 0, 0), OSSO, { forma = "Sphere" })
			end
		end
	end
	for nome, lado in { PernaE = -1, PernaD = 1 } do
		local x = lado * 0.5 * L
		local pe = P(nome, root, V(0.88 * L, 2, 0.92), V(x, -1.95, 0), c.calca, { mat = c.mat or MAT.Fabric, pivo = V(0, 0.95, 0) })
		b[nome] = pe
		P("Sapato", pe, V(0.92 * L, 0.42, 1.3), V(x, -2.78, -0.2), c.sapato or ESCURO, { mat = MAT.Leather })
		if not c.limpo then P("Joelho", pe, V(0.5, 0.45, 0.1), V(x, -1.8, -0.45), escura, { forma = "Sphere" }) end
	end
	return b
end

---------------------------------------------------------------- zumbis comuns
local PELES = { rgb(120, 165, 95), rgb(98, 140, 92), rgb(140, 160, 120), rgb(125, 140, 135), rgb(110, 150, 70) }
local feitio = {}

-- fantasias: o zumbi ainda usa a roupa de quando era gente
local FANTASIAS = {
	function(P, b) -- operário
		P("Capacete", b.head, V(1.5, 0.75, 1.55), V(0, 2.3, -0.1), rgb(255, 190, 30), { forma = "Sphere" })
		P("AbaCapacete", b.head, V(1.4, 0.1, 0.7), V(0, 2.18, -0.75), rgb(255, 190, 30))
		for _, x in { -0.5, 0.5 } do P("Faixa", b.torso, V(0.25, 1.9, 0.06), V(x, 0.05, -0.56), rgb(255, 240, 90), { mat = MAT.Neon }) end
		return rgb(235, 110, 30), rgb(50, 60, 90)
	end,
	function(P, b) -- policial
		P("Quepe", b.head, V(1.45, 0.4, 1.45), V(0, 2.38, -0.1), rgb(25, 30, 60), { mat = MAT.Fabric })
		P("AbaQuepe", b.head, V(1.2, 0.08, 0.5), V(0, 2.2, -0.95), ESCURO)
		P("Distintivo", b.torso, V(0.35, 0.4, 0.08), V(-0.55, 0.45, -0.58), rgb(255, 205, 60), { mat = MAT.Metal })
		return rgb(40, 55, 110), rgb(25, 30, 55)
	end,
	function(P, b) -- executivo
		P("Camisa", b.torso, V(0.6, 1.5, 0.06), V(0, 0.2, -0.54), rgb(230, 230, 225), { mat = MAT.Fabric })
		P("Gravata", b.torso, V(0.24, 1.2, 0.06), CFrame.new(0.05, 0.15, -0.6) * CFrame.Angles(0, 0, rad(9)), rgb(170, 25, 30), { mat = MAT.Fabric })
		P("Cabelo", b.head, V(1.35, 0.6, 1.35), V(0, 2.2, 0.02), rgb(50, 35, 25), { mat = MAT.Fabric, forma = "Sphere" })
		return rgb(55, 55, 65), rgb(45, 45, 55)
	end,
	function(P, b) -- cozinheiro
		P("ChapeuBase", b.head, V(1.2, 0.5, 1.2), V(0, 2.4, -0.1), rgb(240, 240, 235), { mat = MAT.Fabric })
		P("ChapeuTopo", b.head, V(1.6, 0.8, 1.6), V(0, 2.85, -0.1), rgb(240, 240, 235), { mat = MAT.Fabric, forma = "Sphere" })
		P("Avental", b.torso, V(1.4, 1.9, 0.06), V(0, -0.3, -0.56), rgb(225, 220, 205), { mat = MAT.Fabric })
		return rgb(215, 215, 210), rgb(60, 60, 60)
	end,
	function(P, b) -- turista
		P("Bone", b.head, V(1.4, 0.65, 1.4), V(0, 2.2, -0.05), rgb(210, 50, 60), { mat = MAT.Fabric, forma = "Sphere" })
		P("AbaBone", b.head, V(1, 0.1, 0.7), V(0, 2.15, -0.95), rgb(210, 50, 60), { mat = MAT.Fabric })
		P("Mochila", b.torso, V(1.5, 1.5, 0.7), V(0, 0.1, 0.85), rgb(60, 110, 70), { mat = MAT.Fabric })
		return rgb(60, 140, 170), rgb(150, 130, 95)
	end,
	function(P, b) -- roqueiro
		for _, z in { -0.35, 0, 0.35 } do P("Moicano", b.head, V(0.2, 0.9, 0.45), CFrame.new(0, 2.5, z) * CFrame.Angles(z, 0, 0), rgb(220, 50, 190), { mat = MAT.Neon }) end
		P("Corrente", b.torso, V(1, 0.12, 0.1), CFrame.new(0, 0.6, -0.6) * CFrame.Angles(0, 0, rad(-14)), rgb(190, 190, 200), { mat = MAT.Metal })
		return rgb(35, 30, 38), rgb(40, 40, 70)
	end,
}

function feitio.comum(P, root, model)
	local b = humano(P, root, { pele = PELES[math.random(#PELES)], roupa = rgb(90, 90, 90), calca = rgb(60, 50, 40),
		costelas = math.random() < 0.6, olho = rgb(255, 70, 40) })
	local roupa, calca = FANTASIAS[math.random(#FANTASIAS)](P, b)
	local sujo = math.random() * 0.25
	for _, p in model:GetChildren() do
		if p.Name == "Torso" or p.Name == "Ombros" or p.Name == "Manga" or p.Name == "Rasgo" then
			p.Color = roupa:Lerp(ESCURO, sujo)
		elseif p.Name == "PernaE" or p.Name == "PernaD" then
			p.Color = calca:Lerp(ESCURO, sujo)
		end
	end
	return b, 75
end

function feitio.corredor(P, root)
	local b = humano(P, root, { pele = rgb(175, 150, 130), roupa = rgb(150, 35, 35), calca = rgb(35, 35, 45), larg = 0.8, braco = 0.55,
		costelas = true, garras = true, olho = rgb(255, 230, 60) })
	P("Faixa", b.head, V(1.36, 0.2, 1.36), V(0, 2.08, -0.1), rgb(250, 250, 250), { mat = MAT.Fabric })
	return b, 30
end

function feitio.cuspidor(P, root)
	local verde = rgb(130, 255, 50)
	local b = humano(P, root, { pele = rgb(115, 150, 60), roupa = rgb(80, 75, 50), calca = rgb(60, 55, 45), olho = verde, gordo = true, corBarriga = rgb(125, 160, 65) })
	P("Papo", b.head, V(1.1, 0.8, 0.9), V(0, 0.95, -0.55), verde, { mat = MAT.Neon, trans = 0.25, forma = "Sphere" })
	for i, q in { V(-0.6, 0.1, -1.2), V(0.5, -0.3, -1.35), V(0.2, 0.35, -1.15), V(-0.3, -0.7, -1.2) } do
		P("Pustula", b.torso, V(0.35, 0.35, 0.3) * (1 + i * 0.08), q, verde, { mat = MAT.Neon, forma = "Sphere" })
	end
	particulas(b.mandibula, verde, { taxa = 6, sobe = -8, tam = 0.4, luz = 0.5 })
	return b, 20
end

function feitio.brutamontes(P, root)
	local b = humano(P, root, { pele = rgb(105, 125, 85), roupa = rgb(95, 75, 55), calca = rgb(60, 70, 95), larg = 1.35, braco = 1.15, gordo = true,
		corBarriga = rgb(105, 125, 85), garras = true, olho = rgb(255, 120, 30) })
	for _, x in { -1.6, 1.6 } do
		P("Ombreira", b.torso, V(1.4, 0.9, 1.4), V(x, 1.05, 0), rgb(95, 95, 100), { mat = MAT.CorrodedMetal, forma = "Sphere" })
		P("Espinho", b.torso, V(0.3, 0.9, 0.3), CFrame.new(x * 1.1, 1.6, 0) * CFrame.Angles(0, 0, rad(-x * 14)), OSSO, { forma = "Sphere" })
	end
	P("Corrente", b.torso, V(3, 0.22, 0.2), CFrame.new(0, 0.2, -1.3) * CFrame.Angles(0, 0, rad(28)), rgb(120, 120, 125), { mat = MAT.Metal })
	return b, 25
end

function feitio.explosivo(P, root)
	local fogo = rgb(255, 130, 20)
	local b = humano(P, root, { pele = rgb(160, 110, 85), roupa = rgb(85, 70, 60), calca = rgb(50, 45, 45), olho = fogo, gordo = true, corBarriga = rgb(190, 90, 50) })
	P("Nucleo", b.torso, V(1.3, 1.2, 0.7), V(0, -0.2, -1.2), fogo, { mat = MAT.Neon, trans = 0.1, forma = "Sphere" })
	for _, x in { -0.7, 0, 0.7 } do
		P("Dinamite", b.torso, V(0.45, 1.3, 0.45), V(x, 0.2, 0.75), rgb(200, 30, 30))
		P("Pavio", b.torso, V(0.1, 0.4, 0.1), V(x, 1, 0.75), rgb(255, 230, 120), { mat = MAT.Neon })
	end
	luz(b.torso, fogo, 10)
	particulas(b.torso, fogo, { taxa = 8, cor2 = rgb(70, 60, 60), luz = 0.4 })
	return b, 55
end

-- esqueleto sem arma. Devolve também os braços, para quem for segurar alguma coisa
local function ossada(P, root, verde)
	local osso = OSSO:Lerp(rgb(170, 190, 150), math.random() * 0.4)
	local torso = P("Torso", root, V(0.3, 2, 0.3), V(0, 0, 0.1), osso, { pivo = V(0, -1, 0) })
	for i = 0, 3 do P("Costela", torso, V(1.7 - i * 0.2, 0.18, 0.9), V(0, 0.75 - i * 0.38, 0), osso, { forma = "Sphere" }) end
	P("Bacia", torso, V(1.3, 0.45, 0.6), V(0, -0.95, 0), osso, { forma = "Sphere" })
	P("Coracao", torso, V(0.55, 0.55, 0.4), V(0, 0.35, -0.25), verde, { mat = MAT.Neon, forma = "Sphere" })
	local head = P("Head", torso, V(1.2, 1.15, 1.2), V(0, 1.75, 0), osso, { forma = "Sphere", pivo = V(0, -0.5, 0) })
	for _, x in { -0.27, 0.27 } do
		P("Orbita", head, V(0.4, 0.42, 0.25), V(x, 1.8, -0.5), ESCURO, { forma = "Sphere" })
		P("Olho", head, V(0.2, 0.2, 0.16), V(x, 1.8, -0.6), verde, { mat = MAT.Neon, forma = "Sphere" })
	end
	P("Nariz", head, V(0.16, 0.22, 0.12), V(0, 1.55, -0.58), ESCURO)
	local mand = P("Mandibula", head, V(0.75, 0.22, 0.6), V(0, 1.12, -0.25), osso, { pivo = V(0, 0.1, 0.3) })
	P("Dente", mand, V(0.6, 0.16, 0.08), V(0, 1.28, -0.5), rgb(245, 240, 215))
	local b = { torso = torso, head = head }
	for nome, x in { BracoE = -1.05, BracoD = 1.05 } do
		local br = P(nome, torso, V(0.3, 2, 0.3), V(x, 0, 0), osso, { pivo = V(0, 0.85, 0) })
		b[nome] = br
		P("Ombro", torso, V(0.5, 0.45, 0.5), V(x, 0.9, 0), osso, { forma = "Sphere" })
		P("Cotovelo", br, V(0.42, 0.35, 0.42), V(x, -0.1, 0), osso, { forma = "Sphere" })
		P("Mao", br, V(0.45, 0.45, 0.45), V(x, -1.1, 0), osso, { forma = "Sphere" })
	end
	for nome, x in { PernaE = -0.4, PernaD = 0.4 } do
		local pe = P(nome, root, V(0.34, 2, 0.34), V(x, -1.95, 0), osso, { pivo = V(0, 0.95, 0) })
		P("JoelhoOsso", pe, V(0.46, 0.4, 0.46), V(x, -1.95, -0.05), osso, { forma = "Sphere" })
		P("Pe", pe, V(0.4, 0.25, 0.9), V(x, -2.87, -0.2), osso)
	end
	return b
end

-- guerreiro: espada enferrujada e escudo
function feitio.esqueleto(P, root)
	local b = ossada(P, root, rgb(120, 255, 90))
	P("Elmo", b.head, V(1.36, 0.8, 1.4), V(0, 2.1, 0.05), rgb(100, 85, 70), { mat = MAT.CorrodedMetal, forma = "Sphere" })
	for _, x in { -0.75, 0.75 } do P("ChifreElmo", b.head, V(0.2, 0.7, 0.2), CFrame.new(x, 2.45, 0) * CFrame.Angles(0, 0, rad(-x * 45)), OSSO, { forma = "Sphere" }) end
	local d, e = b.BracoD, b.BracoE
	P("Lamina", d, V(0.12, 0.4, 2.6), V(1.05, -1.1, -1.5), rgb(150, 150, 145), { mat = MAT.CorrodedMetal })
	P("Guarda", d, V(0.2, 0.8, 0.2), V(1.05, -1.1, -0.35), rgb(90, 65, 40), { mat = MAT.Wood })
	P("Escudo", e, V(1.7, 0.22, 1.9), V(-1.15, -1.35, 0), rgb(96, 66, 42), { mat = MAT.WoodPlanks })
	P("Umbo", e, V(0.6, 0.35, 0.6), V(-1.15, -1.5, 0), rgb(130, 130, 135), { mat = MAT.CorrodedMetal, forma = "Sphere" })
	return b, 45
end

-- arco na mão esquerda: com o braço na horizontal, -Y aponta para o alvo e Z vira a altura do arco
local function armarArco(P, b, pano, brilho, elite)
	local e, madeira = b.BracoE, elite and rgb(60, 50, 75) or rgb(104, 68, 38)
	for _, z in { -1, 1 } do
		P("Arco", e, V(0.18, 0.2, 1), CFrame.new(-1.05, -1.3, z * 0.45) * CFrame.Angles(rad(z * 12), 0, 0), madeira, { mat = MAT.Wood })
		P("Arco", e, V(0.15, 0.17, 0.95), CFrame.new(-1.05, -1.06, z * 1.3) * CFrame.Angles(rad(z * 24), 0, 0), madeira, { mat = MAT.Wood })
	end
	P("Corda", e, V(0.04, 0.04, 3.4), V(-1.05, -0.85, 0), rgb(235, 235, 220))
	P("Flecha", e, V(0.1, 2.5, 0.1), V(-1.05, -0.55, 0), rgb(150, 110, 70), { mat = MAT.Wood })
	P("FlechaPonta", e, V(0.2, 0.36, 0.2), V(-1.05, -1.9, 0), brilho or rgb(170, 170, 175), { mat = brilho and MAT.Neon or MAT.Metal })
	P("FlechaPena", e, V(0.06, 0.45, 0.34), V(-1.05, 0.55, 0), rgb(200, 50, 50), { mat = MAT.Fabric })
	-- aljava nas costas
	P("Aljava", b.torso, V(0.6, 1.7, 0.5), CFrame.new(0.2, 0.2, 0.7) * CFrame.Angles(0, 0, rad(-22)), rgb(84, 54, 34), { mat = MAT.Leather })
	for i, x in { 0.42, 0.6, 0.78 } do
		P("Pena", b.torso, V(0.08, 0.6, 0.2), CFrame.new(x, 1.2 + i * 0.04, 0.6 + i * 0.07) * CFrame.Angles(0, 0, rad(-22)), rgb(200, 50, 50), { mat = MAT.Fabric })
	end
	P("Correia", b.torso, V(0.2, 2.1, 0.08), CFrame.new(0, 0.2, -0.5) * CFrame.Angles(0, 0, rad(32)), rgb(84, 54, 34), { mat = MAT.Leather })
	P("Capuz", b.head, V(1.5, 1.4, 1.35), V(0, 1.95, 0.22), pano, { mat = MAT.Fabric, forma = "Sphere" })
	P("CapuzPonta", b.head, V(0.6, 0.9, 0.6), CFrame.new(0, 2.5, 0.65) * CFrame.Angles(rad(45), 0, 0), pano, { mat = MAT.Fabric, forma = "Sphere" })
	P("Capa", b.torso, V(1.7, 2.6, 0.1), CFrame.new(0, -0.4, 0.5) * CFrame.Angles(rad(-7), 0, 0), pano, { mat = MAT.Fabric })
end

function feitio.arqueiro(P, root)
	local b = ossada(P, root, rgb(120, 255, 90))
	local panos = { rgb(52, 74, 48), rgb(78, 56, 40), rgb(58, 60, 72) }
	armarArco(P, b, panos[math.random(#panos)])
	return b, 12
end

-- elite: armadura escura e três flechas de fogo
function feitio.arqueiroElite(P, root)
	local fogo = rgb(255, 130, 40)
	local b = ossada(P, root, fogo)
	armarArco(P, b, rgb(110, 22, 34), fogo, true)
	P("Peitoral", b.torso, V(1.75, 1.2, 1), V(0, 0.45, -0.02), rgb(58, 54, 68), { mat = MAT.Metal, forma = "Sphere" })
	for _, x in { -1.05, 1.05 } do P("Ombreira", b.torso, V(0.95, 0.6, 0.95), V(x, 1.05, 0), rgb(58, 54, 68), { mat = MAT.Metal, forma = "Sphere" }) end
	P("Testeira", b.head, V(1.1, 0.2, 0.2), V(0, 2.12, -0.5), rgb(255, 195, 50), { mat = MAT.Metal })
	luz(b.BracoE, fogo, 9, 1.5)
	return b, 12
end

-- fantasma: lençol rasgado flutuando, sem pernas
function feitio.fantasma(P, root)
	local claro, brilho = rgb(205, 235, 245), rgb(120, 225, 255)
	local pano = { mat = MAT.SmoothPlastic, trans = 0.3 }
	local function com(extra)
		local t = table.clone(pano)
		for k, v in extra do t[k] = v end
		return t
	end
	local b = {}
	b.torso = P("Torso", root, V(1.9, 2.6, 1.5), V(0, 0, 0), claro, com({ forma = "Sphere", pivo = V(0, 0.6, 0) }))
	P("Nucleo", b.torso, V(0.6, 0.8, 0.5), V(0, 0.1, -0.1), brilho, { mat = MAT.Neon, trans = 0.3, forma = "Sphere" })
	b.head = P("Head", b.torso, V(1.6, 1.7, 1.55), V(0, 1.5, -0.05), claro, com({ forma = "Sphere", pivo = V(0, -0.7, 0) }))
	P("Capuz", b.head, V(1.85, 1.7, 1.6), V(0, 1.68, 0.18), rgb(165, 200, 220), { mat = MAT.Fabric, trans = 0.4, forma = "Sphere" })
	for _, x in { -0.34, 0.34 } do
		P("Orbita", b.head, V(0.46, 0.62, 0.25), CFrame.new(x, 1.62, -0.72) * CFrame.Angles(0, 0, rad(x * 35)), rgb(12, 16, 26), { forma = "Sphere" })
		P("Olho", b.head, V(0.2, 0.24, 0.16), V(x, 1.6, -0.82), brilho, { mat = MAT.Neon, forma = "Sphere" })
	end
	b.mandibula = P("Mandibula", b.head, V(0.55, 0.75, 0.3), V(0, 1, -0.7), rgb(12, 16, 26), { forma = "Sphere", pivo = V(0, 0.3, 0.2) })
	for nome, x in { BracoE = -1, BracoD = 1 } do
		local br = P(nome, b.torso, V(0.5, 1.9, 0.5), V(x, 0, 0), claro, com({ forma = "Sphere", pivo = V(0, 0.85, 0) }))
		P("MangaRasgada", br, V(0.75, 1.1, 0.7), V(x, -0.35, 0.1), rgb(165, 200, 220), { mat = MAT.Fabric, trans = 0.45, forma = "Sphere" })
		for _, dx in { -0.16, 0, 0.16 } do P("Dedo", br, V(0.1, 0.55, 0.1), V(x + dx, -1.05, 0), claro, { forma = "Sphere" }) end
	end
	-- cauda em pontas, cada uma balança sozinha
	P("Barra", b.torso, V(2.3, 2.4, 1.9), V(0, -0.95, 0.1), claro, com({ forma = "Sphere", trans = 0.35 }))
	for i, q in { { -0.62, -1.75, 0.1, 1.7 }, { 0.62, -1.7, 0.1, 1.6 }, { 0.05, -2, 0.3, 2.3 }, { 0, -1.75, -0.35, 1.6 } } do
		P("Cauda" .. i, b.torso, V(0.95, q[4], 0.8), V(q[1], q[2], q[3]), claro, com({ forma = "Sphere", trans = 0.5, pivo = V(0, 0.6, 0) }))
	end
	-- corrente quebrada no pulso
	for i = 0, 2 do P("Elo", b.BracoE, V(0.22, 0.28, 0.1), CFrame.new(-1, -1.45 - i * 0.24, 0) * CFrame.Angles(0, i * math.pi / 2, 0), rgb(90, 95, 110), { mat = MAT.Metal }) end
	luz(b.torso, brilho, 12, 1.4)
	particulas(b.torso, brilho, { taxa = 6, cor2 = claro, tam = 1.3, sobe = -2, luz = 0.5 })
	return b, 80
end

-- cabeça de abóbora acesa por dentro, centrada em c. Devolve a cabeça (com a mandíbula presa nela)
local function cabecaAbobora(P, pai, c, pivo, cor)
	local fogo = rgb(255, 190, 40)
	local head = P("Head", pai, V(2, 1.8, 2), c, cor, { forma = "Sphere", pivo = pivo })
	for i = 0, 7 do
		local a = CFrame.Angles(0, i * math.pi / 4 + math.pi / 8, 0)
		P("Gomo", head, V(1, 1.95, 1.05), CFrame.new(c) * a * CFrame.new(0, 0, -0.68), i % 2 == 0 and cor or cor:Lerp(ESCURO, 0.12), { forma = "Sphere" })
	end
	P("Cabinho", head, V(0.36, 0.8, 0.36), CFrame.new(c + V(0.08, 1.15, 0)) * CFrame.Angles(0, 0, rad(-16)), rgb(70, 92, 40), { mat = MAT.Wood })
	P("Folha", head, V(0.9, 0.12, 0.6), CFrame.new(c + V(-0.4, 0.95, 0.1)) * CFrame.Angles(0, 0, rad(18)), rgb(76, 110, 44), { mat = MAT.Fabric, forma = "Sphere" })
	for _, x in { -0.42, 0.42 } do
		P("Olho", head, V(0.46, 0.46, 0.3), CFrame.new(c + V(x, 0.28, -1.12)) * CFrame.Angles(0, 0, rad(45)), fogo, { mat = MAT.Neon })
		P("Sobrancelha", head, V(0.72, 0.2, 0.34), CFrame.new(c + V(x, 0.56, -1.14)) * CFrame.Angles(0, 0, rad(x * 70)), cor, {})
	end
	P("Nariz", head, V(0.2, 0.2, 0.2), CFrame.new(c + V(0, -0.02, -1.18)) * CFrame.Angles(0, 0, rad(45)), fogo, { mat = MAT.Neon })
	local mand = P("Mandibula", head, V(1.3, 0.3, 0.2), c + V(0, -0.45, -1.1), fogo, { mat = MAT.Neon, pivo = V(0, 0.1, 0.5) })
	for i = -2, 2 do
		P("Dente", mand, V(0.17, 0.24, 0.12), c + V(i * 0.25, -0.45 + (i % 2 == 0 and 0.08 or -0.08), -1.2), cor:Lerp(ESCURO, 0.3), {})
	end
	return head
end

function feitio.abobora(P, root)
	local fogo = rgb(255, 150, 30)
	local cores = { rgb(235, 115, 25), rgb(220, 95, 20), rgb(240, 140, 40) }
	local head = cabecaAbobora(P, root, V(0, 0, 0), V(0, 0, 0), cores[math.random(#cores)])
	luz(head, fogo, 10, 0.8)
	particulas(head, fogo, { taxa = 9, cor2 = rgb(90, 50, 20), tam = 1.1, sobe = 2, luz = 0.6 })
	return { torso = head, head = head }, 0
end

-- Rei Abóbora: espantalho de casaco rasgado, coroa e foice
function feitio.reiAbobora(P, root)
	local fogo, pano, palha, vinha = rgb(255, 150, 30), rgb(62, 34, 76), rgb(205, 170, 85), rgb(74, 88, 42)
	local torso = P("Torso", root, V(1.7, 2.1, 1), V(0, 0, 0), pano, { mat = MAT.Fabric, pivo = V(0, -1, 0) })
	P("Ombros", torso, V(2.6, 0.9, 1.2), V(0, 0.8, 0), pano, { mat = MAT.Fabric, forma = "Sphere" })
	P("Camisa", torso, V(0.8, 1.7, 0.08), V(0, 0, -0.52), palha, { mat = MAT.Fabric })
	for i = -1, 1 do P("Botao", torso, V(0.2, 0.2, 0.1), V(0, i * 0.5, -0.58), fogo, { mat = MAT.Neon, forma = "Sphere" }) end
	P("Capa", torso, V(2.7, 3.8, 0.14), CFrame.new(0, -0.8, 0.75) * CFrame.Angles(rad(-9), 0, 0), rgb(44, 24, 56), { mat = MAT.Fabric })
	for i = 0, 6 do
		local a = rad(-90 + i * 30)
		P("Palha", torso, V(0.2, 0.9, 0.2), CFrame.new(math.sin(a) * 0.8, 1.05, -math.cos(a) * 0.5) * CFrame.Angles(rad(-35), 0, -a * 0.5), palha, { mat = MAT.Fabric })
	end
	local head = cabecaAbobora(P, torso, V(0, 2.05, 0), V(0, -0.9, 0), rgb(235, 110, 20))
	for i = 0, 6 do
		local a = i * math.pi * 2 / 7
		P("CoroaPonta", head, V(0.26, 0.75, 0.2), CFrame.new(math.cos(a) * 0.72, 3.05, math.sin(a) * 0.72) * CFrame.Angles(0, -a, rad(-12)), rgb(255, 200, 50), { mat = MAT.Metal })
	end
	local b = { torso = torso, head = head }
	for nome, x in { BracoE = -1.35, BracoD = 1.35 } do
		local br = P(nome, torso, V(0.5, 2, 0.5), V(x, 0, 0), vinha, { mat = MAT.Wood, pivo = V(0, 0.85, 0) })
		b[nome] = br
		P("Manga", br, V(0.95, 1.2, 0.95), V(x, 0.45, 0), pano, { mat = MAT.Fabric, forma = "Sphere" })
		P("PalhaMao", br, V(0.8, 0.5, 0.8), V(x, -0.85, 0), palha, { mat = MAT.Fabric, forma = "Sphere" })
		for _, dx in { -0.22, 0, 0.22 } do P("Garra", br, V(0.12, 0.7, 0.14), CFrame.new(x + dx, -1.3, -0.1) * CFrame.Angles(rad(15), 0, rad(dx * 60)), vinha, { mat = MAT.Wood }) end
	end
	for nome, x in { PernaE = -0.45, PernaD = 0.45 } do
		local pe = P(nome, root, V(0.65, 2, 0.7), V(x, -1.95, 0), rgb(58, 46, 40), { mat = MAT.Fabric, pivo = V(0, 0.95, 0) })
		P("PalhaPe", pe, V(0.9, 0.4, 0.9), V(x, -2.5, 0), palha, { mat = MAT.Fabric, forma = "Sphere" })
		P("Bota", pe, V(0.75, 0.4, 1.3), V(x, -2.8, -0.2), ESCURO, { mat = MAT.Leather })
	end
	local d = b.BracoD
	P("Cabo", d, V(0.2, 0.2, 5.4), V(1.35, -1.15, -0.8), rgb(70, 48, 32), { mat = MAT.Wood })
	for i = 0, 3 do
		P("Foice", d, V(0.12, 1, 0.75 - i * 0.14), CFrame.new(1.35, -1.5 - i * 0.75, -3.35 + i * i * 0.13) * CFrame.Angles(rad(i * 13), 0, 0), rgb(175, 180, 190), { mat = MAT.Metal })
	end
	luz(head, fogo, 18, 1)
	particulas(head, fogo, { taxa = 10, cor2 = rgb(80, 40, 20), tam = 1.8, sobe = 5, luz = 0.6 })
	return b, 40
end

-- General Caveira: o esqueleto do arco gigante
function feitio.esqueletoGeneral(P, root)
	local fogo, aco, ouro = rgb(255, 130, 40), rgb(52, 50, 62), rgb(255, 195, 50)
	local b = ossada(P, root, fogo)
	armarArco(P, b, rgb(105, 16, 28), fogo, true)
	P("Peitoral", b.torso, V(2, 1.35, 1.1), V(0, 0.45, -0.02), aco, { mat = MAT.Metal, forma = "Sphere" })
	P("Medalha", b.torso, V(0.4, 0.4, 0.12), V(-0.4, 0.5, -0.56), ouro, { mat = MAT.Metal, forma = "Sphere" })
	for _, x in { -1.1, 1.1 } do
		P("Ombreira", b.torso, V(1.2, 0.8, 1.2), V(x, 1.1, 0), aco, { mat = MAT.Metal, forma = "Sphere" })
		for i = 0, 1 do P("Espinho", b.torso, V(0.2, 0.8, 0.2), CFrame.new(x * (1 + i * 0.35), 1.65 - i * 0.1, 0) * CFrame.Angles(0, 0, rad(-x * (8 + i * 26))), OSSO, { forma = "Sphere" }) end
		P("Chifre", b.head, V(0.3, 1.2, 0.3), CFrame.new(x * 0.72, 2.6, 0) * CFrame.Angles(0, 0, rad(-x * 34)), OSSO, { forma = "Sphere" })
	end
	P("Testeira", b.head, V(1.25, 0.28, 0.24), V(0, 2.14, -0.52), ouro, { mat = MAT.Metal })
	P("Joia", b.head, V(0.26, 0.3, 0.16), V(0, 2.16, -0.66), fogo, { mat = MAT.Neon, forma = "Sphere" })
	P("Tabardo", b.torso, V(0.9, 1.9, 0.1), V(0, -1.75, -0.4), rgb(105, 16, 28), { mat = MAT.Fabric })
	luz(b.torso, fogo, 16, 1)
	particulas(b.torso, fogo, { taxa = 8, cor2 = rgb(60, 30, 30), tam = 1.2, luz = 0.5 })
	return b, 12
end

-- coveiro: zumbi forte com pá e lampião
function feitio.coveiro(P, root)
	local b = humano(P, root, { pele = rgb(110, 135, 110), roupa = rgb(60, 54, 62), calca = rgb(44, 40, 40), larg = 1.2, braco = 0.95, costelas = true, olho = rgb(255, 190, 60) })
	P("AbaChapeu", b.head, V(2.3, 0.14, 2.3), CFrame.new(0, 2.24, -0.1) * CFrame.Angles(rad(-5), 0, 0), rgb(30, 26, 30), { mat = MAT.Fabric, forma = "Sphere" })
	P("Cartola", b.head, V(1.25, 0.95, 1.25), CFrame.new(0, 2.7, -0.05) * CFrame.Angles(0, 0, rad(6)), rgb(30, 26, 30), { mat = MAT.Fabric })
	P("FitaCartola", b.head, V(1.3, 0.2, 1.3), CFrame.new(0, 2.38, -0.07) * CFrame.Angles(0, 0, rad(6)), rgb(120, 25, 35), { mat = MAT.Fabric })
	P("Cachecol", b.torso, V(1.5, 0.45, 1.35), V(0, 1.08, -0.05), rgb(120, 25, 35), { mat = MAT.Fabric, forma = "Sphere" })
	P("Casaco", b.torso, V(2.5, 1.3, 1.25), V(0, -1.4, 0.08), rgb(60, 54, 62), { mat = MAT.Fabric })
	local d, e = b.BracoD, b.BracoE
	P("Cabo", d, V(0.22, 0.22, 4.4), V(1.6, -1.15, -0.9), rgb(96, 64, 38), { mat = MAT.Wood })
	P("Pa", d, V(0.16, 1.2, 1.5), V(1.6, -1.15, -3.7), rgb(140, 142, 150), { mat = MAT.CorrodedMetal })
	P("PaPonta", d, V(0.15, 0.7, 0.5), V(1.6, -1.15, -4.6), rgb(140, 142, 150), { mat = MAT.CorrodedMetal })
	P("AlcaLampiao", e, V(0.1, 0.5, 0.1), V(-1.6, -1.6, 0), ESCURO, { mat = MAT.Metal })
	local l = P("Lampiao", e, V(0.6, 0.75, 0.6), V(-1.6, -2.15, 0), rgb(255, 190, 70), { mat = MAT.Neon, trans = 0.1 })
	P("TampaLampiao", e, V(0.75, 0.15, 0.75), V(-1.6, -1.75, 0), ESCURO, { mat = MAT.Metal })
	luz(l, rgb(255, 180, 70), 12, 1.5)
	return b, 35
end

-- cavaleiro: armadura enferrujada e montante
function feitio.cavaleiro(P, root)
	local aco, ferrugem, azul = rgb(100, 104, 118), rgb(112, 74, 54), rgb(90, 190, 255)
	local b = humano(P, root, { pele = rgb(120, 140, 140), roupa = aco, calca = rgb(70, 72, 84), mat = MAT.CorrodedMetal, limpo = true, larg = 1.25, braco = 0.9, olho = azul, sapato = aco })
	P("Elmo", b.head, V(1.75, 1.35, 1.75), V(0, 2.1, -0.08), aco, { mat = MAT.Metal, forma = "Sphere" })
	P("Visor", b.head, V(1.3, 0.2, 0.3), V(0, 1.84, -0.92), azul, { mat = MAT.Neon })
	P("Focinheira", b.head, V(1.15, 0.8, 0.5), V(0, 1.35, -0.78), ferrugem, { mat = MAT.CorrodedMetal })
	for i = -1, 1 do P("Respiro", b.head, V(0.12, 0.5, 0.06), V(i * 0.28, 1.35, -1.04), ESCURO) end
	for i = 0, 3 do P("Penacho", b.head, V(0.28, 0.8 - i * 0.08, 0.5), CFrame.new(0, 2.95 - i * 0.16, -0.2 + i * 0.36) * CFrame.Angles(rad(-18 * i), 0, 0), rgb(130, 20, 34), { mat = MAT.Fabric, forma = "Sphere" }) end
	P("Couraca", b.torso, V(2.65, 1.7, 1.6), V(0, 0.2, -0.05), aco, { mat = MAT.Metal, forma = "Sphere" })
	P("Brasao", b.torso, V(0.7, 0.8, 0.12), V(0, 0.3, -0.86), rgb(130, 20, 34), { mat = MAT.Fabric })
	P("Tabardo", b.torso, V(1.1, 1.8, 0.12), V(0, -1.7, -0.62), rgb(130, 20, 34), { mat = MAT.Fabric })
	for _, x in { -1.65, 1.65 } do
		P("Ombreira", b.torso, V(1.5, 1, 1.5), V(x, 0.95, 0), ferrugem, { mat = MAT.CorrodedMetal, forma = "Sphere" })
		P("Espinho", b.torso, V(0.26, 0.9, 0.26), CFrame.new(x * 1.1, 1.6, 0) * CFrame.Angles(0, 0, rad(-x * 14)), aco, { mat = MAT.Metal, forma = "Sphere" })
	end
	local d = b.BracoD
	P("Cabo", d, V(0.24, 0.24, 1.3), V(1.65, -1.15, 0.1), ESCURO, { mat = MAT.Leather })
	P("Guarda", d, V(0.28, 1.7, 0.28), V(1.65, -1.15, -0.65), ferrugem, { mat = MAT.Metal })
	P("Lamina", d, V(0.16, 0.75, 4.2), V(1.65, -1.15, -2.9), rgb(175, 180, 190), { mat = MAT.Metal })
	P("FioAzul", d, V(0.2, 0.14, 3.9), V(1.65, -1.15, -2.8), azul, { mat = MAT.Neon })
	luz(b.head, azul, 10, 1.2)
	return b, 40
end

local function aracnideo(P, root, corpo, brilho, rainha)
	local torso = P("Torso", root, V(2.2, 1.5, 2.4), V(0, -1.2, -0.2), corpo, { mat = MAT.Slate, forma = "Sphere", pivo = V(0, 0, 0) })
	P("Abdome", torso, V(3.2, 2.7, 3.8), V(0, -0.7, 2.4), corpo, { mat = MAT.Slate, forma = "Sphere" })
	for i = 0, 2 do
		P("Marca", torso, V(1.3 - i * 0.3, 0.3, 0.7), CFrame.new(0, 0.55 - i * 0.12, 1.7 + i * 0.8) * CFrame.Angles(rad(-5 + i * 12), 0, 0), brilho, { mat = MAT.Neon, forma = "Sphere" })
	end
	local head = P("Head", torso, V(1.5, 1.2, 1.3), V(0, -1, -1.7), corpo, { mat = MAT.Slate, forma = "Sphere", pivo = V(0, 0, 0.5) })
	for _, q in { V(-0.28, -0.8, -2.25), V(0.28, -0.8, -2.25), V(-0.55, -0.65, -2), V(0.55, -0.65, -2), V(-0.22, -0.5, -2.05), V(0.22, -0.5, -2.05) } do
		P("Olho", head, V(0.26, 0.26, 0.2), q, brilho, { mat = MAT.Neon, forma = "Sphere" })
	end
	for _, x in { -0.3, 0.3 } do
		P("Presa", head, V(0.2, 0.8, 0.28), CFrame.new(x, -1.65, -2.2) * CFrame.Angles(rad(-12), 0, 0), OSSO, { forma = "Sphere" })
	end
	local n = 0
	for _, lado in { -1, 1 } do
		for i = 1, 4 do
			n += 1
			local giro = CFrame.new(lado * 0.8, -1.2, -1.3 + i * 0.45) * CFrame.Angles(0, rad(lado * (50 - i * 22)), 0)
			-- coxa sobe para fora, canela desce até o chão
			local coxa = P("Pata" .. n, torso, V(2.8, 0.45, 0.45), giro * CFrame.Angles(0, 0, rad(lado * 32)) * CFrame.new(lado * 1.3, 0, 0), corpo, { mat = MAT.Slate, forma = "Sphere", pivo = V(-lado * 1.3, 0, 0) })
			P("Canela", coxa, V(0.34, 3.3, 0.34), giro * CFrame.new(lado * 2.65, -0.2, 0) * CFrame.Angles(0, 0, rad(lado * 16)), corpo, { mat = MAT.Slate, forma = "Sphere" })
			P("Nó", coxa, V(0.5, 0.5, 0.5), giro * CFrame.new(lado * 2.25, 1.35, 0), brilho, { mat = MAT.Neon, forma = "Sphere" })
		end
	end
	if rainha then
		P("CoroaBase", head, V(1.2, 0.25, 1.1), V(0, -0.35, -1.65), rgb(255, 200, 50), { mat = MAT.Metal })
		for i = -2, 2 do
			P("CoroaPonta", head, V(0.18, 0.75, 0.18), CFrame.new(i * 0.26, 0.05, -1.95 + math.abs(i) * 0.12) * CFrame.Angles(0, 0, rad(-i * 9)), rgb(255, 200, 50), { mat = MAT.Metal })
		end
		luz(torso, brilho, 22)
		particulas(torso, brilho, { taxa = 6, luz = 0.6 })
	end
	return { torso = torso, head = head }, 0
end

function feitio.aranhinha(P, root)
	return aracnideo(P, root, rgb(60, 45, 70), rgb(230, 90, 255))
end

---------------------------------------------------------------- chefões
function feitio.aranha(P, root)
	return aracnideo(P, root, rgb(58, 42, 76), rgb(200, 80, 255), true)
end

function feitio.acougueiro(P, root)
	local b = humano(P, root, { pele = rgb(190, 130, 120), roupa = rgb(120, 110, 105), calca = rgb(50, 50, 60), larg = 1.3, braco = 1, gordo = true, olho = rgb(255, 40, 30) })
	P("Avental", b.torso, V(2, 2.6, 0.12), CFrame.new(0, -0.5, -1.42) * CFrame.Angles(rad(-4), 0, 0), rgb(225, 210, 195), { mat = MAT.Leather })
	for i, q in { V(-0.5, 0, -1.5), V(0.45, -0.7, -1.52), V(-0.2, -1.2, -1.55) } do
		P("Mancha", b.torso, V(0.7, 0.5 + i * 0.12, 0.06), CFrame.new(q) * CFrame.Angles(0, 0, i), SANGUE)
	end
	-- máscara costurada
	P("Mascara", b.head, V(1.36, 0.8, 0.2), V(0, 1.9, -0.6), rgb(150, 100, 75), { mat = MAT.Leather })
	for _, x in { -0.3, 0.3 } do P("Olho", b.head, V(0.3, 0.16, 0.1), V(x, 1.9, -0.74), rgb(255, 40, 30), { mat = MAT.Neon }) end
	for i = -2, 2 do P("Costura", b.head, V(0.05, 0.22, 0.05), V(i * 0.22, 2.2, -0.72), ESCURO) end
	-- cutelo gigante na direita, gancho na esquerda
	local d, e = b.BracoD, b.BracoE
	P("Cabo", d, V(0.25, 0.25, 1.5), V(1.7, -1.2, -0.6), rgb(90, 55, 30), { mat = MAT.Wood })
	P("Lamina", d, V(0.14, 1.4, 2.2), V(1.7, -0.9, -2.3), rgb(200, 200, 205), { mat = MAT.Metal })
	P("Fio", d, V(0.16, 0.25, 2.2), V(1.7, -1.5, -2.3), SANGUE)
	P("GanchoCabo", e, V(0.16, 1.2, 0.16), V(-1.7, -1.8, 0), rgb(150, 150, 155), { mat = MAT.Metal })
	P("GanchoPonta", e, V(0.16, 0.18, 0.8), V(-1.7, -2.4, -0.35), rgb(150, 150, 155), { mat = MAT.Metal })
	P("GanchoFim", e, V(0.16, 0.5, 0.16), V(-1.7, -2.2, -0.75), rgb(150, 150, 155), { mat = MAT.Metal })
	return b, 35
end

function feitio.rei(P, root)
	local ouro = rgb(255, 195, 50)
	local b = humano(P, root, { pele = rgb(85, 130, 65), roupa = rgb(120, 22, 30), calca = rgb(60, 40, 30), larg = 1.15, braco = 0.95, garras = true, costelas = true, olho = rgb(255, 215, 50) })
	P("CoroaBase", b.head, V(1.5, 0.35, 1.5), V(0, 2.4, -0.1), ouro, { mat = MAT.Metal })
	for i = 0, 7 do
		local a = i * math.pi / 4
		P("CoroaPonta", b.head, V(0.26, 0.65, 0.26), V(math.cos(a) * 0.62, 2.8, math.sin(a) * 0.62 - 0.1), ouro, { mat = MAT.Metal })
	end
	P("Joia", b.head, V(0.35, 0.35, 0.2), V(0, 2.42, -0.88), rgb(255, 40, 60), { mat = MAT.Neon, forma = "Sphere" })
	P("Manto", b.torso, V(2.8, 4, 0.16), CFrame.new(0, -0.9, 0.95) * CFrame.Angles(rad(-10), 0, 0), rgb(95, 10, 25), { mat = MAT.Fabric })
	P("Gola", b.torso, V(3, 0.7, 1.6), V(0, 1.05, 0.15), rgb(240, 235, 225), { mat = MAT.Fabric, forma = "Sphere" })
	P("Colar", b.torso, V(0.6, 0.6, 0.16), V(0, 0.45, -0.65), ouro, { mat = MAT.Metal, forma = "Sphere" })
	luz(b.head, ouro, 16)
	return b, 45
end

function feitio.seu67(P, root)
	-- cientista maluco de 67 anos: jaleco, cabelo espetado, óculos de laboratório, bengala elétrica
	local cinza, ciano = rgb(235, 235, 240), rgb(30, 255, 200)
	local b = humano(P, root, { pele = rgb(215, 195, 175), roupa = rgb(240, 240, 245), calca = rgb(70, 75, 90), limpo = true, olho = ciano })
	for _, q in { { -0.8, 1.9, 0, 50 }, { -0.7, 2.25, 0.1, 30 }, { 0.8, 1.9, 0, -50 }, { 0.7, 2.25, 0.1, -30 }, { -0.3, 2.45, 0.2, 12 }, { 0.3, 2.45, 0.2, -12 } } do
		P("Cabelo", b.head, V(0.45, 1, 0.6), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, 0, rad(q[4])), cinza, { mat = MAT.Fabric, forma = "Sphere" })
	end
	for _, x in { -0.32, 0.32 } do P("Lente", b.head, V(0.52, 0.52, 0.12), V(x, 1.82, -0.84), ciano, { mat = MAT.Neon, trans = 0.35, forma = "Sphere" }) end
	P("Armacao", b.head, V(1.25, 0.12, 0.1), V(0, 1.84, -0.82), ESCURO)
	P("Bigode", b.head, V(0.95, 0.24, 0.2), V(0, 1.47, -0.8), cinza, { mat = MAT.Fabric, forma = "Sphere" })
	P("Jaleco", b.torso, V(2.15, 1.5, 1.2), V(0, -1.5, 0.1), rgb(240, 240, 245), { mat = MAT.Fabric })
	P("Gravata", b.torso, V(0.3, 1.2, 0.1), V(0, 0.25, -0.58), rgb(200, 30, 30), { mat = MAT.Fabric })
	for i, x in { 0.35, 0.55, 0.75 } do P("Tubo", b.torso, V(0.14, 0.4, 0.14), V(x, 0.55, -0.6), ({ rgb(255, 80, 80), ciano, rgb(255, 220, 60) })[i], { mat = MAT.Neon }) end
	letreiro(P("Cracha", b.torso, V(0.8, 0.6, 0.08), V(-0.55, 0.35, -0.6), rgb(20, 20, 20)), "67", ciano)
	P("Bengala", b.BracoD, V(0.2, 0.2, 4), V(1.4, -1.1, -1), rgb(90, 55, 30), { mat = MAT.Wood })
	P("Orbe", b.BracoD, V(0.7, 0.7, 0.7), V(1.4, -1.1, -3.1), ciano, { mat = MAT.Neon, forma = "Sphere" })
	luz(b.head, ciano, 22)
	particulas(b.torso, ciano, { taxa = 5, luz = 0.8, tam = 0.5 })
	return b, 40
end

function feitio.robo42(P, root)
	local verm, lar, aco, esc = rgb(255, 40, 40), rgb(255, 170, 0), rgb(150, 155, 170), rgb(45, 48, 58)
	local torso = P("Torso", root, V(2.3, 1.9, 1.5), V(0, 0.1, 0), aco, { mat = MAT.Metal, pivo = V(0, -1, 0) })
	P("Cintura", torso, V(1.2, 0.5, 0.9), V(0, -1, 0), esc, { mat = MAT.DiamondPlate })
	P("Peito", torso, V(1.8, 1.1, 0.3), CFrame.new(0, 0.35, -0.82) * CFrame.Angles(rad(8), 0, 0), esc, { mat = MAT.DiamondPlate })
	letreiro(P("Placa42", torso, V(1.2, 0.8, 0.08), CFrame.new(0, 0.35, -1) * CFrame.Angles(rad(8), 0, 0), rgb(15, 15, 15)), "42", lar)
	P("Reator", torso, V(0.6, 0.6, 0.3), V(0, -0.5, -0.75), verm, { mat = MAT.Neon, forma = "Sphere" })
	for _, x in { -0.5, 0.5 } do
		P("Escape", torso, V(0.35, 1.5, 0.35), V(x, 1, 0.85), esc, { mat = MAT.Metal })
		particulas(P("Ponta", torso, V(0.4, 0.2, 0.4), V(x, 1.8, 0.85), lar, { mat = MAT.Neon }), rgb(70, 70, 75), { taxa = 5 })
	end
	local head = P("Head", torso, V(1.5, 1, 1.3), V(0, 1.75, 0), aco, { mat = MAT.Metal, pivo = V(0, -0.5, 0) })
	P("Olho", head, V(1.2, 0.28, 0.12), V(0, 1.85, -0.66), verm, { mat = MAT.Neon })
	P("Testa", head, V(1.6, 0.25, 1.4), V(0, 2.25, 0), lar, { mat = MAT.Metal })
	P("Antena", head, V(0.1, 0.9, 0.1), V(0.5, 2.8, 0.2), esc, { mat = MAT.Metal })
	P("PontaAntena", head, V(0.28, 0.28, 0.28), V(0.5, 3.3, 0.2), verm, { mat = MAT.Neon, forma = "Sphere" })
	local mand = P("Mandibula", head, V(1.1, 0.35, 1), V(0, 1.15, -0.2), esc, { mat = MAT.Metal, pivo = V(0, 0.1, 0.4) })
	for i = -2, 2 do P("Grade", mand, V(0.1, 0.3, 0.06), V(i * 0.2, 1.15, -0.72), aco, { mat = MAT.Metal }) end
	for nome, x in { BracoE = -1.75, BracoD = 1.75 } do
		P("Ombreira", torso, V(1.1, 0.8, 1.4), V(x, 1, 0), lar, { mat = MAT.Metal, forma = "Sphere" })
		local br = P(nome, torso, V(0.6, 2, 0.6), V(x, 0, 0), esc, { mat = MAT.Metal, pivo = V(0, 0.85, 0) })
		P("Antebraco", br, V(0.95, 1.2, 0.95), V(x, -0.75, 0), aco, { mat = MAT.DiamondPlate })
		P("Cano", br, V(0.6, 0.6, 0.6), V(x, -1.6, 0), esc, { mat = MAT.Metal })
		P("BocaCano", br, V(0.4, 0.1, 0.4), V(x, -1.92, 0), verm, { mat = MAT.Neon })
	end
	for nome, x in { PernaE = -0.6, PernaD = 0.6 } do
		local pe = P(nome, root, V(0.6, 2, 0.7), V(x, -1.95, 0), esc, { mat = MAT.Metal, pivo = V(0, 0.95, 0) })
		P("Canela", pe, V(0.9, 1, 1), V(x, -2.2, 0), aco, { mat = MAT.DiamondPlate })
		P("Pe", pe, V(1, 0.4, 1.6), V(x, -2.78, -0.2), lar, { mat = MAT.Metal })
	end
	luz(head, verm, 18)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V(0, 2, 0), V(0, -2, 0)
	a0.Parent, a1.Parent = root, root
	local t = Instance.new("Trail")
	t.Name, t.Attachment0, t.Attachment1 = "RastroInvestida", a0, a1
	t.Color, t.LightEmission, t.Lifetime, t.Enabled = ColorSequence.new(verm, lar), 1, 0.4, false
	t.Parent = root
	return { torso = torso, head = head }, 50
end

function feitio.necromante(P, root)
	local verde, pano = rgb(120, 255, 90), rgb(58, 36, 82)
	local b = humano(P, root, { pele = rgb(205, 205, 180), roupa = pano, calca = pano, limpo = true, olho = verde, braco = 0.55, garras = true })
	P("Saia", b.torso, V(2.5, 2.3, 1.8), V(0, -1.7, 0.1), pano, { mat = MAT.Fabric, forma = "Head" })
	P("Capuz", b.head, V(1.8, 1.8, 1.5), V(0, 1.95, 0.2), pano, { mat = MAT.Fabric, forma = "Sphere" })
	P("CapuzPonta", b.head, V(0.8, 1.2, 0.8), CFrame.new(0, 2.75, 0.6) * CFrame.Angles(rad(40), 0, 0), pano, { mat = MAT.Fabric, forma = "Sphere" })
	P("Estola", b.torso, V(0.7, 2.6, 0.1), V(0, -0.4, -0.95), rgb(150, 120, 50), { mat = MAT.Fabric })
	for _, x in { -1, 1 } do
		P("CranioOmbro", b.torso, V(0.9, 0.85, 0.9), V(x * 1.35, 1.2, 0), OSSO, { forma = "Sphere" })
		for _, dx in { -0.18, 0.18 } do P("OlhoOmbro", b.torso, V(0.2, 0.22, 0.12), V(x * 1.35 + dx, 1.25, -0.42), verde, { mat = MAT.Neon, forma = "Sphere" }) end
	end
	local d = b.BracoD
	P("Cajado", d, V(0.22, 0.22, 5), V(1.4, -1.1, -0.8), rgb(70, 50, 40), { mat = MAT.Wood })
	P("CranioCajado", d, V(0.9, 0.9, 0.9), V(1.4, -1.1, -3.5), OSSO, { forma = "Sphere" })
	P("ChamaCajado", d, V(0.7, 0.7, 0.7), V(1.4, -1.1, -4.1), verde, { mat = MAT.Neon, forma = "Sphere" })
	luz(b.head, verde, 22)
	particulas(b.PernaE, verde, { taxa = 10, cor2 = pano, tam = 1.6, luz = 0.4 })
	return b, 45
end

function feitio.golem(P, root)
	local lava, pedra, clara = rgb(255, 100, 15), rgb(72, 62, 62), rgb(98, 84, 80)
	local torso = P("Torso", root, V(2.5, 2, 1.7), V(0, 0.1, 0), pedra, { mat = MAT.Basalt, pivo = V(0, -1, 0) })
	P("Nucleo", torso, V(1.1, 1.1, 0.5), V(0, 0.2, -0.85), lava, { mat = MAT.Neon, forma = "Sphere" })
	for i, r in { -35, 25, 80, 140 } do
		P("Racha", torso, V(0.16, 1.3, 0.1), CFrame.new(math.cos(i * 1.7) * 0.75, 0.2 + math.sin(i * 1.7) * 0.5, -0.87) * CFrame.Angles(0, 0, rad(r)), lava, { mat = MAT.Neon })
	end
	for _, q in { { -0.8, 1.2, 0.3, 20 }, { 0.85, 1.25, 0.2, -25 }, { 0, 1.1, 0.8, 5 } } do
		P("Pedra", torso, V(1.4, 1.1, 1.3), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(rad(q[4]), rad(30), rad(q[4])), clara, { mat = MAT.Basalt })
	end
	P("Bacia", torso, V(1.9, 0.6, 1.3), V(0, -1.05, 0), clara, { mat = MAT.Basalt })
	local head = P("Head", torso, V(1.2, 1, 1.2), V(0, 1.75, -0.45), pedra, { mat = MAT.Basalt, pivo = V(0, -0.4, 0) })
	for _, x in { -0.3, 0.3 } do
		P("Olho", head, V(0.34, 0.2, 0.12), CFrame.new(x, 1.85, -1.05) * CFrame.Angles(0, 0, rad(x * 60)), rgb(255, 220, 80), { mat = MAT.Neon })
		P("Chifre", head, V(0.3, 1, 0.3), CFrame.new(x * 1.9, 2.4, -0.4) * CFrame.Angles(0, 0, rad(-x * 80)), ESCURO, { mat = MAT.Basalt })
	end
	P("Boca", head, V(0.8, 0.2, 0.1), V(0, 1.42, -1.04), lava, { mat = MAT.Neon })
	P("Mandibula", head, V(1.1, 0.35, 1), V(0, 1.15, -0.55), clara, { mat = MAT.Basalt, pivo = V(0, 0.1, 0.4) })
	for nome, x in { BracoE = -1.85, BracoD = 1.85 } do
		local br = P(nome, torso, V(0.9, 2, 0.9), V(x, 0, 0), pedra, { mat = MAT.Basalt, pivo = V(0, 0.85, 0) })
		P("Cotovelo", br, V(0.95, 0.2, 0.95), V(x, -0.35, 0), lava, { mat = MAT.Neon })
		P("Punho", br, V(1.5, 1.3, 1.5), CFrame.new(x, -1.2, 0) * CFrame.Angles(0, rad(20), 0), clara, { mat = MAT.Basalt })
		P("OmbroPedra", br, V(1.3, 0.9, 1.4), CFrame.new(x, 0.9, 0) * CFrame.Angles(0, 0, rad(x * 12)), clara, { mat = MAT.Basalt })
	end
	for nome, x in { PernaE = -0.65, PernaD = 0.65 } do
		local pe = P(nome, root, V(0.95, 2, 1), V(x, -1.95, 0), pedra, { mat = MAT.Basalt, pivo = V(0, 0.95, 0) })
		P("PeLava", pe, V(1, 0.15, 1.1), V(x, -2.35, 0), lava, { mat = MAT.Neon })
		P("Pe", pe, V(1.2, 0.55, 1.5), V(x, -2.7, -0.15), clara, { mat = MAT.Basalt })
	end
	luz(torso, lava, 26, 3)
	particulas(torso, lava, { taxa = 12, cor2 = rgb(60, 50, 50), tam = 1.4, luz = 0.5 })
	return { torso = torso, head = head }, 20
end

function feitio.tita(P, root)
	local verm = rgb(255, 35, 35)
	local b = humano(P, root, { pele = rgb(95, 105, 100), roupa = rgb(62, 54, 60), calca = rgb(48, 45, 54), larg = 1.35, braco = 1.15, garras = true, costelas = true, olho = verm })
	P("NucleoRubro", b.torso, V(0.8, 0.8, 0.4), V(-0.6, 0.2, -0.55), verm, { mat = MAT.Neon, forma = "Sphere" })
	for _, x in { -1, 1 } do
		P("Chifre", b.head, V(0.45, 1.1, 0.45), CFrame.new(x * 0.8, 2.4, -0.1) * CFrame.Angles(0, 0, rad(-x * 50)), OSSO, { forma = "Sphere" })
		P("ChifrePonta", b.head, V(0.32, 1.1, 0.32), CFrame.new(x * 1.2, 3, -0.15) * CFrame.Angles(0, 0, rad(-x * 5)), OSSO, { forma = "Sphere" })
		P("Placa", b.torso, V(1.6, 0.9, 1.6), CFrame.new(x * 1.6, 1.1, 0) * CFrame.Angles(0, 0, rad(-x * 15)), rgb(80, 80, 88), { mat = MAT.CorrodedMetal })
		for i = 0, 2 do
			P("EspinhoOmbro", b.torso, V(0.28, 0.9, 0.28), CFrame.new(x * (1.2 + i * 0.4), 1.8 - i * 0.12, 0) * CFrame.Angles(0, 0, rad(-x * (5 + i * 14))), OSSO, { forma = "Sphere" })
		end
	end
	for i = 0, 4 do P("EspinhoCosta", b.torso, V(0.3, 0.5, 1.3 - i * 0.12), CFrame.new(0, 0.9 - i * 0.45, 0.9) * CFrame.Angles(rad(25), 0, 0), OSSO, { forma = "Sphere" }) end
	for i, r in { -40, 20, 65 } do P("VeiaRubra", b.torso, V(0.12, 1, 0.08), CFrame.new(-0.6 + i * 0.12, -0.1 - i * 0.12, -0.56) * CFrame.Angles(0, 0, rad(r)), verm, { mat = MAT.Neon }) end
	luz(b.torso, verm, 28, 3)
	particulas(b.torso, verm, { taxa = 10, cor2 = rgb(30, 20, 25), tam = 2, luz = 0.3 })
	return b, 35
end

-- tipo: chave de MonstroConfig. Devolve model, root, head
function M.criar(tipo, cf, escala, nome)
	local model = Instance.new("Model")
	model.Name = nome or "Zumbi"
	local P = montador(model, cf, escala)
	local root = P("HumanoidRootPart", nil, V(2, 2, 1), V(0, 0, 0), Color3.new(), { trans = 1 })
	root.CastShadow = false
	model.PrimaryPart = root
	local b, angulo = feitio[tipo](P, root, model)
	local n = 0
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then n += 1 end
	end
	model:SetAttribute("Pecas", n)
	model:SetAttribute("Tipo", tipo)
	model:SetAttribute("Escala", escala)
	model:SetAttribute("AngBraco", angulo)
	return model, root, b.head
end

return M
