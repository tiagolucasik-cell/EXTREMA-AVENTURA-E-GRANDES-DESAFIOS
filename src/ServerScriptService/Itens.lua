-- ITENS DE FUGA: café, poção invisível, radar e bomba de fumaça (Presídio, Labirinto e Mansão).
-- Quem persegue o jogador consulta M.invisivel(player) e M.tonto(posicao).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Config = require(ReplicatedStorage:WaitForChild("ShopConfig"))
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Util)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Itens")

local M = {}
local MODOS = { Presidio = true, Labirinto = true, Terror = true }
local RAIO_FUMACA = 22
local fumacas = {} -- { pos, ate }
local efeitos = {} -- [player] = { [id] = { ate, char, desfaz } }

function M.invisivel(player) return player:GetAttribute("Invisivel") == true end

function M.tonto(pos) -- está dentro de uma nuvem de fumaça?
	for _, f in fumacas do
		local d = pos - f.pos
		if math.abs(d.Y) < 8 and (d * Vector3.new(1, 0, 1)).Magnitude < RAIO_FUMACA then return true end
	end
	return false
end

local function podeUsar(player)
	local modo = player:GetAttribute("Modo")
	return MODOS[modo] == true and (modo ~= "Presidio" or player:GetAttribute("PresidioEtapa") == 1)
end

-- cada efeito devolve a função que o desfaz (ou nil)
local APLICAR = {}
function APLICAR.Cafe(player, hum)
	local normal = game.StarterPlayer.CharacterWalkSpeed
	hum.WalkSpeed = normal * 1.35
	return function()
		if player:GetAttribute("Modo") ~= "Futebol" then hum.WalkSpeed = normal end
	end
end
function APLICAR.Invisivel(player, hum)
	local antes = {}
	for _, d in hum.Parent:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Decal")) and d.Transparency < 0.75 then
			antes[d] = d.Transparency
			d.Transparency = 0.75
		end
	end
	player:SetAttribute("Invisivel", true)
	return function()
		player:SetAttribute("Invisivel", false)
		for d, t in antes do d.Transparency = t end
	end
end
function APLICAR.Radar() end -- só visual: o cliente mostra
function APLICAR.Fumaca(_, _, root, dur)
	local f = { pos = root.Position }
	table.insert(fumacas, f)
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size = "Fumaca", Enum.PartType.Ball, Vector3.one * RAIO_FUMACA * 2
	p.Position, p.Color, p.Transparency, p.Material = root.Position, Color3.fromRGB(205, 210, 225), 0.8, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	local fumo = Instance.new("Smoke")
	fumo.Size, fumo.Opacity, fumo.RiseVelocity = 12, 0.35, 2
	fumo.Parent = p
	p.Parent = workspace
	Debris:AddItem(p, dur)
	task.delay(dur, function() table.remove(fumacas, table.find(fumacas, f)) end)
end

local function terminar(player, id)
	local e = efeitos[player] and efeitos[player][id]
	if not e then return end
	efeitos[player][id] = nil
	player:SetAttribute("Item_" .. id, nil)
	if e.desfaz then e.desfaz() end
end

function M.usar(player, id)
	local def = type(id) == "string" and Config.find(Config.Itens, id)
	local data = PlayerData.get(player)
	if not def or not data or not podeUsar(player) then return end
	local hum, root = Util.alive(player)
	if not hum then return end
	efeitos[player] = efeitos[player] or {}
	if efeitos[player][id] or (data.Itens[id] or 0) <= 0 then return end
	data.Itens[id] -= 1
	PlayerData.replicate(player)
	efeitos[player][id] = { ate = os.clock() + def.dur, char = player.Character, desfaz = APLICAR[id](player, hum, root, def.dur) }
	player:SetAttribute("Item_" .. id, workspace:GetServerTimeNow() + def.dur)
	Util.big(player, def.nome .. "!", 1)
end
remote.OnServerEvent:Connect(M.usar)

task.spawn(function()
	while true do
		task.wait(0.1)
		for player, lista in efeitos do
			for id, e in lista do
				if os.clock() > e.ate or player.Character ~= e.char or not podeUsar(player) then terminar(player, id) end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) efeitos[p] = nil end)

return M
