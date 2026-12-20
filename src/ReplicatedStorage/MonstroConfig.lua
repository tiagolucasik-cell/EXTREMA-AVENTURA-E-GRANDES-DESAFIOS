-- Monstros da Arena: números de cada zumbi e chefão, e em que onda cada um aparece
local M = {}

-- vida = base + porNivel * onda; desde = primeira onda; peso = chance no sorteio
M.Comuns = {
	comum = { vida = 75, porNivel = 22, vel = 10, velNivel = 1.2, velMax = 22, dano = 12, escala = 1, desde = 1, peso = 10 },
	corredor = { vida = 40, porNivel = 12, vel = 17, velNivel = 0.6, velMax = 25, dano = 9, escala = 0.9, desde = 2, peso = 4 },
	cuspidor = { vida = 50, porNivel = 16, vel = 10, velNivel = 0.5, velMax = 16, dano = 10, escala = 1, desde = 4, peso = 3, alcance = 30 },
	-- os fortões: aguentam muito golpe e não são empurrados
	coveiro = { vida = 150, porNivel = 32, vel = 10, velNivel = 0.4, velMax = 16, dano = 20, escala = 1.3, desde = 2, peso = 4, reach = 1.6, pesado = true, moedas = 6 },
	brutamontes = { vida = 240, porNivel = 48, vel = 8, velNivel = 0.3, velMax = 13, dano = 24, escala = 1.5, desde = 4, peso = 3, reach = 1.2, pesado = true, moedas = 10 },
	cavaleiro = { vida = 320, porNivel = 55, vel = 11, velNivel = 0.2, velMax = 15, dano = 30, escala = 1.45, desde = 8, peso = 3, reach = 2, pesado = true, moedas = 14 },
	explosivo = { vida = 50, porNivel = 15, vel = 12, velNivel = 0.6, velMax = 20, dano = 28, escala = 1.1, desde = 8, peso = 2, moedas = 4 },
	-- arco = flechas por tiro; alcance = de onde atira; recarga = segundos entre tiros
	arqueiro = { vida = 45, porNivel = 12, vel = 11, velNivel = 0.3, velMax = 16, dano = 10, escala = 1, desde = 1, peso = 8, arco = 1, alcance = 48, recarga = 3.4, moedas = 2 },
	arqueiroElite = { vida = 110, porNivel = 20, vel = 12, velNivel = 0.2, velMax = 16, dano = 13, escala = 1.2, desde = 9, peso = 4, arco = 3, alcance = 55, recarga = 4, moedas = 8 },
	-- atravessa as criptas; some e reaparece atrás do jogador (recarga = segundos entre sustos)
	fantasma = { vida = 55, porNivel = 15, vel = 12, velNivel = 0.4, velMax = 18, dano = 14, escala = 1.1, desde = 2, peso = 6, fantasma = true, recarga = 6, moedas = 4 },
	-- cabeça de abóbora: voa por cima de tudo e dá um mergulho em linha reta
	abobora = { vida = 40, porNivel = 12, vel = 14, velNivel = 0.4, velMax = 20, dano = 12, escala = 1, desde = 1, peso = 7, flutua = 1.4, recarga = 4.5, moedas = 3 },
	-- só aparece chamada pela rainha
	aranhinha = { vida = 30, porNivel = 8, vel = 18, velNivel = 0.2, velMax = 23, dano = 7, escala = 0.8, peso = 0 },
	esqueleto = { vida = 60, porNivel = 14, vel = 14, velNivel = 0.3, velMax = 20, dano = 12, escala = 1, desde = 1, peso = 6 },
}
M.MAX_ARQUEIROS = 6 -- vivos ao mesmo tempo: as armas do jogador são de perto

-- recarga = segundos entre poderes (cai 30% quando entra em fúria, abaixo de 35% da vida)
M.Chefes = {
	reiAbobora = { nome = "REI ABÓBORA", icone = "🎃", vida = 350, porNivel = 55, vel = 12, dano = 20, escala = 2, reach = 2.4, moedas = 45, recarga = 4.2,
		cor = Color3.fromRGB(255, 130, 20), poderes = { "bombas", "aboboras", "choque", "bombas" } },
	esqueletoGeneral = { nome = "GENERAL CAVEIRA", icone = "🏹", vida = 1100, porNivel = 110, vel = 11, dano = 24, escala = 2.2, reach = 2.4, moedas = 170, recarga = 3.8,
		cor = Color3.fromRGB(255, 130, 40), poderes = { "leque", "chuva", "esqueletos", "leque" } },
	acougueiro = { nome = "AÇOUGUEIRO", icone = "🔪", vida = 500, porNivel = 70, vel = 13, dano = 26, escala = 1.9, reach = 2.2, moedas = 60, recarga = 4.5,
		cor = Color3.fromRGB(255, 70, 60), poderes = { "cutelos", "gancho" } },
	rei = { nome = "REI ZUMBI", icone = "👑", vida = 600, porNivel = 120, vel = 12.5, dano = 30, escala = 2.2, reach = 2.5, moedas = 90, recarga = 5,
		cor = Color3.fromRGB(255, 200, 60), poderes = { "salto", "reforcos", "salto" } },
	aranha = { nome = "RAINHA ARANHA", icone = "🕷️", vida = 900, porNivel = 100, vel = 14, dano = 24, escala = 1.7, reach = 3.5, moedas = 130, recarga = 4.5,
		cor = Color3.fromRGB(190, 90, 255), poderes = { "teia", "ovos", "salto", "teia" } },
	seu67 = { nome = "SEU 67", icone = "👴", vida = 6700, porNivel = 400, vel = 13, dano = 30, escala = 2.8, reach = 3.5, moedas = 670, recarga = 6.7,
		cor = Color3.fromRGB(30, 255, 200), poderes = { "choque" } },
	necromante = { nome = "NECROMANTE", icone = "💀", vida = 3500, porNivel = 250, vel = 10, dano = 24, escala = 2, reach = 2.2, moedas = 350, recarga = 4,
		cor = Color3.fromRGB(120, 255, 90), poderes = { "caveiras", "esqueletos", "sumir", "caveiras" } },
	robo42 = { nome = "ROBÔ 42", icone = "🤖", vida = 4200, porNivel = 300, vel = 15, dano = 30, escala = 2.1, reach = 2.5, moedas = 420, recarga = 4.2,
		cor = Color3.fromRGB(255, 170, 0), poderes = { "investida", "misseis" } },
	golem = { nome = "GOLEM DE LAVA", icone = "🌋", vida = 5000, porNivel = 300, vel = 10, dano = 38, escala = 2.7, reach = 3.5, moedas = 560, recarga = 4.8,
		cor = Color3.fromRGB(255, 110, 20), poderes = { "rocha", "fissura" } },
	tita = { nome = "TITÃ DO APOCALIPSE", icone = "☠️", vida = 9000, porNivel = 500, vel = 13, dano = 45, escala = 3.4, reach = 5, moedas = 1200, recarga = 4.2,
		cor = Color3.fromRGB(255, 40, 40), poderes = { "salto", "fissura", "reforcos", "choque", "rocha" } },
}

M.PorOnda = {
	[2] = { "reiAbobora" }, [3] = { "acougueiro" }, [5] = { "rei" }, [7] = { "aranha" }, [8] = { "esqueletoGeneral" }, [10] = { "seu67" }, [13] = { "necromante" },
	[15] = { "robo42" }, [17] = { "golem" }, [20] = { "seu67", "robo42" }, [25] = { "tita" },
}

-- depois da 25: duplas sorteadas nas ondas terminadas em 3, 5 e 7; nas terminadas em 0, o 67 e o 42 trazem mais um
function M.chefesDaOnda(onda)
	if M.PorOnda[onda] then return M.PorOnda[onda] end
	if onda < 23 then return {} end
	local op = { "acougueiro", "rei", "aranha", "necromante", "golem", "tita", "reiAbobora", "esqueletoGeneral" }
	local a = table.remove(op, math.random(#op))
	if onda % 10 == 0 then return { "seu67", "robo42", a } end
	if table.find({ 3, 5, 7 }, onda % 10) then return { a, op[math.random(#op)] } end
	return {}
end

function M.sortear(onda)
	local total = 0
	for _, d in M.Comuns do
		if d.desde and onda >= d.desde then total += d.peso end
	end
	local n = math.random() * total
	for tipo, d in M.Comuns do
		if d.desde and onda >= d.desde then
			n -= d.peso
			if n <= 0 then return tipo end
		end
	end
	return "comum"
end

return M
