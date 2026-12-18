-- EVENTOS PARA TODOS: a cada poucos minutos o servidor inteiro ganha um evento.
-- Atributos no workspace: Evento (nome), EventoFim (horário do servidor), MultMoedas, SorteMutacao, LuaDeSangue.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Personagens = require(script.Parent.PersonagensTerror)
local susto = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Susto")

local INTERVALO = 240 -- segundos entre eventos
local PRIMEIRO = 60
local rng = Random.new()

local pasta = Instance.new("Folder")
pasta.Name = "EventoObjetos"
pasta.Parent = workspace

local function avisar(texto, dur)
	for _, p in Players:GetPlayers() do -- quem está jogando só vê a faixa, sem texto no meio da tela
		if p:GetAttribute("Modo") == "Lobby" then Util.big(p, texto, dur or 4) end
	end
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
		if v >= 100 then Util.big(player, "🍬 DOCE DOURADO! +" .. v .. " 💰", 1.5) end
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
			Util.big(player, "🎁 Você abriu o presente! +200 💰", 2)
		end)
	end,
	stop = function()
		local b = pasta:FindFirstChild("PresenteGigante")
		if b then b:Destroy() end
	end,
}

---------------------------------------------------------------- eventos de TERROR (no lobby)
local LIMITE = 52 -- metade da praça do lobby
local function noLobby()
	local lista = {}
	for _, p in Players:GetPlayers() do
		local _, root = Util.alive(p)
		if root and p:GetAttribute("Modo") == "Lobby" and math.abs(root.Position.X) < LIMITE + 6 and math.abs(root.Position.Z) < LIMITE + 6 then
			lista[p] = root
		end
	end
	return lista
end
local function pontoLobby(y)
	return Vector3.new(rng:NextNumber(-LIMITE, LIMITE), y, rng:NextNumber(-LIMITE + 14, LIMITE))
end
local function premioTerror(player, valor)
	valor = math.floor(valor * PlayerData.bonusTerror(player))
	PlayerData.addCoins(player, valor)
	return valor
end
local function criatura(id, escala, pos)
	local m = Personagens.build(id, escala)
	m.PrimaryPart.Anchored = true
	m:PivotTo(CFrame.new(pos))
	m.Parent = pasta
	return m
end
-- cada evento de terror tem uma "rodada": quando ela muda, o laço antigo para sozinho
local rodadaTerror = 0
local function noiteTerror(on)
	rodadaTerror += 1
	workspace:SetAttribute("NoiteTerror", on or nil)
	return rodadaTerror
end

EVENTOS.CacaFantasmas = {
	nome = "👻 CAÇA AOS FANTASMAS",
	desc = "Fantasminhas invadiram o Lobby! Encoste neles: 30 moedas cada!",
	dur = 90, terror = true,
	start = function()
		local rodada = noiteTerror(true)
		local lista = {}
		for i = 1, 10 do
			lista[i] = { m = criatura("Fantasminha", 1.3, pontoLobby(4)), alvo = pontoLobby(4), vel = rng:NextNumber(9, 15) }
		end
		task.spawn(function()
			while rodada == rodadaTerror do
				local dt = task.wait(0.05)
				local alvos = noLobby()
				for _, g in lista do
					local pos = g.m:GetPivot().Position
					local d = (g.alvo - pos) * Vector3.new(1, 0, 1)
					if d.Magnitude < 2 then
						g.alvo = pontoLobby(4)
					else
						local np = pos + d.Unit * math.min(g.vel * dt, d.Magnitude)
						np = Vector3.new(np.X, 4 + math.sin(os.clock() * 3 + g.vel) * 0.8, np.Z)
						g.m:PivotTo(CFrame.lookAt(np, np + d.Unit))
					end
					for p, root in alvos do
						if (root.Position - pos).Magnitude < 5 then
							Util.big(p, "👻 Pegou um fantasma! +" .. premioTerror(p, 30) .. " 💰", 1)
							g.m:PivotTo(CFrame.new(pontoLobby(4))) -- foge para outro canto
							g.alvo = pontoLobby(4)
							break
						end
					end
				end
			end
			for _, g in lista do g.m:Destroy() end
		end)
	end,
	stop = function() noiteTerror(false) end,
}

EVENTOS.Aboboras = {
	nome = "🎃 ABÓBORAS MALDITAS",
	desc = "Pegue as abóboras do Lobby! Cuidado: algumas são uma armadilha...",
	dur = 90, terror = true,
	start = function()
		local rodada = noiteTerror(true)
		local lista = {}
		task.spawn(function()
			local prox = 0
			while rodada == rodadaTerror do
				task.wait(0.1)
				if os.clock() > prox and #lista < 14 then
					prox = os.clock() + 0.7
					table.insert(lista, { m = criatura("Abobora", 1.2, pontoLobby(2.6)), fim = os.clock() + 18 })
				end
				local alvos = noLobby()
				for i = #lista, 1, -1 do
					local a = lista[i]
					local pos = a.m:GetPivot().Position
					local pego = os.clock() > a.fim
					for p, root in alvos do
						if not pego and (root.Position - pos).Magnitude < 5 then
							pego = true
							if rng:NextNumber() < 0.2 then
								susto:FireClient(p, "Abobora", true)
								Util.big(p, "🎃 BUUU! Era uma armadilha!", 2)
							else
								Util.big(p, "🎃 +" .. premioTerror(p, rng:NextInteger(25, 70)) .. " 💰", 1)
							end
						end
					end
					if pego then
						a.m:Destroy()
						table.remove(lista, i)
					end
				end
			end
			for _, a in lista do a.m:Destroy() end
		end)
	end,
	stop = function() noiteTerror(false) end,
}

-- o 67 escapou: fuja dele no lobby até o fim para ganhar o prêmio
local TEMPO_FUGA = 25 -- segundos mínimos no lobby para valer o prêmio
local fuga = nil
EVENTOS.Fuga67 = {
	nome = "🩸 O 67 ESCAPOU",
	desc = "A Sombra do 67 está no Lobby! Sobreviva sem ser pego: 250 moedas!",
	dur = 75, terror = true,
	start = function()
		local rodada = noiteTerror(true)
		local f = { tempo = {}, pego = {} }
		fuga = f
		task.spawn(function()
			local m = criatura("Sombra67", 3, Vector3.new(0, 7, -14))
			local luz = Instance.new("PointLight")
			luz.Color = Color3.fromRGB(255, 0, 20)
			luz.Range = 28
			luz.Brightness = 3
			luz.Parent = m.PrimaryPart
			local comeca = os.clock() + 4
			while rodada == rodadaTerror do
				local dt = task.wait(0.05)
				if os.clock() < comeca then continue end
				local pos = m:GetPivot().Position
				local alvo, melhor = nil, math.huge
				for p, root in noLobby() do
					f.tempo[p] = (f.tempo[p] or 0) + dt
					if os.clock() > (f.pego[p] or 0) + 6 then
						local d = ((root.Position - pos) * Vector3.new(1, 0, 1)).Magnitude
						if d < melhor then alvo, melhor = p, d end
					end
				end
				if not alvo then continue end
				local _, root = Util.alive(alvo)
				if not root then continue end
				if melhor < 5 then
					f.pego[alvo] = os.clock()
					susto:FireClient(alvo, "Sombra67")
					Util.big(alvo, "🩸 O 67 TE PEGOU! Sem prêmio desta vez.", 2.5)
					Util.teleport(alvo, Util.LOBBY_CF)
				else
					local dir = ((root.Position - pos) * Vector3.new(1, 0, 1)).Unit
					local np = pos + dir * math.min(13.5 * dt, melhor)
					np = Vector3.new(np.X, 7 + math.sin(os.clock() * 4) * 0.6, np.Z)
					m:PivotTo(CFrame.lookAt(np, np + dir))
				end
			end
			m:Destroy()
		end)
	end,
	stop = function()
		noiteTerror(false)
		local f = fuga
		fuga = nil
		if not f then return end
		for p, t in f.tempo do
			if p.Parent and t >= TEMPO_FUGA and not f.pego[p] then
				local v = premioTerror(p, 250)
				task.delay(3.1, function() Util.big(p, "🏃 VOCÊ ESCAPOU DO 67! +" .. v .. " 💰", 3) end)
			end
		end
	end,
}

local ORDEM = { "Chuva", "CacaFantasmas", "Dobro", "Aboboras", "HoraDourada", "Fuga67", "Presente", "LuaDeSangue" }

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
