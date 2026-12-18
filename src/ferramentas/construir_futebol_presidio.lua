-- Constrói no mapa (modo de edição): portais, campo de futebol, presídio (casca + obby), remotes e controles.
-- Pode rodar de novo: apaga o que ele mesmo fez antes.
local RS = game:GetService("ReplicatedStorage")
local lobby = workspace.Lobby
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rng = Random.new(42)
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local DE_PE = CFrame.Angles(0, 0, math.pi / 2)
local SEM = { CanCollide = false, CanQuery = false, CanTouch = false }
local INVIS = { Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }

local function limpa(pai, nome) local o = pai:FindFirstChild(nome) while o do o:Destroy() o = pai:FindFirstChild(nome) end end
local function part(pai, nome, size, cf, cor, mat, extra, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, typeof(cf) == "Vector3" and C(cf) or cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	for k, v in extra or {} do p[k] = v end
	p.Parent = pai
	return p
end
local function letreiro(p, texto, cor, face)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face or Enum.NormalId.Front
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, texto, cor
	t.Font, t.TextScaled = Enum.Font.FredokaOne, true
	t.Parent = sg
	sg.Parent = p
end
local function luz(p, cor, alcance, brilho)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = cor, alcance, brilho
	l.Parent = p
end
local function pasta(pai, nome) local f = Instance.new("Folder") f.Name = nome f.Parent = pai return f end
local function modelo(nome)
	limpa(workspace, nome)
	local m = Instance.new("Model")
	m.Name, m.ModelStreamingMode = nome, Enum.ModelStreamingMode.Persistent
	return m
end

-- remotes e controles
for _, nome in { "Futebol", "Presidio" } do
	limpa(RS.Remotes, nome)
	local r = Instance.new("RemoteEvent") r.Name = nome r.Parent = RS.Remotes
end
limpa(RS.Inputs, "FutebolContext")
local ctx = Instance.new("InputContext")
ctx.Name, ctx.Enabled, ctx.Sink, ctx.Priority = "FutebolContext", false, false, 2800
for acao, teclas in { Chute = { "F", "MouseLeftButton", "ButtonX" }, Passe = { "E", "ButtonY" } } do
	local a = Instance.new("InputAction")
	a.Name, a.Type = acao, Enum.InputActionType.Bool
	for _, t in teclas do
		local b = Instance.new("InputBinding")
		b.Name, b.KeyCode, b.Parent = t, Enum.KeyCode[t], a
	end
	a.Parent = ctx
end
ctx.Parent = RS.Inputs

-- futebol e presídio nas laterais, virados para o centro; obby na fileira da frente
local function portal(nome, texto, cor, pos, giro)
	local base = lobby.PortalTerror.Position
	for _, suf in { "", "_Moldura", "_Placa" } do
		limpa(lobby, nome .. suf)
		local p = lobby["PortalTerror" .. suf]:Clone()
		p.Name = nome .. suf
		p.CFrame = C(pos) * CFrame.Angles(0, giro, 0) * (C(base):Inverse() * p.CFrame)
		if suf == "" then p.Color = cor end
		for _, d in p:GetDescendants() do
			if d:IsA("TextLabel") then d.Text, d.TextColor3, d.Font = texto, cor, Enum.Font.FredokaOne end
			if d:IsA("PointLight") then d.Color = cor end
			if d:IsA("ParticleEmitter") then d.Color = ColorSequence.new(cor) end
		end
		p.Parent = lobby
	end
end
portal("PortalFutebol", "⚽ FUTEBOL", rgb(70, 220, 90), V(-53, 7, -22), math.pi / 2)
portal("PortalObby", "🏃 OBBY", rgb(255, 70, 170), V(-15, 7, -50), 0)
portal("PortalPresidio", "🚔 FUGA DO PRESÍDIO", rgb(255, 140, 30), V(53, 7, 30), -math.pi / 2)

---------------------------------------------------------------- campo de futebol
local fut = modelo("Futebol")
local F = V(0, 300, -1000)
local MX, MZ, GX, GY, GF = 40, 65, 11, 10, 7 -- meia largura, meio comprimento, meio gol, altura e fundo do gol
local BR = rgb(245, 245, 245)
part(fut, "Centro", V(1, 1, 1), F, BR, nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
part(fut, "Base", V(150, 4, 200), F - V(0, 2.2, 0), rgb(110, 112, 120), M.Concrete)
for i = 0, 12 do -- grama listrada
	part(fut, "Grama", V(MX * 2, 1, 10), F + V(0, -0.5, -60 + i * 10), i % 2 == 0 and rgb(70, 160, 65) or rgb(86, 180, 78), M.Grass)
end
local function linha(sx, sz, x, z) part(fut, "Linha", V(sx, 0.06, sz), F + V(x, 0.03, z), BR, nil, SEM) end
linha(MX * 2, 0.6, 0, 0)
for _, s in { -1, 1 } do
	linha(0.6, MZ * 2, s * (MX - 0.3), 0)
	linha(MX * 2, 0.6, 0, s * (MZ - 0.3))
	linha(40, 0.6, 0, s * (MZ - 18))
	for _, x in { -20, 20 } do linha(0.6, 18, x, s * (MZ - 9)) end
end
for i = 0, 27 do -- círculo central
	local a = i / 28 * math.pi * 2
	part(fut, "Linha", V(2.2, 0.06, 0.6), C(F + V(math.cos(a) * 9, 0.03, math.sin(a) * 9)) * CFrame.Angles(0, math.pi / 2 - a, 0), BR, nil, SEM)
end
for _, s in { -1, 1 } do
	local cor = s == -1 and rgb(50, 120, 255) or rgb(235, 55, 55)
	part(fut, "Mureta", V(1, 4, MZ * 2 + 2), F + V(s * (MX + 0.5), 2, 0), rgb(235, 235, 240))
	part(fut, "Vidro", V(1, 40, MZ * 2 + 2), F + V(s * (MX + 0.5), 24, 0), BR, nil, INVIS)
	local larg = MX - GX
	for _, x in { -1, 1 } do
		part(fut, "Mureta", V(larg, 4, 1), F + V(x * (GX + larg / 2), 2, s * (MZ + 0.5)), cor)
		part(fut, "Vidro", V(larg, 40, 1), F + V(x * (GX + larg / 2), 24, s * (MZ + 0.5)), BR, nil, INVIS)
		part(fut, "Trave", V(0.8, GY, 0.8), F + V(x * (GX + 0.4), GY / 2, s * (MZ + 0.1)), BR, M.Metal)
		part(fut, "RedeLado", V(0.3, GY, GF), F + V(x * (GX + 0.4), GY / 2, s * (MZ + GF / 2)), BR, M.DiamondPlate, { Transparency = 0.65 })
	end
	part(fut, "Travessao", V(GX * 2 + 1.6, 0.8, 0.8), F + V(0, GY + 0.4, s * (MZ + 0.1)), BR, M.Metal)
	part(fut, "Vidro", V(GX * 2, 31, 1), F + V(0, GY + 16.2, s * (MZ + 0.5)), BR, nil, INVIS)
	part(fut, "RedeFundo", V(GX * 2 + 1, GY, 0.3), F + V(0, GY / 2, s * (MZ + GF)), BR, M.DiamondPlate, { Transparency = 0.65 })
	part(fut, "RedeTeto", V(GX * 2 + 1, 0.3, GF), F + V(0, GY, s * (MZ + GF / 2)), BR, M.DiamondPlate, { Transparency = 0.65 })
	part(fut, "ChaoGol", V(GX * 2, 1, GF + 1), F + V(0, -0.5, s * (MZ + GF / 2 + 0.5)), cor, M.Grass)
	for d = 0, 4 do -- arquibancada com torcida
		part(fut, "Degrau", V(5, 2 + d * 2, 120), F + V(s * (46 + d * 5), 1 + d, 0), d % 2 == 0 and rgb(150, 152, 160) or rgb(125, 128, 138), M.Concrete)
		for z = -56, 56, 7 do
			if rng:NextNumber() < 0.7 then
				local p = F + V(s * (46 + d * 5), 2 + d * 2, z + rng:NextNumber(-2, 2))
				part(fut, "Torcedor", V(1.4, 2.4, 1.4), p + V(0, 1.2, 0), Color3.fromHSV(rng:NextNumber(), 0.7, 0.9), nil, SEM)
				part(fut, "Torcedor", V(1.3, 1.3, 1.3), p + V(0, 3, 0), rgb(235, 190, 150), nil, SEM, BOLA)
			end
		end
	end
	for _, z in { -70, 70 } do -- refletores
		part(fut, "Poste", V(1.6, 44, 1.6), F + V(s * 44, 22, z), rgb(80, 84, 95), M.Metal)
		local r = part(fut, "Refletor", V(10, 5, 1.2), CFrame.lookAt(F + V(s * 44, 45, z), F), rgb(255, 250, 225), M.Neon)
		local l = Instance.new("SpotLight")
		l.Face, l.Range, l.Angle, l.Brightness = Enum.NormalId.Front, 60, 100, 2
		l.Parent = r
	end
	letreiro(part(fut, "Faixa", V(50, 7, 0.6), CFrame.lookAt(F + V(0, 18, s * 82), F + V(0, 18, 0)), rgb(20, 22, 34)), s == -1 and "GOL DO AZUL" or "GOL DO VERMELHO", cor)
end
part(fut, "Vidro", V(MX * 2 + 2, 1, MZ * 2 + 2), F + V(0, 44, 0), BR, nil, INVIS)
fut.Parent = workspace

---------------------------------------------------------------- presídio
local pre = modelo("Presidio")
local P = V(450, 300, -900)
local T, MEIO = 11 * 14 + 1, 77
local CONC, AMAR = rgb(118, 120, 126), rgb(240, 180, 40)
part(pre, "Centro", V(1, 1, 1), P, CONC, nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
part(pre, "Chao", V(T, 2, T), P - V(0, 1, 0), rgb(88, 90, 96), M.Concrete)
part(pre, "Teto", V(T, 1, T), P + V(0, 12.5, 0), rgb(70, 72, 80), M.Concrete)
for _, s in { -1, 1 } do
	part(pre, "Muro", V(1, 13, T), P + V(s * T / 2, 6, 0), CONC, M.Concrete)
	part(pre, "Muro", V((T - 12) / 2, 13, 1), P + V(s * (6 + (T - 12) / 4), 6, -T / 2), CONC, M.Concrete)
end
part(pre, "Muro", V(T, 13, 1), P + V(0, 6, T / 2), CONC, M.Concrete)
for x = -2, 2 do for z = -2, 2 do -- lâmpadas
	local l = part(pre, "Lampada", V(5, 0.3, 1.6), P + V(x * 28, 11.8, z * 28), rgb(230, 240, 255), M.Neon, SEM)
	luz(l, l.Color, 24, 0.9)
end end
letreiro(part(pre, "PlacaCela", V(10, 3, 0.4), P + V(0, 8.5, MEIO - 0.8), rgb(25, 27, 36)), "CELA 67", rgb(255, 170, 50))
-- portão da fuga (o cliente abre quando tem os 3 cartões)
local portao = part(pre, "Portao", V(12, 12, 0.8), P + V(0, 6, -T / 2), rgb(255, 60, 50), M.Neon, { Transparency = 0.25 })
luz(portao, rgb(90, 255, 130), 22, 2)
letreiro(part(pre, "PlacaPortao", V(11, 2, 0.3), P + V(0, 10.6, -T / 2 + 0.9), rgb(25, 27, 36)), "FUGA: 3 CARTÕES", rgb(90, 255, 130), Enum.NormalId.Back)

local etapas, somem, moveis, rotores, robos = pasta(pre, "Etapas"), pasta(pre, "Somem"), pasta(pre, "Moveis"), pasta(pre, "Rotores"), pasta(pre, "Robos")
local obby = pasta(pre, "Obby")
local d, h = 0, 0 -- quanto já andou para fora do presídio e altura do chão
local function em(x, y, dd) return P + V(x, h + y, -T / 2 - dd) end
local TITULOS = { [2] = "PEDRAS DO TELHADO", [3] = "LASERS GIRATÓRIOS", [4] = "PISOS QUE SOMEM", [5] = "PLATAFORMAS MÓVEIS", [6] = "SALA DOS ROBÔS LASER", [7] = "LIBERDADE!" }
local function pad(n, prof)
	local p = part(etapas, tostring(n), V(22, 2, prof), em(0, -1, d + prof / 2), rgb(70, 200, 110))
	p:SetAttribute("Titulo", TITULOS[n])
	part(obby, "Borda", V(22.4, 0.5, 1), em(0, -0.2, d + prof - 0.5), AMAR, M.Neon, SEM)
	for _, s in { -1, 1 } do
		part(obby, "Mastro", V(0.6, 10, 0.6), em(s * 10.5, 5, d + prof - 1), rgb(80, 84, 95), M.Metal)
		local l = part(obby, "LuzMastro", V(1.4, 1.4, 1.4), em(s * 10.5, 10.5, d + prof - 1), rgb(120, 255, 160), M.Neon, SEM)
		luz(l, l.Color, 26, 1.5)
	end
	letreiro(part(obby, "Placa", V(18, 3, 0.4), em(0, 14, d + prof - 1), rgb(20, 22, 34), nil, SEM), TITULOS[n], AMAR, Enum.NormalId.Back)
	d += prof
end
local function rotor(x, dd, raio, vel, fase)
	local f = part(rotores, "Laser", V(raio * 2, 0.5, 0.5), em(x, 1.3, dd), rgb(255, 40, 40), M.Neon, SEM)
	f:SetAttribute("Vel", vel) f:SetAttribute("Fase", fase)
	part(obby, "Eixo", V(2.4, 2.2, 2.2), C(em(x, 1.2, dd)) * DE_PE, rgb(60, 62, 72), M.Metal, nil, CIL)
	luz(part(obby, "Olho", V(1.2, 1.2, 1.2), em(x, 2.8, dd), rgb(255, 60, 60), M.Neon, SEM, BOLA), rgb(255, 60, 60), 16, 2)
end

pad(2, 18)
for i = 1, 9 do -- pedras pequenas subindo
	local s = i <= 4 and 4.2 or 3.5 -- vão reservado; a pedra em si é 0,8 menor
	h += 1.2
	part(obby, "Pedra", V(s - 0.8, 1.5, s - 0.8), em(i % 2 == 0 and 3.2 or -3.2, -0.75, d + 5.4 + s / 2), i % 2 == 0 and CONC or rgb(220, 120, 50), M.Concrete)
	d += 5.4 + s
end
d += 5
pad(3, 14)
for i, vel in { 1.9, -2.4, 1.5 } do -- discos com laser baixo: pule por cima
	d += 5.5
	part(obby, "Disco", V(1.5, 22, 22), C(em(0, -0.75, d + 11)) * DE_PE, i % 2 == 0 and rgb(80, 84, 100) or rgb(100, 104, 120), M.DiamondPlate, nil, CIL)
	rotor(0, d + 11, 11, vel, i)
	if i == 3 then rotor(0, d + 11, 11, vel, i + math.pi / 2) end -- o último disco tem laser em cruz
	d += 22
end
d += 5.5
pad(4, 14)
for i = 1, 9 do
	part(somem, "Piso", V(4.2, 1, 4.2), em(i % 2 == 0 and 3.5 or -3.5, -0.5, d + 4.6 + 2.5), rgb(90, 200, 255), M.Neon):SetAttribute("Fase", -i * 1) -- a onda anda no ritmo de um pulo por segundo
	d += 9.6
end
d += 4.6
pad(5, 14)
for i = 1, 5 do
	local p = part(moveis, "Movel", V(5, 1.2, 5), em(0, -0.6, d + 4.6 + 3.5), rgb(255, 190, 60), M.DiamondPlate)
	p:SetAttribute("Base", p.Position)
	p:SetAttribute("Vel", 1.1 + i * 0.12) p:SetAttribute("Fase", i * 1.3) p:SetAttribute("Amp", 9)
	d += 11.6
end
d += 4.6
pad(6, 16)
do -- sala dos robôs
	local L, W = 132, 34
	part(obby, "PisoSala", V(W, 2, L), em(0, -1, d + L / 2), rgb(60, 63, 74), M.DiamondPlate)
	for _, s in { -1, 1 } do
		part(obby, "ParedeSala", V(1, 14, L), em(s * W / 2, 6, d + L / 2), rgb(85, 88, 100), M.Metal)
		part(obby, "Neon", V(0.3, 0.4, L), em(s * (W / 2 - 0.6), 10, d + L / 2), rgb(255, 60, 60), M.Neon, SEM)
	end
	for i = 0, 6 do -- robôs na parede, um de cada lado
		local s = i % 2 == 0 and -1 or 1
		local dd = d + 12 + i * 18
		-- frente do robô (-Z local) atravessa a sala; eixo X local anda pelo corredor
		local B = CFrame.lookAt(em(s * (W / 2 - 2.5), 0, dd), em(0, 0, dd))
		local m = Instance.new("Model") m.Name = "RoboLaser"
		m.PrimaryPart = part(m, "Corpo", V(2.6, 2.6, 2), B * C(0, 3, 0), rgb(150, 156, 172), M.Metal, { CanCollide = false })
		part(m, "Cabeca", V(2, 1.4, 1.6), B * C(0, 5, 0), rgb(175, 180, 195), M.Metal, SEM)
		part(m, "Visor", V(1.7, 0.4, 0.2), B * C(0, 5.1, -0.8), rgb(255, 60, 60), M.Neon, SEM)
		part(m, "Antena", V(0.2, 1.2, 0.2), B * C(0, 6.2, 0), rgb(60, 62, 72), M.Metal, SEM)
		for _, x in { -1.7, 1.7 } do part(m, "Braco", V(0.7, 2, 0.9), B * C(x, 3, 0), rgb(110, 115, 130), M.Metal, SEM) end
		part(m, "Esteira", V(3.2, 1.6, 2.6), B * C(0, 0.8, 0), rgb(40, 42, 50), M.Metal, SEM)
		luz(part(m, "Olho", V(0.9, 0.9, 0.9), B * C(0, 2.7, -1.2), rgb(255, 30, 30), M.Neon, SEM, BOLA), rgb(255, 40, 40), 14, 2)
		local comp = W - 5
		part(m, "Feixe", V(comp, 0.5, 0.5), B * C(0, 2.7, -1.4 - comp / 2) * CFrame.Angles(0, math.pi / 2, 0), rgb(255, 40, 40), M.Neon, SEM)
		m:SetAttribute("Base", m:GetPivot()) m:SetAttribute("Amp", 4.5) m:SetAttribute("Fase", i * 1.25)
		m.Parent = robos
	end
	rotor(0, d + 39, 12, 1.8, 1) rotor(0, d + 93, 12, -2.2, 2)
	d += L
end
pad(7, 30)
do -- helicóptero da fuga
	local H = C(em(0, 0, d - 8))
	part(obby, "Heli", V(7, 5, 10), H * C(0, 4, 0), rgb(40, 110, 200))
	part(obby, "HeliVidro", V(6, 2.6, 0.4), H * C(0, 4.6, 5.1), rgb(170, 220, 255), M.Glass, { Transparency = 0.3 })
	part(obby, "HeliCauda", V(1.6, 1.6, 10), H * C(0, 5, -9), rgb(30, 85, 160))
	part(obby, "HeliHelice", V(24, 0.3, 1.2), H * C(0, 7.6, 0) * CFrame.Angles(0, 0.5, 0), rgb(50, 52, 60), M.Metal, SEM)
	for _, x in { -2.8, 2.8 } do part(obby, "HeliEsqui", V(0.6, 0.6, 10), H * C(x, 0.6, 0), rgb(60, 62, 72), M.Metal) end
end
part(obby, "Abismo", V(120, 2, d + 60), P + V(0, -26, -T / 2 - d / 2 - 30), rgb(200, 45, 20), M.CrackedLava, SEM)
pre.Parent = workspace
return string.format("ok: futebol %d, presidio %d pecas, obby %d studs, altura %.1f", #fut:GetDescendants(), #pre:GetDescendants(), d, h)
