-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- CHARACTER
local function getChar()
	return player.Character or player.CharacterAdded:Wait()
end

local char = getChar()
local hrp = char:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(c)
	char = c
	hrp = c:WaitForChild("HumanoidRootPart")
end)

-- VARIÁVEIS
local running = true
local delayTime = 7

-- ================= NOCLIP =================
local noclipConnection = nil

local function enableNoclip()
	if noclipConnection then return end
	noclipConnection = RunService.Stepped:Connect(function()
		if char then
			for _, v in pairs(char:GetDescendants()) do
				if v:IsA("BasePart") then
					v.CanCollide = false
				end
			end
		end
	end)
end

local function disableNoclip()
	if noclipConnection then
		noclipConnection:Disconnect()
		noclipConnection = nil
	end
	if char then
		for _, v in pairs(char:GetDescendants()) do
			if v:IsA("BasePart") then
				v.CanCollide = true
			end
		end
	end
end

-- ================= FLY =================
local flyConnection = nil
local flyForce = nil
local FlySpeed = 50
local ControlModule = require(player:WaitForChild("PlayerScripts").PlayerModule.ControlModule)

local function enableFly()
	if flyForce then return end

	flyForce = Instance.new("BodyVelocity")
	flyForce.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	flyForce.Velocity = Vector3.zero
	flyForce.Parent = hrp

	flyConnection = RunService.RenderStepped:Connect(function()
		if not flyForce then return end
		flyForce.Velocity = Vector3.zero

		local moveDir = ControlModule:GetMoveVector()
		flyForce.Velocity += camera.CFrame.RightVector * moveDir.X * FlySpeed
		flyForce.Velocity -= camera.CFrame.LookVector * moveDir.Z * FlySpeed
	end)
end

local function disableFly()
	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end
	if flyForce then
		flyForce:Destroy()
		flyForce = nil
	end
end

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "ButterflyFarm"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 260, 0, 190)
frame.Position = UDim2.new(0.5, -130, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

-- TEXTO TOPO
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -20, 0, 25)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "Made By Mel"
title.TextColor3 = Color3.fromRGB(200,200,200)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Center

-- BOTÃO LOOP
local toggleBtn = Instance.new("TextButton", frame)
toggleBtn.Size = UDim2.new(0, 220, 0, 40)
toggleBtn.Position = UDim2.new(0, 20, 0, 35)
toggleBtn.Text = "DESLIGAR LOOP"
toggleBtn.BackgroundColor3 = Color3.fromRGB(70,70,70)
toggleBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", toggleBtn)

-- VELOCIDADE
local speedBox = Instance.new("TextBox", frame)
speedBox.Size = UDim2.new(0, 220, 0, 35)
speedBox.Position = UDim2.new(0, 20, 0, 85)
speedBox.PlaceholderText = "Velocidade (ex: 0.5)"
speedBox.Text = tostring(delayTime)
speedBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
speedBox.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", speedBox)

-- FECHAR
local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.new(0, 220, 0, 30)
closeBtn.Position = UDim2.new(0, 20, 0, 135)
closeBtn.Text = "FECHAR"
closeBtn.BackgroundColor3 = Color3.fromRGB(120,40,40)
closeBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", closeBtn)

-- ================= LOOP PRINCIPAL =================
task.spawn(function()
	while true do
		if running then
			local folder = workspace:WaitForChild("Map"):WaitForChild("Butterflies")
			local character = getChar()
			local tool = character:FindFirstChildOfClass("Tool")

			for _, obj in ipairs(folder:GetDescendants()) do
				if not running then break end
				if obj:IsA("BasePart") and obj.Name == "Butterfly" then
					hrp.CFrame = obj.CFrame * CFrame.new(0, 3, 0)
					task.wait(0.15)

					if tool then
						tool:Activate()
					end

					task.wait(delayTime)
				end
			end
		end
		task.wait(0.1)
	end
end)

-- ================= EVENTOS =================
toggleBtn.MouseButton1Click:Connect(function()
	running = not running
	toggleBtn.Text = running and "DESLIGAR LOOP" or "LIGAR LOOP"

	if running then
		enableNoclip()
		enableFly()
	else
		disableNoclip()
		disableFly()
	end
end)

speedBox.FocusLost:Connect(function()
	local value = tonumber(speedBox.Text)
	if value and value > 0 then
		delayTime = value
	else
		speedBox.Text = tostring(delayTime)
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	running = false
	disableNoclip()
	disableFly()
	gui:Destroy()
end)

-- ================= AUTO START =================
enableNoclip()
enableFly()
