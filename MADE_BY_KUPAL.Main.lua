-- Combined Noclip + Save Teleport with a draggable GUI (MADE BY KUPAL)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()

local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,0,0,0) -- we set via offset only
frame.Position = UDim2.new(0.4, 0, 0.4, 0)
frame.Size = UDim2.new(0, 220, 0, 140)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BackgroundTransparency = 0.2
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 20)
title.Position = UDim2.new(0,0,0,0)
title.BackgroundTransparency = 1
title.Text = "MADE BY KUPAL"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 16
title.Parent = frame

-- Buttons
local noclipBtn = Instance.new("TextButton")
noclipBtn.Size = UDim2.new(0, 200, 0, 30)
noclipBtn.Position = UDim2.new(0, 10, 0, 30)
noclipBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
noclipBtn.TextColor3 = Color3.new(1,1,1)
noclipBtn.Text = "Toggle Noclip (Q)"
noclipBtn.Parent = frame

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(0, 200, 0, 30)
saveBtn.Position = UDim2.new(0, 10, 0, 70)
saveBtn.BackgroundColor3 = Color3.fromRGB(50,80,50)
saveBtn.TextColor3 = Color3.new(1,1,1)
saveBtn.Text = "Save Position"
saveBtn.Parent = frame

local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(0, 200, 0, 30)
tpBtn.Position = UDim2.new(0, 10, 0, 110)
tpBtn.BackgroundColor3 = Color3.fromRGB(80,50,50)
tpBtn.TextColor3 = Color3.new(1,1,1)
tpBtn.Text = "Teleport to Saved"
tpBtn.Parent = frame

-- Noclip logic
local noclip = false
UserInputService.InputBegan:Connect(function(inp, gpe)
    if not gpe and inp.KeyCode == Enum.KeyCode.Q then
        noclip = not noclip
    end
end)
noclipBtn.MouseButton1Click:Connect(function()
    noclip = not noclip
end)
RunService.Stepped:Connect(function()
    if noclip and player.Character then
        for _, part in pairs(player.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.CanCollide = false end)
            end
        end
    end
end)

-- Save & teleport logic
local savedPos = nil
saveBtn.MouseButton1Click:Connect(function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        savedPos = root.Position
        saveBtn.Text = "Saved!"
        wait(0.5)
        saveBtn.Text = "Save Position"
    end
end)
tpBtn.MouseButton1Click:Connect(function()
    if savedPos then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(savedPos)
        end
    end
end)

-- Improved dragging (scale + offset safe) per DevForum tutorial :contentReference[oaicite:1]{index=1}
local dragging, dragInput, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

