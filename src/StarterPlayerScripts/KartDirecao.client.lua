-- Direção do kart do jogador (roda no cliente, que é o dono da física), câmera, controles, painel e minimapa
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local P = require(ReplicatedStorage:WaitForChild("PistaConfig"))
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Kart")
local ctx = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("KartContext")
local karts = workspace:WaitForChild("Karts")
local aTiro, aItem, aPulo, aDrift, aVoltar = ctx:WaitForChild("Tiro"), ctx:WaitForChild("Item"), ctx:WaitForChild("Pulo"), ctx:WaitForChild("Drift"), ctx:WaitForChild("Voltar")

local ALTURA = 0.65 -- centro do chassi acima do chão
local RE, FREIO, INERCIA = 25, 95, 20
local TURBO_VEL = 45
local PLANO = Vector3.new(1, 0, 1)
local ICONES = { Nitro = "⚡", Foguete = "🚀", Mina = "💣", Oleo = "🛢️", Escudo = "🛡️", Reparo = "🔧" }
local NOMES = { Nitro = "Nitro", Foguete = "Foguete", Mina = "Mina", Oleo = "Óleo", Escudo = "Escudo", Reparo = "Conserto" }

---------------------------------------------------------------- painel
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function canto(o, r) new("UICorner", { CornerRadius = UDim.new(0, r) }, o) return o end
local ESCURO, BRANCO = Color3.fromRGB(16, 18, 30), Color3.new(1, 1, 1)
local gui = new("ScreenGui", { Name = "KartGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 15 }, player:WaitForChild("PlayerGui"))
local function rotulo(pai, props)
	local t = { BackgroundTransparency = 1, TextColor3 = BRANCO, Font = Enum.Font.FredokaOne, TextScaled = true, Text = "" }
	for k, v in props do t[k] = v end
	return new("TextLabel", t, pai)
end
local base = canto(new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(430, 84), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.25 }, gui), 16)
local escala = new("UIScale", {}, base)
local tLugar = rotulo(base, { Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(74, 68), TextColor3 = Color3.fromRGB(255, 220, 70) })
local vidaFundo = canto(new("Frame", { Position = UDim2.fromOffset(94, 12), Size = UDim2.fromOffset(236, 24), BackgroundColor3 = Color3.fromRGB(50, 52, 70) }, base), 8)
local vidaBar = canto(new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(80, 220, 110) }, vidaFundo), 8)
local tVida = rotulo(vidaFundo, { Size = UDim2.fromScale(1, 1), TextScaled = false, TextSize = 16 })
local tArma = rotulo(base, { Position = UDim2.fromOffset(94, 42), Size = UDim2.fromOffset(150, 30), TextScaled = false, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left })
local tVel = rotulo(base, { Position = UDim2.fromOffset(236, 40), Size = UDim2.fromOffset(94, 34), TextXAlignment = Enum.TextXAlignment.Right })
local caixaItem = canto(new("Frame", { Position = UDim2.fromOffset(344, 6), Size = UDim2.fromOffset(76, 72), BackgroundColor3 = Color3.fromRGB(40, 42, 62) }, base), 12)
local bordaItem = new("UIStroke", { Color = Color3.fromRGB(255, 90, 220), Thickness = 2 }, caixaItem)
local tItem = rotulo(caixaItem, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 42) })
local tItemNome = rotulo(caixaItem, { Position = UDim2.new(0, 2, 1, -24), Size = UDim2.new(1, -4, 0, 20), TextScaled = false, TextSize = 13 })
local tAviso = rotulo(gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.66), Size = UDim2.new(0.6, 0, 0, 40), TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(90, 255, 220) })
local tDica = rotulo(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -100), Size = UDim2.new(0.8, 0, 0, 20), TextScaled = false, TextSize = 14, TextStrokeTransparency = 0.4 })
local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 0, 0), BackgroundTransparency = 1, ZIndex = 0 }, gui)

local function botao(texto, cor, pos, tam, acao)
	local b = canto(new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = pos, Size = tam, BackgroundColor3 = cor, Text = texto, Font = Enum.Font.FredokaOne, TextSize = 16, TextColor3 = BRANCO }, gui), 8)
	b.Activated:Connect(acao)
	return b
end
botao("Sair", Color3.fromRGB(190, 55, 55), UDim2.new(1, -12, 0, 204), UDim2.fromOffset(80, 32), function() remote:FireServer("sair") end)
botao("↩ Pista", Color3.fromRGB(60, 110, 200), UDim2.new(1, -98, 0, 204), UDim2.fromOffset(94, 32), function() remote:FireServer("voltar") end)
local toques = {}
for _, t in { { "🔫", 92, -28, -110, Color3.fromRGB(255, 90, 60), aTiro }, { "🎁", 68, -132, -110, Color3.fromRGB(200, 70, 200), aItem }, { "⬆️", 68, -38, -212, Color3.fromRGB(60, 170, 255), aPulo }, { "🌀", 60, -120, -190, Color3.fromRGB(255, 170, 40), aDrift } } do
	local b = new("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, t[3], 1, t[4]), Size = UDim2.fromOffset(t[2], t[2]), BackgroundColor3 = t[5], BackgroundTransparency = 0.25, Text = t[1], TextSize = t[2] * 0.45 }, gui)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, b)
	new("InputBinding", { Name = "Toque", UIButton = b }, t[6])
	table.insert(toques, b)
end
local function porDispositivo()
	local tipo = UserInputService.PreferredInput
	for _, b in toques do b.Visible = tipo == Enum.PreferredInput.Touch end
	escala.Scale = tipo == Enum.PreferredInput.Touch and 0.72 or 1
	tDica.Text = tipo == Enum.PreferredInput.Touch and "" or tipo == Enum.PreferredInput.Gamepad and "R2 acelera • R1 atira • X item • A pula/manobra • L1 derrapa • Y volta à pista"
		or "W/S acelera • A/D vira • F ou clique atira • E item • Espaço pula/manobra • Shift derrapa • R volta à pista"
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(porDispositivo)
porDispositivo()

---------------------------------------------------------------- minimapa
local mapa = canto(new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 64), Size = UDim2.fromOffset(210, 132), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.35 }, gui), 12)
local tracado = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, mapa)
local function noMapa(pos, arena)
	if arena then
		local d = pos - P.ARENA.CENTRO
		return UDim2.fromScale(0.5 + d.X / P.ARENA.X * 0.45, 0.5 + d.Z / P.ARENA.Z * 0.45)
	end
	local d = pos - P.CENTRO
	return UDim2.fromScale(0.5 + d.X / 1640, 0.5 + d.Z / 1030)
end
for i = 1, P.N, 2 do
	local a, b = noMapa(P.ponto(i)), noMapa(P.ponto(i + 2))
	local pa, pb = Vector2.new(a.X.Scale * 210, a.Y.Scale * 132), Vector2.new(b.X.Scale * 210, b.Y.Scale * 132)
	new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = a:Lerp(b, 0.5), Size = UDim2.fromOffset((pb - pa).Magnitude + 2, 5), Rotation = math.deg(math.atan2(pb.Y - pa.Y, pb.X - pa.X)), BackgroundColor3 = i == 1 and Color3.fromRGB(255, 220, 60) or Color3.fromRGB(150, 155, 180), BorderSizePixel = 0 }, tracado)
end
local pontos = {}
local function atualizarMapa(meu)
	local cena = meu:GetAttribute("Cena")
	tracado.Visible = cena == "corrida"
	for k, f in pontos do
		if not k.Parent then f:Destroy() pontos[k] = nil end
	end
	for _, k in karts:GetChildren() do
		local ch = k:FindFirstChild("Chassis")
		if not ch then continue end
		local f = pontos[k]
		if not f then
			f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(k == meu and 12 or 8, k == meu and 12 or 8), BackgroundColor3 = k == meu and Color3.fromRGB(255, 230, 60) or k:GetAttribute("Robo") and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(80, 200, 255), ZIndex = k == meu and 3 or 2 }, mapa)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
			pontos[k] = f
		end
		f.Visible = k:GetAttribute("Cena") == cena
		f.Position = noMapa(ch.Position, cena ~= "corrida")
	end
end

---------------------------------------------------------------- estado da direção
local kart, chassis, banco, hum
local s, yaw, extra = 0, 0, Vector3.zero
local noChao, foraDesde, soltoAte, ultimoChao = true, 0, 0, nil
local turboAte, driftLado, driftCarga = 0, 0, 0
local giro, giroFeito, tremor = nil, false, 0
local inclina, angVis = 0, 0
local camDir = Vector3.zAxis
local raio = RaycastParams.new()
raio.FilterType = Enum.RaycastFilterType.Include

local function aviso(t)
	tAviso.Text = t
	task.delay(0.9, function() if tAviso.Text == t then tAviso.Text = "" end end)
end
local function turbo(t)
	turboAte = math.max(turboAte, os.clock() + t)
	if kart then kart:SetAttribute("TurboLocal", workspace:GetServerTimeNow() + t) end
end
local function yawReal() local l = chassis.CFrame.LookVector return math.atan2(-l.X, -l.Z) end

local function sonda(p)
	return workspace:Raycast(p + Vector3.yAxis * 4, Vector3.yAxis * -16, raio)
end

local function pular()
	if not kart or not kart:GetAttribute("Ligado") then return end
	local agora = os.clock()
	if noChao then
		noChao, foraDesde, soltoAte, giroFeito = false, agora, agora + 0.18, false
		chassis.AssemblyLinearVelocity = chassis.AssemblyLinearVelocity * PLANO + Vector3.yAxis * 36 * kart:GetAttribute("Salto")
	elseif not giro and not giroFeito and agora - foraDesde > 0.08 then
		giro = 0
		aviso("🌟 MANOBRA!")
	end
end
aPulo.Pressed:Connect(pular)
aItem.Pressed:Connect(function() remote:FireServer("item") end)
aVoltar.Pressed:Connect(function() remote:FireServer("voltar") end)
aTiro.Pressed:Connect(function() if kart then remote:FireServer("tiro", true) end end)
aTiro.Released:Connect(function() remote:FireServer("tiro", false) end)

local function dirigir(dt)
	if not chassis or not chassis.Parent or not kart:GetAttribute("Ligado") or chassis.Anchored then return end
	local agora, srv = os.clock(), workspace:GetServerTimeNow()
	local tracao, direcao = chassis:FindFirstChild("Tracao"), chassis:FindFirstChild("Direcao")
	if not tracao or not direcao then return end
	local pos, v = chassis.Position, chassis.AssemblyLinearVelocity
	local parado = (kart:GetAttribute("Tonto") or 0) > srv or kart:GetAttribute("Quebrado") == true
	local acelera = parado and 0 or banco.ThrottleFloat
	local vira = parado and 0 or banco.SteerFloat

	-- chão na frente e atrás
	local frente = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local f, t = sonda(pos + frente * 4.2), sonda(pos - frente * 4.2)
	local hf, ht = f and pos.Y - f.Position.Y or 99, t and pos.Y - t.Position.Y or 99
	local antes = noChao
	noChao = agora > soltoAte and ht < 2.4 and hf < 2.8
	if antes and not noChao and agora > soltoAte then -- saiu do chão
		foraDesde, giroFeito = agora, false
		local salto = ultimoChao and ultimoChao:GetAttribute("Salto")
		if salto and s > 25 then
			local vy = salto * (1 + (kart:GetAttribute("Salto") - 1) * 0.5) * math.clamp(s / 85, 0.5, 1.15)
			chassis.AssemblyLinearVelocity = Vector3.new(v.X, vy, v.Z)
			soltoAte = agora + 0.15
			aviso("⬆️ ESPAÇO = MANOBRA")
		end
	elseif noChao and not antes then -- pousou
		tremor = math.max(tremor, 0.25)
		if giroFeito then turbo(0.9 * kart:GetAttribute("Salto")) aviso("🔥 TURBO DA MANOBRA!") end
		giro, giroFeito = nil, false
	end
	local piso = noChao and (f and f.Instance or t and t.Instance)
	if noChao then
		ultimoChao = t and t.Instance or piso
		if piso.Name == "Turbo" and agora > turboAte - 0.9 then
			turbo(1.5)
			s = math.max(s, kart:GetAttribute("Vel")) + 20
			aviso("🔥 TURBO!")
		elseif ultimoChao.Name == "Escada" and s > 10 then
			tremor = math.max(tremor, 0.3)
		end
	end

	-- velocidade
	local max = kart:GetAttribute("Vel")
	local comTurbo = agora < turboAte or (kart:GetAttribute("Turbo") or 0) > srv
	local topo = max + (comTurbo and TURBO_VEL or 0)
	if parado then s -= math.sign(s) * math.min(math.abs(s), 120 * dt)
	elseif s > topo then s = math.max(s - INERCIA * 2 * dt, topo)
	elseif acelera > 0 or comTurbo then s = math.min(s + kart:GetAttribute("Acel") * (comTurbo and 2 or 1) * (noChao and 1 or 0.4) * dt, topo)
	elseif acelera < 0 then s = s > 0 and math.max(s - FREIO * dt, 0) or math.max(s - 30 * dt, -RE)
	else s = s > 0 and math.max(s - INERCIA * dt, 0) or math.min(s + INERCIA * dt, 0) end
	local real = (v * PLANO):Dot(frente)
	if math.abs(s) > math.abs(real) + 25 and extra.Magnitude < 5 then s = math.sign(s) * (math.abs(real) + 25) end -- bateu

	-- derrapagem: segurar numa curva carrega um mini turbo
	local apertou = aDrift:GetState()
	if driftLado == 0 and apertou and noChao and s > 45 and math.abs(vira) > 0.3 then
		driftLado, driftCarga = math.sign(vira), 0
	elseif driftLado ~= 0 and (not apertou or s < 35 or parado) then
		if driftCarga > 0.9 and not parado then turbo(driftCarga > 2 and 1.7 or 0.9) aviso(driftCarga > 2 and "🔥🔥 SUPER DERRAPADA!" or "🔥 DERRAPADA!") end
		driftLado = 0
	end
	local aperto = math.clamp(math.abs(s) / 20, 0, 1) * (s >= 0 and 1 or -1) * (1 - 0.35 * math.clamp(s / 150, 0, 1)) * (noChao and 1 or 0.5)
	if driftLado ~= 0 then
		driftCarga += dt
		yaw -= driftLado * kart:GetAttribute("Curva") * (1 + 0.55 * vira * driftLado) * aperto * dt
	else
		yaw -= vira * kart:GetAttribute("Curva") * aperto * dt
	end
	frente = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))

	-- força
	extra *= math.exp(-4 * dt)
	local plano = frente * s + extra
	local queda = 0
	if noChao then
		local ladeira = f and t and (f.Position.Y - t.Position.Y) / 8.4 or 0
		queda = math.clamp(ladeira * s + (ALTURA - (hf + ht) / 2) * 14, -110, 110)
		inclina += (math.atan(ladeira) - inclina) * math.min(1, dt * 18)
	else
		inclina += (math.clamp(math.atan2(v.Y, math.max(40, math.abs(s))) * 0.6, -0.6, 0.6) - inclina) * math.min(1, dt * 5)
	end
	tracao.MaxAxesForce = Vector3.new(2e5, noChao and 4e5 or 0, 2e5)
	tracao.VectorVelocity = Vector3.new(plano.X, queda, plano.Z)

	-- corpo: derrapada, manobra e pirueta de quem foi atingido
	angVis += ((driftLado ~= 0 and -driftLado * 0.42 or 0) - angVis) * math.min(1, dt * 8)
	local volta = 0
	if giro then
		giro += dt / 0.45
		volta = giro * math.pi * 2
		if giro >= 1 then giro, giroFeito, volta = nil, true, 0 end
	end
	if (kart:GetAttribute("Tonto") or 0) > srv then volta = agora * 14 end
	local tomba = -vira * math.clamp(s / 100, 0, 1) * (kart:GetAttribute("Estilo") == "bicicleta" and 0.35 or kart:GetAttribute("Estilo") == "skate" and 0.2 or 0.06)
	direcao.CFrame = CFrame.Angles(0, yaw, 0) * CFrame.Angles(inclina, 0, 0) * CFrame.Angles(0, angVis + volta, tomba)
end
RunService.PreSimulation:Connect(dirigir)

---------------------------------------------------------------- câmera e painel
local function camera(dt)
	if not chassis or not chassis.Parent then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	if not kart:GetAttribute("Ligado") then yaw = yawReal() end
	local frente = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	camDir = camDir:Lerp(frente, math.min(1, dt * 7))
	camDir = camDir.Magnitude > 0.05 and camDir.Unit or frente
	tremor = math.max(0, tremor - dt)
	local t = tremor * 1.6
	local pos = chassis.Position + Vector3.new((math.random() - 0.5) * t, (math.random() - 0.5) * t, 0)
	cam.CFrame = CFrame.lookAt(pos - camDir * 18 + Vector3.yAxis * 8.5, pos + camDir * 14 + Vector3.yAxis * 2)
	cam.Focus = chassis.CFrame
	flash.BackgroundTransparency = math.min(1, flash.BackgroundTransparency + dt * 3)

	tVel.Text = math.floor(math.abs(s) * 1.6) .. " km/h"
	local vida, total = kart:GetAttribute("Vida") or 0, kart:GetAttribute("VidaMax") or 100
	local fr = math.clamp(vida / total, 0, 1)
	vidaBar.Size = UDim2.fromScale(fr, 1)
	vidaBar.BackgroundColor3 = Color3.fromRGB(230, 60, 50):Lerp(Color3.fromRGB(80, 220, 110), fr)
	tVida.Text = "🔧 " .. vida .. "/" .. total
	tLugar.Text = (kart:GetAttribute("Lugar") or "-") .. "º"
	local i = kart:GetAttribute("Item")
	tItem.Text, tItemNome.Text = i and ICONES[i] or "", i and NOMES[i] or "vazio"
	bordaItem.Transparency = i and 0 or 0.7
	atualizarMapa(kart)
end

local function largar()
	if not kart then return end
	RunService:UnbindFromRenderStep("KartCamera")
	if hum and hum.Parent then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
	kart, chassis, banco = nil, nil, nil
	gui.Enabled, ctx.Enabled = false, false
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	if hum and hum.Parent then cam.CameraSubject = hum end
end
local function pegar(k)
	local ch, b = k:WaitForChild("Chassis", 10), k:WaitForChild("Banco", 10)
	local char = player.Character
	if not ch or not b or not k.Parent or not char then return end
	largar()
	kart, chassis, banco, hum = k, ch, b, char:FindFirstChildOfClass("Humanoid")
	raio.FilterDescendantsInstances = { workspace:WaitForChild("Pista"), workspace:WaitForChild("Destruicao") }
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) end -- Espaço faz manobra; para sair, use o botão
	s, extra, turboAte, driftLado, giro, giroFeito, noChao, soltoAte, angVis, inclina = 0, Vector3.zero, 0, 0, nil, false, true, 0, 0, 0
	yaw = yawReal()
	camDir = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local arma = Config.find(Config.ArmasKart, k:GetAttribute("Arma"))
	tArma.Text = arma and arma.nome or ""
	gui.Enabled, ctx.Enabled = true, true
	tDica.Visible = true
	task.delay(22, function() if kart == k then tDica.Visible = false end end)
	k:GetAttributeChangedSignal("Volta"):Connect(function() -- o servidor moveu o kart
		task.wait(0.1)
		if kart ~= k then return end
		s, extra, driftLado, giro = 0, Vector3.zero, 0, nil
		yaw = yawReal()
	end)
	RunService:BindToRenderStep("KartCamera", Enum.RenderPriority.Camera.Value + 1, camera)
end
local function ver(k)
	if k:GetAttribute("Dono") == player.UserId then pegar(k) end
end
karts.ChildAdded:Connect(ver)
karts.ChildRemoved:Connect(function(k) if k == kart then largar() end end)
for _, k in karts:GetChildren() do task.spawn(ver, k) end

remote.OnClientEvent:Connect(function(tipo, v)
	if not kart then return end
	if tipo == "dano" then
		flash.BackgroundTransparency = 0.65
		tremor = math.max(tremor, 0.15)
	elseif tipo == "batida" then
		extra += v * 55
		s *= 0.35
		tremor = 0.5
	elseif tipo == "explosao" and (v - chassis.Position).Magnitude < 60 then
		tremor = math.max(tremor, 0.5)
	end
end)
