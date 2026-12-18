-- VILA DOS LANCHINHOS: cada jogador ganha uma casa. Compre mascotes na esteira,
-- eles geram moedas; outros jogadores podem roubar; tranque a casa com o laser.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local M = require(ReplicatedStorage:WaitForChild("MascoteConfig"))
local Builder = require(script.Parent.MascoteBuilder)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Util)

local bairro = workspace:WaitForChild("Bairro")
local plotsFolder = bairro:WaitForChild("Terrenos")
local roadStart = bairro:WaitForChild("InicioEsteira").Position
local roadEnd = bairro:WaitForChild("FimEsteira").Position
local portal = workspace:WaitForChild("Lobby"):WaitForChild("PortalBairro")

local houseFolder = Instance.new("Folder")
houseFolder.Name = "MascotesCasas"
houseFolder.Parent = workspace
local beltFolder = Instance.new("Folder")
beltFolder.Name = "MascotesEsteira"
beltFolder.Parent = workspace

local BELT_SPEED = 7
local BELT_INTERVAL = 3.2
local STEAL_HOLD = 1.5
local CARRY_SPEED = 11
local SELL_RATE = 0.5

local plotOwner = {} -- [plot] = player
local playerPlot = {} -- [player] = plot
local slotModels = {} -- [plot] = { [slot] = model }
local pending = {} -- [plot] = { [slot] = moedas acumuladas }
local lockUntil = {} -- [plot] = os.clock()
local lockReady = {} -- [player] = os.clock()
local carrying = {} -- [ladrão] = { model, def, owner, ownerPlot, slot }
local rng = Random.new()

---------------------------------------------------------------- utilidades
local function fmt(n: number): string
	n = math.floor(n)
	if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end

-- um item = lanchinho + mutação opcional (preço e renda já multiplicados)
local modelItem = {} -- [model] = item
local function makeItem(def, mut)
	local mult = mut and mut.mult or 1
	return {
		def = def, mut = mut, code = M.encode(def, mut), id = def.id, cat = def.cat,
		nome = (mut and (mut.nome .. " ") or "") .. def.nome, raridade = def.raridade,
		preco = def.preco * mult, renda = def.renda * mult,
	}
end
local function itemFromCode(code)
	local def, mut = M.decode(code)
	return def and makeItem(def, mut) or nil
end
local function buildItem(it)
	local model = Builder.build(it.def, it.mut)
	model:SetAttribute("Codigo", it.code)
	modelItem[model] = it
	model.Destroying:Connect(function() modelItem[model] = nil end)
	return model
end

local function setSign(plot, text)
	local label = plot.Placa:FindFirstChildOfClass("SurfaceGui"):FindFirstChild("Texto")
	if label then label.Text = text end
end

-- nível da casa de quem mora no terreno
local function nivelDe(plot): number
	local owner = plotOwner[plot]
	local data = owner and PlayerData.get(owner)
	return math.clamp(data and data.CasaNivel or 1, 1, #M.Casas)
end
local function casaDe(plot)
	return M.Casas[nivelDe(plot)]
end

local function freeSlot(plot): number?
	local models = slotModels[plot]
	for i = 1, casaDe(plot).vagas do
		if not models[i] then
			-- slot reservado por um roubo em andamento também conta como ocupado
			local reserved = false
			for _, c in carrying do
				if c.ownerPlot == plot and c.slot == i then reserved = true end
			end
			if not reserved then return i end
		end
	end
	return nil
end

local function roadDirection(plot): Vector3
	return plot.Base.CFrame.LookVector
end

local function insidePlot(plot, pos: Vector3): boolean
	local localPos = plot.Base.CFrame:PointToObjectSpace(pos)
	return math.abs(localPos.X) < 17 and localPos.Z > -7 and localPos.Z < 19
end

-- combo: 1 doce + 1 salgado + 1 bebida na mesma casa = +25% em tudo
local function hasCombo(plot): boolean
	local cats = {}
	for _, model in slotModels[plot] do
		local it = modelItem[model]
		if it then cats[it.cat] = true end
	end
	return cats.Doce and cats.Salgado and cats.Bebida or false
end

local function rendaDe(plot, it): number
	return it.renda * casaDe(plot).bonus * (hasCombo(plot) and M.COMBO_BONUS or 1)
end

local function incomeOf(plot): number
	local total = 0
	for _, model in slotModels[plot] do
		local it = modelItem[model]
		if it then total += rendaDe(plot, it) end
	end
	return total
end

local function updateHud(player)
	local plot = playerPlot[player]
	if not plot then return end
	local count = 0
	for _ in slotModels[plot] do count += 1 end
	local combo = hasCombo(plot) and "  •  🍔🍬🥤 COMBO +25%" or "  •  Combo: 1 doce + 1 salgado + 1 bebida"
	player:SetAttribute("Casa", string.format("%s Nv.%d  •  Lanchinhos %d/%d  •  💰 %s/s%s", casaDe(plot).icone, nivelDe(plot), count, casaDe(plot).vagas, fmt(incomeOf(plot)), combo))
end

---------------------------------------------------------------- mascotes na casa
local placeMascot -- forward

local function addPrompt(body, name, action, object, hold, key)
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold
	p.MaxActivationDistance = 10
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = key or Enum.KeyCode.E
	p.Parent = body
	return p
end

local function removeFromSlot(plot, slot)
	local model = slotModels[plot][slot]
	slotModels[plot][slot] = nil
	pending[plot][slot] = nil
	return model
end

function placeMascot(plot, slot: number, def)
	local owner = plotOwner[plot]
	local model = buildItem(def)
	local ped = plot.Pedestais:FindFirstChild(tostring(slot))
	local pos = ped.Position + Vector3.new(0, ped.Size.Y / 2 + model:GetAttribute("Base") + 0.2, 0)
	model:PivotTo(CFrame.lookAt(pos, pos + roadDirection(plot)))
	model:SetAttribute("Dono", owner and owner.UserId or 0)
	model:SetAttribute("Slot", slot)
	model.Parent = houseFolder
	slotModels[plot][slot] = model
	pending[plot][slot] = pending[plot][slot] or 0

	local body = model.PrimaryPart
	local sell = addPrompt(body, "Vender", "Vender 💰" .. fmt(def.preco * SELL_RATE), def.nome, 0.8, Enum.KeyCode.F)
	sell:SetAttribute("Dono", owner and owner.UserId or 0)
	local steal = addPrompt(body, "Roubar", "😈 Roubar", def.nome .. " (" .. def.raridade .. ")", STEAL_HOLD)
	steal:SetAttribute("Dono", owner and owner.UserId or 0)

	sell.Triggered:Connect(function(player)
		if player ~= plotOwner[plot] or slotModels[plot][slot] ~= model then return end
		local data = PlayerData.get(player)
		if not data then return end
		removeFromSlot(plot, slot)
		data.Mascotes[tostring(slot)] = nil
		model:Destroy()
		PlayerData.replicate(player)
		PlayerData.addCoins(player, def.preco * SELL_RATE, true)
		Util.big(player, "Vendeu " .. def.nome .. "  +" .. fmt(def.preco * SELL_RATE) .. " 💰", 2)
		updateHud(player)
	end)

	steal.Triggered:Connect(function(thief)
		local victim = plotOwner[plot]
		if not victim or thief == victim or slotModels[plot][slot] ~= model then return end
		if os.clock() < lockUntil[plot] then
			Util.big(thief, "🔒 Casa trancada! Não dá pra roubar agora.", 1.5)
			return
		end
		if carrying[thief] then
			Util.big(thief, "Você já está carregando um lanchinho!", 1.5)
			return
		end
		local thiefPlot = playerPlot[thief]
		if not thiefPlot or not freeSlot(thiefPlot) then
			Util.big(thief, "Sua casa está cheia! Venda um lanchinho.", 2)
			return
		end
		local hum, root = Util.alive(thief)
		local head = thief.Character and thief.Character:FindFirstChild("Head")
		if not hum or not head then return end

		-- tira do pedestal (mas continua no perfil da vítima até a entrega)
		slotModels[plot][slot] = nil
		local stolenPending = pending[plot][slot] or 0
		pending[plot][slot] = nil
		sell.Enabled = false
		steal.Enabled = false

		body.Anchored = false
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then p.Massless = true; p.CanCollide = false end
		end
		model:PivotTo(head.CFrame * CFrame.new(0, 1 + model:GetAttribute("Base"), 0))
		local w = Instance.new("WeldConstraint")
		w.Name = "Carregando"
		w.Part0 = head
		w.Part1 = body
		w.Parent = body
		hum.WalkSpeed = CARRY_SPEED

		carrying[thief] = { model = model, def = def, owner = victim, ownerPlot = plot, slot = slot, pending = stolenPending }
		Util.big(thief, "😈 Corre pra sua casa com o " .. def.nome .. "!", 2.5)
		Util.big(victim, "🚨 " .. thief.DisplayName .. " está roubando seu " .. def.nome .. "! Encoste nele!", 3.5)
		updateHud(victim)
	end)
	return model
end

-- devolve o mascote roubado para o dono
local function returnStolen(thief, message)
	local c = carrying[thief]
	if not c then return end
	carrying[thief] = nil
	local hum = Util.alive(thief)
	if hum then hum.WalkSpeed = 16 end
	c.model:Destroy()
	if c.owner.Parent and playerPlot[c.owner] == c.ownerPlot and not slotModels[c.ownerPlot][c.slot] then
		placeMascot(c.ownerPlot, c.slot, c.def)
		pending[c.ownerPlot][c.slot] = c.pending
		Util.big(c.owner, message or ("✅ Seu " .. c.def.nome .. " voltou pra casa!"), 2.5)
		updateHud(c.owner)
	end
	if thief.Parent then Util.big(thief, "❌ O roubo falhou!", 2) end
end

local function deliverStolen(thief)
	local c = carrying[thief]
	local plot = playerPlot[thief]
	local slot = plot and freeSlot(plot)
	if not c or not slot then return end
	carrying[thief] = nil
	local hum = Util.alive(thief)
	if hum then hum.WalkSpeed = 16 end
	c.model:Destroy()

	local victimData = c.owner.Parent and PlayerData.get(c.owner)
	if victimData and victimData.Mascotes[tostring(c.slot)] == c.def.code then
		victimData.Mascotes[tostring(c.slot)] = nil
	end
	local data = PlayerData.get(thief)
	if data then data.Mascotes[tostring(slot)] = c.def.code end
	placeMascot(plot, slot, c.def)
	Util.big(thief, "😈 ROUBO CONCLUÍDO! " .. c.def.nome .. " é seu!", 3)
	if c.owner.Parent then
		Util.big(c.owner, "😭 " .. thief.DisplayName .. " roubou seu " .. c.def.nome .. "!", 3)
		updateHud(c.owner)
	end
	updateHud(thief)
end

---------------------------------------------------------------- casas
local function setupPlot(plot)
	slotModels[plot] = {}
	pending[plot] = {}
	lockUntil[plot] = 0

	plot.Coletor.Touched:Connect(function(hit)
		local player = Util.fromHit(hit)
		if not player or plotOwner[plot] ~= player then return end
		local total = 0
		for slot, v in pending[plot] do
			total += v
			pending[plot][slot] = 0
		end
		total = math.floor(total)
		if total > 0 then
			PlayerData.addCoins(player, total)
			Util.big(player, "💰 +" .. fmt(total) .. " coletado!", 1.5)
		end
	end)

	plot.BotaoTrancar.Touched:Connect(function(hit)
		local player = Util.fromHit(hit)
		if not player or plotOwner[plot] ~= player then return end
		local now = os.clock()
		if now < lockUntil[plot] then return end
		if now < (lockReady[player] or 0) then
			Util.big(player, "🔒 Tranca recarregando: " .. math.ceil(lockReady[player] - now) .. "s", 1)
			return
		end
		local trava = casaDe(plot).trava
		lockUntil[plot] = now + trava
		lockReady[player] = now + trava + M.TRAVA_RECARGA
		Util.big(player, "🔒 Casa trancada por " .. trava .. "s!", 2)
	end)

	plot.Laser.Touched:Connect(function(hit)
		local player = Util.fromHit(hit)
		if not player or plotOwner[plot] == player then return end
		if os.clock() < lockUntil[plot] then
			Util.teleport(player, plot.Chegada.CFrame + roadDirection(plot) * 6)
			Util.big(player, "🔴 Casa trancada!", 1.2)
		end
	end)
end

for _, plot in plotsFolder:GetChildren() do setupPlot(plot) end

---------------------------------------------------------------- evolução da casa
local ESTILOS = { -- por estágio (M.ESTAGIOS)
	[6] = { parede = { Color3.fromRGB(255, 205, 70), Enum.Material.Metal }, telhado = { Color3.fromRGB(250, 250, 255), Enum.Material.Marble }, detalhe = Color3.fromRGB(30, 255, 200) },
	[2] = { parede = { Color3.fromRGB(178, 88, 66), Enum.Material.Brick }, telhado = { Color3.fromRGB(90, 45, 40), Enum.Material.Slate }, detalhe = Color3.fromRGB(240, 230, 215) },
	[3] = { parede = { Color3.fromRGB(240, 244, 248), Enum.Material.SmoothPlastic }, telhado = { Color3.fromRGB(45, 50, 60), Enum.Material.Metal }, detalhe = Color3.fromRGB(80, 200, 255) },
	[4] = { parede = { Color3.fromRGB(250, 240, 215), Enum.Material.Marble }, telhado = { Color3.fromRGB(120, 30, 45), Enum.Material.Slate }, detalhe = Color3.fromRGB(255, 200, 60) },
	[5] = { parede = { Color3.fromRGB(165, 165, 180), Enum.Material.Cobblestone }, telhado = { Color3.fromRGB(95, 50, 160), Enum.Material.Slate }, detalhe = Color3.fromRGB(255, 200, 60) },
}
local PECAS = { ParedeFundo = "parede", ParedeLado = "parede", ParedeFrente = "parede", Verga = "parede", Telhado = "telhado" }
-- vagas extras ficam no gramado, dos dois lados da casa
local VAGAS_EXTRAS = {
	[9] = Vector3.new(-22.5, 1.1, 5), [10] = Vector3.new(22.5, 1.1, 5),
	[11] = Vector3.new(-22.5, 1.1, 13), [12] = Vector3.new(22.5, 1.1, 13),
}
local originais = {} -- [peça] = { cor, material } do nível 1
local placas = {} -- [plot] = { prompt, texto }

local estagioAtual = {} -- [plot] = estágio já montado
local function aplicarCasa(plot, nivelCasa: number)
	local nivel = M.Casas[nivelCasa].estagio
	local vagas = M.Casas[nivelCasa].vagas
	if estagioAtual[plot] == nivel then return end
	estagioAtual[plot] = nivel
	local estilo = ESTILOS[nivel]
	for _, p in plot:GetChildren() do
		local tipo = PECAS[p.Name]
		if tipo and p:IsA("BasePart") then
			originais[p] = originais[p] or { p.Color, p.Material }
			local v = estilo and estilo[tipo] or originais[p]
			p.Color = v[1]
			p.Material = v[2]
		end
	end

	local velho = plot:FindFirstChild("Evolucao")
	if velho then velho:Destroy() end
	for i in VAGAS_EXTRAS do
		local ped = plot.Pedestais:FindFirstChild(tostring(i))
		if ped and i > vagas then ped:Destroy() end
	end
	if not estilo then return end

	local extra = Instance.new("Model")
	extra.Name = "Evolucao"
	local function peca(nome, size, off: CFrame, cor, mat, pai)
		local p = Instance.new("Part")
		p.Name = nome
		p.Size = size
		p.CFrame = plot.Base.CFrame * off
		p.Color = cor
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = pai or extra
		return p
	end
	local function cilindro(nome, altura, diametro, pos, cor, mat)
		local p = peca(nome, Vector3.new(altura, diametro, diametro), CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), cor, mat)
		p.Shape = Enum.PartType.Cylinder
		return p
	end

	for i, pos in VAGAS_EXTRAS do
		if i <= vagas and not plot.Pedestais:FindFirstChild(tostring(i)) then
			peca(tostring(i), Vector3.new(4.2, 1.2, 4.2), CFrame.new(pos), Color3.fromRGB(60, 60, 75), Enum.Material.Marble, plot.Pedestais)
		end
		if i <= vagas then
			peca("Aro", Vector3.new(4.4, 0.2, 4.4), CFrame.new(pos + Vector3.new(0, 0.5, 0)), estilo.detalhe, Enum.Material.Neon).CanCollide = false
		end
	end
	-- estágio 2+: colunas na entrada
	for _, sx in { -1, 1 } do
		cilindro("Coluna", 12.5, 1.6, Vector3.new(sx * 6.4, 7, -9), estilo.detalhe, Enum.Material.Marble)
		peca("Capitel", Vector3.new(2.4, 0.8, 2.4), CFrame.new(sx * 6.4, 13.5, -9), estilo.detalhe, Enum.Material.Marble)
	end
	-- estágio 3+: friso de luz em volta da casa
	if nivel >= 3 then
		for _, sx in { -1, 1 } do
			peca("Friso", Vector3.new(0.3, 0.4, 26), CFrame.new(sx * 17.2, 13.6, 6), estilo.detalhe, Enum.Material.Neon).CanCollide = false
			local poste = cilindro("Poste", 7, 0.5, Vector3.new(sx * 5, 4, -18), Color3.fromRGB(50, 50, 55), Enum.Material.Metal)
			poste.CanCollide = false
			local lamp = peca("Lampada", Vector3.one * 1.4, CFrame.new(sx * 5, 8, -18), Color3.fromRGB(255, 240, 200), Enum.Material.Neon)
			lamp.Shape = Enum.PartType.Ball
			local luz = Instance.new("PointLight")
			luz.Range = 16
			luz.Color = lamp.Color
			luz.Parent = lamp
		end
	end
	-- estágio 4+: torres nos fundos; estágio 5+: torres na frente também, com bandeiras
	if nivel >= 4 then
		local cantos = { Vector3.new(-17, 0, 18), Vector3.new(17, 0, 18) }
		if nivel >= 5 then
			table.insert(cantos, Vector3.new(-17, 0, -5))
			table.insert(cantos, Vector3.new(17, 0, -5))
		end
		for _, c in cantos do
			cilindro("Torre", 24, 6, c + Vector3.new(0, 12.5, 0), estilo.parede[1], estilo.parede[2])
			for k = 0, 4 do
				cilindro("TelhadoTorre", 1.4, 7.4 - k * 1.5, c + Vector3.new(0, 25.2 + k * 1.4, 0), estilo.telhado[1], estilo.telhado[2])
			end
			if nivel >= 5 then
				cilindro("Mastro", 4, 0.25, c + Vector3.new(0, 33.4, 0), Color3.fromRGB(220, 220, 225), Enum.Material.Metal)
				peca("Bandeira", Vector3.new(2.6, 1.5, 0.1), CFrame.new(c + Vector3.new(1.4, 34.6, 0)), estilo.detalhe, Enum.Material.Fabric).CanCollide = false
			end
		end
	end
	-- nível 100: coroa gigante girando a luz sobre o telhado
	if nivel >= 6 then
		cilindro("Coroa", 2, 9, Vector3.new(0, 25, 6), Color3.fromRGB(255, 200, 50), Enum.Material.Neon)
		for k = 0, 7 do
			local a = k * math.pi / 4
			peca("PontaCoroa", Vector3.new(1.2, 3.4, 1.2), CFrame.new(math.cos(a) * 4, 27.4, 6 + math.sin(a) * 4), Color3.fromRGB(255, 215, 90), Enum.Material.Neon)
		end
		local brilho = peca("Brilho", Vector3.one, CFrame.new(0, 28, 6), Color3.new(1, 1, 1))
		brilho.Transparency = 1
		brilho.CanCollide = false
		local luz = Instance.new("PointLight")
		luz.Range = 50
		luz.Brightness = 2.5
		luz.Color = Color3.fromRGB(255, 220, 120)
		luz.Parent = brilho
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Rate = 15
		pe.Lifetime = NumberRange.new(1.5, 2.5)
		pe.Speed = NumberRange.new(6, 10)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Size = NumberSequence.new(1, 0)
		pe.LightEmission = 1
		pe.Color = ColorSequence.new(Color3.fromRGB(255, 220, 90))
		pe.Parent = brilho
	end
	extra.Parent = plot
end

local function proximoMarco(nivel: number): string
	for _, e in M.ESTAGIOS do
		if e.nivel > nivel then return "Nv. " .. e.nivel .. ": " .. e.icone .. " " .. e.nome end
	end
	return ""
end

local function atualizarPlaca(plot)
	local pl = placas[plot]
	local owner = plotOwner[plot]
	local nivel = nivelDe(plot)
	local atual, prox = M.Casas[nivel], M.Casas[nivel + 1]
	pl.prompt:SetAttribute("Dono", owner and owner.UserId or 0)
	pl.prompt:SetAttribute("Maximo", prox == nil)
	if not owner then
		pl.texto.Text = "🏠 Casa livre"
	elseif prox then
		pl.texto.Text = string.format("%s %s\nNível %d / %d\n⬆️ 💰 %s → +%d%% renda\n%s",
			atual.icone, atual.nome, nivel, M.CASA_MAX, fmt(prox.preco), math.round((prox.bonus - 1) * 100), proximoMarco(nivel))
		pl.prompt.ActionText = "Evoluir casa 💰" .. fmt(prox.preco)
		pl.prompt.ObjectText = prox.icone .. " " .. prox.nome .. " • Nível " .. (nivel + 1)
	else
		pl.texto.Text = string.format("%s %s\n⭐ NÍVEL MÁXIMO\n+%d%% renda • %d vagas", atual.icone, atual.nome, math.round((atual.bonus - 1) * 100), atual.vagas)
	end
end

local ultimaEvolucao = {} -- [plot] = os.clock(): evita comprar dois níveis sem querer
local function evoluirCasa(player: Player, plot)
	if plotOwner[plot] ~= player then return end
	if os.clock() - (ultimaEvolucao[plot] or 0) < 0.6 then return end
	local data = PlayerData.get(player)
	if not data then return end
	local prox = M.Casas[nivelDe(plot) + 1]
	if not prox then
		Util.big(player, "⭐ Sua casa já está no nível máximo!", 2)
		return
	end
	if not PlayerData.spend(player, prox.preco) then
		Util.big(player, "Faltam 💰" .. fmt(prox.preco - data.Moedas) .. " para evoluir!", 2)
		return
	end
	ultimaEvolucao[plot] = os.clock()
	data.CasaNivel = nivelDe(plot) + 1
	PlayerData.replicate(player)
	aplicarCasa(plot, data.CasaNivel)
	atualizarPlaca(plot)
	updateHud(player)
	local mudou = prox.estagio ~= M.Casas[data.CasaNivel - 1].estagio
	if mudou then
		Util.big(player, prox.icone .. " SUA CASA VIROU " .. prox.nome:upper() .. "!", 3.5)
	else
		Util.big(player, "⬆️ Casa nível " .. data.CasaNivel .. "!  +" .. math.round((prox.bonus - 1) * 100) .. "% de renda", 1.5)
	end
	if mudou and prox.estagio >= 4 then
		for _, p in Players:GetPlayers() do
			if p ~= player then Util.big(p, prox.icone .. " " .. player.DisplayName .. " agora tem: " .. prox.nome .. "!", 3) end
		end
	end
end

-- placa de evolução ao lado do caminho de entrada
for _, plot in plotsFolder:GetChildren() do
	local placa = Instance.new("Part")
	placa.Name = "PlacaEvoluir"
	placa.Size = Vector3.new(7, 4.6, 0.5)
	placa.CFrame = plot.Base.CFrame * CFrame.new(-9, 4.4, -17)
	placa.Color = Color3.fromRGB(35, 40, 60)
	placa.Material = Enum.Material.SmoothPlastic
	placa.Anchored = true
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg = Instance.new("SurfaceGui")
		sg.Name = face.Name
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 50
		local t = Instance.new("TextLabel")
		t.Name = "Texto"
		t.Size = UDim2.fromScale(0.94, 0.9)
		t.Position = UDim2.fromScale(0.03, 0.05)
		t.BackgroundTransparency = 1
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.Parent = sg
		sg.Parent = placa
	end
	local pe = Instance.new("Part")
	pe.Name = "Pe"
	pe.Size = Vector3.new(0.6, 2, 0.6)
	pe.CFrame = plot.Base.CFrame * CFrame.new(-9, 1.3, -17)
	pe.Color = Color3.fromRGB(120, 80, 50)
	pe.Material = Enum.Material.Wood
	pe.Anchored = true
	pe.Parent = placa
	local p = addPrompt(placa, "Evoluir", "Evoluir casa", "", 0.8)
	p:SetAttribute("Dono", 0)
	p.Triggered:Connect(function(player) evoluirCasa(player, plot) end)
	placas[plot] = { prompt = p, texto = placa.Front.Texto }
	placa.Front.Texto:GetPropertyChangedSignal("Text"):Connect(function() placa.Back.Texto.Text = placa.Front.Texto.Text end)
	placa.Parent = houseFolder
	atualizarPlaca(plot)
end

local function assignPlot(player: Player)
	local data = PlayerData.wait(player)
	if not data or playerPlot[player] then return end
	local chosen = nil
	for i = 1, #plotsFolder:GetChildren() do
		local plot = plotsFolder:FindFirstChild("Terreno" .. i)
		if plot and not plotOwner[plot] then chosen = plot break end
	end
	if not chosen then return end
	plotOwner[chosen] = player
	playerPlot[player] = chosen
	setSign(chosen, "🏠 Casa de " .. player.DisplayName)
	aplicarCasa(chosen, nivelDe(chosen))
	atualizarPlaca(chosen)
	for slotStr, id in data.Mascotes do
		local def = itemFromCode(id)
		local slot = tonumber(slotStr)
		if def and slot and slot >= 1 and slot <= casaDe(chosen).vagas then
			placeMascot(chosen, slot, def)
		end
	end
	updateHud(player)
	-- TESTE (só no Studio): atributo DevCasa no jogador pula para um nível (1 a 100)
	if RunService:IsStudio() then
		player:GetAttributeChangedSignal("DevCasa"):Connect(function()
			local n = tonumber(player:GetAttribute("DevCasa"))
			if not n or playerPlot[player] ~= chosen then return end
			data.CasaNivel = math.clamp(math.floor(n), 1, M.CASA_MAX)
			PlayerData.replicate(player)
			aplicarCasa(chosen, data.CasaNivel)
			atualizarPlaca(chosen)
			updateHud(player)
		end)
	end
end

local function releasePlot(player: Player)
	if carrying[player] then returnStolen(player) end
	local plot = playerPlot[player]
	playerPlot[player] = nil
	lockReady[player] = nil
	if not plot then return end
	-- roubo em andamento é cancelado (senão o lanchinho ficaria duplicado)
	for thief, c in carrying do
		if c.owner == player then returnStolen(thief) end
	end
	for slot, model in slotModels[plot] do model:Destroy() end
	slotModels[plot] = {}
	pending[plot] = {}
	lockUntil[plot] = 0
	plotOwner[plot] = nil
	aplicarCasa(plot, 1)
	atualizarPlaca(plot)
	setSign(plot, "🏠 Casa livre")
end

Players.PlayerAdded:Connect(assignPlot)
for _, p in Players:GetPlayers() do task.spawn(assignPlot, p) end
Players.PlayerRemoving:Connect(releasePlot)

-- portal do lobby leva direto para a sua casa
local debounce = {}
portal.Touched:Connect(function(hit)
	local player = Util.fromHit(hit)
	if not player or debounce[player] or not Util.isReady(player) then return end
	if player:GetAttribute("Modo") ~= "Lobby" then return end
	local plot = playerPlot[player]
	if not plot then return end
	debounce[player] = true
	Util.teleport(player, plot.Chegada.CFrame)
	Util.big(player, "🏠 Bem-vindo à sua casa!", 2)
	task.delay(1, function() debounce[player] = nil end)
end)

---------------------------------------------------------------- esteira
local belt = {} -- [model] = { def, x }

local function spawnOnBelt()
	local def = makeItem(M.sortear(rng))
	local model = buildItem(def)
	local y = roadStart.Y - 1 + model:GetAttribute("Base")
	local start = Vector3.new(roadStart.X, y, roadStart.Z)
	model:PivotTo(CFrame.lookAt(start, start + Vector3.xAxis))
	model.Parent = beltFolder
	belt[model] = { def = def, pos = start }

	local prompt = addPrompt(model.PrimaryPart, "Comprar", "Comprar 💰" .. fmt(def.preco), M.Categorias[def.cat].icone .. " " .. def.nome .. " • " .. def.raridade, 0)
	prompt.MaxActivationDistance = 12
	prompt.Triggered:Connect(function(player)
		if not belt[model] then return end
		local plot = playerPlot[player]
		local data = PlayerData.get(player)
		if not plot or not data then return end
		local slot = freeSlot(plot)
		if not slot then
			Util.big(player, "Casa cheia! Venda um lanchinho (tecla F).", 2)
			return
		end
		if not PlayerData.spend(player, def.preco) then
			Util.big(player, "Moedas insuficientes! (💰" .. fmt(def.preco) .. ")", 1.5)
			return
		end
		belt[model] = nil
		model:Destroy()
		data.Mascotes[tostring(slot)] = def.code
		PlayerData.replicate(player)
		placeMascot(plot, slot, def)
		Util.big(player, "🎉 " .. def.nome .. " foi pra sua casa!", 2.5)
		updateHud(player)
		if hasCombo(plot) then
			local n = 0
			for _ in slotModels[plot] do n += 1 end
			if n == 3 or not plot:GetAttribute("ComboAvisado") then
				plot:SetAttribute("ComboAvisado", true)
				task.delay(2.6, function() Util.big(player, "🍔🍬🥤 COMBO COMPLETO! +25% de renda!", 2.5) end)
			end
		end
		if M.Raridades[def.raridade].ordem >= 4 or def.mut then
			for _, p in Players:GetPlayers() do
				if p ~= player then Util.big(p, "⭐ " .. player.DisplayName .. " comprou um " .. def.raridade .. ": " .. def.nome .. "!", 3) end
			end
		end
	end)

	-- aviso geral quando aparece algo muito raro
	if M.Raridades[def.raridade].ordem >= 5 or (def.mut and def.mut.mult >= 3) then
		for _, p in Players:GetPlayers() do
			Util.big(p, "🚨 Um " .. def.raridade:upper() .. " apareceu na esteira: " .. def.nome .. "!", 3)
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	for model, b in belt do
		b.pos += Vector3.xAxis * BELT_SPEED * dt
		if b.pos.X > roadEnd.X then
			belt[model] = nil
			model:Destroy()
		else
			local bob = math.abs(math.sin(os.clock() * 6 + b.pos.X)) * 0.6
			model:PivotTo(CFrame.lookAt(b.pos + Vector3.new(0, bob, 0), b.pos + Vector3.new(1, bob, 0)))
		end
	end
end)

task.spawn(function()
	while true do
		spawnOnBelt()
		task.wait(BELT_INTERVAL)
	end
end)

---------------------------------------------------------------- renda, tranca e roubos
task.spawn(function()
	while true do
		task.wait(1)
		local now = os.clock()
		for plot, owner in plotOwner do
			for slot, model in slotModels[plot] do
				local it = modelItem[model]
				if it then
					local r = rendaDe(plot, it)
					pending[plot][slot] = (pending[plot][slot] or 0) + r
					local info = model.PrimaryPart:FindFirstChild("Info")
					if info then info.Extra.Text = "💰 " .. (math.floor(r * 10) / 10) .. "/s  •  " .. fmt(pending[plot][slot]) end
				end
			end
			if not hasCombo(plot) then plot:SetAttribute("ComboAvisado", nil) end
			local locked = now < lockUntil[plot]
			plot.Laser.Transparency = locked and 0.35 or 1
			if locked then
				setSign(plot, "🔒 " .. owner.DisplayName .. " • " .. math.ceil(lockUntil[plot] - now) .. "s")
			else
				setSign(plot, "🏠 Casa de " .. owner.DisplayName)
			end
		end
	end
end)

-- lanchinhos arco-íris trocam de cor
task.spawn(function()
	while true do
		task.wait(0.15)
		local hue = (os.clock() * 0.25) % 1
		for model, it in modelItem do
			if it.mut and it.mut.id == "ArcoIris" and model.Parent then
				local i = 0
				for _, p in model:GetDescendants() do
					if p:IsA("BasePart") and p:GetAttribute("Arco") then
						i += 1
						p.Color = Color3.fromHSV((hue + i * 0.07) % 1, 0.8, 1)
					end
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.2)
		for thief, c in carrying do
			local hum, root = Util.alive(thief)
			if not thief.Parent or not hum then
				returnStolen(thief)
				continue
			end
			-- o dono encostou no ladrão: recupera
			local _, ownerRoot = Util.alive(c.owner)
			if ownerRoot and (ownerRoot.Position - root.Position).Magnitude < 7 then
				returnStolen(thief, "💪 Você recuperou seu " .. c.def.nome .. "!")
				continue
			end
			-- chegou na própria casa: entrega
			local myPlot = playerPlot[thief]
			if myPlot and insidePlot(myPlot, root.Position) then
				deliverStolen(thief)
			end
		end
	end
end)
