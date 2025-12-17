local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local player = game:GetService("Players").LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

local function showNotification(title, text, duration)
    Rayfield:Notify({
        Title = title,
        Content = text,
        Duration = duration or 3,
        Image = 4483362458,
    })
end

local Window = Rayfield:CreateWindow({
    Name = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name,
    LoadingTitle = "Ant Simulator 2 | bazz",
    LoadingSubtitle = "",
    ConfigurationSaving = {
        Enabled = false,
        FolderName = "bazz",
        FileName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = true
    },
    KeySystem = false,
    KeySettings = {
        Title = "Untitled",
        Subtitle = "Key System",
        Note = "No method of obtaining the key is provided",
        FileName = "Key",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = {"CamilaBella"}
    }
})

local SettingsTab = Window:CreateTab("Settings")

local antsSpeedInput = 16
local swimSpeedInput = 16
local toolsSpeedInput = 16

SettingsTab:CreateInput({
    Name = "Ants Move Speed",
    PlaceholderText = "16",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        antsSpeedInput = tonumber(Text) or 16
    end,
})

SettingsTab:CreateInput({
    Name = "Swim Speed",
    PlaceholderText = "16",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        swimSpeedInput = tonumber(Text) or 16
    end,
})

SettingsTab:CreateInput({
    Name = "Tools Speed",
    PlaceholderText = "16",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        toolsSpeedInput = tonumber(Text) or 16
    end,
})

SettingsTab:CreateButton({
    Name = "Apply Stats",
    Callback = function()
        local stats = game:GetService("Players").LocalPlayer.All_Stats
        
        local success1 = pcall(function()
            stats["Ants Movespeed"].Value = antsSpeedInput
        end)
        
        local success2 = pcall(function()
            stats["Swim Speed"].Value = swimSpeedInput
        end)
        
        local success3 = pcall(function()
            stats["Tools Speed"].Value = toolsSpeedInput
        end)
        
        if success1 and success2 and success3 then
            showNotification("✅ Success", "Stats applied successfully!", 3)
            print("✅ Stats applied:")
            print("  Ants Movespeed: " .. antsSpeedInput)
            print("  Swim Speed: " .. swimSpeedInput)
            print("  Tools Speed: " .. toolsSpeedInput)
        else
            showNotification("❌ Error", "Failed to apply stats", 4)
            warn("❌ Error applying stats")
        end
    end,
})

local function getBaseNumber()
    local numero = nil
    for _, v in pairs(workspace.Anthills:GetDescendants()) do
        if v.Name == "Owner" then
            if v.Value == game.Players.LocalPlayer.Name then
                numero = v.Parent
            end
        end
    end
    return numero
end

local function getMyBasePlatform()
    for _, anthill in pairs(workspace.Anthills:GetChildren()) do
        local platform = anthill:FindFirstChild("Platform")
        if platform then
            local owner = platform:FindFirstChild("Owner")
            if owner and owner:IsA("StringValue") and owner.Value == game.Players.LocalPlayer.Name then
                return platform
            end
        end
    end
    return nil
end

local function getBasePart()
    local platform = getMyBasePlatform()
    if platform then
        return platform:IsA("BasePart") and platform or platform:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function convertMyBase()
    local basePart = getBasePart()
    if not basePart then
        showNotification("❌ Error", "Base not found", 4)
        warn("❌ Base not found")
        return
    end
    root.CFrame = basePart.CFrame + Vector3.new(0, 5, 0)
    
    wait(0.5)
    
    local platform = getMyBasePlatform()
    if not platform then
        showNotification("❌ Error", "Platform for conversion not found", 4)
        warn("❌ Platform for conversion not found")
        return
    end

    local args = {
        [1] = "ActionCall",
        [2] = "Anthill",
        [3] = platform
    }

    local success, result = pcall(function()
        return game:GetService("ReplicatedStorage").Events.Server_Function:InvokeServer(unpack(args))
    end)
    
    if success then
        showNotification("✅ Success", "Conversion started!", 3)
        print("✅ Conversion started!")
    else
        showNotification("❌ Error", "Conversion failed: " .. tostring(result), 5)
        warn("❌ Error during conversion:", result)
    end
end

local Main = Window:CreateTab("Teleport")

Main:CreateButton({
    Name = "Base",
    Callback = function()
        local basePart = getBasePart()
        if not basePart then
            showNotification("❌ Error", "Base not found", 4)
            warn("❌ Base not found")
            return
        end
        root.CFrame = basePart.CFrame + Vector3.new(0, 5, 0)
        showNotification("✅ Teleported", "Teleported to your base", 2)
    end,
})

Main:CreateButton({
    Name = "Base & Convert",
    Callback = function()
        convertMyBase()
    end,
})

Main:CreateButton({
    Name = "First shop",
    Callback = function()
        local FirstShop = workspace.Map.Shops.FirstShop.Platform
        if FirstShop then
            root.CFrame = FirstShop.CFrame
            showNotification("✅ Teleported", "Teleported to First Shop", 2)
        else
            showNotification("❌ Error", "First Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Second shop",
    Callback = function()
        local SecondShop = workspace.Map.Shops.SecondShop.Platform
        if SecondShop then
            root.CFrame = SecondShop.CFrame
            showNotification("✅ Teleported", "Teleported to Second Shop", 2)
        else
            showNotification("❌ Error", "Second Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Egg shop",
    Callback = function()
        local EggShop = workspace.Map.Shops.EggShop.Platform
        if EggShop then
            root.CFrame = EggShop.CFrame
            showNotification("✅ Teleported", "Teleported to Egg Shop", 2)
        else
            showNotification("❌ Error", "Egg Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Weapon shop",
    Callback = function()
        local WeaponShop = workspace.Map.Shops.WeaponShop.Platform
        if WeaponShop then
            root.CFrame = WeaponShop.CFrame
            showNotification("✅ Teleported", "Teleported to Weapon Shop", 2)
        else
            showNotification("❌ Error", "Weapon Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Cookie shop",
    Callback = function()
        local CookieShop = workspace.Map.Shops.CookieShop.Platform
        if CookieShop then
            root.CFrame = CookieShop.CFrame
            showNotification("✅ Teleported", "Teleported to Cookie Shop", 2)
        else
            showNotification("❌ Error", "Cookie Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Top shop",
    Callback = function()
        local TopShop = workspace.Map.Shops.TopShop.Platform
        if TopShop then
            root.CFrame = TopShop.CFrame
            showNotification("✅ Teleported", "Teleported to Top Shop", 2)
        else
            showNotification("❌ Error", "Top Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Ticket shop",
    Callback = function()
        local TicketShop = workspace.Map.Shops.Tickethop.Part
        if TicketShop then
            root.CFrame = TicketShop.CFrame
            showNotification("✅ Teleported", "Teleported to Ticket Shop", 2)
        else
            showNotification("❌ Error", "Ticket Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Blue shop",
    Callback = function()
        local BlueShop = workspace.Map.Shops.BlueShop.Platform
        if BlueShop then
            root.CFrame = BlueShop.CFrame
            showNotification("✅ Teleported", "Teleported to Blue Shop", 2)
        else
            showNotification("❌ Error", "Blue Shop not found", 4)
        end
    end,
})

Main:CreateButton({
    Name = "Red shop",
    Callback = function()
        local RedShop = workspace.Map.Shops.RedShop.Platform
        if RedShop then
            root.CFrame = RedShop.CFrame
            showNotification("✅ Teleported", "Teleported to Red Shop", 2)
        else
            showNotification("❌ Error", "Red Shop not found", 4)
        end
    end,
})

local Farm = Window:CreateTab("Farm")

local farmActive = false
local recordActive = false
local loopActive = false
local farmConnection = nil
local recordConnection = nil
local loopConnection = nil
local farmInterval = 0.5
local rageFarmInterval = 0.5
local recordedPoints = {}
local currentLoopIndex = 1
local rageFarmActive = false
local autoCollectTokensActive = false
local tokenConnection = nil
local rageFarmConnection = nil
local collectingToken = false
local toolActivationActive = true
local lastRageTeleportTime = 0

Farm:CreateInput({
    Name = "Farm Interval (seconds)",
    PlaceholderText = tostring(farmInterval),
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num > 0 and num <= 10 then
            farmInterval = num
            showNotification("✅ Interval Set", "Farm interval: " .. farmInterval .. " sec", 3)
            print("✅ Farm interval set: " .. farmInterval .. " sec")
        else
            showNotification("❌ Error", "Invalid interval. Use 0.1-10 seconds", 4)
            print("❌ Invalid interval. Use 0.1-10 seconds")
        end
    end,
})

Farm:CreateInput({
    Name = "Rage Farm Interval (seconds)",
    PlaceholderText = tostring(rageFarmInterval),
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num > 0 and num <= 10 then
            rageFarmInterval = num
            showNotification("✅ Interval Set", "Rage Farm interval: " .. rageFarmInterval .. " sec", 3)
            print("✅ Rage Farm interval set: " .. rageFarmInterval .. " sec")
        else
            showNotification("❌ Error", "Invalid interval. Use 0.1-10 seconds", 4)
            print("❌ Invalid interval. Use 0.1-10 seconds")
        end
    end,
})

local function activateTool()
    if not toolActivationActive then return end
    
    local args = {
        [1] = "UseTool",
        [2] = 100
    }
    
    local success, err = pcall(function()
        game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
    end)
    
    if not success then
        warn("❌ Tool activation error:", err)
    end
end

local function farmAction()
    if not farmActive then return end
    
    activateTool()
end

local function startRecording()
    if recordActive then return end
    
    recordedPoints = {}
    recordActive = true
    
    showNotification("🎬 Recording", "Started recording path...", 3)
    print("🎬 Started recording path...")
    
    recordConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not recordActive then return end
        
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            table.insert(recordedPoints, hrp.Position)
            if #recordedPoints % 10 == 0 then
                print("📝 Points recorded: " .. #recordedPoints)
            end
        end
    end)
end

local function stopRecording()
    if not recordActive then return end
    
    recordActive = false
    if recordConnection then
        recordConnection:Disconnect()
        recordConnection = nil
    end
    
    showNotification("⏹️ Recording", "Recording stopped. Points: " .. #recordedPoints, 3)
    print("⏹️ Recording stopped. Total points: " .. #recordedPoints)
    
    if #recordedPoints > 0 then
        print("📊 Path statistics:")
        print("   First point: " .. tostring(recordedPoints[1]))
        print("   Last point: " .. tostring(recordedPoints[#recordedPoints]))
        print("   Distance: " .. string.format("%.2f", (recordedPoints[1] - recordedPoints[#recordedPoints]).Magnitude))
    end
end

local function moveToNextPoint()
    if not loopActive or #recordedPoints == 0 then return end
    
    local character = game.Players.LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    local hrp = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not hrp then return end
    
    local targetPoint = recordedPoints[currentLoopIndex]
    
    humanoid:MoveTo(targetPoint)
    
    local reached = false
    local timeout = 5
    local startTime = tick()
    
    while tick() - startTime < timeout and not reached do
        if (hrp.Position - targetPoint).Magnitude < 5 then
            reached = true
            break
        end
        wait(0.1)
    end
    
    currentLoopIndex = currentLoopIndex + 1
    if currentLoopIndex > #recordedPoints then
        currentLoopIndex = 1
        print("🔁 Loop completed, starting again...")
    end
    
    return reached
end

local function startLoopFarming()
    if loopActive then
        showNotification("⚠️ Warning", "Loop Farming already active", 3)
        print("⚠️ Loop Farming already active")
        return
    end
    
    if #recordedPoints == 0 then
        showNotification("❌ Error", "No recorded points! Record a path first", 4)
        print("❌ No recorded points! First record a path")
        return
    end
    
    loopActive = true
    currentLoopIndex = 1
    
    showNotification("🔄 Loop Farming", "Started with " .. #recordedPoints .. " points", 3)
    print("🔄 Loop Farming started (" .. #recordedPoints .. " points)")
    
    loopConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not loopActive then return end
        
        local moved = moveToNextPoint()
        
        if moved then
            farmAction()
            wait(farmInterval)
        end
    end)
end

local function stopLoopFarming()
    if not loopActive then return end
    
    loopActive = false
    if loopConnection then
        loopConnection:Disconnect()
        loopConnection = nil
    end
    
    local character = game.Players.LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:MoveTo(character.HumanoidRootPart.Position)
        end
    end
    
    showNotification("🛑 Loop Farming", "Loop Farming stopped", 3)
    print("🛑 Loop Farming stopped")
end

local function teleportToToken(token)
    if not token or not token:IsA("BasePart") then return end
    
    if collectingToken then return end
    
    collectingToken = true
    
    local character = game.Players.LocalPlayer.Character
    if not character then 
        collectingToken = false
        return 
    end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then 
        collectingToken = false
        return 
    end
    
    local distance = (token.Position - hrp.Position).Magnitude
    if distance < 10 then
        collectingToken = false
        return
    end
    
    local wasFarmActive = farmActive
    local wasRageActive = rageFarmActive
    local wasLoopActive = loopActive
    
    if wasFarmActive then
        stopFarm()
    end
    
    if wasRageActive then
        stopRageFarm()
    end
    
    if wasLoopActive then
        stopLoopFarming()
    end
    
    showNotification("💰 Token", "Collecting token...", 2)
    
    local success = pcall(function()
        hrp.CFrame = token.CFrame
    end)
    
    wait(1)
    
    if success then
        showNotification("💰 Token", "Token collected!", 2)
        print("💰 Player teleported to token")
    else
        print("⚠️ Failed to teleport to token")
    end
    
    wait(1)
    
    if wasFarmActive then
        startFarm()
    end
    
    if wasRageActive then
        startRageFarm()
    end
    
    if wasLoopActive then
        startLoopFarming()
    end
    
    collectingToken = false
end

local function startAutoCollectTokens()
    if autoCollectTokensActive then
        showNotification("⚠️ Warning", "Auto Collect Tokens already active", 3)
        print("⚠️ Auto Collect Tokens already active")
        return
    end
    
    autoCollectTokensActive = true
    
    showNotification("💰 Auto Collect", "Auto Collect Tokens started", 3)
    print("💰 Auto Collect Tokens started")
    
    local processedTokens = {}
    
    tokenConnection = workspace.Effects.Tokens.ChildAdded:Connect(function(child)
        if child:IsA("BasePart") and not processedTokens[child] then
            processedTokens[child] = true
            teleportToToken(child)
            
            delay(5, function()
                processedTokens[child] = nil
            end)
        end
    end)
    
    local existingTokens = workspace.Effects.Tokens:GetChildren()
    for _, token in ipairs(existingTokens) do
        if token:IsA("BasePart") then
            teleportToToken(token)
        end
    end
    
    local checkLoop
    checkLoop = game:GetService("RunService").Heartbeat:Connect(function()
        if not autoCollectTokensActive then
            checkLoop:Disconnect()
            return
        end
        
        for _, token in pairs(workspace.Effects.Tokens:GetChildren()) do
            if token:IsA("BasePart") and not collectingToken then
                local character = game.Players.LocalPlayer.Character
                if character then
                    local hrp = character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local distance = (token.Position - hrp.Position).Magnitude
                        if distance > 20 then
                            teleportToToken(token)
                        end
                    end
                end
            end
        end
    end)
end

local function stopAutoCollectTokens()
    if not autoCollectTokensActive then return end
    
    autoCollectTokensActive = false
    if tokenConnection then
        tokenConnection:Disconnect()
        tokenConnection = nil
    end
    
    showNotification("🛑 Auto Collect", "Auto Collect Tokens stopped", 3)
    print("🛑 Auto Collect Tokens stopped")
end

local function startFarm()
    if farmActive then return end
    
    farmActive = true
    showNotification("🚀 Auto Farm", "Started with interval " .. farmInterval .. " sec", 3)
    print("🚀 Auto Farm started with interval " .. farmInterval .. " sec")
    
    farmConnection = game:GetService("RunService").Heartbeat:Connect(function()
        farmAction()
        wait(farmInterval)
    end)
end

local function stopFarm()
    if not farmActive then return end
    
    farmActive = false
    if farmConnection then
        farmConnection:Disconnect()
        farmConnection = nil
    end
    showNotification("🛑 Auto Farm", "Auto Farm stopped", 3)
    print("🛑 Auto Farm stopped")
end

local function getCurrentField()
    local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    
    local playerPosition = hrp.Position
    
    if workspace:FindFirstChild("Fields") then
        for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
            for _, child in pairs(fieldFolder:GetDescendants()) do
                if child:IsA("BasePart") then
                    local distance = (playerPosition - child.Position).Magnitude
                    if distance < 50 then
                        return fieldFolder
                    end
                end
            end
        end
    end
    
    return nil
end

local function getAllPartsInField(fieldFolder)
    local parts = {}
    
    if fieldFolder then
        for _, child in pairs(fieldFolder:GetDescendants()) do
            if child:IsA("BasePart") then
                if child.Size.Magnitude > 1 then
                    table.insert(parts, child)
                end
            end
        end
    end
    
    return parts
end

local function startRageFarm()
    if rageFarmActive then
        showNotification("⚠️ Warning", "Rage Farm already active", 3)
        print("⚠️ Rage Farm already active")
        return
    end
    
    rageFarmActive = true
    lastRageTeleportTime = tick()
    
    showNotification("💢 Rage Farm", "Started - Teleporting randomly in field every " .. rageFarmInterval .. " sec", 3)
    print("💢 Rage Farm started - Interval: " .. rageFarmInterval .. " sec")
    
    rageFarmConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not rageFarmActive then return end
        
        local currentTime = tick()
        if currentTime - lastRageTeleportTime < rageFarmInterval then
            return
        end
        
        local character = game.Players.LocalPlayer.Character
        if not character then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        local currentField = getCurrentField()
        
        if currentField then
            local parts = getAllPartsInField(currentField)
            
            if #parts > 0 then
                local randomPart = parts[math.random(1, #parts)]
                
                local size = randomPart.Size
                local randomX = math.random(-size.X/2 * 0.8, size.X/2 * 0.8)
                local randomZ = math.random(-size.Z/2 * 0.8, size.Z/2 * 0.8)
                
                local worldCFrame = randomPart.CFrame * CFrame.new(randomX, size.Y/2 + 5, randomZ)
                
                local success = pcall(function()
                    hrp.CFrame = worldCFrame
                end)
                
                if success then
                    activateTool()
                    lastRageTeleportTime = currentTime
                    print("🚀 Teleported and activated tool in " .. currentField.Name .. " | Next teleport in " .. rageFarmInterval .. " sec")
                else
                    print("⚠️ Failed to teleport")
                end
            else
                print("⚠️ No parts found in field " .. currentField.Name)
            end
        else
            if workspace:FindFirstChild("Fields") then
                local fields = {}
                for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
                    table.insert(fields, fieldFolder)
                end
                
                if #fields > 0 then
                    local randomField = fields[math.random(1, #fields)]
                    
                    local parts = getAllPartsInField(randomField)
                    if #parts > 0 then
                        local randomPart = parts[math.random(1, #parts)]
                        local size = randomPart.Size
                        local worldCFrame = randomPart.CFrame + Vector3.new(0, size.Y/2 + 5, 0)
                        
                        pcall(function()
                            hrp.CFrame = worldCFrame
                        end)
                        activateTool()
                        lastRageTeleportTime = currentTime
                        print("🚀 Teleported to random field and activated tool: " .. randomField.Name .. " | Next teleport in " .. rageFarmInterval .. " sec")
                    end
                end
            end
        end
    end)
end

local function stopRageFarm()
    if not rageFarmActive then return end
    
    rageFarmActive = false
    if rageFarmConnection then
        rageFarmConnection:Disconnect()
        rageFarmConnection = nil
    end
    
    showNotification("🛑 Rage Farm", "Rage Farm stopped", 3)
    print("🛑 Rage Farm stopped")
end

Farm:CreateToggle({
    Name = "Enable Tool Activation",
    CurrentValue = toolActivationActive,
    Flag = "ToolActivation",
    Callback = function(Value)
        toolActivationActive = Value
        if Value then
            showNotification("✅ Tool Activation", "Tool activation enabled", 3)
        else
            showNotification("❌ Tool Activation", "Tool activation disabled", 3)
        end
    end
})

Farm:CreateToggle({
    Name = "🎬 Record Walking",
    CurrentValue = false,
    Flag = "RecordWalking",
    Callback = function(Value)
        if Value then
            startRecording()
        else
            stopRecording()
        end
    end
})

Farm:CreateToggle({
    Name = "🔄 Loop Farming",
    CurrentValue = false,
    Flag = "LoopFarming",
    Callback = function(Value)
        if Value then
            startLoopFarming()
        else
            stopLoopFarming()
        end
    end
})

Farm:CreateToggle({
    Name = "💢 Rage Farm",
    CurrentValue = false,
    Flag = "RageFarm",
    Callback = function(Value)
        if Value then
            startRageFarm()
        else
            stopRageFarm()
        end
    end
})

Farm:CreateToggle({
    Name = "💰 Auto Collect Tokens",
    CurrentValue = false,
    Flag = "AutoCollectTokens",
    Callback = function(Value)
        if Value then
            startAutoCollectTokens()
        else
            stopAutoCollectTokens()
        end
    end
})

Farm:CreateButton({
    Name = "▶️ Start Auto Farm",
    Callback = startFarm
})

Farm:CreateButton({
    Name = "⏹️ Stop Auto Farm",
    Callback = stopFarm
})

Farm:CreateButton({
    Name = "🗑️ Clear recorded path",
    Callback = function()
        recordedPoints = {}
        currentLoopIndex = 1
        showNotification("🧹 Path Cleared", "Recorded path cleared", 3)
        print("🧹 Recorded path cleared")
    end
})

Farm:CreateButton({
    Name = "📊 Path information",
    Callback = function()
        if #recordedPoints == 0 then
            showNotification("❌ Error", "Path not recorded", 4)
            print("❌ Path not recorded")
        else
            local totalDistance = 0
            for i = 2, #recordedPoints do
                totalDistance = totalDistance + (recordedPoints[i] - recordedPoints[i-1]).Magnitude
            end
            
            showNotification("📊 Path Info", 
                "Points: " .. #recordedPoints .. "\n" ..
                "Distance: " .. string.format("%.2f", totalDistance) .. " studs", 5)
            
            print("=== PATH INFORMATION ===")
            print("Number of points: " .. #recordedPoints)
            print("Current index: " .. currentLoopIndex)
            print("First point: " .. tostring(recordedPoints[1]))
            print("Last point: " .. tostring(recordedPoints[#recordedPoints]))
            print("Total length: " .. string.format("%.2f", totalDistance) .. " studs")
            print("======================")
        end
    end
})

local statusLabel = Farm:CreateLabel("Status: ❌ Inactive")
local recordLabel = Farm:CreateLabel("Recording: ❌ Inactive")
local loopLabel = Farm:CreateLabel("Loop: ❌ Inactive")
local rageLabel = Farm:CreateLabel("Rage Farm: ❌ Inactive")
local tokensLabel = Farm:CreateLabel("Auto Tokens: ❌ Inactive")
local pointsLabel = Farm:CreateLabel("Points: 0")
local toolLabel = Farm:CreateLabel("Tool Activation: ✅ Active")
local rageIntervalLabel = Farm:CreateLabel("Rage Interval: " .. rageFarmInterval .. "s")

game:GetService("RunService").Heartbeat:Connect(function()
    statusLabel:Set("Status: " .. (farmActive and "✅ Active" or "❌ Inactive"))
    recordLabel:Set("Recording: " .. (recordActive and "✅ Active" or "❌ Inactive"))
    loopLabel:Set("Loop: " .. (loopActive and "✅ Active" or "❌ Inactive"))
    rageLabel:Set("Rage Farm: " .. (rageFarmActive and "✅ Active" or "❌ Inactive"))
    tokensLabel:Set("Auto Tokens: " .. (autoCollectTokensActive and "✅ Active" or "❌ Inactive"))
    pointsLabel:Set("Points: " .. #recordedPoints)
    toolLabel:Set("Tool Activation: " .. (toolActivationActive and "✅ Active" or "❌ Inactive"))
    rageIntervalLabel:Set("Rage Interval: " .. rageFarmInterval .. "s")
end)

game.Players.LocalPlayer.CharacterAdded:Connect(function()
    if farmActive then
        showNotification("♻️ Character Updated", "Continuing farming...", 3)
        print("♻️ Character updated, continuing...")
    end
end)

game.Players.LocalPlayer.CharacterRemoving:Connect(function()
    stopFarm()
    stopRecording()
    stopLoopFarming()
    stopRageFarm()
    stopAutoCollectTokens()
    showNotification("⚠️ Character", "Character unloaded, all stopped", 4)
    print("⚠️ Character unloaded, everything stopped")
end)

local Locations = Window:CreateTab("Locations")

local FieldsSection = Locations:CreateSection("Fields")

local function findTeleportPartInFolder(folder)
    if not folder then return nil end
    
    local priorityNames = {"Platform", "Spawn", "Part", "Base", "Center", "Teleport", "HumanoidRootPart"}
    
    for _, priorityName in ipairs(priorityNames) do
        local part = folder:FindFirstChild(priorityName)
        if part and part:IsA("BasePart") then
            return part
        end
    end
    
    for _, child in pairs(folder:GetDescendants()) do
        if child:IsA("BasePart") then
            if child.Size.Magnitude > 2 then
                return child
            end
        end
    end
    
    return nil
end

local function createFieldButtons()
    local success, fields = pcall(function()
        if workspace:FindFirstChild("Fields") then
            local fieldList = {}
            for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
                if type(fieldFolder.Name) == "string" then
                    table.insert(fieldList, fieldFolder.Name)
                end
            end
            return fieldList
        end
        return {}
    end)
    
    if success and #fields > 0 then
        table.sort(fields)
        for _, fieldName in ipairs(fields) do
            Locations:CreateButton({
                Name = "Field: " .. fieldName,
                Callback = function()
                    local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp then
                        showNotification("❌ Error", "Character not found!", 4)
                        return
                    end
                    
                    local fieldFolder = workspace.Fields:FindFirstChild(fieldName)
                    if not fieldFolder then
                        showNotification("❌ Error", fieldName .. " field not found!", 4)
                        return
                    end
                    
                    local targetPart = findTeleportPartInFolder(fieldFolder)
                    if targetPart then
                        local success = pcall(function()
                            hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
                        end)
                        
                        if success then
                            showNotification("✅ Teleported", "Teleported to " .. fieldName .. " field", 3)
                            print("✅ Teleported to " .. fieldName .. " field")
                        else
                            showNotification("❌ Error", "Teleport failed!", 4)
                        end
                    else
                        showNotification("❌ Error", "No teleport part found in " .. fieldName, 4)
                    end
                end,
            })
        end
        print("✅ Created " .. #fields .. " field buttons")
    else
        print("❌ No fields found or error loading fields")
    end
end

local NPCsSection = Locations:CreateSection("NPCs")

local function createNPCButtons()
    local success, npcs = pcall(function()
        if workspace:FindFirstChild("NPCs") then
            local npcList = {}
            for _, npc in pairs(workspace.NPCs:GetChildren()) do
                if type(npc.Name) == "string" then
                    table.insert(npcList, npc.Name)
                end
            end
            return npcList
        end
        return {}
    end)
    
    if success and #npcs > 0 then
        table.sort(npcs)
        for _, npcName in ipairs(npcs) do
            Locations:CreateButton({
                Name = "NPC: " .. npcName,
                Callback = function()
                    local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp then
                        showNotification("❌ Error", "Character not found!", 4)
                        return
                    end
                    
                    local npc = workspace.NPCs:FindFirstChild(npcName)
                    if not npc then
                        showNotification("❌ Error", npcName .. " NPC not found!", 4)
                        return
                    end
                    
                    local targetPart = findTeleportPartInFolder(npc)
                    if targetPart then
                        local success = pcall(function()
                            hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
                        end)
                        
                        if success then
                            showNotification("✅ Teleported", "Teleported to " .. npcName .. " NPC", 3)
                            print("✅ Teleported to " .. npcName .. " NPC")
                        else
                            showNotification("❌ Error", "Teleport failed!", 4)
                        end
                    else
                        showNotification("❌ Error", "No teleport part found on " .. npcName, 4)
                    end
                end,
            })
        end
        print("✅ Created " .. #npcs .. " NPC buttons")
    else
        print("❌ No NPCs found or error loading NPCs")
    end
end

local OtherSection = Locations:CreateSection("Other Locations")

Locations:CreateButton({
    Name = "📍 TP to nearest field",
    Callback = function()
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            showNotification("❌ Error", "Character not found!", 4)
            return
        end
        
        if not workspace:FindFirstChild("Fields") then
            showNotification("❌ Error", "No fields found!", 4)
            return
        end
        
        local playerPos = hrp.Position
        local closestField = nil
        local closestDistance = math.huge
        local closestPart = nil
        
        for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
            for _, child in pairs(fieldFolder:GetDescendants()) do
                if child:IsA("BasePart") then
                    local distance = (playerPos - child.Position).Magnitude
                    if distance < closestDistance then
                        closestDistance = distance
                        closestField = fieldFolder
                        closestPart = child
                    end
                end
            end
        end
        
        if closestField and closestPart then
            local success = pcall(function()
                hrp.CFrame = closestPart.CFrame + Vector3.new(0, 5, 0)
            end)
            
            if success then
                showNotification("✅ Teleported", "Teleported to nearest field: " .. closestField.Name, 3)
                print("✅ Teleported to nearest field: " .. closestField.Name)
                print("   Distance: " .. string.format("%.1f", closestDistance) .. " studs")
            else
                showNotification("❌ Error", "Teleport failed!", 4)
            end
        else
            showNotification("❌ Error", "No fields found to teleport to!", 4)
        end
    end,
})

Locations:CreateButton({
    Name = "📍 TP to nearest NPC",
    Callback = function()
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            showNotification("❌ Error", "Character not found!", 4)
            return
        end
        
        if not workspace:FindFirstChild("NPCs") then
            showNotification("❌ Error", "No NPCs found!", 4)
            return
        end
        
        local playerPos = hrp.Position
        local closestNPC = nil
        local closestDistance = math.huge
        local closestPart = nil
        
        for _, npc in pairs(workspace.NPCs:GetChildren()) do
            local targetPart = npc:FindFirstChild("HumanoidRootPart") or 
                              npc.PrimaryPart or
                              npc:FindFirstChildWhichIsA("BasePart", true)
            
            if targetPart then
                local distance = (playerPos - targetPart.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestNPC = npc
                    closestPart = targetPart
                end
            end
        end
        
        if closestNPC and closestPart then
            local success = pcall(function()
                hrp.CFrame = closestPart.CFrame + Vector3.new(0, 5, 0)
            end)
            
            if success then
                showNotification("✅ Teleported", "Teleported to nearest NPC: " .. closestNPC.Name, 3)
                print("✅ Teleported to nearest NPC: " .. closestNPC.Name)
                print("   Distance: " .. string.format("%.1f", closestDistance) .. " studs")
            else
                showNotification("❌ Error", "Teleport failed!", 4)
            end
        else
            showNotification("❌ Error", "No NPCs found to teleport to!", 4)
        end
    end,
})

Locations:CreateButton({
    Name = "🔄 Refresh Locations",
    Callback = function()
        showNotification("🔄 Refreshing", "Refreshing location lists...", 3)
        createFieldButtons()
        createNPCButtons()
        showNotification("✅ Refreshed", "Location lists refreshed!", 3)
    end,
})

createFieldButtons()
createNPCButtons()
