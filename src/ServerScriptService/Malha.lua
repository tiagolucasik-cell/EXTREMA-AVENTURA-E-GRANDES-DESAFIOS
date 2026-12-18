-- Malha de labirinto: sorteia os caminhos e responde distância e linha de visão entre as casas.
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local M = {}
M.__index = M

function M.nova(n, celula, centro, inicio, atalhos)
	local self = setmetatable({ n = n, celula = celula, centro = centro, aberto = {} }, M)
	local rng = Random.new()
	for c = 1, n * n do self.aberto[c] = {} end
	local function vizinho(c, d)
		local x, z = self:xz(c)
		x += d[1]
		z += d[2]
		return x >= 1 and x <= n and z >= 1 and z <= n and self:id(x, z) or nil
	end
	local function ligar(a, b)
		if table.find(self.aberto[a], b) then return end
		table.insert(self.aberto[a], b)
		table.insert(self.aberto[b], a)
	end
	local visto, pilha = { [inicio] = true }, { inicio }
	while #pilha > 0 do
		local c, op = pilha[#pilha], {}
		for _, d in DIRS do
			local v = vizinho(c, d)
			if v and not visto[v] then table.insert(op, v) end
		end
		if #op == 0 then
			table.remove(pilha)
		else
			local v = op[rng:NextInteger(1, #op)]
			visto[v] = true
			ligar(c, v)
			table.insert(pilha, v)
		end
	end
	for _ = 1, atalhos do
		local c = rng:NextInteger(1, n * n)
		local v = vizinho(c, DIRS[rng:NextInteger(1, 4)])
		if v then ligar(c, v) end
	end
	return self
end

function M:id(x, z) return (z - 1) * self.n + x end
function M:xz(c) return (c - 1) % self.n + 1, (c - 1) // self.n + 1 end
function M:pos(c, y)
	local x, z = self:xz(c)
	local m = (self.n + 1) / 2
	return self.centro + Vector3.new((x - m) * self.celula, y or 0, (z - m) * self.celula)
end
function M:celulaDe(p)
	local d, m = p - self.centro, (self.n + 1) / 2
	return self:id(math.clamp(math.round(d.X / self.celula + m), 1, self.n), math.clamp(math.round(d.Z / self.celula + m), 1, self.n))
end

-- lista de { a, b } para cada parede interna
function M:paredes()
	local t = {}
	for c = 1, self.n * self.n do
		local x, z = self:xz(c)
		if x < self.n and not table.find(self.aberto[c], c + 1) then table.insert(t, { c, c + 1 }) end
		if z < self.n and not table.find(self.aberto[c], c + self.n) then table.insert(t, { c, c + self.n }) end
	end
	return t
end

function M:distancias(de, limite)
	local dist, fila, i = { [de] = 0 }, { de }, 1
	while fila[i] do
		local c = fila[i]
		i += 1
		if dist[c] < limite then
			for _, v in self.aberto[c] do
				if not dist[v] then
					dist[v] = dist[c] + 1
					table.insert(fila, v)
				end
			end
		end
	end
	return dist
end

-- dá para ver b olhando reto de a (mesma fila, sem parede no meio)?
function M:ve(a, b, alcance)
	if a == b then return true end
	local ax, az = self:xz(a)
	local bx, bz = self:xz(b)
	if (ax ~= bx and az ~= bz) or math.abs(ax - bx) + math.abs(az - bz) > alcance then return false end
	local passo = ax ~= bx and math.sign(bx - ax) or math.sign(bz - az) * self.n
	while a ~= b do
		if not table.find(self.aberto[a], a + passo) then return false end
		a += passo
	end
	return true
end

return M
