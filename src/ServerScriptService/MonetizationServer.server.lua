-- ROBUX: produtos (compráveis várias vezes) e passes (compra única)
-- Só a Roleta Premium é sorteio: as chances ficam na tela e ela é bloqueada onde a lei proíbe (ExtrasServer).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Util)

local MAX_RECIBOS = 50

local function productById(productId: number)
	for _, p in Config.Robux.Produtos do
		if p.productId ~= 0 and p.productId == productId then return p end
	end
	return nil
end

local function passById(passId: number)
	for _, p in Config.Robux.Passes do
		if p.passId ~= 0 and p.passId == passId then return p end
	end
	return nil
end

-- Entrega de produtos. Idempotente: o mesmo PurchaseId nunca é entregue duas vezes.
MarketplaceService.ProcessReceipt = function(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local data = PlayerData.get(player)
	if not data then return Enum.ProductPurchaseDecision.NotProcessedYet end

	if table.find(data.Recibos, info.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local product = productById(info.ProductId)
	if not product then
		warn("[Robux] Produto desconhecido:", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if product.moedas then
		data.Moedas += product.moedas
	end
	if product.kits then
		data.Kits += product.kits
	end
	if product.giros then
		data.GirosPremium += product.giros
	end
	table.insert(data.Recibos, info.PurchaseId)
	while #data.Recibos > MAX_RECIBOS do table.remove(data.Recibos, 1) end

	PlayerData.replicate(player)
	PlayerData.saveNow(player)
	Util.big(player, "💎 Obrigado! " .. product.nome .. " recebido!", 3)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

---------------------------------------------------------------- passes
local function applyVipTag(player: Player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not head or head:FindFirstChild("TagVIP") then return end
	local bb = Instance.new("BillboardGui")
	bb.Name = "TagVIP"
	bb.Size = UDim2.fromOffset(110, 32)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.MaxDistance = 80
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = "👑 VIP"
	t.TextColor3 = Color3.fromRGB(255, 210, 60)
	t.TextStrokeTransparency = 0
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.Parent = bb
	bb.Parent = head
end

local function grantPass(player: Player, pass)
	PlayerData.setPass(player, pass.id)
	if pass.id == "VIP" then
		local data = PlayerData.wait(player)
		if data then
			data.Armas.EspadaDourada = true
			data.Karts.Dourado = true
			data.Rastros.OuroVIP = true
			data.Pinturas.Ouro = true
			PlayerData.replicate(player)
		end
		applyVipTag(player)
	end
end

local function checkPasses(player: Player)
	for _, pass in Config.Robux.Passes do
		if pass.passId ~= 0 then
			local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.passId)
			if ok and owns then grantPass(player, pass) end
		end
	end
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(1)
		if PlayerData.hasPass(player, "VIP") then applyVipTag(player) end
	end)
	checkPasses(player)
end)
for _, p in Players:GetPlayers() do task.spawn(checkPasses, p) end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if not purchased then return end
	local pass = passById(passId)
	if pass then
		grantPass(player, pass)
		Util.big(player, "💎 " .. pass.nome .. " ativado! Obrigado!", 3)
	end
end)
