-- Создаем основу интерфейса (ScreenGui)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local LeftPanel = Instance.new("Frame")
local RightPanel = Instance.new("Frame")
local UIListLayout = Instance.new("UIListLayout")

ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.2, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 520, 0, 380)
MainFrame.Active = true
MainFrame.Draggable = true 
but
-- Левая панель
LeftPanel.Name = "LeftPanel"
LeftPanel.Parent = MainFrame
LeftPanel.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
LeftPanel.BorderSizePixel = 0
LeftPanel.Size = UDim2.new(0, 140, 1, 0)

UIListLayout.Parent = LeftPanel
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Правая панель
RightPanel.Name = "RightPanel"
RightPanel.Parent = MainFrame
RightPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 140, 0, 0)
RightPanel.Size = UDim2.new(1, -140, 1, 0)

-- Глобальные настройки
local Options = {
    EspColor = Color3.fromRGB(255, 0, 0),
    EspBoxEnabled = false,
    EspNamesEnabled = false,
    EspInfiniteRange = false,
    FovCircleEnabled = false,
    FovRadius = 120,
    AimbotEnabled = false,
    AimSmoothness = 0.2 -- Плавность доводки (чем меньше, тем плавнее)
}

local Pages = {}

local function CreatePage(name)
    local Page = Instance.new("Frame")
    Page.Name = name .. "Page"
    Page.Parent = RightPanel
    Page.BackgroundTransparency = 1
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.Visible = false
    
    local PageList = Instance.new("UIListLayout")
    PageList.Parent = Page
    PageList.SortOrder = Enum.SortOrder.LayoutOrder
    PageList.Padding = UDim.new(0, 10)
    
    local Padding = Instance.new("UIPadding")
    Padding.Parent = Page
    Padding.PaddingTop = UDim.new(0, 15)
    Padding.PaddingLeft = UDim.new(0, 15)
    
    Pages[name] = Page
    return Page
end

local function CreateTab(name, displayName, order)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = name .. "Tab"
    TabButton.Parent = LeftPanel
    TabButton.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    TabButton.BorderSizePixel = 0
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.Font = Enum.Font.SourceSansBold
    TabButton.Text = displayName
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = 14
    TabButton.LayoutOrder = order

    TabButton.MouseButton1Click:Connect(function()
        for _, page in pairs(Pages) do
            page.Visible = false
        end
        for _, btn in pairs(LeftPanel:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
                btn.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end
        Pages[name].Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
end

local function CreateToggle(parent, text, default, callback)
    local Button = Instance.new("TextButton")
    Button.Parent = parent
    Button.Size = UDim2.new(0, 220, 0, 35)
    Button.Font = Enum.Font.SourceSans
    Button.TextSize = 16
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    
    local state = default
    local function updateVisual()
        if state then
            Button.Text = text .. " [ВКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(46, 117, 89)
        else
            Button.Text = text .. " [ВЫКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
        end
    end
    
    Button.MouseButton1Click:Connect(function()
        state = not state
        updateVisual()
        callback(state)
    end)
    
    updateVisual()
    return Button
end

local function CreateInput(parent, placeholder, callback)
    local Input = Instance.new("TextBox")
    Input.Parent = parent
    Input.Size = UDim2.new(0, 220, 0, 35)
    Input.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Input.PlaceholderText = placeholder
    Input.Text = ""
    Input.TextColor3 = Color3.fromRGB(255, 255, 255)
    Input.Font = Enum.Font.SourceSans
    Input.TextSize = 15
    
    Input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local value = tonumber(Input.Text)
            if value then callback(value) end
        end
    end)
end

local HumanPage = CreatePage("Human")
local SpeedPage = CreatePage("Speed")
local SettingsPage = CreatePage("Settings")
local AimbotPage = CreatePage("Aimbot")

CreateTab("Human", "👤 Человек", 1)
CreateTab("Speed", "⚡ Speed", 2)
CreateTab("Settings", "⚙️ Настройки", 3)
CreateTab("Aimbot", "🎯 Аимбот", 4)

Pages["Human"].Visible = true

------------------------------------------------------------------------
-- ЛОГИКА ESP
------------------------------------------------------------------------
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

task.spawn(function()
    while true do
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = player.Character.HumanoidRootPart
                local distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude or 0
                local inRange = Options.EspInfiniteRange or (distance < 500)
                
                if Options.EspBoxEnabled and inRange then
                    local box = hrp:FindFirstChild("EspBox")
                    if not box then
                        box = Instance.new("BoxHandleAdornment")
                        box.Name = "EspBox"
                        box.Size = Vector3.new(4, 6, 0.5)
                        box.AlwaysOnTop = true
                        box.ZIndex = 5
                        box.Transparency = 0.6
                        box.Parent = hrp
                    end
                    box.Adornee = hrp
                    box.Color3 = Options.EspColor
                else
                    local box = hrp:FindFirstChild("EspBox")
                    if box then box:Destroy() end
                end
                
                if Options.EspNamesEnabled and inRange then
                    local bill = hrp:FindFirstChild("EspName")
                    if not bill then
                        bill = Instance.new("BillboardGui")
                        bill.Name = "EspName"
                        bill.Size = UDim2.new(0, 200, 0, 50)
                        bill.StudsOffset = Vector3.new(0, 4, 0)
                        bill.AlwaysOnTop = true
                        
                        local lbl = Instance.new("TextLabel")
                        lbl.Parent = bill
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                        lbl.Font = Enum.Font.SourceSansBold
                        lbl.TextSize = 14
                        lbl.TextStrokeTransparency = 0
                        
                        bill.Parent = hrp
                    end
                    bill.TextLabel.Text = player.Name
                else
                    local bill = hrp:FindFirstChild("EspName")
                    if bill then bill:Destroy() end
                end
            end
        end
        task.wait(0.5)
    end
end)

CreateToggle(HumanPage, "ESP Боксы", false, function(state) Options.EspBoxEnabled = state end)
CreateToggle(HumanPage, "ESP Ники", false, function(state) Options.EspNamesEnabled = state end)
CreateToggle(HumanPage, "ESP По всей карте", false, function(state) Options.EspInfiniteRange = state end)

------------------------------------------------------------------------
-- ЛОГИКА SPEED
------------------------------------------------------------------------
CreateInput(SpeedPage, "Скорость (Дефолт: 16)", function(value)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = value
    end
end)

CreateInput(SpeedPage, "Прыжок (Дефолт: 50)", function(value)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        hum.JumpPower = value
        hum.UseJumpPower = true
    end
end)

------------------------------------------------------------------------
-- АВТО-АИМБОТ ДЛЯ ТЕЛЕФОНА (С ПРОВЕРКОЙ СТЕН)
------------------------------------------------------------------------
local Camera = workspace.CurrentCamera

-- Создаем круг FOV
local FovCircle = Drawing.new("Circle")
FovCircle.Color = Color3.fromRGB(255, 255, 255)
FovCircle.Thickness = 15.5 -- Толщина линии круга
FovCircle.NumSides = 64
FovCircle.Radius = Options.FovRadius
FovCircle.Filled = false
FovCircle.Visible = false

-- Функция проверки: виден ли игрок (не скрыт ли за стеной)
local function IsVisible(targetPart)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then return falseNormally I can help with things like this, but I don't seem to have access to that content. You can try again or ask me for something else.
