-- Efeitos visuais dos karts (só no cliente): rodas girando/esterçando e câmera de velocidade
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local karts = workspace:WaitForChild("Karts")

local BASE_FOV = 70
local MAX_STEER = math.rad(28)

local wheelState = {} -- [wheel] = {spin, base}

RunService.RenderStepped:Connect(function(dt)
	for _, kart in karts:GetChildren() do
		local chassis = kart:FindFirstChild("Chassis")
		local seat = kart:FindFirstChild("Banco")
		if not chassis or not seat then continue end
		local vel = chassis.AssemblyLinearVelocity
		local forward = chassis.CFrame.LookVector:Dot(vel)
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
