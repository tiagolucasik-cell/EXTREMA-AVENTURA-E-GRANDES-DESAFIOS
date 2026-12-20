-- Efeitos visuais dos karts (só no cliente): rodas girando/esterçando e câmera de velocidade
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local karts = workspace:WaitForChild("Karts")

local BASE_FOV = 70
local MAX_STEER = math.rad(28)

local wheelState = {} -- [wheel] = {spin, base}

-- pose de quem anda de skate (em pé) e de bicicleta (pedalando)
local pedal = {}
local function junta(char, parte, nome, cf)
	local p = char:FindFirstChild(parte)
	local j = p and p:FindFirstChild(nome)
	if j then j.Transform = cf end
end
RunService.PreSimulation:Connect(function(dt)
	for _, kart in karts:GetChildren() do
		local estilo = kart:GetAttribute("Estilo")
		if estilo ~= "skate" and estilo ~= "bicicleta" then continue end
		local seat, chassis = kart:FindFirstChild("Banco"), kart:FindFirstChild("Chassis")
		local char = seat and seat.Occupant and seat.Occupant.Parent
		if not char or not chassis then continue end
		local vel = chassis.AssemblyLinearVelocity.Magnitude
		local function A(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0)) end
		if estilo == "skate" then
			local b = math.clamp(vel / 100, 0, 1) * 14
			junta(char, "LeftUpperLeg", "LeftHip", A(18 + b, 0, -14))
			junta(char, "RightUpperLeg", "RightHip", A(18 + b, 0, 14))
			junta(char, "LeftLowerLeg", "LeftKnee", A(-30 - b))
			junta(char, "RightLowerLeg", "RightKnee", A(-30 - b))
			junta(char, "LeftUpperArm", "LeftShoulder", A(0, 0, -62))
			junta(char, "RightUpperArm", "RightShoulder", A(0, 0, 62))
			junta(char, "LeftLowerArm", "LeftElbow", A(20))
			junta(char, "RightLowerArm", "RightElbow", A(20))
		else
			pedal[kart] = ((pedal[kart] or 0) + math.min(vel, 60) * 0.16 * dt) % (math.pi * 2)
			for k, lado in { "Left", "Right" } do
				local a = pedal[kart] + (k - 1) * math.pi
				junta(char, lado .. "UpperLeg", lado .. "Hip", A(52 + math.sin(a) * 24))
				junta(char, lado .. "LowerLeg", lado .. "Knee", A(-68 + math.cos(a) * 24))
				junta(char, lado .. "UpperArm", lado .. "Shoulder", A(58))
				junta(char, lado .. "LowerArm", lado .. "Elbow", A(18))
			end
		end
	end
	for k in pedal do if not k.Parent then pedal[k] = nil end end
end)

RunService.RenderStepped:Connect(function(dt)
	for _, kart in karts:GetChildren() do
		local chassis = kart:FindFirstChild("Chassis")
		local seat = kart:FindFirstChild("Banco")
		if not chassis or not seat then continue end
		local vel = chassis.AssemblyLinearVelocity
		local forward = kart:GetAttribute("Robo") and (kart:GetAttribute("V") or 0) or chassis.CFrame.LookVector:Dot(vel)
		local steer = seat.SteerFloat
		for _, wheel in kart:GetChildren() do
			if wheel.Name ~= "Roda" then continue end
			local weld = wheel:FindFirstChild("Eixo")
			if not weld then continue end
			local st = wheelState[wheel]
			if not st then
				st = { spin = 0, base = weld.C0, steer = 0 }
				wheelState[wheel] = st
				wheel.Destroying:Once(function() wheelState[wheel] = nil end)
			end
			local radius = wheel:GetAttribute("Raio") or 1.2
			st.spin = (st.spin - forward / radius * dt) % (math.pi * 2)
			local steerAngle = 0
			if wheel:GetAttribute("Dianteira") then
				st.steer += (-steer * MAX_STEER - st.steer) * math.min(1, dt * 12)
				steerAngle = st.steer
			end
			weld.C0 = st.base * CFrame.Angles(0, steerAngle, 0) * CFrame.Angles(st.spin, 0, 0)
		end
	end

	-- câmera: abre o campo de visão com a velocidade e treme no turbo
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seatPart = hum and hum.SeatPart
	local targetFov = BASE_FOV
	if seatPart and seatPart:IsA("VehicleSeat") and seatPart.Parent and seatPart.Parent.Parent == karts then
		local chassis = seatPart.Parent:FindFirstChild("Chassis")
		if chassis then
			local speed = chassis.AssemblyLinearVelocity.Magnitude
			targetFov = BASE_FOV + math.clamp((speed - 40) / 120, 0, 1) * 30
			if speed > 140 then
				local k = 0.08
				camera.CFrame *= CFrame.Angles((math.random() - 0.5) * k * dt * 10, (math.random() - 0.5) * k * dt * 10, 0)
			end
		end
	end
	camera.FieldOfView += (targetFov - camera.FieldOfView) * math.min(1, dt * 4)
end)
