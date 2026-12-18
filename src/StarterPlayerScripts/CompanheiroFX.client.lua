-- Faz os companheiros de terror flutuarem ao lado dos jogadores
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for i, p in Players:GetPlayers() do
		local comp = p.Character and p.Character:FindFirstChild("Companheiro")
		local nucleo = comp and comp:FindFirstChild("Nucleo")
		local w = nucleo and nucleo:FindFirstChild("Flutuar")
		if w then
			w.C0 = CFrame.new(2.8, 2.2 + math.sin(t * 2.2 + i) * 0.45, 1.8) * CFrame.Angles(0, math.sin(t * 1.3 + i) * 0.25, 0)
		end
	end
end)
