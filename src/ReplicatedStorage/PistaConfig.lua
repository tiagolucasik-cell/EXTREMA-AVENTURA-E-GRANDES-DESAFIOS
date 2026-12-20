-- Traçado do Grande Circuito (usado pelo construtor, pelo servidor e pelo minimapa) e medidas da arena de destruição.
local P = { CENTRO = Vector3.new(2600, 300, 0), LARGURA = 64, VOLTAS = 3, VAGAS = 8 }
P.ARENA = { CENTRO = Vector3.new(2600, 300, 1250), X = 190, Z = 150, VAGAS = 8, TEMPO = 180 }

-- x, z, altura
local GUIA = {
	{ 0, 380, 0 }, { 350, 380, 0 }, { 610, 350, 0 }, { 720, 200, 0 }, { 620, 50, 0 }, { 440, 50, 0 }, { 330, 170, 0 },
	{ 170, 190, 0 }, { 70, 50, 0 }, { 150, -110, 4 }, { 380, -120, 18 }, { 620, -170, 34 }, { 710, -310, 40 }, { 560, -420, 40 },
	{ 300, -380, 40 }, { 60, -320, 40 }, { -120, -390, 34 }, { -350, -410, 20 }, { -600, -380, 6 }, { -730, -220, 0 }, { -610, -90, 0 },
	{ -400, -120, 0 }, { -210, -30, 0 }, { -290, 120, 0 }, { -520, 90, 0 }, { -710, 190, 0 }, { -660, 350, 0 }, { -380, 385, 0 },
}

local amostras, dist = {}, { 0 }
for i = 1, #GUIA do
	local function g(k)
		local q = GUIA[(i + k - 1) % #GUIA + 1]
		return Vector3.new(q[1], math.max(q[3], 0), q[2])
	end
	local a, b, c, d = g(-1), g(0), g(1), g(2)
	for j = 0, 39 do
		local t = j / 40
		local v = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ^ 3)
		table.insert(amostras, Vector3.new(v.X, math.max(v.Y, 0), v.Z))
	end
end
for i = 1, #amostras do dist[i + 1] = dist[i] + (amostras[i % #amostras + 1] - amostras[i]).Magnitude end

P.TOTAL = dist[#dist]
P.N = math.round(P.TOTAL / 20)
P.PASSO = P.TOTAL / P.N
P.pontos, P.raio = {}, {}
do
	local k = 1
	for i = 0, P.N - 1 do
		local q = i * P.PASSO
		while dist[k + 1] < q do k += 1 end
		P.pontos[i + 1] = P.CENTRO + amostras[k]:Lerp(amostras[k % #amostras + 1], (q - dist[k]) / (dist[k + 1] - dist[k]))
	end
end
function P.ponto(i) return P.pontos[(i - 1) % P.N + 1] end
for i = 1, P.N do -- raio da curva em cada ponto
	local a, b = (P.ponto(i) - P.ponto(i - 1)), (P.ponto(i + 1) - P.ponto(i))
	P.raio[i] = P.PASSO / math.max(0.002, (a * Vector3.new(1, 0, 1)):Angle(b * Vector3.new(1, 0, 1)))
end

-- posição e direção a "d" studs da largada; lado > 0 é a direita
function P.em(d, lado)
	local i = math.floor(d / P.PASSO)
	local f = d / P.PASSO - i
	local a, b, c = P.ponto(i + 1), P.ponto(i + 2), P.ponto(i + 3)
	local dir = (b - a).Unit:Lerp((c - b).Unit, f).Unit
	local pos = a:Lerp(b, f)
	if lado and lado ~= 0 then pos += dir:Cross(Vector3.yAxis).Unit * lado end
	return pos, dir
end

-- ponto do traçado mais perto, procurando só em volta de "g" (contador que não zera a cada volta)
function P.perto(pos, g, atras, frente)
	local melhor, qual = math.huge, g
	for k = g - atras, g + frente do
		local m = (P.ponto(k + 1) - pos).Magnitude
		if m < melhor then melhor, qual = m, k end
	end
	return qual, melhor
end

return P
