-- Monta um kart detalhado a partir do estilo do catálogo.
-- A peça "Chassis" (invisível) faz a física; o resto é visual (sem massa, sem colisão).
-- As rodas usam Welds chamados "Eixo" para o cliente animar giro e esterço.
local KartBuilder = {}

local DARK = Color3.fromRGB(28, 28, 32)
local METAL = Color3.fromRGB(170, 175, 185)

local STYLES = {
	classico = { wheel = 1.2, width = 1.2, lift = 0, spoiler = 1, nose = "curto", trim = Color3.fromRGB(255, 255, 255) },
	turbo = { wheel = 1.25, width = 1.4, lift = 0, spoiler = 1.3, nose = "curto", trim = Color3.fromRGB(255, 255, 255), stripes = true },
	foguete = { wheel = 1.2, width = 1.3, lift = 0, spoiler = 1.2, nose = "curto", trim = Color3.fromRGB(0, 255, 255), flames = true, neonTrim = true, fins = true },
	monstro = { wheel = 2.3, width = 2, lift = 1.3, spoiler = 0.8, nose = "curto", trim = Color3.fromRGB(80, 255, 80), roll = true },
	f1 = { wheel = 1.3, width = 1.6, lift = 0, spoiler = 1.8, nose = "f1", trim = Color3.fromRGB(255, 255, 255), flames = true, stripes = true },
	skate = { wheel = 0.45, width = 0.5, lift = 0, spoiler = 0.1, nose = "curto", trim = Color3.fromRGB(255, 255, 255), especial = "skate" },
	bicicleta = { wheel = 1.6, width = 0.35, lift = 0, spoiler = 0.1, nose = "curto", trim = Color3.fromRGB(255, 255, 255), especial = "bicicleta" },
	vip = { wheel = 1.3, width = 1.5, lift = 0, spoiler = 1.5, nose = "curto", trim = Color3.fromRGB(255, 240, 150), flames = true, neonTrim = true, crown = true, gold = true },
}

local function part(model, chassis, name, class, size, cf, color, material, paint)
	local p = Instance.new(class or "Part")
	p.Name = name
	p.Size = size
	p.CFrame = chassis.CFrame * cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if paint then p:SetAttribute("Pintura", true) end
	p.Parent = model
	local w = Instance.new("WeldConstraint")
	w.Part0 = chassis
	w.Part1 = p
	w.Parent = p
	return p
end

-- skate e bicicleta: troca a carroceria do kart por peças próprias
local function especial(model, chassis, st, cor, mat)
	for _, o in model:GetChildren() do
		if o ~= chassis and o.Name ~= "Banco" then o:Destroy() end
	end
	local function P(nome, size, cf, c, m, pinta, classe) return part(model, chassis, nome, classe, size, cf, c, m, pinta) end
	local function roda(pos, dianteira)
		local r, w = st.wheel, st.width
		local o = part(model, chassis, "Roda", nil, Vector3.new(w, r * 2, r * 2), CFrame.new(pos), DARK, Enum.Material.Rubber)
		o.Shape = Enum.PartType.Cylinder
		o:FindFirstChildOfClass("WeldConstraint"):Destroy()
		o:SetAttribute("Dianteira", dianteira)
		o:SetAttribute("Raio", r)
		local weld = Instance.new("Weld")
		weld.Name, weld.Part0, weld.Part1, weld.C0, weld.Parent = "Eixo", chassis, o, CFrame.new(pos), o
		for _, a in { 0, 90 } do
			local raio = part(model, o, "Raio", nil, Vector3.new(w + 0.06, r * 1.7, 0.14), CFrame.Angles(math.rad(a), 0, 0), METAL, Enum.Material.Metal)
			raio.CastShadow = false
		end
	end
	local banco = model.Banco
	banco.Transparency = 1
	if st.especial == "skate" then
		P("Prancha", Vector3.new(2.6, 0.3, 6.4), CFrame.new(0, 0.5, 0), cor, mat, true)
		P("Lixa", Vector3.new(2.4, 0.06, 6.2), CFrame.new(0, 0.67, 0), DARK, Enum.Material.Sandstone)
		P("Ponta", Vector3.new(2.6, 0.3, 1.6), CFrame.new(0, 0.8, -3.8) * CFrame.Angles(math.rad(24), 0, 0), cor, mat, true)
		P("Cauda", Vector3.new(2.6, 0.3, 1.6), CFrame.new(0, 0.8, 3.8) * CFrame.Angles(math.rad(-24), 0, 0), cor, mat, true)
		for _, z in { -2.2, 2.2 } do
			P("Truck", Vector3.new(2, 0.25, 0.4), CFrame.new(0, 0.1, z), METAL, Enum.Material.Metal)
			for _, x in { -1.1, 1.1 } do roda(Vector3.new(x, -0.15, z), z < 0) end
		end
		banco.CFrame = chassis.CFrame * CFrame.new(0, 1.75, 0) * CFrame.Angles(0, math.rad(-70), 0)
	else
		roda(Vector3.new(0, 1, -3), true)
		roda(Vector3.new(0, 1, 3), false)
		local function tubo(a, b, g, c)
			P("Quadro", Vector3.new(g, g, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), c or cor, mat, not c)
		end
		local pedal, selim, guidao = Vector3.new(0, 1, 0.2), Vector3.new(0, 3.1, 1.2), Vector3.new(0, 3.5, -1.9)
		tubo(pedal, selim, 0.3) tubo(pedal, guidao, 0.3) tubo(selim - Vector3.yAxis * 0.5, guidao - Vector3.yAxis * 0.5, 0.3)
		for _, x in { -0.3, 0.3 } do
			tubo(Vector3.new(x, 1, 3), pedal, 0.18) tubo(Vector3.new(x, 1, 3), selim - Vector3.yAxis * 0.4, 0.18)
			tubo(Vector3.new(x, 1, -3), guidao, 0.2, METAL)
		end
		P("Guidao", Vector3.new(2.8, 0.25, 0.25), CFrame.new(0, 3.9, -1.8), DARK)
		tubo(guidao, Vector3.new(0, 3.9, -1.8), 0.25, METAL)
		P("Selim", Vector3.new(0.9, 0.3, 1.5), CFrame.new(selim), DARK, Enum.Material.Fabric)
		P("Pedais", Vector3.new(2, 0.2, 0.6), CFrame.new(pedal), METAL, Enum.Material.Metal)
		banco.CFrame = chassis.CFrame * CFrame.new(0, 2.95, 1.1)
	end
end

-- arma em cima do kart: cresce e muda de cor conforme evolui
local FASES = { { 1, Color3.fromRGB(120, 125, 135) }, { 4, Color3.fromRGB(60, 140, 255) }, { 7, Color3.fromRGB(170, 70, 255) }, { 10, Color3.fromRGB(255, 200, 50) } }
function KartBuilder.arma(model, def, nivel)
	local chassis = model.PrimaryPart
	local st = STYLES[model:GetAttribute("Estilo")] or STYLES.classico
	local cor, e = FASES[1][2], 1 + 0.05 * (nivel - 1)
	for _, f in FASES do if nivel >= f[1] then cor = f[2] end end
	local base = st.especial and CFrame.new(0, 1, -4.6) or CFrame.new(0, 1.9 + st.lift, -3.2)
	local function P(nome, size, cf, c, m, forma)
		local p = part(model, chassis, nome, nil, size * e, base * CFrame.new(cf.Position * e) * cf.Rotation, c, m)
		if forma then p.Shape = forma end
		return p
	end
	local CIL, deitado = Enum.PartType.Cylinder, CFrame.Angles(0, math.rad(90), 0)
	local metal, neon = Enum.Material.Metal, Enum.Material.Neon
	P("ArmaBase", Vector3.new(1.6, 0.7, 1.6), CFrame.new(), cor, metal)
	if def.id == "Serra" then
		for _, x in { -1, 1 } do
			P("ArmaLamina", Vector3.new(0.25, 3, 3), CFrame.new(x * 1.6, 0.1, -1), METAL, metal, CIL)
			P("ArmaBrilho", Vector3.new(0.3, 1, 1), CFrame.new(x * 1.6, 0.1, -1), def.cor, neon, CIL)
		end
	elseif def.id == "Raio" then
		P("ArmaTorre", Vector3.new(2.4, 0.6, 0.6), CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), cor, metal, CIL)
		P("ArmaBrilho", Vector3.new(1.5, 1.5, 1.5), CFrame.new(0, 2.7, 0), def.cor, neon, Enum.PartType.Ball)
	else
		local grossura = def.id == "Plasma" and 1.1 or def.id == "Foguetes" and 0.9 or 0.45
		for _, x in def.id == "Plasma" and { 0 } or { -0.6, 0.6 } do
			P("ArmaCano", Vector3.new(3, grossura, grossura), CFrame.new(x, 0.6, -1.2) * deitado, cor, metal, CIL)
			P("ArmaBrilho", Vector3.new(0.3, grossura + 0.15, grossura + 0.15), CFrame.new(x, 0.6, -2.7) * deitado, def.cor, neon, CIL)
		end
	end
end

-- boneco que dirige os karts dos robôs
function KartBuilder.piloto(model, cor)
	local chassis = model.PrimaryPart
	local lift = (STYLES[model:GetAttribute("Estilo")] or STYLES.classico).lift
	local pele = Color3.fromRGB(170, 175, 190)
	for _, d in {
		{ "PilotoCorpo", Vector3.new(2, 2, 1), Vector3.new(0, 2.3, 1), cor }, { "PilotoCabeca", Vector3.new(1.3, 1.2, 1.3), Vector3.new(0, 4, 1), pele },
		{ "PilotoCapacete", Vector3.new(1.5, 0.7, 1.5), Vector3.new(0, 4.5, 1), cor }, { "PilotoVisor", Vector3.new(1.1, 0.35, 0.1), Vector3.new(0, 4.05, 0.32), Color3.fromRGB(90, 255, 255), Enum.Material.Neon },
		{ "PilotoBraco", Vector3.new(0.7, 0.7, 2), Vector3.new(-1.3, 2.6, 0), cor }, { "PilotoBraco", Vector3.new(0.7, 0.7, 2), Vector3.new(1.3, 2.6, 0), cor },
	} do
		part(model, chassis, d[1], nil, d[2], CFrame.new(d[3] + Vector3.new(0, lift, 0)), d[4], d[5])
	end
end

function KartBuilder.build(def, paintColor: Color3?)
	local st = STYLES[def.estilo or "classico"] or STYLES.classico
	local body = paintColor or def.cor
	local bodyMat = st.gold and Enum.Material.Metal or (def.neon and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	local y = st.lift

	local model = Instance.new("Model")
	model.Name = "Kart"
	model:SetAttribute("Estilo", def.estilo or "classico")

	-- física
	local chassis = Instance.new("Part")
	chassis.Name = "Chassis"
	chassis.Size = Vector3.new(6, 0.5, 10) -- flutua um pouco acima do chão (KartDirecao cuida da altura)
	chassis.Transparency = 1
	chassis.CustomPhysicalProperties = PhysicalProperties.new(2, 0.02, 0, 100, 1)
	chassis.CFrame = CFrame.new(0, 1.6, 0)
	chassis.Parent = model
	model.PrimaryPart = chassis

	local function P(name, size, pos, color, mat, paint, class)
		return part(model, chassis, name, class, size, CFrame.new(pos + Vector3.new(0, y, 0)), color, mat, paint)
	end
	local function PC(name, size, cf, color, mat, paint, class)
		return part(model, chassis, name, class, size, CFrame.new(0, y, 0) * cf, color, mat, paint)
	end

	-- carroceria
	P("Assoalho", Vector3.new(5.4, 0.4, 9.4), Vector3.new(0, -0.3, 0), DARK)
	if st.nose == "f1" then
		PC("Bico", Vector3.new(2.4, 1, 5), CFrame.new(0, 0.2, -4.6), body, bodyMat, true, "WedgePart")
		P("AsaDianteira", Vector3.new(7, 0.25, 1.4), Vector3.new(0, -0.3, -6.8), body, bodyMat, true)
		P("AsaDianteiraBorda", Vector3.new(7, 0.5, 0.2), Vector3.new(0, -0.1, -6.2), st.trim, Enum.Material.Neon)
	else
		PC("Bico", Vector3.new(4.6, 1.4, 3), CFrame.new(0, 0.6, -3.6), body, bodyMat, true, "WedgePart")
		P("ParaChoque", Vector3.new(5.2, 0.6, 0.6), Vector3.new(0, -0.1, -5.1), DARK)
	end
	for _, sx in { -1, 1 } do
		P("Lateral", Vector3.new(1.2, 1.1, 5.4), Vector3.new(sx * 2.4, 0.5, 0.6), body, bodyMat, true)
		if st.neonTrim then
			P("FaixaNeon", Vector3.new(0.15, 0.25, 5.4), Vector3.new(sx * 3.05, 0.4, 0.6), st.trim, Enum.Material.Neon)
		end
		if st.fins then
			PC("Aleta", Vector3.new(0.3, 1.6, 2.4), CFrame.new(sx * 2.4, 1.6, 3.6) * CFrame.Angles(math.rad(-20), 0, 0), body, bodyMat, true)
		end
		-- farol
		local head = P("Farol", Vector3.new(0.9, 0.4, 0.2), Vector3.new(sx * 1.5, 0.75, st.nose == "f1" and -2.2 or -5.0), Color3.fromRGB(255, 250, 220), Enum.Material.Neon)
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Front
		spot.Range = 40
		spot.Angle = 50
		spot.Brightness = 3
		spot.Parent = head
		-- lanterna
		P("Lanterna", Vector3.new(0.8, 0.3, 0.15), Vector3.new(sx * 1.9, 1.0, 5.0), Color3.fromRGB(255, 30, 30), Enum.Material.Neon)
	end
	if st.stripes then
		P("Faixa", Vector3.new(0.8, 0.05, 3), Vector3.new(0, 1.32, -3.6), st.trim, Enum.Material.SmoothPlastic)
	end

	-- cockpit
	P("Encosto", Vector3.new(3, 2.4, 0.5), Vector3.new(0, 1.7, 2.6), DARK, Enum.Material.Fabric)
	local volanteBase = PC("Coluna", Vector3.new(0.3, 0.3, 1.4), CFrame.new(0, 1.3, -1.6) * CFrame.Angles(math.rad(30), 0, 0), DARK)
	PC("Volante", Vector3.new(0.25, 1.5, 1.5), CFrame.new(0, 1.75, -1.1) * CFrame.Angles(math.rad(30), 0, 0) * CFrame.Angles(0, math.rad(90), 0), DARK, Enum.Material.SmoothPlastic, false, "Part").Shape = Enum.PartType.Cylinder

	local seat = Instance.new("VehicleSeat")
	seat.Name = "Banco"
	seat.Size = Vector3.new(3, 0.6, 3)
	seat.Color = DARK
	seat.Material = Enum.Material.Fabric
	seat.Massless = true
	seat.CanCollide = false
	seat.MaxSpeed = 0
	seat.Torque = 0
	seat.HeadsUpDisplay = false
	seat.CFrame = chassis.CFrame * CFrame.new(0, 0.9 + y, 1)
	seat.Parent = model
	local sw = Instance.new("WeldConstraint"); sw.Part0 = chassis; sw.Part1 = seat; sw.Parent = seat

	-- motor e escapamento
	P("Motor", Vector3.new(3, 1.4, 1.6), Vector3.new(0, 1, 4.1), Color3.fromRGB(60, 60, 68), Enum.Material.DiamondPlate)
	local flameAtts = {}
	for _, sx in { -0.8, 0.8 } do
		local pipe = PC("Escapamento", Vector3.new(1.6, 0.5, 0.5), CFrame.new(sx, 1.3, 5.2) * CFrame.Angles(0, math.rad(90), 0), METAL, Enum.Material.Metal)
		pipe.Shape = Enum.PartType.Cylinder
		local a = Instance.new("Attachment")
		a.Name = "Chama"
		a.Position = Vector3.new(-0.85, 0, 0)
		a.Parent = pipe
		table.insert(flameAtts, a)
	end

	-- aerofólio
	local s = st.spoiler
	for _, sx in { -1.8, 1.8 } do
		P("SuporteAsa", Vector3.new(0.3, 1.2 * s, 0.6), Vector3.new(sx, 1.5 + 0.6 * s, 4.6), DARK)
	end
	local wing = P("Aerofolio", Vector3.new(6 + s, 0.3, 1.2 + 0.4 * s), Vector3.new(0, 2.1 + 1.2 * s, 4.7), body, bodyMat, true)
	P("AsaPonta", Vector3.new(0.25, 1, 1.6 + 0.4 * s), Vector3.new(-(3 + s / 2), 2.1 + 1.2 * s, 4.7), st.trim, Enum.Material.Neon)
	P("AsaPonta", Vector3.new(0.25, 1, 1.6 + 0.4 * s), Vector3.new(3 + s / 2, 2.1 + 1.2 * s, 4.7), st.trim, Enum.Material.Neon)
	if st.crown then
		P("Coroa", Vector3.new(1.4, 0.6, 1.4), Vector3.new(0, 2.6 + 1.2 * s, 4.7), Color3.fromRGB(255, 210, 60), Enum.Material.Neon)
	end
	if st.roll then
		P("Santantonio", Vector3.new(4, 0.4, 0.4), Vector3.new(0, 4.2, 2.6), METAL, Enum.Material.Metal)
		for _, sx in { -1.8, 1.8 } do
			P("SantantonioPerna", Vector3.new(0.4, 2.6, 0.4), Vector3.new(sx, 3, 2.6), METAL, Enum.Material.Metal)
		end
		-- ligacao visual entre carroceria e rodas grandes
		P("Suspensao", Vector3.new(7, 0.4, 0.4), Vector3.new(0, -0.6, -3.4), METAL, Enum.Material.Metal)
		P("Suspensao", Vector3.new(7, 0.4, 0.4), Vector3.new(0, -0.6, 3.4), METAL, Enum.Material.Metal)
	end
	if st.gold then
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") and p:GetAttribute("Pintura") then p.Reflectance = 0.25 end
		end
	end

	-- rodas (Weld "Eixo" animável no cliente)
	local r, w = st.wheel, st.width
	local wheelY = -0.6 + r
	for _, pos in {
		{ Vector3.new(-(3 + w / 2 - 0.3), wheelY, -3.4), true },
		{ Vector3.new(3 + w / 2 - 0.3, wheelY, -3.4), true },
		{ Vector3.new(-(3 + w / 2 - 0.3), wheelY, 3.4), false },
		{ Vector3.new(3 + w / 2 - 0.3, wheelY, 3.4), false },
	} do
		local wheel = Instance.new("Part")
		wheel.Name = "Roda"
		wheel.Shape = Enum.PartType.Cylinder
		wheel.Size = Vector3.new(w, r * 2, r * 2)
		wheel.Color = Color3.fromRGB(22, 22, 24)
		wheel.Material = Enum.Material.Rubber
		wheel.CanCollide = false
		wheel.CanQuery = false
		wheel.Massless = true
		wheel.CFrame = chassis.CFrame * CFrame.new(pos[1])
		wheel:SetAttribute("Dianteira", pos[2])
		wheel:SetAttribute("Raio", r)
		wheel.Parent = model
		local weld = Instance.new("Weld")
		weld.Name = "Eixo"
		weld.Part0 = chassis
		weld.Part1 = wheel
		weld.C0 = CFrame.new(pos[1])
		weld.Parent = wheel

		local rim = Instance.new("Part")
		rim.Name = "Calota"
		rim.Shape = Enum.PartType.Cylinder
		rim.Size = Vector3.new(w + 0.06, r * 1.1, r * 1.1)
		rim.Color = st.gold and Color3.fromRGB(255, 210, 60) or METAL
		rim.Material = Enum.Material.Metal
		rim.CanCollide = false
		rim.CanQuery = false
		rim.Massless = true
		rim.CFrame = wheel.CFrame
		rim.Parent = model
		local rw = Instance.new("WeldConstraint"); rw.Part0 = wheel; rw.Part1 = rim; rw.Parent = rim
		-- raio da calota (mostra o giro)
		local spoke = Instance.new("Part")
		spoke.Name = "Raio"
		spoke.Size = Vector3.new(w + 0.1, r * 1.0, 0.25)
		spoke.Color = st.trim
		spoke.Material = Enum.Material.Neon
		spoke.CanCollide = false
		spoke.CanQuery = false
		spoke.Massless = true
		spoke.CFrame = wheel.CFrame
		spoke.Parent = model
		local sw2 = Instance.new("WeldConstraint"); sw2.Part0 = wheel; sw2.Part1 = spoke; sw2.Parent = spoke
	end

	-- atuadores
	local att = Instance.new("Attachment")
	att.Name = "Motor"
	att.Parent = chassis
	local lv = Instance.new("LinearVelocity")
	lv.Name = "Tracao"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(2e5, 0, 2e5) -- o eixo Y só liga quando o kart está no chão
	lv.VectorVelocity = Vector3.zero
	lv.Parent = chassis
	local ao = Instance.new("AlignOrientation")
	ao.Name = "Direcao"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = 1e7
	ao.Responsiveness = 60
	ao.Parent = chassis

	-- fumaça / chamas no escapamento
	local fx = Instance.new("Attachment")
	fx.Name = "Escape"
	fx.Position = Vector3.new(0, 1.3 + y - 1.6 + 1.6, 6)
	fx.Parent = chassis
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Fumaca"
	smoke.Rate = 0
	smoke.Lifetime = NumberRange.new(0.4, 0.8)
	smoke.Speed = NumberRange.new(2, 4)
	smoke.Size = NumberSequence.new(0.6, 1.8)
	smoke.Transparency = NumberSequence.new(0.4, 1)
	smoke.Color = ColorSequence.new(Color3.fromRGB(180, 180, 180))
	smoke.Parent = fx
	for _, a in flameAtts do
		local flame = Instance.new("ParticleEmitter")
		flame.Name = "Chamas"
		flame.Enabled = st.flames == true
		flame.Rate = 0
		flame.Lifetime = NumberRange.new(0.1, 0.25)
		flame.Speed = NumberRange.new(8, 14)
		flame.EmissionDirection = Enum.NormalId.Left
		flame.Size = NumberSequence.new(0.7, 0)
		flame.LightEmission = 1
		flame.Color = ColorSequence.new(Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 60, 0))
		flame.Parent = a
	end

	if st.especial then especial(model, chassis, st, body, bodyMat) end
	return model
end

return KartBuilder
