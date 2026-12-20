-- TORRE DA MANSÃO, parte 2: móveis de cada andar (hospital, escola, circo, estufa, laboratório, trono), sótãos,
-- luzes, armários e pontos de itens. Rodar depois de construir_torre.lua; pode repetir.
local mansao = workspace.Mansao
local torre = mansao.Torre8
local V, C, rgb, A = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local M = Enum.Material
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local BOLA, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder
local DE_PE = A(0, 0, math.pi / 2)
local rng = Random.new(867)
for _, d in mansao:GetDescendants() do if d:GetAttribute("Torre2") then d:Destroy() end end
local pai
local function grupo(nome) pai = Instance.new("Model") pai.Name = "Moveis" .. nome pai:SetAttribute("Torre2", true) pai.Parent = torre end
local function part(nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = pai
	return p
end
local function luz(p, cor, alcance, forca)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = cor, alcance, forca or 1
	l.Parent = p
end
local function texto(p, face, s, cor, fonte)
	local g = Instance.new("SurfaceGui") g.Face = face
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled, t.Font, t.TextColor3 = UDim2.fromScale(1, 1), 1, s, true, fonte or Enum.Font.Creepster, cor
	t.Parent = g g.Parent = p
end
local function chao(f) return 1 + 15 * (f - 1) end
local MAD, FERRO = rgb(70, 45, 30), rgb(80, 82, 90)
local function cama(B, cor, mat)
	part("Cama", V(4.5, 1.6, 9), B * C(0, 1.6, 0), mat and MAD or rgb(190, 195, 200), mat or M.Metal)
	part("Lencol", V(4.7, 0.5, 6), B * C(0, 2.6, 1), cor, M.Fabric, SEM)
	part("Travesseiro", V(3.4, 0.6, 1.6), B * C(0, 2.7, -3.4), rgb(225, 220, 210), M.Fabric, SEM)
end
local function mesa(B, w, d, cor, mat)
	part("Mesa", V(w, 0.5, d), B * C(0, 3.2, 0), cor or MAD, mat or M.Wood)
	part("PeMesa", V(w * 0.7, 3, d * 0.4), B * C(0, 1.5, 0), cor or MAD, mat or M.Wood)
end
local function estante(B, cores)
	part("Estante", V(9, 9, 1.8), B * C(0, 4.5, 0), rgb(52, 34, 24), M.Wood)
	for n = 0, 2 do part("Livro", V(8, 1.5, 0.4), B * C(0, 1.8 + n * 2.8, -0.95), cores[n % #cores + 1], M.Fabric, SEM) end
end
local function boneca(x, y, z, e, giro)
	local B = C(x, y, z) * A(0, giro or 0, 0)
	part("Boneca", V(1.2, 1.8, 0.9) * e, B * C(0, 0.9 * e, 0), Color3.fromHSV(rng:NextNumber(), 0.55, 0.75), M.Fabric, SEM)
	part("CabecaBoneca", V(1.3, 1.3, 1.3) * e, B * C(0, 2.3 * e, 0), rgb(240, 215, 200), nil, SEM, BOLA)
	for _, s in { -0.28, 0.28 } do part("OlhoBoneca", V(0.24, 0.24, 0.15) * e, B * C(s * e, 2.4 * e, -0.6 * e), rgb(255, 30, 30), M.Neon, SEM) end
end
local function vela(x, y, z)
	part("VelaChao", V(0.5, 1.4, 0.5), V(x, y + 0.7, z), rgb(235, 225, 200), nil, SEM)
	part("ChamaChao", V(0.35, 0.6, 0.35), V(x, y + 1.7, z), rgb(255, 170, 60), M.Neon, SEM)
end

local F = {}
F[3] = function(y) -- hospital
	for i = 0, 3 do for _, x in { -508, -486 } do if not (x == -486 and i == 2) then
		cama(C(x, y, -482 - i * 11) * A(0, x < -500 and math.pi / 2 or -math.pi / 2, 0), i % 2 == 0 and rgb(170, 60, 60) or rgb(140, 180, 190))
	end end end
	mesa(C(-503, y, -546) * A(0, 0.3, 0), 10, 4.5, rgb(170, 178, 184), M.Metal) -- mesa de cirurgia
	part("Mancha", V(6, 0.1, 3), C(-503, y + 3.5, -546) * A(0, 0.3, 0), rgb(120, 10, 20), nil, SEM)
	luz(part("LampadaCirurgia", V(0.8, 4, 4), C(-503, y + 10, -546) * DE_PE, rgb(220, 255, 240), M.Neon, SEM, CIL), rgb(190, 255, 225), 22, 1)
	for i = 0, 3 do part("Soro", V(0.2, 7, 0.2), V(-511 + i * 5.5, y + 3.5, -562), FERRO, M.Metal, SEM) part("BolsaSoro", V(1, 1.6, 0.4), V(-511 + i * 5.5, y + 6.6, -562), rgb(200, 40, 50), M.Glass, SEM) end
	for i = 0, 2 do part("Cortina", V(0.3, 9, 10), V(-392 - i * 9, y + 5, -482), rgb(130, 165, 160), M.Fabric, SEM) cama(C(-396.5 + i * -9, y, -482), rgb(150, 160, 150)) end
	for i = 0, 2 do -- gavetas do necrotério
		for j = 0, 1 do part("Gaveta", V(1.6, 4.5, 7), V(-386.6, y + 2.6 + j * 5, -561 + i * 8), rgb(150, 156, 165), M.Metal) part("Puxador", V(0.3, 0.4, 2), V(-387.6, y + 2.6 + j * 5, -561 + i * 8), rgb(40, 42, 48), M.Metal, SEM) end
	end
	mesa(C(-404, y, -556), 12, 4, rgb(170, 178, 184), M.Metal)
	part("Lencol", V(9, 1.4, 3), V(-404, y + 4.1, -556), rgb(215, 215, 210), M.Fabric, SEM)
end
F[4] = function(y) -- escola
	for _, sala in { { -497, -482 }, { -403, -482 } } do
		for i = 0, 2 do for j = 0, 2 do
			local x, z = sala[1] - 9 + i * 9, sala[2] - 11 - j * 8
			if math.abs(x - sala[1]) < 5 and j == 2 then continue end
			local B = C(x, y, z) * A(0, rng:NextNumber(-0.4, 0.4), 0)
			mesa(B, 4, 2.4, rgb(120, 85, 50))
			part("Cadeira", V(2, 3.6, 0.4), B * C(0, 2.4, -2.6), rgb(90, 60, 38), M.Wood, SEM)
		end end
		local q = part("Lousa", V(16, 7, 0.4), V(sala[1], y + 7, sala[2] + 4.8), rgb(24, 48, 38), M.Slate, SEM)
		texto(q, Enum.NormalId.Front, sala[1] < -450 and "67 + 67 = FUJA" or "ELE ESTÁ ATRÁS DE VOCÊ", rgb(230, 235, 230))
		mesa(C(sala[1] + 8, y, sala[2] - 1), 7, 3)
	end
	local CORES = { rgb(120, 40, 40), rgb(50, 80, 60), rgb(50, 60, 110) }
	for i = 0, 3 do estante(C(-512.8, y, -527 - i * 10) * A(0, -math.pi / 2, 0), CORES) estante(C(-387.2, y, -527 - i * 10) * A(0, math.pi / 2, 0), CORES) end
	for _, x in { -500, -404 } do estante(C(x, y, -535), CORES) estante(C(x, y, -552), CORES) end
	for i = 0, 5 do for _, x in { -476.6, -423.4 } do part("ArmarioEscola", V(1.8, 9, 3), V(x, y + 4.5, -508 - i * 5), i % 2 == 0 and rgb(50, 80, 110) or rgb(60, 95, 125), M.Metal) end end
end
F[5] = function(y) -- circo
	for k, cx in { -503, -397 } do -- tendas listradas
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			if math.abs(math.sin(a) + 1) < 0.3 then continue end
			part("Lona", V(4, 9, 0.4), C(cx + math.cos(a) * 7.5, y + 4.5, -553 + math.sin(a) * 7.5) * A(0, -a + math.pi / 2, 0), i % 2 == 0 and rgb(200, 30, 40) or rgb(235, 225, 205), M.Fabric)
		end
		luz(part("LuzTenda", V(1, 1, 1), V(cx, y + 11, -553), k == 1 and rgb(255, 60, 200) or rgb(60, 220, 255), M.Neon, SEM, BOLA), k == 1 and rgb(255, 60, 200) or rgb(60, 220, 255), 22, 1.2)
	end
	local cara = V(-503, y + 6, -480) -- cabeça gigante de palhaço
	part("Palhaco", V(9, 9, 5), cara, rgb(240, 235, 230), nil, nil)
	for _, s in { -1, 1 } do
		part("Olho", V(2.2, 2.6, 0.4), cara + V(s * 2, 1.6, -2.6), rgb(15, 10, 15), nil, SEM)
		part("Pupila", V(0.8, 0.8, 0.3), cara + V(s * 2, 1.6, -2.9), rgb(255, 30, 30), M.Neon, SEM, BOLA)
		part("Cabelo", V(4.5, 4.5, 4.5), cara + V(s * 5, 3, 0), rgb(230, 70, 20), M.Fabric, SEM, BOLA)
	end
	part("Nariz", V(2, 2, 2), cara + V(0, 0, -3), rgb(230, 20, 30), nil, SEM, BOLA)
	part("Boca", V(6.5, 2.2, 0.4), cara + V(0, -2.6, -2.6), rgb(90, 0, 15), nil, SEM)
	for i = -3, 3 do part("Dente", V(0.7, 1, 0.3), cara + V(i * 0.9, -2.1, -2.9), rgb(240, 235, 200), nil, SEM) end
	for i = 1, 22 do local r = rng:NextNumber(1.2, 2.8) part("Bola", V(r, r, r), V(rng:NextNumber(-417, -390), y + r / 2, rng:NextNumber(-516, -481)), Color3.fromHSV(rng:NextNumber(), 0.7, 0.8), nil, SEM, BOLA) end
	for _, dx in { -8, 8 } do -- cavalos do carrossel
		local B = C(-403 + dx, y, -488)
		part("Mastro", V(0.4, 14, 0.4), B * C(0, 7, 0), rgb(220, 180, 60), M.Metal, SEM)
		part("Cavalo", V(1.8, 2.2, 5), B * C(0, 5, 0), rgb(220, 215, 225)) part("CabecaCavalo", V(1.2, 3, 1.4), B * C(0, 7, -2.6) * A(0.4, 0, 0), rgb(220, 215, 225), nil, SEM)
		part("Sela", V(2, 0.6, 2), B * C(0, 6.2, 0), rgb(200, 30, 60), nil, SEM)
	end
	for i = 0, 8 do part("Bandeirola", V(1.6, 1.6, 0.1), C(-474 + i * 6, y + 12.6, -486) * A(0, 0, math.pi / 4), Color3.fromHSV(i / 9, 0.8, 0.9), M.Fabric, SEM) end
end
F[6] = function(y) -- estufa
	for _, x in { -508, -487, -413, -392 } do for _, z in { -487, -509, -531, -555 } do
		if rng:NextNumber() < 0.15 then continue end
		part("Canteiro", V(7, 1.6, 7), V(x, y + 0.8, z), rgb(80, 52, 34), M.WoodPlanks)
		part("Terra", V(6.4, 0.3, 6.4), V(x, y + 1.6, z), rgb(48, 34, 24), M.Ground, SEM)
		if rng:NextNumber() < 0.45 then -- planta carnívora
			part("Caule", V(6, 0.8, 0.8), C(x, y + 4.5, z) * DE_PE, rgb(50, 110, 40), M.Grass, SEM, CIL)
			part("FlorCarnivora", V(4, 4, 4), V(x, y + 8, z), rgb(150, 20, 60), nil, SEM, BOLA)
			part("BocaFlor", V(4.2, 1, 4.2), V(x, y + 8, z), rgb(30, 0, 10), nil, SEM)
			for k = 0, 5 do local a = k / 6 * 6.28 part("DenteFlor", V(0.35, 1.1, 0.35), V(x + math.cos(a) * 2, y + 8, z + math.sin(a) * 2), rgb(240, 235, 200), nil, SEM) end
		else
			for k = 0, 3 do part("Folhagem", V(rng:NextNumber(2, 3.6), rng:NextNumber(2.5, 5), 0.3), C(x, y + 3.4, z) * A(0.25, k * 0.8, rng:NextNumber(-0.2, 0.2)), Color3.fromHSV(0.3, 0.6, rng:NextNumber(0.3, 0.5)), M.Grass, SEM) end
		end
	end end
	for i = 1, 14 do part("Cipo", V(0.3, rng:NextNumber(4, 9), 0.3), V(rng:NextNumber(-512, -388), y + 11, rng:NextNumber(-508, -480)), rgb(45, 90, 40), M.Grass, SEM) end
	for _, x in { -497, -403 } do luz(part("Cogumelo", V(2, 1.2, 2), V(x + 9, y + 0.8, -500), rgb(90, 255, 150), M.Neon, SEM, BOLA), rgb(90, 255, 150), 24, 1) end
end
F[7] = function(y) -- laboratório
	for i, p in { { -510, -484 }, { -501, -484 }, { -492, -484 }, { -410, -484 }, { -401, -484 }, { -392, -484 } } do -- tubos com criaturas
		local x, z = p[1], p[2]
		part("BaseTubo", V(1.4, 6, 6), C(x, y + 0.7, z) * DE_PE, FERRO, M.Metal, nil, CIL) part("TampaTubo", V(1, 6, 6), C(x, y + 11, z) * DE_PE, FERRO, M.Metal, SEM, CIL)
		part("Tubo", V(9.4, 5, 5), C(x, y + 6, z) * DE_PE, rgb(90, 255, 130), M.Glass, { Transparency = 0.55, CastShadow = false }, CIL)
		local cor = Color3.fromHSV(0.25 + i * 0.08, 0.5, 0.5)
		part("Cobaia", V(2.2, 3, 2), V(x, y + 5, z), cor, nil, SEM, BOLA) part("CabecaCobaia", V(2, 2, 2), V(x, y + 7.4, z), cor, nil, SEM, BOLA)
		for _, s in { -0.45, 0.45 } do part("OlhoCobaia", V(0.4, 0.5, 0.3), V(x + s, y + 7.5, z - 0.9), rgb(255, 40, 40), M.Neon, SEM) end
		if i % 3 == 2 then luz(part("LuzTubo", V(3, 0.2, 3), V(x, y + 1.6, z), rgb(120, 255, 150), M.Neon, SEM), rgb(90, 255, 130), 26, 1.2) end
	end
	for _, q in { { -505, -531 }, { -505, -556 }, { -403, -531 }, { -395, -556 } } do
		mesa(C(q[1], y, q[2]), 12, 4, rgb(150, 156, 165), M.Metal)
		for i = 0, 3 do part("Frasco", V(0.9, 1.5, 0.9), V(q[1] - 4 + i * 2.6, y + 4.2, q[2]), Color3.fromHSV(rng:NextNumber(), 0.8, 1), M.Neon, SEM) end
	end
	for _, x in { -510, -390 } do -- bobinas
		part("Bobina", V(9, 1.6, 1.6), C(x, y + 4.5, -543) * DE_PE, rgb(170, 100, 50), M.Metal, nil, CIL)
		luz(part("Raio", V(3.4, 3.4, 3.4), V(x, y + 10, -543), rgb(120, 190, 255), M.Neon, SEM, BOLA), rgb(120, 190, 255), 22, 1.3)
	end
	local tela = part("Monitor", V(14, 7, 0.5), V(-497, y + 7, -519.1), rgb(8, 22, 12), M.Glass, SEM)
	texto(tela, Enum.NormalId.Front, "COBAIA 67: FUGIU", rgb(70, 255, 110), Enum.Font.Code)
end
F[8] = function(y) -- sala do trono
	part("Estrado", V(16, 1, 12), V(-403, y + 0.5, -553), rgb(60, 45, 58), M.Marble)
	part("Trono", V(6, 2, 5), V(-403, y + 2.5, -556), rgb(120, 15, 30), M.Fabric) part("EncostoTrono", V(7, 13, 1.2), V(-403, y + 7, -559), rgb(190, 150, 60), M.Metal)
	for _, s in { -1, 1 } do part("BracoTrono", V(1, 2, 5), V(-403 + s * 3.4, y + 4.2, -556), rgb(190, 150, 60), M.Metal) part("PontaTronco", V(1.4, 1.4, 1.4), V(-403 + s * 3, y + 14, -559), rgb(255, 40, 40), M.Neon, SEM, BOLA) end
	part("Tapete", V(6, 0.12, 24), V(-403, y + 0.07, -534), rgb(110, 10, 24), M.Fabric, SEM)
	for _, x in { -508, -486, -414, -392 } do -- estátuas
		for _, z in { -488, -510 } do
			part("Pedestal", V(4, 2, 4), V(x, y + 1, z), rgb(95, 92, 102), M.Marble) part("Estatua", V(2.4, 5, 1.6), V(x, y + 4.5, z), rgb(120, 118, 126), M.Slate)
			part("CabecaEstatua", V(1.8, 1.8, 1.8), V(x, y + 7.9, z), rgb(120, 118, 126), M.Slate, SEM, BOLA)
			for _, s in { -0.35, 0.35 } do part("OlhoEstatua", V(0.35, 0.25, 0.2), V(x + s, y + 8, z - 0.85), rgb(255, 30, 30), M.Neon, SEM) end
		end
	end
	for i = 0, 3 do local x = -510 + i * 7.5 part("Caixao", V(4, 2.2, 9), V(x, y + 1.1, -556), rgb(45, 26, 20), M.Wood) part("Cruz", V(0.5, 0.2, 5), V(x, y + 2.3, -556), rgb(190, 150, 60), M.Metal, SEM) part("Cruz", V(2, 0.2, 0.5), V(x, y + 2.3, -557), rgb(190, 150, 60), M.Metal, SEM) end
	for _, p in { { -411, -547 }, { -395, -547 }, { -497, -500 }, { -497, -486 }, { -403, -500 }, { -403, -486 }, { -511, -548 }, { -485, -548 } } do vela(p[1], y, p[2]) end
	luz(part("Orbe", V(1.6, 1.6, 1.6), V(-403, y + 11, -548), rgb(255, 50, 50), M.Neon, SEM, BOLA), rgb(255, 50, 50), 28, 1.3)
end

local FolhaLuz = { [3] = rgb(190, 255, 225), [4] = rgb(255, 180, 90), [5] = rgb(255, 120, 200), [6] = rgb(130, 255, 150), [7] = rgb(130, 200, 255), [8] = rgb(255, 80, 60) }
local NOMES = { [3] = "3º HOSPITAL", [4] = "4º ESCOLA", [5] = "5º CIRCO", [6] = "6º ESTUFA", [7] = "7º LABORATÓRIO", [8] = "8º SALA DO TRONO" }
local function placaAndar(n, y)
	local p = part("PlacaAndar", V(12, 2.2, 0.3), V(-450, y + 12.3, -564.2), rgb(20, 16, 22), M.Wood, SEM)
	texto(p, Enum.NormalId.Back, n, rgb(255, 220, 120), Enum.Font.GothamBlack)
end
for f = 3, 8 do
	grupo(f)
	local y = chao(f)
	F[f](y)
	placaAndar(NOMES[f], y)
	for _, q in { { -450, -493 }, { -466, -552 }, { -497, -512 }, { -403, -528 } } do -- lâmpadas fracas
		luz(part("LampadaTeto", V(2.4, 0.4, 2.4), V(q[1], y + 13.7, q[2]), FolhaLuz[f], M.Neon, SEM), FolhaLuz[f], 36, 1.4)
	end
	task.wait()
end

-- ===== sótãos =====
grupo("Sotaos")
local Y = chao(9)
for i = 0, 13 do boneca(-508 + (i % 5) * 5.2, Y, -534 - (i // 5) * 9, rng:NextNumber(0.9, 1.5), math.pi + rng:NextNumber(-0.5, 0.5)) end -- das bonecas
boneca(-497, Y, -559, 4, math.pi)
for i = 0, 4 do part("CaixaBoneca", V(3, 2.6, 3), C(-484, Y + 1.3, -486 - i * 8) * A(0, i, 0), Color3.fromHSV(i / 6, 0.4, 0.5), M.Wood) end
luz(part("LuzSotao", V(1, 1, 1), V(-497, Y + 12, -535), rgb(255, 150, 210), M.Neon, SEM, BOLA), rgb(255, 150, 210), 34, 1)
for i = 1, 16 do local r = rng:NextNumber(5, 12) part("Teia", V(r, 0.08, 0.08), C(-403 + rng:NextNumber(-9, 9), Y + rng:NextNumber(4, 11), rng:NextNumber(-560, -490)) * A(rng:NextNumber(0, 3), rng:NextNumber(0, 3), rng:NextNumber(0, 3)), rgb(225, 225, 235), M.Neon, SEM) end -- das aranhas
for i = 1, 11 do local r = rng:NextNumber(1.5, 3) part("OvoAranha", V(r, r * 1.2, r), V(-403 + rng:NextNumber(-13, 13), Y + r / 2, rng:NextNumber(-558, -505)), rgb(225, 220, 205), M.Fabric, SEM, BOLA) end
do -- aranha gigante pendurada
	local c = V(-403, Y + 9, -550)
	part("Aranha", V(6, 5, 7), c, rgb(28, 20, 30), M.Fabric, SEM, BOLA) part("CabecaAranha", V(3.6, 3.2, 3.6), c + V(0, -0.5, 4.4), rgb(38, 26, 40), M.Fabric, SEM, BOLA)
	for _, s in { -1, 1 } do for k = 0, 1 do part("OlhoAranha", V(0.6, 0.6, 0.4), c + V(s * (0.5 + k * 0.7), 0.1 + k * 0.4, 6), rgb(255, 30, 50), M.Neon, SEM, BOLA) end
		for k = -1.5, 1.5 do part("PataAranha", V(7, 0.5, 0.5), C(c + V(s * 5, 1.2, k * 2)) * A(0, -s * k * 0.3, -s * 0.5), rgb(22, 16, 24), M.Fabric, SEM) part("PataAranha", V(6, 0.4, 0.4), C(c + V(s * 9, -1.8, k * 2.8)) * A(0, 0, s * 1.2), rgb(22, 16, 24), M.Fabric, SEM) end
	end
end
luz(part("LuzSotao", V(1, 1, 1), V(-403, Y + 12, -520), rgb(170, 130, 255), M.Neon, SEM, BOLA), rgb(170, 130, 255), 34, 1)
for i = 0, 23 do local a = i / 24 * 6.283 part("Circulo", V(3.2, 0.12, 0.5), C(-450 + math.cos(a) * 11, Y + 0.08, -512 + math.sin(a) * 11) * A(0, -a + math.pi / 2, 0), rgb(255, 30, 40), M.Neon, SEM) end -- do ritual
for i = 0, 4 do
	local a = i / 5 * 6.283
	local p = V(-450 + math.cos(a) * 11, Y, -512 + math.sin(a) * 11)
	vela(p.X, Y, p.Z)
end
part("Altar", V(5, 3.4, 3), V(-450, Y + 1.7, -512), rgb(70, 66, 76), M.Marble)
for i = 0, 3 do part("Bau", V(4, 2.6, 2.8), V(-438 + i * 4.4, Y + 1.3, -480), rgb(95, 62, 34), M.WoodPlanks) end
luz(part("LuzSotao", V(1, 1, 1), V(-450, Y + 16, -512), rgb(255, 60, 50), M.Neon, SEM, BOLA), rgb(255, 60, 50), 40, 1.3)

-- ===== pontos e armários =====
local function ponto(pasta, x, y, z)
	local o = Instance.new("Part")
	o.Name, o.Size, o.Position, o.Anchored, o.Transparency = "Ponto", V(1, 1, 1), V(x, y, z), true, 1
	o.CanCollide, o.CanQuery, o.CanTouch = false, false, false
	o:SetAttribute("Torre2", true)
	o.Parent = pasta
end
local itens = mansao.PontosItens
local function pool(n) local f = itens:FindFirstChild(n) if not f then f = Instance.new("Folder") f.Name = n f.Parent = itens end return f end
local LIVRES = { { -481.5, -481 }, { -512, -521.8 }, { -481, -528 }, { -481, -562 }, { -418, -481 }, { -388, -521.8 }, { -419, -528 }, { -419, -562 }, { -470, -481 }, { -430, -481 }, { -432, -560 } }
local moldes = {}
for _, a in mansao.Armarios:GetChildren() do if not a:GetAttribute("Torre2") then moldes[a.Position.X < -450] = a end end
for f = 3, 8 do
	local y = chao(f)
	for i, p in LIVRES do
		ponto(mansao.PontosFicha, p[1], y + 1.5, p[2])
		if i % 4 == f % 4 then ponto(itens.Caixa, p[1], y + 1.5, p[2]) end
		if f <= 4 and i % 3 == 0 then ponto(itens.Casa, p[1], y + 1.5, p[2]) end
		if f <= 4 and i % 3 == 1 then ponto(pool("Meio"), p[1], y + 1.5, p[2]) end
		if f >= 5 and i % 3 == 1 then ponto(pool("Alto"), p[1], y + 1.5, p[2]) end
		if i % 5 == f % 5 then ponto(pool("Kit"), p[1], y + 1.5, p[2]) end
	end
	for _, lado in { true, false } do
		local a = moldes[lado]:Clone()
		a:SetAttribute("Torre2", true)
		a.Position = V(lado and -513 or -387, moldes[lado].Position.Y % 15 + chao(f) - 1, -516)
		a.Parent = mansao.Armarios
	end
end
for _, p in { { -485, -540 }, { -510, -500 }, { -497, -505 } } do ponto(pool("Bonecas"), p[1], Y + 1.5, p[2]) end
for _, p in { { -412, -490 }, { -394, -535 }, { -403, -505 } } do ponto(pool("Bonecas"), p[1], Y + 1.5, p[2]) end
ponto(pool("Ritual"), -450, Y + 4.6, -512)
for _, p in { { -490, -495 }, { -394, -500 }, { -436, -535 } } do ponto(mansao.PontosFicha, p[1], Y + 1.5, p[2]) end
