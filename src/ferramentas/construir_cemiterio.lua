-- FERRAMENTA (rodar uma vez na Command Bar, em edição): transforma a Arena num cemitério.
-- Pode rodar de novo: apaga e refaz workspace.Arena.Cemiterio.
local arena = workspace.Arena
local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local rad = math.rad
local rnd = Random.new(67)
local O = C(-400, 2, 0) -- centro da arena, na altura da grama

for _, n in { "Cemiterio" } do
	if arena:FindFirstChild(n) then arena[n]:Destroy() end
end
for _, d in workspace.Decoracao.ArenaDeco:GetChildren() do
	if d.Name == "Lapide" then d:Destroy() end
end
for _, s in arena.SpawnsZumbi:GetChildren() do
	if s:GetAttribute("Cova") then s:Destroy() else s.Transparency = 1 end
end
if workspace:FindFirstChild("_Amostra") then workspace._Amostra:Destroy() end

local raiz = Instance.new("Folder")
raiz.Name = "Cemiterio"
local function pasta(nome)
	local f = Instance.new("Folder")
	f.Name = nome
	f.Parent = raiz
	return f
end
local muros, criptas, tumulos, covas, enfeites = pasta("Muros"), pasta("Criptas"), pasta("Tumulos"), pasta("Covas"), pasta("Enfeites")

-- op: classe, forma (Shape), malha (SpecialMesh), trans, col (bate em jogador), sombra=false
local function P(pai, nome, tam, cf, cor, mat, op)
	op = op or {}
	local p = Instance.new(op.classe or "Part")
	p.Name, p.Size, p.Color, p.Material = nome, tam, cor, mat or M.Slate
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, op.col == true, false, op.col == true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Transparency, p.CastShadow = op.trans or 0, op.sombra ~= false
	if op.forma then p.Shape = Enum.PartType[op.forma] end
	if op.malha then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType[op.malha]
		m.Parent = p
	end
	p.CFrame = O * cf
	p.Parent = pai
	return p
end
local function luz(p, cor, alcance, brilho)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = cor, alcance, brilho
	l.Parent = p
end

local PEDRA, CLARA, FERRO, TERRA, VERDE, OSSO = rgb(84, 86, 98), rgb(118, 120, 130), rgb(24, 24, 30), rgb(66, 50, 38), rgb(90, 255, 140), rgb(226, 218, 190)

---------------------------------------------------------------- chão: terra, lama e folhas, com caminhos de pedra em cruz
do
	local T = workspace.Terrain
	local reg = Region3.new(V(-480, -4, -80), V(-320, 8, 80))
	local mat, oc = T:ReadVoxels(reg, 4)
	for x = 1, mat.Size.X do
		for z = 1, mat.Size.Z do
			local px, pz = -80 + x * 4 - 2, -80 + z * 4 - 2
			local n = math.noise(px / 17, pz / 17, 6.7)
			local novo = n > 0.18 and M.Mud or (n < -0.12 and M.LeafyGrass or M.Ground)
			local torto = math.noise(px / 9, pz / 9, 42) * 3
			if math.abs(px + torto) < 5 or math.abs(pz + torto) < 5 or px * px + pz * pz < 15 ^ 2 then novo = M.Cobblestone end
			for y = 1, mat.Size.Y do
				if oc[x][y][z] > 0 and mat[x][y][z] ~= M.Air and mat[x][y][z] ~= M.Water then mat[x][y][z] = novo end
			end
		end
	end
	T:WriteVoxels(reg, 4, mat, oc)
end

---------------------------------------------------------------- muros de pedra com grade de ferro
for _, m in arena:GetChildren() do
	if m.Name == "Muro" then m.Material, m.Color = M.Cobblestone, rgb(70, 72, 84) end
end
for lado = 0, 3 do
	local f = A(0, lado * math.pi / 2, 0)
	P(muros, "Capa", V(166, 0.8, 3), f * C(0, 12.3, -81), PEDRA, M.Slate)
	for _, y in { 13.6, 16 } do P(muros, "Trilho", V(162, 0.25, 0.25), f * C(0, y, -81), FERRO, M.Metal, { sombra = false }) end
	for x = -77.5, 77.5, 5 do
		P(muros, "Lanca", V(0.3, 4.4, 0.3), f * C(x, 14.8, -81), FERRO, M.Metal, { sombra = false })
	end
	for x = -80, 80, 32 do
		P(muros, "Coluna", V(3.4, 16.5, 3.4), f * C(x, 6.2, -80.6), PEDRA, M.Slate)
		P(muros, "Topo", V(4.2, 0.9, 4.2), f * C(x, 14.9, -80.6), CLARA, M.Slate)
		P(muros, "Ponta", V(2, 2, 2), f * C(x, 16.1, -80.6) * A(0, rad(45), rad(45)), PEDRA, M.Slate)
	end
end

---------------------------------------------------------------- criptas (vestem os 4 pilares, que continuam sendo a colisão)
for _, p in arena:GetChildren() do
	if p.Name == "Pilar" then p.Material, p.Color = M.Slate, rgb(88, 90, 102) end
end
for _, x in { -30, 30 } do
	for _, z in { -30, 30 } do
		local f = C(x, 0, z) * A(0, z > 0 and 0 or math.pi, 0) -- porta virada para o meio
		P(criptas, "Base", V(7.6, 0.8, 7.6), f * C(0, 0.4, 0), CLARA)
		P(criptas, "Cornija", V(7.6, 0.8, 7.6), f * C(0, 8.9, 0), CLARA)
		P(criptas, "Telhado", V(7.8, 3.4, 4), f * C(-2, 11, 0) * A(0, math.pi / 2, 0), rgb(52, 50, 66), M.Slate, { classe = "WedgePart" })
		P(criptas, "Telhado", V(7.8, 3.4, 4), f * C(2, 11, 0) * A(0, -math.pi / 2, 0), rgb(52, 50, 66), M.Slate, { classe = "WedgePart" })
		P(criptas, "CruzA", V(0.5, 3, 0.5), f * C(0, 13.8, -3.4), CLARA)
		P(criptas, "CruzB", V(1.8, 0.5, 0.5), f * C(0, 14.2, -3.4), CLARA)
		local fundo = P(criptas, "Porta", V(2.8, 5.6, 0.2), f * C(0, 3.6, -3.05), rgb(30, 120, 70), M.Neon, { trans = 0.15, sombra = false })
		luz(fundo, VERDE, 20, 1.6)
		P(criptas, "Arco", V(0.2, 2.8, 2.8), f * C(0, 6.4, -3.04) * A(0, math.pi / 2, 0), rgb(30, 120, 70), M.Neon, { forma = "Cylinder", trans = 0.15, sombra = false })
		for _, dx in { -0.9, -0.3, 0.3, 0.9 } do
			P(criptas, "Grade", V(0.2, 6.6, 0.2), f * C(dx, 4.1, -3.3), FERRO, M.Metal, { sombra = false })
		end
		P(criptas, "Grade", V(2.6, 0.2, 0.2), f * C(0, 3.6, -3.35), FERRO, M.Metal, { sombra = false })
		for _, dx in { -2.6, 2.6 } do
			P(criptas, "Pilastra", V(7.8, 0.9, 0.9), f * C(dx, 4.7, -3.4) * A(0, 0, math.pi / 2), CLARA, M.Slate, { forma = "Cylinder" })
			P(criptas, "Vela", V(0.7, 0.4, 0.4), f * C(dx, 1.1, -4.2) * A(0, 0, math.pi / 2), rgb(235, 225, 200), M.SmoothPlastic, { forma = "Cylinder", sombra = false })
			P(criptas, "Chaminha", V(0.2, 0.4, 0.2), f * C(dx, 1.65, -4.2), rgb(255, 180, 70), M.Neon, { malha = "Sphere", sombra = false })
		end
		P(criptas, "Cranio", V(1.2, 1.2, 1), f * C(0, 10.4, -3.7), OSSO, M.SmoothPlastic, { malha = "Sphere" })
		for _, dx in { -0.25, 0.25 } do P(criptas, "Olho", V(0.3, 0.35, 0.2), f * C(dx, 10.45, -4.15), VERDE, M.Neon, { malha = "Sphere", sombra = false }) end
	end
end

---------------------------------------------------------------- covas abertas: é delas que os monstros saem
local ocupado = { V(0, 0, 70) }
local function livre(p, dist)
	for _, q in ocupado do
		if (q - p).Magnitude < dist then return false end
	end
	return true
end
local function cova(x, z, giro)
	local f = C(x, 0, z) * A(0, giro, 0)
	table.insert(ocupado, V(x, 0, z))
	local fundo = P(covas, "Buraco", V(3.6, 0.1, 7), f * C(0, 0.1, 0), rgb(12, 10, 12), M.Ground, { sombra = false })
	luz(fundo, VERDE, 11, 1.4)
	P(covas, "Brilho", V(2.2, 0.08, 5.4), f * C(0, 0.14, 0), rgb(35, 120, 70), M.Neon, { trans = 0.45, sombra = false })
	for _, q in { { -2.5, 0, 2.2, 8 }, { 2.5, 0, 2.2, 8 }, { 0, 4.1, 5.5, 2 }, { 0, -4.1, 5.5, 2 } } do
		P(covas, "Monte", V(q[3], 1.5, q[4]), f * C(q[1], 0.15, q[2]) * A(0, rad(rnd:NextInteger(-8, 8)), 0), TERRA:Lerp(rgb(90, 70, 50), rnd:NextNumber()), M.Ground, { malha = "Sphere", sombra = false })
	end
	P(covas, "Tampa", V(2.6, 0.35, 6.4), f * C(4, 0.9, 0.5) * A(0, rad(rnd:NextInteger(-14, 14)), rad(22)), rgb(84, 56, 36), M.WoodPlanks)
	P(covas, "TampaCruz", V(0.35, 0.1, 3), f * C(3.95, 1.12, 0.5) * A(0, 0, rad(22)), rgb(170, 140, 70), M.Metal, { sombra = false })
end
for _, s in arena.SpawnsZumbi:GetChildren() do
	cova(s.Position.X + 400, s.Position.Z, rad(45))
end
for i, q in { { -24, -62 }, { 24, -62 }, { -24, 62 }, { 24, 62 }, { -62, -24 }, { -62, 24 }, { 62, -24 }, { 62, 24 } } do
	local s = Instance.new("Part")
	s.Name, s.Size, s.Transparency = "Cova" .. i, V(8, 0.2, 8), 1
	s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery = true, false, false, false
	s.Position = V(-400 + q[1], 1.1, q[2])
	s:SetAttribute("Cova", true)
	s.Parent = arena.SpawnsZumbi
	cova(q[1], q[2], math.abs(q[1]) > 50 and math.pi / 2 or 0)
end

---------------------------------------------------------------- árvores secas
local function galho(base, comp, grosso, nivel)
	P(enfeites, "Galho", V(grosso, comp, grosso), base * C(0, comp / 2, 0), rgb(44, 36, 38), M.Wood, { sombra = nivel < 2 })
	if nivel >= 3 then return end
	local fim = base * C(0, comp * 0.95, 0)
	local giro = rnd:NextNumber(0, 6)
	for i = 0, 1 do
		galho(fim * A(0, giro + i * math.pi + rnd:NextNumber(-0.5, 0.5), 0) * A(rad(rnd:NextInteger(28, 52)), 0, 0), comp * rnd:NextNumber(0.62, 0.8), grosso * 0.62, nivel + 1)
	end
end
for _, q in { { -72, -50 }, { -72, 6 }, { 72, -8 }, { 72, 50 }, { -46, -72 }, { 48, -72 }, { -50, 72 }, { 46, 72 } } do
	table.insert(ocupado, V(q[1], 0, q[2]))
	local base = C(q[1], -0.3, q[2]) * A(rad(rnd:NextInteger(-7, 7)), rnd:NextNumber(0, 6), rad(rnd:NextInteger(-7, 7)))
	P(tumulos, "Tronco", V(1.7, 5, 1.7), base * C(0, 2.5, 0), rgb(44, 36, 38), M.Wood, { col = true })
	P(enfeites, "Raiz", V(3.6, 1.3, 3.6), base * C(0, 0.4, 0), rgb(44, 36, 38), M.Wood, { malha = "Sphere" })
	for i = 0, 2 do galho(base * C(0, 4.6, 0) * A(0, i * 2.1, 0) * A(rad(rnd:NextInteger(16, 36)), 0, 0), rnd:NextNumber(4, 5.5), 0.95, 1) end
end

---------------------------------------------------------------- lápides em fileiras, deixando o meio livre para lutar
local EPITAFIOS = { "AQUI JAZ\nquem não pulou\no anel", "ZÉ DO MACHADO\nesqueceu de\ncomprar o kit", "FOI SÓ\nUM CUSPE...", "TIA NAIR\nvolto já", "AQUI JAZ\no último\nrecruta",
	"ERA SÓ\nMAIS UMA\nONDA", "PEDRO\n1990 - onda 4", "NÃO PERTURBE", "ELE DISSE:\n\"eu solo\"", "VAGA\nRESERVADA\npara você" }
local nEpitafio = 0
local function lapide(x, z, giro)
	local f = C(x, 0, z) * A(0, giro + rad(rnd:NextInteger(-9, 9)), 0)
	local pe = f * A(rad(rnd:NextInteger(-7, 4)), 0, rad(rnd:NextInteger(-6, 6)))
	local cor = PEDRA:Lerp(CLARA, rnd:NextNumber())
	local tipo = rnd:NextInteger(1, 10)
	local col = { col = true }
	if tipo <= 5 then
		local l = P(tumulos, "Lapide", V(2.8, 2.9, 0.7), pe * C(0, 1.2, 0), cor, M.Slate, col)
		P(tumulos, "Curva", V(0.7, 2.8, 2.8), pe * C(0, 2.65, 0) * A(0, math.pi / 2, 0), cor, M.Slate, { forma = "Cylinder", col = true })
		P(tumulos, "Pe", V(3.4, 0.6, 1.3), f * C(0, 0.2, 0), cor)
		if rnd:NextNumber() < 0.6 then
			nEpitafio = nEpitafio % #EPITAFIOS + 1
			local sg = Instance.new("SurfaceGui")
			sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 70
			local t = Instance.new("TextLabel")
			t.Size, t.Position, t.BackgroundTransparency = UDim2.fromScale(0.9, 0.75), UDim2.fromScale(0.05, 0), 1
			t.Text, t.TextColor3, t.Font, t.TextScaled = EPITAFIOS[nEpitafio], rgb(24, 24, 30), Enum.Font.Antique, true
			t.Parent = sg
			sg.Parent = l
		end
	elseif tipo <= 8 then
		P(tumulos, "Pe", V(2.2, 0.8, 1.5), f * C(0, 0.3, 0), cor, M.Slate, col)
		P(tumulos, "CruzA", V(0.65, 4, 0.55), pe * C(0, 2.3, 0), cor, M.Slate, col)
		P(tumulos, "CruzB", V(2.4, 0.65, 0.55), pe * C(0, 3.1, 0), cor, M.Slate, col)
	elseif tipo == 9 then
		P(tumulos, "Pe", V(2.4, 1, 2.4), f * C(0, 0.4, 0), cor, M.Slate, col)
		P(tumulos, "Obelisco", V(1.4, 4, 1.4), f * C(0, 2.8, 0), cor, M.Slate, col)
		P(tumulos, "Ponta", V(1, 1, 1), f * C(0, 4.8, 0) * A(0, rad(45), rad(45)), cor)
	else
		P(tumulos, "Quebrada", V(2.8, 1.5, 0.7), pe * C(0, 0.6, 0) * A(0, 0, rad(7)), cor, M.Slate, col)
		P(tumulos, "Caco", V(2.3, 0.6, 1.5), f * C(0.6, 0.25, -1.7) * A(rad(8), rad(30), 0), cor)
	end
	P(enfeites, "Terra", V(3, 1, 5), f * C(0, 0.05, -3), TERRA:Lerp(rgb(90, 70, 50), rnd:NextNumber()), M.Ground, { malha = "Sphere", sombra = false })
	local sorte = rnd:NextNumber()
	if sorte < 0.22 then
		for _, dx in { -0.5, 0, 0.5 } do
			local h = rnd:NextNumber(0.4, 1)
			P(enfeites, "Vela", V(h, 0.3, 0.3), f * C(dx, 0.3 + h / 2, -1.2) * A(0, 0, math.pi / 2), rgb(235, 225, 200), M.SmoothPlastic, { forma = "Cylinder", sombra = false })
			P(enfeites, "Chaminha", V(0.16, 0.34, 0.16), f * C(dx, 0.5 + h, -1.2), rgb(255, 180, 70), M.Neon, { malha = "Sphere", sombra = false })
		end
	elseif sorte < 0.42 then
		local q = f * C(1.9, 0.4, -2) * A(0, rnd:NextNumber(0, 6), 0)
		P(enfeites, "Cranio", V(0.95, 0.95, 1), q, OSSO, M.SmoothPlastic, { malha = "Sphere", sombra = false })
		P(enfeites, "Queixo", V(0.5, 0.3, 0.5), q * C(0, -0.4, -0.2), OSSO, M.SmoothPlastic, { sombra = false })
		for _, dx in { -0.2, 0.2 } do P(enfeites, "Orbita", V(0.26, 0.28, 0.2), q * C(dx, 0.05, -0.42), FERRO, M.SmoothPlastic, { malha = "Sphere", sombra = false }) end
		P(enfeites, "Osso", V(0.2, 0.2, 1.6), q * C(0.9, -0.3, 0.2) * A(0, rad(50), 0), OSSO, M.SmoothPlastic, { sombra = false })
	end
end
local nLap = 0
for _, linha in { 54, 67 } do
	for _, lado in { -1, 1 } do
		for k = -72, 72, 9 do
			for _, deitado in { false, true } do
				-- fileiras ao norte/sul (z fixo) e a leste/oeste (x fixo), viradas para o meio
				if deitado and math.abs(k) > 46 then continue end
				local x, z = deitado and lado * linha or k, deitado and k or lado * linha
				local p = V(x, 0, z)
				if math.abs(k) > 9 and livre(p, 7.5) and rnd:NextNumber() < 0.85 then
					lapide(x, z, deitado and (x > 0 and math.pi / 2 or -math.pi / 2) or (z > 0 and 0 or math.pi))
					nLap += 1
				end
			end
		end
	end
end

---------------------------------------------------------------- lampiões nos caminhos
for _, q in { { -10, -44 }, { 10, -44 }, { -10, 44 }, { 10, 44 }, { -44, -10 }, { -44, 10 }, { 44, -10 }, { 44, 10 } } do
	local f = C(q[1], 0, q[2])
	P(tumulos, "Poste", V(0.45, 9, 0.45), f * C(0, 4.5, 0), FERRO, M.Metal, { col = true })
	P(enfeites, "PePoste", V(1.6, 0.8, 1.6), f * C(0, 0.3, 0), PEDRA)
	P(enfeites, "Teto", V(1.7, 0.35, 1.7), f * C(0, 10.5, 0), FERRO, M.Metal)
	luz(P(enfeites, "Lampiao", V(1.1, 1.4, 1.1), f * C(0, 9.6, 0), rgb(130, 255, 190), M.Neon, { trans = 0.1, sombra = false }), rgb(130, 255, 190), 30, 1.5)
end

---------------------------------------------------------------- estátua da Morte, no fim do caminho
do
	local f = C(0, 0, -73) * A(0, math.pi, 0)
	local est = rgb(60, 62, 74)
	P(tumulos, "Pedestal", V(8, 3, 6), f * C(0, 1.5, 0), PEDRA, M.Slate, { col = true })
	P(tumulos, "Degrau", V(10, 1, 8), f * C(0, 0.5, 0), CLARA, M.Slate)
	P(enfeites, "Manto", V(6, 9, 4.4), f * C(0, 7.2, 0), est, M.Slate, { malha = "Head" })
	P(enfeites, "Ombros", V(6.6, 3, 4), f * C(0, 10.8, 0), est, M.Slate, { malha = "Sphere" })
	P(enfeites, "Capuz", V(4, 4.6, 4), f * C(0, 13.4, 0), est, M.Slate, { malha = "Sphere" })
	P(enfeites, "Sombra", V(2.6, 3, 1), f * C(0, 13.1, -1.6), rgb(8, 8, 10), M.SmoothPlastic, { malha = "Sphere" })
	for _, dx in { -0.55, 0.55 } do
		local o = P(enfeites, "Olho", V(0.6, 0.45, 0.4), f * C(dx, 13.4, -2.05), VERDE, M.Neon, { malha = "Sphere", sombra = false })
		if dx > 0 then luz(o, VERDE, 24, 2) end
	end
	P(enfeites, "Cabo", V(0.5, 17, 0.5), f * C(4, 10.5, -1.6), rgb(54, 40, 34), M.Wood)
	for i = 0, 4 do
		P(enfeites, "Foice", V(2.2, 1.5 - i * 0.24, 0.25), f * C(3.2 - i * 1.7, 18.6 - i * i * 0.28, -1.6) * A(0, 0, rad(i * 13)), rgb(150, 155, 165), M.Metal)
	end
end

---------------------------------------------------------------- portão da saída
do
	for _, dx in { -8, 8 } do
		P(tumulos, "ColunaPortao", V(3, 13, 3), C(dx, 6.5, 77), PEDRA, M.Slate, { col = true })
		P(enfeites, "TopoPortao", V(3.8, 0.8, 3.8), C(dx, 13.3, 77), CLARA)
		luz(P(enfeites, "FogoPortao", V(1.4, 1.8, 1.4), C(dx, 14.6, 77), VERDE, M.Neon, { malha = "Sphere", sombra = false }), VERDE, 22, 1.5)
	end
	local placa = P(enfeites, "PlacaPortao", V(14, 2.6, 0.5), C(0, 11.4, 77), rgb(28, 26, 34), M.Metal)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, "CEMITÉRIO MALDITO", VERDE
	t.Font, t.TextScaled = Enum.Font.Creepster, true
	t.Parent = sg
	sg.Parent = placa
end

---------------------------------------------------------------- capela em ruínas, atrás do muro
do
	local cap = pasta("Capela")
	local f = C(0, 0, -102)
	local roxo, janela = rgb(58, 54, 72), rgb(255, 150, 60)
	P(cap, "Nave", V(34, 26, 24), f * C(0, 12, 0), roxo, M.Brick, { col = true })
	P(cap, "Telhado", V(26, 13, 18), f * C(-9, 31.5, 0) * A(0, math.pi / 2, 0), rgb(36, 33, 46), M.Slate, { classe = "WedgePart" })
	P(cap, "Telhado", V(26, 13, 18), f * C(9, 31.5, 0) * A(0, -math.pi / 2, 0), rgb(36, 33, 46), M.Slate, { classe = "WedgePart" })
	for _, x in { -23, 23 } do
		local h = x < 0 and 46 or 34
		P(cap, "Torre", V(12, h, 12), f * C(x, h / 2 - 1, 2), roxo, M.Brick, { col = true })
		P(cap, "Beiral", V(13.5, 1.5, 13.5), f * C(x, h - 0.5, 2), rgb(36, 33, 46))
		for i = 0, 5 do P(cap, "Cone", V(11 - i * 2, 3, 11 - i * 2), f * C(x, h + 1.5 + i * 3, 2) * A(0, rad(i * 4), 0), rgb(36, 33, 46), M.Slate) end
		P(cap, "JanelaTorre", V(2.6, 5, 0.3), f * C(x, h - 9, 8.1), janela, M.Neon, { trans = 0.1, sombra = false })
	end
	local rosa = P(cap, "Rosacea", V(0.4, 8, 8), f * C(0, 30, 13) * A(0, math.pi / 2, 0), rgb(190, 60, 255), M.Neon, { forma = "Cylinder", trans = 0.1, sombra = false })
	luz(rosa, rgb(190, 60, 255), 40, 2)
	for i = 0, 3 do P(cap, "Raio", V(8.4, 0.4, 0.5), f * C(0, 30, 13.2) * A(0, 0, i * math.pi / 4), FERRO, M.Metal, { sombra = false }) end
	P(cap, "CruzA", V(1, 8, 1), f * C(0, 41, 12), CLARA)
	P(cap, "CruzB", V(5, 1, 1), f * C(0, 42.5, 12), CLARA)
	for _, x in { -10, 10 } do P(cap, "Janela", V(3, 7, 0.3), f * C(x, 19, 12.1), janela, M.Neon, { trans = 0.1, sombra = false }) end
end

---------------------------------------------------------------- névoa rasteira
for _, q in { { -45, -45 }, { 45, -45 }, { -45, 45 }, { 45, 45 }, { 0, 0 } } do
	local p = P(enfeites, "Nevoa", V(66, 1, 66), C(q[1], 1, q[2]), Color3.new(), nil, { trans = 1, sombra = false })
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(rgb(150, 190, 180))
	e.Size = NumberSequence.new(11, 18)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.88), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Rate = NumberRange.new(8, 12), 1.4
	e.Speed, e.SpreadAngle = NumberRange.new(0.3, 1), Vector2.new(80, 80)
	e.RotSpeed, e.Rotation = NumberRange.new(-8, 8), NumberRange.new(0, 360)
	e.LightInfluence = 0.6
	e.Parent = p
end

for _, f in raiz:GetChildren() do task.wait() end
raiz.Parent = arena
local n = 0
for _, d in raiz:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
print("Cemitério pronto:", n, "peças,", nLap, "lápides")

---------------------------------------------------------------- abóboras acesas espalhadas (enfeite)
do
	local cem = workspace.Arena.Cemiterio
	if cem:FindFirstChild("Aboboras") then cem.Aboboras:Destroy() end
	local pasta = Instance.new("Folder")
	pasta.Name = "Aboboras"
	local sorte = Random.new(42)
	local function peca(nome, tam, cf, cor, mat, malha)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, tam, cf, cor, mat
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		if malha then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		end
		p.Parent = pasta
		return p
	end
	for i, q in { { -11.5, -42 }, { 12, -46 }, { -12, 46 }, { 11.5, 42 }, { -42, -12 }, { -46, 12 }, { 42, 12 }, { 46, -12 }, { -5.2, 75 }, { 5.2, 75 }, { -6, -69 }, { 6, -69 }, { -25.2, -25.2 }, { 25.2, -25.2 }, { -25.2, 25.2 }, { 25.2, 25.2 } } do
		local k = sorte:NextNumber(0.8, 1.5)
		local pos = Vector3.new(-400 + q[1], 2 + 0.8 * k, q[2])
		local f = CFrame.lookAt(pos, Vector3.new(-400, pos.Y, 0)) * CFrame.Angles(0, sorte:NextNumber(-0.4, 0.4), 0)
		local cor = Color3.fromRGB(232, 110, 24):Lerp(Color3.fromRGB(190, 80, 20), sorte:NextNumber())
		local fogo = Color3.fromRGB(255, 190, 40)
		for g = 0, 5 do
			peca("Gomo", Vector3.new(1.25, 1.8, 1.3) * k, f * CFrame.Angles(0, g * math.pi / 3, 0) * CFrame.new(0, 0, -0.5 * k), cor, Enum.Material.SmoothPlastic, true)
		end
		peca("Cabinho", Vector3.new(0.3, 0.6, 0.3) * k, f * CFrame.new(0, 1 * k, 0) * CFrame.Angles(0, 0, 0.25), Color3.fromRGB(70, 92, 40), Enum.Material.Wood)
		for _, x in { -0.35, 0.35 } do
			peca("Olho", Vector3.new(0.36, 0.36, 0.3) * k, f * CFrame.new(x * k, 0.25 * k, -1.02 * k) * CFrame.Angles(0, 0, math.pi / 4), fogo, Enum.Material.Neon)
		end
		local boca = peca("Boca", Vector3.new(1, 0.24, 0.3) * k, f * CFrame.new(0, -0.32 * k, -1.03 * k), fogo, Enum.Material.Neon)
		if i % 4 == 1 then
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 150, 40), 14, 1.4
			l.Parent = boca
		end
	end
	pasta.Parent = cem
end
