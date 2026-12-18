-- Objetos dos itens de fuga e ajustes do presídio difícil (rodar no modo Edit, depois do construir_futebol_presidio.lua)
local RS = game:GetService("ReplicatedStorage")
if not RS.Remotes:FindFirstChild("Itens") then
	local r = Instance.new("RemoteEvent")
	r.Name = "Itens"
	r.Parent = RS.Remotes
end
local velho = RS.Inputs:FindFirstChild("ItensContext")
if velho then velho:Destroy() end
local ctx = Instance.new("InputContext")
ctx.Name, ctx.Enabled, ctx.Sink, ctx.Priority = "ItensContext", false, false, 2700
for i, teclas in { { "One", "DPadLeft" }, { "Two", "DPadUp" }, { "Three", "DPadRight" }, { "Four", "DPadDown" } } do
	local a = Instance.new("InputAction")
	a.Name, a.Type = "Item" .. i, Enum.InputActionType.Bool
	for _, t in teclas do
		local b = Instance.new("InputBinding")
		b.Name, b.KeyCode, b.Parent = t, Enum.KeyCode[t], a
	end
	a.Parent = ctx
end
ctx.Parent = RS.Inputs
local pre = workspace.Presidio
pre.PlacaPortao:FindFirstChildWhichIsA("TextLabel", true).Text = "FUGA: 5 CARTÕES"
local n = 0
for _, l in pre:GetChildren() do
	if l.Name == "Lampada" then -- corredores mais claros
		l.PointLight.Range, l.PointLight.Brightness = 34, 1.6
		n += 1
	end
end
return "ok " .. n .. " lampadas"
