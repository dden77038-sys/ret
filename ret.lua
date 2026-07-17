-- =============================================
-- 🌟 STAR SKY VISUAL HUB для Roblox Executor
-- Полностью рабочий визуал + настраиваемый хаб
-- =============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Защита от дублирования
local existingGui = playerGui:FindFirstChild("StarSkyHub")
if existingGui then existingGui:Destroy() end

local existingFolder = workspace:FindFirstChild("FlyingStars")
if existingFolder then existingFolder:Destroy() end

-- ==================== ПЕРЕМЕННЫЕ ====================
local starCount = 100
local isEnabled = false
local stars = {}
local connection = nil
local starsFolder = nil

-- ==================== ФУНКЦИИ ВИЗУАЛА ====================

local function cleanup()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	if starsFolder then
		starsFolder:ClearAllChildren()
	end
	stars = {}
end

local function createStars()
	if not starsFolder or not starsFolder.Parent then
		starsFolder = Instance.new("Folder")
		starsFolder.Name = "FlyingStars"
		starsFolder.Parent = workspace
	end

	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	for i = 1, starCount do
		local star = Instance.new("Part")
		star.Name = "Star_" .. i
		local size = 0.7 + math.random() * 0.8
		star.Size = Vector3.new(size, size, size)
		star.Shape = Enum.PartType.Ball
		star.Material = Enum.Material.Neon
		star.Color = Color3.fromRGB(255, 255, 230)
		star.Transparency = 0.05
		star.Anchored = true
		star.CanCollide = false
		star.CastShadow = false

		-- Позиция высоко в небе вокруг игрока
		local offset = Vector3.new(
			math.random(-280, 280),
			math.random(130, 400),
			math.random(-280, 280)
		)
		star.Position = hrp.Position + offset

		-- Случайная скорость (в основном горизонтальная)
		local vel = Vector3.new(
			math.random(-9, 9),
			math.random(-2, 2),
			math.random(-9, 9)
		)
		star:SetAttribute("Vel", vel)

		-- Свечение
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 255, 200)
		light.Brightness = 2.5
		light.Range = 18
		light.Parent = star

		star.Parent = starsFolder
		table.insert(stars, star)
	end
end

local function startAnimation()
	if connection then connection:Disconnect() end

	connection = RunService.Heartbeat:Connect(function(dt)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		for _, star in ipairs(stars) do
			if star and star.Parent then
				local vel = star:GetAttribute("Vel") or Vector3.new(0, 0, 0)
				star.Position = star.Position + vel * dt * 18

				-- Если звёздочка улетела слишком далеко или вниз — возвращаем в небо
				local dist = (star.Position - hrp.Position).Magnitude
				if dist > 480 or star.Position.Y < hrp.Position.Y + 70 then
					local newOffset = Vector3.new(
						math.random(-300, 300),
						math.random(140, 420),
						math.random(-300, 300)
					)
					star.Position = hrp.Position + newOffset
					star:SetAttribute("Vel", Vector3.new(
						math.random(-10, 10),
						math.random(-3, 3),
						math.random(-10, 10)
					))
				end
			end
		end
	end)
end

local function toggleVisual()
	isEnabled = not isEnabled

	if isEnabled then
		createStars()
		startAnimation()
		toggleBtn.Text = "❌ Выключить звёздочки"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
		statusLabel.Text = "Статус: ВКЛЮЧЕНО ✨"
		statusLabel.TextColor3 = Color3.fromRGB(100, 255, 150)
	else
		cleanup()
		toggleBtn.Text = "✅ Включить звёздочки"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 80)
		statusLabel.Text = "Статус: ВЫКЛЮЧЕНО"
		statusLabel.TextColor3 = Color3.fromRGB(255, 180, 100)
	end
end

local function applyNewCount()
	local num = tonumber(countBox.Text)
	if num and num >= 5 then
		starCount = math.clamp(num, 5, 300)
		countBox.Text = tostring(starCount)
		
		if isEnabled then
			cleanup()
			createStars()
			startAnimation()
		end
	else
		countBox.Text = tostring(starCount)
	end
end

-- ==================== СОЗДАНИЕ ХАБА ====================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StarSkyHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Главное окно
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 260)
mainFrame.Position = UDim2.new(0.5, -160, 0.4, -130)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 38)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Тень
local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.BackgroundTransparency = 1
shadow.Size = UDim2.new(1, 30, 1, 30)
shadow.Position = UDim2.new(0, -15, 0, -15)
shadow.ZIndex = -1
shadow.Image = "rbxassetid://5554236805"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.6
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(23, 23, 277, 277)
shadow.Parent = mainFrame

-- Верхняя панель (для перетаскивания)
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 45)
topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 60)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "🌟 ХАБ ЗВЁЗДНОГО НЕБА"
title.TextColor3 = Color3.fromRGB(255, 220, 100)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = topBar

-- Статус
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 25)
statusLabel.Position = UDim2.new(0, 10, 0, 55)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Статус: ВЫКЛЮЧЕНО"
statusLabel.TextColor3 = Color3.fromRGB(255, 180, 100)
statusLabel.TextSize = 14
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = mainFrame

-- Кнопка переключения
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -40, 0, 45)
toggleBtn.Position = UDim2.new(0, 20, 0, 90)
toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 80)
toggleBtn.Text = "✅ Включить звёздочки"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 16
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleBtn

-- Поле количества
local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(0, 180, 0, 30)
countLabel.Position = UDim2.new(0, 20, 0, 150)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Количество звёздочек:"
countLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
countLabel.TextSize = 14
countLabel.Font = Enum.Font.Gotham
countLabel.Parent = mainFrame

local countBox = Instance.new("TextBox")
countBox.Size = UDim2.new(0, 80, 0, 30)
countBox.Position = UDim2.new(0, 210, 0, 150)
countBox.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
countBox.Text = tostring(starCount)
countBox.TextColor3 = Color3.fromRGB(255, 255, 255)
countBox.TextSize = 16
countBox.Font = Enum.Font.GothamBold
countBox.ClearTextOnFocus = false
countBox.Parent = mainFrame

local countCorner = Instance.new("UICorner")
countCorner.CornerRadius = UDim.new(0, 6)
countCorner.Parent = countBox

-- Кнопка "Применить"
local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(1, -40, 0, 38)
applyBtn.Position = UDim2.new(0, 20, 0, 195)
applyBtn.BackgroundColor3 = Color3.fromRGB(70, 110, 200)
applyBtn.Text = "Применить количество"
applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBtn.TextSize = 15
applyBtn.Font = Enum.Font.GothamBold
applyBtn.Parent = mainFrame

local applyCorner = Instance.new("UICorner")
applyCorner.CornerRadius = UDim.new(0, 8)
applyCorner.Parent = applyBtn

-- ==================== ПЕРЕТАСКИВАНИЕ ХАБА ====================
local dragging, dragInput, dragStart, startPos

local function updateDrag(input)
	local delta = input.Position - dragStart
	mainFrame.Position = UDim2.new(
		startPos.X.Scale, startPos.X.Offset + delta.X,
		startPos.Y.Scale, startPos.Y.Offset + delta.Y
	)
end

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		updateDrag(input)
	end
end)

-- ==================== ОБРАБОТЧИКИ КНОПОК ====================
toggleBtn.MouseButton1Click:Connect(toggleVisual)
applyBtn.MouseButton1Click:Connect(applyNewCount)

-- ==================== СТАРТ ====================
print("[StarSkyHub] Хаб успешно загружен! 🌟")
print("[StarSkyHub] Перетаскивай окно за верхнюю панель.")
