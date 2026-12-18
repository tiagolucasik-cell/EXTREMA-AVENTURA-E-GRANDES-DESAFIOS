-- HUD: barra de status no topo + texto grande no centro
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "HUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local bar = Instance.new("TextLabel")
bar.Name = "Status"
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.new(0.5, 0, 0, 10)
bar.Size = UDim2.new(0.6, 0, 0, 42)
bar.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
bar.BackgroundTransparency = 0.25
bar.TextColor3 = Color3.new(1, 1, 1)
bar.Font = Enum.Font.GothamBold
bar.TextScaled = true
bar.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = bar
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 12)
pad.Parent = bar
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(700, 42)
limit.Parent = bar

local big = Instance.new("TextLabel")
big.Name = "Big"
big.AnchorPoint = Vector2.new(0.5, 0.5)
big.Position = UDim2.fromScale(0.5, 0.35)
big.Size = UDim2.fromScale(0.8, 0.14)
big.BackgroundTransparency = 1
big.TextColor3 = Color3.fromRGB(255, 220, 80)
big.TextStrokeTransparency = 0
big.Font = Enum.Font.FredokaOne
big.TextScaled = true
big.Text = ""
big.Parent = gui

local LOBBY_TEXT = "🧟 ARENA • 🏠 CASA • 🏎️ CORRIDA • 👻 MANSÃO • 🌀 LABIRINTO • 🚀 NAVES • ⚽ FUTEBOL • 🏃 OBBY • 🚔 PRESÍDIO"

local function inBairro()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root and root.Position.Z < -250
end

local function refreshBar()
	local mode = player:GetAttribute("Modo")
	if mode == "Lobby" or mode == nil then
		local casa = player:GetAttribute("Casa")
		bar.Text = if inBairro() and casa then casa else LOBBY_TEXT
	else
		bar.Text = player:GetAttribute("Hud") or ""
	end
end

local function refreshBig()
	local text = player:GetAttribute("Big") or ""
	big.Text = text
	if text ~= "" then
		big.TextTransparency = 0
		big.Size = UDim2.fromScale(0.95, 0.18)
		TweenService:Create(big, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromScale(0.8, 0.14) }):Play()
	end
end

player:GetAttributeChangedSignal("Modo"):Connect(refreshBar)
player:GetAttributeChangedSignal("Hud"):Connect(refreshBar)
player:GetAttributeChangedSignal("Big"):Connect(refreshBig)
player:GetAttributeChangedSignal("Casa"):Connect(refreshBar)
task.spawn(function()
	while true do
		task.wait(0.5)
		refreshBar()
	end
end)
refreshBar()
refreshBig()
