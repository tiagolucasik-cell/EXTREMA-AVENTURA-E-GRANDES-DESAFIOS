-- Desenho do BONECO e da BONECA da Biblioteca Maldita (originais): porcelana rachada, asas de morcego e faca.
-- montar(tipo, escala) devolve o Model e a lista { peça, deslocamento, grupo }; origem nos pés, frente = -Z.
local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local BOLA, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder
local DE_PE = A(0, 0, math.pi / 2)
local B = {}
-- de onde cada parte gira
B.JUNTA = { AsaE = V(-0.5, 4.5, 0.75), AsaD = V(0.5, 4.5, 0.75), BracoE = V(-1.1, 4.6, 0), BracoD = V(1.1, 4.6, 0), PernaE = V(-0.45, 2.2, 0), PernaD = V(0.45, 2.2, 0), Cabeca = V(0, 5.1, 0) }

function B.montar(tipo, e)
	local m = Instance.new("Model")
	m.Name = tipo
	local lista = {}
	local function guardar(p, grupo, cf, cor, mat)
		p.Color, p.Material = cor, mat or M.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Parent = m
		table.insert(lista, { p, C(cf.Position * e) * cf.Rotation, grupo })
		return p
	end
	local function f(grupo, size, cf, cor, mat, shape)
		local p = Instance.new("Part")
		p.Size = size * e
		if shape then p.Shape = shape end
		return guardar(p, grupo, cf, cor, mat)
	end
	local function tri(grupo, a, b, c, cor) -- triângulo da pele da asa, feito com duas cunhas
		local ab, ac, bc = b - a, c - a, c - b
		local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
		if abd > acd and abd > bcd then c, a = a, c elseif acd > bcd and acd > abd then a, b = b, a end
		ab, ac, bc = b - a, c - a, c - b
		local lado = ac:Cross(ab).Unit
		local cima, tras = bc:Cross(lado).Unit, bc.Unit
		local h = math.abs(ab:Dot(cima))
		for _, q in { { ab, (a + b) / 2, lado, tras }, { ac, (a + c) / 2, -lado, -tras } } do
			local w = Instance.new("WedgePart")
			w.Size = V(0.09, h, math.abs(q[1]:Dot(tras))) * e
			w.CastShadow = false
			guardar(w, grupo, CFrame.fromMatrix(q[2], q[3], cima, q[4]), cor, M.Fabric)
		end
	end

	local menina = tipo == "Boneca"
	local LOUCA, PRETO, VERM = rgb(244, 232, 222), rgb(14, 12, 18), rgb(255, 30, 40)
	local ROUPA = menina and rgb(150, 22, 44) or rgb(34, 44, 82)
	local CABELO = menina and rgb(236, 196, 92) or rgb(86, 46, 26)
	local RENDA = rgb(240, 236, 240)

	-- pernas e sapatos
	for g, s in { PernaE = -1, PernaD = 1 } do
		f(g, V(0.55, 1.9, 0.55), C(s * 0.45, 1.25, 0), menina and RENDA or LOUCA)
		f(g, V(0.7, 0.5, 1.1), C(s * 0.45, 0.25, -0.15), PRETO)
		if menina then for k = 0, 1 do f(g, V(0.6, 0.18, 0.6), C(s * 0.45, 0.8 + k * 0.6, 0), rgb(200, 40, 60)) end else f(g, V(0.75, 0.8, 0.8), C(s * 0.45, 2, 0), ROUPA, M.Fabric) end
	end
	-- corpo
	f("", V(1.9, 2.3, 1.1), C(0, 3.7, 0), ROUPA, M.Fabric)
	if menina then
		for k = 0, 3 do f("", V(0.55, 2 + k * 0.55, 2 + k * 0.55), C(0, 3 - k * 0.45, 0) * DE_PE, k % 2 == 0 and ROUPA or rgb(120, 14, 34), M.Fabric, CIL) end
		f("", V(0.2, 3.9, 3.9), C(0, 1.45, 0) * DE_PE, RENDA, M.Fabric, CIL)
		f("", V(1.5, 2, 0.1), C(0, 3.4, -0.62), RENDA, M.Fabric)
		f("", V(2.1, 0.4, 1.3), C(0, 3, 0), PRETO, M.Fabric)
	else
		f("", V(0.7, 1.9, 0.1), C(0, 3.9, -0.58), RENDA, M.Fabric)
		for _, s in { -1, 1 } do f("", V(0.6, 0.45, 0.2), C(s * 0.35, 4.6, -0.66) * A(0, 0, s * 0.25), VERM, M.Fabric) f("", V(0.28, 2.3, 0.14), C(s * 0.62, 3.7, -0.58), rgb(90, 60, 40), M.Fabric) end
		for k = 0, 2 do f("", V(0.2, 0.2, 0.2), C(0, 4.1 - k * 0.5, -0.66), PRETO, nil, BOLA) end
	end
	-- remendos costurados
	f("", V(0.7, 0.6, 0.08), C(0.45, 3.1, -0.6) * A(0, 0, 0.2), rgb(120, 110, 60), M.Fabric)

	-- cabeça
	local K = "Cabeca"
	f(K, V(2.5, 2.5, 2.4), C(0, 6.2, 0), LOUCA, nil, BOLA)
	for _, s in { -1, 1 } do
		f(K, V(0.78, 0.86, 0.4), C(s * 0.55, 6.35, -0.98), PRETO, nil, BOLA) -- olhos fundos
		f(K, V(0.34, 0.34, 0.2), C(s * 0.55, 6.35, -1.18), VERM, M.Neon, BOLA)
		f(K, V(0.8, 0.14, 0.15), C(s * 0.55, 6.95, -1.02) * A(0, 0, s * 0.35), PRETO) -- sobrancelhas bravas
		f(K, V(0.5, 0.4, 0.2), C(s * 0.85, 5.85, -0.88) * A(0, s * -0.7, 0), rgb(240, 130, 140), nil, BOLA) -- bochechas
		f(K, V(0.5, 0.12, 0.14), C(s * 0.62, 5.72, -1) * A(0, s * -0.5, s * 0.7), PRETO) -- canto do sorriso
	end
	f(K, V(1.1, 0.42, 0.2), C(0, 5.52, -1.02), rgb(60, 6, 14))
	for i = -2, 2 do f(K, V(0.16, 0.34, 0.14), C(i * 0.21, 5.54, -1.14), rgb(250, 246, 225)) end
	for i, q in { { 0.75, 7, 0.5 }, { 0.95, 6.75, -0.4 }, { 0.82, 6.6, 0.6 } } do f(K, V(0.06, 0.45, 0.1), C(q[1], q[2], -0.82 + i * 0.05) * A(0, -0.6, q[3]), rgb(70, 50, 50)) end -- rachadura
	if menina then
		f(K, V(2.7, 1.7, 2.6), C(0, 6.95, 0.2), CABELO, M.Fabric, BOLA)
		for _, s in { -1, 1 } do
			for k = 0, 4 do f(K, V(0.8 - k * 0.07, 0.8 - k * 0.07, 0.8 - k * 0.07), C(s * (1.35 + k * 0.07), 6.3 - k * 0.6, 0.1), CABELO, M.Fabric, BOLA) end
			f(K, V(0.6, 0.5, 0.4), C(s * 1.62, 3.4, 0.1), VERM, M.Fabric)
			f(K, V(1, 0.9, 0.35), C(s * 0.6, 8, 0) * A(0, 0, s * 0.45), VERM, M.Fabric) -- laço
		end
		f(K, V(0.5, 0.5, 0.5), C(0, 7.9, 0), rgb(190, 10, 30), M.Fabric, BOLA)
	else
		f(K, V(2.65, 1.5, 2.5), C(0, 7.05, 0.2), CABELO, M.Fabric, BOLA)
		for i = -2, 2 do f(K, V(0.5, 0.9, 0.4), C(i * 0.45, 7.35 - math.abs(i) * 0.1, -0.75) * A(0.5, 0, i * 0.25), CABELO, M.Fabric) end
		f(K, V(0.35, 2.2, 2.2), C(0, 8, 0.1) * A(0, 0, math.pi / 2 - 0.15), ROUPA, M.Fabric, CIL) -- boina
		f(K, V(0.4, 0.4, 0.4), C(0, 8.3, 0.1), VERM, nil, BOLA)
	end

	-- braços; o direito segura a faca
	for g, s in { BracoE = -1, BracoD = 1 } do
		f(g, V(0.8, 0.8, 0.8), C(s * 1.2, 4.5, 0), menina and RENDA or ROUPA, M.Fabric, BOLA)
		f(g, V(0.5, 0.5, 1.9), C(s * 1.25, 4.4, -0.9), menina and LOUCA or ROUPA, menina and nil or M.Fabric)
		f(g, V(0.6, 0.6, 0.6), C(s * 1.25, 4.4, -2), LOUCA, nil, BOLA)
	end
	f("BracoD", V(0.32, 1.1, 0.4), C(1.25, 4.5, -2.1), rgb(60, 34, 20), M.Wood)
	f("BracoD", V(0.36, 0.16, 0.9), C(1.25, 5.1, -2.1), rgb(150, 150, 160), M.Metal)
	f("BracoD", V(0.12, 2, 0.62), C(1.25, 6.2, -2.1), rgb(222, 228, 240), M.Metal)
	local ponta = Instance.new("WedgePart")
	ponta.Size = V(0.12, 0.8, 0.62) * e
	guardar(ponta, "BracoD", C(1.25, 7.6, -2.1), rgb(222, 228, 240), M.Metal)

	-- asas de morcego
	local PELE, OSSO = menina and rgb(92, 20, 48) or rgb(52, 34, 66), rgb(26, 18, 28)
	for g, s in { AsaE = -1, AsaD = 1 } do
		local o = B.JUNTA[g]
		local function p(x, y) return o + V(s * x, y, 0) end
		local W, T = p(1.8, 1.7), { p(5, 2.2), p(4.6, -0.5), p(3.2, -1.9), p(1.5, -2.2) }
		tri(g, W, T[1], T[2], PELE) tri(g, W, T[2], T[3], PELE) tri(g, W, T[3], T[4], PELE) tri(g, p(0, 0), W, T[4], PELE) tri(g, p(0, 0), T[4], p(0, -1.2), PELE)
		local function osso(a, b, r) f(g, V(r, r, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), OSSO) end
		osso(p(0, 0), W, 0.3)
		for i = 1, 4 do osso(W, T[i], 0.18) end
		f(g, V(0.2, 0.7, 0.2), C(W + V(0, 0.4, 0)), rgb(230, 220, 200)) -- garra
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 70, 60), 14, 1.3, lista[1][1]
	return m, lista
end
return B
