local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local ORES_PATH = workspace:WaitForChild("__GAME_CONTENT"):WaitForChild("Ores")

_G.OreBotRunning = false
_G.SelectedOreType = ""

--------------------------------------------------------------------------------
-- СОЗДАНИЕ СОВРЕМЕННОГО НЕОНОВОГО GUI
--------------------------------------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NeonOreBot_v3"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Главное окно (Тёмный премиум стиль)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 260)
MainFrame.Position = UDim2.new(0.5, -100, 0.4, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.Active = true
MainFrame.Draggable = true -- Двигать пальцем по экрану
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Стильная неоновая обводка окна
local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 1.5
UIStroke.Color = Color3.fromRGB(0, 162, 255) -- Неоново-синий
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = MainFrame

-- Заголовок меню
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "🔮 CRYSTAL FARM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

-- Кнопка СВЕРНУТЬ [-]
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 24, 0, 24)
MinimizeBtn.Position = UDim2.new(1, -32, 0, 6)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 12
MinimizeBtn.Parent = MainFrame

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinimizeBtn

-- Контейнер для списка руды с плавной прокруткой
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -24, 1, -100)
ScrollFrame.Position = UDim2.new(0, 12, 0, 45)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.ScrollBarThickness = 2
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 162, 255)
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ScrollFrame
UIListLayout.Padding = UDim.new(0, 6)

-- Кнопка запуска СТАРТ / СТОП
local ActionBtn = Instance.new("TextButton")
ActionBtn.Size = UDim2.new(1, -24, 0, 40)
ActionBtn.Position = UDim2.new(0, 12, 1, -52)
ActionBtn.BackgroundColor3 = Color3.fromRGB(0, 162, 255) -- Синий неон по умолчанию
ActionBtn.Text = "START FARM"
ActionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ActionBtn.Font = Enum.Font.GothamBold
ActionBtn.TextSize = 13
ActionBtn.Parent = MainFrame

local ActionCorner = Instance.new("UICorner")
ActionCorner.CornerRadius = UDim.new(0, 8)
ActionCorner.Parent = ActionBtn

-- Кнопка РАЗВЕРНУТЬ (Компактный круглый виджет для телефонов)
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 50, 0, 50)
OpenBtn.Position = UDim2.new(0, 20, 0.2, 0)
OpenBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
OpenBtn.Text = "⚡"
OpenBtn.TextColor3 = Color3.fromRGB(0, 162, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 22
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0) -- Делаем кнопку идеально круглой
OpenCorner.Parent = OpenBtn

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Thickness = 2
OpenStroke.Color = Color3.fromRGB(0, 162, 255)
OpenStroke.Parent = OpenBtn

--------------------------------------------------------------------------------
-- АНИМАЦИИ И СВЕРТЫВАНИЕ GUI
--------------------------------------------------------------------------------

MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenBtn.Visible = true
end)

OpenBtn.MouseButton1Click:Connect(function()
    OpenBtn.Visible = false
    MainFrame.Visible = true
end)

--------------------------------------------------------------------------------
-- ДИНАМИЧЕСКИЙ СПИСОК КАМНЕЙ ИЗ WORKSPACE
--------------------------------------------------------------------------------

local function updateOreList()
    for _, child in ipairs(ScrollFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    
    local foundOres = {}
    
    for _, ore in ipairs(ORES_PATH:GetChildren()) do
        if not foundOres[ore.Name] then
            foundOres[ore.Name] = true
            
            -- Кастомный дизайн кнопок выбора руды
            local OreBtn = Instance.new("TextButton")
            OreBtn.Size = UDim2.new(1, -4, 0, 32)
            OreBtn.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
            OreBtn.Text = "  " .. ore.Name:upper()
            OreBtn.TextColor3 = Color3.fromRGB(140, 140, 150)
            OreBtn.Font = Enum.Font.GothamSemibold
            OreBtn.TextSize = 11
            OreBtn.TextXAlignment = Enum.TextXAlignment.Left
            OreBtn.Parent = ScrollFrame
            
            local BtnCorner = Instance.new("UICorner")
            BtnCorner.CornerRadius = UDim.new(0, 6)
            BtnCorner.Parent = OreBtn
            
            local BtnStroke = Instance.new("UIStroke")
            BtnStroke.Thickness = 1
            BtnStroke.Color = Color3.fromRGB(38, 38, 50)
            BtnStroke.Parent = OreBtn
            
            -- Логика выбора с изменением цвета
            OreBtn.MouseButton1Click:Connect(function()
                for _, b in ipairs(ScrollFrame:GetChildren()) do
                    if b:IsA("TextButton") then 
                        b.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
                        b.TextColor3 = Color3.fromRGB(140, 140, 150)
                        b:FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(38, 38, 50)
                    end
                end
                OreBtn.BackgroundColor3 = Color3.fromRGB(0, 162, 255, 0.1)
                OreBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                OreBtn.FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(0, 162, 255)
                _G.SelectedOreType = ore.Name
            end)
        end
    end
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
end

updateOreList()

--------------------------------------------------------------------------------
-- ЛОГИКА АВТО-ФАРМА (БЕГ + ANTI-STUCK)
--------------------------------------------------------------------------------

local function getClosestSelectedOre()
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return nil end
    local hrp = character.HumanoidRootPart
    local closestOre = nil
    local shortestDistance = math.huge
    
    for _, ore in ipairs(ORES_PATH:GetChildren()) do
        if ore.Name == _G.SelectedOreType then 
            local rockIndicator = ore:FindFirstChild("Rock")
            local vfxPart = ore:FindFirstChild("VFXPart")
            if rockIndicator and vfxPart and vfxPart:IsA("BasePart") then
                local distance = (hrp.Position - vfxPart.Position).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestOre = ore
                end
            end
        end
    end
    return closestOre
end

task.spawn(function()
    local lastPosition = Vector3.new(0,0,0)
    local stuckTimer = 0
    while true do
        task.wait(0.2)
        if _G.OreBotRunning and _G.SelectedOreType ~= "" then
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChild("Humanoid")
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            
            if humanoid and hrp then
                local currentOre = getClosestSelectedOre()
                if currentOre then
                    local targetPart = currentOre:FindFirstChild("VFXPart")
                    if targetPart then
                        while _G.OreBotRunning and currentOre:FindFirstChild("Rock") and currentOre:IsDescendantOf(workspace) do
                            humanoid:MoveTo(targetPart.Position)
                            task.wait(0.2)
                            
                            -- Проверка на застревание
                            local currentDistanceMoved = (hrp.Position - lastPosition).Magnitude
                            if currentDistanceMoved < 0.5 then
                                stuckTimer = stuckTimer + 0.2
                                if stuckTimer >= 1.4 then
                                    humanoid.Jump = true
                                    stuckTimer = 0
                                end
                            else
                                stuckTimer = 0 
                            end
                            lastPosition = hrp.Position
                            
                            if (hrp.Position - targetPart.Position).Magnitude < 4 then
                                stuckTimer = 0
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Логика переключения кнопки СТАРТ / СТОП
ActionBtn.MouseButton1Click:Connect(function()
    if _G.SelectedOreType == "" then return end
    _G.OreBotRunning = not _G.OreBotRunning
    
