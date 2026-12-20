-- BIBLIOTECA MALDITA (ala leste da mansão) e pontos de armadilha de toda a casa. Modo de edição.
-- Rodar DEPOIS de construir_esgoto_garagem.lua. Pode repetir. As estantes do labirinto são sorteadas no jogo (MansaoBiblioteca).
local mansao = workspace.Mansao
local V, C, rgb, A, M = Vector3.new, CFrame.new, Color3.fromRGB, CFrame.Angles, Enum.Material
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local DE_PE = A(0, 0, math.pi / 2)
for _, n in { "Biblioteca", "PontosArmadilha" } do local v = mansao:FindFirstChild(n) if v then v:Destroy() end end
local bib = Instance.new("Folder") bib.Name = "Biblioteca" bib.Parent = mansao
local pai = Instance.new("Model") pai.Name = "Predio" pai.Parent = bib
local function part(nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = pai
	return p
end
local function luz(p, cor, r, b) local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = cor, r, b, p end
local X0, X1, Z0, Z1 = -374, -264, -587, -477 -- 11 x 11 casas de 10
local CX, CZ, TETO = (X0 + X1) / 2, (Z0 + Z1) / 2, 23
local TIJOLO, ESCURO, MAD, OURO = rgb(74, 58, 62), rgb(40, 35, 40), rgb(62, 40, 28), rgb(190, 150, 60)

-- terreno e árvores
workspace.Terrain:FillBlock(C(CX - 3, 17, CZ), V(124, 46, 116), M.Air)
workspace.Terrain:FillBlock(C(-319.5, 8, -473), V(12, 20, 10), M.Air)
-- o barro do terreno cobria o piso de madeira do térreo antigo
workspace.Terrain:FillBlock(C(-450, 4, -520.5), V(126, 14, 85), M.Air)
workspace.Terrain:FillBlock(C(-450, 4, -440), V(86, 14, 76), M.Air)
local dec = workspace:FindFirstChild("Decoracao")
for _, a in dec and dec:FindFirstChild("Arvores") and dec.Arvores:GetChildren() or {} do
	local p = a:GetPivot().Position
	if p.X > X0 - 14 and p.X < X1 + 12 and p.Z > Z0 - 12 and p.Z < Z1 + 8 then a:Destroy() end
end

-- porta na parede leste da capela
for _, p in mansao.Ampliacao:GetChildren() do
	if p:IsA("BasePart") and p.Name == "Parede" and math.abs(p.Position.X + 385) < 0.6 and p.Position.Y < 15 and p.Size.Z > 80 then
		local a, b, molde = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2, p
		for _, q in { { a, -546, 1, 15 }, { -538, b, 1, 15 }, { -546, -538, 11, 15 } } do
			local n = molde:Clone()
			n.Name = q[3] > 1 and "Verga" or "Parede"
			n.Size, n.Position = V(1, q[4] - q[3], q[2] - q[1]), V(-385, (q[3] + q[4]) / 2, (q[1] + q[2]) / 2)
			n.Parent = mansao.Ampliacao
		end
		p:Destroy()
	elseif p:IsA("BasePart") and (p.Name == "JanelaNova" or p.Name == "Caixilho") and p.Position.X > -386 and p.Position.Y < 15 and math.abs(p.Position.Z + 542) < 7 then p:Destroy() end
end
-- porta secreta na parede norte da garagem
for _, p in mansao.Garagem:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "Parede" and math.abs(p.Position.Z + 470) < 0.6 and p.Size.X > 80 then
		local a, b = p.Position.X - p.Size.X / 2, p.Position.X + p.Size.X / 2
		local y0, y1 = p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
		for _, q in { { a, -323, y0, y1 }, { -317, b, y0, y1 }, { -323, -317, 11, y1 } } do
			local n = p:Clone()
			n.Size, n.Position = V(q[2] - q[1], q[4] - q[3], 1), V((q[1] + q[2]) / 2, (q[3] + q[4]) / 2, -470)
			n.Parent = p.Parent
		end
		p:Destroy()
	end
end

-- piso, paredes e telhado
part("Piso", V(112, 6, 112), V(CX, -2, CZ), rgb(70, 46, 34), M.WoodPlanks)
part("Tapete", V(5, 0.1, 108), V(CX, 1.06, CZ), rgb(95, 15, 25), M.Fabric, SEM)
part("Tapete", V(108, 0.1, 5), V(CX, 1.07, -542), rgb(95, 15, 25), M.Fabric, SEM)
local H = TETO - 1
part("Parede", V(1, H, -546 - Z0 + 1), V(X0 - 0.5, 1 + H / 2, (Z0 - 1 - 546) / 2 ), TIJOLO, M.Brick)
part("Parede", V(1, H, Z1 + 538 + 1), V(X0 - 0.5, 1 + H / 2, (Z1 + 1 - 538) / 2), TIJOLO, M.Brick)
part("Verga", V(1, H - 10, 8), V(X0 - 0.5, 11 + (H - 10) / 2, -542), TIJOLO, M.Brick)
part("Parede", V(1, H, 112), V(X1 + 0.5, 1 + H / 2, CZ), TIJOLO, M.Brick)
part("Parede", V(112, H, 1), V(CX, 1 + H / 2, Z0 - 0.5), TIJOLO, M.Brick)
part("Parede", V(-323 - X0 + 1, H, 1), V((X0 - 1 - 323) / 2, 1 + H / 2, Z1 + 0.5), TIJOLO, M.Brick)
part("Parede", V(X1 + 317 + 1, H, 1), V((X1 + 1 - 317) / 2, 1 + H / 2, Z1 + 0.5), TIJOLO, M.Brick)
part("Verga", V(6, H - 10, 1), V(-320, 11 + (H - 10) / 2, Z1 + 0.5), TIJOLO, M.Brick)
part("Teto", V(112, 1, 112), V(CX, TETO + 0.5, CZ), rgb(46, 32, 26), M.WoodPlanks)
for i = 0, 4 do part("VigaTeto", V(110, 1.6, 1.4), V(CX, TETO - 0.8, Z0 + 11 + i * 22), rgb(38, 26, 20), M.Wood, SEM) end
for _, s in { -1, 1 } do -- telhado de duas águas
	part("Telhado", V(math.sqrt(57 ^ 2 + 20 ^ 2) + 2, 1, 116), C(CX + s * 28.5, TETO + 10.5, CZ) * A(0, 0, -s * math.atan2(20, 57)), rgb(34, 30, 42), M.Slate, { CanQuery = false })
	for _, z in { Z0 - 0.5, Z1 + 0.5 } do
		local w = Instance.new("WedgePart")
		w.Name, w.Anchored, w.Size, w.Color, w.Material = "Parede", true, V(1, 19, 56), TIJOLO, M.Brick
		w.CFrame = C(CX + s * 28, TETO + 10, z) * A(0, -s * math.pi / 2, 0)
		w.TopSurface, w.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		w.Parent = pai
	end
end
part("Cumeeira", V(1.6, 1.6, 118), V(CX, TETO + 21, CZ), rgb(22, 18, 26), M.Slate, SEM)
for i = 0, 6 do for _, q in { { X1 + 1.1, Z0 + 10 + i * 15, math.pi / 2 }, { X0 + 10 + i * 15, Z0 - 1.1, 0 } } do -- vitrais por fora
	part("Vitral", V(5, 12, 0.3), C(q[1], 12, q[2]) * A(0, q[3], 0), i % 2 == 0 and rgb(150, 60, 255) or rgb(255, 60, 60), M.Neon, SEM)
	part("Caixilho", V(0.4, 12.4, 0.5), C(q[1], 12, q[2]) * A(0, q[3], 0), ESCURO, M.Wood, SEM)
	part("Caixilho", V(5.4, 0.4, 0.5), C(q[1], 12, q[2]) * A(0, q[3], 0), ESCURO, M.Wood, SEM)
end end
-- prateleiras altas cheias de livros encostadas nas paredes
local rng = Random.new(1367)
local LIVROS = { rgb(120, 30, 34), rgb(34, 62, 92), rgb(40, 84, 52), rgb(112, 78, 34), rgb(76, 40, 92), rgb(150, 130, 96) }
for lado = 1, 4 do
	for k = 0, 10 do
		local t = 5 + k * 10
		if lado == 1 and k == 4 or lado == 4 and k == 5 then continue end -- portas
		local B = lado == 1 and C(X0 + 0.5, 1, Z0 + t) * A(0, -math.pi / 2, 0) or lado == 2 and C(X1 - 0.5, 1, Z0 + t) * A(0, math.pi / 2, 0)
			or lado == 3 and C(X0 + t, 1, Z0 + 0.5) * A(0, math.pi, 0) or C(X0 + t, 1, Z1 - 0.5)
		part("FundoEstante", V(9.8, 20, 0.5), B * C(0, 10, 0.2), MAD, M.Wood, SEM)
		for n = 0, 5 do part("Livro", V(9, 2.3, 0.5), B * C(0, 1.9 + n * 3.2, -0.2), LIVROS[rng:NextInteger(1, 6)], M.Fabric, SEM) end
	end
end
-- lustres
for i = 0, 2 do for j = 0, 2 do
	local x, z = X0 + 20 + i * 35, Z0 + 20 + j * 35
	local aro = part("Aro", V(0.5, 8, 8), C(x, 18.6, z) * DE_PE, ESCURO, M.Metal, SEM, CIL)
	luz(aro, rgb(255, 176, 92), 48, 1.5)
	part("Corrente", V(0.3, 4.5, 0.3), V(x, 21, z), ESCURO, M.Metal, SEM)
	for k = 0, 5 do local a = k / 6 * 6.283 part("VelaLustre", V(0.5, 1.3, 0.5), V(x + math.cos(a) * 3.5, 19.6, z + math.sin(a) * 3.5), rgb(255, 190, 90), M.Neon, SEM) end
end end

-- corredor da capela e corredor secreto da garagem
part("Piso", V(12, 6, 10), V(-379.5, -2, -542), rgb(70, 46, 34), M.WoodPlanks)
for _, s in { -1, 1 } do part("Parede", V(10.5, 10, 1), V(-379.5, 6, -542 + s * 4.5), TIJOLO, M.Brick) end
part("Teto", V(10.5, 1, 10), V(-379.5, 11.5, -542), ESCURO, M.Slate)
part("Piso", V(8, 6, 7), V(-320, -2, -473.5), rgb(60, 56, 62), M.Cobblestone)
for _, s in { -1, 1 } do part("Parede", V(1, 10, 6), V(-320 + s * 3.5, 6, -473.5), TIJOLO, M.Brick) end
part("Teto", V(8, 1, 7), V(-320, 11.5, -473.5), ESCURO, M.Slate)
local placa = part("PlacaBiblioteca", V(0.4, 2.4, 10), V(-385.8, 12.6, -542), rgb(26, 16, 14), M.Wood, SEM)
do
	local g = Instance.new("SurfaceGui") g.Face = Enum.NormalId.Left
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled, t.Font, t.TextColor3 = UDim2.fromScale(1, 1), 1, "BIBLIOTECA MALDITA", true, Enum.Font.Creepster, rgb(255, 70, 60)
	t.Parent = g g.Parent = placa
	luz(placa, rgb(255, 70, 50), 12, 1)
end

-- peça do carro no fundo da biblioteca
local pool = mansao.PontosItens:FindFirstChild("Biblioteca")
if pool then pool:Destroy() end
pool = Instance.new("Folder") pool.Name = "Biblioteca" pool.Parent = mansao.PontosItens
local function marca(pasta, pos)
	local o = Instance.new("Part")
	o.Name, o.Size, o.Position, o.Anchored, o.Transparency = "Ponto", V(1, 1, 1), pos, true, 1
	o.CanCollide, o.CanQuery, o.CanTouch = false, false, false
	o.Parent = pasta
	return o
end
for _, q in { { 11, 1 }, { 11, 6 }, { 11, 11 }, { 9, 2 } } do marca(pool, V(X0 + q[1] * 10 - 5, 2.5, Z0 + q[2] * 10 - 5)) end
task.wait()

-- ===== pontos de armadilha: lugares livres de móveis, andar por andar =====
local pa = Instance.new("Folder") pa.Name = "PontosArmadilha" pa.Parent = mansao
local evitar = { { -450, -560, 9 }, { -450, -513, 9 }, { -450, -546, 8 }, { -331, -439, 9 }, { -320, -470, 6 } }
local ent = mansao.Entrada.Position
table.insert(evitar, { ent.X, ent.Z, 14 })
local function livre(x, y, z)
	for _, e in evitar do if (x - e[1]) ^ 2 + (z - e[2]) ^ 2 < e[3] ^ 2 then return false end end
	for _, a in mansao.Armarios:GetChildren() do if (a.Position - V(x, a.Position.Y, z)).Magnitude < 7 and math.abs(a.Position.Y - y) < 9 then return false end end
	for _, p in workspace:GetPartBoundsInBox(C(x, y + 3, z), V(6.6, 4.4, 6.6)) do if p:IsA("Terrain") or p.CanCollide or p.Transparency < 1 and p.Size.Y > 1 then return false end end
	local r = workspace:Raycast(V(x, y + 2, z), V(0, -2.6, 0))
	if not r or r.Instance.Name ~= "Piso" then return false end
	for _, s in { V(3, 0, 3), V(-3, 0, 3), V(3, 0, -3), V(-3, 0, -3) } do local q = workspace:Raycast(V(x, y + 2, z) + s, V(0, -2.6, 0)) if not q or math.abs(q.Position.Y - y) > 0.3 then return false end end
	return true
end
local total, sorte = {}, Random.new(67)
local function varrer(f, y, x0, x1, z0, z1)
	local l = {}
	for x = x0, x1, 4 do for z = z0, z1, 4 do if livre(x, y, z) then table.insert(l, V(x, y, z)) end end end
	sorte:Shuffle(l)
	for i = 1, math.min(#l, 40) do marca(pa, l[i]):SetAttribute("Andar", f) end
	total[f] = #l
	task.wait()
end
for f = 1, 8 do varrer(f, 1 + 15 * (f - 1), -511, -389, -561, f <= 2 and -402 or -480) end
varrer(9, 121, -509, -391, -558, -484)
for f = 3, 8 do -- portas internas: lâmina que balança ou fio esticado
	local y = 1 + 15 * (f - 1)
	for _, d in { { -478, -543, "x" }, { -478, -498, "x" }, { -422, -543, "x" }, { -422, -498, "x" }, { -497, -520, "z" }, { -403, -520, "z" } } do
		local o = marca(pa, V(d[1], y, d[2]))
		o.Name = "PortaArmadilha"
		o:SetAttribute("Andar", f)
		o:SetAttribute("Eixo", d[3]) -- direção em que o jogador atravessa
	end
end
local s = {} for f, n in total do table.insert(s, f .. "=" .. n) end table.sort(s)
return "biblioteca " .. #pai:GetChildren() .. " peças; pontos por andar " .. table.concat(s, " ")
