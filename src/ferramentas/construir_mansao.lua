-- Aumenta a Mansão do 67 (modo de edição): ala norte com 2 andares, 2º andar na casa velha, escadaria,
-- salas temáticas, torres e a Rota dos monstros. Pode rodar de novo: apaga o que ele mesmo fez antes.
local mansao = workspace.Mansao
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rng = Random.new(67)
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false }
local TIJOLO, MADEIRA, ESCURO, VINHO, OURO = rgb(70, 60, 70), rgb(60, 40, 30), rgb(40, 35, 40), rgb(95, 15, 25), rgb(190, 150, 60)
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local DE_PE = CFrame.Angles(0, 0, math.pi / 2)

-- limpeza do que este script criou antes
for _, d in mansao:GetDescendants() do if d:GetAttribute("Novo") then d:Destroy() end end
for _, nome in { "Ampliacao", "Rota" } do local o = mansao:FindFirstChild(nome) if o then o:Destroy() end end
if not mansao:GetAttribute("Ampliada") then -- mexe na casa velha uma vez só
	mansao:SetAttribute("Ampliada", true)
	for _, d in mansao:GetChildren() do
		if d:IsA("BasePart") then
			if d.Name == "Telhado" or d.Name:find("^Torre") or d.Name == "JanelaTorre" then d.Position += V(0, 15, 0) end
			if d.Name == "Parede" and math.abs(d.Position.Z + 475) < 0.6 and d.Size.X > 80 then d:Destroy() end -- fundo: agora tem portas
		end
	end
end
for _, d in mansao.Moveis.Exterior:GetDescendants() do -- árvores onde agora é casa
	if d:IsA("BasePart") and d.Position.X > -528 and d.Position.X < -372 and d.Position.Z < -474 then d:Destroy() end
end
workspace.Terrain:FillBlock(C(-450, 12, -520.5), V(128, 24, 88), M.Air)

local casa = Instance.new("Folder") casa.Name = "Ampliacao"
local rota = Instance.new("Folder") rota.Name = "Rota"
local function part(nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = casa
	return p
end
local function novo(o, pai) o:SetAttribute("Novo", true) o.Parent = pai return o end

local CHAO = { 1, 16 } -- nível do piso de cada andar
local ALT = 14
-- parede reta com vãos de porta. eixo "x": corre em X com Z fixo; eixo "z": corre em Z com X fixo
local function parede(eixo, fixo, de, ate, andar, portas)
	local y = CHAO[andar]
	local function peca(a, b, y0, y1, nome)
		if b - a < 0.05 then return end
		local m, t, alt, cy = (a + b) / 2, b - a, y1 - y0, (y0 + y1) / 2
		part(nome, eixo == "x" and V(t, alt, 1) or V(1, alt, t), eixo == "x" and V(m, cy, fixo) or V(fixo, cy, m), TIJOLO, M.Brick)
	end
	table.sort(portas, function(a, b) return a[1] < b[1] end)
	local cur = de
	for _, p in portas do
		local w = (p[2] or 8) / 2
		peca(cur, p[1] - w, y, y + ALT, "Parede")
		peca(p[1] - w, p[1] + w, y + 10, y + ALT, "Verga")
		cur = p[1] + w
	end
	peca(cur, ate, y, y + ALT, "Parede")
end

-- ===== pisos e tetos =====
local X0, X1, Z0, Z1 = -515, -385, -565, -475.5
part("Piso", V(130, 1, 89.5), V(-450, 0.5, (Z0 + Z1) / 2), MADEIRA, M.WoodPlanks)
-- piso do 2º andar com buraco da escada (x -458..-442, z -546..-510)
for _, x in { -486.5, -413.5 } do part("Piso", V(57, 1, 89.5), V(x, 15.5, (Z0 + Z1) / 2), ESCURO, M.WoodPlanks) end
part("Piso", V(16, 1, 34.5), V(-450, 15.5, -492.75), ESCURO, M.WoodPlanks)
part("Piso", V(16, 1, 19), V(-450, 15.5, -555.5), ESCURO, M.WoodPlanks)
part("TetoAla", V(132, 1, 92), V(-450, 30.5, -520), ESCURO, M.Slate)
part("TetoCasa", V(92, 1, 72), V(-450, 30.5, -440), ESCURO, M.WoodPlanks)

-- ===== paredes =====
for a = 1, 2 do
	parede("z", X0, Z0, -476.5, a, {})
	parede("z", X1, Z0, -476.5, a, {})
	parede("x", Z0, X0, X1, a, {})
	parede("x", -477, X0, -495, a, {})
	parede("x", -477, -405, X1, a, {})
	for _, x in { -478, -422 } do parede("z", x, Z0, -475.5, a, { { -498 }, { -543 } }) end
	parede("x", -520, X0, -478, a, { { -497 } })
	parede("x", -520, -422, X1, a, { { -403 } })
end
parede("x", -475, -495, -405, 1, { { -481.5, 6 }, { -430 } })
parede("x", -475, -495, -405, 2, { { -481.5 }, { -450 }, { -420 } })
-- 2º andar em cima da casa velha
parede("x", -405, -495, -405, 2, {})
parede("z", -495, -475, -405, 2, {})
parede("z", -405, -475, -405, 2, {})
for _, x in { -465, -435 } do parede("z", x, -475, -405, 2, { { -457 }, { -423 } }) end
parede("x", -440, -495, -405, 2, { { -480 }, { -450 }, { -420 } })

-- ===== escadaria =====
local base, topo = V(-450, 1, -513), V(-450, 16, -546)
local dir = topo - base
local inclinada = CFrame.lookAt((base + topo) / 2, topo)
part("Rampa", V(14, 1, dir.Magnitude), inclinada * C(0, -0.5, 0), ESCURO, M.Wood)
for i = 0, 14 do
	local z = base.Z + dir.Z * (i + 0.5) / 15
	part("Degrau", V(14, 1, 2.2), V(-450, 1 + i + 0.35, z), MADEIRA, M.WoodPlanks, SEM)
	part("Tapete", V(6, 0.12, 2.2), V(-450, 1 + i + 0.92, z), VINHO, M.Fabric, SEM)
end
for _, s in { -1, 1 } do
	part("Corrimao", V(0.6, 0.6, dir.Magnitude), inclinada * C(s * 7.3, 3.6, 0), OURO, M.Metal)
	part("GuardaCorpo", V(0.5, 3.4, 36), V(-450 + s * 8.3, 17.7, -528), rgb(50, 32, 24), M.Wood)
end
part("GuardaCorpo", V(17, 3.4, 0.5), V(-450, 17.7, -509.8), rgb(50, 32, 24), M.Wood)

-- ===== luzes, armários, fichas e itens =====
local function vela(x, y, z)
	novo(part("Vela", V(0.5, 1.6, 0.5), V(x, y, z), rgb(235, 225, 200)), mansao.Velas)
	local f = novo(part("Chama", V(0.4, 0.6, 0.4), V(x, y + 1.1, z), rgb(255, 170, 60), M.Neon, SEM), mansao.Velas)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = rgb(255, 150, 60), 20, 1.1
	l.Parent = f
end
local function ponto(pai, x, z, andar)
	local o = pai:FindFirstChildWhichIsA("BasePart"):Clone()
	o.Position = V(x, CHAO[andar] + 1.5, z)
	novo(o, pai)
end
local modelos = mansao.Armarios:GetChildren()
local function armario(x, z, andar)
	local mold
	for _, a in modelos do if (a.Position.X < -450) == (x < -450) then mold = a end end -- mesmo lado = mesma frente
	local o = mold:Clone()
	o.Position = V(x, mold.Position.Y + CHAO[andar] - 1, z)
	novo(o, mansao.Armarios)
end

-- ===== móveis =====
local function estante(x, y, z, giro)
	local B = C(x, y, z) * CFrame.Angles(0, giro, 0)
	part("Estante", V(9, 10, 1.8), B * C(0, 5, 0), rgb(52, 34, 24), M.Wood)
	for n = 0, 3 do for k = 0, 8 do
		part("Livro", V(0.8, rng:NextNumber(1.2, 1.8), 0.5), B * C(-4 + k, 1.6 + n * 2.4, -0.95), Color3.fromHSV(rng:NextNumber(), 0.6, 0.45), nil, SEM)
	end end
end
local function cadeira(x, y, z, giro)
	local B = C(x, y, z) * CFrame.Angles(0, giro, 0)
	part("Cadeira", V(2, 0.4, 2), B * C(0, 2, 0), rgb(70, 45, 30), M.Wood, SEM)
	part("Encosto", V(2, 3.4, 0.3), B * C(0, 3.7, 0.9), rgb(70, 45, 30), M.Wood, SEM)
	for _, a in { -0.8, 0.8 } do for _, b in { -0.8, 0.8 } do part("Pe", V(0.25, 2, 0.25), B * C(a, 1, b), rgb(50, 32, 22), M.Wood, SEM) end end
end
local function quadro(x, y, z, face) -- retrato com olhos vermelhos
	local B = CFrame.lookAt(V(x, y, z), V(x, y, z) + face)
	part("Moldura", V(4.4, 5.6, 0.3), B, OURO, M.Metal, SEM)
	part("Tela", V(3.6, 4.8, 0.3), B * C(0, 0, -0.1), rgb(28, 24, 34), nil, SEM)
	part("Rosto", V(1.8, 2.2, 0.2), B * C(0, 0.3, -0.25), rgb(150, 150, 165), nil, SEM)
	for _, s in { -0.4, 0.4 } do part("OlhoQuadro", V(0.35, 0.25, 0.1), B * C(s, 0.6, -0.4), rgb(255, 20, 20), M.Neon, SEM) end
end
local function lustre(x, teto, z)
	part("Corrente", V(0.2, 4, 0.2), V(x, teto - 2, z), rgb(40, 40, 44), M.Metal, SEM)
	part("Aro", V(0.5, 6, 6), C(x, teto - 4, z) * DE_PE, OURO, M.Metal, SEM, CIL)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		part("VelaLustre", V(0.4, 1, 0.4), V(x + math.cos(a) * 2.7, teto - 3.3, z + math.sin(a) * 2.7), rgb(255, 180, 80), M.Neon, SEM)
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = rgb(255, 150, 70), 34, 1.2
	l.Parent = part("LuzLustre", V(0.4, 0.4, 0.4), V(x, teto - 4.6, z), rgb(255, 180, 80), M.Neon, SEM)
end
local function cama(x, z, cor)
	local y = 16
	part("Cama", V(6, 2, 9), V(x, y + 1, z), rgb(60, 40, 28), M.Wood)
	part("Lencol", V(6.2, 0.6, 6.5), V(x, y + 2.2, z + 1), cor, M.Fabric)
	part("Travesseiro", V(4, 0.7, 1.8), V(x, y + 2.3, z - 3.3), rgb(220, 215, 205), M.Fabric)
	part("Cabeceira", V(6.4, 6, 0.6), V(x, y + 3, z - 4.7), rgb(45, 28, 20), M.Wood)
end

-- térreo, ala norte
for i, z in { -484, -494, -504, -514 } do estante(-513.5, 1, z, -math.pi / 2) end -- biblioteca
for _, z in { -485, -509 } do estante(-505, 1, z, 0) estante(-486, 1, z, 0) end
part("MesaJantar", V(8, 0.7, 26), V(-503, 4.2, -543), rgb(62, 36, 24), M.Wood) -- jantar
for _, dz in { -10, 10 } do part("PeMesa", V(2, 3, 2), V(-503, 2.5, -543 + dz), rgb(50, 30, 20), M.Wood) end
for i = -2, 2 do
	cadeira(-509, 1, -543 + i * 5, -math.pi / 2) cadeira(-497, 1, -543 + i * 5, math.pi / 2)
	part("Prato", V(0.15, 1.6, 1.6), C(-505, 4.65, -543 + i * 5) * DE_PE, rgb(225, 225, 230), nil, SEM, CIL)
end
part("Assado", V(2.4, 2.4, 2.4), V(-503, 5.3, -543), rgb(120, 50, 35), nil, SEM, BOLA)
part("Piano", V(8, 4.5, 5), V(-394, 3.2, -484), rgb(14, 14, 18), nil, { Reflectance = 0.15 }) -- salão de música
part("Teclas", V(7, 0.3, 1.2), V(-394, 4.2, -487), rgb(240, 240, 235), nil, SEM)
cadeira(-394, 1, -490.5, 0)
for i = 0, 2 do cadeira(-416 + i * 4, 1, -511, 0) end
for i = 0, 4 do for _, x in { -411.5, -394.5 } do part("Banco", V(9, 1.6, 1.8), V(x, 1.8, -532 - i * 5), rgb(58, 38, 26), M.Wood) end end -- capela
part("Altar", V(12, 4, 3), V(-403, 3, -561), rgb(95, 92, 102), M.Marble)
part("Vitral", V(8, 9, 0.3), V(-403, 10, -564.3), rgb(140, 30, 200), M.Neon, SEM)
part("Caixao", V(3, 2, 8), V(-390, 2, -558), rgb(40, 24, 18), M.Wood)
part("TapeteHall", V(8, 0.12, 34), V(-450, 1.07, -494), VINHO, M.Fabric, SEM)
for _, s in { -1, 1 } do -- colunas e armaduras do salão
	for _, z in { -484, -510, -530, -557 } do
		part("Coluna", V(14, 2.6, 2.6), C(-450 + s * 25, 8, z) * DE_PE, rgb(120, 112, 120), M.Marble, nil, CIL)
	end
	local x = -450 + s * 11
	part("Armadura", V(2.4, 3.2, 1.4), V(x, 4.8, -478), rgb(120, 124, 135), M.Metal)
	part("Elmo", V(1.5, 1.6, 1.5), V(x, 7.3, -478), rgb(140, 144, 155), M.Metal)
	part("VisorElmo", V(1.1, 0.25, 0.1), V(x, 7.4, -478.8), rgb(255, 30, 30), M.Neon, SEM)
	part("PernasArmadura", V(2, 2.4, 1.2), V(x, 2.2, -478), rgb(100, 104, 115), M.Metal)
	for _, q in { { 8, -520 }, { 23, -520 }, { 23, -530 } } do quadro(-450 + s * 27.3, q[1], q[2], V(-s, 0, 0)) end
end
lustre(-450, 30, -528) lustre(-450, 15, -490) lustre(-497, 15, -543) lustre(-403, 15, -538)
-- 2º andar, ala norte: quartos, bonecas, jaulas e banheiro
cama(-510, -486, rgb(90, 20, 30)) cama(-484, -486, rgb(60, 60, 100))
for i = 0, 8 do -- quarto das bonecas
	local x, z = -511 + (i % 3) * 5, -559 + (i // 3) * 4
	part("CaixaBoneca", V(3, 2, 3), V(x, 17, z), Color3.fromHSV(i / 9, 0.4, 0.5), M.Wood)
	part("Boneca", V(1.2, 1.8, 0.9), V(x, 18.9, z), Color3.fromHSV((i * 0.37) % 1, 0.5, 0.8), M.Fabric, SEM)
	part("CabecaBoneca", V(1.3, 1.3, 1.3), V(x, 20.3, z), rgb(240, 215, 200), nil, SEM, BOLA)
	for _, s in { -0.28, 0.28 } do part("OlhoBoneca", V(0.22, 0.22, 0.15), V(x + s, 20.4, z + 0.6), rgb(10, 10, 10), nil, SEM) end
end
for i = 0, 2 do -- jaulas
	local x = -415 + i * 10
	part("Jaula", V(7, 0.4, 7), V(x, 28, -481), rgb(60, 60, 66), M.Metal)
	for k = 0, 5 do part("BarraJaula", V(0.3, 12, 0.3), V(x - 3 + k * 1.2, 22, -484.5), rgb(70, 70, 78), M.CorrodedMetal) end
	for _, s in { -0.5, 0.5 } do part("OlhoJaula", V(0.5, 0.4, 0.2), V(x + s, 20, -479), rgb(255, 30, 30), M.Neon, SEM) end
end
for i = 0, 4 do part("Espelho", V(0.3, 7, 4), V(-385.8, 21, -560 + i * 8), rgb(170, 190, 205), M.Glass, { Reflectance = 0.5, CanCollide = false }) end
part("Banheira", V(6, 3, 10), V(-414, 17.5, -558), rgb(215, 215, 220), M.Marble)
part("Gosma", V(5, 0.3, 9), V(-414, 19.1, -558), rgb(80, 220, 60), M.Neon, SEM)
-- 2º andar, casa velha
cama(-491, -469, rgb(70, 30, 90)) cama(-410, -469, rgb(30, 70, 60))
for _, z in { -410, -420, -430 } do estante(-493.5, 16, z, -math.pi / 2) end
part("Escrivaninha", V(9, 3.4, 4), V(-450, 17.7, -408), rgb(60, 38, 26), M.Wood) cadeira(-450, 16, -412, math.pi)
part("Relogio", V(2, 11, 3), V(-463.4, 21.5, -468), rgb(58, 36, 24), M.Wood)
part("Mostrador", V(0.2, 2.2, 2.2), V(-462.3, 25, -468), rgb(240, 235, 210), M.Neon, SEM, CIL)
for i = 0, 3 do part("Bau", V(4, 2.6, 2.8), V(-428 + i * 5, 17.3, -407.5), rgb(95, 62, 34), M.WoodPlanks) end

for _, v in { { -481, -518.8 }, { -513, -521.5 }, { -424, -518.5 }, { -387, -521.5 }, { -480, -563 }, { -424, -563 }, { -475, -478 }, { -425, -478 }, { -475, -563 } } do vela(v[1], 8, v[2]) end
for _, v in { { -481, -518.8 }, { -481, -521.5 }, { -424, -518.5 }, { -388, -521.5 }, { -475, -478 }, { -424, -560 }, { -476, -560 }, { -467, -442 }, { -433, -442 }, { -467, -438 }, { -433, -438 }, { -463, -407 } } do vela(v[1], 23, v[2]) end

for _, p in { { -495, -481, 1 }, { -509, -499, 1 }, { -484, -528, 1 }, { -510, -561, 1 }, { -417, -482, 1 }, { -389, -514, 1 }, { -389, -526, 1 }, { -418, -561, 1 }, { -460, -560, 1 }, { -436, -530, 1 }, { -465, -500, 1 },
	{ -497, -482, 2 }, { -511, -514, 2 }, { -484, -560, 2 }, { -511, -530, 2 }, { -400, -516, 2 }, { -389, -493, 2 }, { -404, -528, 2 }, { -420, -548, 2 }, { -450, -561, 2 }, { -438, -490, 2 },
	{ -470, -470, 2 }, { -488, -423, 2 }, { -450, -468, 2 }, { -461, -420, 2 }, { -408, -450, 2 }, { -430, -412, 2 } } do ponto(mansao.PontosFicha, p[1], p[2], p[3]) end
for _, p in { { -506, -517, 1 }, { -392, -497, 1 }, { -503, -490, 2 }, { -405, -553, 2 }, { -442, -415, 2 } } do ponto(mansao.PontosItens.Casa, p[1], p[2], p[3]) end
for _, p in { { -510, -526, 1 }, { -400, -480, 1 }, { -426, -536, 1 }, { -482, -515, 2 }, { -389, -526, 2 }, { -470, -410, 2 }, { -410, -444, 2 } } do ponto(mansao.PontosItens.Caixa, p[1], p[2], p[3]) end
for _, p in { { -513, -527, 1 }, { -387, -504, 1 }, { -513, -499, 2 }, { -387, -514, 2 }, { -493, -450, 2 }, { -407, -428, 2 } } do armario(p[1], p[2], p[3]) end

-- ===== fachada =====
local function janela(x, y, z, giro)
	local B = C(x, y, z) * CFrame.Angles(0, giro, 0)
	part("JanelaNova", V(4.6, 6.4, 0.3), B, rgb(255, 170, 60), M.Neon, SEM)
	part("Caixilho", V(0.4, 6.8, 0.5), B, rgb(30, 22, 22), M.Wood, SEM) part("Caixilho", V(5, 0.4, 0.5), B, rgb(30, 22, 22), M.Wood, SEM)
end
for _, x in { -482, -470, -450, -430, -418 } do janela(x, 23, -404.4, 0) end
for _, s in { -1, 1 } do
	for _, y in { 8, 23 } do
		for z = -555, -485, 14 do janela(-450 + s * 65.6, y, z, math.pi / 2) end
		janela(-450 + s * 55, y, -476.4, 0)
	end
	for _, z in { -565, -477 } do -- torres nos cantos da ala
		local c = V(-450 + s * 69, 0, z)
		part("TorreAla", V(48, 13, 13), C(c + V(0, 24, 0)) * DE_PE, rgb(58, 50, 60), M.Brick, nil, CIL)
		for i = 0, 6 do part("PontaTorre", V(2.6, 15 - i * 2.1, 15 - i * 2.1), C(c + V(0, 49 + i * 2.5, 0)) * DE_PE, rgb(30, 25, 35), M.Slate, nil, CIL) end
		part("JanelaNova", V(3, 5, 13.2), c + V(0, 38, 0), rgb(255, 60, 40), M.Neon, SEM)
	end
	part("Coluna", V(22, 2, 2), C(-450 + s * 9, 11, -401) * DE_PE, rgb(130, 122, 130), M.Marble, nil, CIL) -- pórtico
	for x = 1, 5 do part("Ameia", V(5, 3, 1.4), V(-450 + s * (x * 12 - 4), 32.5, -565), TIJOLO, M.Brick) end
end
part("Portico", V(26, 1.6, 8), V(-450, 18.5, -401), rgb(58, 50, 60), M.Slate)

-- ===== rota dos monstros: nós ligados =====
local nos = {}
local function no(id, x, z, andar, ...)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Anchored, p.Transparency = id, V(1, 1, 1), V(x, CHAO[andar] + 4.5, z), true, 1
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p:SetAttribute("Liga", table.concat({ ... }, ","))
	p.Parent = rota
	nos[id] = p
end
for a = 1, 2 do
	local s = a == 1 and "T" or "S" -- térreo / superior
	no(s .. "L1", -496, -498, a, s .. "pL1", s .. "pL") no(s .. "L2", -488, -543, a, s .. "pL2", s .. "pL")
	no(s .. "R1", -404, -498, a, s .. "pR1", s .. "pR") no(s .. "R2", -403, -543, a, s .. "pR", s .. "pR2")
	no(s .. "pL", -497, -520, a) no(s .. "pR", -403, -520, a)
	no(s .. "pL1", -478, -498, a, s .. "HF") no(s .. "pR1", -422, -498, a, s .. "HF")
	no(s .. "pL2", -478, -543, a, s .. "HE") no(s .. "pR2", -422, -543, a, s .. "HD")
	no(s .. "HF", -450, -498, a, s .. "HE", s .. "HD") no(s .. "HE", -466, -543, a, s .. "HB") no(s .. "HD", -434, -543, a, s .. "HB")
	no(s .. "HB", -450, -556, a)
	no(s .. "F1", -480, -457, a, s .. "f1", s .. "v1") no(s .. "F2", -450, -457, a, s .. "f1", s .. "f2", s .. "v2") no(s .. "F3", -420, -457, a, s .. "f2", s .. "v3")
	no(s .. "f1", -465, -457, a) no(s .. "f2", -435, -457, a)
	no(s .. "v1", -480, -440, a, s .. "G1") no(s .. "v3", -420, -440, a, s .. "G3")
	no(s .. "G1", -480, -424, a) no(s .. "G3", -426, -424, a)
end
no("Tv2", -450, -440, 1) no("Sv2", -450, -440, 2, "SG2") no("SG2", -450, -424, 2, "Sg1", "Sg2") no("Sg1", -465, -423, 2, "SG1") no("Sg2", -435, -423, 2, "SG3")
no("Tb1", -481.5, -475, 1, "TF1", "TL1") no("Tb2", -430, -475, 1, "TF3", "THF")
no("Sb1", -481.5, -475, 2, "SF1", "SL1") no("Sb2", -450, -475, 2, "SF2", "SHF") no("Sb3", -420, -475, 2, "SF3", "SR1")
no("Esc1", -450, -511, 1, "THF", "Esc2") no("Esc2", -450, -549, 2, "SHB")
casa.Parent = mansao
rota.Parent = mansao
-- nenhuma ligação pode atravessar parede
local erros = {}
local par = RaycastParams.new()
par.FilterType = Enum.RaycastFilterType.Include
local alvo = {}
for _, d in mansao:GetDescendants() do if d:IsA("BasePart") and (d.Name == "Parede" or d.Name == "Verga" or d.Name == "Piso" or d.Name == "Teto") then table.insert(alvo, d) end end
par.FilterDescendantsInstances = alvo
for id, p in nos do for _, l in string.split(p:GetAttribute("Liga"), ",") do
	local q = nos[l]
	if q then
		local h = workspace:Raycast(p.Position, q.Position - p.Position, par)
		if h then table.insert(erros, id .. "x" .. l .. "@" .. h.Instance.Name) end
	elseif l ~= "" then table.insert(erros, id .. "->" .. l) end
end end
return #casa:GetDescendants() .. " pecas; erros: " .. table.concat(erros, " ")
