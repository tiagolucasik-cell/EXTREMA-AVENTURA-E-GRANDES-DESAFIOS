-- Perfil de cada jogador: moedas, itens, melhorias e recordes.
-- Salva no DataStore quando o jogo está publicado; no Studio sem acesso à API, joga sem salvar.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))

local PlayerData = {}

local profiles = {} -- [player] = perfil
local store = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("ZumbiRally_v1")
	end)
	if ok then store = result else warn("[PlayerData] DataStore indisponível, progresso não será salvo:", result) end
end

-- chave baseada no UserId (permite exclusão automática de dados / RTBF)
local function keyFor(player: Player): string
	return "Player_" .. player.UserId
end

-- garante que perfis antigos recebam campos novos
local function reconcile(data)
	local default = Config.perfilPadrao()
	for k, v in default do
		if data[k] == nil then
			data[k] = v
		elseif type(v) == "table" and type(data[k]) == "table" then
			for k2, v2 in v do
				if data[k][k2] == nil then data[k][k2] = v2 end
			end
		end
	end
	return data
end

local function makeLeaderstats(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue"); coins.Name = "Moedas"; coins.Parent = stats
	local kills = Instance.new("IntValue"); kills.Name = "Abates"; kills.Parent = stats
	local wave = Instance.new("IntValue"); wave.Name = "Onda"; wave.Parent = stats
	local lap = Instance.new("StringValue"); lap.Name = "Melhor Volta"; lap.Value = "--"; lap.Parent = stats
	stats.Parent = player
end

-- envia o perfil ao cliente (atributo JSON) e atualiza o placar
function PlayerData.replicate(player: Player)
	local data = profiles[player]
	if not data then return end
	player:SetAttribute("Dados", HttpService:JSONEncode(data))
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Moedas.Value = data.Moedas
		stats.Abates.Value = data.Abates
		stats.Onda.Value = data.MelhorOnda
		if data.RecordeVolta then
			local m = math.floor(data.RecordeVolta / 60)
			stats["Melhor Volta"].Value = string.format("%d:%05.2f", m, data.RecordeVolta - m * 60)
		end
	end
end

function PlayerData.get(player: Player)
	return profiles[player]
end

-- espera o perfil carregar (para scripts que precisam dele logo no início)
function PlayerData.wait(player: Player)
	while player.Parent and not profiles[player] do task.wait(0.1) end
	return profiles[player]
end

-- passes de Robux ficam em atributos "Passe_<id>" (visíveis pro cliente)
function PlayerData.hasPass(player: Player, id: string): boolean
	return player:GetAttribute("Passe_" .. id) == true
end

function PlayerData.setPass(player: Player, id: string)
	player:SetAttribute("Passe_" .. id, true)
end

-- bônus do companheiro de terror (Mansão e eventos de terror)
function PlayerData.companheiro(player: Player)
	local data = profiles[player]
	return data and Config.find(Config.Terror, data.Personagem) or nil
end
function PlayerData.bonusTerror(player: Player): number
	local def = PlayerData.companheiro(player)
	return 1 + (def and def.bonus or 0)
end

-- raw = true: não aplica bônus (ex.: moedas compradas com Robux)
function PlayerData.addCoins(player: Player, amount: number, raw: boolean?)
	local data = profiles[player]
	if not data or amount == 0 then return end
	if not raw and amount > 0 and PlayerData.hasPass(player, "DobroMoedas") then
		amount *= 2
	end
	-- eventos do servidor (EventosManager)
	if not raw and amount > 0 then
		amount *= workspace:GetAttribute("MultMoedas") or 1
		local modo = player:GetAttribute("Modo")
		if modo == "Terror" or modo == "Labirinto" then
			amount *= PlayerData.bonusTerror(player)
		end
		if workspace:GetAttribute("LuaDeSangue") and player:GetAttribute("Modo") == "Arena" then
			amount *= 3
		end
	end
	data.Moedas = math.max(0, data.Moedas + math.floor(amount))
	PlayerData.replicate(player)
end

-- gasta moedas se tiver o suficiente
function PlayerData.spend(player: Player, amount: number): boolean
	local data = profiles[player]
	if not data or data.Moedas < amount then return false end
	data.Moedas -= amount
	return true
end

---------------------------------------------------------------- rastros
function PlayerData.applyTrail(player: Player)
	local data = profiles[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, name in { "Rastro", "RastroA0", "RastroA1" } do
		local old = root:FindFirstChild(name)
		if old then old:Destroy() end
	end
	local def = data and Config.find(Config.Rastros, data.Rastro)
	if not def then return end

	local a0 = Instance.new("Attachment"); a0.Name = "RastroA0"; a0.Position = Vector3.new(0, 1, 0.5); a0.Parent = root
	local a1 = Instance.new("Attachment"); a1.Name = "RastroA1"; a1.Position = Vector3.new(0, -1.5, 0.5); a1.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = "Rastro"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Lifetime = 0.6
	trail.LightEmission = 0.6
	trail.Transparency = NumberSequence.new(0.1, 1)
	if def.arcoiris then
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 160, 0)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 220, 0)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 120, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 0, 255)),
		})
	else
		trail.Color = ColorSequence.new(def.cores[1], def.cores[2])
	end
	trail.Parent = root
end

---------------------------------------------------------------- carregar / salvar
local function load(player: Player)
	local data = nil
	if store then
		local ok, result = pcall(function()
			return store:GetAsync(keyFor(player))
		end)
		if ok then
			data = result
		else
			warn("[PlayerData] Falha ao carregar (habilite 'Studio Access to API Services' para testar o salvamento):", result)
			player:SetAttribute("SemSalvar", true)
		end
	end
	if not player.Parent then return end
	profiles[player] = reconcile(type(data) == "table" and data or Config.perfilPadrao())
	makeLeaderstats(player)
	PlayerData.replicate(player)

	-- TESTE (só no Studio): defina o atributo "DevMoedas" no servidor para ganhar moedas
	if game:GetService("RunService"):IsStudio() then
		player:GetAttributeChangedSignal("DevMoedas"):Connect(function()
			local n = tonumber(player:GetAttribute("DevMoedas"))
			if n then PlayerData.addCoins(player, n) end
		end)
	end
end

local function save(player: Player): boolean
	local data = profiles[player]
	if not store or not data or player:GetAttribute("SemSalvar") then return false end
	local ok, err = pcall(function()
		store:UpdateAsync(keyFor(player), function()
			return data, { player.UserId }
		end)
	end)
	if not ok then warn("[PlayerData] Falha ao salvar:", err) end
	return ok
end
PlayerData.saveNow = save

Players.PlayerAdded:Connect(load)
for _, p in Players:GetPlayers() do task.spawn(load, p) end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	profiles[player] = nil
end)

game:BindToClose(function()
	local pending = 0
	for _, p in Players:GetPlayers() do
		pending += 1
		task.spawn(function()
			save(p)
			pending -= 1
		end)
	end
	local t = os.clock()
	while pending > 0 and os.clock() - t < 25 do task.wait() end
end)

-- salvamento automático
task.spawn(function()
	while true do
		task.wait(120)
		for _, p in Players:GetPlayers() do task.spawn(save, p) end
	end
end)

return PlayerData
