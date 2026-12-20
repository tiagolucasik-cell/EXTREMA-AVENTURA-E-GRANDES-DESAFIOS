-- Catálogo da loja (compartilhado entre servidor e cliente)
local C = {}

-- vip = true: exige o Passe VIP (Robux)
C.Armas = {
	{ id = "Espada", nome = "Espada", preco = 0, dano = 35, alcance = 9, recarga = 0.45, empurrao = 40,
		desc = "Equilibrada. A arma de todo iniciante." },
	{ id = "Machado", nome = "Machado de Guerra", preco = 150, dano = 65, alcance = 9, recarga = 0.75, empurrao = 60,
		desc = "Lento, mas cada golpe dói muito." },
	{ id = "Katana", nome = "Katana Laser", preco = 400, dano = 42, alcance = 12, recarga = 0.28, empurrao = 30,
		desc = "Rapidíssima e com longo alcance." },
	{ id = "Martelo", nome = "Martelo Trovão", preco = 900, dano = 75, alcance = 14, recarga = 0.85, empurrao = 90, area = true,
		desc = "Acerta TODOS os zumbis ao redor." },
	{ id = "Foice", nome = "Foice Sombria", preco = 1600, dano = 95, alcance = 13, recarga = 0.6, empurrao = 50, area = true, rouboVida = 4,
		desc = "Área + cada acerto recupera sua vida." },
	{ id = "Lanca", nome = "Lança de Gelo", preco = 2400, dano = 70, alcance = 17, recarga = 0.4, empurrao = 20, congela = true,
		desc = "Alcance enorme e CONGELA os zumbis." },
	{ id = "EspadaDourada", nome = "Espada Dourada", preco = 0, vip = true, dano = 85, alcance = 13, recarga = 0.32, empurrao = 60, area = true,
		desc = "Exclusiva VIP. Rápida, forte e em área." },
}

C.Karts = {
	{ id = "Padrao", nome = "Kart Clássico", preco = 0, estilo = "classico", vel = 85, acel = 45, curva = 2.2, cor = Color3.fromRGB(255, 200, 40),
		desc = "O clássico de todo piloto." },
	{ id = "Turbo", nome = "Kart Turbo", preco = 300, estilo = "turbo", vel = 100, acel = 60, curva = 2.4, cor = Color3.fromRGB(230, 50, 50),
		desc = "Faixas de corrida e mais potência." },
	{ id = "Monstro", nome = "Mini Monstro", preco = 650, estilo = "monstro", vel = 95, acel = 75, curva = 2.6, cor = Color3.fromRGB(60, 160, 60),
		desc = "Rodas gigantes e arrancada brutal." },
	{ id = "Foguete", nome = "Kart Foguete", preco = 1000, estilo = "foguete", vel = 120, acel = 80, curva = 2.7, cor = Color3.fromRGB(150, 60, 255), neon = true,
		desc = "Brilha no escuro e solta fogo." },
	{ id = "F1", nome = "Fórmula Z", preco = 2500, estilo = "f1", vel = 135, acel = 90, curva = 3.0, cor = Color3.fromRGB(240, 240, 245),
		desc = "Carro de Fórmula. Faz curva como nenhum outro." },
	{ id = "Policia", nome = "Viatura Turbo", preco = 1800, estilo = "turbo", vel = 126, acel = 92, curva = 2.8, cor = Color3.fromRGB(35, 75, 190),
		desc = "Recuperada na Fuga do Presídio. Não conte a ninguém!" },
	{ id = "Vulcao", nome = "Monstro Vulcão", preco = 4500, estilo = "monstro", vel = 138, acel = 100, curva = 2.9, cor = Color3.fromRGB(255, 80, 20), neon = true,
		desc = "Rodas gigantes, lataria de lava. O topo da loja." },
	{ id = "Bicicleta", nome = "🚲 Bicicleta BMX", preco = 250, estilo = "bicicleta", vel = 90, acel = 85, curva = 3.0, salto = 1.3, cor = Color3.fromRGB(0, 190, 170),
		desc = "Leve e ágil. Pula alto e o turbo da manobra dura mais." },
	{ id = "Skate", nome = "🛹 Skate Radical", preco = 500, estilo = "skate", vel = 96, acel = 78, curva = 2.9, salto = 1.5, cor = Color3.fromRGB(255, 90, 40),
		desc = "Em pé na prancha! O melhor para rampas e manobras." },
	{ id = "SkateNeon", nome = "🛹 Skate Voador", preco = 3000, estilo = "skate", vel = 128, acel = 95, curva = 3.1, salto = 1.6, cor = Color3.fromRGB(0, 230, 255), neon = true,
		desc = "Prancha neon do futuro. Salto gigante." },
	{ id = "Dourado", nome = "Kart Dourado", preco = 0, vip = true, estilo = "vip", vel = 140, acel = 95, curva = 3.1, cor = Color3.fromRGB(255, 200, 50),
		desc = "Exclusivo VIP. Ouro puro, coroa e chamas." },
}

C.Pinturas = {
	{ id = "Original", nome = "Cor Original", preco = 0 },
	{ id = "Vermelho", nome = "Vermelho Fogo", preco = 50, cor = Color3.fromRGB(220, 30, 30) },
	{ id = "Azul", nome = "Azul Royal", preco = 50, cor = Color3.fromRGB(30, 80, 220) },
	{ id = "Verde", nome = "Verde Limão", preco = 50, cor = Color3.fromRGB(120, 230, 40) },
	{ id = "Laranja", nome = "Laranja Turbo", preco = 50, cor = Color3.fromRGB(255, 130, 20) },
	{ id = "Rosa", nome = "Rosa Chiclete", preco = 80, cor = Color3.fromRGB(255, 110, 180) },
	{ id = "Preto", nome = "Preto Fosco", preco = 100, cor = Color3.fromRGB(25, 25, 28) },
	{ id = "Branco", nome = "Branco Pérola", preco = 100, cor = Color3.fromRGB(245, 245, 250) },
	{ id = "Roxo", nome = "Roxo Galáxia", preco = 150, cor = Color3.fromRGB(100, 40, 180) },
	{ id = "CianoNeon", nome = "Ciano Neon", preco = 300, cor = Color3.fromRGB(0, 230, 255), neon = true },
	{ id = "RosaNeon", nome = "Rosa Neon", preco = 300, cor = Color3.fromRGB(255, 40, 200), neon = true },
	{ id = "Presidiario", nome = "Laranja Presidiário", preco = 200, cor = Color3.fromRGB(230, 110, 20) },
	{ id = "VerdeNeon", nome = "Verde Radioativo", preco = 350, cor = Color3.fromRGB(80, 255, 60), neon = true },
	{ id = "Cromado", nome = "Cromado", preco = 500, cor = Color3.fromRGB(200, 205, 215) },
	{ id = "Ouro", nome = "Ouro VIP", preco = 0, vip = true, cor = Color3.fromRGB(255, 200, 50), metal = true },
}

C.Rastros = {
	{ id = "Fogo", nome = "Rastro de Fogo", preco = 200, cores = { Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 60, 0) } },
	{ id = "Gelo", nome = "Rastro de Gelo", preco = 250, cores = { Color3.fromRGB(220, 250, 255), Color3.fromRGB(60, 160, 255) } },
	{ id = "Toxico", nome = "Rastro Tóxico", preco = 350, cores = { Color3.fromRGB(180, 255, 80), Color3.fromRGB(40, 120, 20) } },
	{ id = "ArcoIris", nome = "Rastro Arco-íris", preco = 600, arcoiris = true, cores = { Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 0, 255) } },
	{ id = "Galaxia", nome = "Rastro Galáxia", preco = 900, cores = { Color3.fromRGB(255, 120, 255), Color3.fromRGB(40, 0, 120) } },
	{ id = "Sombrio", nome = "Rastro Sombrio", preco = 1200, cores = { Color3.fromRGB(150, 0, 40), Color3.fromRGB(10, 0, 20) } },
	{ id = "Sirene", nome = "Rastro Sirene", preco = 1500, cores = { Color3.fromRGB(255, 30, 40), Color3.fromRGB(30, 80, 255) } },
	{ id = "OuroVIP", nome = "Rastro de Ouro", preco = 0, vip = true, cores = { Color3.fromRGB(255, 250, 200), Color3.fromRGB(255, 180, 0) } },
}

-- ===== LOJA SOMBRIA: personagens de terror que seguem você =====
-- bonus: moedas extras na Mansão e nos eventos de terror | furtivo: distância em que o 67 te percebe
C.Terror = {
	{ id = "Fantasminha", nome = "👻 Fantasminha Tímido", preco = 400, bonus = 0.10, furtivo = 1, cor = Color3.fromRGB(210, 225, 255), desc = "Pequeno, quietinho e meio transparente." },
	{ id = "Abobora", nome = "🎃 Abóbora Zangada", preco = 1200, bonus = 0.20, furtivo = 1, cor = Color3.fromRGB(240, 120, 20), desc = "Ninguém sabe por que ela está brava." },
	{ id = "Olho", nome = "👁️ Olho Voador", preco = 3000, bonus = 0.25, furtivo = 0.9, cor = Color3.fromRGB(220, 20, 40), desc = "Vigia a mansão enquanto você procura itens." },
	{ id = "Bruxinha", nome = "🧙 Bruxinha Maluca", preco = 7000, bonus = 0.35, furtivo = 0.85, cor = Color3.fromRGB(150, 60, 220), desc = "Voa de vassoura e some nas sombras." },
	{ id = "Formiguinha", nome = "🐜 Formiguinha-Cobra", preco = 15000, bonus = 0.50, furtivo = 0.8, cor = Color3.fromRGB(150, 40, 20), desc = "Filhote do túnel. Tem dentes de gente!" },
	{ id = "Sombra67", nome = "🖤 Sombra do 67", preco = 40000, bonus = 1, furtivo = 0.65, cor = Color3.fromRGB(255, 0, 40), desc = "O 67 acha que você é parente dele." },
}

C.Melhorias = {
	{ id = "Vida", nome = "Vida Máxima", desc = "+20 de vida na arena por nível", max = 5, precoBase = 100 },
	{ id = "Dano", nome = "Força", desc = "+12% de dano por nível", max = 5, precoBase = 120 },
	{ id = "Motor", nome = "Motor", desc = "+6 de velocidade máxima do kart por nível", max = 5, precoBase = 100 },
	{ id = "Pneus", nome = "Pneus", desc = "Curva e aceleração melhores por nível", max = 5, precoBase = 80 },
	{ id = "Blindagem", nome = "Blindagem", desc = "+20 de vida do kart por nível", max = 5, precoBase = 120 },
}

-- ===== ARMAS DOS KARTS ===== (valem na corrida e na Arena de Destruição; a mira é automática para a frente)
C.ArmaNivelMax = 10
C.ArmasKart = {
	{ id = "Metralhadora", nome = "🔫 Metralhadora", preco = 0, precoNivel = 60, dano = 4, recarga = 0.18, alcance = 150, cor = Color3.fromRGB(255, 220, 90),
		desc = "Tiro rápido e constante. A primeira arma de todos." },
	{ id = "Serra", nome = "🪚 Serra Giratória", preco = 500, precoNivel = 90, dano = 11, recarga = 0.25, alcance = 17, volta = true, cor = Color3.fromRGB(210, 215, 225),
		desc = "Corta quem chegar perto, por todos os lados." },
	{ id = "Plasma", nome = "🔵 Canhão de Plasma", preco = 900, precoNivel = 120, dano = 18, recarga = 0.7, alcance = 180, cor = Color3.fromRGB(70, 170, 255),
		desc = "Bolas de energia fortes e de longo alcance." },
	{ id = "Foguetes", nome = "🚀 Lança-Foguetes", preco = 2000, precoNivel = 200, dano = 36, recarga = 2, alcance = 260, missil = true, cor = Color3.fromRGB(255, 110, 40),
		desc = "Foguete que persegue o alvo e explode em área." },
	{ id = "Raio", nome = "⚡ Raio Elétrico", preco = 4000, precoNivel = 300, dano = 13, recarga = 0.5, alcance = 120, corrente = 3, cor = Color3.fromRGB(190, 120, 255),
		desc = "Pula de um inimigo para outro, até 3 de uma vez." },
}
function C.danoArma(def, nivel) return def.dano * (1 + 0.15 * (nivel - 1)) end
function C.precoArma(def, nivel) return def.precoNivel * nivel end -- preço para passar do nível atual ao próximo

C.Kit = { id = "Kit", nome = "Kit Médico", preco = 40, cura = 50, max = 10,
	desc = "Cura 50 de vida na arena. Leve até 10." }

-- Itens de fuga: usados na barra da tela, no Presídio, no Labirinto e na Mansão (efeitos no módulo Itens)
C.Itens = {
	{ id = "Cafe", nome = "☕ Café Turbo", icone = "☕", preco = 60, max = 5, dur = 8, cor = Color3.fromRGB(200, 130, 60), desc = "Corra 35% mais rápido por 8 segundos." },
	{ id = "Invisivel", nome = "🧪 Poção Invisível", icone = "🧪", preco = 150, max = 3, dur = 8, cor = Color3.fromRGB(120, 200, 255), desc = "Guardas e monstros não te veem por 8 segundos." },
	{ id = "Radar", nome = "📡 Radar", icone = "📡", preco = 100, max = 5, dur = 12, cor = Color3.fromRGB(90, 255, 130), desc = "Mostra perigos e tesouros através das paredes por 12 s." },
	{ id = "Fumaca", nome = "💨 Bomba de Fumaça", icone = "💨", preco = 200, max = 3, dur = 6, cor = Color3.fromRGB(200, 205, 220), desc = "Paralisa guardas e monstros perto de você por 6 s." },
}

-- ===== ROBUX =====
-- Os IDs são preenchidos depois de publicar o jogo e criar os produtos no Creator Dashboard.
-- Enquanto o ID for 0, o botão mostra "em breve".
C.Robux = {
	Produtos = {
		{ id = "Moedas1", nome = "Punhado de Moedas", moedas = 500, robux = 25, productId = 0 },
		{ id = "Moedas2", nome = "Saco de Moedas", moedas = 2000, robux = 79, productId = 0, tag = "POPULAR" },
		{ id = "Moedas3", nome = "Baú de Moedas", moedas = 6000, robux = 199, productId = 0, tag = "MELHOR VALOR" },
		{ id = "Kits5", nome = "Pacote 5 Kits Médicos", kits = 5, robux = 15, productId = 0 },
		{ id = "Giro1", nome = "1 Giro da Roleta Premium", giros = 1, robux = 25, productId = 0 }, -- vendido só na janela da roleta
	},
	Passes = {
		{ id = "DobroMoedas", nome = "2x Moedas", robux = 199, passId = 0,
			desc = "Ganhe o DOBRO de moedas em tudo, para sempre!" },
		{ id = "VIP", nome = "VIP", robux = 299, passId = 0,
			desc = "Kart Dourado, Espada Dourada, Rastro de Ouro, pintura Ouro e tag VIP." },
	},
}

-- ===== ROLETAS ===== (as chances aparecem na tela e precisam somar 100)
C.Roletas = {
	Gratis = {
		nome = "🎡 Grátis", titulo = "🎡 ROLETA GRÁTIS", espera = 4 * 3600, -- um giro a cada 4 horas
		premios = {
			{ nome = "50 moedas", moedas = 50, chance = 30 },
			{ nome = "1000 moedas", moedas = 1000, chance = 4.5 },
			{ nome = "100 moedas", moedas = 100, chance = 28 },
			{ nome = "1 Kit Médico", kits = 1, chance = 8 },
			{ nome = "200 moedas", moedas = 200, chance = 18 },
			{ nome = "👻 Fantasminha", personagem = "Fantasminha", chance = 1.5 },
			{ nome = "400 moedas", moedas = 400, chance = 10 },
		},
	},
	Premium = {
		nome = "💎 Premium", titulo = "💎 ROLETA PREMIUM",
		premios = {
			{ nome = "1000 moedas", moedas = 1000, chance = 34 },
			{ nome = "🧙 Bruxinha Maluca", personagem = "Bruxinha", chance = 0.8 },
			{ nome = "2000 moedas", moedas = 2000, chance = 26 },
			{ nome = "20000 moedas", moedas = 20000, chance = 2 },
			{ nome = "4000 moedas", moedas = 4000, chance = 16 },
			{ nome = "🎃 Abóbora Zangada", personagem = "Abobora", chance = 3 },
			{ nome = "5 Kits Médicos", kits = 5, chance = 10 },
			{ nome = "🖤 Sombra do 67", personagem = "Sombra67", chance = 0.2 },
			{ nome = "8000 moedas", moedas = 8000, chance = 8 },
		},
	},
}

C.Recompensas = {
	abate = 5,
	ondaPorNivel = 10,
	corrida = { 400, 300, 220, 170, 130, 100, 80, 60 }, -- por posição de chegada
	recorde = 100,
	destruicao = { 350, 250, 190, 140, 110, 90, 70, 60 }, -- por posição na Arena de Destruição
	destruido = 20, -- por kart destruído
	moedaPista = 3,
}

function C.precoMelhoria(def, nivelAtual: number): number
	return def.precoBase * (nivelAtual + 1)
end

function C.find(list, id)
	for _, item in list do
		if item.id == id then return item end
	end
	return nil
end

function C.perfilPadrao()
	return {
		Moedas = 0,
		Abates = 0,
		MelhorOnda = 0,
		RecordeVolta = nil,
		Armas = { Espada = true },
		Karts = { Padrao = true },
		Pinturas = { Original = true },
		Rastros = {},
		Melhorias = { Vida = 0, Dano = 0, Motor = 0, Pneus = 0, Blindagem = 0 },
		ArmasKart = { Metralhadora = 1 }, -- [arma do kart] = nível
		ArmaKart = "Metralhadora",
		RecordeF1 = nil, -- melhor volta no Grande Circuito
		KartsDestruidos = 0,
		Kits = 0,
		Itens = { Cafe = 1, Invisivel = 1, Radar = 1, Fumaca = 1 }, -- um de cada para experimentar
		Arma = "Espada",
		Kart = "Padrao",
		Pintura = "Original",
		Rastro = "",
		Terror = {}, -- personagens de terror comprados
		Personagem = "",
		NavesVitorias = 0,
		RoletaEm = 0, -- horário (os.time) do próximo giro grátis
		GirosGratis = 0,
		GirosPremium = 0,
		Codigos = {}, -- códigos já usados
		Recibos = {},
		Mascotes = {}, -- ["slot"] = id do mascote
		CasaNivel = 1, -- evolução da casa (MascoteConfig.Casas)
		HistoriaVista = false,
		Seu67Derrotado = 0,
		Fugas = 0,
	}
end

return C
