-- Constrói no mapa (modo de edição): portais novos, Loja Sombria, roletas, arena das naves,
-- casca do labirinto, remotes e controles. Pode rodar de novo: apaga o que ele mesmo fez antes.
local RS = game:GetService("ReplicatedStorage")
local lobby = workspace.Lobby
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material
local rng = Random.new(67)

local function limpa(pai, nome) local o = pai:FindFirstChild(nome) while o do o:Destroy() o = pai:FindFirstChild(nome) end end
local function part(pai, nome, size, cf, cor, mat, extra)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Anchored = nome, size, cf, cor, mat or M.SmoothPlastic, true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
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
local function prompt(p, nome, acao, objeto, attrs)
	local pp = Instance.new("ProximityPrompt")
	pp.Name, pp.ActionText, pp.ObjectText, pp.MaxActivationDistance, pp.RequiresLineOfSight = nome, acao, objeto, 12, false
	for k, v in attrs do pp:SetAttribute(k, v) end
	pp.Parent = p
end

-- remotes e controles
for nome, classe in { Naves = "RemoteEvent", Extras = "RemoteFunction" } do
	limpa(RS.Remotes, nome)
	local r = Instance.new(classe) r.Name = nome r.Parent = RS.Remotes
end
limpa(RS, "Inputs")
local inputs = Instance.new("Folder") inputs.Name = "Inputs"
local function contexto(nome, sink, prioridade, acoes)
	local c = Instance.new("InputContext")
	c.Name, c.Enabled, c.Sink, c.Priority = nome, false, sink, prioridade
	for acao, teclas in acoes do
		local a = Instance.new("InputAction")
		a.Name, a.Type = acao, Enum.InputActionType.Bool
		for _, tecla in teclas do
			local b = Instance.new("InputBinding")
			b.Name, b.KeyCode = tecla.Name, tecla
			b.Parent = a
		end
		a.Parent = c
	end
	c.Parent = inputs
end
contexto("NavesContext", true, 3000, { Tiro = { Enum.KeyCode.Space, Enum.KeyCode.ButtonX }, Missil = { Enum.KeyCode.E, Enum.KeyCode.ButtonY } })
contexto("NavesMouseContext", false, 2900, { Tiro = { Enum.KeyCode.MouseLeftButton }, Missil = { Enum.KeyCode.MouseRightButton } })
inputs.Parent = RS

-- portais (clonados do portal da mansão)
local function portal(nome, texto, cor, pos)
	for _, suf in { "", "_Moldura", "_Placa" } do
		limpa(lobby, nome .. suf)
		local p = lobby["PortalTerror" .. suf]:Clone()
		p.Name = nome .. suf
		p.CFrame = p.CFrame - lobby.PortalTerror.Position + pos
		if suf == "" then p.Color = cor end
		for _, d in p:GetDescendants() do
			if d:IsA("TextLabel") then d.Text, d.TextColor3 = texto, cor end
			if d:IsA("PointLight") then d.Color = cor end
			if d:IsA("ParticleEmitter") then d.Color = ColorSequence.new(cor) end
		end
		p.Parent = lobby
	end
end
portal("PortalNaves", "🚀 NAVES DE COMBATE", rgb(60, 130, 255), V(-46, 7, -50))
do -- a mansão sai de trás do portal da corrida
	local d = V(15, 7, -50) - lobby.PortalTerror.Position
	for _, suf in { "", "_Moldura", "_Placa" } do lobby["PortalTerror" .. suf].CFrame += d end
end
portal("PortalLabirinto", "🌀 LABIRINTO DO MEDO", rgb(200, 30, 60), V(46, 7, -50))

-- Loja Sombria (olha para o centro do lobby)
limpa(lobby, "LojaSombria")
local loja = Instance.new("Model") loja.Name = "LojaSombria"
local B = CFrame.lookAt(V(50, 1, -20), V(0, 1, -20)) -- -Z local aponta para o lobby
local roxo, escuro = rgb(150, 50, 230), rgb(28, 20, 38)
part(loja, "Base", V(16, 0.6, 10), B * C(0, 0.3, 0), rgb(45, 38, 58), M.Cobblestone)
part(loja, "Fundo", V(16, 11, 0.8), B * C(0, 6, 4.6), escuro, M.WoodPlanks)
for _, s in { -1, 1 } do
	part(loja, "Lado", V(0.8, 11, 9), B * C(s * 7.6, 6, 0.4), escuro, M.WoodPlanks)
	local l = part(loja, "Lampiao", V(1, 1.4, 1), B * C(s * 7.6, 8, -4.6), rgb(190, 90, 255), M.Neon)
	local pl = Instance.new("PointLight") pl.Color, pl.Range, pl.Brightness = l.Color, 14, 2 pl.Parent = l
end
part(loja, "Toldo", V(18, 0.8, 11), B * C(0, 12, 0), rgb(70, 20, 100), M.Fabric)
for i = -4, 4 do part(loja, "Franja", V(1.9, 1.6, 0.3), B * C(i * 2, 11, -5.5) * CFrame.Angles(0, 0, math.rad(45)), i % 2 == 0 and roxo or escuro, M.Fabric, { CanCollide = false }) end
local balcao = part(loja, "Balcao", V(12, 3, 2), B * C(0, 2.1, -3), rgb(60, 35, 80), M.Wood)
letreiro(part(loja, "Placa", V(14, 3, 0.5), B * C(0, 14, -5), rgb(15, 10, 22)), "👻 LOJA SOMBRIA", rgb(200, 120, 255))
prompt(balcao, "AbrirLoja", "Ver personagens", "👻 Loja Sombria", { Aba = "Terror" })
-- vitrine com os 6 personagens
local fonte = game.ServerScriptService.PersonagensTerror:Clone()
local P = require(fonte)
for i, id in { "Fantasminha", "Abobora", "Olho", "Bruxinha", "Formiguinha", "Sombra67" } do
	local m = P.build(id, 0.6)
	m.Name = "Vitrine" .. id
	m:PivotTo(B * C((i - 3.5) * 2.1, i % 2 == 0 and 8 or 5.4, 2.4))
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	m.Parent = loja
end
fonte:Destroy()
loja.Parent = lobby

-- roletas
for _, r in { { "Gratis", "🎡 ROLETA GRÁTIS", -32, rgb(60, 200, 100) }, { "Premium", "💎 ROLETA PREMIUM", 32, rgb(170, 80, 255) } } do
	local nome = "Roleta" .. r[1]
	limpa(lobby, nome)
	local m = Instance.new("Model") m.Name = nome
	local R = CFrame.lookAt(V(r[3], 1, 47), V(r[3] * 0.3, 1, 0))
	local base = part(m, "Base", V(8, 1.4, 5), R * C(0, 0.7, 0), rgb(50, 45, 70), M.Marble)
	part(m, "Poste", V(1.2, 6, 1.2), R * C(0, 4, 1), rgb(90, 90, 110), M.Metal)
	part(m, "Aro", V(0.7, 10.6, 10.6), R * C(0, 8, 0.3) * CFrame.Angles(0, math.rad(90), 0), rgb(255, 200, 60), M.Metal, { Shape = Enum.PartType.Cylinder })
	for i = 0, 15 do -- gomos coloridos
		local a = i / 16 * math.pi * 2
		part(m, "Gomo", V(1.8, 4.6, 0.4), R * C(0, 8, -0.2) * CFrame.Angles(0, 0, a) * C(0, 2.5, 0), Color3.fromHSV(i / 16, 0.75, 0.95), M.SmoothPlastic, { CanCollide = false })
	end
	part(m, "Miolo", V(1, 2, 2), R * C(0, 8, -0.4) * CFrame.Angles(0, math.rad(90), 0), r[4], M.Neon, { Shape = Enum.PartType.Cylinder })
	part(m, "Ponteiro", V(1, 1.8, 0.6), R * C(0, 13.2, -0.4), rgb(255, 50, 50), M.Neon)
	letreiro(part(m, "Placa", V(10, 2, 0.4), R * C(0, 15.4, 0), rgb(20, 18, 30)), r[2], r[4])
	prompt(base, "AbrirRoleta", "Girar", r[2], { Tipo = r[1] })
	m.Parent = lobby
end

-- arena das naves, bem longe no céu
limpa(workspace, "Naves")
local naves = Instance.new("Model") naves.Name = "Naves"
naves.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local O = V(0, 2000, 3000)
part(naves, "Centro", V(1, 1, 1), C(O), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
local ast = Instance.new("Folder") ast.Name = "Asteroides" ast.Parent = naves
local postos = {}
while #postos < 22 do
	local a, r, d = rng:NextNumber(0, 6.283), rng:NextNumber(25, 185), rng:NextNumber(12, 30)
	local p = O + V(math.cos(a) * r, 0, math.sin(a) * r)
	local ok = true
	for s = 0, 3 do -- longe dos pontos de nascimento
		local b = s * math.pi / 2 + math.pi / 4
		if (p - (O + V(math.cos(b), 0, math.sin(b)) * 157.5)).Magnitude < 42 then ok = false end
	end
	for _, q in postos do if (q.p - p).Magnitude < (q.d + d) / 2 + 22 then ok = false end end
	if ok then
		table.insert(postos, { p = p, d = d })
		part(ast, "Asteroide", V(d, d, d), C(p), rgb(105 + rng:NextInteger(-20, 20), 95, 90), M.Slate, { Shape = Enum.PartType.Ball })
	end
end
local deco = Instance.new("Folder") deco.Name = "Decoracao" deco.Parent = naves
local semToque = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
for i = 0, 59 do -- borda da arena
	local a = i / 60 * math.pi * 2
	local p = O + V(math.cos(a), 0, math.sin(a)) * 225
	part(deco, "Borda", V(1, 1, 16), CFrame.lookAt(p, O) * CFrame.Angles(0, math.rad(90), 0), i % 2 == 0 and rgb(60, 140, 255) or rgb(255, 60, 120), M.Neon, semToque)
end
for _ = 1, 160 do -- estrelas
	local dir = rng:NextUnitVector()
	local s = rng:NextNumber(2, 6)
	local e = part(deco, "Estrela", V(s, s, s), C(O + dir * rng:NextNumber(650, 900)), Color3.fromHSV(rng:NextNumber(0.5, 0.75), rng:NextNumber(0, 0.4), 1), M.Neon, semToque)
	e.Shape = Enum.PartType.Ball
end
for _, pl in { { V(-420, -150, -380), 260, rgb(220, 120, 60), M.Sandstone }, { V(480, 60, -200), 150, rgb(80, 130, 230), M.Ice }, { V(80, -260, 520), 320, rgb(120, 70, 190), M.Slate } } do
	part(deco, "Planeta", V(pl[2], pl[2], pl[2]), C(O + pl[1]), pl[3], pl[4], semToque).Shape = Enum.PartType.Ball
end
naves.Parent = workspace

-- casca do labirinto (as paredes de dentro são sorteadas pelo servidor)
limpa(workspace, "Labirinto")
local lab = Instance.new("Model") lab.Name = "Labirinto"
local L = V(-450, 300, -900)
local T = 13 * 12 + 1
part(lab, "Centro", V(1, 1, 1), C(L), rgb(255, 255, 255), nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
part(lab, "Chao", V(T, 2, T), C(L - V(0, 1, 0)), rgb(48, 44, 52), M.Cobblestone)
part(lab, "Teto", V(T, 1, T), C(L + V(0, 12.5, 0)), rgb(25, 23, 30), M.Slate)
for _, s in { -1, 1 } do
	part(lab, "Muro", V(1, 13, T), C(L + V(s * T / 2, 6, 0)), rgb(55, 52, 62), M.Cobblestone)
	part(lab, "Muro", V(T, 13, 1), C(L + V(0, 6, s * T / 2)), rgb(55, 52, 62), M.Cobblestone)
end
lab.Parent = workspace
return "construido: " .. #lobby:GetChildren() .. " no lobby, " .. #naves:GetDescendants() .. " nas naves"
