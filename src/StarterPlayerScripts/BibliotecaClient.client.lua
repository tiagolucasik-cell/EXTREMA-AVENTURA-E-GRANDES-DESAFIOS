-- Desenha e anima os dois bonecos da Biblioteca Maldita e balança as lâminas das armadilhas da mansão.
-- O servidor só manda a posição; aqui ela é suavizada a cada quadro.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Asa = require(ReplicatedStorage:WaitForChild("BonecosAsa"))
local bib = workspace:WaitForChild("Mansao"):WaitForChild("Biblioteca")
local pasta = Instance.new("Folder")
pasta.Name = "Visual" -- o Radar destaca o que estiver aqui
pasta.Parent = bib
local ESCALA = 1.15
local A, C = CFrame.Angles, CFrame.new
local vivos = {} -- [Nucleo] = { m, lista, cf }

local function novo(n)
	if not n:IsA("BasePart") or n.Name ~= "Nucleo" or vivos[n] then return end
	local m, lista = Asa.montar(n:GetAttribute("Tipo") or "Boneco", ESCALA)
	local partes = {}
	for i, q in lista do partes[i] = q[1] end
	m.Parent = pasta
	vivos[n] = { m = m, lista = lista, partes = partes, cfs = table.create(#lista), cf = n.CFrame, passo = 0 }
end
local function tirar(n)
	if vivos[n] then vivos[n].m:Destroy() vivos[n] = nil end
end
task.spawn(function()
	local bonecos = bib:WaitForChild("Bonecos")
	bonecos.ChildAdded:Connect(novo)
	bonecos.ChildRemoved:Connect(tirar)
	for _, n in bonecos:GetChildren() do novo(n) end
end)

local function animar(n, v, dt)
	local t, e = os.clock(), n:GetAttribute("Estado")
	local alvo = n.CFrame
	if (alvo.Position - v.cf.Position).Magnitude > 25 then v.cf = alvo end
	local antes = v.cf.Position
	v.cf = v.cf:Lerp(alvo, 1 - math.exp(-14 * dt))
	v.passo += (v.cf.Position - antes).Magnitude * 1.1
	local voando = e == "voa" or e == "mira" or e == "mergulho"
	local bate = voando and math.sin(t * (e == "mira" and 16 or 9)) * 0.75 or math.sin(t * 3) * 0.18 - 0.75 -- no chão ficam meio fechadas
	local perna = voando and 0.35 or math.sin(v.passo) * 0.7
	local corpo = v.cf * C(0, voando and math.sin(t * 3) * 0.4 or math.abs(math.sin(v.passo)) * 0.25, 0)
	if e == "mergulho" then corpo *= C(0, 3, 0) * A(-1.2, 0, 0) * C(0, -3, 0) elseif e == "voa" then corpo *= A(-0.25, 0, 0) elseif e == "presa" then corpo *= A(-0.5, 0, 0) end
	local faca = (e == "ataca" or e == "mira") and 0.5 + math.sin(t * 14) * 0.7 or e == "caca" and 0.5 + math.sin(t * 4) * 0.2 or e == "presa" and -1.1 or 0.1
	local giro = {
		AsaE = A(0, -bate, 0), AsaD = A(0, bate, 0), BracoD = A(faca, 0, 0), BracoE = A(voando and -0.3 or math.sin(t * 5) * 0.25, 0, 0),
		PernaE = A(perna, 0, 0), PernaD = A(voando and perna or -perna, 0, 0),
		Cabeca = e == "ri" and A(math.sin(t * 18) * 0.14 - 0.25, 0, math.sin(t * 9) * 0.2) or e == "tonto" and A(0, 0, math.sin(t * 4) * 0.5) or A(0, 0, math.sin(t * 1.7) * 0.16),
	}
	local mat = { [""] = corpo }
	for g, r in giro do local o = Asa.JUNTA[g] * ESCALA mat[g] = corpo * C(o) * r * C(-o) end
	for i, q in v.lista do v.cfs[i] = mat[q[3]] * q[2] end
	workspace:BulkMoveTo(v.partes, v.cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

RunService.PreRender:Connect(function(dt)
	for n, v in vivos do if n.Parent then animar(n, v, dt) else tirar(n) end end
	local olho, agora = workspace.CurrentCamera.CFrame.Position, workspace:GetServerTimeNow()
	for _, m in CollectionService:GetTagged("Pendulo") do
		local pivo = m:GetAttribute("Pivo")
		if pivo and (pivo.Position - olho).Magnitude < 110 then
			local cf = pivo * A(0, 0, m:GetAttribute("Angulo") * math.sin(agora * m:GetAttribute("Vel") + m:GetAttribute("Fase")))
			for _, p in m:GetChildren() do
				local off = p:GetAttribute("Off")
				if off then p.CFrame = cf * off end
			end
		end
	end
end)
