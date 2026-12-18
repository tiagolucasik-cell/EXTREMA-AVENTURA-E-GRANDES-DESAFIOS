-- LANCHINHOS MALUCOS: doces, salgados e bebidas com vida própria (personagens originais).
-- Compre na esteira com moedas; cada um gera moedas por segundo na sua casa.
local M = {}

M.Raridades = {
	Comum = { cor = Color3.fromRGB(200, 200, 200), ordem = 1 },
	Raro = { cor = Color3.fromRGB(80, 170, 255), ordem = 2 },
	["Épico"] = { cor = Color3.fromRGB(190, 90, 255), ordem = 3 },
	["Lendário"] = { cor = Color3.fromRGB(255, 190, 40), ordem = 4 },
	["Mítico"] = { cor = Color3.fromRGB(255, 60, 90), ordem = 5 },
	Secreto = { cor = Color3.fromRGB(30, 255, 200), ordem = 6 },
}

M.Categorias = {
	Doce = { icone = "🍬", cor = Color3.fromRGB(255, 130, 200) },
	Salgado = { icone = "🥟", cor = Color3.fromRGB(255, 170, 60) },
	Bebida = { icone = "🥤", cor = Color3.fromRGB(80, 200, 255) },
}

-- Mutações: aparecem por sorte na esteira e multiplicam preço e renda
M.Mutacoes = {
	{ id = "Dourado", nome = "⭐ Dourado", mult = 2, chance = 0.06 },
	{ id = "Diamante", nome = "💎 Diamante", mult = 3, chance = 0.02 },
	{ id = "ArcoIris", nome = "🌈 Arco-íris", mult = 5, chance = 0.007 },
}

M.COMBO_BONUS = 1.25 -- ter 1 doce + 1 salgado + 1 bebida em casa

-- forma: gota | pastel | bola | pudim | copo | lata | coco | fatia | burger | churros | bolo | tigela | triangulo | bloco
M.Lista = {
	-- ===== SALGADOS =====
	{ id = "Coxinha", nome = "Coxinha Saltitante", cat = "Salgado", raridade = "Comum", preco = 50, renda = 1, chance = 220,
		forma = "gota", cor = Color3.fromRGB(225, 140, 55), acessorio = "nenhum", escala = 1 },
	{ id = "Pastel", nome = "Pastel Pirata", cat = "Salgado", raridade = "Comum", preco = 90, renda = 2, chance = 180,
		forma = "pastel", cor = Color3.fromRGB(240, 200, 110), acessorio = "tapaolho", escala = 1.1 },
	{ id = "PaoQueijo", nome = "Pão de Queijo Ninja", cat = "Salgado", raridade = "Comum", preco = 140, renda = 3, chance = 150,
		forma = "bola", cor = Color3.fromRGB(245, 215, 120), acessorio = "bandana", cor2 = Color3.fromRGB(30, 30, 30), escala = 1 },
	{ id = "Esfiha", nome = "Esfiha Mágica", cat = "Salgado", raridade = "Raro", preco = 420, renda = 8, chance = 80,
		forma = "triangulo", cor = Color3.fromRGB(230, 180, 100), cor2 = Color3.fromRGB(180, 60, 40), acessorio = "mago", escala = 1.2 },
	{ id = "Empada", nome = "Empadinha Chef", cat = "Salgado", raridade = "Raro", preco = 650, renda = 12, chance = 65,
		forma = "pudim", cor = Color3.fromRGB(235, 185, 95), cor2 = Color3.fromRGB(250, 220, 140), acessorio = "chef", escala = 1.2 },
	{ id = "Pizza", nome = "Pizza Brotinho DJ", cat = "Salgado", raridade = "Épico", preco = 1900, renda = 32, chance = 30,
		forma = "fatia", cor = Color3.fromRGB(245, 200, 90), cor2 = Color3.fromRGB(200, 40, 30), acessorio = "fone", escala = 1.4 },
	{ id = "Burger", nome = "Hambúrguer Rei", cat = "Salgado", raridade = "Lendário", preco = 8000, renda = 110, chance = 10,
		forma = "burger", cor = Color3.fromRGB(210, 140, 60), acessorio = "coroa", cor2 = Color3.fromRGB(255, 210, 60), escala = 1.6 },
	{ id = "Coxinhao", nome = "Coxinhão Supremo", cat = "Salgado", raridade = "Mítico", preco = 32000, renda = 430, chance = 2.5,
		forma = "gota", cor = Color3.fromRGB(240, 120, 30), acessorio = "capa", cor2 = Color3.fromRGB(200, 20, 40), escala = 2 },

	-- ===== DOCES =====
	{ id = "Brigadeiro", nome = "Brigadeiro Bombado", cat = "Doce", raridade = "Comum", preco = 70, renda = 1.5, chance = 200,
		forma = "bola", cor = Color3.fromRGB(80, 45, 30), acessorio = "granulado", escala = 0.95 },
	{ id = "Beijinho", nome = "Beijinho Fofinho", cat = "Doce", raridade = "Comum", preco = 120, renda = 2.5, chance = 160,
		forma = "bola", cor = Color3.fromRGB(250, 248, 240), acessorio = "cravo", escala = 0.95 },
	{ id = "Pacoca", nome = "Paçoca Ninja", cat = "Doce", raridade = "Raro", preco = 380, renda = 7, chance = 85,
		forma = "bloco", cor = Color3.fromRGB(200, 150, 90), acessorio = "bandana", cor2 = Color3.fromRGB(200, 30, 30), escala = 1.1 },
	{ id = "Pudim", nome = "Pudim Tremelique", cat = "Doce", raridade = "Raro", preco = 700, renda = 13, chance = 60,
		forma = "pudim", cor = Color3.fromRGB(250, 215, 120), cor2 = Color3.fromRGB(150, 70, 20), acessorio = "nenhum", escala = 1.3 },
	{ id = "Bolo", nome = "Bolo de Festa Feliz", cat = "Doce", raridade = "Épico", preco = 2100, renda = 34, chance = 28,
		forma = "bolo", cor = Color3.fromRGB(255, 190, 210), cor2 = Color3.fromRGB(120, 60, 40), acessorio = "chapeufesta", escala = 1.4 },
	{ id = "Churros", nome = "Churros Turbo", cat = "Doce", raridade = "Épico", preco = 2800, renda = 46, chance = 24,
		forma = "churros", cor = Color3.fromRGB(205, 140, 70), acessorio = "oculos", cor2 = Color3.fromRGB(20, 20, 20), escala = 1.3 },
	{ id = "Acai", nome = "Açaí Galáctico", cat = "Doce", raridade = "Lendário", preco = 9000, renda = 125, chance = 9,
		forma = "tigela", cor = Color3.fromRGB(90, 30, 110), cor2 = Color3.fromRGB(255, 230, 120), acessorio = "estrelas", escala = 1.5 },
	{ id = "BoloMitico", nome = "Torta Cósmica", cat = "Doce", raridade = "Mítico", preco = 36000, renda = 470, chance = 2.2,
		forma = "bolo", cor = Color3.fromRGB(120, 80, 255), cor2 = Color3.fromRGB(30, 10, 60), acessorio = "aureola", escala = 1.9 },

	-- ===== BEBIDAS =====
	{ id = "Guarana", nome = "Guaraná Agitado", cat = "Bebida", raridade = "Comum", preco = 80, renda = 1.8, chance = 190,
		forma = "copo", cor = Color3.fromRGB(240, 70, 40), cor2 = Color3.fromRGB(150, 70, 20), acessorio = "nenhum", escala = 1 },
	{ id = "SucoLaranja", nome = "Suco de Laranja Surfista", cat = "Bebida", raridade = "Comum", preco = 130, renda = 2.8, chance = 150,
		forma = "copo", cor = Color3.fromRGB(255, 255, 255), cor2 = Color3.fromRGB(255, 160, 20), acessorio = "oculos", escala = 1 },
	{ id = "Coco", nome = "Água de Coco Zen", cat = "Bebida", raridade = "Raro", preco = 450, renda = 8.5, chance = 75,
		forma = "coco", cor = Color3.fromRGB(110, 170, 60), acessorio = "flor", escala = 1.25 },
	{ id = "CaldoCana", nome = "Caldo de Cana Turbo", cat = "Bebida", raridade = "Raro", preco = 720, renda = 13.5, chance = 55,
		forma = "copo", cor = Color3.fromRGB(230, 240, 230), cor2 = Color3.fromRGB(200, 220, 90), acessorio = "capacete2", escala = 1.15 },
	{ id = "Milkshake", nome = "Milkshake Arco-íris", cat = "Bebida", raridade = "Épico", preco = 2300, renda = 38, chance = 26,
		forma = "copo", cor = Color3.fromRGB(255, 255, 255), cor2 = Color3.fromRGB(255, 160, 220), acessorio = "chantilly", escala = 1.35 },
	{ id = "Cafe", nome = "Cafezinho Sonolento", cat = "Bebida", raridade = "Épico", preco = 3000, renda = 50, chance = 22,
		forma = "pudim", cor = Color3.fromRGB(240, 240, 240), cor2 = Color3.fromRGB(70, 40, 20), acessorio = "fumaca", escala = 1.2 },
	{ id = "Energetico", nome = "Energético Raio", cat = "Bebida", raridade = "Lendário", preco = 11000, renda = 150, chance = 8,
		forma = "lata", cor = Color3.fromRGB(30, 30, 40), cor2 = Color3.fromRGB(80, 255, 80), acessorio = "raio", escala = 1.5 },
	{ id = "Refri67", nome = "Refri 67", cat = "Bebida", raridade = "Secreto", preco = 120000, renda = 1500, chance = 0.5,
		forma = "lata", cor = Color3.fromRGB(240, 240, 240), cor2 = Color3.fromRGB(30, 255, 200), acessorio = "67", escala = 2 },
	{ id = "Mini67", nome = "Mini 67", cat = "Salgado", raridade = "Secreto", preco = 120000, renda = 1500, chance = 0.5,
		forma = "bloco", cor = Color3.fromRGB(240, 240, 240), acessorio = "67", cor2 = Color3.fromRGB(30, 255, 200), escala = 1.9 },
	{ id = "Picole", nome = "Picolé Polar", cat = "Doce", raridade = "Lendário", preco = 10000, renda = 135, chance = 8.5,
		forma = "bloco", cor = Color3.fromRGB(150, 220, 255), acessorio = "palito", cor2 = Color3.fromRGB(220, 180, 120), escala = 1.4 },
	{ id = "Vitamina", nome = "Vitamina Monstra", cat = "Bebida", raridade = "Mítico", preco = 34000, renda = 450, chance = 2.3,
		forma = "copo", cor = Color3.fromRGB(255, 255, 255), cor2 = Color3.fromRGB(120, 230, 80), acessorio = "chifres", escala = 1.9 },
}

function M.find(id)
	for _, m in M.Lista do
		if m.id == id then return m end
	end
	return nil
end

function M.mutacao(id)
	for _, m in M.Mutacoes do
		if m.id == id then return m end
	end
	return nil
end

-- "Coxinha" ou "Coxinha|Dourado" -> def, mutação
function M.decode(code: string)
	local id, mut = string.match(code, "^([^|]+)|?(.*)$")
	return M.find(id), (mut ~= "" and M.mutacao(mut) or nil)
end

function M.encode(def, mut)
	return mut and (def.id .. "|" .. mut.id) or def.id
end

-- sorteio pela chance (o lanchinho aparece na esteira antes da compra: o jogador sabe o que leva)
function M.sortear(rng: Random)
	local total = 0
	for _, m in M.Lista do total += m.chance end
	local r = rng:NextNumber() * total
	local escolhido = M.Lista[1]
	for _, m in M.Lista do
		r -= m.chance
		if r <= 0 then escolhido = m break end
	end
	local mut = nil
	-- evento HORA DOURADA aumenta a sorte das mutações
	local roll = rng:NextNumber() / (workspace:GetAttribute("SorteMutacao") or 1)
	for i = #M.Mutacoes, 1, -1 do
		local mm = M.Mutacoes[i]
		if roll < mm.chance then mut = mm break end
	end
	return escolhido, mut
end

M.SLOTS = 8
M.TRAVA_DURACAO = 60
M.TRAVA_RECARGA = 60

-- EVOLUÇÃO DA CASA: do nível 1 ao 100. Cada nível aumenta renda e tranca;
-- nos marcos (10, 25, 50, 75, 100) a casa muda de visual, e até o 75 ganha vagas.
M.ESTAGIOS = {
	{ nivel = 1, nome = "Casinha", icone = "🏠", vagas = 8 },
	{ nivel = 10, nome = "Casa de Tijolo", icone = "🧱", vagas = 9 },
	{ nivel = 25, nome = "Casa Moderna", icone = "🏡", vagas = 10 },
	{ nivel = 50, nome = "Mansão", icone = "🏛️", vagas = 11 },
	{ nivel = 75, nome = "Castelo", icone = "🏰", vagas = 12 },
	{ nivel = 100, nome = "Palácio Lendário", icone = "👑", vagas = 12 },
}
M.CASA_MAX = 100
M.Casas = {}
for n = 1, M.CASA_MAX do
	local est = 1
	for i, e in M.ESTAGIOS do
		if n >= e.nivel then est = i end
	end
	local e = M.ESTAGIOS[est]
	local preco = n == 1 and 0 or 100 * 1.1 ^ (n - 1)
	local passo = preco >= 10000 and 500 or (preco >= 1000 and 50 or 5)
	M.Casas[n] = {
		nome = e.nome, icone = e.icone, vagas = e.vagas, estagio = est,
		preco = math.floor(preco / passo + 0.5) * passo,
		bonus = 1 + (n - 1) * 0.03, -- nível 100: +297% de renda
		trava = math.floor(60 + (n - 1) * 0.6),
	}
end

return M
