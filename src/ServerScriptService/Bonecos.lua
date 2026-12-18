-- Bonecos de blocos (robôs do futebol e guardas do presídio). As pernas são animadas no cliente (BonecosFX).
local M = {}

-- op: corpo, perna, pele (Color3); olhos (Color3, neon); bone (Color3); numero (texto); metal, humanoide (bool)
function M.criar(nome, op)
	local model = Instance.new("Model")
	model.Name = nome
	local root
	local function peca(n, size, cf, cor, mat, shape)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.CFrame = n, size, cor, cf
		p.Material = mat or Enum.Material.SmoothPlastic
		if shape then p.Shape = shape end
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanCollide, p.CanTouch, p.CanQuery = n == "HumanoidRootPart", false, false
		p.Massless = n ~= "HumanoidRootPart"
		if root then
			local w = Instance.new("Weld")
			w.Name, w.Part0, w.Part1, w.C0 = "Junta", root, p, cf
			w.Parent = p
		end
		p.Parent = model
		return p
	end
	root = peca("HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(), op.corpo)
	model.PrimaryPart = root
	local metal = op.metal and Enum.Material.Metal or nil
	local tronco = peca("Tronco", Vector3.new(2.1, 2.1, 1.1), CFrame.new(), op.corpo, metal)
	peca("Cabeca", Vector3.new(1.3, 1.2, 1.2), CFrame.new(0, 1.7, 0), op.pele, metal)
	for _, x in { -0.3, 0.3 } do
		peca("Olho", Vector3.new(0.26, 0.3, 0.1), CFrame.new(x, 1.8, -0.62), op.olhos, Enum.Material.Neon)
	end
	for nomeP, x in { BracoE = -1.45, BracoD = 1.45 } do peca(nomeP, Vector3.new(0.8, 2, 0.8), CFrame.new(x, 0, 0), op.pele) end
	for nomeP, x in { PernaE = -0.55, PernaD = 0.55 } do peca(nomeP, Vector3.new(0.95, 2, 1), CFrame.new(x, -2, 0), op.perna) end
	if op.bone then
		peca("Bone", Vector3.new(1.5, 0.5, 1.4), CFrame.new(0, 2.5, 0), op.bone)
		peca("Aba", Vector3.new(1.4, 0.15, 0.7), CFrame.new(0, 2.32, -0.9), op.bone)
		peca("Distintivo", Vector3.new(0.4, 0.4, 0.1), CFrame.new(0.5, 0.5, -0.6), Color3.fromRGB(255, 210, 60), Enum.Material.Neon)
	end
	if op.metal then
		peca("Antena", Vector3.new(0.15, 0.9, 0.15), CFrame.new(0, 2.6, 0), Color3.fromRGB(70, 70, 80), Enum.Material.Metal)
		peca("Lampada", Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 3.1, 0), op.olhos, Enum.Material.Neon, Enum.PartType.Ball)
	end
	if op.numero then
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Back
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, op.numero, Color3.new(1, 1, 1)
		t.Font, t.TextScaled = Enum.Font.FredokaOne, true
		t.Parent = sg
		sg.Parent = tronco
	end
	if op.humanoide then
		local hum = Instance.new("Humanoid")
		hum.RequiresNeck = false
		hum.HipHeight = 2
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.BreakJointsOnDeath = false
		hum.Parent = model
	end
	return model
end

return M
