-- СУПЕР КОЛЛИЗИИ v9 | РАБОЧАЯ ВЕРСИЯ С ГОРИЗОНТАЛЬНЫМ ФЛИНГОМ

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local UIS = game:GetService("UserInputService")

local RADIUS = 25
local FORCE = 999999
local ENABLED = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FlungGui"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 200, 0, 50)
btn.Position = UDim2.new(0.5, -100, 0.8, -25)
btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "КОЛЛИЗИИ: ВЫКЛ"
btn.TextSize = 18
btn.Font = Enum.Font.GothamBold
btn.BorderSizePixel = 0
btn.BackgroundTransparency = 0.2
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

-- Перетаскивание
local drag = false
local startMouse = nil
local startBtn = nil

btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        startMouse = UIS:GetMouseLocation()
        startBtn = btn.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = UIS:GetMouseLocation() - startMouse
        btn.Position = UDim2.new(
            startBtn.X.Scale, startBtn.X.Offset + delta.X,
            startBtn.Y.Scale, startBtn.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

btn.MouseButton1Click:Connect(function()
    if not drag then
        ENABLED = not ENABLED
        if ENABLED then
            btn.Text = "КОЛЛИЗИИ: ВКЛ"
            btn.BackgroundColor3 = Color3.fromRGB(30, 200, 30)
        else
            btn.Text = "КОЛЛИЗИИ: ВЫКЛ"
            btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
        end
    end
end)

-- ФУНКЦИЯ ФЛИНГА (ТОЧНО КАК В РАБОЧЕЙ v5, НО С ГОРИЗОНТАЛЬНЫМ УКЛОНОМ)
local function yeet(targetPlayer)
    local char = targetPlayer.Character
    if not char then return end

    local bodyParts = {}
    for _, v in pairs(char:GetChildren()) do
        if v:IsA("BasePart") then
            table.insert(bodyParts, v)
        end
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    local myChar = LocalPlayer.Character
    if not myChar then return end
    local myHRP = myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    -- Направление ОТ МЕНЯ (горизонтальное, но с небольшим верхом)
    local dir = (hrp.Position - myHRP.Position)
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(math.random(-1,1), 0.3, math.random(-1,1))
    end
    dir = dir.Unit

    local hugeVelocity = dir * FORCE

    -- Телепорт чуть вверх
    hrp.CFrame = hrp.CFrame + Vector3.new(0, 50, 0)

    -- Velocity
    hrp.Velocity = hugeVelocity
    hrp.AssemblyLinearVelocity = hugeVelocity

    -- Все части
    for _, part in pairs(bodyParts) do
        pcall(function()
            part.Velocity = hugeVelocity
            part.AssemblyLinearVelocity = hugeVelocity
        end)
    end

    -- BodyVelocity
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1, 1, 1) * 9e9
    bv.Velocity = hugeVelocity
    bv.Parent = hrp

    -- BodyAngularVelocity
    local bav = Instance.new("BodyAngularVelocity")
    bav.MaxTorque = Vector3.new(1, 1, 1) * 9e9
    bav.AngularVelocity = Vector3.new(9999, 9999, 9999)
    bav.Parent = hrp

    -- Humanoid state
    if hum then
        hum.PlatformStand = true
        task.wait(0.1)
        pcall(function() hum.PlatformStand = false end)
    end

    task.delay(0.4, function()
        pcall(function()
            if bv then bv:Destroy() end
            if bav then bav:Destroy() end
        end)
    end)
end

-- ЦИКЛ
RunService.Heartbeat:Connect(function()
    if not ENABLED then return end

    pcall(function()
        local myChar = LocalPlayer.Character
        if not myChar then return end
        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end
        local myPos = myHRP.Position

        for _, player in pairs(Players:GetPlayers()) do
            if player == LocalPlayer then continue end
            local theirChar = player.Character
            if not theirChar then continue end
            local theirHRP = theirChar:FindFirstChild("HumanoidRootPart")
            if not theirHRP then continue end

            local dist = (theirHRP.Position - myPos).Magnitude
            if dist <= RADIUS then
                yeet(player)
            end
        end
    end)
end)

print("СКРИПТ v9 ЗАГРУЖЕН")
