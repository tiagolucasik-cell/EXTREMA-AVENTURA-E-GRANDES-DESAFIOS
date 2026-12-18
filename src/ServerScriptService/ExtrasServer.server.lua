-- ROLETAS (grátis e premium) e CÓDIGOS: tudo é sorteado e conferido aqui no servidor
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Util)
local Codigos = require(script.Parent.Codigos)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Extras")

local TEMPO_GIRO = 4.2 -- duração da animação no cliente
local rng = Random.new()

-- alguns países proíbem sorteio pago: só libera depois que o Roblox confirmar
local function conferirPolitica(player: Player)
	local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
	if player.Parent then
		player:SetAttribute("RoletaPremium", ok and info.ArePaidRandomItemsRestricted == false)
	end
end
local function preparar(player: Player)
	conferirPolitica(player)
	if RunService:IsStudio() then -- TESTE: atributo DevGiros dá giros premium
		player:GetAttributeChangedSignal("DevGiros"):Connect(function()
			local data = PlayerData.get(player)
			local n = tonumber(player:GetAttribute("DevGiros"))
			if data and n then data.GirosPremium += n PlayerData.replicate(player) end
		end)
	end
end
Players.PlayerAdded:Connect(preparar)
for _, p in Players:GetPlayers() do task.spawn(preparar, p) end

-- entrega um prêmio direto no perfil e devolve o texto
local function entregar(data, premio): string
	local partes = {}
	if premio.moedas then
		data.Moedas += premio.moedas
		table.insert(partes, "+" .. premio.moedas .. " 💰")
	end
	if premio.kits then
		data.Kits += premio.kits
		table.insert(partes, "+" .. premio.kits .. " Kit Médico")
	end
	if premio.giros then
		data.GirosGratis += premio.giros
		table.insert(partes, "+" .. premio.giros .. " giro grátis 🎡")
	end
	if premio.personagem then
		local def = Config.find(Config.Terror, premio.personagem)
		if data.Terror[def.id] then
			local troca = math.floor(def.preco / 2)
			data.Moedas += troca
			table.insert(partes, def.nome .. " repetido: +" .. troca .. " 💰")
		else
			data.Terror[def.id] = true
			table.insert(partes, def.nome .. " (veja na aba 👻 Terror)")
		end
	end
	return table.concat(partes, "  ")
end

local function girar(player: Player, data, tipo)
	local roleta = type(tipo) == "string" and Config.Roletas[tipo]
	if not roleta then return false, "Roleta inválida" end
	if tipo == "Premium" then
		if player:GetAttribute("RoletaPremium") ~= true then return false, "A roleta premium não está disponível na sua região." end
		if data.GirosPremium <= 0 then return false, "Você não tem giros premium." end
		data.GirosPremium -= 1
	elseif os.time() >= data.RoletaEm then
		data.RoletaEm = os.time() + roleta.espera
	elseif data.GirosGratis > 0 then
		data.GirosGratis -= 1
	else
		return false, "Volte mais tarde para girar de novo!"
	end

	local r, escolhido = rng:NextNumber(0, 100), #roleta.premios
	for i, p in roleta.premios do
		r -= p.chance
		if r < 0 then escolhido = i break end
	end
	local texto = entregar(data, roleta.premios[escolhido])
	task.delay(TEMPO_GIRO, function() -- mostra o prêmio quando a roleta para
		if player.Parent then
			PlayerData.replicate(player)
			Util.big(player, "🎡 " .. texto, 3)
		end
	end)
	return true, texto, escolhido
end

local function usarCodigo(player: Player, data, texto)
	if type(texto) ~= "string" or #texto > 40 then return false, "Código inválido" end
	local codigo = texto:gsub("%s", ""):upper()
	local premio = Codigos[codigo]
	if not premio then return false, "Esse código não existe ou já acabou." end
	if data.Codigos[codigo] then return false, "Você já usou esse código." end
	data.Codigos[codigo] = true
	local msg = entregar(data, premio)
	PlayerData.replicate(player)
	return true, "🎁 " .. msg
end

local ultima = {}
remote.OnServerInvoke = function(player, acao, valor)
	local data = PlayerData.get(player)
	if not data then return false, "Carregando seus dados..." end
	if os.clock() - (ultima[player] or 0) < 0.8 then return false, "Calma!" end
	ultima[player] = os.clock()
	if acao == "girar" then return girar(player, data, valor) end
	if acao == "codigo" then return usarCodigo(player, data, valor) end
	return false, "Pedido inválido"
end
Players.PlayerRemoving:Connect(function(p) ultima[p] = nil end)
