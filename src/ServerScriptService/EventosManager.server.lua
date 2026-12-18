-- EVENTOS PARA TODOS: a cada poucos minutos o servidor inteiro ganha um evento.
-- Atributos no workspace: Evento (nome), EventoFim (horário do servidor), MultMoedas, SorteMutacao, LuaDeSangue.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)

local INTERVALO = 240 -- segundos entre eventos
local PRIMEIRO = 60
local rng = Random.new()

local pasta = Instance.new("Folder")
pasta.Name = "EventoObjetos"
pasta.Parent = workspace

local function avisar(texto, dur)
	for _, p in Players:GetPlayers() do Util.big(p, texto, dur or 4) end
end

---------------------------------------------------------------- eventos
local EVENTOS = {}

EVENTOS.Dobro = {
	nome = "💰 MOEDAS EM DOBRO",
	desc = "Tudo que você ganhar vale 2x!",
	dur = 120,
	start = function() workspace:SetAttribute("MultMoedas", 2) end,
	stop = function() workspace:SetAttribute("MultMoedas", nil) end,
}

EVENTOS.HoraDourada = {
	nome = "⭐ HORA DOURADA",
	desc = "Lanchinhos Dourados, Diamante e Arco-íris aparecem 5x mais na esteira!",
	dur = 120,
	start = function() workspace:SetAttribute("SorteMutacao", 5) end,
	stop = function() workspace:SetAttribute("SorteMutacao", nil) end,
}

EVENTOS.LuaDeSangue = {
	nome = "🌕 LUA DE SANGUE",
	desc = "Na Arena, cada zumbi dá 3x moedas!",
	dur = 120,
	start = function() workspace:SetAttribute("LuaDeSangue", true) end,
	stop = function() workspace:SetAttribute("LuaDeSangue", nil) end,
}

-- chuva de doces no lobby e na vila
local CORES = {
	Color3.fromRGB(255, 90, 160), Color3.fromRGB(90, 200, 255), Color3.fromRGB(255, 220, 60),
	Color3.fromRGB(120, 255, 120), Color3.fromRGB(200, 120, 255), Color3.fromRGB(255, 140, 60),
}
local AREAS = {
	{ centro = Vector3.new(0, 60, 0), raio = 50 }, -- lobby
	{ centro = Vector3.new(0, 60, -360), raio = 110, faixa = 14 }, -- esteira da vila
}
local chuvaAtiva = false
local function doce()
	local area = AREAS[rng:NextInteger(1, #AREAS)]
	local pos = area.centro + Vector3.new(rng:NextNumber(-area.raio, area.raio), 0, rng:NextNumber(-(area.faixa or area.raio), area.faixa or area.raio))
	local dourado = rng:NextNumber() < 0.06
	local d = Instance.new("Part")
	d.Name = "Doce"
	d.Shape = Enum.PartType.Ball
	d.Size = Vector3.one * (dourado and 2.6 or 1.6)
	d.Color = dourado and Color3.fromRGB(255, 200, 40) or CORES[rng:NextInteger(1, #CORES)]
	d.Material = Enum.Material.Neon
	d.Position = pos
	d.CanCollide = true
	d:SetAttribute("Valor", dourado and 120 or rng:NextInteger(5, 20))
	for _, s in { -1, 1 } do -- embrulho de bala
		local w = Instance.new("Part")
		w.Size = Vector3.new(0.9, 0.9, 0.2) * d.Size.X / 1.6
		w.Color = Color3.new(1, 1, 1)
		w.Material = Enum.Material.SmoothPlastic
		w.CanCollide = false
		w.Massless = true
		w.CFrame = d.CFrame * CFrame.new(s * d.Size.X * 0.6, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
		w.Parent = d
		local wc = Instance.new("WeldConstraint")
		wc.Part0 = d
		wc.Part1 = w
		wc.Parent = w
	end
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Rate = dourado and 12 or 3
	pe.Lifetime = NumberRange.new(0.5)
	pe.Speed = NumberRange.new(1)
	pe.Size = NumberSequence.new(0.4, 0)
	pe.LightEmission = 1
	pe.Color = ColorSequence.new(d.Color)
	pe.Parent = d
	local pego = false
	d.Touched:Connect(function(hit)
		if pego then return end
		local player = Util.fromHit(hit)
		if not player then return end
		pego = true
		local v = d:GetAttribute("Valor")
		PlayerData.addCoins(player, v)
		if v >= 100 then Util.big(player, "🍬 DOCE DOURADO! +" .. v .. " 🪙", 1.5) end
		d:Destroy()
	end)
	d.Parent = pasta
	Debris:AddItem(d, 25)
end

EVENTOS.Chuva = {
	nome = "🍬 CHUVA DE DOCES",
	desc = "Está chovendo bala no Lobby e na Vila! Corra para pegar!",
	dur = 90,
	start = function()
		chuvaAtiva = true
		task.spawn(function()
			while chuvaAtiva do
				for _ = 1, 3 do doce() end
				task.wait(0.5)
			end
		end)
	end,
	stop = function() chuvaAtiva = false end,
}

-- presente gigante cai do céu no lobby; todo mundo que tocar ganha
EVENTOS.Presente = {
	nome = "🎁 PRESENTE GIGANTE",
	desc = "Um presente caiu no Lobby! Todo mundo que tocar nele ganha 200 moedas!",
	dur = 75,
	start = function()
		local pos = Vector3.new(rng:NextNumber(-30, 30), 120, rng:NextNumber(-10, 30))
		local box = Instance.new("Part")
		box.Name = "PresenteGigante"
		box.Size = Vector3.new(10, 10, 10)
		box.Color = Color3.fromRGB(230, 40, 60)
		box.Material = Enum.Material.SmoothPlastic
		box.Anchored = true
		box.CFrame = CFrame.new(pos)
		box.Parent = pasta
		local function fita(size)
			local f = Instance.new("Part")
			f.Size = size
			f.Color = Color3.fromRGB(255, 220, 60)
			f.Material = Enum.Material.Neon
			f.CanCollide = false
			f.Anchored = true
			f.CFrame = box.CFrame
			f.Parent = box
			return f
		end
		local f1, f2 = fita(Vector3.new(10.2, 10.2, 2)), fita(Vector3.new(2, 10.2, 10.2))
		local laco = fita(Vector3.new(4, 2, 4))
		local light = Instance.new("PointLight")
		light.Range = 30
		light.Brightness = 3
		light.Color = Color3.fromRGB(255, 220, 120)
		light.Parent = box
		local ground = 1 + 5
		-- cai do céu
		task.spawn(function()
			local y = pos.Y
			while y > ground and box.Parent do
				y = math.max(ground, y - RunService.Heartbeat:Wait() * 45)
				local cf = CFrame.new(pos.X, y, pos.Z) * CFrame.Angles(0, y * 0.05, 0)
				box.CFrame = cf
				f1.CFrame = cf
				f2.CFrame = cf
				laco.CFrame = cf * CFrame.new(0, 6, 0)
			end
			if not box.Parent then return end
			local pe = Instance.new("ParticleEmitter")
			pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			pe.Rate = 30
			pe.Lifetime = NumberRange.new(1, 2)
			pe.Speed = NumberRange.new(8, 14)
			pe.SpreadAngle = Vector2.new(60, 60)
			pe.Size = NumberSequence.new(1, 0)
			pe.LightEmission = 1
			pe.Color = ColorSequence.new(Color3.fromRGB(255, 80, 120), Color3.fromRGB(255, 230, 80))
			pe.Parent = laco
		end)
		local ganhou = {}
		box.Touched:Connect(function(hit)
			local player = Util.fromHit(hit)
			if not player or ganhou[player] then return end
			ganhou[player] = true
			PlayerData.addCoins(player, 200)
			Util.big(player, "🎁 Você abriu o presente! +200 🪙", 2)
		end)
	end,
	stop = function()
		local b = pasta:FindFirstChild("PresenteGigante")
		if b then b:Destroy() end
	end,
}

local ORDEM = { "Chuva", "Dobro", "HoraDourada", "Presente", "LuaDeSangue" }

---------------------------------------------------------------- controle
local atual = nil
local function terminar()
	if not atual then return end
	local ev = atual
	atual = nil
	pcall(ev.stop)
	workspace:SetAttribute("Evento", nil)
	workspace:SetAttribute("EventoId", nil)
	workspace:SetAttribute("EventoFim", nil)
	avisar("⏰ Fim do evento " .. ev.nome, 3)
end

local function comecar(id)
	terminar()
	local ev = EVENTOS[id]
	if not ev then return end
	atual = ev
	workspace:SetAttribute("Evento", ev.nome)
	workspace:SetAttribute("EventoId", id)
	workspace:SetAttribute("EventoDesc", ev.desc)
	workspace:SetAttribute("EventoFim", workspace:GetServerTimeNow() + ev.dur)
	ev.start()
	avisar("🎉 EVENTO: " .. ev.nome .. "!\n" .. ev.desc, 5)
	local meu = ev
	task.delay(ev.dur, function()
		if atual == meu then terminar() end
	end)
end

-- Studio: workspace:SetAttribute("DevEvento", "Chuva") começa um evento na hora
workspace:GetAttributeChangedSignal("DevEvento"):Connect(function()
	local id = workspace:GetAttribute("DevEvento")
	if id and RunService:IsStudio() then
		workspace:SetAttribute("DevEvento", nil)
		comecar(id)
	end
end)

task.spawn(function()
	task.wait(PRIMEIRO)
	local i = rng:NextInteger(1, #ORDEM)
	while true do
		if #Players:GetPlayers() > 0 and not atual then
			comecar(ORDEM[i])
			i = i % #ORDEM + 1
		end
		task.wait(INTERVALO)
	end
end)
