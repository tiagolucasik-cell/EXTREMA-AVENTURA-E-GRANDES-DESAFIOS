-- ELEVADOR DA MANSÃO: liga esgoto (0) e andares 1 a 8. Só funciona depois que o fusível é colocado no porão.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local E = require(script.Parent.MansaoEstado)
local el = workspace:WaitForChild("Mansao"):WaitForChild("Elevador")
local cabine, portas = el:WaitForChild("Cabine"), el:WaitForChild("Portas")
local piso = cabine:WaitForChild("PisoCabine")
local remoto = Instance.new("RemoteEvent")
remoto.Name = "Elevador"
remoto.Parent = ReplicatedStorage:WaitForChild("Remotes")

local VEL = 20
local CX, CZ = piso.Position.X, piso.Position.Z
local att = Instance.new("Attachment")
att.Parent = piso
local ap = Instance.new("AlignPosition")
ap.Mode, ap.Attachment0, ap.MaxForce, ap.MaxVelocity, ap.Responsiveness = Enum.PositionAlignmentMode.OneAttachment, att, 1e9, VEL, 60
ap.Position, ap.Parent = piso.Position, piso
local ao = Instance.new("AlignOrientation")
ao.Mode, ao.Attachment0, ao.RigidityEnabled, ao.CFrame, ao.Parent = Enum.OrientationAlignmentMode.OneAttachment, att, true, CFrame.new(), piso
for _, p in cabine:GetChildren() do if p:IsA("BasePart") then p.Anchored = false end end
piso:SetNetworkOwner(nil)

local paradas = {}
for n = 0, 8 do
	local p = portas:WaitForChild("Porta" .. n)
	paradas[n] = { porta = p, y = p:GetAttribute("Y"), cf = p.CFrame, size = p.Size, botao = portas:WaitForChild("Botao" .. n) }
end
local atual, movendo = 1, false
cabine:SetAttribute("Andar", 1)

local function porta(n, abrir)
	local s = paradas[n]
	s.porta.CanCollide = not abrir
	local alvo = abrir and { Size = Vector3.new(s.size.X, 0.4, s.size.Z), CFrame = s.cf * CFrame.new(0, s.size.Y / 2 - 0.2, 0) } or { Size = s.size, CFrame = s.cf }
	TweenService:Create(s.porta, TweenInfo.new(0.7), alvo):Play()
end
local function ir(n)
	if movendo or not paradas[n] then return false end
	if n == atual then
		porta(n, true)
		return true
	end
	movendo = true
	cabine:SetAttribute("Destino", n)
	porta(atual, false)
	task.spawn(function()
		task.wait(0.8)
		local alvo = Vector3.new(CX, paradas[n].y - 0.4, CZ)
		ap.Position = alvo
		local limite = os.clock() + math.abs(alvo.Y - piso.Position.Y) / VEL + 6
		while math.abs(piso.Position.Y - alvo.Y) > 0.12 and os.clock() < limite do
			cabine:SetAttribute("Andar", piso.Position.Y < -20 and 0 or math.clamp(math.floor((piso.Position.Y + 7) / 15) + 1, 1, 8))
			RunService.Heartbeat:Wait()
		end
		atual = n
		cabine:SetAttribute("Andar", n)
		cabine:SetAttribute("Destino", nil)
		if E.energia then porta(n, true) end
		movendo = false
	end)
	return true
end

local function dentro(root)
	local d = root.Position - piso.Position
	return math.abs(d.X) < 5.8 and math.abs(d.Z) < 5.9 and d.Y > -1 and d.Y < 11
end
local espera = {}
remoto.OnServerEvent:Connect(function(player, n)
	if type(n) ~= "number" or n ~= math.floor(n) or not paradas[n] or player:GetAttribute("Modo") ~= "Terror" or not E.energia then return end
	if os.clock() < (espera[player] or 0) then return end
	espera[player] = os.clock() + 0.5
	local _, root = Util.alive(player)
	if root and dentro(root) then ir(n) end
end)
for n, s in paradas do
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText, pp.ObjectText, pp.MaxActivationDistance, pp.RequiresLineOfSight, pp.HoldDuration = "Chamar", "Elevador", 9, false, 0.2
	pp.Parent = s.botao
	pp.Triggered:Connect(function(player)
		if player:GetAttribute("Modo") ~= "Terror" then return end
		if not E.energia then return Util.big(player, "⚡ Sem energia! Ache o FUSÍVEL e coloque no PORÃO", 2.5) end
		if ir(n) then
			if n ~= atual then Util.big(player, "🛗 O elevador está vindo...", 1.5) end
		else
			Util.big(player, "🛗 O elevador está ocupado. Espere um pouco!", 1.5)
		end
	end)
end

task.spawn(function()
	local tinha = false
	while true do
		task.wait(0.2)
		for _, p in Players:GetPlayers() do
			local _, r = Util.alive(p)
			local d = r ~= nil and p:GetAttribute("Modo") == "Terror" and dentro(r)
			if (p:GetAttribute("NoElevador") == true) ~= d then p:SetAttribute("NoElevador", d or nil) end
		end
		if E.energia ~= tinha then
			tinha = E.energia
			for _, s in paradas do s.botao.Color = tinha and Color3.fromRGB(60, 255, 110) or Color3.fromRGB(255, 60, 50) end
			cabine.LuzCabine.PointLight.Enabled = tinha
			if tinha then
				if not movendo then porta(atual, true) end
			else
				while movendo do task.wait() end
				porta(atual, false)
				ir(1)
			end
		end
	end
end)
cabine.LuzCabine.PointLight.Enabled = false
Players.PlayerRemoving:Connect(function(p) espera[p] = nil end)
