-- MANSÃO, parte 3: pátio do poço, esgoto (bueiro) embaixo da casa, garagem grande e cabine do elevador.
-- Rodar depois de construir_torre.lua e construir_torre_moveis.lua; pode repetir.
local mansao = workspace.Mansao
local V, C, rgb, A = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles
local M = Enum.Material
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local BOLA, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder
local DE_PE = A(0, 0, math.pi / 2)
local rng = Random.new(4242)
for _, n in { "Patio67", "Esgoto", "Elevador" } do local o = mansao:FindFirstChild(n) if o then o:Destroy() end end
for _, f in { "Kit", "Motor" } do local p = mansao.PontosItens:FindFirstChild(f) if p then for _, o in p:GetChildren() do if o:GetAttribute("Esgoto") then o:Destroy() end end end end
local pai
local function part(nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = pai
	return p
end
local function luz(p, cor, alcance, forca) local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness = cor, alcance, forca l.Parent = p end
local function escadaDeMao(x, y0, y1, z, cor)
	local t = Instance.new("TrussPart")
	t.Name, t.Size, t.Anchored, t.Position, t.Color, t.Material, t.Parent = "EscadaPoco", V(2, math.round((y1 - y0) / 2) * 2, 2), true, V(x, (y0 + y1) / 2, z), cor, M.Metal, pai
end
local function pasta(n) local f = Instance.new("Folder") f.Name = n f.Parent = mansao return f end
local PEDRA, ESCURO, FERRO = rgb(92, 90, 96), rgb(40, 35, 40), rgb(62, 60, 66)

-- ===== pátio do poço (oeste) =====
for _, d in workspace.Decoracao:GetDescendants() do
	if d:IsA("BasePart") and d.Position.X > -590 and d.Position.X < -515 and d.Position.Z > -600 and d.Position.Z < -470 then d:Destroy() end
end
workspace.Terrain:FillBlock(C(-547, 37, -521), V(66, 90, 82), M.Air)
pai = pasta("Patio67")
local PX, PZ = -548, -523 -- centro do poço
part("Piso", V(26, 1, 80), V(-566, 0.5, -521), PEDRA, M.Cobblestone) part("Piso", V(30, 1, 80), V(-530, 0.5, -521), PEDRA, M.Cobblestone)
part("Piso", V(8, 1, 34), V(PX, 0.5, -544), PEDRA, M.Cobblestone) part("Piso", V(8, 1, 38), V(PX, 0.5, -500), PEDRA, M.Cobblestone)
part("Parede", V(1.5, 16, 80), V(-579, 8, -521), PEDRA, M.Cobblestone) part("Parede", V(64, 16, 1.5), V(-547, 8, -561), PEDRA, M.Cobblestone) part("Parede", V(64, 16, 1.5), V(-547, 8, -481), PEDRA, M.Cobblestone)
for i = 0, 11 do -- boca redonda do poço
	local a = i / 12 * math.pi * 2
	part("BocaPoco", V(3.1, 3, 1.2), C(PX + math.cos(a) * 5.4, 2.5, PZ + math.sin(a) * 5.4) * A(0, -a + math.pi / 2, 0), i % 2 == 0 and PEDRA or rgb(78, 76, 84), M.Cobblestone)
end
for _, s in { -1, 1 } do
	part("PostePoco", V(0.9, 12, 0.9), V(PX + s * 5.8, 7, PZ), rgb(74, 50, 34), M.Wood)
	part("TelhadoPoco", V(8.5, 0.5, 11), C(PX + s * 3.5, 14, PZ) * A(0, 0, -s * 0.6), rgb(50, 34, 40), M.WoodPlanks)
end
part("EixoPoco", V(12, 0.7, 0.7), V(PX, 10.5, PZ), rgb(90, 62, 40), M.Wood, SEM, CIL)
part("CordaPoco", V(0.2, 8, 0.2), V(PX, 6.5, PZ), rgb(170, 140, 95), M.Fabric, SEM)
part("Balde", V(1.8, 1.8, 1.8), C(PX, 2.6, PZ) * DE_PE, rgb(95, 66, 42), M.Wood, SEM, CIL)
local aviso = part("PlacaPoco", V(7, 3, 0.3), C(-540, 5, -512) * A(0, -math.pi / 2, 0), rgb(78, 54, 36), M.WoodPlanks, SEM)
part("PlacaPoco", V(0.5, 4, 0.5), V(-540, 2, -512), rgb(60, 42, 28), M.Wood, SEM)
for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
	local g = Instance.new("SurfaceGui") g.Face = face
	local t = Instance.new("TextLabel") t.Size, t.BackgroundTransparency, t.Text, t.TextScaled, t.Font, t.TextColor3 = UDim2.fromScale(1, 1), 1, "NÃO PULE NO POÇO!", true, Enum.Font.Creepster, rgb(255, 60, 50)
	t.Parent = g g.Parent = aviso
end
for _, p in { { -572, -552 }, { -570, -490 }, { -525, -488 }, { -560, -535 } } do
	local e = rng:NextNumber(0.8, 1.2)
	part("ArvoreMorta", V(1.6, 17 * e, 1.6), C(p[1], 8 * e, p[2]) * A(0.08, 0, 0.1), rgb(34, 28, 30), M.Wood)
	for k = 1, 4 do part("Galho", V(0.6, 7, 0.6), C(p[1], (8 + k * 1.8) * e, p[2]) * A(0, k * 1.7, 0) * A(0, 0, 0.9) * C(0, 3, 0), rgb(34, 28, 30), M.Wood, SEM) end
end
for _, z in { -555, -487 } do luz(part("Lampiao", V(1, 1.4, 1), V(-519, 8, z), rgb(110, 255, 190), M.Neon, SEM), rgb(110, 255, 190), 34, 1.2) end

-- ===== esgoto: grade de casas de 7 studs =====
local esg = pasta("Esgoto")
pai = Instance.new("Model") pai.Name = "Tuneis" pai.Parent = esg
local X0, Z0, T, BY, TY = -562, -565, 7, -45, -32
local livre = {}
local function chave(i, j) return i * 100 + j end
local function ret(i0, i1, j0, j1) for i = i0, i1 do for j = j0, j1 do livre[chave(i, j)] = true end end end
ret(15, 16, 0, 4) -- elevador
ret(1, 33, 5, 6) ret(32, 33, 5, 18) ret(8, 33, 17, 18) ret(8, 9, 5, 18) ret(20, 21, 7, 16)
ret(6, 7, 17, 18) ret(0, 5, 14, 20) -- toca da mãe
local NICHOS = { { 5, 4 }, { 12, 4 }, { 24, 4 }, { 29, 4 }, { 12, 19 }, { 17, 19 }, { 24, 19 }, { 29, 19 }, { 34, 12 }, { 7, 11 }, { 22, 12 } }
for _, n in NICHOS do livre[chave(n[1], n[2])] = true end
local FUROS = { { 1, 2, 5, 6 }, { 32, 33, 17, 18 } } -- sob o poço e sob o bueiro da garagem
local function ehFuro(i, j) for _, f in FUROS do if i >= f[1] and i <= f[2] and j >= f[3] and j <= f[4] then return true end end return false end
for j = 0, 20 do -- pisos e tetos em faixas
	for _, teto in { false, true } do
		local ini
		for i = 0, 36 do
			local ok = livre[chave(i, j)] and not (teto and ehFuro(i, j))
			if ok and not ini then ini = i
			elseif not ok and ini then
				local x, z, sx = X0 + (ini + i) * T / 2, Z0 + (j + 0.5) * T, (i - ini) * T
				part(teto and "Teto" or "Piso", V(sx, 1, T), V(x, teto and TY + 0.5 or BY - 0.5, z), teto and rgb(60, 62, 60) or rgb(74, 78, 70), teto and M.Concrete or M.Cobblestone)
				if not teto then workspace.Terrain:FillBlock(C(x, (BY + TY) / 2, z), V(sx + 8, TY - BY + 8, T + 8), M.Air) end
				ini = nil
			end
		end
	end
	if j % 6 == 5 then task.wait() end
end
local function muro(cx, cz, sx, sz) part("Parede", V(sx, TY - BY, sz), V(cx, (TY + BY) / 2, cz), rgb(82, 84, 80), M.Brick) end
for j = 0, 21 do -- muros ao longo de X
	local ini
	for i = 0, 36 do
		local m = (livre[chave(i, j)] or false) ~= (livre[chave(i, j - 1)] or false) and not (j == 0 and (i == 15 or i == 16))
		if m and not ini then ini = i elseif not m and ini then muro(X0 + (ini + i) * T / 2, Z0 + j * T, (i - ini) * T + 1, 1) ini = nil end
	end
end
for i = 0, 36 do -- muros ao longo de Z
	local ini
	for j = 0, 22 do
		local m = (livre[chave(i, j)] or false) ~= (livre[chave(i - 1, j)] or false)
		if m and not ini then ini = j elseif not m and ini then muro(X0 + i * T, Z0 + (ini + j) * T / 2, 1, (j - ini) * T + 1) ini = nil end
	end
end
task.wait()
local function cel(i, j) return X0 + (i + 0.5) * T, Z0 + (j + 0.5) * T end
for _, r in { { -440, -523, 216, 4.5 }, { -331, -481, 4.5, 76 }, { -418, -439, 160, 4.5 }, { -499, -481, 4.5, 76 }, { -415, -481, 4.5, 70 } } do -- canal de gosma
	part("Canal", V(r[3], 0.25, r[4]), V(r[1], BY + 0.1, r[2]), rgb(70, 190, 50), M.Neon, SEM).Transparency = 0.35
end
for i = 4, 30, 5 do -- arcos
	local x = X0 + i * T
	for _, z in { -523, -439 } do if z == -523 or i >= 10 then
		for _, s in { -1, 1 } do part("Pilastra", V(1.6, 13, 1), V(x, -38.5, z + s * 6.4), rgb(66, 66, 64), M.Concrete, { CastShadow = false }) end
		part("Arco", V(1.6, 1.4, 14), V(x, TY - 0.7, z), rgb(66, 66, 64), M.Concrete, SEM)
	end end
end
part("Cano", V(215, 1.6, 1.6), V(-440, -34, -517.5), rgb(110, 66, 44), M.CorrodedMetal, SEM, CIL) part("Cano", V(170, 1.6, 1.6), V(-415, -34, -444.5), rgb(110, 66, 44), M.CorrodedMetal, SEM, CIL)
for n, p in { { 4, 5 }, { 10, 6 }, { 16, 3 }, { 18, 5 }, { 26, 6 }, { 32, 6 }, { 33, 13 }, { 27, 18 }, { 18, 17 }, { 12, 18 }, { 9, 14 }, { 20, 12 } } do
	local x, z = cel(p[1], p[2])
	local cor = n % 3 == 0 and rgb(255, 90, 60) or rgb(150, 255, 120)
	luz(part("LampEsgoto", V(1.6, 0.4, 1.6), V(x, TY - 0.3, z), cor, M.Neon, SEM), cor, 24, 0.9)
end
local nichos = Instance.new("Folder") nichos.Name = "Nichos" nichos.Parent = esg
for _, n in NICHOS do -- nicho de luz azul: lugar seguro por alguns segundos
	local x, z = cel(n[1], n[2])
	luz(part("LuzNicho", V(3, 0.3, 3), V(x, TY - 0.3, z), rgb(80, 170, 255), M.Neon, SEM), rgb(80, 170, 255), 14, 1.4)
	local zona = part("Nicho", V(7, 13, 7), V(x, -38.5, z), rgb(80, 170, 255), nil, SEM)
	zona.Transparency = 1
	zona.Parent = nichos
end
for n = 1, 26 do -- sujeira e ossos
	local i = rng:NextInteger(8, 31)
	local x, z = cel(i, rng:NextNumber() < 0.5 and 5 or 18)
	z += rng:NextNumber(-2, 2)
	if n % 2 == 0 then part("Osso", V(0.4, 0.4, 2.4), C(x, BY + 0.2, z) * A(0, rng:NextNumber(0, 6), 0), rgb(225, 220, 200), nil, SEM)
	else part("Lixo", V(rng:NextNumber(1, 2.4), 1, rng:NextNumber(1, 2.4)), C(x, BY + 0.4, z) * A(0, rng:NextNumber(0, 6), 0.1), rgb(64, 60, 48), M.Fabric, SEM) end
end
-- toca da Mãe do Esgoto: ninho, ovos e o motor no fundo
for i = 0, 15 do local a = i / 16 * 6.283 part("Ninho", V(5, 2, 2), C(-541 + math.cos(a) * 9, BY + 0.7, -441.5 + math.sin(a) * 9) * A(0, -a + math.pi / 2, rng:NextNumber(-0.2, 0.2)), rgb(70, 52, 36), M.Wood, SEM) end
for i = 1, 9 do local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(11, 17) part("OvoEsgoto", V(2, 2.8, 2), V(-541 + math.cos(a) * r, BY + 1.3, -441.5 + math.sin(a) * r), rgb(150, 220, 90), M.Neon, SEM, BOLA).Transparency = 0.25 end
luz(part("LuzToca", V(4, 0.3, 4), V(-541, TY - 0.3, -441.5), rgb(160, 255, 90), M.Neon, SEM), rgb(160, 255, 90), 46, 1.4)
part("PedestalMotor", V(6, 2, 6), V(-557, BY + 1, -441.5), FERRO, M.DiamondPlate)
-- descidas: poço e bueiro
local function descida(cx, cz, r, topo, cor, mat)
	workspace.Terrain:FillBlock(C(cx, (TY + topo) / 2, cz), V(r * 2 + 8, topo - TY + 4, r * 2 + 8), M.Air)
	local h, cy = topo - TY, (topo + TY) / 2
	for _, s in { -1, 1 } do
		part("Parede", V(1, h, r * 2 + 2), V(cx + s * (r + 0.5), cy, cz), cor, mat) part("Parede", V(r * 2 + 2, h, 1), V(cx, cy, cz + s * (r + 0.5)), cor, mat)
		part("Teto", V(14, 1, 7 - r), V(cx, TY + 0.5, cz + s * (7 + r) / 2), cor, mat) part("Teto", V(7 - r, 1, r * 2), V(cx + s * (7 + r) / 2, TY + 0.5, cz), cor, mat)
	end
end
descida(PX, PZ, 4, 0.1, PEDRA, M.Cobblestone)
escadaDeMao(PX - 2.8, BY, 5, PZ, FERRO)
local BX, BZ = -331, -439
descida(BX, BZ, 3, 0.1, FERRO, M.Concrete)
escadaDeMao(BX + 1.9, BY, 1, BZ, FERRO)
-- rota e pontos do esgoto
local rotaE = Instance.new("Folder") rotaE.Name = "Rota" rotaE.Parent = esg
local function no(id, x, z, liga)
	local p = Instance.new("Part") p.Name, p.Size, p.Position, p.Anchored, p.Transparency = id, V(1, 1, 1), V(x, BY + 3, z), true, 1
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false p:SetAttribute("Liga", liga) p.Parent = rotaE
end
no("A1", -530, -523, "A2") no("A2", -499, -523, "A3,E1") no("A3", -450, -523, "A4") no("A4", -415, -523, "A5,G1") no("A5", -331, -523, "C1")
no("C1", -331, -481, "D5") no("D5", -331, -439, "D4") no("D4", -415, -439, "D3,G1") no("D3", -499, -439, "E1") no("E1", -499, -481, "") no("G1", -415, -481, "")
local function ponto(nome, x, y, z)
	local f = mansao.PontosItens:FindFirstChild(nome)
	if not f then f = Instance.new("Folder") f.Name = nome f.Parent = mansao.PontosItens end
	local o = Instance.new("Part") o.Name, o.Size, o.Position, o.Anchored, o.Transparency = "Ponto", V(1, 1, 1), V(x, y, z), true, 1
	o.CanCollide, o.CanQuery, o.CanTouch = false, false, false o:SetAttribute("Esgoto", true) o.Parent = f
end
ponto("Motor", -557, BY + 3.6, -441.5)
for _, n in { { 24, 4 }, { 34, 12 }, { 17, 19 } } do local x, z = cel(n[1], n[2]) ponto("Kit", x, BY + 1.5, z) end
task.wait()

-- ===== garagem grande =====
local gar = mansao.Garagem
for _, d in gar:GetChildren() do d:Destroy() end
for _, f in { mansao.Moveis.Exterior, workspace.Decoracao } do for _, d in f:GetDescendants() do
	if d:IsA("BasePart") and d.Position.X > -404 and d.Position.X < -240 and d.Position.Z > -480 and d.Position.Z < -398 and d.Position.Y > 2 then d:Destroy() end
end end
pai = gar
workspace.Terrain:FillBlock(C(-360, 9, -437), V(92, 30, 70), M.Air)
local CIM, GX1, GZ0, GZ1, GH = rgb(98, 98, 102), -316, -470.4, -404, 18
part("PisoGaragem", V(70.5, 1, 66.4), V(-369.25, 0.5, -437.2), CIM, M.Concrete) part("PisoGaragem", V(12, 1, 66.4), V(-322, 0.5, -437.2), CIM, M.Concrete)
part("PisoGaragem", V(6, 1, 28.4), V(BX, 0.5, -456.2), CIM, M.Concrete) part("PisoGaragem", V(6, 1, 32), V(BX, 0.5, -420), CIM, M.Concrete)
local TG, TGM = rgb(120, 84, 66), M.Brick
part("Parede", V(88.5, GH, 1), V(-360.25, 1 + GH / 2, GZ0), TG, TGM) part("Parede", V(88.5, GH, 1), V(-360.25, 1 + GH / 2, GZ1), TG, TGM)
part("Parede", V(1, GH, 34.4), V(GX1, 1 + GH / 2, -453.2), TG, TGM) part("Parede", V(1, GH, 10), V(GX1, 1 + GH / 2, -409), TG, TGM) part("Verga", V(1, GH - 13, 22), V(GX1, 14 + (GH - 13) / 2, -425), TG, TGM)
part("Parede", V(0.6, 3.5, 66), V(-404.2, 17.2, -437), TG, TGM)
part("Teto", V(91, 1, 69), V(-360, 1.5 + GH, -437.2), rgb(70, 66, 74), M.CorrodedMetal)
part("LetreiroBase", V(0.5, 4, 20), V(GX1 + 0.9, 17, -425), rgb(24, 20, 26), M.Metal, SEM)
for i = 0, 5 do part("VigaTeto", V(1, 1.2, 66), V(-396 + i * 15, GH, -437.2), FERRO, M.Metal, SEM) end
for _, p in { { -385, -455 }, { -385, -420 }, { -352, -425 }, { -352, -458 }, { -325, -437 } } do luz(part("LampGaragem", V(6, 0.4, 1.4), V(p[1], GH - 0.6, p[2]), rgb(255, 235, 190), M.Neon, SEM), rgb(255, 225, 170), 42, 1.7) end
part("Elevacar", V(26, 0.3, 14), V(-365, 1.1, -425), rgb(60, 62, 70), M.DiamondPlate) -- piso onde o carro é montado
for _, s in { -1, 1 } do part("Faixa", V(26, 0.1, 0.8), V(-365, 1.32, -425 + s * 6.6), rgb(255, 200, 30), M.Neon, SEM) part("FaixaChao", V(22, 0.1, 0.6), V(-334, 1.06, -425 + s * 8), rgb(230, 190, 40), nil, SEM) end
part("Bancada", V(22, 3.4, 3.5), V(-380, 2.7, -468), rgb(95, 64, 40), M.WoodPlanks) part("PainelFerramentas", V(22, 6, 0.4), V(-380, 9, -469.7), rgb(60, 45, 34), M.Wood, SEM)
for i = 0, 8 do part("Ferramenta", V(0.5, rng:NextNumber(1.6, 3.6), 0.4), C(-389 + i * 2.3, 9, -469.3) * A(0, 0, rng:NextNumber(-0.3, 0.3)), i % 2 == 0 and rgb(170, 172, 180) or rgb(190, 50, 40), M.Metal, SEM) end
for i = 0, 2 do for j = 0, 2 - i do part("Pneus", V(1.6, 4, 4), C(-400 + j * 4.2 + i * 2.1, 3 + i * 3.4, -408) * A(0, math.pi / 2, 0), rgb(24, 24, 26), M.Rubber, nil, CIL) end end
for i, p in { { -349, -466 }, { -345, -467 }, { -347, -463 }, { -320, -408 }, { -324, -408 } } do part("Tambor", V(4.2, 3, 3), C(p[1], 3.1, p[2]) * DE_PE, i % 2 == 0 and rgb(170, 50, 40) or rgb(50, 90, 140), M.Metal, nil, CIL) end
for i = 0, 2 do
	part("EstanteGaragem", V(14, 0.4, 3), V(-334, 3 + i * 3.4, -468), FERRO, M.Metal)
	for q = 0, 3 do part("CaixaGaragem", V(2.2, 1.8, 2), V(-339 + q * 3.2, 4.1 + i * 3.4, -468), Color3.fromHSV(0.08, 0.4, rng:NextNumber(0.3, 0.6)), M.WoodPlanks, SEM) end
end
do -- caminhonete velha coberta de poeira, só enfeite
	local B = C(-384, 1, -447)
	local cor = rgb(94, 104, 84)
	part("CarroVelho", V(16, 3, 7), B * C(0, 3.2, 0), cor, M.CorrodedMetal) part("CarroVelho", V(6, 3.6, 6.6), B * C(2, 6.4, 0), cor, M.CorrodedMetal) part("VidroVelho", V(0.3, 2.4, 5.6), B * C(5.1, 6.5, 0), rgb(120, 140, 150), M.Glass, SEM)
	for _, x in { -5, 5 } do for _, s in { -1, 1 } do part("PneuVelho", V(1, 3.4, 3.4), B * C(x, 1.7, s * 3.4) * A(0, math.pi / 2, 0), rgb(26, 26, 28), M.Rubber, SEM, CIL) end end
end
for i = 0, 3 do part("BordaBueiro", V(i % 2 == 0 and 8 or 1, 0.2, i % 2 == 0 and 1 or 6), V(BX + (i == 1 and 3.5 or i == 3 and -3.5 or 0), 1.1, BZ + (i == 0 and 3.5 or i == 2 and -3.5 or 0)), rgb(230, 190, 40), M.Metal, SEM) end
part("MolduraQuadro", V(0.3, 10.8, 17.8), V(-403.8, 8.5, -428), rgb(96, 66, 40), M.Wood, SEM) part("QuadroPecas", V(0.4, 10, 17), V(-403.5, 8.5, -428), rgb(24, 40, 34), M.Slate, SEM)
part("Rampa", V(60, 1, 20), V(-285, 1.65, -425), rgb(60, 60, 64), M.Asphalt)
for i = 0, 5 do part("FaixaRua", V(5, 0.1, 0.8), V(-310 + i * 10, 2.2, -425), rgb(235, 225, 160), nil, SEM) end
part("SaidaGaragem", V(6, 10, 20), V(-300, 7, -425), rgb(60, 255, 120), M.Neon, { Transparency = 1, CanCollide = false, CanQuery = false })
local fus = mansao.PontosItens.Fusivel:GetChildren()
for i, p in { { -398, 2, -452 }, { -343, 2, -463 }, { -380, 5, -467.5 }, { -396, 2, -413 } } do fus[i].Position = V(p[1], p[2], p[3]) end
for _, c in mansao.PontosItens.Caixa:GetChildren() do if c.Position.X > -380 and c.Position.Y < 5 then c.Position = V(-322, 2, -460) end end

-- ===== elevador: cabine e portas de cada parada =====
local el = pasta("Elevador")
pai = Instance.new("Model") pai.Name = "Cabine" pai.Parent = el
local cx, cz = -450, -571.6
local piso = part("PisoCabine", V(11.6, 0.8, 11.4), V(cx, 0.6, cz), rgb(120, 30, 40), M.Carpet)
part("TetoCabine", V(11.6, 0.6, 11.4), V(cx, 11.3, cz), FERRO, M.Metal)
for _, s in { -1, 1 } do
	part("LadoCabine", V(0.5, 10, 11.4), V(cx + s * 5.5, 6, cz), rgb(92, 62, 40), M.Wood)
	part("Filete", V(0.6, 0.4, 11), V(cx + s * 5.2, 4, cz), rgb(200, 160, 70), M.Metal, SEM)
end
part("FundoCabine", V(11, 10, 0.5), V(cx, 6, cz - 5.4), rgb(120, 130, 145), M.Glass, { Reflectance = 0.35 })
luz(part("LuzCabine", V(4, 0.2, 4), V(cx, 10.9, cz), rgb(255, 225, 160), M.Neon, SEM), rgb(255, 215, 150), 18, 1.2)
pai.PrimaryPart = piso
for _, p in pai:GetChildren() do if p ~= piso then local w = Instance.new("WeldConstraint") w.Part0, w.Part1, w.Parent = piso, p, p p.Massless = true end end
pai.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local portas = Instance.new("Folder") portas.Name = "Portas" portas.Parent = el
pai = portas
for n = 0, 8 do
	local y = n == 0 and BY or 1 + 15 * (n - 1)
	local p = part("Porta" .. n, V(10, 10, 0.4), V(cx, y + 5, -565 + (n % 2 == 0 and -0.15 or 0.1)), rgb(140, 112, 58), M.DiamondPlate)
	p:SetAttribute("Andar", n) p:SetAttribute("Y", y)
	local b = part("Botao" .. n, V(0.8, 1.4, 0.3), V(cx + 6.4, y + 4.5, -564.3), rgb(255, 60, 50), M.Neon, SEM)
	if n == 0 then b.Position = V(cx + 6.4, y + 4.5, -560) b.Size = V(0.3, 1.4, 0.8) end
end
