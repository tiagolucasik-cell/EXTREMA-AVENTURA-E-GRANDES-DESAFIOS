-- Balança pernas e braços dos bonecos (robôs do futebol e guardas do presídio) conforme a velocidade
local RunService = game:GetService("RunService")
local PASTAS = { { "Futebol", "Robos" }, { "Presidio", "Rodada" } }
local LADO = { PernaE = 1, PernaD = -1, BracoE = -1, BracoD = 1 }
local estado = setmetatable({}, { __mode = "k" })

RunService.Heartbeat:Connect(function(dt)
	for _, c in PASTAS do
		local pai = workspace:FindFirstChild(c[1])
		local pasta = pai and pai:FindFirstChild(c[2])
		if not pasta then continue end
		for _, m in pasta:GetChildren() do
			local root = m:IsA("Model") and m.PrimaryPart
			if not root or (m.Name ~= "Guarda" and m.Name ~= "Robo") then continue end
			local e = estado[m]
			if not e then
				e = { pos = root.Position, fase = 0, amp = 0, vel = 0, juntas = {} }
				for nome, lado in LADO do
					local p = m:FindFirstChild(nome)
					local w = p and p:FindFirstChild("Junta")
					if w then table.insert(e.juntas, { w = w, lado = lado, c0 = w.C0 }) end
				end
				if #e.juntas < 4 then continue end -- ainda chegando do servidor
				estado[m] = e
			end
			local vel = ((root.Position - e.pos) * Vector3.new(1, 0, 1)).Magnitude / math.max(dt, 1e-3)
			e.pos = root.Position
			e.vel += (math.min(vel, 60) - e.vel) * math.min(1, dt * 6)
			e.amp += (math.clamp(e.vel / 10, 0, 1) * 0.8 - e.amp) * math.min(1, dt * 8)
			e.fase += dt * 11
			for _, j in e.juntas do -- gira pela ponta de cima
				j.w.C0 = j.c0 * CFrame.new(0, 1, 0) * CFrame.Angles(math.sin(e.fase) * e.amp * j.lado, 0, 0) * CFrame.new(0, -1, 0)
			end
		end
	end
end)
