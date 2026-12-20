-- LOJA: toda compra é validada aqui no servidor (o cliente só pede)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local PlayerData = require(script.Parent.PlayerData)
local Companheiros = require(script.Parent.Companheiros)

local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Loja")

-- categoria -> (lista do catálogo, campo de posse, campo de equipado)
local CATEGORIAS = {
	Armas = { Config.Armas, "Armas", "Arma" },
	Karts = { Config.Karts, "Karts", "Kart" },
	Rastros = { Config.Rastros, "Rastros", "Rastro" },
	Pinturas = { Config.Pinturas, "Pinturas", "Pintura" },
	Terror = { Config.Terror, "Terror", "Personagem" },
}

local lastCall = {}

local function handle(player: Player, acao, categoria, id)
	local data = PlayerData.get(player)
	if not data then return false, "Carregando seus dados..." end
	if type(acao) ~= "string" then return false, "Pedido inválido" end

	if acao == "comprar" or acao == "equipar" then
		local cat = CATEGORIAS[categoria]
		if not cat or type(id) ~= "string" then return false, "Pedido inválido" end
		local list, ownedField, equipField = cat[1], cat[2], cat[3]

		-- desequipar rastro
		if acao == "equipar" and categoria == "Rastros" and id == "" then
			data.Rastro = ""
			PlayerData.applyTrail(player)
			return true, "Rastro removido"
		end

		if acao == "equipar" and categoria == "Terror" and id == "" then
			data.Personagem = ""
			Companheiros.aplicar(player)
			return true, "Personagem guardado"
		end

		local item = Config.find(list, id)
		if not item then return false, "Item não existe" end
		local owned = data[ownedField][id] == true

		-- itens VIP só com o passe (nunca com moedas)
		if item.vip and not PlayerData.hasPass(player, "VIP") then
			return false, "Exclusivo VIP! Veja a aba 💎 Robux"
		end

		if acao == "comprar" then
			if owned then return false, "Você já tem isso" end
			if item.vip then return false, "Exclusivo VIP!" end
			if not PlayerData.spend(player, item.preco) then return false, "Moedas insuficientes!" end
			data[ownedField][id] = true
		end
		if not data[ownedField][id] then return false, "Você ainda não tem isso" end
		data[equipField] = id
		if categoria == "Rastros" then PlayerData.applyTrail(player) end
		if categoria == "Terror" then Companheiros.aplicar(player) end
		return true, (acao == "comprar" and "Comprado: " or "Equipado: ") .. item.nome

	elseif acao == "melhorar" then
		local def = Config.find(Config.Melhorias, categoria)
		if not def then return false, "Melhoria não existe" end
		local nivel = data.Melhorias[def.id] or 0
		if nivel >= def.max then return false, "Nível máximo!" end
		if not PlayerData.spend(player, Config.precoMelhoria(def, nivel)) then return false, "Moedas insuficientes!" end
		data.Melhorias[def.id] = nivel + 1
		return true, def.nome .. " nível " .. (nivel + 1) .. "!"

	elseif acao == "armakart" then -- compra, equipa ou evolui a arma do kart
		local def = type(categoria) == "string" and Config.find(Config.ArmasKart, categoria)
		if not def then return false, "Arma não existe" end
		local nivel = data.ArmasKart[def.id]
		if not nivel then
			if not PlayerData.spend(player, def.preco) then return false, "Moedas insuficientes!" end
			data.ArmasKart[def.id], data.ArmaKart = 1, def.id
			return true, "Arma nova: " .. def.nome
		elseif id == "evoluir" then
			if nivel >= Config.ArmaNivelMax then return false, "Nível máximo!" end
			if not PlayerData.spend(player, Config.precoArma(def, nivel)) then return false, "Moedas insuficientes!" end
			data.ArmasKart[def.id] = nivel + 1
			return true, def.nome .. " evoluiu para o nível " .. (nivel + 1) .. "!"
		end
		data.ArmaKart = def.id
		return true, "Equipada: " .. def.nome

	elseif acao == "kit" then
		if data.Kits >= Config.Kit.max then return false, "Você já tem o máximo de kits" end
		if not PlayerData.spend(player, Config.Kit.preco) then return false, "Moedas insuficientes!" end
		data.Kits += 1
		return true, "+1 Kit Médico (" .. data.Kits .. ")"

	elseif acao == "item" then
		local def = type(categoria) == "string" and Config.find(Config.Itens, categoria)
		if not def then return false, "Item não existe" end
		local n = data.Itens[def.id] or 0
		if n >= def.max then return false, "Você já tem o máximo deste item" end
		if not PlayerData.spend(player, def.preco) then return false, "Moedas insuficientes!" end
		data.Itens[def.id] = n + 1
		return true, "+1 " .. def.nome .. " (" .. (n + 1) .. "/" .. def.max .. ")"
	end

	return false, "Pedido inválido"
end

remote.OnServerInvoke = function(player, acao, categoria, id)
	-- limite simples contra spam
	local now = os.clock()
	if lastCall[player] and now - lastCall[player] < 0.2 then return false, "Calma!" end
	lastCall[player] = now

	local ok, msg = handle(player, acao, categoria, id)
	PlayerData.replicate(player)
	return ok, msg
end

game:GetService("Players").PlayerRemoving:Connect(function(p) lastCall[p] = nil end)
