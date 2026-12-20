-- BUEIRO DA MANSÃO: jacarés que dão bote, ratazanas, tentáculos no ritmo e a MÃE DO ESGOTO, que guarda o motor.
-- Nichos de luz azul escondem o jogador por alguns segundos. Cada golpe tira 1 coração.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local Itens = require(script.Parent.Itens)
local mansao = workspace:WaitForChild("Mansao")
local esgoto = mansao:WaitForChild("Esgoto")
local rota, nichos = esgoto:WaitForChild("Rota"), esgoto:WaitForChild("Nichos"):GetChildren()
local E = require(script.Parent.MansaoEstado)
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")
local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local BOLA, CIL = Enum.PartType.Ball, Enum.PartType.Cylinder
local rng = Random.new()
local CHAO = -45
local TEMPO_NICHO = 10
local pasta = Instance.new("Folder")
pasta.Name = "Criaturas"
pasta.Parent = esgoto

local function modelo(nome, montar)
	local m = Instance.new("Model")
	m.Name = nome
	local function f(n, size, cf, cor, mat, shape)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material = n, size, cf, cor, mat or M.SmoothPlastic
		if shape then p.Shape = shape end
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.Parent = m
		return p
	end
	m.PrimaryPart = f("Nucleo", V(1, 1, 1), C(), rgb(0, 0, 0))
	m.PrimaryPart.Transparency = 1
	montar(f)
	return m
end
local function luz(p, cor, r, b) local l = Instance.new("PointLight") l.Color, l.Range, l.Brightness, l.Parent = cor, r, b, p return l end

-- origem no chão, frente = -Z
local function jacare(f)
	local pele, barriga = rgb(196, 204, 176), rgb(232, 226, 200)
	f("Corpo", V(5, 2.6, 9), C(0, 2, 1), pele, M.Slate) f("Barriga", V(4.4, 1, 8.6), C(0, 0.9, 1), barriga)
	f("Pescoco", V(4, 2.2, 3), C(0, 2, -4.6), pele, M.Slate)
	f("Focinho", V(3.2, 1, 6), C(0, 2.5, -8.4) * A(0.16, 0, 0), pele, M.Slate) f("Queixo", V(3, 0.7, 5.6), C(0, 1, -8.2), barriga)
	for i = 0, 5 do for _, s in { -1, 1 } do f("Dente", V(0.3, 0.8, 0.3), C(s * 1.35, 1.75, -6.2 - i * 0.9), rgb(250, 248, 235)) end end
	for _, s in { -1, 1 } do
		f("Olho", V(1, 1, 1), C(s * 1.3, 3.7, -5.4), rgb(255, 40, 30), M.Neon, BOLA) f("Pupila", V(0.2, 0.8, 0.3), C(s * 1.35, 3.75, -5.85), rgb(10, 5, 5))
		for _, z in { -2, 4 } do f("Pata", V(1.5, 1.6, 1.8), C(s * 3, 0.9, z), pele, M.Slate) f("Garra", V(1.6, 0.4, 0.8), C(s * 3.1, 0.2, z - 1.1), rgb(60, 56, 46)) end
	end
	for i = 0, 5 do f("Crista", V(0.5, 1, 1), C(0, 3.5, -2 + i * 1.6) * A(0.6, 0, 0), rgb(120, 140, 96), M.Slate) end
	for i = 0, 4 do f("Cauda", V(3.6 - i * 0.65, 2 - i * 0.3, 2.2), C(math.sin(i * 0.7) * 1.2, 1.8 - i * 0.12, 6.4 + i * 1.9) * A(0, i * 0.12, 0), pele, M.Slate) end
end
local function rato(f)
	local pelo = rgb(70, 60, 56)
	f("Corpo", V(2.8, 2.6, 4.4), C(0, 1.6, 0.6), pelo, M.Fabric, BOLA) f("Anca", V(3.2, 3, 3.2), C(0, 1.8, 1.6), pelo, M.Fabric, BOLA)
	f("Cabeca", V(2, 1.8, 2.6), C(0, 2, -2), pelo, M.Fabric) f("Focinho", V(1.1, 0.9, 1.4), C(0, 1.7, -3.6), rgb(150, 110, 105)) f("Nariz", V(0.5, 0.5, 0.5), C(0, 1.9, -4.3), rgb(230, 110, 120), nil, BOLA)
	for _, s in { -1, 1 } do
		f("Orelha", V(0.3, 1.3, 1.3), C(s * 1, 3.2, -1.4) * A(0, s * 0.6, 0), rgb(190, 130, 130), nil, CIL) f("Olho", V(0.5, 0.5, 0.5), C(s * 0.75, 2.4, -3.1), rgb(255, 50, 30), M.Neon, BOLA)
		f("Dentao", V(0.3, 0.8, 0.2), C(s * 0.2, 1.1, -4), rgb(245, 235, 180)) for _, z in { -0.8, 2 } do f("Pata", V(0.5, 0.8, 0.9), C(s * 1.1, 0.4, z), rgb(190, 130, 130)) end
	end
	for i = 0, 4 do f("Rabo", V(0.45 - i * 0.06, 0.45 - i * 0.06, 1.4), C(math.sin(i * 0.9) * 0.6, 1 - i * 0.1, 3.8 + i * 1.2) * A(0, math.cos(i * 0.9) * 0.4, 0), rgb(200, 140, 140)) end
end
local olhosMae = {}
local function mae(f)
	local pele, pintas = rgb(96, 130, 70), rgb(150, 190, 60)
	f("Corpo", V(15, 12, 15), C(0, 5, 0), pele, M.Slate, BOLA) f("Papo", V(12, 7, 7), C(0, 3.5, -5), rgb(190, 200, 120), nil, BOLA) f("Cabeca", V(12, 8, 10), C(0, 9, -3), pele, M.Slate, BOLA)
	f("Boca", V(9, 1.8, 1), C(0, 7, -7.6), rgb(70, 5, 20))
	for i = -4, 4 do f("Dente", V(0.6, 1.1, 0.5), C(i * 0.95, 7.6, -8), rgb(245, 240, 215)) f("Dente", V(0.6, 0.9, 0.5), C(i * 0.95, 6.4, -8), rgb(245, 240, 215)) end
	for i, q in { { -3.2, 12, 3.2 }, { 3.2, 12, 3.2 }, { 0, 12.6, 2.6 }, { -5, 9.6, 1.8 }, { 5, 9.6, 1.8 } } do -- cinco olhos que abrem e fecham
		f("Orbita", V(q[3], q[3], q[3]) * 1.15, C(q[1], q[2], -5.4), rgb(60, 84, 46), M.Slate, BOLA)
		olhosMae[i] = f("OlhoMae", V(q[3], q[3], q[3]), C(q[1], q[2], -5.9), rgb(60, 84, 46), M.Slate, BOLA)
	end
	for i = 1, 14 do local a = i * 2.4 f("Verruga", V(1.4, 1.4, 1.4), C(math.cos(a) * 6.6, 5 + (i % 5), math.sin(a) * 6.4 + 1), pintas, M.Neon, BOLA) end
	for _, s in { -1, 1 } do f("Braco", V(3, 3, 8), C(s * 7.4, 1.6, -4) * A(0, s * 0.3, 0), pele, M.Slate, BOLA) for k = -1, 1 do f("Garra", V(0.6, 0.6, 2), C(s * 7 + k * 0.9, 0.5, -8), rgb(50, 44, 34)) end end
end

---------------------------------------------------------------- mapa
local vizinhos = {}
for _, n in rota:GetChildren() do vizinhos[n] = vizinhos[n] or {} end
for _, n in rota:GetChildren() do
	for _, l in string.split(n:GetAttribute("Liga") or "", ",") do
		local o = l ~= "" and rota:FindFirstChild(l)
		if o then table.insert(vizinhos[n], o) table.insert(vizinhos[o], n) end
	end
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
do
	local t = {}
	for _, d in esgoto.Tuneis:GetDescendants() do if d:IsA("BasePart") and d.Name == "Parede" then table.insert(t, d) end end
	params.FilterDescendantsInstances = t
end
local function livre(a, b) return workspace:Raycast(a, b - a, params) == nil end
local function plano(p, y) return V(p.X, y or CHAO + 3, p.Z) end
local function maisPerto(pos)
	local melhor, d = rota.A3, math.huge
	for n in vizinhos do
		local dist = (n.Position - pos).Magnitude
		if dist < d and livre(pos, n.Position) then melhor, d = n, dist end
	end
	return melhor
end
local function longe(alvos, min)
	local t = {}
	for n in vizinhos do
		local ok = true
		for _, a in alvos do if (a.pos - n.Position).Magnitude < min then ok = false end end
		if ok then table.insert(t, n) end
	end
	return #t > 0 and t[rng:NextInteger(1, #t)] or rota.G1
end

---------------------------------------------------------------- jogadores
local invul, noNicho, avisou = E.invul, {}, {}
local function acertar(p, tipo, frase)
	invul[p] = os.clock() + 5.5
	local vidas = (p:GetAttribute("VidasTerror") or 3) - 1
	p:SetAttribute("MonstroTipo", tipo)
	p:SetAttribute("VidasTerror", vidas)
	if vidas > 0 then
		susto:FireClient(p, tipo, true)
		Util.big(p, frase .. (vidas == 1 and " ÚLTIMO CORAÇÃO!" or " Restam 2 corações"), 2)
	end
end
local function emNicho(pos)
	for _, z in nichos do
		local d = pos - z.Position
		if math.abs(d.X) < 3.5 and math.abs(d.Z) < 3.5 then return true end
	end
	return false
end

---------------------------------------------------------------- criaturas
local bichos, tent, maeM = {}, {}, nil
local TIPOS = {
	Jacare = { build = jacare, andar = 9, raio = 4.4, frase = "🐊 O jacaré te mordeu!" },
	Rato = { build = rato, andar = 10, cacar = 14.5, raio = 3.2, frase = "🐀 A ratazana te mordeu!" },
}
local function criar(alvos)
	pasta:ClearAllChildren()
	bichos, tent, olhosMae = {}, {}, {}
	for _, tipo in { "Jacare", "Jacare", "Rato", "Rato", "Rato" } do
		local m = modelo(tipo, TIPOS[tipo].build)
		luz(m.PrimaryPart, rgb(255, 70, 40), 12, 1.2)
		local n = longe(alvos, 60)
		m.Parent = pasta
		table.insert(bichos, { m = m, tipo = tipo, t = TIPOS[tipo], no = n, pos = n.Position, olhar = Vector3.zAxis, estado = "ronda" })
	end
	for i, q in { { -475, -523, "x" }, { -378, -523, "x" }, { -331, -462, "z" }, { -372, -439, "x" }, { -460, -439, "x" }, { -450, -545, "z" } } do -- barreiras de tentáculos
		local m = modelo("Tentaculos", function(f)
			for k = -1, 1 do
				for s = 0, 6 do
					local r = 2.3 - s * 0.27
					f("Tentaculo", V(r, r, r), C(k * 4.2 + math.sin(s * 0.9 + k) * 0.7, s * 1.45, 0), s % 2 == 0 and rgb(120, 40, 110) or rgb(150, 60, 130), nil, BOLA)
					if s > 0 and s < 6 then f("Ventosa", V(0.6, 0.6, 0.6), C(k * 4.2 + math.sin(s * 0.9 + k) * 0.7, s * 1.45, -r * 0.45), rgb(255, 170, 200), nil, BOLA) end
				end
			end
		end)
		local base = C(q[1], CHAO, q[2]) * A(0, q[3] == "x" and math.pi / 2 or 0, 0)
		m:PivotTo(base - V(0, 14, 0))
		m.Parent = pasta
		local aviso = Instance.new("Part")
		aviso.Name, aviso.Size, aviso.CFrame, aviso.Color, aviso.Material, aviso.Transparency = "AvisoTentaculo", V(13, 0.2, 4), base + V(0, 0.3, 0), rgb(255, 40, 40), M.Neon, 1
		aviso.Anchored, aviso.CanCollide, aviso.CanTouch, aviso.CanQuery = true, false, false, false
		aviso.Parent = pasta
		tent[i] = { m = m, base = base, aviso = aviso, fase = i * 1.3, h = 0, x = q[1], z = q[2], eixo = q[3] }
	end
	maeM = modelo("MaeDoEsgoto", mae)
	maeM:PivotTo(CFrame.lookAt(V(-543, CHAO, -441.5), V(-500, CHAO, -441.5)))
	luz(olhosMae[3], rgb(255, 40, 30), 30, 0)
	maeM.Parent = pasta
end

local function pintarOlhos(cor, mat, brilho)
	for _, o in olhosMae do o.Color, o.Material = cor, mat end
	local l = olhosMae[3]:FindFirstChildOfClass("PointLight")
	l.Color, l.Brightness = cor, brilho
end
local faseMae, proxMae = "dorme", 0
local function cicloMae(alvos, agora)
	if agora > proxMae then
		if faseMae == "dorme" then
			faseMae, proxMae = "acorda", agora + 0.8
			pintarOlhos(rgb(255, 210, 40), M.Neon, 1.5)
			for _, a in alvos do if a.toca then Util.big(a.p, "🟡 PARE!", 0.8) end end
		elseif faseMae == "acorda" then
			faseMae, proxMae = "olha", agora + rng:NextNumber(2, 3)
			pintarOlhos(rgb(255, 30, 20), M.Neon, 3)
			for _, a in alvos do if a.toca then Util.big(a.p, "🔴 NÃO SE MEXA!", 1.8) end end
		else
			faseMae, proxMae = "dorme", agora + rng:NextNumber(2.6, 4)
			pintarOlhos(rgb(60, 84, 46), M.Slate, 0)
			for _, a in alvos do if a.toca then Util.big(a.p, "🟢 ANDE!", 1) end end
		end
	end
	if faseMae ~= "olha" or Itens.tonto(V(-543, CHAO + 3, -441.5)) then return end
	for _, a in alvos do
		if a.toca and a.livre and (a.root.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude > 3 then
			Util.teleport(a.p, CFrame.lookAt(V(-510, CHAO + 3.5, -439), V(-530, CHAO + 3.5, -439)))
			acertar(a.p, "Mae", "👁️ A MÃE DO ESGOTO te viu!")
			a.livre = false
		end
	end
end

local function andar(b, destino, vel, dt)
	local d = (destino - b.pos) * V(1, 0, 1)
	local passo = vel * dt
	if d.Magnitude > 0.05 then b.olhar = d.Unit end
	local chegou = d.Magnitude <= passo
	b.pos = chegou and plano(destino) or b.pos + d.Unit * passo
	return chegou
end
local function pensar(b, alvos, agora, dt)
	if Itens.tonto(b.pos) then return end
	local alvo, dist = nil, b.tipo == "Jacare" and 58 or 40
	for _, a in alvos do
		local d = (a.pos - b.pos).Magnitude
		if a.livre and a.visivel and d < dist and livre(b.pos, a.pos) then alvo, dist = a, d end
	end
	local ronda = false
	if b.estado == "mira" then -- avisa antes do bote
		if alvo and agora < b.ate - 0.5 then -- trava a mira meio segundo antes: dá para desviar
			b.mira = alvo.pos
			b.olhar = ((b.mira - b.pos) * V(1, 0, 1)).Unit
		end
		if agora > b.ate then
			local dir = ((b.mira - b.pos) * V(1, 0, 1)).Unit
			local alcance = (b.mira - b.pos).Magnitude + 14
			local h = workspace:Raycast(b.pos, dir * alcance, params)
			b.alvoBote = h and h.Position - dir * 5 or b.pos + dir * alcance
			b.estado, b.ate = "bote", agora + 3
		end
	elseif b.estado == "bote" then
		if andar(b, b.alvoBote, 34, dt) or agora > b.ate then b.estado, b.ate = "cansado", agora + 2.6 end
	elseif b.estado == "cansado" then
		if agora > b.ate then b.estado, b.prox = "ronda", maisPerto(b.pos) end
	elseif b.tipo == "Jacare" and alvo and agora > (b.ate or 0) then
		b.estado, b.ate, b.mira = "mira", agora + 0.9, alvo.pos
		Util.big(alvo.p, "🐊 ELE VAI DAR O BOTE! SAIA DA FRENTE!", 1)
	elseif b.tipo == "Rato" and alvo and agora > (b.folga or 0) then
		b.desde = b.desde or agora
		b.perdido = true
		andar(b, alvo.pos, b.t.cacar, dt)
		if agora - b.desde > 5 then b.desde, b.folga = nil, agora + 3.5 end
	else
		ronda = true
	end
	if ronda then
		b.desde = nil
		if b.perdido then b.perdido, b.prox = nil, maisPerto(b.pos) end
		if not b.prox then
			local op = {}
			for _, v in vizinhos[b.no] do if v ~= b.ant or #vizinhos[b.no] == 1 then table.insert(op, v) end end
			b.prox = op[rng:NextInteger(1, #op)]
		end
		if andar(b, b.prox.Position, b.t.andar, dt) then b.ant, b.no, b.prox = b.no, b.prox, nil end
	end
	local pulo = (b.estado == "cansado" or b.estado == "mira") and 0 or math.abs(math.sin(agora * (b.tipo == "Rato" and 14 or 8))) * 0.35
	local p = V(b.pos.X, CHAO + pulo, b.pos.Z)
	b.m:PivotTo(CFrame.lookAt(p, p + b.olhar) * A(b.estado == "mira" and 0.12 or 0, 0, math.sin(agora * 6) * 0.04))
	for _, a in alvos do
		if a.livre and not a.nicho and (a.pos - b.pos).Magnitude < b.t.raio then
			a.livre = false
			acertar(a.p, b.tipo, b.t.frase)
			if b.tipo == "Rato" then b.no = longe(alvos, 60) b.pos, b.prox, b.ant = b.no.Position, nil, nil end
		end
	end
end

task.spawn(function()
	while true do
		local dt = math.min(task.wait(0.05), 0.2)
		local agora = os.clock()
		local alvos = {}
		for _, p in Players:GetPlayers() do
			local _, r = Util.alive(p)
			if not r or p:GetAttribute("Modo") ~= "Terror" then
				noNicho[p], avisou[p] = nil, nil
				continue
			end
			if r.Position.Y > -31 or p:GetAttribute("NoElevador") then noNicho[p] = nil continue end
			if not avisou[p] then
				avisou[p] = true
				invul[p] = agora + 3
				Util.big(p, "🕳️ O BUEIRO... Luz AZUL é esconderijo. Cuidado onde pisa!", 4)
			end
			local n = emNicho(r.Position)
			if n then noNicho[p] = noNicho[p] or agora elseif noNicho[p] then noNicho[p] = nil end
			local seguro = n and agora - noNicho[p] < TEMPO_NICHO
			if n and not seguro and agora - noNicho[p] < TEMPO_NICHO + 0.1 then Util.big(p, "👃 Sentiram seu cheiro! SAIA DAÍ!", 1.5) end
			table.insert(alvos, { p = p, root = r, pos = plano(r.Position), nicho = seguro, livre = agora > (invul[p] or 0), visivel = not seguro and not Itens.invisivel(p),
				toca = r.Position.X < -521 and r.Position.Z > -467 and r.Position.Z < -418, y = r.Position.Y })
		end
		if #alvos == 0 then
			if #bichos > 0 then pasta:ClearAllChildren() bichos, tent = {}, {} end
			continue
		end
		if #bichos == 0 then criar(alvos) end
		for _, b in bichos do pensar(b, alvos, agora, dt) end
		for _, t in tent do -- sobem e descem no ritmo: passe quando estiverem embaixo
			local c = (agora + t.fase) % 5.4
			local quer = c < 2.2 and 1 or 0
			t.h += math.clamp(quer - t.h, -dt * 4, dt * 5)
			t.aviso.Transparency = c > 4.5 and 0.35 or 1
			t.m:PivotTo((t.base - V(0, 14 * (1 - t.h), 0)) * A(0, 0, math.sin(agora * 3 + t.fase) * 0.05))
			if t.h > 0.45 then
				for _, a in alvos do
					local d = a.pos - V(t.x, 0, t.z)
					local longo, lado = t.eixo == "x" and d.X or d.Z, t.eixo == "x" and d.Z or d.X
					if a.livre and math.abs(longo) < 2.2 and math.abs(lado) < 7 and a.y < CHAO + 11 then
						a.livre = false
						acertar(a.p, "Tentaculo", "🐙 O tentáculo te pegou!")
					end
				end
			end
		end
		cicloMae(alvos, agora)
	end
end)
Players.PlayerRemoving:Connect(function(p) invul[p], noNicho[p], avisou[p] = nil, nil, nil end)
