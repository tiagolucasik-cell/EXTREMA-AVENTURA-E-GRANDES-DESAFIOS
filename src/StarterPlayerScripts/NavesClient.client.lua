-- Combate de naves (cliente): controles, câmera, tiros visuais e painel
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Naves")
local inputs = ReplicatedStorage:WaitForChild("Inputs")
local ctx, ctxMouse = inputs:WaitForChild("NavesContext"), inputs:WaitForChild("NavesMouseContext")
local aTiro, aMissil = ctx:WaitForChild("Tiro"), ctx:WaitForChild("Missil")
local aTiroMouse, aMissilMouse = ctxMouse:WaitForChild("Tiro"), ctxMouse:WaitForChild("Missil")

---------------------------------------------------------------- painel
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local gui = new("ScreenGui", { Name = "NavesGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 15 }, player:WaitForChild("PlayerGui"))
local ESCURO = Color3.fromRGB(15, 18, 32)

local quadro = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 64), Size = UDim2.fromOffset(210, 124), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.3 }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, quadro)
local linhas = {}
for i = 1, 4 do
	linhas[i] = new("TextLabel", { Position = UDim2.new(0, 8, 0, 4 + (i - 1) * 29), Size = UDim2.new(1, -16, 0, 27), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, quadro)
end

local base = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.new(0.4, 0, 0, 58), BackgroundColor3 = ESCURO, BackgroundTransparency = 0.3 }, gui)
new("UISizeConstraint", { MaxSize = Vector2.new(380, 58), MinSize = Vector2.new(200, 58) }, base)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, base)
local function barra(y, cor)
	local f = new("Frame", { Position = UDim2.new(0, 8, 0, y), Size = UDim2.new(1, -16, 0, 19), BackgroundColor3 = Color3.fromRGB(45, 48, 66) }, base)
	new("UICorner", { CornerRadius = UDim.new(0, 6) }, f)
	local e = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor }, f)
	new("UICorner", { CornerRadius = UDim.new(0, 6) }, e)
	local t = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Text = "" }, f)
	return e, t
end
local vidaBar, vidaTxt = barra(7, Color3.fromRGB(80, 220, 110))
local missilBar, missilTxt = barra(32, Color3.fromRGB(255, 150, 50))

local botaoSair = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 194), Size = UDim2.fromOffset(90, 34), BackgroundColor3 = Color3.fromRGB(190, 55, 55), Text = "Sair", Font = Enum.Font.FredokaOne, TextSize = 18, TextColor3 = Color3.new(1, 1, 1) }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 8) }, botaoSair)
botaoSair.Activated:Connect(function() remote:FireServer("sair") end)

-- botões de toque (celular)
local function botaoToque(nome, texto, pos, tam, cor, acao)
	local b = new("TextButton", { Name = nome, AnchorPoint = Vector2.new(1, 1), Position = pos, Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = cor, BackgroundTransparency = 0.25, Text = texto, TextScaled = true }, gui)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, b)
	new("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0), PaddingLeft = UDim.new(0.2, 0), PaddingRight = UDim.new(0.2, 0) }, b)
	new("InputBinding", { Name = "Toque", UIButton = b }, acao)
	return b
end
local bTiro = botaoToque("Tiro", "🔫", UDim2.new(1, -28, 1, -28), 92, Color3.fromRGB(70, 150, 255), aTiro)
local bMissil = botaoToque("Missil", "🚀", UDim2.new(1, -132, 1, -28), 68, Color3.fromRGB(255, 130, 40), aMissil)
local function porDispositivo()
	local toque = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	bTiro.Visible, bMissil.Visible = toque, toque
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(porDispositivo)
porDispositivo()

local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 0, 0), BackgroundTransparency = 1, ZIndex = 0 }, gui)

---------------------------------------------------------------- tiros e explosões (só visual)
local pasta = new("Folder", { Name = "NavesEfeitos" }, workspace)
local visuais = {}
local function efeito(size, cor, cf, shape)
	return new("Part", { Size = size, Color = cor, CFrame = cf, Shape = shape or Enum.PartType.Block, Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, pasta)
end
remote.OnClientEvent:Connect(function(tipo, pos, b, cor)
	if tipo == "tiro" then
		table.insert(visuais, { part = efeito(Vector3.new(0.7, 0.7, 6), cor, CFrame.lookAt(pos, pos + b)), pos = pos, dir = b, fim = os.clock() + 0.9 })
	elseif tipo == "explosao" then
		for i = 1, 3 do
			local p = efeito(Vector3.one * 4, i == 1 and Color3.fromRGB(255, 240, 180) or (i == 2 and Color3.fromRGB(255, 130, 30) or b), CFrame.new(pos), Enum.PartType.Ball)
			TweenService:Create(p, TweenInfo.new(0.35 + i * 0.15), { Size = Vector3.one * (14 + i * 9), Transparency = 1 }):Play()
			Debris:AddItem(p, 1.2)
		end
	elseif tipo == "dano" then
		flash.BackgroundTransparency = 0.75
		TweenService:Create(flash, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
	elseif tipo == "acerto" then
		vidaTxt.TextColor3 = Color3.fromRGB(255, 240, 120)
		task.delay(0.1, function() vidaTxt.TextColor3 = Color3.new(1, 1, 1) end)
	end
end)

---------------------------------------------------------------- dentro da nave
local ativo, minha = false, nil
local camera = workspace.CurrentCamera
local luz = nil
local ultTiro, ultMissil, ultPlacar = 0, 0, 0

local function humanoide() return player.Character and player.Character:FindFirstChildOfClass("Humanoid") end

local function acharNave()
	local arena = workspace:FindFirstChild("Naves")
	local frota = arena and arena:FindFirstChild("Frota")
	if not frota then return nil, {} end
	local lista, eu = frota:GetChildren(), nil
	for _, m in lista do
		if m:GetAttribute("UserId") == player.UserId then eu = m end
	end
	return eu, lista
end

local function quadroDeCena(dt)
	for i = #visuais, 1, -1 do
		local v = visuais[i]
		v.pos += v.dir * 280 * dt
		if os.clock() > v.fim then
			v.part:Destroy()
			table.remove(visuais, i)
		else
			v.part.CFrame = CFrame.lookAt(v.pos, v.pos + v.dir)
		end
	end

	local agora = os.clock()
	if aTiro:GetState() or aTiroMouse:GetState() then
		if agora - ultTiro > 0.22 then ultTiro = agora remote:FireServer("tiro") end
	end
	if aMissil:GetState() or aMissilMouse:GetState() then
		if agora - ultMissil > 0.4 then ultMissil = agora remote:FireServer("missil") end
	end

	local casco = minha and minha.PrimaryPart
	if casco then
		local look = (casco.CFrame.LookVector * Vector3.new(1, 0, 1))
		look = look.Magnitude > 0.01 and look.Unit or Vector3.zAxis
		local alvo = CFrame.lookAt(casco.Position - look * 34 + Vector3.new(0, 20, 0), casco.Position + look * 26)
		local longe = (camera.CFrame.Position - alvo.Position).Magnitude > 120
		camera.CFrame = longe and alvo or camera.CFrame:Lerp(alvo, 1 - math.exp(-9 * dt))
	end

	if agora - ultPlacar > 0.1 then
		ultPlacar = agora
		local eu, lista = acharNave()
		minha = eu
		table.sort(lista, function(a, b) return (a:GetAttribute("Pontos") or 0) > (b:GetAttribute("Pontos") or 0) end)
		for i, l in linhas do
			local m = lista[i]
			l.Text = m and string.format("%d  %s%s", m:GetAttribute("Pontos") or 0, m == eu and "⭐ " or "", m:GetAttribute("Nome") or "") or ""
			l.TextColor3 = m and m:GetAttribute("Cor") or Color3.new(1, 1, 1)
		end
		if eu then
			local v = (eu:GetAttribute("Vida") or 0) / 100
			vidaBar.Size = UDim2.fromScale(v, 1)
			vidaBar.BackgroundColor3 = v > 0.35 and Color3.fromRGB(80, 220, 110) or Color3.fromRGB(230, 60, 60)
			vidaTxt.Text = "Casco " .. (eu:GetAttribute("Vida") or 0)
			local resta = math.max(0, (eu:GetAttribute("Missil") or 0) - workspace:GetServerTimeNow())
			missilBar.Size = UDim2.fromScale(1 - math.clamp(resta / 7, 0, 1), 1)
			missilTxt.Text = resta > 0 and string.format("Míssil %.0fs", math.ceil(resta)) or "🚀 MÍSSIL PRONTO"
		end
	end
end

local function ligar(on)
	if on == ativo then return end
	ativo = on
	gui.Enabled = on
	ctx.Enabled, ctxMouse.Enabled = on, on
	local hum = humanoide()
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not on) end -- Espaço atira, não ejeta
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local nuvens = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if nuvens then nuvens.Enabled = not on end -- no espaço não tem nuvem
	if on then
		luz = { ClockTime = Lighting.ClockTime, Ambient = Lighting.Ambient, dens = atm and atm.Density, haze = atm and atm.Haze }
		Lighting.ClockTime = 0
		Lighting.Ambient = Color3.fromRGB(120, 120, 150)
		if atm then atm.Density, atm.Haze = 0, 0 end
		camera.CameraType = Enum.CameraType.Scriptable
		RunService:BindToRenderStep("NavesCena", Enum.RenderPriority.Camera.Value + 1, quadroDeCena)
	else
		RunService:UnbindFromRenderStep("NavesCena")
		minha = nil
		for _, v in visuais do v.part:Destroy() end
		visuais = {}
		camera.CameraType = Enum.CameraType.Custom
		if hum then camera.CameraSubject = hum end
		Lighting.ClockTime, Lighting.Ambient = luz.ClockTime, luz.Ambient
		if atm then atm.Density, atm.Haze = luz.dens, luz.haze end
	end
end
player:GetAttributeChangedSignal("Modo"):Connect(function() ligar(player:GetAttribute("Modo") == "Naves") end)
ligar(player:GetAttribute("Modo") == "Naves")
