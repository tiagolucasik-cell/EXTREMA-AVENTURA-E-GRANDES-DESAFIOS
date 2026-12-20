-- Estado da Mansão dividido entre os scripts: TerrorManager (dono), carro, elevador, esgoto, monstros, armadilhas e biblioteca.
-- O TerrorManager preenche: barulho, fugiu, tem, consumir, precisa, arrombar. O MansaoArmadilhas preenche: armar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Util = require(script.Parent.Util)
local susto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Susto")
local E = {
	energia = false, -- fusível colocado: liga túnel e elevador
	aoRodada = {}, -- funções (pastaDinamico) chamadas quando começa uma rodada
	aoSair = {}, -- funções (player) chamadas quando alguém deixa a mansão
	hud = {}, -- funções (player) -> texto extra do placar
	invul = {}, -- [player] = até quando nada tira coração dele (vale para todos os perigos)
}

-- tira 1 coração; devolve false se o jogador ainda está protegido do golpe anterior
function E.ferir(player, tipo, frase)
	local agora = os.clock()
	if agora < (E.invul[player] or 0) or player:GetAttribute("Modo") ~= "Terror" then return false end
	E.invul[player] = agora + 4.5
	local vidas = (player:GetAttribute("VidasTerror") or 3) - 1
	player:SetAttribute("MonstroTipo", tipo)
	player:SetAttribute("VidasTerror", vidas)
	if vidas > 0 then
		susto:FireClient(player, tipo, true)
		Util.big(player, frase .. (vidas == 1 and " ÚLTIMO CORAÇÃO!" or " Restam " .. vidas .. " corações"), 2)
	end
	return true
end
return E
