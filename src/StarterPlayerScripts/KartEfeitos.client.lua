-- Parte visual dos karts: robôs andando, nomes e vida, tiros, explosões, escudo, turbo e caixas girando
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local player = Players.LocalPlayer
local karts = workspace:WaitForChild("Karts")
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Kart")
local pasta = Instance.new("Folder")
pasta.Name = "KartEfeitos"
pasta.Parent = workspace
local rng = Random.new()

local function peca(size, cor, cf, forma, mat)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.CFrame = size, cor, mat or Enum.Material.Neon, cf
	p.Shape = forma or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = pasta
	return p
end
local function some(p, t, alvo)
	alvo = alvo or {}
	alvo.Transparency = 1
	TweenService:Create(p, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), alvo):Play()
	Debris:AddItem(p, t)
end
local function risco(a, b, cor, g, t)
	if (b - a).Magnitude < 0.5 then return end
	some(peca(Vector3.new(g, g, (b - a).Magnitude), cor, CFrame.lookAt((a + b) / 2, b)), t)
end

---------------------------------------------------------------- karts
local est = {} -- [kart] = { pos, dir, recebido, escudo, tag... }
local function entrou(k)
	local ch = k:WaitForChild("Chassis", 10)
	if not ch then return end
	local e = { chassis = ch, robo = k:GetAttribute("Robo"), pos = ch.Position, dir = ch.CFrame.LookVector, recebido = os.clock(), fogo = {} }
	est[k] = e
	if e.robo then
		k:GetAttributeChangedSignal("P"):Connect(function() e.recebido = os.clock() end)
		k:GetAttributeChangedSignal("Volta"):Connect(function() e.pular = true end)
	end
	for _, d in k:GetDescendants() do
		if d.Name == "Chamas" and d:IsA("ParticleEmitter") then table.insert(e.fogo, d) end
	end
	if k:GetAttribute("Dono") ~= player.UserId then
		local g = Instance.new("BillboardGui")
		g.Size, g.StudsOffsetWorldSpace, g.MaxDistance, g.AlwaysOnTop, g.Adornee = UDim2.fromOffset(120, 34), Vector3.new(0, 8, 0), 260, true, ch
		local n = Instance.new("TextLabel")
		n.Size, n.BackgroundTransparency, n.TextScaled, n.Font, n.TextColor3, n.TextStrokeTransparency = UDim2.new(1, 0, 0, 22), 1, true, Enum.Font.FredokaOne, Color3.new(1, 1, 1), 0.3
		n.Text, n.Parent = k:GetAttribute("Nome") or "", g
		local f = Instance.new("Frame")
		f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel = UDim2.new(0.1, 0, 0, 25), UDim2.new(0.8, 0, 0, 6), Color3.fromRGB(40, 40, 50), 0
		f.Parent = g
		local b = Instance.new("Frame")
		b.Size, b.BorderSizePixel, b.Parent = UDim2.fromScale(1, 1), 0, f
		e.vida = b
		g.Parent = pasta
		e.tag = g
	end
end
karts.ChildAdded:Connect(entrou)
karts.ChildRemoved:Connect(function(k)
	local e = est[k]
	est[k] = nil
	if e and e.tag then e.tag:Destroy() end
	if e and e.bolha then e.bolha:Destroy() end
end)
for _, k in karts:GetChildren() do task.spawn(entrou, k) end

local caixas = {}
for _, n in { "Pista", "Destruicao" } do
	local f = workspace:WaitForChild(n):WaitForChild("Caixas")
	for _, c in f:GetChildren() do caixas[c] = true end
	f.ChildAdded:Connect(function(c) caixas[c] = true end)
	f.ChildRemoved:Connect(function(c) caixas[c] = nil end)
end

local misseis = {}
RunService.RenderStepped:Connect(function(dt)
	local srv, agora = workspace:GetServerTimeNow(), os.clock()
	for k, e in est do
		local ch = e.chassis
		if not ch.Parent then continue end
		local quebrado = k:GetAttribute("Quebrado") == true
		if e.robo and k:GetAttribute("P") then
			local p, d, v = k:GetAttribute("P"), k:GetAttribute("D"), k:GetAttribute("V")
			local alvo = p + d * v * math.min(agora - e.recebido, 0.25)
			if e.pular or (alvo - e.pos).Magnitude > 60 then
				e.pos, e.dir, e.pular = alvo, d, false
			else
				e.pos += d * v * dt
				e.pos = e.pos:Lerp(alvo, 1 - math.exp(-9 * dt))
				e.dir = e.dir:Lerp(d, 1 - math.exp(-9 * dt)).Unit
			end
			local cf = CFrame.lookAt(e.pos, e.pos + e.dir)
			if (k:GetAttribute("Tonto") or 0) > srv then cf *= CFrame.Angles(0, agora * 14, 0) end
			if quebrado then cf *= CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, 2.6) end
			ch.CFrame = cf
			e.vel = v
		else
			e.vel = ch.AssemblyLinearVelocity.Magnitude
		end
		if e.vida then
			local fr = math.clamp((k:GetAttribute("Vida") or 0) / (k:GetAttribute("VidaMax") or 100), 0, 1)
			e.vida.Size = UDim2.fromScale(fr, 1)
			e.vida.BackgroundColor3 = Color3.fromRGB(230, 60, 50):Lerp(Color3.fromRGB(80, 220, 110), fr)
		end
		local turbo = (k:GetAttribute("Turbo") or 0) > srv or (k:GetAttribute("TurboLocal") or 0) > srv
		local fumaca = ch:FindFirstChild("Escape") and ch.Escape:FindFirstChild("Fumaca")
		if fumaca then
			fumaca.Rate = quebrado and 90 or turbo and 80 or e.vel > 15 and 12 or 0
			if e.turbo ~= turbo or e.quebrado ~= quebrado then
				fumaca.Color = ColorSequence.new(quebrado and Color3.fromRGB(30, 30, 30) or turbo and Color3.fromRGB(255, 120, 0) or Color3.fromRGB(180, 180, 180))
				for _, f in e.fogo do f.Enabled, f.Rate = turbo, 120 end
				e.turbo, e.quebrado = turbo, quebrado
			end
		end
		local escudo = (k:GetAttribute("Escudo") or 0) > srv
		if escudo and not e.bolha then
			e.bolha = peca(Vector3.one * 17, Color3.fromRGB(80, 190, 255), ch.CFrame, Enum.PartType.Ball, Enum.Material.ForceField)
		elseif not escudo and e.bolha then
			e.bolha:Destroy()
			e.bolha = nil
		end
		if e.bolha then e.bolha.CFrame = ch.CFrame end
	end
	local giro = CFrame.Angles(0, agora * 2, 0) * CFrame.Angles(math.rad(35), 0, math.rad(45))
	for c in caixas do c.CFrame = CFrame.new(c.Position) * giro end
	for id, m in misseis do
		local ch = m.alvo and m.alvo.Parent and m.alvo:FindFirstChild("Chassis")
		if ch then m.dir = m.dir:Lerp((ch.Position + Vector3.yAxis - m.pos).Unit, math.min(1, dt * 7)).Unit end
		m.pos += m.dir * m.vel * dt
		m.peca.CFrame = CFrame.lookAt(m.pos, m.pos + m.dir)
		risco(m.pos, m.pos - m.dir * 5, Color3.fromRGB(255, 170, 60), 0.9, 0.35)
		if agora > m.ate then m.peca:Destroy() misseis[id] = nil end
	end
end)

---------------------------------------------------------------- tiros e explosões
local function explosao(pos, r)
	some(peca(Vector3.one * 3, Color3.fromRGB(255, 190, 60), CFrame.new(pos), Enum.PartType.Ball), 0.45, { Size = Vector3.one * r * 1.7, Color = Color3.fromRGB(255, 60, 10) })
	for _ = 1, 8 do
		local d = rng:NextUnitVector() * Vector3.new(1, 0.6, 1) + Vector3.yAxis * 0.5
		local p = peca(Vector3.one * rng:NextNumber(0.8, 2), Color3.fromRGB(60, 55, 60), CFrame.new(pos), nil, Enum.Material.Metal)
		some(p, 0.7, { CFrame = CFrame.new(pos + d * r * 1.3) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0) })
	end
end
remote.OnClientEvent:Connect(function(tipo, a, b, c, d, f)
	local cam = workspace.CurrentCamera.CFrame.Position
	if tipo == "tiro" then
		local def, ch = Config.find(Config.ArmasKart, a), b and b:FindFirstChild("Chassis")
		if not def or (not ch and not d) then return end
		local de = d or ch.Position + ch.CFrame.LookVector * 5 + Vector3.yAxis * 2
		local para = c + Vector3.yAxis * 1.2
		if (de - cam).Magnitude > 500 then return end
		if a == "Plasma" then
			local p = peca(Vector3.one * 2.4, def.cor, CFrame.new(de), Enum.PartType.Ball)
			TweenService:Create(p, TweenInfo.new(0.14, Enum.EasingStyle.Linear), { CFrame = CFrame.new(para) }):Play()
			Debris:AddItem(p, 0.15)
			risco(de, para, def.cor, 0.3, 0.2)
		elseif a == "Raio" then
			local x = de
			for i = 1, 5 do
				local y = de:Lerp(para, i / 5) + (i < 5 and rng:NextUnitVector() * 3 or Vector3.zero)
				risco(x, y, def.cor, 0.5, 0.18)
				x = y
			end
		elseif a == "Serra" then
			for _ = 1, 4 do risco(para, para + rng:NextUnitVector() * 5, Color3.fromRGB(255, 220, 120), 0.2, 0.2) end
		else
			risco(de, para, def.cor, 0.22, 0.09)
		end
	elseif tipo == "missil" then
		misseis[a] = { pos = b, dir = c, vel = d, alvo = f, ate = os.clock() + 2.4, peca = peca(Vector3.new(1.2, 1.2, 4), Color3.fromRGB(235, 60, 40), CFrame.new(b), nil, Enum.Material.Metal) }
	elseif tipo == "fimMissil" then
		if misseis[a] then misseis[a].peca:Destroy() misseis[a] = nil end
	elseif tipo == "explosao" then
		if (a - cam).Magnitude < 700 then explosao(a, b) end
	elseif tipo == "caixote" then
		if (a - cam).Magnitude > 400 then return end
		for _ = 1, 7 do
			local p = peca(Vector3.new(3, 0.4, 1), Color3.fromRGB(170, 120, 70), CFrame.new(a), nil, Enum.Material.Wood)
			some(p, 0.6, { CFrame = CFrame.new(a + rng:NextUnitVector() * 10 + Vector3.yAxis * 4) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0) })
		end
	elseif tipo == "acerto" then -- número do dano
		local p = peca(Vector3.one * 0.1, Color3.new(1, 1, 1), CFrame.new(a + Vector3.new(rng:NextNumber(-2, 2), 5, rng:NextNumber(-2, 2))))
		p.Transparency = 1
		local g = Instance.new("BillboardGui")
		g.Size, g.AlwaysOnTop = UDim2.fromOffset(60, 26), true
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.Text, l.TextScaled, l.Font, l.TextColor3, l.TextStrokeTransparency = UDim2.fromScale(1, 1), 1, "-" .. b, true, Enum.Font.FredokaOne, Color3.fromRGB(255, 230, 80), 0
		l.Parent, g.Parent = g, p
		TweenService:Create(p, TweenInfo.new(0.7), { CFrame = p.CFrame + Vector3.yAxis * 5 }):Play()
		Debris:AddItem(p, 0.7)
	end
end)
