-- TORRE DA MANSÃO (modo de edição), parte 1: andares 3 a 8, três sótãos, escadas, fachada, poço do elevador e rota dos monstros.
-- Rodar DEPOIS de construir_mansao.lua. Pode repetir: apaga o que ele mesmo fez antes.
local mansao = workspace.Mansao
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local TIJOLO, MADEIRA, ESCURO, VINHO, OURO = rgb(70, 60, 70), rgb(60, 40, 30), rgb(40, 35, 40), rgb(95, 15, 25), rgb(190, 150, 60)
local CIL = Enum.PartType.Cylinder
local DE_PE = CFrame.Angles(0, 0, math.pi / 2)
local velha = mansao:FindFirstChild("Torre8")
if velha then velha:Destroy() end
for _, n in mansao.Rota:GetChildren() do if n:GetAttribute("Torre") then n:Destroy() end end

-- ajustes nos 2 andares antigos (só age no que ainda estiver como era)
local amp = mansao.Ampliacao
local function perto(a, b) return math.abs(a - b) < 0.6 end
for _, p in amp:GetChildren() do
	if not p:IsA("BasePart") then continue end
	local a, s = p.Position, p.Size
	if p.Name == "TetoAla" or p.Name == "Ameia" then p:Destroy()
	elseif p.Name == "GuardaCorpo" and perto(a.Z, -509.8) then p:Destroy()
	elseif p.Name == "Parede" and perto(a.Z, -565) and s.X > 120 then p:Destroy()
	elseif p.Name == "Parede" and perto(a.X, -515) and a.Y < 15 and s.Z > 80 then p:Destroy()
	elseif (p.Name == "JanelaNova" or p.Name == "Caixilho") and a.X < -514 and a.Y < 15 and a.Z < -548 and a.Z > -562 then p:Destroy()
	elseif (p.Name == "Aro" or p.Name == "VelaLustre" or p.Name == "LuzLustre" or p.Name == "Corrente") and a.Y > 22 and math.abs(a.X + 450) < 5 and a.Z < -520 then p:Destroy()
	elseif p.Name == "TorreAla" then p.Size = V(142, 13, 13) p.Position = V(a.X, 71, a.Z)
	elseif p.Name == "PontaTorre" and a.Y < 100 then p.Position += V(0, 94, 0)
	elseif p.Name == "JanelaNova" and perto(s.Z, 13.2) then p.Position = V(a.X, 128, a.Z) end
end
workspace.Terrain:FillBlock(C(-450, 88, -522), V(148, 172, 100), M.Air)
workspace.Terrain:FillBlock(C(-450, 60, -573), V(28, 230, 30), M.Air)
task.wait()

local torre = Instance.new("Folder") torre.Name = "Torre8"
torre.Parent = mansao
local pai
local function grupo(nome) pai = Instance.new("Model") pai.Name = nome pai.Parent = torre end
local function part(nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = pai
	return p
end
local function chao(f) return 1 + 15 * (f - 1) end
local function parede(eixo, fixo, de, ate, y, alt, portas, cor, mat)
	local function peca(a, b, y0, y1, nome)
		if b - a < 0.05 then return end
		local m, t, h, cy = (a + b) / 2, b - a, y1 - y0, (y0 + y1) / 2
		part(nome, eixo == "x" and V(t, h, 1) or V(1, h, t), eixo == "x" and V(m, cy, fixo) or V(fixo, cy, m), cor or TIJOLO, mat or M.Brick)
	end
	local cur = de
	for _, p in portas do
		local w = p[2] / 2
		peca(cur, p[1] - w, y, y + alt, "Parede")
		peca(p[1] - w, p[1] + w, y + 10, y + alt, "Verga")
		cur = p[1] + w
	end
	peca(cur, ate, y, y + alt, "Parede")
end
local function laje(x0, x1, z0, z1, y, cor, mat) part("Piso", V(x1 - x0, 1, z1 - z0), V((x0 + x1) / 2, y - 0.5, (z0 + z1) / 2), cor, mat or M.WoodPlanks) end
local function lajeFuro(x0, x1, z0, z1, y, hx, hz, r, cor)
	laje(x0, hx - r, z0, z1, y, cor) laje(hx + r, x1, z0, z1, y, cor)
	laje(hx - r, hx + r, z0, hz - r, y, cor) laje(hx - r, hx + r, hz + r, z1, y, cor)
end

-- paredes norte e oeste dos andares antigos, agora com porta do elevador e do pátio do poço
grupo("Base")
parede("x", -565, -515, -385, 1, 14, { { -450, 10 } })
parede("x", -565, -515, -385, 16, 14, { { -450, 10 } })
parede("z", -515, -565, -476.5, 1, 14, { { -551, 8 } })
laje(-458, -442, -513.5, -510, 16, ESCURO)

-- tema de cada andar: cor da parede interna, material, cor do piso, material do piso
local TEMAS = {
	[3] = { rgb(150, 165, 160), M.Plaster, rgb(140, 150, 148), M.CeramicTiles },
	[4] = { rgb(105, 95, 60), M.WoodPlanks, rgb(85, 60, 40), M.WoodPlanks },
	[5] = { rgb(130, 35, 45), M.Fabric, rgb(70, 45, 85), M.Carpet },
	[6] = { rgb(62, 85, 58), M.Brick, rgb(58, 68, 48), M.Cobblestone },
	[7] = { rgb(95, 105, 120), M.DiamondPlate, rgb(62, 68, 78), M.Metal },
	[8] = { rgb(48, 30, 42), M.Slate, rgb(38, 26, 34), M.Marble },
}
local function escada(f) -- sobe do andar f para o f+1
	local base, topo = V(-450, chao(f), -513), V(-450, chao(f + 1), -546)
	local dir = topo - base
	local inc = CFrame.lookAt((base + topo) / 2, topo)
	part("Rampa", V(14, 1, dir.Magnitude), inc * C(0, -0.5, 0), ESCURO, M.Wood)
	for i = 0, 14 do
		local z = base.Z + dir.Z * (i + 0.5) / 15
		part("Degrau", V(14, 1, 2.2), V(-450, base.Y + i + 0.35, z), MADEIRA, M.WoodPlanks, SEM)
	end
	part("Tapete", V(6, 0.15, dir.Magnitude), inc * C(0, 0.75, 0), VINHO, M.Fabric, SEM)
	for _, s in { -1, 1 } do
		part("Corrimao", V(0.6, 0.6, dir.Magnitude), inc * C(s * 7.3, 3.6, 0), OURO, M.Metal, { CastShadow = false })
		part("GuardaCorpo", V(0.5, 3.4, 32.5), V(-450 + s * 8.3, chao(f + 1) + 1.7, -529.8), rgb(50, 32, 24), M.Wood)
	end
end
for f = 3, 8 do
	grupo("Andar" .. f)
	local y, t = chao(f), TEMAS[f]
	laje(-515, -458, -565, -475.5, y, t[3], t[4]) laje(-442, -385, -565, -475.5, y, t[3], t[4])
	laje(-458, -442, -513.5, -475.5, y, t[3], t[4]) laje(-458, -442, -565, -546, y, t[3], t[4])
	parede("z", -515, -565, -476.5, y, 14, {}) parede("z", -385, -565, -476.5, y, 14, {})
	parede("x", -565, -515, -385, y, 14, { { -450, 10 } }) parede("x", -476.5, -515, -385, y, 14, {})
	for _, x in { -478, -422 } do parede("z", x, -564.5, -477, y, 14, { { -543, 8 }, { -498, 8 } }, t[1], t[2]) end
	parede("x", -520, -514.5, -478.5, y, 14, { { -497, 8 } }, t[1], t[2]) parede("x", -520, -421.5, -385.5, y, 14, { { -403, 8 } }, t[1], t[2])
	escada(f - 1)
	-- cornija que marca o andar por fora e janelas acesas
	part("Cornija", V(133, 1, 2), V(-450, y - 0.5, -475.6), ESCURO, M.Slate, SEM)
	for _, s in { -1, 1 } do part("Cornija", V(2, 1, 90), V(-450 + s * 66, y - 0.5, -520), ESCURO, M.Slate, SEM) end
	local function janela(x, z, giro, cor)
		local B = C(x, y + 7, z) * CFrame.Angles(0, giro, 0)
		part("JanelaNova", V(4.6, 6.4, 0.3), B, cor, M.Neon, SEM)
		part("Caixilho", V(0.4, 6.8, 0.5), B, rgb(30, 22, 22), M.Wood, SEM)
		part("Caixilho", V(5, 0.4, 0.5), B, rgb(30, 22, 22), M.Wood, SEM)
	end
	local CORES = { rgb(255, 170, 60), rgb(255, 170, 60), rgb(255, 170, 60), rgb(90, 255, 120), rgb(90, 200, 255), rgb(255, 60, 40) }
	for i = 0, 7 do if (i + f) % 4 ~= 0 then janela(-450 + (i - 3.5) * 15, -475.9, 0, CORES[f - 2]) end end
	for _, s in { -1, 1 } do for i = 0, 5 do if (i * 3 + f) % 4 ~= 0 then janela(-450 + s * 65.6, -555 + i * 14, math.pi / 2, CORES[f - 2]) end end end
	task.wait()
end

-- ===== sótãos =====
grupo("Sotaos")
local Y9 = chao(9)
lajeFuro(-515, -478, -565, -475.5, Y9, -509, -484, 3, ESCURO)
lajeFuro(-478, -422, -565, -475.5, Y9, -470, -557, 3, ESCURO)
lajeFuro(-422, -385, -565, -475.5, Y9, -391, -484, 3, ESCURO)
for _, e in { { -509, -484, -481.9 }, { -470, -557, -554.9 }, { -391, -484, -481.9 } } do
	local t = Instance.new("TrussPart")
	t.Name, t.Size, t.Anchored, t.Position = "EscadaSotao", V(2, 20, 2), true, V(e[1], chao(8) + 10, e[3] )
	t.Color, t.Material, t.Parent = rgb(110, 75, 45), M.Wood, pai
end
for _, d in { { -497, 18, 17 }, { -450, 28, 26 }, { -403, 18, 17 } } do
	local cx, hw, h = d[1], d[2], d[3]
	local L = math.sqrt(hw * hw + h * h)
	local ang = math.atan2(h, hw)
	for _, s in { -1, 1 } do
		part("Teto", V(L + 1.5, 1, 93), C(cx + s * (hw / 2 + 0.3), Y9 + 3 + h / 2, -520.5) * CFrame.Angles(0, 0, -s * ang), rgb(34, 30, 42), M.Slate)
		part("Parede", V(1, 3.4, 89), V(cx + s * (hw - 0.5), Y9 + 1.7, -520.5), MADEIRA, M.WoodPlanks)
		for _, z in { -564.8, -476.3 } do
			local w = Instance.new("WedgePart")
			w.Name, w.Anchored, w.Size, w.Color, w.Material = "Parede", true, V(1, h, hw), TIJOLO, M.Brick
			w.CFrame = C(cx + s * hw / 2, Y9 + 3 + h / 2, z) * CFrame.Angles(0, -s * math.pi / 2, 0)
			w.TopSurface, w.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			w.Parent = pai
		end
	end
	for _, z in { -564.8, -476.3 } do part("Parede", V(hw * 2, 3, 1), V(cx, Y9 + 1.5, z), TIJOLO, M.Brick) end
	part("JanelaNova", V(0.4, hw * 0.36, hw * 0.36), C(cx, Y9 + 3 + h * 0.42, -475.6) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 60, 40), M.Neon, SEM, CIL)
	part("Caixilho", V(0.5, hw * 0.38, 0.5), V(cx, Y9 + 3 + h * 0.42, -475.5), rgb(20, 16, 20), M.Wood, SEM)
	part("Caixilho", V(hw * 0.38, 0.5, 0.5), V(cx, Y9 + 3 + h * 0.42, -475.5), rgb(20, 16, 20), M.Wood, SEM)
	part("Cumeeira", V(1.6, 1.6, 95), V(cx, Y9 + 4 + h, -520.5), rgb(22, 18, 26), M.Slate, { CastShadow = false })
end
local placa = part("Placa67", V(16, 8, 0.6), V(-450, chao(8) + 7, -474.9), rgb(18, 12, 18), M.Wood, { CanCollide = false })
local sg = Instance.new("SurfaceGui") sg.Face = Enum.NormalId.Back sg.LightInfluence = 0
local tl = Instance.new("TextLabel") tl.Size, tl.BackgroundTransparency, tl.Text, tl.TextScaled, tl.Font, tl.TextColor3 = UDim2.fromScale(1, 1), 1, "67", true, Enum.Font.Creepster, rgb(255, 30, 40)
tl.Parent = sg sg.Parent = placa

-- ===== poço do elevador (por fora, atrás da torre) =====
grupo("PocoElevador")
local FERRO = rgb(52, 50, 58)
for _, x in { -456.75, -443.25 } do part("Parede", V(0.5, 182, 13), V(x, 45, -571.8), FERRO, M.CorrodedMetal) end
part("Parede", V(14, 182, 0.5), V(-450, 45, -578.2), FERRO, M.CorrodedMetal)
part("Parede", V(13, 33, 1), V(-450, -16.5, -565), FERRO, M.CorrodedMetal)
part("Parede", V(13, 15, 1), V(-450, 128.5, -565), FERRO, M.CorrodedMetal)
part("Teto", V(15, 1, 14), V(-450, 136.5, -571.5), ESCURO, M.Slate)
part("FundoPoco", V(14, 1, 14), V(-450, -47.5, -571.5), ESCURO, M.Concrete)
for _, s in { -1, 1 } do part("Cabo", V(0.2, 180, 0.2), V(-450 + s * 2, 45, -577.6), rgb(20, 20, 22), M.Metal, SEM) end

-- ===== rota dos monstros =====
local rota = mansao.Rota
local function no(id, x, y, z, ...)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Anchored, p.Transparency = id, V(1, 1, 1), V(x, y + 4.5, z), true, 1
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p:SetAttribute("Liga", table.concat({ ... }, ","))
	p:SetAttribute("Torre", true)
	p.Parent = rota
end
for f = 3, 8 do
	local s, y = "A" .. f .. "_", chao(f)
	no(s .. "L1", -496, y, -498, s .. "pL1", s .. "pL") no(s .. "L2", -497, y, -543, s .. "pL2", s .. "pL")
	no(s .. "R1", -403, y, -498, s .. "pR1", s .. "pR") no(s .. "R2", -403, y, -543, s .. "pR", s .. "pR2")
	no(s .. "pL", -497, y, -520) no(s .. "pR", -403, y, -520)
	no(s .. "pL1", -478, y, -498, s .. "HF") no(s .. "pR1", -422, y, -498, s .. "HF")
	no(s .. "pL2", -478, y, -543, s .. "HE") no(s .. "pR2", -422, y, -543, s .. "HD")
	no(s .. "HF", -450, y, -498, s .. "HE", s .. "HD") no(s .. "HE", -466, y, -543, s .. "HB") no(s .. "HD", -434, y, -543, s .. "HB")
	no(s .. "HB", -450, y, -556)
	local ant = f == 3 and "S" or "A" .. (f - 1) .. "_"
	no("E" .. f .. "a", -450, chao(f - 1), -511, ant .. "HF", "E" .. f .. "b") no("E" .. f .. "b", -450, y, -549, s .. "HB")
end
for i, cx in { -497, -450, -403 } do
	local s = "Sot" .. i
	no(s .. "a", cx, Y9, -495, s .. "b") no(s .. "b", cx, Y9, -520, s .. "c") no(s .. "c", cx, Y9, -548)
end
