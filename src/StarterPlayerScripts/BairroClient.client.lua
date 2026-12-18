-- Bairro (cliente): só mostra "Vender" nos seus mascotes e "Roubar" nos dos outros
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local folder = workspace:WaitForChild("MascotesCasas")

local function apply(prompt: Instance)
	if not prompt:IsA("ProximityPrompt") then return end
	local owner = prompt:GetAttribute("Dono")
	if owner == nil then return end
	local mine = owner == player.UserId
	if prompt.Name == "Vender" then
		prompt.Enabled = mine
	elseif prompt.Name == "Roubar" then
		prompt.Enabled = not mine
	elseif prompt.Name == "Evoluir" then
		prompt.Enabled = mine and not prompt:GetAttribute("Maximo")
	end
end

local function watch(d: Instance)
	if d:IsA("ProximityPrompt") then
		-- espera o atributo replicar
		task.defer(apply, d)
		d:GetAttributeChangedSignal("Dono"):Connect(function() apply(d) end)
		d:GetAttributeChangedSignal("Maximo"):Connect(function() apply(d) end)
	end
end
folder.DescendantAdded:Connect(watch)
for _, d in folder:GetDescendants() do watch(d) end
