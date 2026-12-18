-- PERSONAGENS DE TERROR (originais): usados como companheiros, na Loja Sombria e nos eventos.
-- build(id, escala) devolve um Model olhando para -Z, com tudo soldado na peça "Nucleo".
local P = {}

local function novo(id, s)
	local model = Instance.new("Model")
	model.Name = id
	local nucleo
	local function peca(nome, size, cf, cor, mat, shape, transp)
		local p = Instance.new("Part")
		p.Name = nome
		p.Size = size * s
		p.Color = cor
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Transparency = transp or 0
		if shape then p.Shape = shape end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = CFrame.new(cf.Position * s) * cf.Rotation
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.Parent = model
		if nucleo then
			local w = Instance.new("WeldConstraint")
			w.Part0 = nucleo
			w.Part1 = p
			w.Parent = p
		else
			p.Name = "Nucleo"
			nucleo = p
			model.PrimaryPart = p
		end
		return p
	end
	return model, peca
end

local BALL, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder
local NEON = Enum.Material.Neon
local PRETO = Color3.fromRGB(12, 12, 16)
local V, C = Vector3.new, CFrame.new
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local DEITADO = CFrame.Angles(0, math.rad(90), 0) -- cilindro apontando para a frente
local EM_PE = CFrame.Angles(0, 0, math.rad(90))

local BUILD = {}

function BUILD.Fantasminha(peca)
	local branco = rgb(225, 235, 255)
	peca("Corpo", V(2, 2, 2), C(), branco, nil, BALL, 0.15)
	peca("Manto", V(1.5, 1.8, 1.8), C(0, -0.8, 0) * EM_PE, branco, nil, CIL, 0.2)
	for i = -1, 1 do peca("Ponta", V(0.6, 0.6, 0.6), C(i * 0.6, -1.6, 0), branco, nil, BALL, 0.25) end
	for _, x in { -0.4, 0.4 } do peca("Olho", V(0.4, 0.55, 0.2), C(x, 0.15, -0.92), PRETO, nil, BALL) end
	peca("Boca", V(0.35, 0.35, 0.2), C(0, -0.4, -0.95), PRETO, nil, BALL)
end

function BUILD.Abobora(peca)
	local laranja = rgb(240, 120, 20)
	peca("Corpo", V(2, 2, 2), C(), laranja, nil, BALL)
	for _, x in { -0.45, 0.45 } do peca("Gomo", V(1.75, 1.75, 1.75), C(x, 0, 0), rgb(220, 100, 15), nil, BALL) end
	peca("Cabo", V(0.6, 0.35, 0.35), C(0, 1.1, 0) * EM_PE, rgb(60, 110, 40), Enum.Material.Wood, CIL)
	for _, x in { -0.45, 0.45 } do peca("Olho", V(0.42, 0.42, 0.2), C(x, 0.25, -0.95) * CFrame.Angles(0, 0, math.rad(45)), rgb(255, 230, 60), NEON) end
	for i = -2, 2 do peca("Dente", V(0.22, 0.3, 0.2), C(i * 0.26, -0.45 + (i % 2) * 0.12, -0.92), rgb(255, 230, 60), NEON) end
end

function BUILD.Olho(peca)
	peca("Globo", V(2.1, 2.1, 2.1), C(), rgb(245, 235, 235), nil, BALL)
	peca("Iris", V(0.2, 1.1, 1.1), C(0, 0, -0.98) * DEITADO, rgb(220, 20, 40), NEON, CIL)
	peca("Pupila", V(0.2, 0.5, 0.5), C(0, 0, -1.06) * DEITADO, PRETO, nil, CIL)
	for _, s in { -1, 1 } do
		peca("Asa", V(1.6, 0.9, 0.12), C(s * 1.7, 0.5, 0.2) * CFrame.Angles(0, s * 0.3, s * 0.5), rgb(70, 10, 30))
		peca("Garra", V(0.7, 0.25, 0.12), C(s * 2.4, 1.05, 0.35) * CFrame.Angles(0, 0, s * 1.1), rgb(40, 5, 15))
	end
	for i = -1, 1 do peca("Nervo", V(0.8, 0.14, 0.14), C(i * 0.4, -1.3, 0.2) * EM_PE, rgb(190, 40, 60), nil, CIL) end
end

function BUILD.Bruxinha(peca)
	local verde, roxo = rgb(120, 190, 80), rgb(60, 25, 90)
	peca("Cabeca", V(1.7, 1.7, 1.7), C(), verde, nil, BALL)
	peca("Aba", V(0.15, 2.6, 2.6), C(0, 0.65, 0) * EM_PE, roxo, Enum.Material.Fabric, CIL)
	for i = 0, 3 do peca("Chapeu", V(0.5, 1.5 - i * 0.38, 1.5 - i * 0.38), C(i * 0.08, 0.95 + i * 0.48, 0) * EM_PE, roxo, Enum.Material.Fabric, CIL) end
	peca("Fivela", V(0.4, 0.35, 0.1), C(0, 0.9, -0.78), rgb(255, 200, 50), NEON)
	for _, x in { -0.32, 0.32 } do peca("Olho", V(0.28, 0.34, 0.2), C(x, 0.12, -0.78), rgb(255, 80, 220), NEON, BALL) end
	peca("Nariz", V(0.25, 0.25, 0.7), C(0, -0.12, -1), rgb(100, 165, 65))
	peca("Corpo", V(1.2, 1.3, 1.3), C(0, -1.2, 0) * EM_PE, roxo, Enum.Material.Fabric, CIL)
	peca("Vassoura", V(0.2, 0.2, 3.6), C(0, -1.8, 0), rgb(120, 80, 45), Enum.Material.Wood)
	peca("Palha", V(0.7, 0.7, 0.9), C(0, -1.8, 2), rgb(215, 175, 80), Enum.Material.Grass)
end

function BUILD.Formiguinha(peca)
	local escuro = rgb(90, 20, 12)
	peca("Cabeca", V(1.8, 1.8, 1.8), C(), escuro, nil, BALL)
	for _, s in { -1, 1 } do
		peca("Olho", V(0.6, 0.6, 0.6), C(s * 0.6, 0.35, -0.55), PRETO, Enum.Material.Glass, BALL)
		peca("Antena", V(0.1, 0.1, 1.2), C(s * 0.35, 1.1, -0.5) * CFrame.Angles(math.rad(40), s * -0.3, 0), PRETO)
	end
	peca("Gengiva", V(1, 0.5, 0.2), C(0, -0.35, -0.82), rgb(230, 110, 130))
	for i = -2, 2 do peca("Dente", V(0.17, 0.36, 0.16), C(i * 0.19, -0.35, -0.92), rgb(245, 240, 220)) end
	for i = 1, 5 do
		peca("Corpo", Vector3.one * (1.35 - i * 0.16), C(math.sin(i * 1.3) * 0.4, -0.15 * i, 0.6 + i * 0.75), i % 2 == 0 and rgb(70, 90, 40) or rgb(95, 75, 30), Enum.Material.Slate, BALL)
	end
end

function BUILD.Sombra67(peca)
	local sombra = rgb(20, 18, 28)
	peca("Corpo", V(1.8, 2.4, 1.2), C(), sombra)
	peca("Cabeca", V(1.6, 1.5, 1.5), C(0, 1.9, 0), sombra)
	for _, x in { -0.38, 0.38 } do peca("Olho", V(0.4, 0.22, 0.12), C(x, 2.05, -0.76) * CFrame.Angles(0, 0, x * -0.9), rgb(255, 0, 20), NEON) end
	for i = -2, 2 do peca("Dente", V(0.15, 0.3, 0.1), C(i * 0.2, 1.5, -0.76), rgb(235, 230, 215)) end
	for _, s in { -1, 1 } do
		peca("Braco", V(0.45, 0.45, 1.9), C(s * 1.15, 0.6, -0.8), sombra)
		for k = -1, 1 do peca("Garra", V(0.1, 0.1, 0.5), C(s * 1.15 + k * 0.15, 0.55, -1.95), rgb(200, 200, 210)) end
	end
	for i = -1, 1 do peca("Fumaca", V(0.9, 0.9, 0.9), C(i * 0.55, -1.5, 0), sombra, nil, BALL, 0.35) end
	local placa = peca("Numero", V(1.2, 0.8, 0.1), C(0, 0.2, -0.62), PRETO)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "67"
	t.TextScaled = true
	t.Font = Enum.Font.Creepster
	t.TextColor3 = rgb(255, 30, 40)
	t.Parent = sg
	sg.Parent = placa
end

function P.build(id: string, escala: number?): Model
	local model, peca = novo(id, escala or 1)
	BUILD[id](peca)
	return model
end

return P
