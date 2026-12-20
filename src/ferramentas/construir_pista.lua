-- Grande Circuito, Arena de Destruição, portal e controles dos karts (rodar no modo Edit; refaz tudo do zero)
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local cfg = RS.PistaConfig:Clone()
local P = require(cfg)
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local rng = Random.new(67)
if workspace:FindFirstChild("Pista") and not workspace.Pista:GetAttribute("Grande") then -- guarda a pista antiga
	workspace.Pista.Name = "PistaAntiga"
	workspace.PistaAntiga.Parent = SS
end
for _, n in { "Pista", "Destruicao" } do if workspace:FindFirstChild(n) then workspace[n]:Destroy() end end
local function inst(c, nome, pai) local o = Instance.new(c) o.Name = nome o.Parent = pai return o end
local function part(pai, nome, size, cf, cor, mat, extra)
	local o = Instance.new(extra and extra.Classe or "Part")
	o.Name, o.Size, o.CFrame, o.Color, o.Material, o.Anchored = nome, size, cf, cor, mat or M.SmoothPlastic, true
	o.TopSurface, o.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in extra or {} do if k ~= "Classe" then o[k] = v end end
	o.Parent = pai
	return o
end
local function junta(a, b) local t = {} for k, v in a do t[k] = v end for k, v in b or {} do t[k] = v end return t end
local ENFEITE = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
local MURO = { CanTouch = false, CanQuery = false, Transparency = 1, CastShadow = false }
local CIL, BOLA = Enum.PartType.Cylinder, Enum.PartType.Ball
local EM_PE = CFrame.Angles(0, 0, math.rad(90))
local function texto(p, face, txt, cor, fundo)
	local g = Instance.new("SurfaceGui") g.Face = face g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud = 20 g.Parent = p
	local l = Instance.new("TextLabel") l.Size = UDim2.fromScale(1, 1) l.BackgroundColor3 = fundo or rgb(20, 20, 30) l.BackgroundTransparency = fundo and 0 or 1
	l.Text, l.TextColor3, l.TextScaled, l.Font = txt, cor, true, Enum.Font.FredokaOne l.Parent = g
end

local pista = Instance.new("Folder") pista.Name = "Pista" pista:SetAttribute("Grande", true)
pista.Parent = workspace
local turbos, moedas, caixas = inst("Folder", "Turbos", pista), inst("Folder", "MoedasPista", pista), inst("Folder", "Caixas", pista)
local C, N, MEIA = P.CENTRO, P.N, P.LARGURA / 2
local function zona(i)
	if i > 265 or i < 60 then return 1 elseif i < 98 then return 2 elseif i < 175 then return 3 elseif i < 216 then return 4 end
	return 5
end
local ASFALTO = { rgb(62, 64, 72), rgb(176, 112, 92), rgb(38, 26, 66), rgb(150, 116, 82), rgb(52, 42, 46) }
local ZEBRA = { { rgb(225, 40, 45), rgb(245, 245, 245) }, { rgb(255, 130, 190), rgb(255, 245, 230) }, { rgb(0, 230, 255), rgb(255, 50, 210) }, { rgb(230, 130, 40), rgb(250, 235, 205) }, { rgb(255, 90, 20), rgb(40, 34, 36) } }
local function cfEm(i, lado, alt) -- referência no ponto i olhando para a frente
	local a, b = P.ponto(i), P.ponto(i + 1)
	return CFrame.lookAt(a, b) * CFrame.new(lado or 0, alt or 0, 0)
end
local function cfPlano(i, lado, alt)
	local a, b = P.ponto(i), P.ponto(i + 1)
	return CFrame.lookAt(a, V(b.X, a.Y, b.Z)) * CFrame.new(lado or 0, alt or 0, 0)
end

-------------------------------------------------- chão da ilha
local ilha = inst("Model", "Ilha", pista)
part(ilha, "Base", V(1720, 40, 1100), CFrame.new(C + V(0, -40.6, 0)), rgb(110, 84, 60), M.Ground)
part(ilha, "Grama", V(1720, 20, 1100), CFrame.new(C + V(0, -10.6, 0)), rgb(86, 160, 70), M.Grass)
for _, q in { { -20, 20, 420, 620, rgb(255, 196, 214), M.Sand }, { -560, -330, 600, 440, rgb(226, 186, 120), M.Sand }, { -400, 30, 660, 280, rgb(58, 46, 48), M.Basalt } } do
	part(ilha, "Terreno", V(q[3], 0.4, q[4]), CFrame.new(C + V(q[1], -0.5 + rng:NextNumber(0, 0.12), q[2])), q[5], q[6])
end
part(ilha, "Lava", V(0.6, 190, 190), CFrame.new(C + V(-455, -0.05, 10)) * EM_PE, rgb(255, 90, 10), M.Neon, junta(ENFEITE, { Shape = CIL }))

-------------------------------------------------- asfalto, zebras e barreiras
local trecho
for i = 1, N do
	if i % 12 == 1 then trecho = inst("Model", "Trecho" .. math.ceil(i / 12), pista) task.wait() end
	local z = zona(i)
	local a, b = P.ponto(i), P.ponto(i + 1)
	local comp = (b - a).Magnitude
	local folga = comp * (MEIA + 4) / P.raio[i] + comp * (MEIA + 4) / P.raio[i % N + 1]
	local cf = CFrame.lookAt((a + b) / 2, b)
	part(trecho, "Asfalto", V(P.LARGURA, 2, comp + folga * 0.6 + 0.4), cf * CFrame.new(0, -0.98, 0), ASFALTO[z], z == 3 and M.SmoothPlastic or M.Asphalt, { CustomPhysicalProperties = PhysicalProperties.new(1, 0.1, 0) })
	if i % 2 == 0 then part(trecho, "Faixa", V(0.8, 0.06, 9), cf * CFrame.new(0, 0.06, 0), rgb(255, 255, 255), z == 3 and M.Neon or M.SmoothPlastic, ENFEITE) end
	for _, s in { -1, 1 } do
		local function lado(d) -- segmento paralelo à pista, a "d" do centro
			local p1 = CFrame.lookAt(a, a + (b - P.ponto(i - 1))) * V(s * d, 0, 0)
			local p2 = CFrame.lookAt(b, b + (P.ponto(i + 2) - a)) * V(s * d, 0, 0)
			return CFrame.lookAt((p1 + p2) / 2, p2), (p2 - p1).Magnitude
		end
		local cfz, cz = lado(MEIA - 1.5)
		part(trecho, "Zebra", V(3, 0.3, cz + 0.3), cfz * CFrame.new(0, 0.02, 0), ZEBRA[z][i % 2 + 1], z == 3 and M.Neon or M.SmoothPlastic, ENFEITE)
		local cfb, cb = lado(MEIA + 1)
		part(trecho, "Barreira", V(1.6, 3.2, cb + 0.6), cfb * CFrame.new(0, 1.4, 0), ZEBRA[z][(i + 1) % 2 + 1], M.SmoothPlastic, { CanCollide = false, CanTouch = false, CanQuery = false })
		part(trecho, "Muro", V(3, 44, cb + 1.5), cfb * CFrame.new(s * 0.7, 18, 0), rgb(0, 0, 0), nil, MURO)
	end
	if a.Y - C.Y > 5 and i % 5 == 0 then -- colunas da ponte
		local h = a.Y - C.Y
		for _, s in { -1, 1 } do part(trecho, "Coluna", V(h, 6, 6), CFrame.new(cf * V(s * (MEIA - 6), 0, 0) * V(1, 0, 1) + V(0, C.Y + h / 2 - 2, 0)) * EM_PE, z == 3 and rgb(70, 50, 120) or rgb(140, 140, 150), M.Concrete, { Shape = CIL }) end
	end
end

-------------------------------------------------- largada
local larg = inst("Model", "Largada", pista)
for k = 0, 1 do for c = 0, 15 do
	part(larg, "Xadrez", V(4, 0.08, 4), cfEm(1, -30 + c * 4, 0.08) * CFrame.new(0, 0, -k * 4), (c + k) % 2 == 0 and rgb(250, 250, 250) or rgb(20, 20, 20), nil, ENFEITE)
end end
for _, s in { -1, 1 } do part(larg, "Torre", V(5, 34, 5), cfPlano(1, s * (MEIA + 6), 17), rgb(40, 42, 54), M.Metal) end
local port = part(larg, "Portico", V(P.LARGURA + 18, 10, 3), cfPlano(1, 0, 32), rgb(20, 22, 34), M.SmoothPlastic, { CanCollide = false })
texto(port, Enum.NormalId.Back, "🏁 GRANDE CIRCUITO EXTREMA 🏁", rgb(255, 220, 60), rgb(20, 22, 34))
texto(port, Enum.NormalId.Front, "🏁 EXTREMA AVENTURA 🏁", rgb(255, 220, 60), rgb(20, 22, 34))
for i = 1, 8 do
	local pos, dir = P.em(P.TOTAL - 16 - 15 * math.floor((i - 1) / 2) - (i % 2 == 0 and 6 or 0), i % 2 == 1 and -13 or 13)
	part(larg, "Vaga", V(8, 0.08, 0.8), CFrame.lookAt(pos, pos + dir) * CFrame.new(0, 0.1, -6), rgb(255, 255, 255), nil, ENFEITE)
end

-------------------------------------------------- rampas, escadas e pistas de manobra (no meio; dá para desviar pelos lados)
local obs = inst("Model", "Rampas", pista)
local function cunha(nome, i, recuo, larg2, alt, comp, desce, cor, attr) -- sobe ou desce no sentido da corrida
	local cf = cfEm(i) * CFrame.new(0, alt / 2, -recuo - comp / 2)
	local o = part(obs, nome, V(larg2, alt, comp), desce and cf or cf * CFrame.Angles(0, math.pi, 0), cor, M.SmoothPlastic, { Classe = "WedgePart", CustomPhysicalProperties = PhysicalProperties.new(1, 0.1, 0) })
	if attr then o:SetAttribute("Salto", attr) end
	return cf
end
local function setas(cf, alt, comp, cor)
	local ang = math.atan2(alt, comp)
	for k = -1, 1 do for _, s in { -1, 1 } do
		part(obs, "Seta", V(6, 0.12, 1.4), cf * CFrame.Angles(ang, 0, 0) * CFrame.new(s * 2.2, 0.12, k * 7) * CFrame.Angles(0, s * math.rad(-35), 0), cor, M.Neon, ENFEITE)
	end end
end
for _, r in { { 14, 9, 74 }, { 101, 8, 70 }, { 146, 9, 72 }, { 187, 10, 82 }, { 222, 8, 70 } } do
	local cf = cunha("Rampa", r[1], 0, 22, r[2], 32, false, rgb(255, 170, 30), r[3])
	setas(cf, r[2], 32, rgb(255, 255, 255))
end
for _, i in { 152, 288, 251 } do -- sobe, plataforma, escadaria com corrimão
	cunha("Subida", i, 0, 22, 9, 34, false, rgb(70, 120, 230))
	local topo = cfEm(i) * CFrame.new(0, 4.5, -34 - 24)
	part(obs, "Plataforma", V(22, 9, 48), topo, rgb(60, 90, 190), M.SmoothPlastic)
	texto(part(obs, "Grafite", V(20, 0.06, 24), topo * CFrame.new(0, 4.54, 0), rgb(60, 90, 190), nil, ENFEITE), Enum.NormalId.Top, "🛹 MANOBRA!", rgb(255, 230, 60))
	local desce = cunha("Escada", i, 82, 22, 9, 40, true, rgb(120, 125, 140))
	for k = 0, 9 do
		part(obs, "Degrau", V(22.2, 0.9, 4), cfEm(i) * CFrame.new(0, 9 - 0.9 * k - 0.35, -82 - 4 * k - 2), k % 2 == 0 and rgb(235, 235, 240) or rgb(150, 155, 170), M.Concrete, ENFEITE)
	end
	for _, s in { -1, 1 } do
		local ang = -math.atan2(9, 40)
		part(obs, "Corrimao", V(0.5, 0.5, 42), desce * CFrame.new(s * 10.5, 3, 0) * CFrame.Angles(ang, 0, 0), rgb(255, 60, 160), M.Neon, ENFEITE)
		for k = 0, 3 do part(obs, "Poste", V(0.4, 3, 0.4), cfEm(i) * CFrame.new(s * 10.5, 9 - 2.25 * k - 0.6, -86 - 10 * k), rgb(200, 200, 210), M.Metal, ENFEITE) end
	end
end

-------------------------------------------------- turbos, moedas e caixas
local function turbo(i, lado)
	local p = part(turbos, "Turbo", V(12, 0.14, 18), cfEm(i, lado, 0.12), rgb(0, 220, 255), M.Neon, { CanCollide = false, CanTouch = false, CastShadow = false })
	for k = -1, 1 do for _, s in { -1, 1 } do part(p, "Seta", V(5, 0.1, 1.2), p.CFrame * CFrame.new(s * 1.8, 0.1, k * 5) * CFrame.Angles(0, s * math.rad(-40), 0), rgb(255, 255, 255), M.Neon, ENFEITE) end end
end
for _, q in { { 6, -20 }, { 24, 20 }, { 64, 0 }, { 88, 18 }, { 98, -20 }, { 110, 20 }, { 141, 0 }, { 168, -18 }, { 178, 18 }, { 194, 0 }, { 221, -20 }, { 232, 16 }, { 254, -20 }, { 262, 18 }, { 298, 20 } } do turbo(q[1], q[2]) end
local function fila(i, lado, n, alt)
	for k = 0, n - 1 do
		local pos = P.em((i - 1) * P.PASSO + k * 9, lado)
		part(moedas, "Moeda", V(0.4, 3, 3), CFrame.new(pos + V(0, alt or 2.4, 0)), rgb(255, 210, 40), M.Neon, { Shape = CIL, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
	end
end
for _, q in { { 16, 0, 5, 13 }, { 10, 22, 5 }, { 36, 0, 5 }, { 52, -14, 5 }, { 74, 14, 5 }, { 92, 0, 5 }, { 104, 0, 5, 12 }, { 118, -16, 5 }, { 132, 14, 5 }, { 154, 0, 4, 12 }, { 170, 0, 5 }, { 189, 0, 5, 14 }, { 206, 14, 5 }, { 226, 0, 5 }, { 244, -14, 5 }, { 258, 0, 5 }, { 276, 0, 5 }, { 290, 0, 4, 12 } } do fila(q[1], q[2], q[3], q[4]) end
local function caixa(pai, pos)
	local p = part(pai, "Caixa", V(4.4, 4.4, 4.4), CFrame.new(pos + V(0, 3.6, 0)) * CFrame.Angles(math.rad(35), math.rad(45), 0), rgb(255, 90, 220), M.ForceField, junta(ENFEITE, { CastShadow = false }))
	part(p, "Miolo", V(2, 2, 2), p.CFrame, rgb(255, 230, 70), M.Neon, ENFEITE)
end
for _, i in { 27, 69, 115, 160, 202, 247, 284 } do for _, l in { -21, -7, 7, 21 } do caixa(caixas, (P.em((i - 1) * P.PASSO, l))) end end

-------------------------------------------------- cenário
local cena
local function livre(p, raio) for _, q in P.pontos do if ((q - p) * V(1, 0, 1)).Magnitude < MEIA + raio + 4 then return false end end return math.abs(p.X - C.X) < 850 and math.abs(p.Z - C.Z) < 540 end
local function chao(p) return V(p.X, C.Y - 0.5, p.Z) end
local function arvore(p)
	local h = rng:NextNumber(10, 18)
	part(cena, "Tronco", V(h, 2.4, 2.4), CFrame.new(p + V(0, h / 2, 0)) * EM_PE, rgb(110, 76, 48), M.Wood, { Shape = CIL })
	part(cena, "Copa", Vector3.one * h * 0.95, CFrame.new(p + V(0, h * 1.15, 0)), rgb(rng:NextInteger(50, 90), rng:NextInteger(140, 180), 60), M.Grass, junta(ENFEITE, { Shape = BOLA, CastShadow = true }))
end
local function casquinha(p)
	for k = 0, 4 do part(cena, "Casquinha", V(5, 4 + k * 2.6, 4 + k * 2.6), CFrame.new(p + V(0, 2.5 + k * 5, 0)) * EM_PE, rgb(222, 165, 90), M.SmoothPlastic, { Shape = CIL }) end
	for k, c in { rgb(255, 150, 190), rgb(255, 245, 225), rgb(140, 90, 60) } do part(cena, "Bola", Vector3.one * (21 - k * 3), CFrame.new(p + V(0, 24 + k * 10, 0)), c, nil, { Shape = BOLA }) end
end
local function cupcake(p)
	part(cena, "Forminha", V(10, 18, 18), CFrame.new(p + V(0, 5, 0)) * EM_PE, rgb(90, 200, 230), nil, { Shape = CIL })
	for k = 0, 2 do part(cena, "Creme", V(5, 20 - k * 6, 20 - k * 6), CFrame.new(p + V(0, 12 + k * 4.5, 0)) * EM_PE, rgb(255, 200 - k * 20, 225), nil, { Shape = CIL }) end
	part(cena, "Cereja", Vector3.one * 5, CFrame.new(p + V(0, 26, 0)), rgb(230, 20, 50), nil, { Shape = BOLA })
end
local function anel(cf, r, g, cor, confete) -- rosquinha gigante em volta da pista
	for k = 0, 23 do
		local a = k / 24 * math.pi * 2
		local q = cf * CFrame.Angles(0, 0, a) * CFrame.new(0, r, 0)
		part(cena, "Rosca", V(r * 0.28, g, g), q, cor, nil, junta(ENFEITE, { Shape = CIL }))
		if confete and k % 2 == 0 then part(cena, "Confete", V(0.8, 0.8, 3), q * CFrame.new(0, -g / 2, rng:NextNumber(-3, 3)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Color3.fromHSV(rng:NextNumber(), 0.8, 1), M.Neon, ENFEITE) end
	end
end
local function cacto(p)
	local h = rng:NextNumber(9, 16)
	part(cena, "Cacto", V(h, 3, 3), CFrame.new(p + V(0, h / 2, 0)) * EM_PE, rgb(60, 130, 70), M.Grass, { Shape = CIL })
	for _, s in { -1, 1 } do
		part(cena, "Braco", V(4, 2, 2), CFrame.new(p + V(s * 2.6, h * 0.5, 0)), rgb(60, 130, 70), M.Grass, { Shape = CIL })
		part(cena, "Braco", V(5, 2, 2), CFrame.new(p + V(s * 4, h * 0.5 + 2, 0)) * EM_PE, rgb(60, 130, 70), M.Grass, { Shape = CIL })
	end
end
local function rocha(p, cor, mat)
	for k = 1, 3 do local t = rng:NextNumber(10, 26) part(cena, "Rocha", V(t, t * 1.3, t), CFrame.new(p + V(rng:NextNumber(-6, 6), t * 0.3, rng:NextNumber(-6, 6))) * CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 3), rng:NextNumber(0, 1)), cor, mat) end
end
for i = 1, N, 1 do
	if i % 24 == 1 or not cena then cena = inst("Model", "Cena" .. i, pista) task.wait() end
	local z = zona(i)
	for _, s in { -1, 1 } do
		if z ~= 3 and i % 3 == 0 then
			local p = chao(cfPlano(i, s * (MEIA + rng:NextNumber(22, 60)), 0).Position)
			if livre(p, 12) then
				if z == 1 then arvore(p) elseif z == 2 then (i % 2 == 0 and casquinha or cupcake)(p) elseif z == 4 then (i % 2 == 0 and cacto or rocha)(p, rgb(190, 110, 66), M.Sandstone) else rocha(p, rgb(50, 42, 46), M.Basalt) end
			end
		elseif z == 3 and i % 4 == 0 then -- postes de luz da ponte
			part(cena, "Poste", V(1, 16, 1), cfPlano(i, s * (MEIA + 3), 8), rgb(60, 50, 90), M.Metal, ENFEITE)
			local l = part(cena, "Luz", Vector3.one * 3.4, cfPlano(i, s * (MEIA + 3), 17), ZEBRA[3][(i / 4) % 2 + 1], M.Neon, junta(ENFEITE, { Shape = BOLA }))
			if i % 8 == 0 then local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness, pl.Parent = l.Color, 40, 2, l end
		end
	end
end
cena = inst("Model", "Portais", pista)
anel(cfPlano(66, 0, 12), 46, 13, rgb(255, 130, 190), true)
anel(cfPlano(90, 0, 12), 46, 13, rgb(130, 80, 50), true)
for k, i in { 122, 131, 140, 149, 158, 167 } do -- arcos neon
	local cor = Color3.fromHSV(k / 7, 0.85, 1)
	for _, s in { -1, 1 } do part(cena, "Arco", V(2, 30, 2), cfPlano(i, s * (MEIA + 4), 15), cor, M.Neon, ENFEITE) end
	part(cena, "Arco", V(P.LARGURA + 10, 2, 2), cfPlano(i, 0, 30), cor, M.Neon, ENFEITE)
end
for _, i in { 192, 210 } do -- arcos de pedra
	for _, s in { -1, 1 } do part(cena, "Pilar", V(18, 46, 18), cfPlano(i, s * (MEIA + 14), 18) * CFrame.Angles(0, 0.4, 0), rgb(190, 110, 66), M.Sandstone) end
	part(cena, "Topo", V(P.LARGURA + 60, 14, 20), cfPlano(i, 0, 46), rgb(176, 98, 58), M.Sandstone, { CanCollide = false })
end
-- vulcão no meio da zona 5
local vulcao = C + V(-455, -0.5, 10)
for k = 0, 5 do part(cena, "Vulcao", V(14, 120 - k * 17, 120 - k * 17), CFrame.new(vulcao + V(0, 7 + k * 13, 0)) * EM_PE, k % 2 == 0 and rgb(56, 44, 46) or rgb(70, 52, 50), M.Basalt, { Shape = CIL }) end
local boca = part(cena, "Cratera", V(3, 28, 28), CFrame.new(vulcao + V(0, 79.5, 0)) * EM_PE, rgb(255, 110, 20), M.Neon, junta(ENFEITE, { Shape = CIL }))
local f = Instance.new("ParticleEmitter") f.Rate, f.Lifetime, f.Speed, f.SpreadAngle = 30, NumberRange.new(1.5, 3), NumberRange.new(30, 55), Vector2.new(25, 25)
f.EmissionDirection = Enum.NormalId.Right f.Acceleration = V(0, -30, 0) f.Size = NumberSequence.new(7, 1) f.LightEmission = 1 f.Color = ColorSequence.new(rgb(255, 220, 80), rgb(255, 50, 0)) f.Parent = boca
-- arquibancadas com torcida na reta principal
for _, i in { 298, 306, 4 , 12 } do for _, s in { -1, 1 } do
	for k = 0, 4 do
		local cf = cfPlano(i, s * (MEIA + 16 + k * 5), 2 + k * 3)
		part(cena, "Arquibancada", V(5, 4 + k * 6, 120), cf * CFrame.new(0, -k * 3, -60), k % 2 == 0 and rgb(200, 205, 215) or rgb(170, 176, 190), M.Concrete)
		for q = 1, 12 do part(cena, "Torcedor", V(2, 3.4, 2), cf * CFrame.new(0, 3.6, -4 - q * 9 - rng:NextNumber(0, 3)), Color3.fromHSV(rng:NextNumber(), 0.7, 0.95), nil, ENFEITE) end
	end
end end
for k, n in { "COXINHA TURBO", "PASTEL RACING", "SUCO 67", "KARTS DA BIA" } do
	local b = part(cena, "Placa", V(40, 10, 1), cfPlano(18 + k * 4, 0, 0) * CFrame.new(-(MEIA + 8), 8, 0) * CFrame.Angles(0, math.rad(-60), 0), rgb(255, 255, 255), nil, { CanCollide = false })
	texto(b, Enum.NormalId.Back, n, rgb(255, 255, 255), Color3.fromHSV(k / 5, 0.8, 0.8))
end

-------------------------------------------------- ARENA DE DESTRUIÇÃO
local A = P.ARENA
local ar = Instance.new("Folder") ar.Name = "Destruicao" ar.Parent = workspace
local m = inst("Model", "Estrutura", ar)
local O = A.CENTRO
part(m, "Chao", V(A.X * 2, 4, A.Z * 2), CFrame.new(O + V(0, -2, 0)), rgb(92, 78, 70), M.Slate, { CustomPhysicalProperties = PhysicalProperties.new(1, 0.1, 0) })
part(m, "Fundacao", V(A.X * 2 + 80, 30, A.Z * 2 + 80), CFrame.new(O + V(0, -19.1, 0)), rgb(60, 52, 50), M.Concrete)
for k = 1, 3 do part(m, "Anel", V(0.1, 60 + k * 70, 60 + k * 70), CFrame.new(O + V(0, 0.02 + (4 - k) * 0.03, 0)) * EM_PE, k % 2 == 1 and rgb(190, 70, 30) or rgb(92, 78, 70), M.Slate, junta(ENFEITE, { Shape = CIL })) end
for _, w in { { V(A.X * 2 + 6, 9, 3), V(0, 4.5, A.Z + 1.5) }, { V(A.X * 2 + 6, 9, 3), V(0, 4.5, -A.Z - 1.5) }, { V(3, 9, A.Z * 2 + 6), V(A.X + 1.5, 4.5, 0) }, { V(3, 9, A.Z * 2 + 6), V(-A.X - 1.5, 4.5, 0) } } do
	part(m, "Parede", w[1], CFrame.new(O + w[2]), rgb(120, 60, 40), M.CorrodedMetal)
	part(m, "Borda", V(w[1].X, 0.8, w[1].Z), CFrame.new(O + w[2] + V(0, 5, 0)), rgb(255, 120, 20), M.Neon, ENFEITE)
	part(m, "Muro", V(w[1].X, 60, w[1].Z), CFrame.new(O + w[2] + V(0, 30, 0)), rgb(0, 0, 0), nil, MURO)
	for k = 1, 3 do -- arquibancada
		local f2 = V(math.sign(w[2].X), 0, math.sign(w[2].Z)) * (4 + k * 6)
		part(m, "Arquibancada", V(w[1].X > 3.5 and w[1].X or 6, 4, w[1].Z > 3.5 and w[1].Z or 6), CFrame.new(O + w[2] + f2 + V(0, k * 4, 0)), rgb(150, 150, 160), M.Concrete)
		for q = 1, 14 do
			local j = (q / 15 - 0.5) * 2
			part(m, "Torcedor", V(2, 3.4, 2), CFrame.new(O + w[2] + f2 + V(w[1].X > 3.5 and j * A.X or 0, k * 4 + 3.6, w[1].Z > 3.5 and j * A.Z or 0)), Color3.fromHSV(rng:NextNumber(), 0.7, 0.95), nil, ENFEITE)
		end
	end
end
part(m, "Centro", V(40, 10, 40), CFrame.new(O + V(0, 5, 0)), rgb(80, 84, 96), M.DiamondPlate) -- plataforma com 4 rampas
for k = 0, 3 do
	local cf = CFrame.new(O) * CFrame.Angles(0, k * math.pi / 2, 0)
	local w = part(m, "Subida", V(22, 10, 36), cf * CFrame.new(0, 5, 38), rgb(230, 140, 30), M.DiamondPlate, { Classe = "WedgePart" })
	w.CFrame *= CFrame.Angles(0, math.pi, 0)
end
for _, q in { { 105, 85, 0 }, { -105, 85, 90 }, { 105, -85, 270 }, { -105, -85, 180 } } do -- rampas de salto soltas
	local w = part(m, "Rampa", V(22, 9, 30), CFrame.new(O + V(q[1], 4.5, q[2])) * CFrame.Angles(0, math.rad(q[3]), 0), rgb(255, 190, 40), M.DiamondPlate, { Classe = "WedgePart" })
	w:SetAttribute("Salto", 74)
end
for _, q in { { 150, 0 }, { -150, 0 }, { 0, 112 }, { 0, -112 } } do
	part(m, "Pilar", V(26, 12, 12), CFrame.new(O + V(q[1], 13, q[2])) * EM_PE, rgb(110, 110, 120), M.Concrete, { Shape = CIL })
	part(m, "Fogo", Vector3.one * 7, CFrame.new(O + V(q[1], 28, q[2])), rgb(255, 110, 20), M.Neon, junta(ENFEITE, { Shape = BOLA }))
	local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness, pl.Parent = rgb(255, 130, 40), 60, 3, m.Fogo
end
local caixasA, caixotes = inst("Folder", "Caixas", ar), inst("Folder", "Caixotes", ar)
caixa(caixasA, O + V(0, 10, 0))
for _, q in { { 60, 110 }, { -60, 110 }, { 60, -110 }, { -60, -110 }, { 120, 40 }, { -120, 40 }, { 120, -40 }, { -120, -40 } } do caixa(caixasA, O + V(q[1], 0, q[2])) end
for k = 1, 18 do
	local a = k / 18 * math.pi * 2
	local p = part(caixotes, "Caixote", V(6, 6, 6), CFrame.new(O + V(math.cos(a) * (k % 2 == 0 and 168 or 72), 3, math.sin(a) * (k % 2 == 0 and 130 or 78))) * CFrame.Angles(0, a, 0), rgb(170, 120, 70), M.WoodPlanks, ENFEITE)
	p.CastShadow = true
end

-------------------------------------------------- portal no lobby
local lobby = workspace.Lobby
for _, suf in { "", "_Moldura", "_Placa" } do
	local v = lobby:FindFirstChild("PortalDestruicao" .. suf) if v then v:Destroy() end
	local o = lobby["PortalFutebol" .. suf]:Clone()
	o.Name = "PortalDestruicao" .. suf
	o.CFrame = o.CFrame + V(0, 0, 52)
	if suf == "" then o.Color = rgb(255, 80, 20) end
	local t = o:FindFirstChildWhichIsA("TextLabel", true)
	if t then t.Text = "💥 DESTRUIÇÃO" end
	for _, d in o:GetDescendants() do if d:IsA("Light") then d.Color = rgb(255, 80, 20) end end
	o.Parent = lobby
end
lobby.PortalCorrida_Placa:FindFirstChildWhichIsA("TextLabel", true).Text = "🏎️ GRANDE CIRCUITO"

-------------------------------------------------- controles e remoto
if not RS.Remotes:FindFirstChild("Kart") then inst("RemoteEvent", "Kart", RS.Remotes) end
if RS.Inputs:FindFirstChild("KartContext") then RS.Inputs.KartContext:Destroy() end
local ctx = Instance.new("InputContext") ctx.Name, ctx.Enabled, ctx.Sink, ctx.Priority = "KartContext", false, true, 2800
for nome, teclas in { Tiro = { "F", "ButtonR1", "MouseLeftButton" }, Item = { "E", "ButtonX" }, Pulo = { "Space", "ButtonA" }, Drift = { "LeftShift", "ButtonL1" }, Voltar = { "R", "ButtonY" } } do
	local a = Instance.new("InputAction") a.Name, a.Type = nome, Enum.InputActionType.Bool
	for _, t in teclas do
		local ok, k = pcall(function() return Enum.KeyCode[t] end)
		if ok then local b = Instance.new("InputBinding") b.Name, b.KeyCode, b.Parent = t, k, a end
	end
	a.Parent = ctx
end
ctx.Parent = RS.Inputs
cfg:Destroy()
local n1, n2 = 0, 0
for _, d in pista:GetDescendants() do if d:IsA("BasePart") then n1 += 1 end end
for _, d in ar:GetDescendants() do if d:IsA("BasePart") then n2 += 1 end end
return "pista " .. n1 .. " arena " .. n2 .. " tiro " .. #ctx.Tiro:GetChildren()
