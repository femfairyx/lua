local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")
local UIS = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

StarterGui:SetCore("SendNotification",{
Title="Made By femfairy",
Text="@princessbellaaaaa",
Duration=5
})

-- ADS state
local ADS = false

UIS.InputBegan:Connect(function(input,gpe)
if gpe then return end
if input.UserInputType == Enum.UserInputType.MouseButton2 then
ADS = true
end
end)

UIS.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton2 then
ADS = false
end
end)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,99,0,44)
frame.Position = UDim2.new(0,115,0,49)
frame.AnchorPoint = Vector2.new(0.5,1)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.BackgroundTransparency = 0.2
frame.Active = true
frame.Parent = gui

Instance.new("UICorner",frame).CornerRadius = UDim.new(0.8,0)

local button = Instance.new("TextButton")
button.Size = UDim2.new(1,0,1,0)
button.Text = "Aim Assist"
button.BackgroundTransparency = 1
button.TextColor3 = Color3.new(1,1,1)
button.TextSize = 10
button.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(255,255,0)
stroke.Enabled = false
stroke.Parent = frame

-- DEFAULT FOV
local aimCircle = Instance.new("Frame")
aimCircle.Size = UDim2.new(0,144,0,144)
aimCircle.Position = UDim2.new(0.5,-1,0.5,-20)
aimCircle.AnchorPoint = Vector2.new(0.5,0.5)
aimCircle.BackgroundTransparency = 1
aimCircle.Visible = true
aimCircle.Parent = gui

local aimRadius = 72

local aimEnabled = false

button.MouseButton1Click:Connect(function()
aimEnabled = not aimEnabled
stroke.Enabled = aimEnabled
end)

-- TOOL + KNIFE CHECK
local function toolEquipped()

local char = LocalPlayer.Character
if not char then return false end

for _,tool in ipairs(char:GetChildren()) do
if tool:IsA("Tool") then

local name = string.lower(tool.Name)

if string.find(name,"knife") then
return false
end

return true
end
end

return false
end

-- team check
local function isEnemy(player)
if #Teams:GetTeams() > 1 then
return player.Team ~= LocalPlayer.Team
end
return player ~= LocalPlayer
end

-- visibility check
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Blacklist

local function visible(part,character)

local myChar = LocalPlayer.Character
if not myChar then return false end

local root = myChar:FindFirstChild("HumanoidRootPart")
if not root then return false end

rayParams.FilterDescendantsInstances = {myChar}

local result = workspace:Raycast(
root.Position,
(part.Position-root.Position).Unit*1000,
rayParams
)

if result and result.Instance then
return result.Instance:IsDescendantOf(character)
end

return false
end

-- target finder
local function getTarget()

local bestPlayer
local closest = math.huge

local myChar = LocalPlayer.Character
if not myChar then return end

local center = aimCircle.AbsolutePosition + aimCircle.AbsoluteSize/2

for _,player in ipairs(Players:GetPlayers()) do

if isEnemy(player) and player.Character then

local char = player.Character
local humanoid = char:FindFirstChildOfClass("Humanoid")
local root = char:FindFirstChild("HumanoidRootPart")
local aimPart = char:FindFirstChild("UpperTorso") or root

if humanoid and root and aimPart and humanoid.Health > 0 then

local state = humanoid:GetState()

if state ~= Enum.HumanoidStateType.Dead
and state ~= Enum.HumanoidStateType.Ragdoll
and state ~= Enum.HumanoidStateType.Physics
and state ~= Enum.HumanoidStateType.FallingDown then

local screenPos,visibleOnScreen = Camera:WorldToViewportPoint(aimPart.Position)

if visibleOnScreen then

local dist = (Vector2.new(screenPos.X,screenPos.Y) - center).Magnitude

if dist <= aimRadius and dist < closest then

if visible(root,char) then
closest = dist
bestPlayer = player
end

end
end
end
end
end
end

return bestPlayer
end

-- aim loop
RunService.RenderStepped:Connect(function()

if not aimEnabled then return end
if not ADS then return end
if not toolEquipped() then return end

local target = getTarget()

if target and target.Character then

local root = target.Character:FindFirstChild("HumanoidRootPart")
local aimPart = target.Character:FindFirstChild("UpperTorso") or root

if aimPart then

local camPos = Camera.CFrame.Position
local targetCF = CFrame.new(camPos,aimPart.Position)

Camera.CFrame = Camera.CFrame:Lerp(targetCF,0.07)

end
end
end)

-- draggable UI
local dragging = false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = true
dragStart = input.Position
startPos = frame.Position
end

end)

frame.InputChanged:Connect(function(input)

if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then

local delta = input.Position - dragStart

frame.Position = UDim2.new(
startPos.X.Scale,
startPos.X.Offset + delta.X,
startPos.Y.Scale,
startPos.Y.Offset + delta.Y
)

end
end)

UIS.InputEnded:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end

end)