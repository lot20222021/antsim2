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
        else
            showNotification("❌ Error", "Failed to apply stats", 4)
        end
    end,
})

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
    local platform = getMyBasePlatform()
    if not platform then
        showNotification("❌ Error", "Platform for conversion not found", 4)
        return false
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
        return true
    else
        showNotification("❌ Error", "Conversion failed", 5)
        return false
    end
end

local Main = Window:CreateTab("Teleport")

Main:CreateButton({
    Name = "Base",
    Callback = function()
        local basePart = getBasePart()
        if not basePart then
            showNotification("❌ Error", "Base not found", 4)
            return
        end
        root.CFrame = basePart.CFrame + Vector3.new(0, 5, 0)
        showNotification("✅ Teleported", "Teleported to your base", 2)
    end,
})

Main:CreateButton({
    Name = "Base & Convert",
    Callback = function()
        local basePart = getBasePart()
        if not basePart then
            showNotification("❌ Error", "Base not found", 4)
            return
        end
        
        root.CFrame = basePart.CFrame + Vector3.new(0, 5, 0)
        showNotification("✅ Teleported", "Teleported to your base", 2)
        
        wait(1)
        convertMyBase()
    end,
})

local shopLocations = {
    ["First shop"] = "Map.Shops.FirstShop.Platform",
    ["Second shop"] = "Map.Shops.SecondShop.Platform", 
    ["Egg shop"] = "Map.Shops.EggShop.Platform",
    ["Weapon shop"] = "Map.Shops.WeaponShop.Platform",
    ["Cookie shop"] = "Map.Shops.CookieShop.Platform",
    ["Top shop"] = "Map.Shops.TopShop.Platform",
    ["Ticket shop"] = "Map.Shops.Tickethop.Part",
    ["Blue shop"] = "Map.Shops.BlueShop.Platform",
    ["Red shop"] = "Map.Shops.RedShop.Platform"
}

for shopName, path in pairs(shopLocations) do
    Main:CreateButton({
        Name = shopName,
        Callback = function()
            local parts = path:split(".")
            local current = workspace
            for _, partName in ipairs(parts) do
                current = current:FindFirstChild(partName)
                if not current then break end
            end
            
            if current and current:IsA("BasePart") then
                root.CFrame = current.CFrame
                showNotification("✅ Teleported", "Teleported to " .. shopName, 2)
            else
                showNotification("❌ Error", shopName .. " not found", 4)
            end
        end,
    })
end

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
local convertWhenFullActive = false
local convertConnection = nil
local savedPosition = nil
local isConverting = false
local lastConvertCheck = 0

local function getCurrentPollen()
    local pollenText = ""
    
    local success = pcall(function()
        if player:FindFirstChild("PlayerGui") then
            local selfView = player.PlayerGui:FindFirstChild("selfView")
            if selfView then
                local Metters = selfView:FindFirstChild("Metters")
                if Metters then
                    local Pollen = Metters:FindFirstChild("Pollen")
                    if Pollen then
                        local TextLabel = Pollen:FindFirstChild("Text")
                        if TextLabel and TextLabel:IsA("TextLabel") then
                            pollenText = TextLabel.Text
                        end
                    end
                end
            end
        end
    end)
    
    if success and pollenText ~= "" then
        return pollenText
    end
    
    return nil
end

local function isPollenFull()
    local pollenText = getCurrentPollen()
    if not pollenText then return false end
    
    local cleanText = pollenText:gsub(",", ""):gsub(" ", "")
    local currentPollen, totalCapacityText = cleanText:match("(%d+)/(%d+)")
    
    if not currentPollen or not totalCapacityText then
        return false
    end
    
    currentPollen = tonumber(currentPollen)
    totalCapacityText = tonumber(totalCapacityText)
    
    return currentPollen >= totalCapacityText
end

local function saveCurrentPosition()
    local character = game.Players.LocalPlayer.Character
    if character then
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp then
            savedPosition = hrp.Position
            return true
        end
    end
    return false
end

local function restoreToSavedPosition()
    if not savedPosition then return false end
    
    local character = game.Players.LocalPlayer.Character
    if not character then return false end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    
    local success = pcall(function()
        hrp.CFrame = CFrame.new(savedPosition)
    end)
    
    return success
end

local function stopAllFarming()
    if farmActive then
        farmActive = false
        if farmConnection then
            farmConnection:Disconnect()
            farmConnection = nil
        end
    end
    
    if rageFarmActive then
        rageFarmActive = false
        if rageFarmConnection then
            rageFarmConnection:Disconnect()
            rageFarmConnection = nil
        end
    end
    
    if loopActive then
        loopActive = false
        if loopConnection then
            loopConnection:Disconnect()
            loopConnection = nil
        end
    end
    
    if autoCollectTokensActive then
        autoCollectTokensActive = false
        if tokenConnection then
            tokenConnection:Disconnect()
            tokenConnection = nil
        end
    end
end

local function restoreFarming(wasFarmActive, wasRageActive, wasLoopActive, wasAutoCollectActive)
    wait(1)
    
    if wasFarmActive and not farmActive then
        farmActive = true
        
        farmConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if not farmActive then return end
            if toolActivationActive then
                local args = {
                    [1] = "UseTool",
                    [2] = 100
                }
                pcall(function()
                    game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
                end)
            end
            wait(farmInterval)
        end)
    end
    
    if wasRageActive and not rageFarmActive then
        rageFarmActive = true
        lastRageTeleportTime = tick()
        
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
            
            local currentField = nil
            
            if workspace:FindFirstChild("Fields") then
                local playerPosition = hrp.Position
                for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
                    for _, child in pairs(fieldFolder:GetDescendants()) do
                        if child:IsA("BasePart") then
                            local distance = (playerPosition - child.Position).Magnitude
                            if distance < 50 then
                                currentField = fieldFolder
                                break
                            end
                        end
                    end
                    if currentField then break end
                end
            end
            
            if currentField then
                local parts = {}
                for _, child in pairs(currentField:GetDescendants()) do
                    if child:IsA("BasePart") then
                        if child.Size.Magnitude > 1 then
                            table.insert(parts, child)
                        end
                    end
                end
                
                if #parts > 0 then
                    local randomPart = parts[math.random(1, #parts)]
                    local size = randomPart.Size
                    local randomX = math.random(-size.X/2 * 0.8, size.X/2 * 0.8)
                    local randomZ = math.random(-size.Z/2 * 0.8, size.Z/2 * 0.8)
                    local worldCFrame = randomPart.CFrame * CFrame.new(randomX, size.Y/2 + 5, randomZ)
                    
                    pcall(function()
                        hrp.CFrame = worldCFrame
                    end)
                    
                    if toolActivationActive then
                        local args = {
                            [1] = "UseTool",
                            [2] = 100
                        }
                        pcall(function()
                            game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
                        end)
                    end
                    lastRageTeleportTime = currentTime
                end
            end
        end)
    end
    
    if wasLoopActive and not loopActive then
        if #recordedPoints > 0 then
            loopActive = true
            currentLoopIndex = 1
            
            loopConnection = game:GetService("RunService").Heartbeat:Connect(function()
                if not loopActive then return end
                
                if #recordedPoints == 0 then return end
                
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
                end
                
                if reached and toolActivationActive then
                    local args = {
                        [1] = "UseTool",
                        [2] = 100
                    }
                    pcall(function()
                        game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
                    end)
                    wait(farmInterval)
                end
            end)
        end
    end
    
    if wasAutoCollectActive and not autoCollectTokensActive then
        autoCollectTokensActive = true
        
        tokenConnection = workspace.Effects.Tokens.ChildAdded:Connect(function(child)
            if child:IsA("BasePart") then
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
                
                local distance = (child.Position - hrp.Position).Magnitude
                if distance < 10 then
                    collectingToken = false
                    return
                end
                
                local wasFarmActiveLocal = farmActive
                local wasRageActiveLocal = rageFarmActive
                local wasLoopActiveLocal = loopActive
                local wasConvertActive = convertWhenFullActive
                
                stopAllFarming()
                if wasConvertActive then
                    convertWhenFullActive = false
                    if convertConnection then
                        convertConnection:Disconnect()
                        convertConnection = nil
                    end
                end
                
                pcall(function()
                    hrp.CFrame = child.CFrame
                end)
                
                wait(1)
                wait(1)
                
                restoreFarming(wasFarmActiveLocal, wasRageActiveLocal, wasLoopActiveLocal, false)
                
                if wasConvertActive then
                    convertWhenFullActive = true
                    convertConnection = game:GetService("RunService").Heartbeat:Connect(function()
                        if not convertWhenFullActive then return end
                        if isConverting then return end
                        
                        local currentTime = tick()
                        if currentTime - lastConvertCheck < 5 then return end
                        lastConvertCheck = currentTime
                        
                        if isPollenFull() then
                            singleConvertProcess()
                        end
                    end)
                end
                
                collectingToken = false
            end
        end)
    end
end

local function singleConvertProcess()
    if isConverting then return end
    
    isConverting = true
    showNotification("🔄 Conversion", "Starting conversion process...", 3)
    
    local wasFarmActive = farmActive
    local wasRageActive = rageFarmActive
    local wasLoopActive = loopActive
    local wasAutoCollectActive = autoCollectTokensActive
    
    stopAllFarming()
    
    saveCurrentPosition()
    wait(1)
    
    local basePart = getBasePart()
    if not basePart then
        showNotification("❌ Error", "Base not found", 4)
        isConverting = false
        return
    end
    
    showNotification("🏠 Teleport", "Teleporting to base...", 3)
    root.CFrame = basePart.CFrame + Vector3.new(0, 5, 0)
    wait(2)
    
    showNotification("🔄 Conversion", "Starting conversion...", 3)
    local conversionSuccess = convertMyBase()
    
    if conversionSuccess then
        showNotification("⏳ Waiting", "Waiting for pollen to empty...", 5)
        
        local maxWaitTime = 300
        local startTime = tick()
        local pollenEmpty = false
        
        while tick() - startTime < maxWaitTime do
            local pollenText = getCurrentPollen()
            if pollenText then
                local cleanText = pollenText:gsub(",", ""):gsub(" ", "")
                local currentAmountStr = cleanText:match("(%d+)/")
                
                if currentAmountStr and tonumber(currentAmountStr) == 0 then
                    pollenEmpty = true
                    showNotification("✅ Success", "Conversion complete!", 3)
                    break
                end
            end
            wait(5)
        end
        
        if not pollenEmpty then
            showNotification("⚠️ Timeout", "Conversion timeout after 5 minutes", 4)
        end
    end
    
    wait(3)
    
    if restoreToSavedPosition() then
        showNotification("📍 Returned", "Back to farming position", 2)
    end
    
    wait(2)
    
    restoreFarming(wasFarmActive, wasRageActive, wasLoopActive, wasAutoCollectActive)
    
    wait(5)
    isConverting = false
    showNotification("✅ Complete", "Farming resumed", 3)
end

local function checkAndConvertIfFull()
    if not convertWhenFullActive then return end
    if isConverting then return end
    
    local currentTime = tick()
    if currentTime - lastConvertCheck < 5 then return end
    lastConvertCheck = currentTime
    
    if isPollenFull() then
        singleConvertProcess()
    end
end

local function startConvertWhenFull()
    if convertWhenFullActive then
        showNotification("⚠️ Warning", "Convert When Full already active", 3)
        return
    end
    
    convertWhenFullActive = true
    showNotification("🍯 Convert When Full", "Will convert when pollen is full", 3)
    
    convertConnection = game:GetService("RunService").Heartbeat:Connect(function()
        checkAndConvertIfFull()
    end)
end

local function stopConvertWhenFull()
    if not convertWhenFullActive then return end
    
    convertWhenFullActive = false
    if convertConnection then
        convertConnection:Disconnect()
        convertConnection = nil
    end
    
    showNotification("🛑 Convert When Full", "Convert When Full stopped", 3)
end

Farm:CreateInput({
    Name = "Farm Interval (seconds)",
    PlaceholderText = tostring(farmInterval),
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        local num = tonumber(Text)
        if num and num > 0 and num <= 10 then
            farmInterval = num
            showNotification("✅ Interval Set", "Farm interval: " .. farmInterval .. " sec", 3)
        else
            showNotification("❌ Error", "Invalid interval. Use 0.1-10 seconds", 4)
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
        else
            showNotification("❌ Error", "Invalid interval. Use 0.1-10 seconds", 4)
        end
    end,
})

local function startRecording()
    if recordActive then return end
    
    recordedPoints = {}
    recordActive = true
    showNotification("🎬 Recording", "Started recording path...", 3)
    
    recordConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not recordActive then return end
        
        local hrp = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            table.insert(recordedPoints, hrp.Position)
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
    
    showNotification("⏹️ Recording", "Recording stopped", 3)
end

local function startLoopFarming()
    if loopActive then return end
    
    if #recordedPoints == 0 then
        showNotification("❌ Error", "No recorded points! Record a path first", 4)
        return
    end
    
    loopActive = true
    currentLoopIndex = 1
    showNotification("🔄 Loop Farming", "Started", 3)
    
    loopConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not loopActive then return end
        
        if #recordedPoints == 0 then return end
        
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
        end
        
        if reached and toolActivationActive then
            local args = {
                [1] = "UseTool",
                [2] = 100
            }
            pcall(function()
                game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
            end)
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
    
    showNotification("🛑 Loop Farming", "Loop Farming stopped", 3)
end

local function startAutoCollectTokens()
    if autoCollectTokensActive then return end
    
    autoCollectTokensActive = true
    showNotification("💰 Auto Collect", "Auto Collect Tokens started", 3)
    
    tokenConnection = workspace.Effects.Tokens.ChildAdded:Connect(function(child)
        if child:IsA("BasePart") then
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
            
            local distance = (child.Position - hrp.Position).Magnitude
            if distance < 10 then
                collectingToken = false
                return
            end
            
            local wasFarmActiveLocal = farmActive
            local wasRageActiveLocal = rageFarmActive
            local wasLoopActiveLocal = loopActive
            local wasConvertActive = convertWhenFullActive
            
            stopAllFarming()
            if wasConvertActive then
                convertWhenFullActive = false
                if convertConnection then
                    convertConnection:Disconnect()
                    convertConnection = nil
                end
            end
            
            pcall(function()
                hrp.CFrame = child.CFrame
            end)
            
            wait(1)
            wait(1)
            
            restoreFarming(wasFarmActiveLocal, wasRageActiveLocal, wasLoopActiveLocal, false)
            
            if wasConvertActive then
                convertWhenFullActive = true
                convertConnection = game:GetService("RunService").Heartbeat:Connect(function()
                    if not convertWhenFullActive then return end
                    if isConverting then return end
                    
                    local currentTime = tick()
                    if currentTime - lastConvertCheck < 5 then return end
                    lastConvertCheck = currentTime
                    
                    if isPollenFull() then
                        singleConvertProcess()
                    end
                end)
            end
            
            collectingToken = false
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
end

local function startFarm()
    if farmActive then return end
    
    farmActive = true
    showNotification("🚀 Auto Farm", "Started", 3)
    
    farmConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not farmActive then return end
        if toolActivationActive then
            local args = {
                [1] = "UseTool",
                [2] = 100
            }
            pcall(function()
                game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
            end)
        end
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
end

local function startRageFarm()
    if rageFarmActive then return end
    
    rageFarmActive = true
    lastRageTeleportTime = tick()
    showNotification("💢 Rage Farm", "Started", 3)
    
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
        
        local currentField = nil
        
        if workspace:FindFirstChild("Fields") then
            local playerPosition = hrp.Position
            for _, fieldFolder in pairs(workspace.Fields:GetChildren()) do
                for _, child in pairs(fieldFolder:GetDescendants()) do
                    if child:IsA("BasePart") then
                        local distance = (playerPosition - child.Position).Magnitude
                        if distance < 50 then
                            currentField = fieldFolder
                            break
                        end
                    end
                end
                if currentField then break end
            end
        end
        
        if currentField then
            local parts = {}
            for _, child in pairs(currentField:GetDescendants()) do
                if child:IsA("BasePart") then
                    if child.Size.Magnitude > 1 then
                        table.insert(parts, child)
                    end
                end
            end
            
            if #parts > 0 then
                local randomPart = parts[math.random(1, #parts)]
                local size = randomPart.Size
                local randomX = math.random(-size.X/2 * 0.8, size.X/2 * 0.8)
                local randomZ = math.random(-size.Z/2 * 0.8, size.Z/2 * 0.8)
                local worldCFrame = randomPart.CFrame * CFrame.new(randomX, size.Y/2 + 5, randomZ)
                
                pcall(function()
                    hrp.CFrame = worldCFrame
                end)
                
                if toolActivationActive then
                    local args = {
                        [1] = "UseTool",
                        [2] = 100
                    }
                    pcall(function()
                        game:GetService("ReplicatedStorage").Events.Server_Event:FireServer(unpack(args))
                    end)
                end
                lastRageTeleportTime = currentTime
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

Farm:CreateToggle({
    Name = "🍯 Convert When Full",
    CurrentValue = false,
    Flag = "ConvertWhenFull",
    Callback = function(Value)
        if Value then
            startConvertWhenFull()
        else
            stopConvertWhenFull()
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
    end
})

Farm:CreateButton({
    Name = "📊 Check Pollen Status",
    Callback = function()
        local pollenText = getCurrentPollen()
        
        if pollenText then
            showNotification("🍯 Pollen Status", pollenText, 4)
        else
            showNotification("❌ Error", "Could not read pollen", 4)
        end
    end
})

local statusLabel = Farm:CreateLabel("Status: ❌ Inactive")
local recordLabel = Farm:CreateLabel("Recording: ❌ Inactive")
local loopLabel = Farm:CreateLabel("Loop: ❌ Inactive")
local rageLabel = Farm:CreateLabel("Rage Farm: ❌ Inactive")
local tokensLabel = Farm:CreateLabel("Auto Tokens: ❌ Inactive")
local convertLabel = Farm:CreateLabel("Convert When Full: ❌ Inactive")
local pointsLabel = Farm:CreateLabel("Points: 0")
local toolLabel = Farm:CreateLabel("Tool Activation: ✅ Active")
local rageIntervalLabel = Farm:CreateLabel("Rage Interval: " .. rageFarmInterval .. "s")
local pollenLabel = Farm:CreateLabel("Pollen: Unknown")

game:GetService("RunService").Heartbeat:Connect(function()
    statusLabel:Set("Status: " .. (farmActive and "✅ Active" or "❌ Inactive"))
    recordLabel:Set("Recording: " .. (recordActive and "✅ Active" or "❌ Inactive"))
    loopLabel:Set("Loop: " .. (loopActive and "✅ Active" or "❌ Inactive"))
    rageLabel:Set("Rage Farm: " .. (rageFarmActive and "✅ Active" or "❌ Inactive"))
    tokensLabel:Set("Auto Tokens: " .. (autoCollectTokensActive and "✅ Active" or "❌ Inactive"))
    convertLabel:Set("Convert When Full: " .. (convertWhenFullActive and "✅ Active" or "❌ Inactive"))
    pointsLabel:Set("Points: " .. #recordedPoints)
    toolLabel:Set("Tool Activation: " .. (toolActivationActive and "✅ Active" or "❌ Inactive"))
    rageIntervalLabel:Set("Rage Interval: " .. rageFarmInterval .. "s")
    
    local pollenText = getCurrentPollen()
    if pollenText then
        pollenLabel:Set("Pollen: " .. pollenText)
    else
        pollenLabel:Set("Pollen: ❌ Unknown")
    end
end)

game.Players.LocalPlayer.CharacterAdded:Connect(function()
    if farmActive then
        showNotification("♻️ Character Updated", "Continuing farming...", 3)
    end
end)

game.Players.LocalPlayer.CharacterRemoving:Connect(function()
    stopAllFarming()
    stopConvertWhenFull()
    showNotification("⚠️ Character", "Character unloaded, all stopped", 4)
end)

local Locations = Window:CreateTab("Locations")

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
                        pcall(function()
                            hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
                        end)
                        showNotification("✅ Teleported", "Teleported to " .. fieldName .. " field", 3)
                    else
                        showNotification("❌ Error", "No teleport part found in " .. fieldName, 4)
                    end
                end,
            })
        end
    end
end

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
                        pcall(function()
                            hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
                        end)
                        showNotification("✅ Teleported", "Teleported to " .. npcName .. " NPC", 3)
                    else
                        showNotification("❌ Error", "No teleport part found on " .. npcName, 4)
                    end
                end,
            })
        end
    end
end

Locations:CreateSection("Fields")
createFieldButtons()

Locations:CreateSection("NPCs")
createNPCButtons()

Locations:CreateSection("Other Locations")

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
            pcall(function()
                hrp.CFrame = closestPart.CFrame + Vector3.new(0, 5, 0)
            end)
            showNotification("✅ Teleported", "Teleported to nearest field: " .. closestField.Name, 3)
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
            pcall(function()
                hrp.CFrame = closestPart.CFrame + Vector3.new(0, 5, 0)
            end)
            showNotification("✅ Teleported", "Teleported to nearest NPC: " .. closestNPC.Name, 3)
        else
            showNotification("❌ Error", "No NPCs found to teleport to!", 4)
        end
    end,
})

print("✅ Script loaded successfully!")
