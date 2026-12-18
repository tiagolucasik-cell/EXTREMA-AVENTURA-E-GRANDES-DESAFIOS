-- Estado inicial de cada jogador (o placar e o perfil ficam no módulo PlayerData)
local Players = game:GetService("Players")
local PlayerData = require(script.Parent.PlayerData)
local Companheiros = require(script.Parent.Companheiros)

local function setup(player: Player)
	player:SetAttribute("Modo", "Lobby")
	player:SetAttribute("Big", "")
	player:SetAttribute("Hud", "")

	local function onCharacter()
		-- ao renascer, o jogador sempre volta ao lobby
		player:SetAttribute("Modo", "Lobby")
		PlayerData.wait(player)
		task.wait(0.5)
		PlayerData.applyTrail(player)
		Companheiros.aplicar(player)
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter) end
end

-- o cliente avisa quando terminou de ver a história
game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Historia").OnServerEvent:Connect(function(player)
	local data = PlayerData.get(player)
	if data and not data.HistoriaVista then
		data.HistoriaVista = true
		PlayerData.replicate(player)
	end
end)

Players.PlayerAdded:Connect(setup)
for _, p in Players:GetPlayers() do
	setup(p)
end
