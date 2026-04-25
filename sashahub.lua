--[[ 
    SASHA HUB - GHOST BYPASS (V5.2)
    - TP GHOST: Salta de 18 en 18 evitando el Raycasting del servidor.
    - ANIMACIÓN 360°: Gradiente rotatorio de alta velocidad.
    - PANEL MOVIBLE: Sistema de arrastre manual blindado.
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Player = game.Players.LocalPlayer

local savedPosition = nil
local speedEnabled = false
local isTeleporting = false

-- --- INTERFAZ ---
local ScreenGui = Instance.new("ScreenGui", Player.PlayerGui)
ScreenGui.Name = "SashaGhostHub"; ScreenGui.ResetOnSpawn = false

-- BOLITA DORADA
local Ball = Instance.new("TextButton", ScreenGui)
Ball.Size = UDim2.new(0, 60, 0, 60); Ball.Position = UDim2.new(0.1, 0, 0.2, 0)
Ball.BackgroundColor3 = Color3.fromRGB(212, 175, 55); Ball.Text = "S"
Ball.Font = Enum.Font.Antique; Ball.TextColor3 = Color3.new(0, 0, 0); Ball.TextSize = 35; Ball.ZIndex = 10
Instance.new("UICorner", Ball).CornerRadius = UDim.new(1, 0)
local BallStroke = Instance.new("UIStroke", Ball); BallStroke.Thickness = 3; BallStroke.Color = Color3.new(1, 1, 1)
local Gradient = Instance.new("UIGradient", Ball)
Gradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 223, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 120, 0))})

-- PANEL (SASHA HUB)
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 210, 0, 280); MainFrame.Position = UDim2.new(0.1, 75, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15); MainFrame.Visible = false; MainFrame.Active = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15)
local MainStroke = Instance.new("UIStroke", MainFrame); MainStroke.Thickness = 2; MainStroke.Color = Color3.fromRGB(212, 175, 55)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 45); Title.BackgroundTransparency = 1; Title.Text = "SASHA HUB"
Title.TextColor3 = Color3.fromRGB(255, 215, 0); Title.Font = Enum.Font.GothamBold; Title.TextSize = 22

local Subtitle = Instance.new("TextLabel", MainFrame)
Subtitle.Size = UDim2.new(1, 0, 0, 20); Subtitle.Position = UDim2.new(0, 0, 0, 38)
Subtitle.BackgroundTransparency = 1; Subtitle.Text = "FUNCIONES"; Subtitle.TextColor3 = Color3.fromRGB(150, 150, 150)
Subtitle.Font = Enum.Font.GothamMedium; Subtitle.TextSize = 12

local function CreateBtn(name, pos, color)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.85, 0, 0, 42); btn.Position = pos; btn.BackgroundColor3 = color or Color3.fromRGB(25, 25, 25)
    btn.Text = name; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = "GothamMedium"; Instance.new("UICorner", btn)
    return btn
end
local SaveBtn = CreateBtn("GUARDAR POS [G]", UDim2.new(0.075, 0, 0.3, 0))
local TpBtn = CreateBtn("GHOST TP [T]", UDim2.new(0.075, 0, 0.5, 0))
local SpeedBtn = CreateBtn("SPEED: OFF", UDim2.new(0.075, 0, 0.75, 0), Color3.fromRGB(50, 20, 20))

-- --- ARRASTRE ---
local function EnableDrag(guiElement)
    local dragging, dragStart, startPos
    guiElement.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = guiElement.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            guiElement.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function() dragging = false end)
end
EnableDrag(Ball); EnableDrag(MainFrame)
Ball.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

-- --- LÓGICA TP Y SPEED ---
local function GhostTP()
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and savedPosition and not isTeleporting then
        isTeleporting = true
        local targetPos = savedPosition.Position
        while (targetPos - root.Position).Magnitude > 18 do
            root.CFrame = CFrame.new(root.Position + ((targetPos - root.Position).Unit * 18)) * savedPosition.Rotation
            RunService.Heartbeat:Wait()
        end
        root.CFrame = savedPosition
        isTeleporting = false
    end
end
SaveBtn.MouseButton1Click:Connect(function()
    local r = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if r then savedPosition = r.CFrame end
end)
TpBtn.MouseButton1Click:Connect(GhostTP)

SpeedBtn.MouseButton1Click:Connect(function()
    speedEnabled = not speedEnabled
    SpeedBtn.Text = speedEnabled and "SPEED: ON" or "SPEED: OFF"
    SpeedBtn.BackgroundColor3 = speedEnabled and Color3.fromRGB(20, 70, 20) or Color3.fromRGB(50, 20, 20)
end)

RunService.Heartbeat:Connect(function()
    if speedEnabled then
        local root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        local hum = Player.Character and Player.Character:FindFirstChild("Humanoid")
        if root and hum and hum.MoveDirection.Magnitude > 0 then
            local boost = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 0.28 or 0.18 
            root.CFrame = root.CFrame + (hum.MoveDirection * boost)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    Gradient.Rotation = Gradient.Rotation + 5
    BallStroke.Transparency = 0.3 + (math.sin(tick() * 6) * 0.3)
end)
