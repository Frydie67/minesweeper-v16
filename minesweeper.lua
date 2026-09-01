-- minesweeper.lua
-- Blockerman's Minesweeper solver (v16)
-- Restored original solver logic. Minor safe additions:
--  - Blue Guess highlight + percentage Billboard above current best guess
--  - Unflag watcher: scans a small radius around the player; if it detects a previously-seen flag in that radius was removed, it briefly freezes the player (1s)
--  - No other solver logic changes.

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Blockerman's minesweeper",
    LoadingTitle = "Minesweeper Solver",
    LoadingSubtitle = "By Sc/V1xy",
    ConfigurationSaving = {
        Enabled = false,
    },
    Discord = {
        Enabled = false,
    },
    KeySystem = false
})

local AutoTab = Window:CreateTab("Auto", 4483362458)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()

local BATCH_SIZE = 30

-- Unflag watcher settings (configurable here)
local UNFLAG_RADIUS = 3 -- studs
local UNFLAG_FREEZE_TIME = 1 -- seconds
local unflagWatcherEnabled = true

local isScanning = false
local isAutoTouching = false
local isAntiLagOn = false

local cachedParts = {}      
local neighborMap = {}      
local numberTiles = {}      
local knownMines = {}       
local knownSafe = {}
local probabilityMap = {}
local currentBestGuess = nil 
local connections = {}
local pendingReset = false 
local trackedBillboards = {}
local activeFlagPositions = {}
local lastFlagPositions = {}

local function getCharPos()
    local char = player.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
    return root and root.Position or nil
end

local function sortByProximity(list, charPos)
    if not charPos or #list <= 1 then return end
    table.sort(list, function(a, b)
        return (a.Position - charPos).Magnitude < (b.Position - charPos).Magnitude
    end)
end

local function isColorMatch(c1, r, g, b)
    return math.abs(c1.R - r) < 0.05 and math.abs(c1.G - g) < 0.05 and math.abs(c1.B - b) < 0.05
end

local function isExcluded(part)
    if not part:IsA("BasePart") then return true end
    return isColorMatch(part.Color, 1.000, 1.000, 0.490)
end

local function isUnrevealed(part)
    if not part or not part:IsA("BasePart") or isExcluded(part) or numberTiles[part] then return false end
    
    local green1 = isColorMatch(part.Color, 0.459, 0.804, 0.392)
    local green2 = isColorMatch(part.Color, 0.404, 0.706, 0.345)
    local red1   = isColorMatch(part.Color, 0.804, 0.392, 0.392) 
    local red2   = isColorMatch(part.Color, 0.706, 0.345, 0.345) 
    local blue1  = isColorMatch(part.Color, 0.392, 0.741, 0.804)
    local blue2  = isColorMatch(part.Color, 0.345, 0.651, 0.706)
    
    return green1 or green2 or red1 or red2 or blue1 or blue2
end

local function getNumber(part)
    if not part or not part:IsA("BasePart") or isExcluded(part) then return nil end
    for _, desc in ipairs(part:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Visible then
            local num = tonumber(desc.Text:match("%d+"))
            if num and num >= 1 and num <= 8 then return num end
        end
    end
    return nil
end

local function isTileCandidate(part)
    if not part or not part:IsA("BasePart") then return false end
    if isExcluded(part) then return false end
    if numberTiles[part] or isUnrevealed(part) or getNumber(part) ~= nil then return true end
    if part.Name == "Part" and part.Parent and string.find(string.lower(part.Parent.Name), "part") then
        return true
    end
    return false
end

local function refreshFlagCache()
    table.clear(activeFlagPositions)
    
    local flagFolder = Workspace:FindFirstChild("Flag") or Workspace:FindFirstChild("Flags")
    if flagFolder then
        for _, desc in ipairs(flagFolder:GetDescendants()) do
            if desc:IsA("BasePart") then
                table.insert(activeFlagPositions, desc.Position)
            end
        end
    end
    
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and string.find(string.lower(obj.Name), "flag") then
            local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if primary then
                table.insert(activeFlagPositions, primary.Position)
            end
        end
    end
end

local function hasFlag(part)
    if not part or not part:IsDescendantOf(workspace) then return false end
    local pPos = part.Position
    local pSizeX = part.Size.X * 0.55
    local pSizeZ = part.Size.Z * 0.55

    for _, fPos in ipairs(activeFlagPositions) do
        local dx = math.abs(fPos.X - pPos.X)
        local dz = math.abs(fPos.Z - pPos.Z)
        local dy = fPos.Y - pPos.Y
        if dx < pSizeX and dz < pSizeZ and dy > 0.3 and dy < 6 then
            return true
        end
    end
    return false
end

local function clickTile(part)
    if not part or not part:IsDescendantOf(workspace) then return end
    local cd = part:FindFirstChildOfClass("ClickDetector") or part:FindFirstChildWhichIsA("ClickDetector", true)
    if cd and typeof(fireclickdetector) == "function" then
        fireclickdetector(cd, 0)
    end
end

local function triggerTileTouch(targetTile)
    if not targetTile or not targetTile:IsDescendantOf(workspace) then return end
    
    local char = player.Character
    if not char then return end
    
    local limb = char:FindFirstChild("RightFoot") 
        or char:FindFirstChild("Right Leg") 
        or char:FindFirstChild("LeftFoot") 
        or char:FindFirstChild("Left Leg")
        or char:FindFirstChild("HumanoidRootPart")
        
    if not limb then return end

    if typeof(firetouchinterest) == "function" then
        firetouchinterest(limb, targetTile, 0)
        task.wait(0.015)
        firetouchinterest(limb, targetTile, 1)
    else
        local probe = Instance.new("Part")
        probe.Name = "LegProbe"
        probe.Size = limb.Size
        probe.CanCollide = false
        probe.Transparency = 1
        probe.CFrame = targetTile.CFrame
        probe.Parent = char
        task.wait(0.02)
        probe:Destroy()
    end
end

local function getGuiParent()
    if type(gethui) == "function" then
        return gethui()
    else
        local success, coregui = pcall(function() return game:GetService("CoreGui") end)
        return success and coregui or player:WaitForChild("PlayerGui")
    end
end

local function removePercentageBillboard(part)
    if trackedBillboards[part] then
        if trackedBillboards[part].Parent then trackedBillboards[part]:Destroy() end
        trackedBillboards[part] = nil
    end
end

local function createPercentageBillboard(part, percent)
    if not part or not part:IsDescendantOf(workspace) then return end
    removePercentageBillboard(part)
    local guiParent = getGuiParent()
    if not guiParent then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "MineChanceBillboard"
    bb.Adornee = part
    bb.StudsOffset = Vector3.new(0, (part.Size.Y / 2) + 2.2, 0)
    bb.Size = UDim2.new(0, 80, 0, 30)
    bb.AlwaysOnTop = true
    bb.Parent = guiParent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 0.25
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BorderSizePixel = 1
    frame.Parent = bb

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -6, 1, -6)
    label.Position = UDim2.new(0, 3, 0, 3)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.SourceSansSemibold
    label.Text = tostring(percent) .. "%"
    label.Parent = frame

    trackedBillboards[part] = bb
end

local function clearVisuals(part)
    if not part then return end
    if part:FindFirstChild("Mine_Highlight") then part.Mine_Highlight:Destroy() end
    if part:FindFirstChild("Safe_Highlight") then part.Safe_Highlight:Destroy() end
    if part:FindFirstChild("Guess_Highlight") then part.Guess_Highlight:Destroy() end
    if part:GetAttribute("MineChancePercent") then
        part:SetAttribute("MineChancePercent", nil)
    end
    removePercentageBillboard(part)
end

local function createHighlight(part, color, name)
    if part:FindFirstChild(name) then return end
    
    if name == "Guess_Highlight" then
        if part:FindFirstChild("Safe_Highlight") or part:FindFirstChild("Mine_Highlight") then return end
    elseif name == "Safe_Highlight" or name == "Mine_Highlight" then
        if part:FindFirstChild("Guess_Highlight") then part.Guess_Highlight:Destroy() end
    end

    local h = Instance.new("Highlight")
    h.Name = name
    h.Adornee = part
    h.FillColor = color
    h.FillTransparency = 0.4
    h.OutlineTransparency = 0.5
    h.DepthMode = Enum.HighlightDepthMode.Occluded 
    h.Parent = part
end

local function createGuessHighlight(part, prob)
    if not part or not part:IsDescendantOf(workspace) then return end
    prob = math.clamp(prob or 0, 0, 1)
    local percent = math.floor(prob * 100 + 0.5)
    pcall(function() part:SetAttribute("MineChancePercent", percent) end)

    local blue = Color3.fromRGB(0, 170, 255)
    local red = Color3.new(1, 0, 0)
    local color = blue:Lerp(red, prob)

    if part:FindFirstChild("Safe_Highlight") or part:FindFirstChild("Mine_Highlight") then return end

    if part:FindFirstChild("Guess_Highlight") then
        part.Guess_Highlight:Destroy()
    end

    local h = Instance.new("Highlight")
    h.Name = "Guess_Highlight"
    h.Adornee = part
    h.FillColor = color
    h.FillTransparency = 0.35
    h.OutlineTransparency = 0.3
    h.DepthMode = Enum.HighlightDepthMode.Occluded
    h.Parent = part

    createPercentageBillboard(part, percent)
end

local function cacheNeighbors(centerPart, forceRefresh)
    if not forceRefresh and neighborMap[centerPart] then return end
    
    local neighbors = {}
    local boxSize = centerPart.Size * 2.5 
    local partsInBox = workspace:GetPartBoundsInBox(centerPart.CFrame, boxSize)
    
    for _, p in ipairs(partsInBox) do
        if p ~= centerPart and isTileCandidate(p) then
            if math.abs(p.Position.Y - centerPart.Position.Y) < 1.5 then
                local dist = (p.Position - centerPart.Position).Magnitude
                if dist < (centerPart.Size.X * 1.85) then 
                    table.insert(neighbors, p)
                end
            end
        end
    end
    neighborMap[centerPart] = neighbors
end

local function requestReset()
    if pendingReset then return end
    pendingReset = true
    
    task.delay(0.2, function()
        pendingReset = false
        if not isScanning then return end
        
        for p, _ in pairs(knownSafe) do clearVisuals(p) end
        for p, _ in pairs(knownMines) do clearVisuals(p) end
        if currentBestGuess then clearVisuals(currentBestGuess) end
        
        knownSafe = {}
        knownMines = {}
        currentBestGuess = nil
    end)
end

-- Restored original solver logic
local function solveBoard()
    if pendingReset then return end 
    
    local activeNumbers = {} 
    probabilityMap = {} 
    
    for centerPart, targetNum in pairs(numberTiles) do
        if not centerPart:IsDescendantOf(workspace) then 
            numberTiles[centerPart] = nil
            continue 
        end

        local neighbors = neighborMap[centerPart]
        if not neighbors then continue end 
        
        local unrevealed = {}
        local mineCount = 0
        
        for _, n in ipairs(neighbors) do
            if knownMines[n] then 
                mineCount = mineCount + 1
            elseif isUnrevealed(n) and not knownSafe[n] then 
                table.insert(unrevealed, n) 
            end
        end
        
        local remainingMines = targetNum - mineCount
        
        if remainingMines == #unrevealed and #unrevealed > 0 then
            for _, p in ipairs(unrevealed) do 
                if not knownMines[p] then 
                    knownMines[p] = true
                    clearVisuals(p)
                    createHighlight(p, Color3.new(1,0,0), "Mine_Highlight") 
                end 
            end
        elseif remainingMines == 0 and #unrevealed > 0 then
            for _, p in ipairs(unrevealed) do 
                if not knownSafe[p] then 
                    knownSafe[p] = true
                    clearVisuals(p)
                    createHighlight(p, Color3.new(0,1,0), "Safe_Highlight") 
                end 
            end
        else
            if #unrevealed > 0 then
                local prob = remainingMines / #unrevealed
                for _, p in ipairs(unrevealed) do
                    if not probabilityMap[p] or prob > probabilityMap[p] then
                        probabilityMap[p] = prob
                    end
                end
            end
        end
        
        if #unrevealed > 0 then
            table.insert(activeNumbers, {
                part = centerPart,
                unrevealed = unrevealed,
                needed = remainingMines
            })
        end
    end
    
    local numActive = #activeNumbers
    for i = 1, numActive do
        local A = activeNumbers[i]
        for j = 1, numActive do
            if i == j then continue end
            local B = activeNumbers[j]
            if (A.part.Position - B.part.Position).Magnitude > (A.part.Size.X * 3) then continue end
            
            local isSubset = true
            for _, uA in ipairs(A.unrevealed) do
                local found = false
                for _, uB in ipairs(B.unrevealed) do
                    if uA == uB then found = true; break end
                end
                if not found then isSubset = false; break end
            end
            
            if isSubset then
                local diffMines = B.needed - A.needed
                local diffSet = {}
                for _, uB in ipairs(B.unrevealed) do
                    local inA = false
                    for _, uA in ipairs(A.unrevealed) do
                        if uB == uA then inA = true; break end
                    end
                    if not inA then table.insert(diffSet, uB) end
                end
                
                if #diffSet > 0 then
                    if diffMines == 0 then
                        for _, p in ipairs(diffSet) do
                            if not knownSafe[p] then
                                knownSafe[p] = true
                                clearVisuals(p)
                                createHighlight(p, Color3.new(0,1,0), "Safe_Highlight")
                            end
                        end
                    elseif diffMines == #diffSet then
                        for _, p in ipairs(diffSet) do
                            if not knownMines[p] then
                                knownMines[p] = true
                                clearVisuals(p)
                                createHighlight(p, Color3.new(1,0,0), "Mine_Highlight")
                            end
                        end
                    end
                end
            end
        end
    end

    local hasSafeMoves = false
    for _, _ in pairs(knownSafe) do hasSafeMoves = true; break end
    
    if currentBestGuess and (not currentBestGuess:IsDescendantOf(workspace) or knownSafe[currentBestGuess] or knownMines[currentBestGuess] or hasSafeMoves) then
        if currentBestGuess:IsDescendantOf(workspace) and currentBestGuess:FindFirstChild("Guess_Highlight") then
            currentBestGuess.Guess_Highlight:Destroy()
        end
        currentBestGuess = nil
    end

    if not hasSafeMoves then
        local bestPart = nil
        local lowestProb = 1.1 
        
        for part, prob in pairs(probabilityMap) do
            if not knownMines[part] and not knownSafe[part] then
                if prob < lowestProb then
                    lowestProb = prob
                    bestPart = part
                end
            end
        end
        
        if bestPart and bestPart ~= currentBestGuess then
            if currentBestGuess and currentBestGuess:IsDescendantOf(workspace) and currentBestGuess:FindFirstChild("Guess_Highlight") then
                currentBestGuess.Guess_Highlight:Destroy()
            end
            currentBestGuess = bestPart
            createGuessHighlight(bestPart, probabilityMap[bestPart] or 0)
        end
    end
end

local function startSolverLoop()
    task.spawn(function()
        while isScanning do
            local validParts = {}
            local charPos = getCharPos()
            
            for _, part in ipairs(cachedParts) do
                if part and part:IsDescendantOf(workspace) then
                    table.insert(validParts, part)
                    
                    if isAntiLagOn and charPos then
                        local dist = (part.Position - charPos).Magnitude
                        if dist > 60 then
                            clearVisuals(part)
                            trackedBillboards[part] = nil
                            numberTiles[part] = nil
                            knownSafe[part] = nil
                            knownMines[part] = nil
                            continue 
                        end
                    end
                    
                    if not neighborMap[part] then cacheNeighbors(part, false) end
                    
                    if isExcluded(part) then
                        if numberTiles[part] or knownSafe[part] or knownMines[part] then
                            numberTiles[part] = nil; knownSafe[part] = nil; knownMines[part] = nil
                            clearVisuals(part)
                        end
                    elseif not isUnrevealed(part) and not numberTiles[part] then
                        local num = getNumber(part)
                        if num then
                            numberTiles[part] = num
                            knownSafe[part] = nil; knownMines[part] = nil
                            clearVisuals(part)
                        end
                    end
                else
                    removePercentageBillboard(part)
                    neighborMap[part] = nil
                    numberTiles[part] = nil
                    knownMines[part] = nil
                    knownSafe[part] = nil
                end
            end
            cachedParts = validParts
            
            solveBoard()
            task.wait(0.12)
        end
    end)
end

local function onDescendantAdded(descendant)
    if isScanning and isTileCandidate(descendant) then
        table.insert(cachedParts, descendant)
        task.delay(0.1, function() 
            if descendant:IsDescendantOf(workspace) then 
                cacheNeighbors(descendant, true) 
                for _, neighbor in ipairs(neighborMap[descendant] or {}) do
                    cacheNeighbors(neighbor, true)
                end
                requestReset()
            end 
        end)
    end
end

local StartToggle = AutoTab:CreateToggle({
    Name = "Start Solver",
    CurrentValue = false,
    Flag = "StartSolverFlag",
    Callback = function(Value)
        isScanning = Value
        if isScanning then
            cachedParts = {}; neighborMap = {}
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isTileCandidate(obj) then 
                    table.insert(cachedParts, obj)
                    cacheNeighbors(obj, false)
                end
            end
            table.insert(connections, workspace.DescendantAdded:Connect(onDescendantAdded))
            startSolverLoop()
        else
            isAutoTouching = false
            pendingReset = false
            for _, conn in pairs(connections) do conn:Disconnect() end
            connections = {}
            for _, p in pairs(cachedParts) do if p:IsDescendantOf(workspace) then clearVisuals(p) end end
            removeAll = function() end
            cachedParts = {}; neighborMap = {}; numberTiles = {}; knownMines = {}; knownSafe = {}; currentBestGuess = nil
        end
    end,
})

local AutoTouchToggle = AutoTab:CreateToggle({
    Name = "Auto Touch",
    CurrentValue = false,
    Flag = "AutoTouchFlag",
    Callback = function(Value)
        if not isScanning and Value then
            task.spawn(function()
                task.wait()
                AutoTouchToggle:Set(false)
            end)
            return
        end
        
        isAutoTouching = Value
        
        if isAutoTouching then
            task.spawn(function()
                while isAutoTouching and isScanning do
                    if not pendingReset then
                        local charPos = getCharPos()
                        refreshFlagCache()
                        
                        local misplacedFlags = {}
                        for part, _ in pairs(knownSafe) do
                            if part and part:IsDescendantOf(workspace) and isUnrevealed(part) and hasFlag(part) then
                                table.insert(misplacedFlags, part)
                            end
                        end
                        sortByProximity(misplacedFlags, charPos)
                        
                        for _, part in ipairs(misplacedFlags) do
                            if not isAutoTouching or not isScanning or pendingReset then break end
                            clickTile(part)
                            task.wait(0.02)
                        end
                        
                        local minesToFlag = {}
                        for part, _ in pairs(knownMines) do
                            if part and part:IsDescendantOf(workspace) and isUnrevealed(part) and not hasFlag(part) then
                                table.insert(minesToFlag, part)
                            end
                        end
                        sortByProximity(minesToFlag, charPos)
                        
                        for _, part in ipairs(minesToFlag) do
                            if not isAutoTouching or not isScanning or pendingReset then break end
                            clickTile(part)
                            task.wait(0.02)
                        end
                        
                        local safeToReveal = {}
                        for part, _ in pairs(knownSafe) do
                            if part and part:IsDescendantOf(workspace) and isUnrevealed(part) and not hasFlag(part) then
                                table.insert(safeToReveal, part)
                            end
                        end
                        sortByProximity(safeToReveal, charPos)
                        
                        if #safeToReveal > 0 then
                            local batchCount = math.min(#safeToReveal, BATCH_SIZE)
                            for i = 1, batchCount do
                                local part = safeToReveal[i]
                                task.spawn(function()
                                    if isAutoTouching and isScanning and not pendingReset then
                                        triggerTileTouch(part)
                                    end
                                end)
                            end
                            task.wait(0.05)
                        else
                            task.wait(0.08)
                        end
                    else
                        task.wait(0.1) 
                    end
                end
                
                isAutoTouching = false
            end)
        end
    end,
})

AutoTab:CreateToggle({
    Name = "Anti-Lag",
    CurrentValue = false,
    Flag = "AntiLagFlag",
    Callback = function(Value)
        isAntiLagOn = Value
    end,
})

AutoTab:CreateToggle({
    Name = "Unflag Watcher",
    CurrentValue = true,
    Flag = "UnflagWatcher",
    Callback = function(Value)
        unflagWatcherEnabled = Value
    end,
})

AutoTab:CreateButton({
    Name = "Destroy UI",
    Callback = function()
        isScanning = false
        isAutoTouching = false
        isAntiLagOn = false
        for _, conn in pairs(connections) do conn:Disconnect() end
        for _, bb in pairs(trackedBillboards) do if bb and bb.Parent then bb:Destroy() end end
        Rayfield:Destroy()
    end,
})

-- Unflag watcher
local function copyActiveFlagsToLast()
    lastFlagPositions = {}
    for _, p in ipairs(activeFlagPositions) do
        table.insert(lastFlagPositions, p)
    end
end

local function runUnflagWatcherLoop()
    task.spawn(function()
        -- initialize
        refreshFlagCache()
        copyActiveFlagsToLast()
        while true do
            task.wait(0.25)
            refreshFlagCache()
            if unflagWatcherEnabled then
                local charPos = getCharPos()
                if charPos then
                    for _, prevPos in ipairs(lastFlagPositions) do
                        if (prevPos - charPos).Magnitude <= UNFLAG_RADIUS then
                            -- check if this prevPos still exists in activeFlagPositions (within small epsilon)
                            local found = false
                            for _, curPos in ipairs(activeFlagPositions) do
                                if (curPos - prevPos).Magnitude < 0.6 then found = true; break end
                            end
                            if not found then
                                -- flag was removed near player -> freeze
                                local char = player.Character
                                local humanoid = char and char:FindFirstChildWhichIsA("Humanoid")
                                if humanoid then
                                    local prevWalk = humanoid.WalkSpeed
                                    humanoid.WalkSpeed = 0
                                    task.delay(UNFLAG_FREEZE_TIME, function()
                                        if humanoid then
                                            -- restore safely (if player still exists)
                                            pcall(function() humanoid.WalkSpeed = prevWalk end)
                                        end
                                    end)
                                end
                                break
                            end
                        end
                    end
                end
            end
            -- update baseline for next iteration
            copyActiveFlagsToLast()
        end
    end)
end

-- start watcher immediately
runUnflagWatcherLoop()

-- Save to repo note (changelog)
-- Version: v16
-- Changes: restored original solver logic; added guess highlight + percent billboard; added unflag watcher (configurable radius/duration)
