-- NPCs do lobby: criados a partir do NPCConfig, com animação, chapéu e conversa
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NPCConfig = require(ReplicatedStorage:WaitForChild("NPCConfig"))

local markers = workspace:WaitForChild("Lobby"):WaitForChild("NPCs")
local folder = Instance.new("Folder")
folder.Name = "Personagens"
folder.Parent = workspace

local ANIM_IDLE = "rbxassetid://507766388"
local ANIM_WAVE = "rbxassetid://507770239"
local ANIM_POINT = "rbxassetid://507770453"

local function weldTo(target: BasePart, p: BasePart, offset: CFrame)
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.Massless = true
	p.CFrame = target.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = target
	w.Part1 = p
	w.Parent = p
	p.Parent = target.Parent
	return p
end

local function hatPart(size, color, material, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function addHat(rig: Model, cfg)
	local head = rig:FindFirstChild("Head")
	if not head then return end
	local top = head.Size.Y / 2
	local kind = cfg.chapeu
	if kind == "bone" then
		weldTo(head, hatPart(Vector3.new(1.3, 0.45, 1.3), cfg.cor), CFrame.new(0, top + 0.1, 0))
		weldTo(head, hatPart(Vector3.new(1.2, 0.12, 0.8), cfg.cor), CFrame.new(0, top - 0.05, -0.85))
	elseif kind == "bandana" then
		weldTo(head, hatPart(Vector3.new(1.25, 0.35, 1.25), Color3.fromRGB(200, 40, 40), Enum.Material.Fabric), CFrame.new(0, top - 0.05, 0))
		-- barba
		weldTo(head, hatPart(Vector3.new(1.0, 0.5, 0.3), Color3.fromRGB(90, 55, 30), Enum.Material.Fabric), CFrame.new(0, -0.45, -0.5))
	elseif kind == "coroa" then
		local gold = Color3.fromRGB(255, 210, 60)
		weldTo(head, hatPart(Vector3.new(1.3, 0.35, 1.3), gold, Enum.Material.Metal), CFrame.new(0, top + 0.1, 0)).Reflectance = 0.3
		for i = 0, 3 do
			local a = i * math.pi / 2
			weldTo(head, hatPart(Vector3.new(0.25, 0.4, 0.25), gold, Enum.Material.Neon), CFrame.new(math.cos(a) * 0.5, top + 0.45, math.sin(a) * 0.5))
		end
		weldTo(head, hatPart(Vector3.new(0.3, 0.3, 0.3), Color3.fromRGB(255, 60, 160), Enum.Material.Glass, Enum.PartType.Ball), CFrame.new(0, top + 0.15, -0.66))
	elseif kind == "capacete" then
		weldTo(head, hatPart(Vector3.new(1.45, 0.75, 1.45), Color3.fromRGB(70, 90, 55), Enum.Material.Metal, Enum.PartType.Ball), CFrame.new(0, top + 0.05, 0))
	end
	-- avental para o ferreiro
	if cfg.chapeu == "bandana" then
		local torso = rig:FindFirstChild("UpperTorso")
		if torso then
			weldTo(torso, hatPart(Vector3.new(1.8, 2.2, 0.1), Color3.fromRGB(70, 45, 30), Enum.Material.Leather), CFrame.new(0, -0.6, -0.55))
		end
	end
end

local function play(animator: Animator, id: string, looped: boolean, priority)
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local ok, track = pcall(animator.LoadAnimation, animator, anim)
	if not ok then return nil end
	track.Looped = looped
	track.Priority = priority or Enum.AnimationPriority.Idle
	track:Play()
	return track
end

local npcs = {}

local function createNPC(id: string, cfg, marker: BasePart)
	local desc = Instance.new("HumanoidDescription")
	desc.HeadColor = cfg.pele
	desc.LeftArmColor = cfg.pele
	desc.RightArmColor = cfg.pele
	desc.TorsoColor = cfg.roupa
	desc.LeftLegColor = cfg.calca
	desc.RightLegColor = cfg.calca

	local ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R15)
	if not ok then
		warn("[NPC] Não consegui criar", id, rig)
		return
	end
	rig.Name = cfg.nome
	local hum = rig:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath = false
	local root = rig:WaitForChild("HumanoidRootPart")
	root.Anchored = true

	local height = hum.HipHeight + root.Size.Y / 2
	local base = CFrame.new(marker.Position + Vector3.new(0, height - 0.3, 0)) * marker.CFrame.Rotation
	rig:PivotTo(base)
	rig.Parent = folder
	addHat(rig, cfg)

	-- nome e título
	local head = rig:FindFirstChild("Head")
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nome"
	bb.Size = UDim2.fromOffset(200, 54)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.MaxDistance = 60
	local n = Instance.new("TextLabel")
	n.Size = UDim2.new(1, 0, 0.55, 0)
	n.BackgroundTransparency = 1
	n.Text = cfg.nome
	n.TextColor3 = Color3.new(1, 1, 1)
	n.TextStrokeTransparency = 0.2
	n.Font = Enum.Font.FredokaOne
	n.TextScaled = true
	n.Parent = bb
	local t = Instance.new("TextLabel")
	t.Position = UDim2.fromScale(0, 0.55)
	t.Size = UDim2.new(1, 0, 0.45, 0)
	t.BackgroundTransparency = 1
	t.Text = cfg.titulo
	t.TextColor3 = cfg.cor
	t.TextStrokeTransparency = 0.2
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Parent = bb
	bb.Parent = head

	-- conversar
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Conversar"
	prompt.ActionText = "Conversar"
	prompt.ObjectText = cfg.nome
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt:SetAttribute("NPC", id)
	prompt.Parent = root

	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	play(animator, ANIM_IDLE, true, Enum.AnimationPriority.Idle)

	npcs[id] = { rig = rig, root = root, base = base, animator = animator, near = {}, lastWave = 0 }

	prompt.Triggered:Connect(function()
		local npc = npcs[id]
		play(npc.animator, ANIM_POINT, false, Enum.AnimationPriority.Action)
	end)
end

for id, cfg in NPCConfig.Lista do
	local marker = markers:FindFirstChild(id)
	if marker then task.spawn(createNPC, id, cfg, marker) end
end

-- olhar para o jogador mais próximo e acenar quando alguém chega
while true do
	for _, npc in npcs do
		local pos = npc.base.Position
		local closest, dist = nil, 22
		for _, p in Players:GetPlayers() do
			local char = p.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local d = (hrp.Position - pos).Magnitude
				if d < dist then closest, dist = hrp, d end
				-- aceno quando o jogador entra no raio
				local wasNear = npc.near[p]
				npc.near[p] = d < 18
				if d < 18 and not wasNear and os.clock() - npc.lastWave > 4 then
					npc.lastWave = os.clock()
					play(npc.animator, ANIM_WAVE, false, Enum.AnimationPriority.Action)
				end
			end
		end
		local target
		if closest then
			local look = Vector3.new(closest.Position.X, pos.Y, closest.Position.Z)
			target = CFrame.lookAt(pos, look)
			-- limita o giro para não dar as costas ao balcão
			local fwd = npc.base.LookVector
			if fwd:Dot(target.LookVector) < 0.2 then target = npc.base end
		else
			target = npc.base
		end
		npc.root.CFrame = npc.root.CFrame:Lerp(target, 0.25)
	end
	for _, npc in npcs do
		for p in npc.near do
			if not p.Parent then npc.near[p] = nil end
		end
	end
	task.wait(0.1)
end
