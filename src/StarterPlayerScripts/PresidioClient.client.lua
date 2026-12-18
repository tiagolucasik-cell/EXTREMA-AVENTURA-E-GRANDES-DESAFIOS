-- Presídio (cliente): portão, cartões, plataformas e lasers do obby.
-- Tudo segue o relógio do servidor, então todo mundo vê os lasers na mesma posição.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Presidio")
local presidio = workspace:WaitForChild("Presidio")
local etapas = presidio:WaitForChild("Etapas")
local centro = presidio:WaitForChild("Centro")
local portao = presidio:WaitForChild("Portao")

---------------------------------------------------------------- painel
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Enabled, gui.IgnoreGuiInset, gui.DisplayOrder = "PresidioGui", false, false, true, 15
gui.Parent = player:WaitForChild("PlayerGui")
local flash = Instance.new("Frame")
flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.fromRGB(255, 40, 30), 1
flash.Parent = gui
local bSair = Instance.new("TextButton")
bSair.AnchorPoint, bSair.Position, bSair.Size = Vector2.new(1, 0), UDim2.new(1, -12, 0, 122), UDim2.fromOffset(90, 34)
bSair.BackgroundColor3, bSair.Text, bSair.Font, bSair.TextSize, bSair.TextColor3 = Color3.fromRGB(190, 55, 55), "Sair", Enum.Font.FredokaOne, 18, Color3.new(1, 1, 1)
Instance.new("UICorner").Parent = bSair
bSair.Parent = gui
bSair.Activated:Connect(function() remote:FireServer("sair") end)
local function piscar()
	flash.BackgroundTransparency = 0.45
	TweenService:Create(flash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
end
remote.OnClientEvent:Connect(piscar)

---------------------------------------------------------------- cartões e portão (cada jogador tem os seus)
local corPortao = portao.Color
local function cartoes()
	local tenho, n = {}, 0
	for k in string.gmatch(player:GetAttribute("PresidioCartoes") or "", "%d+") do
		tenho[tonumber(k)] = true
		n += 1
	end
	local fechado = n < (presidio:GetAttribute("NumCartoes") or 5)
	portao.CanCollide = fechado
	portao.Transparency = fechado and 0.25 or 0.85
	portao.Color = fechado and corPortao or Color3.fromRGB(60, 255, 120)
	local rodada = presidio:FindFirstChild("Rodada")
	local t = workspace:GetServerTimeNow()
	for _, c in rodada and rodada:GetChildren() or {} do
		if c.Name == "Alarme" then -- liga 2,1 s a cada 3,6 s e pisca antes de ligar (igual no PresidioManager)
			local k = (t + c:GetAttribute("Fase")) % 3.6
			c.Transparency = k < 2.1 and 0.1 or (k > 3.1 and math.floor(k * 12) % 2 == 0) and 0.6 or 0.95
		elseif c.Name == "Cartao" then
			local meu = tenho[c:GetAttribute("Num")] == true
			c.Transparency = meu and 1 or 0
			local l = c:FindFirstChildOfClass("PointLight")
			if l then l.Enabled = not meu end
			if not meu then c.CFrame = CFrame.new(c.Position) * CFrame.Angles(0, os.clock() * 2, 0) end
		end
	end
end

---------------------------------------------------------------- obby
local somem = presidio:WaitForChild("Somem")
local moveis = presidio:WaitForChild("Moveis")
local rotores = presidio:WaitForChild("Rotores")
local robos = presidio:WaitForChild("Robos")
local ativo, invul = false, 0
local feixes = {} -- feixes ligados neste quadro
local LIGADO, AVISO = 2, 0.5

local function voltar(root)
	if os.clock() < invul then return end
	invul = os.clock() + 1
	piscar()
	local pad = etapas:FindFirstChild(tostring(player:GetAttribute("PresidioEtapa") or 2))
	if not pad then return end
	local p = pad.Position + Vector3.new(0, 5, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	player.Character:PivotTo(CFrame.lookAt(p, p - Vector3.zAxis))
end

-- feixe horizontal (eixo X da peça) encosta no corpo?
local function encosta(f, pos)
	local l = f.CFrame:PointToObjectSpace(pos)
	local dx = math.max(0, math.abs(l.X) - f.Size.X / 2)
	if dx * dx + l.Z * l.Z > 1.7 then return false end -- ~1,3 de raio
	return l.Y > -1.6 and l.Y < 2.75 -- feixe entre a cabeça e os pés
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { moveis }

local function quadro()
	local t = workspace:GetServerTimeNow()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	cartoes()
	for _, p in somem:GetChildren() do
		local k = (t + p:GetAttribute("Fase")) % 3.2
		local on = k < 1.7
		p.CanCollide = on
		p.Transparency = not on and 0.9 or (k > 1.1 and math.floor(k * 12) % 2 == 0) and 0.55 or 0
	end
	local chao = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), params)
	for _, p in moveis:GetChildren() do
		local novo = p:GetAttribute("Base") + Vector3.new(math.sin(t * p:GetAttribute("Vel") + p:GetAttribute("Fase")) * p:GetAttribute("Amp"), 0, 0)
		local passo = novo - p.Position
		p.Position = novo
		if chao and chao.Instance == p and passo.Magnitude < 3 then root.CFrame += passo end -- carrega quem está em cima
	end
	table.clear(feixes)
	for _, f in rotores:GetChildren() do
		f.CFrame = CFrame.new(f.Position) * CFrame.Angles(0, (t * f:GetAttribute("Vel") + f:GetAttribute("Fase")) % (2 * math.pi), 0)
		table.insert(feixes, f)
	end
	for _, m in robos:GetChildren() do
		local fase = m:GetAttribute("Fase")
		m:PivotTo(m:GetAttribute("Base") * CFrame.new(math.sin(t * 1.1 + fase) * m:GetAttribute("Amp"), 0, 0))
		local feixe, olho = m:FindFirstChild("Feixe"), m:FindFirstChild("Olho")
		if not feixe or not olho then continue end
		local k = (t + fase) % 3
		local on = k < LIGADO
		feixe.Transparency = on and 0.1 or 1
		olho.Color = (on or (k > 3 - AVISO and math.floor(k * 14) % 2 == 0)) and Color3.fromRGB(255, 30, 30) or Color3.fromRGB(90, 25, 25)
		if on then table.insert(feixes, feixe) end
	end

	if hum.Health <= 0 or (player:GetAttribute("PresidioEtapa") or 1) < 2 then return end
	if root.Position.Y < centro.Position.Y - 18 then voltar(root) return end
	if os.clock() < invul then return end
	for _, f in feixes do
		if encosta(f, root.Position) then voltar(root) return end
	end
end

local conexao
local function porModo()
	local on = player:GetAttribute("Modo") == "Presidio"
	if on == ativo then return end
	ativo = on
	gui.Enabled = on
	if on then
		invul = os.clock() + 2
		conexao = RunService.PreSimulation:Connect(quadro)
	elseif conexao then
		conexao:Disconnect()
		conexao = nil
	end
end
player:GetAttributeChangedSignal("Modo"):Connect(porModo)
porModo()
