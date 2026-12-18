-- MORADORES ALEATÓRIOS: personagens sorteados (nome, cores, chapéu, tamanho)
-- que passeiam pela vila e pelo bairro e falam coisas aleatórias.
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local QUANTIDADE = 12
local rng = Random.new()

local NOMES = { "Tia Cleide", "Seu Jorge", "Dona Flôr", "Kauan", "Vitória", "Juninho", "Dona Bete", "Pedrão",
	"Lari", "Tonhão", "Marquinhos", "Dona Zuza", "Biel", "Manu", "Seu Adão", "Clarinha", "Rafa", "Duda",
	"Professor Ivo", "Carteiro Zé", "Vovó Lia", "Thiaguinho", "Nina", "Sr. Bigodes" }
local FALAS = { "Que dia bonito!", "Alguém viu minha capivara?", "O SEU 67 tá solto de novo...",
	"Comprei um Pastel Pirata hoje!", "Corri na pista em 40 segundos!", "Cuidado com os zumbis!",
	"Tranca sua casa, viu?", "Me roubaram um Brigadeiro Bombado 😭", "Bora pra arena?", "SEIS... SETE! 😂",
	"Já viu o Kart Foguete?", "Olá, vizinho!", "Hmm, cheiro de coxinha...", "Alguém quer apostar corrida?",
	"A Madame Brilho é muito chique!", "O Zé Ferreiro faz as melhores espadas." }
local PELES = { Color3.fromRGB(255, 220, 185), Color3.fromRGB(234, 184, 146), Color3.fromRGB(204, 142, 105),
	Color3.fromRGB(160, 110, 80), Color3.fromRGB(124, 92, 70), Color3.fromRGB(90, 62, 45) }
local CHAPEUS = { "nenhum", "bone", "cartola", "coque", "capacete", "tiara", "nenhum" }

-- lugares por onde eles passeiam
local AREAS = {
	{ centro = Vector3.new(0, 1, 0), raio = 40 },
	{ centro = Vector3.new(0, 1, -160), raio = 6 },
	{ centro = Vector3.new(0, 1, -300), raio = 30 },
	{ centro = Vector3.new(0, 1, -360), raio = 110, z = 3 }, -- calçadas do bairro
	{ centro = Vector3.new(-120, 1, 0), raio = 6 },
	{ centro = Vector3.new(120, 1, 0), raio = 6 },
}

local ANIM_IDLE = "rbxassetid://507766388"
local ANIM_WALK = "rbxassetid://507777826"

local folder = Instance.new("Folder")
folder.Name = "Moradores"
folder.Parent = workspace

local function randomColor()
	return Color3.fromHSV(rng:NextNumber(), rng:NextNumber(0.4, 0.85), rng:NextNumber(0.5, 0.95))
end

local function randomPoint()
	local a = AREAS[rng:NextInteger(1, #AREAS)]
	if a.z then
		-- anda nas calçadas, dos dois lados da esteira
		local side = rng:NextInteger(0, 1) == 0 and -12 or 12
		return a.centro + Vector3.new(rng:NextNumber(-a.raio, a.raio), 0, side)
	end
	return a.centro + Vector3.new(rng:NextNumber(-a.raio, a.raio), 0, rng:NextNumber(-a.raio, a.raio))
end

local function weldHat(head, size, offset, color, material, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false
	p.CanQuery = false
	p.Massless = true
	p.CFrame = head.CFrame * offset
	local w = Instance.new("WeldConstraint")
	w.Part0 = head
	w.Part1 = p
	w.Parent = p
	p.Parent = head.Parent
end

local function addHat(rig, kind)
	local head = rig:FindFirstChild("Head")
	if not head then return end
	local top = head.Size.Y / 2
	local c = randomColor()
	if kind == "bone" then
		weldHat(head, Vector3.new(1.3, 0.45, 1.3), CFrame.new(0, top + 0.1, 0), c)
		weldHat(head, Vector3.new(1.2, 0.12, 0.8), CFrame.new(0, top - 0.05, -0.85), c)
	elseif kind == "cartola" then
		weldHat(head, Vector3.new(1.7, 0.1, 1.7), CFrame.new(0, top, 0), Color3.fromRGB(25, 25, 25))
		weldHat(head, Vector3.new(1.1, 1.2, 1.1), CFrame.new(0, top + 0.6, 0), Color3.fromRGB(25, 25, 25))
		weldHat(head, Vector3.new(1.12, 0.2, 1.12), CFrame.new(0, top + 0.2, 0), c)
	elseif kind == "coque" then
		weldHat(head, Vector3.one * 0.8, CFrame.new(0, top + 0.2, 0.3), Color3.fromRGB(rng:NextInteger(40, 120), rng:NextInteger(25, 70), 20), Enum.Material.Fabric, Enum.PartType.Ball)
	elseif kind == "capacete" then
		weldHat(head, Vector3.new(1.4, 0.7, 1.4), CFrame.new(0, top + 0.05, 0), Color3.fromRGB(255, 200, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	elseif kind == "tiara" then
		weldHat(head, Vector3.new(1.25, 0.15, 0.3), CFrame.new(0, top - 0.05, -0.1), c, Enum.Material.Neon)
	end
end

local function play(animator, id, looped)
	local a = Instance.new("Animation")
	a.AnimationId = id
	local ok, track = pcall(animator.LoadAnimation, animator, a)
	if not ok then return nil end
	track.Looped = looped
	return track
end

local function spawnMorador()
	local desc = Instance.new("HumanoidDescription")
	local skin = PELES[rng:NextInteger(1, #PELES)]
	desc.HeadColor = skin
	desc.LeftArmColor = skin
	desc.RightArmColor = skin
	desc.TorsoColor = randomColor()
	local legs = randomColor()
	desc.LeftLegColor = legs
	desc.RightLegColor = legs
	-- altura e largura aleatórias (crianças, adultos, altos, baixinhos)
	desc.HeightScale = rng:NextNumber(0.8, 1.1)
	desc.WidthScale = rng:NextNumber(0.85, 1.05)
	desc.HeadScale = rng:NextNumber(0.95, 1.1)

	local ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R15)
	if not ok then
		warn("[Moradores] falha ao criar:", rig)
		return
	end
	-- nome sem repetir (tira da lista)
	local name = table.remove(NOMES, rng:NextInteger(1, #NOMES)) or "Morador"
	rig.Name = name
	local hum = rig:FindFirstChildOfClass("Humanoid")
	hum.DisplayName = name
	hum.NameDisplayDistance = 40
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.WalkSpeed = rng:NextNumber(6, 11)
	hum.MaxHealth = math.huge
	hum.Health = math.huge

	local start = randomPoint()
	rig:PivotTo(CFrame.new(start + Vector3.new(0, 4, 0)))
	rig.Parent = folder
	addHat(rig, CHAPEUS[rng:NextInteger(1, #CHAPEUS)])
	local root = rig:FindFirstChild("HumanoidRootPart")
	if root then root:SetNetworkOwner(nil) end

	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local idle = play(animator, ANIM_IDLE, true)
	local walk = play(animator, ANIM_WALK, true)
	if idle then idle:Play() end

	-- passeia: anda até um ponto, para um pouco, às vezes fala
	task.spawn(function()
		while rig.Parent do
			local target = randomPoint()
			if walk then walk:Play(0.2) end
			hum:MoveTo(target)
			local reached = false
			local conn = hum.MoveToFinished:Connect(function() reached = true end)
			local t = 0
			while not reached and t < 25 and rig.Parent do
				task.wait(0.5)
				t += 0.5
			end
			conn:Disconnect()
			if walk then walk:Stop(0.3) end
			if not reached and root then
				-- ficou preso: teleporta para outro ponto
				rig:PivotTo(CFrame.new(randomPoint() + Vector3.new(0, 4, 0)))
			end
			if rng:NextNumber() < 0.4 then
				local head = rig:FindFirstChild("Head")
				if head then rig:SetAttribute("Fala", FALAS[rng:NextInteger(1, #FALAS)]) end
			end
			task.wait(rng:NextNumber(2, 7))
		end
	end)
end

for _ = 1, QUANTIDADE do
	spawnMorador()
	task.wait(0.2)
end
