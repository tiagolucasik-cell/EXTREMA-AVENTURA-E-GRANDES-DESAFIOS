-- Monta o modelo 3D de um Lanchinho Maluco (doce, salgado ou bebida).
-- O PrimaryPart "Corpo" fica ancorado. O atributo "Base" diz quanto subir acima do chão.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local M = require(ReplicatedStorage:WaitForChild("MascoteConfig"))

local B = {}

local CYL_UP = CFrame.Angles(0, 0, math.rad(90)) -- cilindro em pé (eixo X vira vertical)

function B.build(def, mut)
	local s = 3 * (def.escala or 1)
	local c1 = def.cor
	local c2 = def.cor2 or Color3.fromRGB(30, 30, 30)
	local model = Instance.new("Model")
	model.Name = def.id

	local body = Instance.new("Part")
	body.Name = "Corpo"
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = true
	body.TopSurface = Enum.SurfaceType.Smooth
	body.BottomSurface = Enum.SurfaceType.Smooth
	body.Color = c1
	body.Material = Enum.Material.SmoothPlastic
	body.CFrame = CFrame.new()
	body.Parent = model
	model.PrimaryPart = body

	-- cria uma peça soldada ao corpo, em coordenadas "de frente" (frente = -Z)
	local function part(name, size, cf, color, mat, shape, isFace)
		local p = Instance.new(name == "Cunha" and "WedgePart" or "Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		if shape then p.Shape = shape end
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Anchored = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = cf
		if isFace then p:SetAttribute("Rosto", true) end
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = body
		w.Part1 = p
		w.Parent = p
		return p
	end
	local function at(x, y, z) return CFrame.new(x * s, y * s, z * s) end

	-- ====== formato do corpo ======
	local faceZ, faceY, topY = -0.45, 0.1, 0.5
	local f = def.forma
	if f == "gota" then
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.one * s
		part("Ponta", Vector3.new(0.55, 0.6, 0.55) * s, at(0, 0.5, 0) * CFrame.Angles(0, math.rad(45), 0) * CFrame.Angles(math.rad(45), 0, 0), c1)
		part("Base", Vector3.new(0.9, 0.12, 0.9) * s, at(0, -0.45, 0), c1:Lerp(Color3.new(0, 0, 0), 0.15), Enum.Material.Sand, Enum.PartType.Cylinder).CFrame = at(0, -0.45, 0) * CYL_UP
		topY = 0.85
	elseif f == "pastel" then
		body.Size = Vector3.new(1.4, 0.5, 0.9) * s
		body.Material = Enum.Material.Sand
		for i = -3, 3 do
			part("Borda", Vector3.one * 0.2 * s, at(i * 0.19, -0.05, -0.46), c1:Lerp(Color3.new(0.6, 0.4, 0.1), 0.3), Enum.Material.Sand, Enum.PartType.Ball)
		end
		faceZ, faceY, topY = -0.47, 0.08, 0.25
	elseif f == "bola" or f == "coco" then
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.one * s
		if f == "coco" then
			part("Topo", Vector3.new(0.05, 0.55, 0.55) * s, at(0, 0.48, 0) * CYL_UP, Color3.fromRGB(240, 240, 220), nil, Enum.PartType.Cylinder)
			part("Canudo", Vector3.new(0.07, 0.9, 0.07) * s, at(0.12, 0.8, 0) * CFrame.Angles(0, 0, math.rad(-15)), Color3.fromRGB(255, 80, 150), Enum.Material.Neon)
		end
	elseif f == "pudim" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(0.75, 1.1, 1.1) * s
		body.CFrame = CYL_UP
		part("Calda", Vector3.new(0.12, 1.02, 1.02) * s, at(0, 0.4, 0) * CYL_UP, c2, Enum.Material.Glass, Enum.PartType.Cylinder)
		for i = 0, 5 do
			local a = i * math.pi / 3
			part("Pingo", Vector3.new(0.12, 0.3, 0.12) * s, at(math.cos(a) * 0.5, 0.25, math.sin(a) * 0.5), c2, Enum.Material.Glass)
		end
		part("Prato", Vector3.new(0.06, 1.5, 1.5) * s, at(0, -0.4, 0) * CYL_UP, Color3.fromRGB(245, 245, 250), nil, Enum.PartType.Cylinder)
		faceZ, faceY, topY = -0.56, 0, 0.46
	elseif f == "copo" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(1.25, 0.8, 0.8) * s
		body.CFrame = CYL_UP
		body.Material = Enum.Material.Glass
		body.Transparency = 0.35
		part("Liquido", Vector3.new(1.0, 0.74, 0.74) * s, at(0, -0.08, 0) * CYL_UP, c2, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		part("Canudo", Vector3.new(0.08, 1, 0.08) * s, at(0.15, 0.75, 0.05) * CFrame.Angles(0, 0, math.rad(-18)), Color3.fromRGB(255, 255, 255), nil, nil)
		part("Listra", Vector3.new(0.085, 0.15, 0.085) * s, at(0.2, 0.95, 0.05) * CFrame.Angles(0, 0, math.rad(-18)), Color3.fromRGB(255, 50, 50), Enum.Material.Neon)
		faceZ, faceY, topY = -0.42, 0.05, 0.63
	elseif f == "lata" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(1.3, 0.75, 0.75) * s
		body.CFrame = CYL_UP
		body.Material = Enum.Material.Metal
		part("Faixa", Vector3.new(0.35, 0.77, 0.77) * s, at(0, -0.3, 0) * CYL_UP, c2, Enum.Material.Neon, Enum.PartType.Cylinder)
		part("Tampa", Vector3.new(0.05, 0.7, 0.7) * s, at(0, 0.66, 0) * CYL_UP, Color3.fromRGB(190, 195, 200), Enum.Material.Metal, Enum.PartType.Cylinder)
		part("Anel", Vector3.new(0.25, 0.04, 0.15) * s, at(0, 0.69, -0.12), Color3.fromRGB(170, 175, 180), Enum.Material.Metal)
		faceZ, faceY, topY = -0.39, 0.15, 0.68
	elseif f == "fatia" or f == "triangulo" then
		-- triângulo em pé: borda embaixo e duas cunhas formando a ponta
		local w = f == "fatia" and 1.3 or 1.1
		body.Size = Vector3.new(w, 0.25, 0.35) * s
		body.Material = Enum.Material.Sand
		body.Color = c1:Lerp(Color3.new(0.5, 0.3, 0.1), 0.3)
		for _, sx in { -1, 1 } do
			part("Cunha", Vector3.new(0.3, 1.2, w / 2) * s, at(sx * w / 4, 0.72, 0) * CFrame.Angles(0, math.rad(sx * 90), 0), c1)
		end
		if f == "fatia" then
			for _, pos in { { -0.2, 0.45 }, { 0.22, 0.6 }, { 0, 0.95 }, { -0.05, 0.25 } } do
				part("Calabresa", Vector3.new(0.05, 0.22, 0.22) * s, at(pos[1], pos[2], -0.16) * CFrame.Angles(0, math.rad(90), 0), c2, nil, Enum.PartType.Cylinder)
			end
		else
			part("Recheio", Vector3.new(0.45, 0.35, 0.05) * s, at(0, 0.55, -0.16), c2, Enum.Material.Sand)
		end
		faceZ, faceY, topY = -0.17, 0.75, 1.3
	elseif f == "burger" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(0.3, 1.15, 1.15) * s
		body.CFrame = CYL_UP
		body.Color = Color3.fromRGB(90, 50, 30)
		part("PaoBaixo", Vector3.new(0.3, 1.1, 1.1) * s, at(0, -0.3, 0) * CYL_UP, c1, Enum.Material.Sand, Enum.PartType.Cylinder)
		part("Queijo", Vector3.new(1.05, 0.06, 1.05) * s, at(0, 0.17, 0) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(255, 200, 40))
		part("Alface", Vector3.new(0.07, 1.25, 1.25) * s, at(0, 0.22, 0) * CYL_UP, Color3.fromRGB(90, 200, 60), nil, Enum.PartType.Cylinder)
		part("PaoCima", Vector3.new(1.15, 0.7, 1.15) * s, at(0, 0.5, 0), c1, Enum.Material.Sand, Enum.PartType.Ball)
		for i = 1, 7 do
			local a = i * 0.9
			part("Gergelim", Vector3.new(0.08, 0.04, 0.12) * s, at(math.cos(a) * 0.3, 0.83, math.sin(a) * 0.3) * CFrame.Angles(0, a, 0), Color3.fromRGB(255, 250, 230))
		end
		faceZ, faceY, topY = -0.56, 0.5, 0.85
	elseif f == "churros" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(1.6, 0.55, 0.55) * s
		body.CFrame = CYL_UP
		body.Material = Enum.Material.Sand
		for i = 0, 7 do
			local a = i * math.pi / 4
			part("Estria", Vector3.new(0.08, 1.6, 0.08) * s, at(math.cos(a) * 0.27, 0, math.sin(a) * 0.27), c1:Lerp(Color3.new(0.4, 0.2, 0.05), 0.3), Enum.Material.Sand)
		end
		part("DoceDeLeite", Vector3.new(0.05, 0.4, 0.4) * s, at(0, 0.81, 0) * CYL_UP, Color3.fromRGB(150, 80, 30), Enum.Material.Glass, Enum.PartType.Cylinder)
		faceZ, faceY, topY = -0.3, 0.25, 0.82
	elseif f == "bolo" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(0.45, 1.25, 1.25) * s
		body.CFrame = CYL_UP
		body.Color = c2
		part("Camada", Vector3.new(0.12, 1.27, 1.27) * s, at(0, 0.05, 0) * CYL_UP, c1, nil, Enum.PartType.Cylinder)
		part("Cobertura", Vector3.new(0.4, 1.28, 1.28) * s, at(0, 0.4, 0) * CYL_UP, c1, nil, Enum.PartType.Cylinder)
		for i = 0, 7 do
			local a = i * math.pi / 4
			part("Gota", Vector3.new(0.14, 0.3, 0.14) * s, at(math.cos(a) * 0.62, 0.15, math.sin(a) * 0.62), c1, nil, Enum.PartType.Ball)
		end
		part("Cereja", Vector3.one * 0.25 * s, at(0, 0.72, 0), Color3.fromRGB(220, 20, 40), Enum.Material.Glass, Enum.PartType.Ball)
		faceZ, faceY, topY = -0.63, 0, 0.8
	elseif f == "tigela" then
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(0.6, 1.3, 1.3) * s
		body.CFrame = CYL_UP
		body.Color = Color3.fromRGB(250, 250, 250)
		part("Acai", Vector3.new(1.25, 0.6, 1.25) * s, at(0, 0.3, 0), c1, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		for i = 1, 4 do
			local a = i * 1.5
			part("Banana", Vector3.new(0.05, 0.26, 0.26) * s, at(math.cos(a) * 0.3, 0.55, math.sin(a) * 0.3) * CYL_UP, c2, nil, Enum.PartType.Cylinder)
		end
		for i = 1, 10 do
			local a = i * 0.63
			part("Granola", Vector3.one * 0.08 * s, at(math.cos(a) * 0.45, 0.48, math.sin(a) * 0.45), Color3.fromRGB(170, 120, 60), Enum.Material.Sand)
		end
		faceZ, faceY, topY = -0.66, -0.05, 0.62
	else -- bloco
		body.Size = Vector3.new(1, 1, 0.8) * s
		if def.acessorio == "palito" then body.Material = Enum.Material.Ice end
	end

	-- ====== rosto, bracinhos e pezinhos ======
	for _, ex in { -0.18, 0.18 } do
		part("Olho", Vector3.one * 0.22 * s, at(ex, faceY + 0.08, faceZ), Color3.new(1, 1, 1), nil, Enum.PartType.Ball, true)
		part("Pupila", Vector3.one * 0.11 * s, at(ex, faceY + 0.08, faceZ - 0.08), Color3.fromRGB(15, 15, 15), nil, Enum.PartType.Ball, true)
		part("Brilho", Vector3.one * 0.04 * s, at(ex - 0.03, faceY + 0.12, faceZ - 0.12), Color3.new(1, 1, 1), Enum.Material.Neon, Enum.PartType.Ball, true)
	end
	part("Boca", Vector3.new(0.26, 0.07, 0.05) * s, at(0, faceY - 0.12, faceZ - 0.02), Color3.fromRGB(120, 30, 30), nil, nil, true)
	part("Lingua", Vector3.new(0.12, 0.05, 0.05) * s, at(0, faceY - 0.15, faceZ - 0.03), Color3.fromRGB(255, 110, 130), nil, nil, true)
	for _, sx in { -1, 1 } do
		part("Bochecha", Vector3.new(0.12, 0.07, 0.03) * s, at(sx * 0.3, faceY - 0.05, faceZ + 0.01), Color3.fromRGB(255, 140, 160), Enum.Material.SmoothPlastic, nil, true)
	end

	-- ====== acessório ======
	local a = def.acessorio
	local T = topY
	if a == "tapaolho" then
		part("TapaOlho", Vector3.new(0.28, 0.28, 0.05) * s, at(0.18, faceY + 0.08, faceZ - 0.12), Color3.fromRGB(20, 20, 20), nil, nil, true)
		part("ChapeuPirata", Vector3.new(0.9, 0.22, 0.5) * s, at(0, T + 0.1, 0), Color3.fromRGB(25, 25, 25))
		part("Caveira", Vector3.new(0.12, 0.12, 0.03) * s, at(0, T + 0.1, -0.26), Color3.new(1, 1, 1), Enum.Material.Neon)
	elseif a == "bandana" then
		part("Bandana", Vector3.new(1.02, 0.16, 1.02) * s, at(0, faceY + 0.24, 0), c2, Enum.Material.Fabric)
		part("NoBandana", Vector3.new(0.15, 0.15, 0.35) * s, at(0.4, faceY + 0.24, 0.5) * CFrame.Angles(0.5, 0, 0), c2, Enum.Material.Fabric)
	elseif a == "mago" then
		for i = 0, 3 do
			part("ChapeuMago", Vector3.new(0.18, 0.7 - i * 0.16, 0.7 - i * 0.16) * s, at(0, T + 0.1 + i * 0.17, 0) * CYL_UP, Color3.fromRGB(60, 40, 160), Enum.Material.Fabric, Enum.PartType.Cylinder)
		end
		part("Estrela", Vector3.one * 0.12 * s, at(0, T + 0.8, 0), Color3.fromRGB(255, 230, 80), Enum.Material.Neon, Enum.PartType.Ball)
	elseif a == "chef" then
		part("ChapeuChef", Vector3.new(0.4, 0.55, 0.55) * s, at(0, T + 0.2, 0) * CYL_UP, Color3.new(1, 1, 1), Enum.Material.Fabric, Enum.PartType.Cylinder)
		part("TopoChef", Vector3.new(0.75, 0.4, 0.75) * s, at(0, T + 0.45, 0), Color3.new(1, 1, 1), Enum.Material.Fabric, Enum.PartType.Ball)
	elseif a == "fone" then
		part("Arco", Vector3.new(1.0, 0.08, 0.12) * s, at(0, T + 0.05, 0), Color3.fromRGB(30, 30, 30))
		for _, sx in { -1, 1 } do
			part("Concha", Vector3.new(0.14, 0.32, 0.32) * s, at(sx * 0.5, faceY + 0.1, 0), Color3.fromRGB(255, 60, 200), Enum.Material.Neon)
		end
	elseif a == "coroa" then
		part("Coroa", Vector3.new(0.6, 0.18, 0.6) * s, at(0, T + 0.1, 0), c2, Enum.Material.Neon)
		for i = 0, 3 do
			local ang = i * math.pi / 2
			part("PontaCoroa", Vector3.new(0.1, 0.2, 0.1) * s, at(math.cos(ang) * 0.22, T + 0.28, math.sin(ang) * 0.22), c2, Enum.Material.Neon)
		end
	elseif a == "capa" then
		part("Capa", Vector3.new(0.9, 1, 0.06) * s, at(0, faceY - 0.1, 0.5) * CFrame.Angles(math.rad(-12), 0, 0), c2, Enum.Material.Fabric)
		part("Mascara", Vector3.new(0.7, 0.16, 0.05) * s, at(0, faceY + 0.08, faceZ - 0.1), Color3.fromRGB(20, 20, 20), nil, nil, true)
	elseif a == "granulado" then
		for i = 1, 14 do
			local ang = i * 2.4
			local r = 0.15 + (i % 3) * 0.1
			part("Granulado", Vector3.new(0.05, 0.05, 0.15) * s, at(math.cos(ang) * r, 0.42 - r * 0.3, math.sin(ang) * r) * CFrame.Angles(0, ang, 0.3), Color3.fromHSV(i / 14, 0.8, 1), Enum.Material.Neon)
		end
	elseif a == "cravo" then
		part("Cravo", Vector3.new(0.08, 0.2, 0.08) * s, at(0, 0.55, 0), Color3.fromRGB(60, 30, 20))
		for i = 1, 16 do
			local ang = i * 2.4
			part("Coco", Vector3.new(0.12, 0.03, 0.03) * s, at(math.cos(ang) * 0.4, (i % 5) * 0.08 - 0.1, math.sin(ang) * 0.4) * CFrame.Angles(0, ang, 0.5), Color3.fromRGB(255, 255, 255))
		end
	elseif a == "chapeufesta" then
		for i = 0, 3 do
			part("ChapeuFesta", Vector3.new(0.15, 0.45 - i * 0.1, 0.45 - i * 0.1) * s, at(0, T + 0.15 + i * 0.14, 0) * CYL_UP, Color3.fromHSV(i / 4, 0.7, 1), nil, Enum.PartType.Cylinder)
		end
		part("Pompom", Vector3.one * 0.14 * s, at(0, T + 0.7, 0), Color3.new(1, 1, 1), Enum.Material.Fabric, Enum.PartType.Ball)
	elseif a == "oculos" then
		part("Oculos", Vector3.new(0.66, 0.16, 0.06) * s, at(0, faceY + 0.08, faceZ - 0.12), c2, Enum.Material.Glass, nil, true)
	elseif a == "aureola" then
		local halo = part("Aureola", Vector3.new(0.05, 0.8, 0.8) * s, at(0, T + 0.35, 0) * CYL_UP, Color3.fromRGB(255, 240, 120), Enum.Material.Neon, Enum.PartType.Cylinder)
		halo.Transparency = 0.2
	elseif a == "flor" then
		part("Flor", Vector3.one * 0.3 * s, at(0.35, 0.35, -0.2), Color3.fromRGB(255, 100, 170), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		part("Miolo", Vector3.one * 0.14 * s, at(0.37, 0.37, -0.32), Color3.fromRGB(255, 220, 60), Enum.Material.Neon, Enum.PartType.Ball)
	elseif a == "capacete2" then
		part("Capacete", Vector3.new(0.85, 0.4, 0.85) * s, at(0, T + 0.05, 0), Color3.fromRGB(255, 200, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	elseif a == "chantilly" then
		for i = 0, 2 do
			part("Chantilly", Vector3.one * (0.55 - i * 0.14) * s, at(0, T + 0.12 + i * 0.16, 0), Color3.fromRGB(255, 250, 245), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		end
		part("Cereja", Vector3.one * 0.16 * s, at(0, T + 0.55, 0), Color3.fromRGB(220, 20, 40), Enum.Material.Glass, Enum.PartType.Ball)
	elseif a == "raio" then
		part("Raio1", Vector3.new(0.12, 0.35, 0.05) * s, at(0.05, faceY - 0.35, faceZ - 0.02) * CFrame.Angles(0, 0, 0.4), c2, Enum.Material.Neon, nil, true)
		part("Raio2", Vector3.new(0.12, 0.35, 0.05) * s, at(-0.03, faceY - 0.6, faceZ - 0.02) * CFrame.Angles(0, 0, 0.4), c2, Enum.Material.Neon, nil, true)
	elseif a == "67" then
		local plate = part("Placa67", Vector3.new(0.6, 0.35, 0.04) * s, at(0, faceY - 0.38, faceZ - 0.02), Color3.fromRGB(20, 20, 20), nil, nil, true)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = "67"
		t.TextColor3 = c2
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.Parent = sg
		sg.Parent = plate
		part("Cabelo", Vector3.new(0.9, 0.18, 0.75) * s, at(0, T + 0.08, 0), Color3.fromRGB(225, 225, 230), Enum.Material.Fabric)
	elseif a == "palito" then
		part("Palito", Vector3.new(0.18, 0.6, 0.1) * s, at(0, -0.75, 0), c2, Enum.Material.Wood)
		part("Mordida", Vector3.one * 0.35 * s, at(0.42, 0.42, 0), Color3.fromRGB(150, 220, 255), Enum.Material.Ice, Enum.PartType.Ball)
	elseif a == "chifres" then
		for _, sx in { -1, 1 } do
			part("Chifre", Vector3.new(0.12, 0.4, 0.12) * s, at(sx * 0.25, T + 0.15, 0) * CFrame.Angles(0, 0, sx * -0.4), Color3.fromRGB(200, 30, 30), Enum.Material.Neon)
		end
	end
	-- fumaça do café e estrelinhas do açaí
	if a == "fumaca" or a == "estrelas" then
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, T * s, 0)
		att.Parent = body
		local pe = Instance.new("ParticleEmitter")
		pe.Rate = 4
		pe.Lifetime = NumberRange.new(1, 1.8)
		pe.Speed = NumberRange.new(0.8, 1.5)
		pe.SpreadAngle = Vector2.new(20, 20)
		if a == "fumaca" then
			pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
			pe.Size = NumberSequence.new(0.5, 1.4)
			pe.Transparency = NumberSequence.new(0.5, 1)
			pe.Color = ColorSequence.new(Color3.new(1, 1, 1))
		else
			pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			pe.Size = NumberSequence.new(0.5, 0)
			pe.LightEmission = 1
			pe.Color = ColorSequence.new(Color3.fromRGB(255, 240, 150))
			pe.SpreadAngle = Vector2.new(180, 180)
		end
		pe.Parent = att
	end

	-- bracinhos e pezinhos
	for _, sx in { -1, 1 } do
		part("Braco", Vector3.one * 0.18 * s, at(sx * (body.Size.Y > body.Size.X and 0.45 or 0.55), faceY - 0.15, -0.1), c1:Lerp(Color3.new(0, 0, 0), 0.2), nil, Enum.PartType.Ball)
	end

	-- ====== mutação ======
	if mut then
		model:SetAttribute("Mutacao", mut.id)
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") and not p:GetAttribute("Rosto") then
				if mut.id == "Dourado" then
					p.Color = Color3.fromRGB(255, 200, 50):Lerp(p.Color, 0.15)
					p.Material = Enum.Material.Metal
					p.Reflectance = 0.3
				elseif mut.id == "Diamante" then
					p.Color = Color3.fromRGB(140, 230, 255)
					p.Material = Enum.Material.Glass
					p.Reflectance = 0.4
					p.Transparency = math.max(p.Transparency, 0.15)
				elseif mut.id == "ArcoIris" then
					p.Material = Enum.Material.Neon
					p:SetAttribute("Arco", true)
				end
			end
		end
		local spark = Instance.new("ParticleEmitter")
		spark.Name = "BrilhoMutacao"
		spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		spark.Rate = 10
		spark.Lifetime = NumberRange.new(0.6, 1)
		spark.Speed = NumberRange.new(1, 2)
		spark.SpreadAngle = Vector2.new(180, 180)
		spark.Size = NumberSequence.new(0.6, 0)
		spark.LightEmission = 1
		spark.Color = ColorSequence.new(mut.id == "Dourado" and Color3.fromRGB(255, 220, 80) or (mut.id == "Diamante" and Color3.fromRGB(150, 240, 255) or Color3.fromRGB(255, 120, 255)))
		spark.Parent = body
	end

	-- aura para raridades altas
	local rar = M.Raridades[def.raridade]
	if rar.ordem >= 3 then
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "Aura"
		aura.Rate = 4 + rar.ordem * 3
		aura.Lifetime = NumberRange.new(0.8, 1.4)
		aura.Speed = NumberRange.new(1, 2.5)
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Size = NumberSequence.new(0.35, 0)
		aura.LightEmission = 1
		aura.Color = ColorSequence.new(rar.cor)
		aura.Parent = body
		local light = Instance.new("PointLight")
		light.Color = rar.cor
		light.Range = 6 + rar.ordem * 2
		light.Brightness = 1.2
		light.Parent = body
	end

	-- pivô sempre "em pé" (o corpo pode ser um cilindro girado)
	body.PivotOffset = body.CFrame:Inverse()
	-- altura: quanto subir o corpo para encostar no chão, e onde fica o topo (caixa no mundo)
	local minY, maxY = math.huge, -math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local h = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local y = (p.CFrame * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)).Y
						minY = math.min(minY, y)
						maxY = math.max(maxY, y)
					end
				end
			end
		end
	end
	local base = -minY * 0.92 -- bolas e cilindros: a caixa é um pouco maior que a forma
	local top = maxY
	model:SetAttribute("Base", base)

	-- placa com nome, categoria/raridade e renda
	local cat = M.Categorias[def.cat]
	local mult = mut and mut.mult or 1
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Size = UDim2.fromOffset(190, 72)
	bb.StudsOffset = Vector3.new(0, top + 1.6, 0)
	bb.MaxDistance = 70
	local function line(name, y, h, text, color, font)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.Position = UDim2.fromScale(0, y)
		l.Size = UDim2.fromScale(1, h)
		l.BackgroundTransparency = 1
		l.Text = text
		l.TextColor3 = color
		l.TextStrokeTransparency = 0.2
		l.Font = font or Enum.Font.FredokaOne
		l.TextScaled = true
		l.Parent = bb
	end
	line("Nome", 0, 0.36, (mut and (mut.nome .. " ") or "") .. def.nome, Color3.new(1, 1, 1))
	line("Raridade", 0.36, 0.3, cat.icone .. " " .. def.cat .. "  •  " .. def.raridade, rar.cor, Enum.Font.GothamBold)
	line("Extra", 0.66, 0.34, "🪙 " .. (def.renda * mult) .. "/s", Color3.fromRGB(255, 220, 80), Enum.Font.GothamBold)
	bb.Parent = body

	model:SetAttribute("Mascote", def.id)
	return model
end

-- compatibilidade: altura padrão antes de construir
function B.alturaBase(def)
	return 1.5 * (def.escala or 1)
end

return B
