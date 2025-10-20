local P = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local WS = game:GetService("Workspace")
local D = false
local DesyncLevel = 500
local PingThreshold = 0.05

local C_GUI = Instance.new("ScreenGui")
C_GUI.Parent = P:WaitForChild("PlayerGui")

local T = Instance.new("TextButton")
T.Name = "AdvancedDesync"
T.Size = UDim2.new(0, 150, 0, 50)
T.Position = UDim2.new(0.8, -75, 0.9, -25) 
T.TextColor3 = Color3.fromRGB(255, 255, 255)
T.Text = "Desync Start" 
T.Font = Enum.Font.SourceSansBold
T.TextSize = 20
T.Parent = C_GUI

local function anti_die_loop()
 while D do
 local char = P.Character
 if char and char:FindFirstChild("Humanoid") then
 local humanoid = char.Humanoid
 if humanoid.Health < 100 and humanoid.MaxHealth > 0 then
 humanoid.Health = humanoid.MaxHealth
 end
 end
 wait(0.1) 
 end
end

local function R(dt)
 local h = (os.clock() % 1)
 T.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
end

RS:BindToRenderStep("RStep", Enum.RenderPriority.Camera.Value + 1, R)

local function stop_desync(HRP)
 if RS:IsBound("DesyncStep") then
 RS:UnbindFromRenderStep("DesyncStep")
 end
 D = false
 T.Text = "Desync Start"

 if HRP and HRP.Parent then
 HRP:SetNetworkOwner(P) 
 end
end

local function desync_loop()
 if not D or not P.Character or not P.Character:FindFirstChild("HumanoidRootPart") then 
 return 
 end

 local HRP = P.Character.HumanoidRootPart
 if not HRP then return end

 local OriginalCFrame = HRP.CFrame

 HRP:SetNetworkOwner(nil)

 local ClientCFrame = OriginalCFrame 

 local ServerCFrame = OriginalCFrame * CFrame.new(0, -DesyncLevel, 0)

 pcall(function()
 HRP.CFrame = ServerCFrame 
 end)

 HRP.CFrame = ClientCFrame

 HRP:SetNetworkOwner(P) 

 wait(PingThreshold) 

 HRP:SetNetworkOwner(nil)
 HRP.Velocity = Vector3.new(0, 0, 0)
 HRP:SetNetworkOwner(P)
end

local function start_desync(char)
 if D then return end
 D = true
 T.Text = "Active"

 coroutine.resume(coroutine.create(anti_die_loop))

 local HRP = char:WaitForChild("HumanoidRootPart", 5)
 if not HRP then stop_desync(nil); return end

 HRP:SetNetworkOwner(nil)
 wait(0.1)
 HRP:SetNetworkOwner(P)

 RS:BindToRenderStep("DesyncStep", Enum.RenderPriority.Camera.Value - 1, desync_loop)
end

T.MouseButton1Click:Connect(function()
 local char = P.Character or P.CharacterAdded:Wait()
 local HRP = char and char:FindFirstChild("HumanoidRootPart")

 if D then
 stop_desync(HRP)
 else
 start_desync(char)
 end
end)

P.CharacterAdded:Connect(function(char)
 if D then
 stop_desync(nil) 
 wait(0.5) 
 start_desync(char)
 end
end)
