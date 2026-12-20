-- Painel de botões do elevador da Mansão: aparece quando o jogador está dentro da cabine.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remoto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Elevador")
local cabine = workspace:WaitForChild("Mansao"):WaitForChild("Elevador"):WaitForChild("Cabine")
local NOMES = { [0] = "BUEIRO", "Térreo", "Quartos", "Hospital", "Escola", "Circo", "Estufa", "Laboratório", "Trono" }
local function new(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in props do o[k] = v end
	o.Parent = pai
	return o
end
local gui = new("ScreenGui", { Name = "ElevadorGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 17 }, player:WaitForChild("PlayerGui"))
local painel = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(170, 400), BackgroundColor3 = Color3.fromRGB(34, 28, 30), BackgroundTransparency = 0.1 }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, painel)
new("UIStroke", { Color = Color3.fromRGB(200, 160, 70), Thickness = 3 }, painel)
new("UISizeConstraint", { MaxSize = Vector2.new(170, 400) }, painel)
painel.Size = UDim2.new(0, 170, 0.72, 0)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, painel)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0.012, 0) }, painel)
local visor = new("TextLabel", { LayoutOrder = 0, Size = UDim2.fromScale(1, 0.1), BackgroundColor3 = Color3.fromRGB(10, 8, 8), TextColor3 = Color3.fromRGB(255, 70, 50), Font = Enum.Font.Code, TextScaled = true, Text = "" }, painel)
local botoes = {}
for n = 8, 0, -1 do
	local b = new("TextButton", { LayoutOrder = 9 - n, Size = UDim2.fromScale(1, 0.086), BackgroundColor3 = Color3.fromRGB(70, 58, 50), Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.fromRGB(255, 240, 210), Text = (n == 0 and "☠️ " or n .. "  ") .. NOMES[n] }, painel)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	new("UITextSizeConstraint", { MaxTextSize = 20 }, b)
	b.Activated:Connect(function() remoto:FireServer(n) end)
	botoes[n] = b
end
local function atualizar()
	local a, d = cabine:GetAttribute("Andar") or 1, cabine:GetAttribute("Destino")
	visor.Text = (d and (d > a and "▲ " or "▼ ") or "") .. (a == 0 and "B" or tostring(a))
	for n, b in botoes do b.BackgroundColor3 = n == d and Color3.fromRGB(220, 130, 30) or n == a and Color3.fromRGB(50, 130, 70) or Color3.fromRGB(70, 58, 50) end
end
cabine.AttributeChanged:Connect(atualizar)
atualizar()
local function ligar() gui.Enabled = player:GetAttribute("NoElevador") == true end
player:GetAttributeChangedSignal("NoElevador"):Connect(ligar)
ligar()
