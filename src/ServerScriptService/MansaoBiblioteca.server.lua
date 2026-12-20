-- BIBLIOTECA MALDITA: labirinto de estantes sorteado a cada rodada, com passagens secretas e armadilhas.
-- O BONECO corre pelos corredores; a BONECA voa por cima das estantes e mergulha. Os dois têm asas de morcego e faca.
-- Aqui só existe a posição deles (peça "Nucleo"); quem desenha e anima é o BibliotecaClient.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Itens = require(script.Parent.Itens)
local E = require(script.Parent.MansaoEstado)
local mansao = workspace:WaitForChild("Mansao")
local bib = mansao:WaitForChild("Biblioteca")
local pool = mansao:WaitForChild("PontosItens"):WaitForChild("Biblioteca")
local V, C, A, rgb, M = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, Enum.Material
local N, CASA, CHAO, X0, Z0 = 11, 10, 1, -374, -587
local ALT = 13
local TEMPO_CANTO, PREMIO_LIVRO = 8, 200
local rng = Random.new()
local bonecos = Instance.new("Folder")
bonecos.Name = "Bonecos"
bonecos.Parent = bib
local MAD, MAD2 = rgb(74, 48, 32), rgb(52, 33, 23)
local LIVROS = { rgb(140, 36, 40), rgb(40, 74, 110), rgb(48, 100, 62), rgb(134, 94, 40), rgb(92, 48, 110), rgb(170, 148, 108), rgb(60, 56, 64) }
local DIRS = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }

local aberto, cantos, paredes = {}, {}, nil
local function id(x, z) return (z - 1) * N + x end
local function xz(c) return (c - 1) % N + 1, (c - 1) // N + 1 end
local function pos(c, y) local x, z = xz(c) return V(X0 + (x - 0.5) * CASA, CHAO + (y or 0), Z0 + (z - 0.5) * CASA) end
local function casa(p) return id(math.clamp(math.floor((p.X - X0) / CASA) + 1, 1, N), math.clamp(math.floor((p.Z - Z0) / CASA) + 1, 1, N)) end
local INICIO, GARAGEM = id(1, 5), id(6, 11)
local function distancias(de)
	local dist, fila, i = { [de] = 0 }, { de }, 1
	while fila[i] do
		local c = fila[i]
		i += 1
		for _, v in aberto[c] do if not dist[v] then dist[v] = dist[c] + 1 table.insert(fila, v) end end
	end
	return dist
end
local function ligar(a, b) if not table.find(aberto[a], b) then table.insert(aberto[a], b) table.insert(aberto[b], a) end end

local function part(pai, nome, size, cf, cor, mat, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nome, size, cf, cor, mat or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = pai
	return p
end
local function prompt(p, acao, objeto, dist)
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText, pp.ObjectText, pp.HoldDuration, pp.MaxActivationDistance, pp.RequiresLineOfSight = acao, objeto, 0.25, dist or 7, false
	pp.Parent = p
	return pp
end

-- estante com livros dos dois lados; a secreta desce para o chão quando puxam o livro vermelho
local function estante(pai, cf, secreta)
	local e = part(pai, "Estante", V(8.4, ALT, 1.5), cf * C(0, ALT / 2, 0), MAD, M.WoodPlanks)
	e.CanCollide, e.CanQuery = true, true
	for n = 0, 3 do
		local corte, h = rng:NextNumber(2.6, 5.4), 2.3
		local y = 0.5 + n * 3.1
		local a, b = rng:NextInteger(1, #LIVROS), rng:NextInteger(1, #LIVROS)
		for k, q in { { -3.9, -3.9 + corte, a }, { -3.9 + corte + 0.12, 3.9, b } } do
			local h2 = h - (k + n) % 2 * 0.35
			local l = part(e, "Livros", V(q[2] - q[1], h2, 1.8), cf * C((q[1] + q[2]) / 2, y + h2 / 2, 0), LIVROS[q[3]], M.Fabric)
			if secreta then
				l.Anchored, l.Massless = false, true
				local w = Instance.new("WeldConstraint") w.Part0, w.Part1, w.Parent = e, l, l
			end
		end
	end
	if secreta then
		local l = part(e, "LivroVermelho", V(0.7, 2, 2.4), cf * C(rng:NextNumber(-2, 2), 4.7, 0), rgb(255, 40, 50), M.Neon)
		l.Anchored, l.Massless = false, true
		local w = Instance.new("WeldConstraint") w.Part0, w.Part1, w.Parent = e, l, l
		local luz = Instance.new("PointLight") luz.Color, luz.Range, luz.Brightness, luz.Parent = rgb(255, 60, 60), 8, 1.2, l
		local pp = prompt(l, "Puxar o livro", "Passagem secreta")
		local fechada = e.CFrame
		pp.Triggered:Connect(function(player)
			if player:GetAttribute("Modo") ~= "Terror" or not pp.Enabled then return end
			pp.Enabled = false
			e.CanCollide, e.CanQuery = false, false
			TweenService:Create(e, TweenInfo.new(0.7), { CFrame = fechada - V(0, ALT + 0.3, 0) }):Play()
			Util.big(player, "📕 Uma PASSAGEM SECRETA! Ela fecha logo...", 1.5)
			task.delay(5, function()
				local alguem = true
				while alguem and e.Parent do -- não fecha em cima de ninguém
					alguem = false
					for _, p in Players:GetPlayers() do local _, r = Util.alive(p) if r and (r.Position - cf.Position).Magnitude < 5.5 then alguem = true end end
					if alguem then task.wait(0.3) end
				end
				if not e.Parent then return end
				e.CanCollide, e.CanQuery = true, true
				TweenService:Create(e, TweenInfo.new(0.4), { CFrame = fechada }):Play()
				task.wait(0.5)
				pp.Enabled = true
			end)
		end)
	end
	return e
end

local function gerar(dinamico)
	local pasta = Instance.new("Folder")
	pasta.Name = "Labirinto"
	pasta.Parent = dinamico
	paredes = Instance.new("Folder")
	paredes.Name = "Estantes"
	paredes.Parent = pasta
	aberto, cantos = {}, {}
	for c = 1, N * N do aberto[c] = {} end
	local visto, pilha = { [INICIO] = true }, { INICIO }
	while #pilha > 0 do
		local c = pilha[#pilha]
		local x, z = xz(c)
		local op = {}
		for _, d in DIRS do
			local nx, nz = x + d[1], z + d[2]
			if nx >= 1 and nx <= N and nz >= 1 and nz <= N and not visto[id(nx, nz)] then table.insert(op, id(nx, nz)) end
		end
		if #op == 0 then table.remove(pilha) else
			local p = op[rng:NextInteger(1, #op)]
			visto[p] = true
			ligar(c, p)
			table.insert(pilha, p)
		end
	end
	for _ = 1, 20 do -- voltas: sem elas todo beco seria o fim
		local x, z = rng:NextInteger(1, N - 1), rng:NextInteger(1, N - 1)
		ligar(id(x, z), rng:NextNumber() < 0.5 and id(x + 1, z) or id(x, z + 1))
	end

	-- paredes; as que separam casas muito distantes viram passagens secretas
	local muros, cantosUsados = {}, {}
	for c = 1, N * N do
		local x, z = xz(c)
		for k = 1, 2 do
			local nx, nz = x + DIRS[k][1], z + DIRS[k][2]
			if nx <= N and nz <= N and not table.find(aberto[c], id(nx, nz)) then
				table.insert(muros, { a = c, b = id(nx, nz), cf = C((pos(c) + pos(id(nx, nz))) / 2) * A(0, k == 1 and math.pi / 2 or 0, 0) })
				local px, pz = X0 + (k == 1 and x or x - 1) * CASA, Z0 + (k == 1 and z - 1 or z) * CASA
				cantosUsados[px .. "," .. pz] = V(px, 0, pz)
				cantosUsados[(k == 1 and px or px + CASA) .. "," .. (k == 1 and pz + CASA or pz)] = V(k == 1 and px or px + CASA, 0, k == 1 and pz + CASA or pz)
			end
		end
	end
	rng:Shuffle(muros)
	local secretas, ondeSecreta = 0, {}
	for _, m in muros do
		local s = false
		if secretas < 12 and distancias(m.a)[m.b] >= 8 then
			s = true
			for _, o in ondeSecreta do if (o - m.cf.Position).Magnitude < 18 then s = false end end
		end
		if s then secretas += 1 table.insert(ondeSecreta, m.cf.Position) end
		estante(paredes, m.cf, s)
	end
	for _, p in cantosUsados do
		local q = part(paredes, "Pilar", V(1.7, ALT + 0.6, 1.7), C(p.X, CHAO + (ALT + 0.6) / 2, p.Z), MAD2, M.Wood)
		q.CanCollide, q.CanQuery = true, true
	end

	-- casas livres, longe da entrada e das peças
	local dist, usado = distancias(INICIO), { [GARAGEM] = true }
	for _, o in pool:GetChildren() do usado[casa(o.Position)] = true end
	local livres = {}
	for c = 1, N * N do if not usado[c] and dist[c] >= 3 then table.insert(livres, c) end end
	rng:Shuffle(livres)
	local function tirar() return table.remove(livres) end
	for _ = 1, 5 do -- cantinhos de leitura: luz azul esconde por alguns segundos
		local c = tirar()
		cantos[c] = true
		part(pasta, "TapeteAzul", V(0.14, 7.6, 7.6), C(pos(c, 0.1)) * A(0, 0, math.pi / 2), rgb(40, 110, 220), M.Neon, Enum.PartType.Cylinder).Transparency = 0.35
		local l = part(pasta, "LuzAzul", V(1, 1, 1), C(pos(c, 10)), rgb(90, 180, 255), M.Neon, Enum.PartType.Ball)
		local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness, pl.Parent = rgb(90, 180, 255), 16, 2, l
		part(pasta, "Poltrona", V(2.6, 1.6, 2.4), C(pos(c, 0.9)) * C(2.4, 0, 2.4) * A(0, 0.8, 0), rgb(50, 80, 140), M.Fabric)
		part(pasta, "Encosto", V(2.6, 3.4, 0.7), C(pos(c, 2)) * C(2.4, 0, 2.4) * A(0, 0.8, 0) * C(0, 0, 1.2), rgb(50, 80, 140), M.Fabric)
	end
	do -- livro dourado
		local c = tirar()
		part(pasta, "Pedestal", V(2, 2.6, 2), C(pos(c, 1.3)), rgb(96, 92, 104), M.Marble)
		local l = part(pasta, "LivroDourado", V(1.6, 0.6, 2.2), C(pos(c, 3.3)) * A(0.3, 0.6, 0), rgb(255, 205, 60), M.Neon)
		local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness, pl.Parent = rgb(255, 205, 60), 14, 1.6, l
		prompt(l, "Pegar", "Livro Dourado").Triggered:Connect(function(player)
			if player:GetAttribute("Modo") ~= "Terror" or not l.Parent then return end
			l:Destroy()
			PlayerData.addCoins(player, PREMIO_LIVRO)
			Util.big(player, "📖 LIVRO DOURADO! +" .. PREMIO_LIVRO .. " 💰", 2)
		end)
	end
	while not E.armar do task.wait() end
	for _, t in { "Livros", "Livros", "Livros", "Livros", "Livros", "Livros", "Espinho", "Espinho", "Espinho", "Espinho", "Urso", "Urso", "Urso", "Urso", "Fogo", "Fogo", "Fogo" } do
		local c = tirar()
		if c then E.armar(t, C(pos(c)), pasta) end
	end
	local laminas = 0
	for _ = 1, 60 do -- lâminas penduradas entre duas estantes
		if laminas >= 5 then break end
		local c = rng:NextInteger(1, N * N)
		local x, z = xz(c)
		local k = rng:NextInteger(1, 2)
		local v = x + DIRS[k][1] <= N and z + DIRS[k][2] <= N and id(x + DIRS[k][1], z + DIRS[k][2])
		if v and table.find(aberto[c], v) and dist[c] > 3 and not cantos[c] and not cantos[v] then
			laminas += 1
			local cf = C((pos(c) + pos(v)) / 2) * A(0, k == 1 and math.pi / 2 or 0, 0)
			part(pasta, "Trave", V(10.2, 1, 1.2), cf * C(0, ALT + 0.2, 0), MAD2, M.Wood)
			E.armar("Lamina", cf, pasta, ALT - 0.4)
		end
	end

	-- estante que dá na garagem: só abre por dentro e fica aberta
	local g = part(pasta, "EstanteGaragem", V(6, 10, 1.2), C(-320, CHAO + 5, -476.4), MAD, M.WoodPlanks)
	g.CanCollide, g.CanQuery = true, true
	for n = 0, 2 do
		local l = part(g, "Livros", V(5.4, 2.2, 1.5), g.CFrame * C(0, -3.2 + n * 3.1, 0), LIVROS[n + 1], M.Fabric)
		l.Anchored = false
		local w = Instance.new("WeldConstraint") w.Part0, w.Part1, w.Parent = g, l, l
	end
	local lv = part(g, "LivroVermelho", V(0.8, 2.2, 2), g.CFrame * C(0, 0, 0), rgb(60, 255, 120), M.Neon)
	lv.Anchored = false
	local w = Instance.new("WeldConstraint") w.Part0, w.Part1, w.Parent = g, lv, lv
	local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness, pl.Parent = rgb(60, 255, 120), 12, 1.6, lv
	local pg = prompt(lv, "Puxar o livro", "Passagem para a GARAGEM", 8)
	pg.Triggered:Connect(function(player)
		local _, r = Util.alive(player)
		if not r or player:GetAttribute("Modo") ~= "Terror" then return end
		if r.Position.Z > -476.4 then return Util.big(player, "🔒 Só abre pelo lado da BIBLIOTECA", 1.5) end
		pg:Destroy()
		g.CanCollide, g.CanQuery = false, false
		TweenService:Create(g, TweenInfo.new(0.8), { CFrame = g.CFrame - V(0, 10.3, 0) }):Play()
		Util.big(player, "📗 ATALHO PARA A GARAGEM ABERTO!", 2.5)
	end)
end
table.insert(E.aoRodada, gerar)

---------------------------------------------------------------- os dois bonecos
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
local function livre(a, b) return workspace:Raycast(a, b - a, params) == nil end
local function plano(p) return V(p.X, CHAO, p.Z) end
local function criar(tipo)
	local n = part(bonecos, "Nucleo", V(1, 1, 1), C(pos(id(N, 1))), rgb(0, 0, 0))
	n.Transparency = 1
	n:SetAttribute("Tipo", tipo)
	return { n = n, tipo = tipo, pos = n.Position, olhar = -Vector3.zAxis, h = 0, estado = "" }
end
local boneco, boneca
local alvoMarca
local function estado(b, e) if b.estado ~= e then b.estado = e b.n:SetAttribute("Estado", e) end end
local function longe(alvos, min)
	for _ = 1, 40 do
		local c = rng:NextInteger(1, N * N)
		local ok = not cantos[c]
		for _, a in alvos do if (a.pos - pos(c)).Magnitude < min then ok = false end end
		if ok then return pos(c) end
	end
	return pos(id(N, 1))
end
local function andar(b, destino, vel, dt)
	local d = plano(destino) - b.pos
	local passo = vel * dt
	if d.Magnitude > 0.05 then b.olhar = d.Unit end
	if d.Magnitude <= passo then b.pos = plano(destino) return true end
	b.pos += d.Unit * passo
	return false
end
local function maisPerto(b, alvos)
	local m, d = nil, math.huge
	for _, a in alvos do if a.visivel and (a.pos - b.pos).Magnitude < d then m, d = a, (a.pos - b.pos).Magnitude end end
	return m, d
end

-- corre pelos corredores: sempre sabe o caminho até você, mas cansa e para para rir
local function pensarBoneco(b, alvos, agora, dt)
	if Itens.tonto(b.pos + V(0, 3, 0)) then return estado(b, "tonto") end
	if agora < (b.riso or 0) then return estado(b, "ri") end
	local a, d = maisPerto(b, alvos)
	if a then
		b.desde = b.desde or agora
		if agora - b.desde > 13 then -- cansou
			b.desde, b.riso, b.prox = nil, agora + 4, nil
			Util.big(a.p, "🤡 O boneco parou para rir... FUJA!", 1.5)
			return
		end
		if d < 16 and livre(b.pos + V(0, 3, 0), a.pos + V(0, 3, 0)) then
			estado(b, "ataca")
			b.prox = nil
			andar(b, a.pos, 14, dt)
			if d < 3.6 and a.livre and math.abs(a.y - CHAO) < 8 then
				a.livre = false
				if E.ferir(a.p, "Boneco", "🔪 O BONECO te pegou!") then b.pos, b.desde, b.riso = longe(alvos, 55), nil, agora + 1.5 end
			end
			return
		end
	else
		b.desde = nil
	end
	estado(b, a and "caca" or "anda")
	if not b.prox then
		local aqui = casa(b.pos)
		if (plano(pos(aqui)) - b.pos).Magnitude > 1 and not b.centrado then
			b.prox, b.centrado = aqui, true
		else
			b.centrado = false
			if a then
				local dist = distancias(casa(a.pos))
				b.prox = aqui
				for _, v in aberto[aqui] do if dist[v] < dist[b.prox] then b.prox = v end end
			else
				b.prox = aberto[aqui][rng:NextInteger(1, #aberto[aqui])]
			end
		end
	end
	if andar(b, pos(b.prox), a and 11.5 or 7, dt) then b.prox = nil end
end

-- voa por cima das estantes, marca um círculo vermelho e mergulha nele
local ALTO = 14.5
local function pensarBoneca(b, alvos, agora, dt)
	if Itens.tonto(b.pos + V(0, 3, 0)) then estado(b, "tonto") b.h = math.max(0, b.h - dt * 20) return end
	if b.fase == "mira" then
		estado(b, "mira")
		local a = b.alvo
		if a and a.p:GetAttribute("NaBiblioteca") and agora < b.ate - 0.5 then
			local _, r = Util.alive(a.p)
			if r then b.mira = plano(r.Position) end
		end
		alvoMarca.CFrame = C(b.mira + V(0, 0.2, 0)) * A(0, 0, math.pi / 2)
		alvoMarca.Transparency = 0.35
		if agora > b.ate then b.fase, b.de, b.ate = "mergulho", b.pos, agora + 0.4 end
	elseif b.fase == "mergulho" then
		estado(b, "mergulho")
		local k = math.clamp(1 - (b.ate - agora) / 0.4, 0, 1)
		b.pos, b.h = b.de:Lerp(b.mira, k), ALTO * (1 - k)
		if k >= 1 then
			alvoMarca.Transparency = 1
			for _, a in alvos do if a.visivel and a.livre and a.y < CHAO + 8 and (a.pos - b.mira).Magnitude < 4 then a.livre = false E.ferir(a.p, "Boneca", "🦇 A BONECA mergulhou em você!") end end
			b.fase, b.ate = "presa", agora + 2.4
		end
	elseif b.fase == "presa" then -- a faca ficou presa no chão
		estado(b, "presa")
		if agora > b.ate then b.fase, b.ate = "sobe", agora + 5 end
	else
		b.h = math.min(ALTO, b.h + dt * 9)
		local a, d = maisPerto(b, alvos)
		estado(b, "voa")
		if a then
			if b.fase == "sobe" and agora < b.ate then -- dá um tempo rodando em volta
				local g = agora * 0.9
				andar(b, a.pos + V(math.cos(g) * 20, 0, math.sin(g) * 20), 12, dt)
			else
				andar(b, a.pos, 12.5, dt)
				if d < 6 and b.h >= ALTO and a.livre then
					b.fase, b.ate, b.alvo, b.mira = "mira", agora + 1.25, a, a.pos
					Util.big(a.p, "🦇 ELA VAI MERGULHAR! SAIA DO CÍRCULO!", 1.2)
				end
			end
		else
			if not b.passeio or andar(b, b.passeio, 8, dt) then b.passeio = pos(rng:NextInteger(1, N * N)) end
		end
	end
end

local noCanto, entrou = {}, {}
local ativo = false
table.insert(E.hud, function(p) return p:GetAttribute("NaBiblioteca") and "📚 Biblioteca: livro VERMELHO abre passagem" or "" end)
task.spawn(function()
	while true do
		local dt = math.min(task.wait(0.05), 0.2)
		local agora = os.clock()
		local alvos = {}
		for _, p in Players:GetPlayers() do
			local _, r = Util.alive(p)
			local q = r and r.Position
			local aqui = q ~= nil and p:GetAttribute("Modo") == "Terror" and q.X > X0 and q.X < X0 + N * CASA and q.Z > Z0 and q.Z < Z0 + N * CASA and q.Y > -6 and q.Y < 24
			if (p:GetAttribute("NaBiblioteca") == true) ~= aqui then p:SetAttribute("NaBiblioteca", aqui or nil) end
			if p:GetAttribute("Modo") ~= "Terror" then entrou[p] = nil end
			if not aqui then noCanto[p] = nil continue end
			if not entrou[p] then
				entrou[p] = true
				E.invul[p] = math.max(E.invul[p] or 0, agora + 4)
				Util.big(p, "📚 BIBLIOTECA MALDITA! Livro VERMELHO abre passagem, luz AZUL esconde", 4.5)
			end
			local c = casa(q)
			local n = cantos[c] and (plano(q) - pos(c)).Magnitude < 4.2
			if n then noCanto[p] = noCanto[p] or agora else noCanto[p] = nil end
			local seguro = n and agora - noCanto[p] < TEMPO_CANTO
			if n and not seguro and agora - noCanto[p] < TEMPO_CANTO + 0.1 then Util.big(p, "👀 Acharam você! SAIA DAÍ!", 1.5) end
			table.insert(alvos, { p = p, pos = plano(q), y = q.Y - 3, visivel = not seguro and not Itens.invisivel(p), livre = agora > (E.invul[p] or 0) })
		end
		if #alvos == 0 or not paredes or not paredes.Parent then
			if ativo then
				ativo = false
				bonecos:ClearAllChildren()
			end
			continue
		end
		if not ativo then
			ativo = true
			params.FilterDescendantsInstances = { paredes }
			boneco, boneca = criar("Boneco"), criar("Boneca")
			boneco.pos, boneca.pos, boneca.h = longe(alvos, 55), longe(alvos, 55), ALTO
			alvoMarca = part(bonecos, "Mira", V(0.14, 8, 8), C(pos(1)), rgb(255, 30, 40), M.Neon, Enum.PartType.Cylinder)
			alvoMarca.Transparency = 1
		end
		pensarBoneco(boneco, alvos, agora, dt)
		pensarBoneca(boneca, alvos, agora, dt)
		for _, b in { boneco, boneca } do
			local p = b.pos + V(0, b.h, 0)
			b.n.CFrame = CFrame.lookAt(p, p + b.olhar)
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) noCanto[p], entrou[p] = nil, nil end)
