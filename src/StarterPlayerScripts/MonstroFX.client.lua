-- Arena no cliente: anima os monstros, mostra dano, barra de vida dos chefões e os avisos dos ataques
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local remoto = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("ArenaFX")
local pasta = workspace:WaitForChild("Zumbis")

local V, rad, sin = Vector3.new, math.rad, math.sin
local JUNTAS = { "Torso", "Head", "Mandibula", "BracoE", "BracoD", "PernaE", "PernaD", "Pata1", "Pata2", "Pata3", "Pata4", "Pata5", "Pata6", "Pata7", "Pata8", "Cauda1", "Cauda2", "Cauda3", "Cauda4" }
local rigs = {}
local FLECHA = { Flecha = true, FlechaPonta = true, FlechaPena = true }

local efeitos = Instance.new("Folder")
efeitos.Name = "ArenaEfeitos"
efeitos.Parent = workspace

---------------------------------------------------------------- tremor da câmera
local tremor = 0
local function tremer(pos, forca)
	local cam = workspace.CurrentCamera
	local d = (cam.CFrame.Position - pos).Magnitude
	tremor = math.max(tremor, forca * math.clamp(1 - d / 90, 0, 1))
end

---------------------------------------------------------------- números de dano
local function numero(head, dano, escala)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(90, 34)
	bb.StudsOffsetWorldSpace = V(math.random(-10, 10) / 10 * escala, 1.2 * escala, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 120
	bb.Adornee = head
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	t.Text = "-" .. math.ceil(dano)
	t.TextColor3 = dano >= 80 and Color3.fromRGB(255, 120, 40) or Color3.fromRGB(255, 235, 110)
	t.TextStrokeTransparency = 0
	t.Font, t.TextScaled = Enum.Font.FredokaOne, true
	t.Parent = bb
	bb.Parent = efeitos
	TweenService:Create(bb, TweenInfo.new(0.7), { StudsOffsetWorldSpace = bb.StudsOffsetWorldSpace + V(0, 3, 0) }):Play()
	TweenService:Create(t, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(bb, 0.8)
end

---------------------------------------------------------------- animação dos corpos
local function montar(m)
	local total = m:GetAttribute("Pecas")
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = m:FindFirstChild("HumanoidRootPart")
	if not total or not hum or not root then return nil end
	local n, partes = 0, {}
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then
			n += 1
			if p ~= root then table.insert(partes, p) end
		end
	end
	if n < total then return nil end -- ainda chegando do servidor
	local r = { m = m, hum = hum, root = root, partes = partes, pos = root.Position, vel = 0, fase = math.random() * 6, nasceu = os.clock(),
		escala = m:GetAttribute("Escala") or 1, ang = rad(m:GetAttribute("AngBraco") or 60), vida = hum.Health, golpe = 0, j = {} }
	for _, nome in JUNTAS do
		local p = m:FindFirstChild(nome)
		local w = p and p:FindFirstChild("Junta")
		if w then
			local pv = p:GetAttribute("Pivo") or Vector3.zero
			r.j[nome] = { w = w, antes = w.C0 * CFrame.new(pv), depois = CFrame.new(-pv) }
		end
	end
	r.aranha = r.j.Pata1 ~= nil
	r.fantasma = r.j.Cauda1 ~= nil
	r.some = 0
	r.abobora = m:GetAttribute("Tipo") == "abobora"
	r.ossos = (m:GetAttribute("Tipo") or ""):find("^esqueleto") or (m:GetAttribute("Tipo") or ""):find("^arqueiro")
	r.mira, r.flecha = 0, {}
	for _, p in partes do
		if FLECHA[p.Name] then table.insert(r.flecha, p) end
	end
	m:GetAttributeChangedSignal("Mira"):Connect(function() r.mira = os.clock() end)
	local brilho = Instance.new("Highlight")
	brilho.Enabled = false
	brilho.OutlineTransparency = 1
	brilho.DepthMode = Enum.HighlightDepthMode.Occluded
	brilho.Parent = m
	r.brilho = brilho
	hum.HealthChanged:Connect(function(v)
		if v < r.vida - 0.5 then
			r.flash = os.clock() + 0.12
			local head = m:FindFirstChild("Head")
			if head then numero(head, r.vida - v, r.escala) end
		end
		r.vida = v
	end)
	m:GetAttributeChangedSignal("Ataque"):Connect(function() r.golpe = os.clock() end)
	return r
end

local function girar(j, rot)
	if j then j.w.C0 = j.antes * rot * j.depois end
end

local function animar(r, dt, agora)
	local vel = ((r.root.Position - r.pos) * V(1, 0, 1)).Magnitude / math.max(dt, 1e-3)
	r.pos = r.root.Position
	r.vel += (math.min(vel, 40) - r.vel) * math.min(1, dt * 8)
	local amp = math.clamp(r.vel / 10, 0, 1)
	local j = r.j

	-- cor: branco ao apanhar, azul congelado, vermelho em fúria
	local b = r.brilho
	if agora < (r.flash or 0) then
		b.FillColor, b.FillTransparency, b.Enabled = Color3.new(1, 1, 1), 0.35, true
	elseif r.m:GetAttribute("Congelado") then
		b.FillColor, b.FillTransparency, b.Enabled = Color3.fromRGB(120, 200, 255), 0.45, true
	elseif r.m:GetAttribute("Furia") then
		b.FillColor, b.FillTransparency, b.Enabled = Color3.fromRGB(255, 30, 0), 0.75 + sin(agora * 8) * 0.12, true
	else
		b.Enabled = false
	end

	if r.hum.Health <= 0 then
		if not r.morreu then
			r.morreu = agora
			r.queda = r.m:GetAttribute("Tipo") == "explosivo" and "incha" or "cai"
		end
		local t = agora - r.morreu
		if r.fantasma then -- sobe girando e se desfaz
			local q = math.min(t / 1.4, 1)
			girar(j.Torso, CFrame.new(0, 9 * q * q, 0) * CFrame.Angles(0, q * 9, 0))
			girar(j.BracoE, CFrame.Angles(rad(160), 0, -0.3))
			girar(j.BracoD, CFrame.Angles(rad(160), 0, 0.3))
			girar(j.Mandibula, CFrame.Angles(-0.5, 0, 0))
			for _, p in r.partes do p.LocalTransparencyModifier = q end
		elseif r.abobora then -- cai rolando
			local q = math.min(t / 0.5, 1)
			girar(j.Head, CFrame.new(0, -3.2 * r.escala * q * q, -2 * q) * CFrame.Angles(rad(-230) * q, 0, rad(60) * q))
			local some = math.clamp((t - 1) / 0.7, 0, 1)
			if some > 0 then
				for _, p in r.partes do p.LocalTransparencyModifier = some end
			end
		elseif r.queda == "incha" then
			girar(j.Torso, CFrame.Angles(sin(agora * 60) * 0.08, 0, sin(agora * 50) * 0.08))
			if t > 0.7 then
				for _, p in r.partes do p.LocalTransparencyModifier = 1 end
			end
		else
			local q = math.min(t / 0.55, 1)
			q = q * q
			local desce = CFrame.new(0, -1.5 * r.escala * q, 0)
			if r.aranha then
				girar(j.Torso, CFrame.Angles(0, 0, math.pi * q))
				for i = 1, 8 do girar(j["Pata" .. i], CFrame.Angles(0, 0, rad((i <= 4 and 1 or -1) * -45 * q))) end
			else
				if r.ossos then -- desmonta: cada osso cai para um lado
					local e = r.escala
					girar(j.Torso, CFrame.new(0, -2.3 * e * q, 0) * CFrame.Angles(rad(70) * q, rad(30) * q, 0))
					girar(j.Head, CFrame.new(1.6 * e * q, 1.2 * e * sin(q * math.pi), -1.5 * e * q) * CFrame.Angles(rad(-200) * q, 0, rad(120) * q))
					girar(j.BracoE, CFrame.new(-1.3 * e * q, 0, 0.4 * e * q) * CFrame.Angles(0, 0, rad(-80) * q))
					girar(j.BracoD, CFrame.new(1.3 * e * q, 0, -0.5 * e * q) * CFrame.Angles(0, 0, rad(95) * q))
					girar(j.PernaE, CFrame.new(-0.8 * e * q, -1.7 * e * q, 0) * CFrame.Angles(rad(85) * q, 0, rad(-30) * q))
					girar(j.PernaD, CFrame.new(0.9 * e * q, -1.7 * e * q, 0) * CFrame.Angles(rad(-80) * q, 0, rad(35) * q))
				else
				girar(j.Torso, desce * CFrame.Angles(rad(88) * q, 0, rad(8) * q))
				girar(j.PernaE, CFrame.Angles(rad(80) * q, 0, rad(-8) * q))
				girar(j.PernaD, CFrame.Angles(rad(70) * q, 0, rad(10) * q))
				girar(j.BracoE, CFrame.Angles(rad(150) * q, 0, rad(-25) * q))
				girar(j.BracoD, CFrame.Angles(rad(140) * q, 0, rad(30) * q))
				girar(j.Mandibula, CFrame.Angles(rad(-25), 0, 0))
				end
			end
			local some = math.clamp((t - 1.1) / 0.8, 0, 1)
			if some > 0 then
				for _, p in r.partes do p.LocalTransparencyModifier = some end
			end
		end
		return
	end

	r.fase += dt * (3 + r.vel * 0.75 / r.escala)
	local f, s = r.fase, sin(r.fase)
	local g = agora - r.golpe
	local golpe = g < 0.45 and sin(g / 0.45 * math.pi) or 0
	local respira = sin(agora * 2 + r.nasceu) * 0.03

	if r.abobora then
		local falta = math.clamp(1 - (agora - r.nasceu), 0, 1)
		local risada = g < 0.8 and sin(g * 45) * 0.16 or 0
		girar(j.Head, CFrame.new(0, sin(agora * 2.6 + r.nasceu * 3) * 0.45 - 6 * falta * falta, 0)
			* CFrame.Angles(-0.2 * amp + risada, sin(agora * 1.4 + r.nasceu) * 0.2 + falta * 9, sin(agora * 2 + r.nasceu) * 0.2))
		girar(j.Mandibula, CFrame.Angles(-math.abs(sin(agora * 3)) * 0.2 - math.abs(risada) * 2, 0, 0))
		return
	end

	if r.fantasma then
		-- de longe é quase invisível; some de vez no susto
		local d = (workspace.CurrentCamera.CFrame.Position - r.root.Position).Magnitude
		local quer = r.m:GetAttribute("Sumido") and 1 or math.clamp((d - 35) / 60, 0, 0.6)
		r.some += (quer - r.some) * math.min(1, dt * 7)
		for _, p in r.partes do p.LocalTransparencyModifier = r.some end
		local surge = r.m:GetAttribute("Surge") or 1
		local falta = math.clamp(1 - (agora - r.nasceu) / surge, 0, 1)
		girar(j.Torso, CFrame.new(0, sin(agora * 2.2 + r.nasceu) * 0.35 * r.escala - 6 * r.escala * falta * falta, -golpe * 1.2 * r.escala)
			* CFrame.Angles(-0.28 * amp - golpe * 0.4, sin(agora * 1.1 + r.nasceu) * 0.15, sin(agora * 1.6) * 0.07))
		girar(j.Head, CFrame.Angles(0.2 * amp, 0, sin(agora * 1.3 + r.nasceu) * 0.2))
		girar(j.Mandibula, CFrame.Angles(-golpe * 0.6 - math.abs(sin(agora * 1.5)) * 0.15, 0, 0))
		girar(j.BracoE, CFrame.Angles(rad(55) + sin(agora * 1.9) * 0.25 + golpe * 1.1, 0, -0.1))
		girar(j.BracoD, CFrame.Angles(rad(55) + sin(agora * 1.9 + 1.4) * 0.25 + golpe * 1.1, 0, 0.1))
		for i = 1, 4 do
			girar(j["Cauda" .. i], CFrame.Angles(-0.5 * amp + sin(agora * 3 + i * 1.7) * 0.22, 0, sin(agora * 2.4 + i * 2.1) * 0.25))
		end
		return
	end

	if r.aranha then
		girar(j.Torso, CFrame.new(0, math.abs(sin(f * 1.5)) * 0.12 * r.escala * amp, -golpe * r.escala) * CFrame.Angles(respira + golpe * 0.5, 0, 0))
		girar(j.Head, CFrame.Angles(respira * 3 + golpe * 0.4, sin(agora * 1.3) * 0.12, 0))
		for i = 1, 8 do
			local lado = i <= 4 and -1 or 1
			local fase = f * 1.5 + ((i + (i > 4 and 1 or 0)) % 2) * math.pi
			girar(j["Pata" .. i], CFrame.Angles(0, sin(fase) * 0.32 * amp, lado * math.max(0, math.cos(fase)) * 0.35 * amp))
		end
		return
	end

	local corredor = r.m:GetAttribute("Tipo") == "corredor"
	-- saindo da cova: sobe da terra se sacudindo
	local surge = r.m:GetAttribute("Surge")
	local falta = surge and math.clamp(1 - (agora - r.nasceu) / surge, 0, 1) or 0
	if falta > 0 then
		local sobe = CFrame.new(0, -6.2 * r.escala * falta * falta, 0) * CFrame.Angles(0, 0, sin(agora * 22) * 0.06 * falta)
		girar(j.Torso, sobe)
		girar(j.PernaE, sobe)
		girar(j.PernaD, sobe)
		girar(j.BracoE, CFrame.Angles(rad(165), 0, 0.2))
		girar(j.BracoD, CFrame.Angles(rad(150) + sin(agora * 14) * 0.3, 0, -0.2))
		return
	end

	-- arqueiro: 0,8 s puxando a corda, solta, e a flecha nova aparece um pouco depois
	if #r.flecha > 0 then
		local tm = agora - r.mira
		local puxa = tm < 0.8 and math.min(tm / 0.45, 1) or math.clamp(1 - (tm - 0.95) / 0.3, 0, 1)
		local some = tm > 0.8 and tm < 1.7 and 1 or 0
		if some ~= r.semFlecha then
			r.semFlecha = some
			for _, p in r.flecha do p.LocalTransparencyModifier = some end
		end
		if puxa > 0 then
			local yaw = rad(22) * puxa
			local recuo = tm < 0.8 and puxa * 0.5 or 0
			girar(j.Torso, CFrame.Angles(0, yaw, 0))
			girar(j.Head, CFrame.Angles(0, -yaw, 0))
			girar(j.PernaE, CFrame.Angles(rad(14) * puxa, 0, 0))
			girar(j.PernaD, CFrame.Angles(rad(-14) * puxa, 0, 0))
			girar(j.BracoE, CFrame.Angles(0, -yaw, 0) * CFrame.Angles(rad(12 + 78 * puxa), 0, 0))
			girar(j.BracoD, CFrame.new(0, 0, recuo * 1.4 * r.escala) * CFrame.Angles(0, rad(42) * puxa, 0) * CFrame.Angles(rad(12 + 78 * puxa), 0, 0))
			return
		end
	end

	girar(j.Torso, CFrame.new(0, math.abs(s) * 0.1 * r.escala * amp, 0)
		* CFrame.Angles(respira - 0.1 * amp - (corredor and 0.35 * amp or 0) - golpe * 0.3, math.cos(f) * 0.08 * amp, s * 0.09 * amp))
	girar(j.Head, CFrame.Angles(respira * 2 + (corredor and 0.3 * amp or 0), sin(agora * 0.9 + r.nasceu) * 0.15, sin(agora * 0.6 + r.nasceu) * 0.18))
	girar(j.Mandibula, CFrame.Angles(-0.12 - math.abs(sin(agora * 2.2 + r.nasceu)) * 0.18 - golpe * 0.5, 0, 0))
	girar(j.PernaE, CFrame.Angles(s * 0.75 * amp, 0, 0))
	girar(j.PernaD, CFrame.Angles(-s * 0.75 * amp, 0, 0))
	local balanco = corredor and 0.9 or 0.16
	girar(j.BracoE, CFrame.Angles(r.ang - s * balanco * amp + golpe * 0.5 + sin(agora * 1.7 + r.nasceu) * 0.07, 0, 0.05))
	-- o braço direito levanta e desce com força no golpe
	local bate = g < 0.2 and g / 0.2 or (g < 0.45 and 1 - (g - 0.2) / 0.25 * 1.4 or 0)
	girar(j.BracoD, CFrame.Angles(r.ang + s * balanco * amp + bate * 1.2 + sin(agora * 1.5 + r.nasceu) * 0.07, 0, -0.05))
end

---------------------------------------------------------------- barra dos chefões
local gui = Instance.new("ScreenGui")
gui.Name = "BarraChefes"
gui.ResetOnSpawn = false
gui.DisplayOrder = 2
gui.Parent = player:WaitForChild("PlayerGui")
local lista = Instance.new("Frame")
lista.AnchorPoint = Vector2.new(0.5, 0)
lista.Position = UDim2.new(0.5, 0, 0, 60)
lista.Size = UDim2.new(0.5, 0, 0, 200)
lista.BackgroundTransparency = 1
lista.Parent = gui
local lim = Instance.new("UISizeConstraint")
lim.MaxSize = Vector2.new(560, 200)
lim.Parent = lista
local ordem = Instance.new("UIListLayout")
ordem.Padding = UDim.new(0, 6)
ordem.Parent = lista
local barras = {}

local function novaBarra(r)
	local fundo = Instance.new("Frame")
	fundo.Size = UDim2.new(1, 0, 0, 34)
	fundo.BackgroundColor3 = Color3.fromRGB(20, 14, 18)
	fundo.BackgroundTransparency = 0.15
	Instance.new("UICorner").Parent = fundo
	local borda = Instance.new("UIStroke")
	borda.Thickness, borda.Color = 2, Color3.fromRGB(0, 0, 0)
	borda.Parent = fundo
	local atraso = Instance.new("Frame")
	atraso.Size = UDim2.fromScale(1, 1)
	atraso.BackgroundColor3 = Color3.fromRGB(255, 225, 150)
	atraso.BorderSizePixel = 0
	Instance.new("UICorner").Parent = atraso
	atraso.Parent = fundo
	local vida = atraso:Clone()
	vida.BackgroundColor3 = Color3.fromRGB(205, 35, 45)
	vida.Parent = fundo
	local t = Instance.new("TextLabel")
	t.Size, t.Position = UDim2.new(1, -16, 1, -10), UDim2.fromOffset(8, 5)
	t.BackgroundTransparency, t.TextColor3, t.TextStrokeTransparency = 1, Color3.new(1, 1, 1), 0.2
	t.Font, t.TextScaled, t.ZIndex = Enum.Font.FredokaOne, true, 3
	t.Parent = fundo
	fundo.Parent = lista
	barras[r] = { fundo = fundo, vida = vida, atraso = atraso, texto = t, borda = borda, v = 1 }
	return barras[r]
end

local function atualizarBarra(r, dt)
	local b = barras[r] or novaBarra(r)
	local frac = math.clamp(r.hum.Health / math.max(r.hum.MaxHealth, 1), 0, 1)
	b.v += (frac - b.v) * math.min(1, dt * 3)
	b.vida.Size = UDim2.fromScale(frac, 1)
	b.atraso.Size = UDim2.fromScale(math.max(b.v, frac), 1)
	local furia = r.m:GetAttribute("Furia")
	b.vida.BackgroundColor3 = furia and Color3.fromRGB(255, 90, 0) or Color3.fromRGB(205, 35, 45)
	b.borda.Color = furia and Color3.fromRGB(255, 200, 0) or Color3.new(0, 0, 0)
	local fala = r.m:GetAttribute("Fala")
	b.texto.Text = r.m:GetAttribute("Chefe") .. (fala and ("  💬 " .. fala) or "  " .. math.ceil(r.hum.Health) .. " / " .. math.ceil(r.hum.MaxHealth))
end

local tremendo = false
RunService.Heartbeat:Connect(function(dt)
	local agora = os.clock()
	for _, m in pasta:GetChildren() do
		if m:IsA("Model") and not rigs[m] then rigs[m] = montar(m) end
	end
	local naArena = player:GetAttribute("Modo") == "Arena"
	local cam = workspace.CurrentCamera.CFrame.Position
	for m, r in rigs do
		if not m:IsDescendantOf(workspace) or not r.root.Parent then
			rigs[m] = nil
			if barras[r] then
				barras[r].fundo:Destroy()
				barras[r] = nil
			end
			continue
		end
		if (cam - r.root.Position).Magnitude < 220 then animar(r, dt, agora) end
		if m:GetAttribute("Chefe") then atualizarBarra(r, dt) end
	end
	gui.Enabled = naArena
	-- desce quando o aviso de evento está na tela, para não ficar embaixo dele
	local evento = player.PlayerGui:FindFirstChild("EventoGui")
	local faixa = evento and evento:FindFirstChildOfClass("Frame")
	lista.Position = UDim2.new(0.5, 0, 0, faixa and faixa.Visible and 114 or 60)

	if tremor > 0.02 then
		tremor *= math.exp(-dt * 6)
		tremendo = true
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.CameraOffset = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * tremor end
	elseif tremendo then
		tremendo = false
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.CameraOffset = Vector3.zero end
	end
end)

---------------------------------------------------------------- efeitos dos ataques
local rgb = Color3.fromRGB
local function peca(tam, cf, cor, mat, trans, forma)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = tam, cf, cor, mat or Enum.Material.Neon, trans or 0
	if forma then p.Shape = forma end
	p.Parent = efeitos
	return p
end
local DEITADO = CFrame.Angles(0, 0, rad(90))
local function disco(pos, raio, alt, cor, trans, mat)
	return peca(V(alt, raio * 2, raio * 2), CFrame.new(pos + V(0, alt / 2 + 0.12, 0)) * DEITADO, cor, mat, trans, Enum.PartType.Cylinder)
end
local function tween(p, t, alvo, estilo)
	TweenService:Create(p, TweenInfo.new(t, estilo or Enum.EasingStyle.Linear), alvo):Play()
end

local CORES = { terra = rgb(150, 120, 90), lava = rgb(255, 110, 20), rocha = rgb(255, 110, 20), fogo = rgb(255, 140, 30), missil = rgb(255, 140, 30),
	acido = rgb(130, 255, 50), teia = rgb(235, 235, 245), ovo = rgb(220, 120, 255), caveira = rgb(120, 255, 90), abobora = rgb(255, 130, 25), flechaFogo = rgb(255, 140, 40) }

local function pedacos(pos, cor, n, forca, tam, mat)
	for _ = 1, n do
		local p = peca(V(1, 1, 1) * tam * (0.5 + math.random()), CFrame.new(pos + V(0, 1, 0)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), cor, mat)
		local a = math.random() * math.pi * 2
		local ate = pos + V(math.cos(a), 0, math.sin(a)) * forca * (0.5 + math.random() * 0.6)
		TweenService:Create(p, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos:Lerp(ate, 0.5) + V(0, 4 + math.random() * 5, 0) }):Play()
		task.delay(0.25, function()
			TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = ate, Size = V(0.1, 0.1, 0.1) }):Play()
		end)
		Debris:AddItem(p, 0.65)
	end
end

local fxs = {}

function fxs.aviso(pos, raio, tempo)
	local fora = disco(pos, raio, 0.12, rgb(255, 40, 40), 0.72)
	local enche = disco(pos + V(0, 0.06, 0), 0.3, 0.12, rgb(255, 60, 40), 0.45)
	tween(enche, tempo, { Size = V(0.12, raio * 2, raio * 2) })
	Debris:AddItem(fora, tempo)
	Debris:AddItem(enche, tempo)
end

function fxs.linha(a, b, larg, tempo)
	local comp = (b - a).Magnitude
	local cf = CFrame.lookAt(a:Lerp(b, 0.5), b) + V(0, 0.2, 0)
	local fora = peca(V(larg, 0.12, comp), cf, rgb(255, 40, 40), nil, 0.72)
	local enche = peca(V(0.2, 0.14, comp), cf + V(0, 0.05, 0), rgb(255, 60, 40), nil, 0.45)
	tween(enche, tempo, { Size = V(larg, 0.14, comp) })
	Debris:AddItem(fora, tempo)
	Debris:AddItem(enche, tempo)
end

function fxs.impacto(pos, raio, tipo)
	local cor = CORES[tipo] or rgb(255, 140, 30)
	local anel = disco(pos, raio * 0.3, 0.5, cor, 0.1)
	tween(anel, 0.4, { Size = V(0.5, raio * 2.2, raio * 2.2), Transparency = 1 }, Enum.EasingStyle.Quad)
	Debris:AddItem(anel, 0.45)
	if tipo ~= "teia" then
		local bola = peca(V(1, 1, 1) * raio * 0.5, CFrame.new(pos + V(0, 1, 0)), cor, nil, 0.25, Enum.PartType.Ball)
		tween(bola, 0.3, { Size = V(1, 1, 1) * raio * 1.3, Transparency = 1 }, Enum.EasingStyle.Quad)
		Debris:AddItem(bola, 0.35)
	end
	pedacos(pos, cor, raio > 9 and 10 or 5, raio, raio > 9 and 1.3 or 0.8)
	tremer(pos, raio / 14)
end

-- terra voando quando um monstro sai do chão
function fxs.terra(pos, escala)
	local d = disco(pos, 2.2 * escala, 0.15, rgb(50, 36, 28), 0.1, Enum.Material.Ground)
	tween(d, 2.5, { Transparency = 1 })
	Debris:AddItem(d, 2.5)
	for i = 0, 2 do
		task.delay(i * 0.25, pedacos, pos, rgb(84, 62, 44), 4, 3.5 * escala, 0.7 * escala, Enum.Material.Ground)
	end
	if escala > 1.6 then tremer(pos, 1) end
end

function fxs.onda(pos, raio, cor)
	for i = 0, 1 do
		local anel = disco(pos + V(0, i * 0.4, 0), 2, 0.7, cor, 0.15 + i * 0.3)
		tween(anel, 0.5 + i * 0.12, { Size = V(0.7, raio * 2, raio * 2), Transparency = 1 }, Enum.EasingStyle.Quad)
		Debris:AddItem(anel, 0.7)
	end
	tremer(pos, 1.2)
end

function fxs.fumaca(pos, cor)
	for _ = 1, 8 do
		local p = peca(V(2, 2, 2), CFrame.new(pos + V(math.random(-3, 3), math.random(1, 6), math.random(-3, 3))), cor, Enum.Material.SmoothPlastic, 0.3, Enum.PartType.Ball)
		tween(p, 0.8, { Size = V(6, 6, 6), Transparency = 1, Position = p.Position + V(0, 4, 0) }, Enum.EasingStyle.Quad)
		Debris:AddItem(p, 0.85)
	end
end

function fxs.poca(tipo, pos, raio, dur)
	local lava = tipo == "lava"
	local d = disco(pos, raio, 0.16, lava and rgb(255, 95, 15) or rgb(240, 240, 250), lava and 0.15 or 0.5, lava and Enum.Material.Neon or Enum.Material.Fabric)
	Debris:AddItem(d, dur)
	if lava then
		tween(d, 0.5, { Color = rgb(255, 160, 40) })
	else
		for i = 0, 3 do
			Debris:AddItem(peca(V(0.25, 0.2, raio * 2), CFrame.new(pos + V(0, 0.2, 0)) * CFrame.Angles(0, i * math.pi / 4, 0), Color3.new(1, 1, 1), Enum.Material.Fabric, 0.15), dur)
		end
	end
	task.delay(dur - 0.5, function() tween(d, 0.5, { Transparency = 1 }) end)
end

-- o que voa: monta a peça principal (as outras seguem por offset)
local function objeto(tipo, escala)
	if tipo == "flecha" or tipo == "flechaFogo" then
		local fogo = tipo == "flechaFogo"
		local t = { { peca(V(0.14, 0.14, 2.8), CFrame.new(), rgb(150, 110, 70), Enum.Material.Wood), CFrame.new() },
			{ peca(V(0.3, 0.3, 0.5), CFrame.new(), fogo and rgb(255, 140, 40) or rgb(190, 190, 200), fogo and Enum.Material.Neon or Enum.Material.Metal), CFrame.new(0, 0, -1.5) },
			{ peca(V(0.5, 0.06, 0.6), CFrame.new(), rgb(210, 50, 50), Enum.Material.Fabric), CFrame.new(0, 0, 1.2) },
			-- risco claro atrás, para enxergar no escuro
			{ peca(V(0.16, 0.16, 5), CFrame.new(), fogo and rgb(255, 120, 30) or rgb(200, 255, 210), nil, fogo and 0.35 or 0.6), CFrame.new(0, 0, 3.6) } }
		if fogo then table.insert(t, { peca(V(0.9, 0.9, 0.9), CFrame.new(), rgb(255, 170, 60), nil, 0.5, Enum.PartType.Ball), CFrame.new(0, 0, -1.4) }) end
		return t
	elseif tipo == "cutelo" then
		return { { peca(V(0.3, 2.2, 3.4), CFrame.new(), rgb(205, 205, 210), Enum.Material.Metal), CFrame.new(0, 0, -1) },
			{ peca(V(0.4, 0.4, 2), CFrame.new(), rgb(90, 55, 30), Enum.Material.Wood), CFrame.new(0, 0.6, 1.6) } }
	elseif tipo == "abobora" then
		local t = { { peca(V(2.6, 2.6, 2.6), CFrame.new(), rgb(235, 110, 20), Enum.Material.SmoothPlastic, 0, Enum.PartType.Ball), CFrame.new() },
			{ peca(V(0.5, 1, 0.5), CFrame.new(), rgb(70, 92, 40), Enum.Material.Wood), CFrame.new(0, 1.5, 0) },
			{ peca(V(1.3, 0.35, 0.3), CFrame.new(), rgb(255, 200, 50)), CFrame.new(0, -0.4, -1.2) } }
		for _, x in { -0.5, 0.5 } do table.insert(t, { peca(V(0.5, 0.5, 0.3), CFrame.new(), rgb(255, 200, 50)), CFrame.new(x, 0.35, -1.15) * CFrame.Angles(0, 0, rad(45)) }) end
		return t
	elseif tipo == "missil" then
		return { { peca(V(0.9, 0.9, 2.6), CFrame.new(), rgb(220, 220, 225), Enum.Material.Metal), CFrame.new() },
			{ peca(V(1, 1, 0.8), CFrame.new(), rgb(255, 50, 40)), CFrame.new(0, 0, -1.5) },
			{ peca(V(0.7, 0.7, 1.6), CFrame.new(), rgb(255, 190, 60)), CFrame.new(0, 0, 2) } }
	elseif tipo == "caveira" then
		local t = { { peca(V(2, 2, 2), CFrame.new(), rgb(232, 222, 190), Enum.Material.SmoothPlastic, 0, Enum.PartType.Ball), CFrame.new() },
			{ peca(V(1.2, 0.7, 1), CFrame.new(), rgb(232, 222, 190), Enum.Material.SmoothPlastic), CFrame.new(0, -1, -0.4) },
			{ peca(V(2.6, 2.6, 2.6), CFrame.new(), rgb(120, 255, 90), nil, 0.75, Enum.PartType.Ball), CFrame.new() } }
		for _, x in { -0.42, 0.42 } do table.insert(t, { peca(V(0.6, 0.6, 0.6), CFrame.new(), rgb(60, 255, 40), nil, 0, Enum.PartType.Ball), CFrame.new(x, 0.1, -0.85) }) end
		return t
	elseif tipo == "rocha" then
		local k = 1.8 * escala
		return { { peca(V(k, k, k), CFrame.new(), rgb(70, 60, 60), Enum.Material.Basalt), CFrame.new() },
			{ peca(V(k, k, k) * 0.95, CFrame.new(), rgb(255, 110, 20)), CFrame.Angles(0.7, 0.7, 0) } }
	end
	local k = tipo == "acido" and 1.4 or 2.2
	return { { peca(V(k, k, k), CFrame.new(), CORES[tipo] or rgb(255, 255, 255), tipo == "teia" and Enum.Material.Fabric or nil, 0.05, Enum.PartType.Ball), CFrame.new() } }
end

local function voar(tipo, tempo, escala, caminho)
	local pecas = objeto(tipo, escala or 1)
	local t0 = os.clock()
	local antes = caminho(0)
	local con
	con = RunService.Heartbeat:Connect(function()
		local t = (os.clock() - t0) / tempo
		if t >= 1 then
			con:Disconnect()
			for _, q in pecas do q[1]:Destroy() end
			return
		end
		local pos = caminho(t)
		local cf = (pos - antes).Magnitude > 0.01 and CFrame.lookAt(pos, pos + (pos - antes)) or CFrame.new(pos)
		antes = pos
		if tipo == "cutelo" or tipo == "rocha" then cf *= CFrame.Angles(-t * 16, 0, 0) end
		for _, q in pecas do q[1].CFrame = cf * q[2] end
	end)
end

function fxs.projetil(tipo, de, para, tempo, escala)
	local alto = (tipo == "missil" or tipo == "flechaFogo") and 45 or 14
	voar(tipo, tempo, escala, function(t) return de:Lerp(para, t) + V(0, sin(t * math.pi) * alto, 0) end)
end

function fxs.reto(tipo, de, para, tempo)
	voar(tipo, tempo, 1, function(t) return de:Lerp(para, t) end)
end

function fxs.flecha(de, ate, tempo, fogo)
	voar(fogo and "flechaFogo" or "flecha", math.max(tempo, 0.05), 1, function(t) return de:Lerp(ate, t) end)
	task.delay(tempo, pedacos, ate, fogo and rgb(255, 140, 40) or rgb(200, 190, 160), 3, 1.5, 0.3)
end

-- almas penadas: enfeite que voa por cima dos túmulos, não machuca ninguém
do
	local almas, t = {}, 0
	local function nova(i)
		local claro = rgb(190, 235, 250)
		local a = { raio = 48 + i * 8, alt = 9 + (i % 3) * 5, vel = (i % 2 == 0 and 1 or -1) * (0.09 + i * 0.012), fase = i * 1.3, pecas = {} }
		local function p(tam, off, cor, trans)
			local x = peca(tam, CFrame.new(0, -50, 0), cor, nil, trans)
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = x
			table.insert(a.pecas, { x, off })
		end
		p(V(2.4, 2.6, 2.4), V(0, 2, 0), claro, 0.7)
		p(V(2.9, 4.2, 2.5), V(0, -0.2, 0.3), claro, 0.78)
		p(V(2, 3.6, 1.8), V(0, -2.2, 1), claro, 0.86)
		for _, x in { -1, 1 } do
			p(V(0.7, 0.7, 2.6), V(x * 1.5, 0.6, -1), claro, 0.78)
			p(V(0.55, 0.8, 0.4), V(x * 0.5, 2.2, -1.1), rgb(10, 14, 24), 0.1)
		end
		p(V(0.6, 1, 0.4), V(0, 1.2, -1.1), rgb(10, 14, 24), 0.1)
		return a
	end
	RunService.Heartbeat:Connect(function(dt)
		if player:GetAttribute("Modo") ~= "Arena" then
			for _, a in almas do
				for _, q in a.pecas do q[1]:Destroy() end
			end
			table.clear(almas)
			return
		end
		if #almas == 0 then
			for i = 1, 6 do almas[i] = nova(i) end
		end
		t += dt
		for _, a in almas do
			local ang = t * a.vel + a.fase
			local function onde(g)
				local r = math.min(a.raio + sin(g * 3) * 8, 74)
				return V(-400 + math.cos(g) * r, 2 + a.alt + sin(t * 0.9 + a.fase) * 3, math.sin(g) * r)
			end
			local pos = onde(ang)
			local cf = CFrame.lookAt(pos, onde(ang + 0.06 * math.sign(a.vel)))
			for _, q in a.pecas do q[1].CFrame = cf * CFrame.new(q[2]) end
		end
	end)
end

function fxs.gancho(de, ate)
	local comp = (ate - de).Magnitude
	local c = peca(V(0.4, 0.4, 1), CFrame.lookAt(de, ate), rgb(170, 170, 180), Enum.Material.Metal)
	local ponta = peca(V(1.6, 0.4, 1.2), CFrame.lookAt(de, ate), rgb(210, 210, 215), Enum.Material.Metal)
	local meio = CFrame.lookAt(de:Lerp(ate, 0.5), ate)
	tween(c, 0.12, { Size = V(0.4, 0.4, comp), CFrame = meio })
	tween(ponta, 0.12, { CFrame = meio.Rotation + ate })
	task.delay(0.15, function()
		tween(c, 0.4, { Size = V(0.4, 0.4, 1), CFrame = meio.Rotation + de })
		tween(ponta, 0.4, { CFrame = meio.Rotation + de })
	end)
	Debris:AddItem(c, 0.6)
	Debris:AddItem(ponta, 0.6)
end

-- quem controla o corpo é o próprio jogador, então o empurrão é aplicado aqui
function fxs.empurrao(vel)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	hum:ChangeState(Enum.HumanoidStateType.Freefall)
	root.AssemblyLinearVelocity = vel
	tremor = math.max(tremor, 0.6)
end

remoto.OnClientEvent:Connect(function(tipo, ...)
	local f = fxs[tipo]
	if f then f(...) end
end)
