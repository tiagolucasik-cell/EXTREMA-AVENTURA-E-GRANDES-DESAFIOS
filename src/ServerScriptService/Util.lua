-- Funções compartilhadas pelos modos de jogo
local Players = game:GetService("Players")

local Util = {}

Util.LOBBY_CF = CFrame.new(0, 4, 20)

-- Só deixa jogar quando o jogador terminou de carregar (inclui anúncio pré-roll no mobile)
function Util.isReady(player: Player): boolean
	return player.Presence == Enum.PlayerPresence.Connected
end

-- A partir de uma peça tocada, devolve jogador e humanoid vivos (ou nil)
function Util.fromHit(hit: BasePart)
	local model = hit:FindFirstAncestorOfClass("Model")
	if not model then return nil end
	local player = Players:GetPlayerFromCharacter(model)
	if not player then return nil end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return player, hum, model
end

function Util.alive(player: Player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then
		return hum, root
	end
	return nil
end

function Util.teleport(player: Player, cf: CFrame)
	local char = player.Character
	if char then
		char:PivotTo(cf)
	end
end

-- Volta ao lobby depois de sair de um veículo. O cliente ainda está sentado por um instante e devolve o corpo
-- para o lugar antigo; por isso só termina quando o jogador fica 1 segundo seguido no lobby.
function Util.voltarLobby(player: Player)
	task.spawn(function()
		local inicio = os.clock()
		local chegou = nil
		while os.clock() - inicio < 6 do
			if not player.Parent or player:GetAttribute("Modo") ~= "Lobby" then return end
			local hum, root = Util.alive(player)
			if not hum then return end
			if hum.SeatPart then
				hum.Sit = false
				chegou = nil
			elseif (root.Position - Util.LOBBY_CF.Position).Magnitude > 60 then
				Util.teleport(player, Util.LOBBY_CF)
				chegou = nil
			else
				chegou = chegou or os.clock()
				if os.clock() - chegou > 1 then return end
			end
			task.wait()
		end
	end)
end

-- Texto grande no centro da tela por alguns segundos
function Util.big(player: Player, text: string, duration: number?)
	player:SetAttribute("Big", text)
	if duration then
		task.delay(duration, function()
			if player.Parent and player:GetAttribute("Big") == text then
				player:SetAttribute("Big", "")
			end
		end)
	end
end

function Util.formatTime(t: number): string
	local m = math.floor(t / 60)
	local s = t - m * 60
	return string.format("%d:%05.2f", m, s)
end

return Util
