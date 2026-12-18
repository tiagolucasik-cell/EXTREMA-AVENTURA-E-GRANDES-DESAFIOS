-- Companheiro de terror: o personagem comprado na Loja Sombria segue o jogador
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local PlayerData = require(script.Parent.PlayerData)
local Personagens = require(script.Parent.PersonagensTerror)

local M = {}

function M.aplicar(player: Player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local velho = char:FindFirstChild("Companheiro")
	if velho then velho:Destroy() end
	local data = PlayerData.get(player)
	local def = data and Config.find(Config.Terror, data.Personagem)
	if not def then return end

	local model = Personagens.build(def.id, 0.75)
	model.Name = "Companheiro"
	local lado = CFrame.new(2.8, 2.2, 1.8)
	model:PivotTo(root.CFrame * lado)
	local w = Instance.new("Weld") -- o cliente anima o C0 (flutuar)
	w.Name = "Flutuar"
	w.Part0 = root
	w.Part1 = model.PrimaryPart
	w.C0 = lado
	w.Parent = model.PrimaryPart
	model.Parent = char
end

return M
