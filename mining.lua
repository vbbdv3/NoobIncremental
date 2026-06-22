-- Сервисы Roblox
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local ORES_PATH = workspace:WaitForChild("__GAME_CONTENT"):WaitForChild("Ores")

-- Глобальные переменные управления
_G.OreBotRunning = false
_G.SelectedOreType = ""

--------------------------------------------------------------------------------
-- СОЗДАНИЕ ИНТЕРФЕЙСА (Адаптирован под Mobile/Эмуляторы)
--------------------------------------------------------------------------------

-- Родительский контейнер в защищенном CoreGui (чтобы не удалялся при смерти)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OreBotGUI"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 180, 0, 220)
MainFrame.Position = UDim2.new(0.5, -90, 0.4, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Позволяет двигать пальцем на телефоне
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "ORE BOT"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = MainFrame

-- Кнопка СВЕРНУТЬ (Внутри главного окна)
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 25, 0, 25)
MinimizeBtn.Position = UDim2.new(1, -30, 0, 3)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.Font = Enum.Font.SourceSansBold
MinimizeBtn.TextSize = 18
MinimizeBtn.Parent = MainFrame

local MinBtnCorner = Instance.new("UICorner")
MinBtnCorner.CornerRadius = UDim.new(0, 4)
MinBtnCorner.Parent = MinimizeBtn

-- Контейнер со списком камней (ScrollingFrame)
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -20, 1, -80)
ScrollFrame.Position = UDim2.new(0, 10, 0, 35)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = ScrollFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Кнопка СТАРТ / СТОП
local ActionBtn = Instance.new("TextButton")
ActionBtn.Size = UDim2.new(1, -20, 0, 35)
ActionBtn.Position = UDim2.new(0, 10, 1, -45)
ActionBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113) -- Зеленая
ActionBtn.Text = "СТАРТ"
ActionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ActionBtn.Font = Enum.Font.SourceSansBold
ActionBtn.TextSize = 16
ActionBtn.Parent = MainFrame

local ActionCorner = Instance.new("UICorner")
ActionCorner.CornerRadius = UDim.new(0, 6)
ActionCorner.Parent = ActionBtn

-- Маленький квадратик для РАЗВЕРТЫВАНИЯ (Скрыт по умолчанию)
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenBtn"
OpenBtn.Size = UDim2.new(0, 40, 0, 40)
OpenBtn.Position = UDim2.new(0, 10, 0.1, 0) -- Слева вверху экрана
OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
OpenBtn.Text = "🤖"
OpenBtn.TextSize = 20
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 8)
OpenCorner.Parent = OpenBtn

--------------------------------------------------------------------------------
-- ЛОГИКА СВЕРТЫВАНИЯ / РАЗВЕРТЫВАНИЯ (Под Mobile)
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
-- АВТО-ПОИСК ВСЕХ ТИПОВ КАМНЕЙ НА КАРТЕ
--------------------------------------------------------------------------------

local function updateOreList()
    -- Очищаем старые кнопки
    for _, child in ipairs(ScrollFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    
    local foundOres = {}
    
    -- Сканируем папку Ores на уникальные имена
    for _, ore in ipairs(ORES_PATH:GetChildren()) do
        if not foundOres[ore.Name] then
            foundOres[ore.Name] = true
            
            -- Создаем кнопку для каждого типа камня
            local OreBtn = Instance.new("TextButton")
            OreBtn.Size = UDim2.new(1, -5, 0, 30)
            OreBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
            OreBtn.Text = ore.Name
            OreBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
            OreBtn.Font = Enum.Font.SourceSans
            OreBtn.TextSize = 14
            OreBtn.Parent = ScrollFrame
            
            local BtnCorner = Instance.new("UICorner")
            BtnCorner.CornerRadius = UDim.new(0, 4)
            BtnCorner.Parent = OreBtn
            
            -- Выбор камня при клике
            OreBtn.MouseButton1Click:Connect(function()
                -- Сбрасываем цвета у остальных
                for _, b in ipairs(ScrollFrame:GetChildren()) do
                    if b:IsA("TextButton") then b.BackgroundColor3 = Color3.fromRGB(45, 45, 50) end
                end
                -- Подсвечиваем выбранный
                OreBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
                _G.SelectedOreType = ore.Name
            end)
        end
    end
    
    -- Корректируем размер скролла под количество кнопок
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
end

-- Первичное сканирование папки
updateOreList()

--------------------------------------------------------------------------------
-- ЛОГИКА СТАРТА / СТОПА БОТА
--------------------------------------------------------------------------------

local function getClosestSelectedOre()
    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return nil end
    
    local hrp = character.HumanoidRootPart
    local closestOre = nil
    local shortestDistance = math.huge
    
    for _, ore in ipairs(ORES_PATH:GetChildren()) do
        -- Проверка на точное совпадение с выбранным в GUI типом камня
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

-- Главный цикл перемещения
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
                            
                            -- Anti-Stuck логика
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

-- Переключение кнопки СТАРТ / СТОП
ActionBtn.MouseButton1Click:Connect(function()
    if _G.SelectedOreType == "" then
        ActionBtn.Text = "ВЫБЕРИТЕ РУДУ!"
        task.wait(1)
        if not _G.OreBotRunning then ActionBtn.Text = "СТАРТ" end
        return
    end

    _G.OreBotRunning = not _G.OreBotRunning
    
    if _G.OreBotRunning then
        ActionBtn.Text = "СТОП"
        ActionBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60) -- Красная
    else
        ActionBtn.Text = "СТАРТ"
        ActionBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113) -- Зеленая
        
        -- Тормозим персонажа при остановке
