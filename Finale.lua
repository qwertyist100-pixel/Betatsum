-- Читаем содержимое ClothingConfig
local RS = game:GetService("ReplicatedStorage")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0.92, 0, 0.78, 0)
Frame.Position = UDim2.new(0.04, 0, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
Title.Text = "📋 ClothingConfig содержимое"
Title.TextColor3 = Color3.fromRGB(200, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.Parent = Frame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -12, 1, -48)
Scroll.Position = UDim2.new(0, 6, 0, 42)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.Parent = Frame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 1)
Layout.Parent = Scroll

local function addLine(txt, col)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -8, 0, 20)
    L.BackgroundTransparency = 1
    L.Text = txt
    L.TextColor3 = col or Color3.fromRGB(200, 200, 200)
    L.Font = Enum.Font.Gotham
    L.TextSize = 10
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.TextTruncate = Enum.TextTruncate.AtEnd
    L.Parent = Scroll
    Scroll.CanvasSize = UDim2.new(0,0,0, Layout.AbsoluteContentSize.Y + 10)
end

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 10
CloseBtn.Parent = Frame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Читаем ClothingConfig
addLine("=== ClothingConfig ===", Color3.fromRGB(255,220,50))
local ok, data = pcall(function()
    return require(RS:FindFirstChild("ClothingConfig"))
end)
if ok and type(data) == "table" then
    addLine("Тип: таблица, записей: " .. #data .. " (array) / ?", Color3.fromRGB(80,255,120))
    -- Первые 30 записей
    local count = 0
    for k, v in pairs(data) do
        count = count + 1
        if count > 40 then addLine("...обрезано", Color3.fromRGB(150,150,150)) break end
        local vStr = ""
        if type(v) == "table" then
            for k2, v2 in pairs(v) do
                vStr = vStr .. tostring(k2) .. "=" .. tostring(v2) .. "  "
            end
        else
            vStr = tostring(v)
        end
        addLine("["..tostring(k).."] "..vStr, Color3.fromRGB(120,200,255))
    end
else
    addLine("ОШИБКА: " .. tostring(data), Color3.fromRGB(255,80,80))
end

-- Читаем TokyoClothingConfig
addLine("", Color3.fromRGB(255,255,255))
addLine("=== TokyoClothingConfig ===", Color3.fromRGB(255,220,50))
local ok2, data2 = pcall(function()
    return require(RS:FindFirstChild("TokyoClothingConfig"))
end)
if ok2 and type(data2) == "table" then
    local count = 0
    for k, v in pairs(data2) do
        count = count + 1
        if count > 40 then addLine("...обрезано", Color3.fromRGB(150,150,150)) break end
        local vStr = ""
        if type(v) == "table" then
            for k2, v2 in pairs(v) do
                vStr = vStr .. tostring(k2) .. "=" .. tostring(v2) .. "  "
            end
        else
            vStr = tostring(v)
        end
        addLine("["..tostring(k).."] "..vStr, Color3.fromRGB(120,200,255))
    end
else
    addLine("ОШИБКА: " .. tostring(data2), Color3.fromRGB(255,80,80))
end

-- Проверяем BillboardGui в workspace
addLine("", Color3.fromRGB(255,255,255))
addLine("=== BillboardGui в workspace (не игроки) ===", Color3.fromRGB(255,220,50))
local Players = game:GetService("Players")
local playerChars = {}
for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then playerChars[p.Character] = true end
end
local function isPlayer(obj)
    local c = obj.Parent
    while c do
        if playerChars[c] then return true end
        c = c.Parent
    end
    return false
end

local bbCount = 0
for _, obj in ipairs(workspace:GetDescendants()) do
    if obj:IsA("BillboardGui") and not isPlayer(obj) then
        bbCount = bbCount + 1
        local texts = ""
        for _, tc in ipairs(obj:GetDescendants()) do
            if tc:IsA("TextLabel") and tc.Text ~= "" then
                texts = texts .. '"' .. tc.Text .. '" '
            end
        end
        local parentName = obj.Parent and obj.Parent.Name or "?"
        addLine("BB[" .. obj.Name .. "] на:" .. parentName .. " текст:" .. texts,
            Color3.fromRGB(255, 180, 80))
        if bbCount >= 20 then
            addLine("...обрезано (всего найдено BillboardGui: больше 20)", Color3.fromRGB(150,150,150))
            break
        end
    end
end
if bbCount == 0 then
    addLine("BillboardGui не найдено!", Color3.fromRGB(255,80,80))
end

addLine("✅ Готово!", Color3.fromRGB(80,255,120))
