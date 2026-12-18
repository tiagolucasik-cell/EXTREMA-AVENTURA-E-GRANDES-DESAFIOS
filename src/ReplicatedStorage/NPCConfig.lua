-- Personagens do lobby: aparência, falas e opções de conversa
-- acao: "loja" (abre a aba), "fala" (responde com uma das falas), "fechar"
local N = {}

N.Lista = {
	Ze = {
		nome = "Zé Ferreiro",
		titulo = "⚔️ Armas & Melhorias",
		emoji = "🧔",
		cor = Color3.fromRGB(255, 170, 40),
		pele = Color3.fromRGB(204, 142, 105),
		roupa = Color3.fromRGB(110, 70, 40),
		calca = Color3.fromRGB(60, 50, 45),
		chapeu = "bandana",
		chamadas = { "Armas novinhas, saindo da forja! 🔥", "Zumbi não gosta de aço!", "Ei! Vem ver meu Martelo Trovão!" },
		saudacoes = {
			"E aí, guerreiro! Os zumbis tão cada vez mais fortes... precisa de uma arma melhor?",
			"Bem-vindo à minha forja! Tudo aqui foi testado em zumbi de verdade.",
		},
		opcoes = {
			{ texto = "⚔️ Ver armas", acao = "loja", aba = "Armas" },
			{ texto = "⬆️ Melhorias", acao = "loja", aba = "Melhorias" },
			{ texto = "🎒 Itens", acao = "loja", aba = "Itens" },
			{ texto = "💡 Alguma dica?", acao = "fala", falas = {
				"O Martelo e a Foice acertam TODOS em volta. Perfeito quando te cercam!",
				"A Lança de Gelo congela os zumbis. Ataca e recua, ataca e recua.",
				"A cada 5 ondas vem um CHEFE gigante. Leve Kits Médicos!",
				"Melhore a Força: ela vale pra todas as armas que você tiver.",
			} },
			{ texto = "👋 Tchau!", acao = "fechar" },
		},
	},
	Bia = {
		nome = "Bia Mecânica",
		titulo = "🔧 Garagem",
		emoji = "👩‍🔧",
		cor = Color3.fromRGB(70, 170, 255),
		pele = Color3.fromRGB(234, 184, 146),
		roupa = Color3.fromRGB(255, 120, 30),
		calca = Color3.fromRGB(40, 60, 110),
		chapeu = "bone",
		chamadas = { "Vrum vrum! 🏎️", "Pintura nova? É comigo!", "O Fórmula Z tá brilhando hoje..." },
		saudacoes = {
			"Opa, piloto! Bora deixar esse kart mais rápido?",
			"Chegou na melhor garagem da cidade! O que vai ser hoje?",
		},
		opcoes = {
			{ texto = "🏎️ Ver karts", acao = "loja", aba = "Karts" },
			{ texto = "🎨 Pinturas", acao = "loja", aba = "Pinturas" },
			{ texto = "⬆️ Motor e pneus", acao = "loja", aba = "Melhorias" },
			{ texto = "💡 Dicas de pilotagem", acao = "fala", falas = {
				"Passe nas faixas laranjas de TURBO! Elas te jogam pra frente.",
				"Pegue as moedas douradas da pista: elas voltam depois de uns segundos.",
				"Terminar em menos de 45 segundos dá bônus de moedas!",
				"Freie um pouquinho antes da curva e acelere na saída.",
			} },
			{ texto = "👋 Tchau!", acao = "fechar" },
		},
	},
	Brilho = {
		nome = "Madame Brilho",
		titulo = "💎 Loja VIP",
		emoji = "👸",
		cor = Color3.fromRGB(190, 90, 255),
		pele = Color3.fromRGB(160, 110, 80),
		roupa = Color3.fromRGB(120, 40, 180),
		calca = Color3.fromRGB(60, 20, 90),
		chapeu = "coroa",
		chamadas = { "Brilhe como ouro, querido! ✨", "Rastros lindos aqui!", "Um VIP de verdade tem estilo." },
		saudacoes = {
			"Ahh, um cliente de bom gosto! Rastros brilhantes e itens VIP, tudo aqui.",
			"Bem-vindo, bem-vindo! Que tal um pouco de brilho na sua vida?",
		},
		opcoes = {
			{ texto = "✨ Rastros", acao = "loja", aba = "Rastros" },
			{ texto = "💎 Ofertas especiais", acao = "loja", aba = "Robux" },
			{ texto = "👑 O que o VIP tem?", acao = "fala", falas = {
				"O VIP dá o Kart Dourado, a Espada Dourada, o Rastro de Ouro, a pintura Ouro e a coroa 👑 em cima da sua cabeça!",
			} },
			{ texto = "👋 Tchau!", acao = "fechar" },
		},
	},
	Leo = {
		nome = "Guia Leo",
		titulo = "📖 Ajuda",
		emoji = "🧑",
		cor = Color3.fromRGB(80, 220, 120),
		pele = Color3.fromRGB(255, 204, 153),
		roupa = Color3.fromRGB(40, 160, 90),
		calca = Color3.fromRGB(50, 50, 60),
		chapeu = "bone",
		chamadas = { "Primeira vez aqui? Fala comigo! 👋", "Precisa de ajuda?" },
		saudacoes = {
			"Bem-vindo ao EXTREMA AVENTURA E GRANDES DESAFIOS! Eu sou o Leo. Quer que eu explique como funciona?",
		},
		opcoes = {
			{ texto = "🎮 Como jogar?", acao = "fala", falas = {
				"Cada portal é um modo: Arena, Corrida, Naves, Futebol, Obby, Labirinto, Mansão e a Fuga do Presídio. Todos dão moedas!",
				"O Presídio é o mais difícil de todos. Leve itens da 🛒 LOJA, aba 🎒 Itens: café, poção, radar e fumaça!",
			} },
			{ texto = "💰 Como ganho moedas?", acao = "fala", falas = {
				"Matando zumbis, completando ondas, derrotando chefes, terminando corridas e pegando as moedas da pista!",
			} },
			{ texto = "🛒 Onde gasto?", acao = "fala", falas = {
				"Com o Zé (armas), a Bia (karts) e a Madame Brilho (rastros e VIP). Ou no botão 🛒 LOJA na tela!",
			} },
			{ texto = "👋 Valeu!", acao = "fechar" },
		},
	},
	Rex = {
		nome = "Sargento Rex",
		titulo = "🎖️ Treinador",
		emoji = "💂",
		cor = Color3.fromRGB(255, 80, 80),
		pele = Color3.fromRGB(124, 92, 70),
		roupa = Color3.fromRGB(80, 100, 60),
		calca = Color3.fromRGB(60, 75, 45),
		chapeu = "capacete",
		chamadas = { "SENTIDO, recruta!", "A horda não dorme!", "Quem chega na onda 10?" },
		saudacoes = {
			"RECRUTA! A arena está lotada de zumbis. Pronto pra lutar?",
		},
		opcoes = {
			{ texto = "🧟 Como sobreviver?", acao = "fala", falas = {
				"Use os PILARES pra não ser cercado. Zumbi burro tropeça em tudo!",
				"Entre uma onda e outra você recupera 30 de vida. Respira, recruta!",
				"Ficou apertado? A placa verde SAIR te tira da arena.",
			} },
			{ texto = "👑 E o chefe?", acao = "fala", falas = {
				"O chefe aparece a cada 5 ondas. Ele tem MUITA vida e bate forte. Use área e kits!",
			} },
			{ texto = "👋 Sim, senhor!", acao = "fechar" },
		},
	},
}

return N
