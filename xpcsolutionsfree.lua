-- XPC Solutions v4 - Silent Aim Edition
-- South Bronx Edition
-- True Silent Aim (bullets go to head, no mouse movement)
-- UI: Blanco y Negro, Grande, Rectangular, Toggles persistentes

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")

-- ========== CONFIGURACIÓN GLOBAL ==========
local Config = {
    Combat = {
        SilentAim = false,
        SilentKey = Enum.UserInputType.MouseButton2,
        FOV = 150,
        ShowFOV = false,
        AimPart = "Head",
        PartOptions = {"Head", "Torso", "HumanoidRootPart", "Random"}
    },
    Visuals = {
        Enabled = false,
        Boxes = true,
        Skeletons = true,
        Names = true,
        Distance = true,
        TeamCheck = false,
        BoxColor = Color3.fromRGB(255, 255, 255),
        SkeletonColor = Color3.fromRGB(200, 200, 200),
        NameColor = Color3.fromRGB(255, 255, 255),
        FriendColor = Color3.fromRGB(100, 180, 255)
    },
    World = {
        Friends = {}
    },
    Settings = {
        ToggleKey = Enum.KeyCode.Insert,
        Noclip = false
    }
}

-- ========== UI - BLANCO Y NEGRO ==========

local SG = Instance.new("ScreenGui")
SG.Name = "XPC_Solutions_v4"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = game.CoreGui

-- Main Frame - GRANDE Y RECTANGULAR
local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 500, 0, 650)
MainFrame.Position = UDim2.new(0.5, -250, 0.05, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
MainFrame.ClipsDescendants = true
MainFrame.Parent = SG

-- Sombra
local Shadow = Instance.new("ImageLabel")
Shadow.Name = "Shadow"
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.BackgroundTransparency = 1
Shadow.Position = UDim2.new(0.5, 0, 0.5, 0)
Shadow.Size = UDim2.new(1, 40, 1, 40)
Shadow.ZIndex = -1
Shadow.Image = "rbxassetid://5554236805"
Shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
Shadow.ImageTransparency = 0.8
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
Shadow.Parent = MainFrame

-- ===== TOP BAR =====
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 55)
TopBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = MainFrame

local dragging = false
local dragStart = nil
local startPos = nil

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local Logo = Instance.new("TextLabel")
Logo.Name = "Logo"
Logo.Size = UDim2.new(0, 250, 1, 0)
Logo.Position = UDim2.new(0, 20, 0, 0)
Logo.BackgroundTransparency = 1
Logo.Text = "XPC SOLUTIONS"
Logo.TextColor3 = Color3.fromRGB(0, 0, 0)
Logo.TextSize = 28
Logo.Font = Enum.Font.GothamBlack
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = TopBar

local SubLogo = Instance.new("TextLabel")
SubLogo.Name = "Sub"
SubLogo.Size = UDim2.new(0, 200, 1, 0)
SubLogo.Position = UDim2.new(0, 240, 0, 5)
SubLogo.BackgroundTransparency = 1
SubLogo.Text = "v4 - SILENT AIM"
SubLogo.TextColor3 = Color3.fromRGB(80, 80, 80)
SubLogo.TextSize = 12
SubLogo.Font = Enum.Font.GothamBold
SubLogo.TextXAlignment = Enum.TextXAlignment.Left
SubLogo.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -45, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 22
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar

-- ===== NAVEGACIÓN =====
local NavBar = Instance.new("Frame")
NavBar.Name = "NavBar"
NavBar.Size = UDim2.new(1, 0, 0, 50)
NavBar.Position = UDim2.new(0, 0, 0, 55)
NavBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
NavBar.BorderSizePixel = 0
NavBar.Parent = MainFrame

local NavLine = Instance.new("Frame")
NavLine.Size = UDim2.new(1, -40, 0, 2)
NavLine.Position = UDim2.new(0, 20, 1, 0)
NavLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
NavLine.BorderSizePixel = 0
NavLine.Parent = NavBar

local function CreateNavButton(name, position, width)
    local btn = Instance.new("TextButton")
    btn.Name = name.."Btn"
    btn.Size = UDim2.new(0, width or 110, 0, 38)
    btn.Position = UDim2.new(0, position, 0, 6)
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(180, 180, 180)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.Parent = NavBar
    return btn
end

local CombatBtn = CreateNavButton("COMBAT", 10, 110)
local VisualsBtn = CreateNavButton("VISUALS", 130, 110)
local WorldBtn = CreateNavButton("WORLD", 250, 110)
local SettingsBtn = CreateNavButton("SETTINGS", 370, 120)

-- ===== CONTENIDO =====
local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Name = "Content"
ContentFrame.Size = UDim2.new(1, -30, 1, -125)
ContentFrame.Position = UDim2.new(0, 15, 0, 115)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.ScrollBarThickness = 6
ContentFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
ContentFrame.ScrollBarImageTransparency = 0.5
ContentFrame.Parent = MainFrame

-- ===== FUNCIONES DE UI =====

local toggleStates = {}

local function CreateToggle(name, configPath, default, parent, yPos)
    local toggle = Instance.new("Frame")
    toggle.Name = name
    toggle.Size = UDim2.new(1, -10, 0, 45)
    toggle.Position = UDim2.new(0, 5, 0, yPos)
    toggle.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    toggle.BorderSizePixel = 1
    toggle.BorderColor3 = Color3.fromRGB(40, 40, 40)
    toggle.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggle
    
    local switchBg = Instance.new("Frame")
    switchBg.Size = UDim2.new(0, 45, 0, 22)
    switchBg.Position = UDim2.new(1, -55, 0.5, -11)
    switchBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    switchBg.BorderSizePixel = 1
    switchBg.BorderColor3 = Color3.fromRGB(60, 60, 60)
    switchBg.Parent = toggle
    
    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 18, 0, 18)
    circle.Position = UDim2.new(0, 2, 0.5, -9)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.BorderSizePixel = 0
    circle.Parent = switchBg
    
    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.Parent = toggle
    
    local enabled
    if toggleStates[configPath] ~= nil then
        enabled = toggleStates[configPath]
    else
        enabled = default
        toggleStates[configPath] = default
    end
    
    if enabled then
        switchBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        switchBg.BorderColor3 = Color3.fromRGB(255, 255, 255)
        circle.Position = UDim2.new(0, 25, 0.5, -9)
        circle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    end
    
    click.MouseButton1Click:Connect(function()
        enabled = not enabled
        toggleStates[configPath] = enabled
        
        local keys = string.split(configPath, ".")
        local config = Config
        for i = 1, #keys - 1 do
            config = config[keys[i]]
        end
        config[keys[#keys]] = enabled
        
        if enabled then
            TweenService:Create(switchBg, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderColor3 = Color3.fromRGB(255, 255, 255)
            }):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {
                Position = UDim2.new(0, 25, 0.5, -9),
                BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            }):Play()
        else
            TweenService:Create(switchBg, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                BorderColor3 = Color3.fromRGB(60, 60, 60)
            }):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {
                Position = UDim2.new(0, 2, 0.5, -9),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            }):Play()
        end
    end)
    
    return toggle
end

-- Slider
local function CreateSlider(name, configPath, default, min, max, parent, yPos)
    local frame = Instance.new("Frame")
    frame.Name = name.."Slider"
    frame.Size = UDim2.new(1, -10, 0, 55)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 0.5, 0)
    label.Position = UDim2.new(0, 15, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.4, 0, 0.5, 0)
    valueLabel.Position = UDim2.new(0.6, 0, 0, 5)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    valueLabel.TextSize = 16
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame
    
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -30, 0, 5)
    bar.Position = UDim2.new(0, 15, 0.7, -2.5)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    bar.BorderSizePixel = 1
    bar.BorderColor3 = Color3.fromRGB(60, 60, 60)
    bar.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    
    local value = default
    local dragging = false
    
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            local pos = UserInputService:GetMouseLocation()
            local barPos = bar.AbsolutePosition
            local barSize = bar.AbsoluteSize.X
            local ratio = math.clamp((pos.X - barPos.X) / barSize, 0, 1)
            value = math.floor(min + (max - min) * ratio)
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            valueLabel.Text = tostring(value)
            
            local keys = string.split(configPath, ".")
            local config = Config
            for i = 1, #keys - 1 do
                config = config[keys[i]]
            end
            config[keys[#keys]] = value
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = UserInputService:GetMouseLocation()
            local barPos = bar.AbsolutePosition
            local barSize = bar.AbsoluteSize.X
            local ratio = math.clamp((pos.X - barPos.X) / barSize, 0, 1)
            value = math.floor(min + (max - min) * ratio)
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            valueLabel.Text = tostring(value)
            
            local keys = string.split(configPath, ".")
            local config = Config
            for i = 1, #keys - 1 do
                config = config[keys[i]]
            end
            config[keys[#keys]] = value
        end
    end)
    
    return frame
end

-- Selector de tecla - CORREGIDO: ahora acepta 6 parámetros
local function CreateKeySelector(name, configPath, default, parent, yPos)
    local frame = Instance.new("Frame")
    frame.Name = name.."Key"
    frame.Size = UDim2.new(1, -10, 0, 45)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    -- Obtener el nombre de la tecla actual
    local currentKey = default
    local keyName = "Right Click"
    if typeof(currentKey) == "EnumItem" then
        if currentKey.EnumType == Enum.KeyCode then
            keyName = currentKey.Name
        elseif currentKey.EnumType == Enum.UserInputType then
            if currentKey == Enum.UserInputType.MouseButton1 then
                keyName = "Left Click"
            elseif currentKey == Enum.UserInputType.MouseButton2 then
                keyName = "Right Click"
            elseif currentKey == Enum.UserInputType.MouseButton3 then
                keyName = "Middle Click"
            end
        end
    end
    
    local keyBtn = Instance.new("TextButton")
    keyBtn.Size = UDim2.new(0, 100, 0, 28)
    keyBtn.Position = UDim2.new(1, -110, 0.5, -14)
    keyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    keyBtn.BorderSizePixel = 1
    keyBtn.BorderColor3 = Color3.fromRGB(60, 60, 60)
    keyBtn.Text = keyName
    keyBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    keyBtn.TextSize = 11
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.Parent = frame
    
    local listening = false
    
    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        keyBtn.Text = "..."
        keyBtn.TextColor3 = Color3.fromRGB(255, 255, 0)
        keyBtn.BorderColor3 = Color3.fromRGB(255, 255, 0)
    end)
    
    UserInputService.InputBegan:Connect(function(input)
        if listening then
            listening = false
            local newKeyName = ""
            local keyValue = nil
            
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                newKeyName = "Left Click"
                keyValue = Enum.UserInputType.MouseButton1
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                newKeyName = "Right Click"
                keyValue = Enum.UserInputType.MouseButton2
            elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                newKeyName = "Middle Click"
                keyValue = Enum.UserInputType.MouseButton3
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                newKeyName = input.KeyCode.Name
                keyValue = input.KeyCode
            end
            
            if keyValue then
                keyBtn.Text = newKeyName
                keyBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
                keyBtn.BorderColor3 = Color3.fromRGB(60, 60, 60)
                
                local keys = string.split(configPath, ".")
                local config = Config
                for i = 1, #keys - 1 do
                    config = config[keys[i]]
                end
                config[keys[#keys]] = keyValue
            end
        end
    end)
    
    return frame
end

-- Selector de partes
local function CreatePartSelector(name, configPath, options, parent, yPos)
    local frame = Instance.new("Frame")
    frame.Name = name.."Selector"
    frame.Size = UDim2.new(1, -10, 0, 45)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    -- Obtener valor actual
    local keys = string.split(configPath, ".")
    local config = Config
    for i = 1, #keys - 1 do
        config = config[keys[i]]
    end
    local currentValue = config[keys[#keys]]
    
    local dropdown = Instance.new("TextButton")
    dropdown.Size = UDim2.new(0, 130, 0, 28)
    dropdown.Position = UDim2.new(1, -140, 0.5, -14)
    dropdown.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    dropdown.BorderSizePixel = 1
    dropdown.BorderColor3 = Color3.fromRGB(60, 60, 60)
    dropdown.Text = currentValue
    dropdown.TextColor3 = Color3.fromRGB(200, 200, 200)
    dropdown.TextSize = 11
    dropdown.Font = Enum.Font.GothamBold
    dropdown.Parent = frame
    
    local index = 1
    for i, opt in ipairs(options) do
        if opt == currentValue then index = i break end
    end
    
    dropdown.MouseButton1Click:Connect(function()
        index = index + 1
        if index > #options then index = 1 end
        dropdown.Text = options[index]
        
        local keys = string.split(configPath, ".")
        local config = Config
        for i = 1, #keys - 1 do
            config = config[keys[i]]
        end
        config[keys[#keys]] = options[index]
    end)
    
    return frame
end

-- Color Picker
local function CreateColorPicker(name, configPath, defaultColor, parent, yPos)
    local frame = Instance.new("Frame")
    frame.Name = name.."Color"
    frame.Size = UDim2.new(1, -10, 0, 45)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.Position = UDim2.new(0, 15, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local preview = Instance.new("Frame")
    preview.Size = UDim2.new(0, 28, 0, 28)
    preview.Position = UDim2.new(1, -38, 0.5, -14)
    preview.BackgroundColor3 = defaultColor
    preview.BorderSizePixel = 2
    preview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    preview.Parent = frame
    
    local colors = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(255, 50, 50),
        Color3.fromRGB(50, 255, 50),
        Color3.fromRGB(50, 50, 255),
        Color3.fromRGB(255, 255, 50),
        Color3.fromRGB(255, 50, 255),
        Color3.fromRGB(50, 255, 255),
        Color3.fromRGB(200, 200, 200)
    }
    
    for i, color in ipairs(colors) do
        local colorBtn = Instance.new("TextButton")
        colorBtn.Size = UDim2.new(0, 22, 0, 22)
        colorBtn.Position = UDim2.new(1, -(38 + (i) * 26), 0.5, -11)
        colorBtn.BackgroundColor3 = color
        colorBtn.BorderSizePixel = 1
        colorBtn.BorderColor3 = Color3.fromRGB(80, 80, 80)
        colorBtn.Text = ""
        colorBtn.Parent = frame
        
        colorBtn.MouseButton1Click:Connect(function()
            preview.BackgroundColor3 = color
            
            local keys = string.split(configPath, ".")
            local config = Config
            for i = 1, #keys - 1 do
                config = config[keys[i]]
            end
            config[keys[#keys]] = color
        end)
    end
    
    return frame
end

-- ===== PÁGINAS =====

local currentPage = "COMBAT"

local function ClearContent()
    for _, child in pairs(ContentFrame:GetChildren()) do
        child:Destroy()
    end
end

-- Página COMBAT
local function ShowCombat()
    ClearContent()
    local yPos = 0
    
    CreateToggle("Silent Aim", "Combat.SilentAim", false, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateKeySelector("Activation Key", "Combat.SilentKey", Config.Combat.SilentKey, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Show FOV", "Combat.ShowFOV", false, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateSlider("FOV Size", "Combat.FOV", Config.Combat.FOV, 10, 500, ContentFrame, yPos)
    yPos = yPos + 60
    
    CreatePartSelector("Aim Part", "Combat.AimPart", Config.Combat.PartOptions, ContentFrame, yPos)
    yPos = yPos + 50
    
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 20)
end

-- Página VISUALS
local function ShowVisuals()
    ClearContent()
    local yPos = 0
    
    CreateToggle("ESP Enabled", "Visuals.Enabled", false, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Boxes", "Visuals.Boxes", true, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Skeletons", "Visuals.Skeletons", true, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Names", "Visuals.Names", true, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Distance", "Visuals.Distance", true, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Team Check", "Visuals.TeamCheck", false, ContentFrame, yPos)
    yPos = yPos + 50
    
    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(1, -30, 0, 2)
    sep.Position = UDim2.new(0, 15, 0, yPos)
    sep.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sep.BorderSizePixel = 0
    sep.Parent = ContentFrame
    yPos = yPos + 20
    
    CreateColorPicker("Box Color", "Visuals.BoxColor", Config.Visuals.BoxColor, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateColorPicker("Skeleton Color", "Visuals.SkeletonColor", Config.Visuals.SkeletonColor, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateColorPicker("Name Color", "Visuals.NameColor", Config.Visuals.NameColor, ContentFrame, yPos)
    yPos = yPos + 50
    
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 20)
end

-- Página WORLD
local function ShowWorld()
    ClearContent()
    local yPos = 0
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 35)
    title.Position = UDim2.new(0, 5, 0, yPos)
    title.BackgroundTransparency = 1
    title.Text = "PLAYER LIST"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBlack
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = ContentFrame
    yPos = yPos + 40
    
    local playerList = Instance.new("ScrollingFrame")
    playerList.Name = "PlayerList"
    playerList.Size = UDim2.new(1, -10, 0, 400)
    playerList.Position = UDim2.new(0, 5, 0, yPos)
    playerList.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
    playerList.BorderSizePixel = 1
    playerList.BorderColor3 = Color3.fromRGB(40, 40, 40)
    playerList.ScrollBarThickness = 6
    playerList.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    playerList.ScrollBarImageTransparency = 0.5
    playerList.Parent = ContentFrame
    
    local playerY = 0
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local playerFrame = Instance.new("Frame")
            playerFrame.Name = plr.Name
            playerFrame.Size = UDim2.new(1, -10, 0, 40)
            playerFrame.Position = UDim2.new(0, 5, 0, playerY)
            playerFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
            playerFrame.BorderSizePixel = 1
            playerFrame.BorderColor3 = Color3.fromRGB(30, 30, 30)
            playerFrame.Parent = playerList
            
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(0.7, 0, 1, 0)
            nameLabel.Position = UDim2.new(0, 15, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = plr.Name
            nameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
            nameLabel.TextSize = 14
            nameLabel.Font = Enum.Font.Gotham
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Parent = playerFrame
            
            local friendBtn = Instance.new("TextButton")
            friendBtn.Size = UDim2.new(0, 70, 0, 28)
            friendBtn.Position = UDim2.new(1, -80, 0.5, -14)
            friendBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            friendBtn.BorderSizePixel = 1
            friendBtn.BorderColor3 = Color3.fromRGB(60, 60, 60)
            friendBtn.Text = "Friend"
            friendBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
            friendBtn.TextSize = 11
            friendBtn.Font = Enum.Font.GothamBold
            friendBtn.Parent = playerFrame
            
            if Config.World.Friends[plr.Name] then
                friendBtn.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
                friendBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
                friendBtn.Text = "✓ Friend"
            end
            
            friendBtn.MouseButton1Click:Connect(function()
                if Config.World.Friends[plr.Name] then
                    Config.World.Friends[plr.Name] = nil
                    friendBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                    friendBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
                    friendBtn.Text = "Friend"
                else
                    Config.World.Friends[plr.Name] = true
                    friendBtn.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
                    friendBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
                    friendBtn.Text = "✓ Friend"
                end
            end)
            
            playerY = playerY + 45
        end
    end
    
    playerList.CanvasSize = UDim2.new(0, 0, 0, playerY + 10)
    yPos = yPos + 410
    
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 20)
end

-- Página SETTINGS
local function ShowSettings()
    ClearContent()
    local yPos = 0
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -10, 0, 35)
    title.Position = UDim2.new(0, 5, 0, yPos)
    title.BackgroundTransparency = 1
    title.Text = "SETTINGS"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBlack
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = ContentFrame
    yPos = yPos + 40
    
    CreateKeySelector("Toggle UI Key", "Settings.ToggleKey", Config.Settings.ToggleKey, ContentFrame, yPos)
    yPos = yPos + 50
    
    CreateToggle("Noclip (Wall Only)", "Settings.Noclip", false, ContentFrame, yPos)
    yPos = yPos + 50
    
    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -20, 0, 40)
    info.Position = UDim2.new(0, 10, 0, yPos)
    info.BackgroundTransparency = 1
    info.Text = "Noclip atraviesa paredes pero respeta el piso"
    info.TextColor3 = Color3.fromRGB(150, 150, 150)
    info.TextSize = 12
    info.Font = Enum.Font.Gotham
    info.TextWrapped = true
    info.Parent = ContentFrame
    yPos = yPos + 45
    
    ContentFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 20)
end

-- ===== NAVEGACIÓN =====
local function ResetNavButtons()
    CombatBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    CombatBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    VisualsBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    VisualsBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    WorldBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    WorldBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    SettingsBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    SettingsBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
end

local function HighlightNav(btn)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextColor3 = Color3.fromRGB(0, 0, 0)
end

CombatBtn.MouseButton1Click:Connect(function()
    currentPage = "COMBAT"
    ResetNavButtons()
    HighlightNav(CombatBtn)
    ShowCombat()
end)

VisualsBtn.MouseButton1Click:Connect(function()
    currentPage = "VISUALS"
    ResetNavButtons()
    HighlightNav(VisualsBtn)
    ShowVisuals()
end)

WorldBtn.MouseButton1Click:Connect(function()
    currentPage = "WORLD"
    ResetNavButtons()
    HighlightNav(WorldBtn)
    ShowWorld()
end)

SettingsBtn.MouseButton1Click:Connect(function()
    currentPage = "SETTINGS"
    ResetNavButtons()
    HighlightNav(SettingsBtn)
    ShowSettings()
end)

ShowCombat()
HighlightNav(CombatBtn)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -20, 0, 25)
Info.Position = UDim2.new(0, 10, 1, -30)
Info.BackgroundTransparency = 1
Info.Text = "INSERT para toggle • XPC v4"
Info.TextColor3 = Color3.fromRGB(100, 100, 100)
Info.TextSize = 11
Info.Font = Enum.Font.Gotham
Info.Parent = MainFrame

CloseBtn.MouseButton1Click:Connect(function()
    SG:Destroy()
    Config.Combat.SilentAim = false
    Config.Visuals.Enabled = false
    Config.Settings.Noclip = false
end)

UserInputService.InputBegan:Connect(function(k)
    if k.KeyCode == Config.Settings.ToggleKey then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ===== SILENT AIM SYSTEM =====

local FOV_Circle = Drawing.new("Circle")
FOV_Circle.Visible = false
FOV_Circle.Thickness = 2
FOV_Circle.Color = Color3.fromRGB(255, 255, 255)
FOV_Circle.Filled = false
FOV_Circle.NumSides = 64

local ESP_Objects = {}

local function CreateESP(plr)
    if plr == LocalPlayer then return end
    
    local data = {
        BoxLines = {},
        SkeletonLines = {},
        NameText = Drawing.new("Text"),
        DistanceText = Drawing.new("Text")
    }
    
    for i = 1, 4 do
        local line = Drawing.new("Line")
        line.Thickness = 1.5
        line.Color = Config.Visuals.BoxColor
        line.Visible = false
        data.BoxLines[i] = line
    end
    
    for i = 1, 5 do
        local line = Drawing.new("Line")
        line.Thickness = 1.2
        line.Color = Config.Visuals.SkeletonColor
        line.Visible = false
        data.SkeletonLines[i] = line
    end
    
    data.NameText.Size = 14
    data.NameText.Font = 2
    data.NameText.Color = Config.Visuals.NameColor
    data.NameText.Outline = true
    data.NameText.OutlineColor = Color3.fromRGB(0, 0, 0)
    data.NameText.Visible = false
    
    data.DistanceText.Size = 12
    data.DistanceText.Font = 1
    data.DistanceText.Color = Color3.fromRGB(200, 200, 200)
    data.DistanceText.Outline = true
    data.DistanceText.OutlineColor = Color3.fromRGB(0, 0, 0)
    data.DistanceText.Visible = false
    
    ESP_Objects[plr] = data
end

for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end

Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(p)
    if ESP_Objects[p] then
        for _, line in pairs(ESP_Objects[p].BoxLines) do line:Remove() end
        for _, line in pairs(ESP_Objects[p].SkeletonLines) do line:Remove() end
        ESP_Objects[p].NameText:Remove()
        ESP_Objects[p].DistanceText:Remove()
        ESP_Objects[p] = nil
    end
end)

local function GetClosestToMouse()
    local closest, shortest = nil, Config.Combat.FOV
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local aimPartName = Config.Combat.AimPart
            if aimPartName == "Random" then
                local parts = {"Head", "Torso", "HumanoidRootPart", "UpperTorso", "LowerTorso"}
                aimPartName = parts[math.random(1, #parts)]
            end
            
            local part = plr.Character:FindFirstChild(aimPartName)
            if not part then
                part = plr.Character:FindFirstChild("Head")
            end
            
            if part then
                if Config.Visuals.TeamCheck and plr.Team == LocalPlayer.Team then continue end
                if Config.World.Friends[plr.Name] then continue end
                
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                    if dist < shortest then
                        shortest = dist
                        closest = part
                    end
                end
            end
        end
    end
    return closest
end

local function SilentAim(target)
    if not target then return end
    
    local tools = LocalPlayer.Backpack:GetChildren()
    for _, tool in pairs(LocalPlayer.Character:GetChildren()) do
        if tool:IsA("Tool") then
            table.insert(tools, tool)
        end
    end
    
    for _, tool in pairs(tools) do
        for _, script in pairs(tool:GetDescendants()) do
            if script:IsA("LocalScript") then
                pcall(function()
                    for _, upvalue in pairs(getupvalues(script)) do
                        if type(upvalue) == "table" then
                            if upvalue.Target then upvalue.Target = target end
                            if upvalue.Hit then upvalue.Hit = target.Position end
                            if upvalue.aimPosition then upvalue.aimPosition = target.Position end
                        end
                    end
                end)
            end
        end
    end
    
    local mouse = LocalPlayer:GetMouse()
    if mouse then
        pcall(function()
            mouse.Target = target
            mouse.TargetFilter = target.Parent
        end)
    end
end

local isHolding = false

UserInputService.InputBegan:Connect(function(input)
    local keyPressed = false
    if Config.Combat.SilentKey and typeof(Config.Combat.SilentKey) == "EnumItem" then
        if Config.Combat.SilentKey.EnumType == Enum.KeyCode then
            keyPressed = input.KeyCode == Config.Combat.SilentKey
        elseif Config.Combat.SilentKey.EnumType == Enum.UserInputType then
            keyPressed = input.UserInputType == Config.Combat.SilentKey
        end
    end
    
    if keyPressed and Config.Combat.SilentAim then
        isHolding = true
        local target = GetClosestToMouse()
        if target then SilentAim(target) end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    local keyReleased = false
    if Config.Combat.SilentKey and typeof(Config.Combat.SilentKey) == "EnumItem" then
        if Config.Combat.SilentKey.EnumType == Enum.KeyCode then
            keyReleased = input.KeyCode == Config.Combat.SilentKey
        elseif Config.Combat.SilentKey.EnumType == Enum.UserInputType then
            keyReleased = input.UserInputType == Config.Combat.SilentKey
        end
    end
    
    if keyReleased then isHolding = false end
end)

-- ===== NOCLIP =====

local noclipConnection = nil

local function StartNoclip()
    if noclipConnection then noclipConnection:Disconnect() end
    
    noclipConnection = RunService.Stepped:Connect(function()
        if not Config.Settings.Noclip then
            if noclipConnection then
                noclipConnection:Disconnect()
                noclipConnection = nil
            end
            return
        end
        
        local character = LocalPlayer.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local parts = {}
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                table.insert(parts, part)
            end
        end
        
        local floorY = 0
        local ray = Ray.new(hrp.Position, Vector3.new(0, -100, 0))
        local hit, pos = workspace:FindPartOnRay(ray, character)
        if hit then
            floorY = pos.Y + 3
        end
        
        for _, part in pairs(parts) do
            if part.Position.Y > floorY then
                part.CanCollide = false
            else
                part.CanCollide = true
            end
        end
    end)
end

if Config.Settings.Noclip then
    StartNoclip()
end

-- ===== MAIN LOOP =====

RunService.RenderStepped:Connect(function()
    local mousePos = UserInputService:GetMouseLocation()
    
    FOV_Circle.Position = mousePos
    FOV_Circle.Radius = Config.Combat.FOV
    FOV_Circle.Visible = Config.Combat.ShowFOV
    
    if Config.Combat.ShowFOV then
        local target = GetClosestToMouse()
        FOV_Circle.Color = target and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
    end
    
    if isHolding and Config.Combat.SilentAim then
        local target = GetClosestToMouse()
        if target then SilentAim(target) end
    end
    
    if not Config.Visuals.Enabled then
        for _, data in pairs(ESP_Objects) do
            for _, line in pairs(data.BoxLines) do line.Visible = false end
            for _, line in pairs(data.SkeletonLines) do line.Visible = false end
            data.NameText.Visible = false
            data.DistanceText.Visible = false
        end
        return
    end
    
    for plr, data in pairs(ESP_Objects) do
        pcall(function()
            if not plr.Parent then
                for _, line in pairs(data.BoxLines) do line.Visible = false end
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                data.NameText.Visible = false
                data.DistanceText.Visible = false
                return
            end
            
            local char = plr.Character
            if not char then
                for _, line in pairs(data.BoxLines) do line.Visible = false end
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                data.NameText.Visible = false
                data.DistanceText.Visible = false
                return
            end
            
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            local hum = char:FindFirstChildOfClass("Humanoid")
            
            if not (hrp and head and hum and hum.Health > 0) then
                for _, line in pairs(data.BoxLines) do line.Visible = false end
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                data.NameText.Visible = false
                data.DistanceText.Visible = false
                return
            end
            
            if Config.Visuals.TeamCheck and plr.Team == LocalPlayer.Team then
                for _, line in pairs(data.BoxLines) do line.Visible = false end
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                data.NameText.Visible = false
                data.DistanceText.Visible = false
                return
            end
            
            local isFriend = Config.World.Friends[plr.Name] ~= nil
            
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
            
            if not onScreen then
                for _, line in pairs(data.BoxLines) do line.Visible = false end
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                data.NameText.Visible = false
                data.DistanceText.Visible = false
                return
            end
            
            local boxColor = isFriend and Config.Visuals.FriendColor or Config.Visuals.BoxColor
            local skeletonColor = isFriend and Config.Visuals.FriendColor or Config.Visuals.SkeletonColor
            local nameColor = isFriend and Config.Visuals.FriendColor or Config.Visuals.NameColor
            
            if Config.Visuals.Names then
                data.NameText.Position = Vector2.new(pos.X, headPos.Y - 35)
                data.NameText.Text = plr.Name
                data.NameText.Color = nameColor
                data.NameText.Visible = true
            else
                data.NameText.Visible = false
            end
            
            if Config.Visuals.Distance then
                local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude)
                data.DistanceText.Position = Vector2.new(pos.X, headPos.Y - 18)
                data.DistanceText.Text = tostring(dist) .. "m"
                data.DistanceText.Visible = true
            else
                data.DistanceText.Visible = false
            end
            
            if Config.Visuals.Boxes then
                local height = math.abs(headPos.Y - legPos.Y)
                local width = height * 0.6
                local x = pos.X - width / 2
                local y = pos.Y - height / 2
                
                data.BoxLines[1].From = Vector2.new(x, y)
                data.BoxLines[1].To = Vector2.new(x + width, y)
                data.BoxLines[2].From = Vector2.new(x + width, y)
                data.BoxLines[2].To = Vector2.new(x + width, y + height)
                data.BoxLines[3].From = Vector2.new(x + width, y + height)
                data.BoxLines[3].To = Vector2.new(x, y + height)
                data.BoxLines[4].From = Vector2.new(x, y + height)
                data.BoxLines[4].To = Vector2.new(x, y)
                
                for _, line in pairs(data.BoxLines) do
                    line.Color = boxColor
                    line.Visible = true
                end
            else
                for _, line in pairs(data.BoxLines) do line.Visible = false end
            end
            
            if Config.Visuals.Skeletons then
                local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                local leftArm = char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm")
                local rightArm = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm")
                local leftLeg = char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg")
                local rightLeg = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg")
                
                if torso then
                    local torsoPos = Camera:WorldToViewportPoint(torso.Position)
                    local headV = Camera:WorldToViewportPoint(head.Position)
                    
                    data.SkeletonLines[1].From = Vector2.new(headV.X, headV.Y)
                    data.SkeletonLines[1].To = Vector2.new(torsoPos.X, torsoPos.Y)
                    data.SkeletonLines[1].Color = skeletonColor
                    data.SkeletonLines[1].Visible = true
                    
                    if leftArm then
                        local lPos = Camera:WorldToViewportPoint(leftArm.Position)
                        data.SkeletonLines[2].From = Vector2.new(torsoPos.X, torsoPos.Y)
                        data.SkeletonLines[2].To = Vector2.new(lPos.X, lPos.Y)
                        data.SkeletonLines[2].Color = skeletonColor
                        data.SkeletonLines[2].Visible = true
                    else
                        data.SkeletonLines[2].Visible = false
                    end
                    
                    if rightArm then
                        local rPos = Camera:WorldToViewportPoint(rightArm.Position)
                        data.SkeletonLines[3].From = Vector2.new(torsoPos.X, torsoPos.Y)
                        data.SkeletonLines[3].To = Vector2.new(rPos.X, rPos.Y)
                        data.SkeletonLines[3].Color = skeletonColor
                        data.SkeletonLines[3].Visible = true
                    else
                        data.SkeletonLines[3].Visible = false
                    end
                    
                    if leftLeg then
                        local lPos = Camera:WorldToViewportPoint(leftLeg.Position)
                        data.SkeletonLines[4].From = Vector2.new(torsoPos.X, torsoPos.Y)
                        data.SkeletonLines[4].To = Vector2.new(lPos.X, lPos.Y)
                        data.SkeletonLines[4].Color = skeletonColor
                        data.SkeletonLines[4].Visible = true
                    else
                        data.SkeletonLines[4].Visible = false
                    end
                    
                    if rightLeg then
                        local rPos = Camera:WorldToViewportPoint(rightLeg.Position)
                        data.SkeletonLines[5].From = Vector2.new(torsoPos.X, torsoPos.Y)
                        data.SkeletonLines[5].To = Vector2.new(rPos.X, rPos.Y)
                        data.SkeletonLines[5].Color = skeletonColor
                        data.SkeletonLines[5].Visible = true
                    else
                        data.SkeletonLines[5].Visible = false
                    end
                else
                    for _, line in pairs(data.SkeletonLines) do line.Visible = false end
                end
            else
                for _, line in pairs(data.SkeletonLines) do line.Visible = false end
            end
        end)
    end
end)

print("=== XPC Solutions v4 - Silent Aim Edition ===")
print("UI: Blanco y Negro | Tamaño: 500x650")
print("Toggles persistentes entre pestañas")
print("Presiona INSERT para toggle UI")
