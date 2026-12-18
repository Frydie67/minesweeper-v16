local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

for _, g in ipairs(playerGui:GetChildren()) do
    if g.Name == "enjoy" then g:Destroy() end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "enjoy"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 188, 0, 112)
mainFrame.Position = UDim2.new(0.5, -94, 0.12, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 19)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(34, 37, 44)
stroke.Thickness = 1
stroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 30)
topBar.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 8)
topCorner.Parent = topBar

local topFill = Instance.new("Frame")
topFill.Size = UDim2.new(1, 0, 0, 8)
topFill.Position = UDim2.new(0, 0, 1, -8)
topFill.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
topFill.BorderSizePixel = 0
topFill.Parent = topBar

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, 0, 0, 1)
divider.Position = UDim2.new(0, 0, 1, 0)
divider.BackgroundColor3 = Color3.fromRGB(34, 37, 44)
divider.BorderSizePixel = 0
divider.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -24, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "enjoy"
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextColor3 = Color3.fromRGB(235, 238, 245)
titleLabel.Font = Enum.Font.GothamMedium
titleLabel.TextSize = 13
titleLabel.Parent = topBar

local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil

topBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

topBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -40)
body.Position = UDim2.new(0, 10, 0, 36)
body.BackgroundTransparency = 1
body.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 8)
layout.Parent = body

local function styleButton(btn, active)
    btn.BackgroundColor3 = active and Color3.fromRGB(28, 72, 46) or Color3.fromRGB(24, 26, 31)
    btn.TextColor3 = active and Color3.fromRGB(134, 239, 172) or Color3.fromRGB(165, 170, 180)
    local st = btn:FindFirstChildOfClass("UIStroke")
    if st then
        st.Color = active and Color3.fromRGB(52, 130, 82) or Color3.fromRGB(42, 46, 55)
    end
end

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.5, -4, 0, 34)
toggleBtn.Text = "ESP: OFF"
toggleBtn.Font = Enum.Font.GothamMedium
toggleBtn.TextSize = 12
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = body

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

local btnStroke = Instance.new("UIStroke")
btnStroke.Thickness = 1
btnStroke.Parent = toggleBtn

local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0.5, -4, 0, 34)
autoBtn.Text = "AUTO: OFF"
autoBtn.Font = Enum.Font.GothamMedium
autoBtn.TextSize = 12
autoBtn.AutoButtonColor = false
autoBtn.Parent = body

local autoCorner = Instance.new("UICorner")
autoCorner.CornerRadius = UDim.new(0, 6)
autoCorner.Parent = autoBtn

local autoStroke = Instance.new("UIStroke")
autoStroke.Thickness = 1
autoStroke.Parent = autoBtn

styleButton(toggleBtn, false)
styleButton(autoBtn, false)

local isActive = false
local isAuto = false

local safeTilesToTouch = {}
local mineTilesToFlag = {}

local CFG = {
    TrustFlags = true,
    MaxBruteForce = 1000,
    MaxSolutions = math.huge,
    MaxNodes = 500_000_000,
    MonteCarloSamples = 100_000,
    MaxSolveTime = 2.0,
    MaxDPOps = 10_000_000,
    MaxCascade = 12,
    Debounce = 0.0,
    MinesValueIsRemaining = false,
}

local FlagFolder = workspace:WaitForChild("Flag")
local Parts = FlagFolder:WaitForChild("Parts")
local Info = RS:WaitForChild("Info")
local GameRunning = Info:WaitForChild("GameRunning")
local MinesVal = Info:FindFirstChild("Mines")
local FlagsRoot = RS:WaitForChild("Flags")

local function ReadSettings()
    local s = Info:FindFirstChild("Settings")
    local gx = s and (s:GetAttribute("GridSizeX") or s:GetAttribute("GridSize"))
    local gz = s and s:GetAttribute("GridSizeZ") or gx
    local ts = (s and s:GetAttribute("TileSize")) or 4
    if typeof(gx) == "Vector2" then gx, gz = gx.X, gx.Y
    elseif typeof(gx) == "Vector3" then gx, gz = gx.X, gx.Z end
    return gx, gz, ts, s
end

local GridW, GridH, TileStep, SettingsObj = ReadSettings()
local TotalTiles = GridW and GridH and GridW * GridH or nil
local TotalMines = MinesVal and MinesVal.Value or 0

local VizFolder = Instance.new("Folder")
VizFolder.Name = "enjoyViz"
VizFolder.Parent = workspace

local COLOR = {
    Safe = Color3.fromRGB(0, 255, 0),
    Mine = Color3.fromRGB(255, 0, 0),
    Best = Color3.fromRGB(170, 0, 255),
    Unknown = Color3.fromRGB(255, 255, 0),
}

local function ProbColor(p)
    return p < 0.5
        and Color3.fromRGB(64, 224, 255):Lerp(Color3.fromRGB(255, 255, 0), p * 2)
        or Color3.fromRGB(255, 255, 0):Lerp(Color3.fromRGB(255, 110, 0), (p - 0.5) * 2)
end

local function RGBKey(c)
    return math.round(c.R * 255) * 65536
         + math.round(c.G * 255) * 256
         + math.round(c.B * 255)
end

local function MakeKey(r, g, b) return r * 65536 + g * 256 + b end

local Pool = {}
local Overlays = {}
local DrawKey = {}

local function PoolAcquire(tile)
    local vp = table.remove(Pool) or (function()
        local p = Instance.new("Part")
        p.Name = "SolverViz"
        p.CastShadow = false
        p.Material = Enum.Material.Neon
        p.CanCollide = false
        p.CanQuery = false
        p.Anchored = true
        local sg = Instance.new("SurfaceGui")
        sg.Name = "SurfaceGui"
        sg.Face = Enum.NormalId.Top
        sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        sg.PixelsPerStud = 25
        sg.Parent = p
        local lb = Instance.new("TextLabel")
        lb.Name = "Label"
        lb.BackgroundTransparency = 1
        lb.BorderSizePixel = 0
        lb.Size = UDim2.new(1,0,1,0)
        lb.AnchorPoint = Vector2.new(0.5, 0.5)
        lb.Position = UDim2.new(0.5,0,0.5,0)
        lb.Font = Enum.Font.SourceSansBold
        lb.TextColor3 = Color3.new(0,0,0)
        lb.TextSize = 70
        lb.TextStrokeTransparency = 0.6
        lb.Parent = sg
        return p
    end)()
    vp.Size = tile.Size * 0.8
    vp.Position = tile.Position + Vector3.new(0, 1.5, 0)
    vp.Parent = VizFolder
    return vp
end

local function PoolRelease(vp)
    vp.Parent = nil
    table.insert(Pool, vp)
end

local function Draw(tile, col, text, hidden)
    local key = RGBKey(col) * 4 + (hidden and 2 or 0) + (text ~= "" and 1 or 0)
    if DrawKey[tile] == key then return end
    DrawKey[tile] = key
    local vp = Overlays[tile] or PoolAcquire(tile)
    Overlays[tile] = vp
    vp.Color = col
    vp.Transparency = hidden and 1 or 0.3
    local lb = vp.SurfaceGui.Label
    lb.Text = text
    lb.TextTransparency = hidden and 1 or 0
end

local function Undraw(tile)
    local vp = Overlays[tile]
    if not vp then return end
    PoolRelease(vp)
    Overlays[tile] = nil
    DrawKey[tile] = nil
end

local function ClearAll()
    for tile in next, Overlays do Undraw(tile) end
    safeTilesToTouch = {}
    mineTilesToFlag = {}
end

local function GridKey(gx, gz) return (gx + 4096) * 8192 + (gz + 4096) end

local GridStep = nil
local Grid = {}
local Adjacency = {}
local TileIndex = {}
local TileCount = 0
local BoundsDirty = true
local BoardBounds = nil
local LastSig = nil

local OFFSETS = { {-1,-1},{0,-1},{1,-1},{-1,0},{1,0},{-1,1},{0,1},{1,1} }

local function TileGridPos(t)
    local step = TileStep or (GridStep and GridStep.X)
    if not step then return nil, nil end
    return math.round(t.Position.X / step),
           math.round(t.Position.Z / (TileStep or GridStep.Z))
end

local function IsEdge(gx, gz)
    return GridW and GridH
       and (gx <= 1 or gx >= GridW or gz <= 1 or gz >= GridH)
end

local function IsCorner(gx, gz)
    return GridW and GridH
       and (gx <= 1 or gx >= GridW) and (gz <= 1 or gz >= GridH)
end

local function RefreshBounds()
    BoundsDirty = false
    if GridW and GridH then
        BoardBounds = { MinX=1, MinZ=1, W=GridW, H=GridH }
        return
    end
    local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
    for t in next, Adjacency do
        local gx, gz = TileGridPos(t)
        if gx then
            if gx < minX then minX = gx end
            if gx > maxX then maxX = gx end
            if gz < minZ then minZ = gz end
            if gz > maxZ then maxZ = gz end
        end
    end
    BoardBounds = (minX < math.huge)
        and { MinX=minX, MinZ=minZ, W=maxX-minX+1, H=maxZ-minX+1 }
        or nil
end

local FlagModelNames = {}

local function Reflag()
    local t = {}
    local flagFolder = FlagsRoot or workspace:FindFirstChild("Flag")
    if flagFolder then
        local subFolders = flagFolder:GetChildren()
        for i = 1, #subFolders do
            local sub = subFolders[i]
            if sub:IsA("Folder") then
                local models = sub:GetChildren()
                for j = 1, #models do
                    t[models[j].Name] = true
                end
            end
        end
    end
    FlagModelNames = t
end
Reflag()

local FlagCache = {}

local function ScanTileFlag(tile)
    local children = tile:GetChildren()
    for i = 1, #children do
        local c = children[i]
        if c:IsA("Model") and FlagModelNames[c.Name] then
            FlagCache[tile] = true
            return true
        end
    end
    FlagCache[tile] = false
    return false
end

local function HasFlag(tile)
    local cached = FlagCache[tile]
    if cached == nil then
        return ScanTileFlag(tile)
    end
    return cached
end

local function GetNumber(tile)
    local g = tile:FindFirstChild("NumberGui")
    local l = g and g:FindFirstChild("TextLabel")
    return (l and tonumber(l.Text)) or 0
end

local RevealedCache = {}

local function ScanRevealed(tile)
    if not tile then return false end
    if tile:FindFirstChild("NumberGui") then
        RevealedCache[tile] = true
        return true
    end
    local descendants = tile:GetDescendants()
    for i = 1, #descendants do
        if descendants[i].Name == "NumberGui" then
            RevealedCache[tile] = true
            return true
        end
    end
    RevealedCache[tile] = false
    return false
end

local function IsRevealedTile(tile)
    if not tile then return false end
    local cached = RevealedCache[tile]
    if cached == nil then
        return ScanRevealed(tile)
    end
    return cached
end

local function triggerTileTouch(targetTile)
    if not targetTile or not targetTile:IsDescendantOf(workspace) then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if (hrp.Position - targetTile.Position).Magnitude > 50 then return end
    local limb = char:FindFirstChild("RightFoot") 
        or char:FindFirstChild("Right Leg") 
        or char:FindFirstChild("LeftFoot") 
        or char:FindFirstChild("Left Leg")
        or hrp
    if not limb then return end
    if typeof(firetouchinterest) == "function" then
        firetouchinterest(limb, targetTile, 0)
        firetouchinterest(limb, targetTile, 1)
    end
end

local function triggerTileFlag(targetTile)
    if not targetTile or not targetTile:IsDescendantOf(workspace) then return end
    if HasFlag(targetTile) then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp or (hrp.Position - targetTile.Position).Magnitude > 50 then return end
    local cd = targetTile:FindFirstChildOfClass("ClickDetector") or targetTile:FindFirstChildWhichIsA("ClickDetector", true)
    if cd and typeof(fireclickdetector) == "function" then
        fireclickdetector(cd, 1)
        fireclickdetector(cd, 0)
    end
end

task.spawn(function()
    while true do
        task.wait(0.05)
        if isAuto and isActive and GameRunning.Value then
            for tile, _ in pairs(safeTilesToTouch) do
                if tile and tile.Parent then
                    triggerTileTouch(tile)
                end
            end
            for tile, _ in pairs(mineTilesToFlag) do
                if tile and tile.Parent then
                    triggerTileFlag(tile)
                end
            end
        end
    end
end)

local ConnColor = {}
local ConnDesc = {}
local ConnDescRemoving = {}
local ConnText = {}
local ConnFlag = {}
local ConnTop = {}

local Solving = false
local SolveQueued = false
local Pending = false

local Solve

local function QueueSolve()
    if not isActive or not GameRunning.Value then
        LastSig = nil
        Pending = false
        ClearAll()
        return
    end

    if Solving then
        Pending = true
        return
    end

    if SolveQueued then return end
    SolveQueued = true

    task.defer(function()
        SolveQueued = false
        if not isActive or not GameRunning.Value then
            Pending = false
            LastSig = nil
            ClearAll()
            return
        end

        if Solving then
            Pending = true
            return
        end

        Solving = true
        repeat
            Pending = false
            local ok, err = pcall(Solve)
            if not ok then
                warn("[enjoy] " .. tostring(err))
            end
        until not Pending or not isActive or not GameRunning.Value

        Solving = false

        if not isActive or not GameRunning.Value then
            Pending = false
            LastSig = nil
            ClearAll()
        elseif Pending then
            QueueSolve()
        end
    end)
end

function Solve()
    if not isActive or not GameRunning.Value then ClearAll(); return end

    local hasMines = MinesVal ~= nil
    local mineTotal = hasMines and MinesVal.Value or 0
    TotalMines = mineTotal

    local greenTiles = {}
    local beigeSet = {}
    local flagged = {}
    local sig = (TileCount * 2246822519 + mineTotal * 3266489917) % 4294967291

    for t in next, Adjacency do
        local k = RGBKey(t.Color)
        if IsRevealedTile(t) then
            beigeSet[t] = true
            sig = (sig + (k + GetNumber(t) * 97 + 11) * 31 + 7) % 4294967291
        else
            greenTiles[#greenTiles+1] = t
            local fl = HasFlag(t)
            flagged[t] = fl
            sig = (sig + (k + (fl and 6151 or 0)) * 31 + 7) % 4294967291
        end
    end

    if sig == LastSig then return end
    if BoundsDirty then RefreshBounds() end

    local state = {}
    for i = 1, #greenTiles do state[greenTiles[i]] = 0 end
    if CFG.TrustFlags then
        for i = 1, #greenTiles do
            local t = greenTiles[i]
            if flagged[t] then state[t] = 2 end
        end
    end

    local cons = {}
    local consOf = {}
    local contra = false

    local function BuildConstraints()
        cons, consOf, contra = {}, {}, false
        for b in next, beigeSet do
            local n = GetNumber(b)
            if n > 0 then
                local c = { Set={}, List={}, Rem=n }
                local nbs = Adjacency[b]
                for i = 1, #nbs do
                    local nb = nbs[i]
                    local s = state[nb]
                    if s == 0 then
                        c.Set[nb] = true
                        c.List[#c.List+1] = nb
                        local lst = consOf[nb]
                        if not lst then lst = {}; consOf[nb] = lst end
                        lst[#lst+1] = c
                    elseif s == 2 then
                        c.Rem -= 1
                    end
                end
                if #c.List > 0 then
                    cons[#cons+1] = c
                elseif c.Rem ~= 0 then
                    contra = true
                end
            end
        end
    end

    local function Propagate()
        local changed = false
        for i = 1, #cons do
            local c = cons[i]
            local target = (c.Rem == 0) and 1 or (c.Rem >= #c.List and 2 or 0)
            if target ~= 0 then
                local list = c.List
                for j = 1, #list do
                    local t = list[j]
                    if state[t] == 0 then state[t] = target; changed = true end
                end
            end
        end
        return changed
    end

    local function SubsetClosure()
        local resolved = false
        for _ = 1, 32 do
            local n, seen, newOnes, added = #cons, {}, {}, false
            for i = 1, n do
                local ids = {}
                local lst = cons[i].List
                for j = 1, #lst do ids[#ids+1] = TileIndex[lst[j]] end
                table.sort(ids)
                local h = 0
                for j = 1, #ids do h = (h * 131 + ids[j]) % 4294967291 end
                seen[h] = true
            end
            for i = 1, n do
                local a = cons[i]
                local cand = {}
                local aList = a.List
                for j = 1, #aList do
                    local t = aList[j]
                    local lst = consOf[t]
                    if lst then
                        for k = 1, #lst do
                            local b = lst[k]
                            if b ~= a and #b.List > #a.List then cand[b] = true end
                        end
                    end
                end
                for b in next, cand do
                    local sub = true
                    local aSet = a.Set
                    for j = 1, #aList do
                        if not b.Set[aList[j]] then sub = false; break end
                    end
                    if sub then
                        local rem = b.Rem - a.Rem
                        local diff = {}
                        local bList = b.List
                        for j = 1, #bList do
                            local t = bList[j]
                            if not aSet[t] then diff[#diff+1] = t end
                        end
                        if #diff > 0 then
                            if rem == 0 or rem == #diff then
                                local s = (rem == 0) and 1 or 2
                                for j = 1, #diff do
                                    local t = diff[j]
                                    if state[t] == 0 then state[t] = s; resolved = true end
                                end
                            else
                                local ids = {}
                                for j = 1, #diff do ids[#ids+1] = TileIndex[diff[j]] end
                                table.sort(ids)
                                local h = 0
                                for j = 1, #ids do h = (h*131+ids[j])%4294967291 end
                                if not seen[h] then
                                    seen[h] = true
                                    local nc = { Set={}, List=diff, Rem=rem }
                                    for j = 1, #diff do
                                        local t = diff[j]
                                        nc.Set[t] = true
                                        local lst = consOf[t]
                                        if not lst then lst={}; consOf[t]=lst end
                                        lst[#lst+1] = nc
                                    end
                                    newOnes[#newOnes+1] = nc
                                    added = true
                                end
                            end
                        end
                    end
                end
            end
            for i = 1, #newOnes do cons[#cons+1] = newOnes[i] end
            if resolved or not added then break end
        end
        return resolved
    end

    local function GaussianElim()
        if #cons == 0 then return false end
        local tileList, tilePos = {}, {}
        for i = 1, #cons do
            local lst = cons[i].List
            for j = 1, #lst do
                local t = lst[j]
                if not tilePos[t] then
                    tileList[#tileList+1] = t
                    tilePos[t] = #tileList
                end
            end
        end
        local nv = #tileList
        local nc = #cons
        if nv == 0 then return false end

        local mat = {}
        for ri = 1, nc do
            local c = cons[ri]
            local row = table.create(nv + 1, 0)
            local lst = c.List
            for j = 1, #lst do
                row[tilePos[lst[j]]] = 1
            end
            row[nv + 1] = c.Rem
            mat[ri] = row
        end

        local pivot = {}
        local pr = 1
        for col = 1, nv do
            local found = nil
            for r = pr, nc do
                if mat[r][col] == 1 then found = r; break end
            end
            if found then
                mat[pr], mat[found] = mat[found], mat[pr]
                pivot[col] = pr
                for r = 1, nc do
                    if r ~= pr and mat[r][col] == 1 then
                        local rowR = mat[r]
                        local rowP = mat[pr]
                        for c2 = col, nv + 1 do
                            rowR[c2] = rowR[c2] - rowP[c2]
                            if rowR[c2] < 0 then rowR[c2] += 2 end
                        end
                    end
                end
                pr += 1
            end
        end

        local resolved = false
        for r = 1, nc do
            local row = mat[r]
            local rhs = row[nv + 1]
            local nonzero, lastCol = 0, 0
            for col = 1, nv do
                if row[col] ~= 0 then nonzero += 1; lastCol = col end
            end
            if nonzero == 1 then
                local t = tileList[lastCol]
                if rhs == 0 and state[t] == 0 then
                    state[t] = 1; resolved = true
                elseif rhs == 1 and state[t] == 0 then
                    state[t] = 2; resolved = true
                end
            end
        end
        return resolved
    end

    local function Deduct()
        for _ = 1, 64 do
            BuildConstraints()
            if contra then return false end
            for i = 1, #cons do
                local c = cons[i]
                if c.Rem < 0 or c.Rem > #c.List then return false end
            end
            local ch = Propagate()
            if SubsetClosure() then ch = true end
            if GaussianElim() then ch = true end
            if not ch then break end
        end
        return true
    end

    local function ComputeBudget()
        if not hasMines then return math.huge end
        local found = 0
        for i = 1, #greenTiles do
            local t = greenTiles[i]
            if state[t] == 2 then
                if not (CFG.MinesValueIsRemaining and CFG.TrustFlags and flagged[t]) then
                    found += 1
                end
            end
        end
        return math.max(0, math.floor(
            CFG.MinesValueIsRemaining and mineTotal - found or mineTotal - found + 0.5
        ))
    end

    local function MakeSearch(tiles)
        local n = #tiles
        local tIdx = {}
        for i = 1, n do tIdx[tiles[i]] = i end

        local cSet, cList = {}, {}
        for i = 1, n do
            local lst = consOf[tiles[i]]
            if lst then
                for j = 1, #lst do
                    local c = lst[j]
                    if not cSet[c] then cSet[c]=true; cList[#cList+1]=c end
                end
            end
        end
        local nc = #cList
        local vCon = table.create(n)
        local cVar = table.create(nc)
        local cRem = table.create(nc)
        for i = 1, n do vCon[i] = {} end
        for ci = 1, nc do
            local c = cList[ci]
            cRem[ci] = c.Rem
            local vars = {}
            local cListItems = c.List
            for j = 1, #cListItems do
                local vi = tIdx[cListItems[j]]
                if vi then
                    vars[#vars+1] = vi
                    local vc = vCon[vi]; vc[#vc+1] = ci
                end
            end
            cVar[ci] = vars
        end

        local placed = table.create(nc, 0)
        local left = table.create(nc, 0)
        for ci = 1, nc do left[ci] = #cVar[ci] end
        local asgn = table.create(n, -1)
        local trail = {}
        local mines = {}
        local count = 0

        local propQ = {}

        local function assign(v, val)
            asgn[v] = val; trail[#trail+1] = v; count += 1
            if val == 1 then mines[#mines+1] = v end
            local vc = vCon[v]
            for i = 1, #vc do
                local ci = vc[i]
                left[ci] -= 1
                if val == 1 then placed[ci] += 1 end
                propQ[#propQ+1] = ci
            end
        end

        local function prop()
            while #propQ > 0 do
                local ci = propQ[#propQ]; propQ[#propQ] = nil
                local need = cRem[ci] - placed[ci]
                local lft = left[ci]
                if need < 0 or need > lft then
                    for i = 1, #propQ do propQ[i] = nil end
                    return false
                end
                if lft > 0 then
                    local forced = (need == 0) and 0 or (need == lft and 1 or -1)
                    if forced >= 0 then
                        local cVars = cVar[ci]
                        for i = 1, #cVars do
                            local vi = cVars[i]
                            if asgn[vi] == -1 then assign(vi, forced) end
                        end
                    end
                end
            end
            return true
        end

        local function undo(mark)
            while #trail > mark do
                local v = trail[#trail]; trail[#trail] = nil
                local val = asgn[v]; asgn[v] = -1; count -= 1
                if val == 1 then mines[#mines] = nil end
                local vc = vCon[v]
                for i = 1, #vc do
                    local ci = vc[i]
                    left[ci] += 1
                    if val == 1 then placed[ci] -= 1 end
                end
            end
        end

        return {
            N=n, NC=nc, VCon=vCon, CVar=cVar, CRem=cRem,
            Placed=placed, Left=left, Asgn=asgn,
            Trail=trail, Mines=mines,
            Count=function() return count end,
            Assign=assign, Prop=prop, Undo=undo,
        }
    end

    local nodesBudget = { n = 0 }
    local deadline = os.clock() + CFG.MaxSolveTime
    local maxBudget = math.huge

    local function Enumerate(tiles)
        local s = MakeSearch(tiles)
        local n, nc = s.N, s.NC
        local cVar = s.CVar; local cRem = s.CRem
        local placed = s.Placed; local left = s.Left
        local asgn = s.Asgn; local trail = s.Trail
        local mines = s.Mines
        local assign = s.Assign; local prop = s.Prop; local undo = s.Undo
        local vCon = s.VCon
        local cbm = {}
        local freq = table.create(n)
        local total = 0
        local aborted = false
        local localN = 0

        local function pickVar()
            local bestV, bestSlack, bestDeg = -1, math.huge, -1
            for ci = 1, nc do
                if left[ci] > 0 then
                    local slack = left[ci] - (cRem[ci] - placed[ci])
                    if slack < bestSlack then
                        bestSlack = slack; bestV = -1; bestDeg = -1
                        local cVars = cVar[ci]
                        for i = 1, #cVars do
                            local v = cVars[i]
                            if asgn[v] == -1 then
                                local d = #vCon[v]
                                if d > bestDeg then bestDeg = d; bestV = v end
                            end
                        end
                    end
                end
            end
            return bestV
        end

        local function bt()
            if aborted then return end
            localN += 1
            nodesBudget.n += 1
            if localN % 512 == 0 and
               (nodesBudget.n >= CFG.MaxNodes or os.clock() > deadline) then
                aborted = true; return
            end
            if s.Count() == n then
                total += 1
                local m = #mines
                cbm[m] = (cbm[m] or 0) + 1
                for i = 1, #mines do
                    local v = mines[i]
                    local f = freq[v]
                    if not f then f = {}; freq[v] = f end
                    f[m] = (f[m] or 0) + 1
                end
                if total >= CFG.MaxSolutions then aborted = true end
                return
            end
            local v = pickVar()
            if v < 0 then return end
            local mark = #trail
            assign(v, 0); if prop() then bt() end; undo(mark)
            if aborted then return end
            if #mines + 1 <= maxBudget then
                assign(v, 1); if prop() then bt() end; undo(mark)
            end
        end

        bt()
        return cbm, freq, total, aborted
    end

    local function SamplePart(tiles)
        local s = MakeSearch(tiles)
        local n = s.N
        local vCon = s.VCon
        local cRem = s.CRem
        local placed = s.Placed; local left = s.Left
        local asgn = s.Asgn; local mines = s.Mines
        local assign = s.Assign; local prop = s.Prop; local undo = s.Undo

        local order = table.create(n)
        for i = 1, n do order[i] = i end

        local density
        if hasMines and TotalTiles then
            local unrevealed = math.max(1, TotalTiles - TileCount + #greenTiles)
            density = math.clamp(mineTotal / unrevealed, 0.02, 0.98)
        elseif hasMines then
            density = math.clamp(mineTotal / math.max(1, #greenTiles), 0.02, 0.98)
        else
            density = 0.21
        end

        local cbmS = {}
        local freqS = table.create(n)
        local valid = 0

        for _ = 1, CFG.MonteCarloSamples do
            if _ % 32 == 0 and os.clock() > deadline then break end
            for i = n, 2, -1 do
                local j = math.random(i)
                order[i], order[j] = order[j], order[i]
            end
            local ok = true
            for pos = 1, n do
                local v = order[pos]
                if asgn[v] == -1 then
                    local canMine, canSafe, pn, pd = true, true, 0, 0
                    local vc = vCon[v]
                    for i = 1, #vc do
                        local ci = vc[i]
                        local need = cRem[ci] - placed[ci]
                        if need <= 0 then canMine = false end
                        if need > left[ci] - 1 then canSafe = false end
                        pn += need; pd += left[ci]
                    end
                    if canMine and canSafe then
                        local val = (math.random() < (pd > 0 and pn/pd or density)) and 1 or 0
                        assign(v, val)
                        if not prop() then ok = false; break end
                    elseif canMine then
                        assign(v, 1)
                        if not prop() then ok = false; break end
                    elseif canSafe then
                        assign(v, 0)
                        if not prop() then ok = false; break end
                    else
                        ok = false; break
                    end
                end
            end
            if ok and s.Count() == n then
                valid += 1
                local m = #mines
                cbmS[m] = (cbmS[m] or 0) + 1
                for i = 1, #mines do
                    local v = mines[i]
                    local f = freqS[v]
                    if not f then f = {}; freqS[v] = f end
                    f[m] = (f[m] or 0) + 1
                end
            end
            undo(0)
        end
        return cbmS, freqS, valid
    end

    local ok = Deduct()
    if not ok and CFG.TrustFlags then
        for i = 1, #greenTiles do state[greenTiles[i]] = 0 end
        Deduct()
    end

    do
        local b = ComputeBudget()
        if b ~= math.huge then
            local unknowns = {}
            for i = 1, #greenTiles do
                local t = greenTiles[i]
                if state[t] == 0 then unknowns[#unknowns+1] = t end
            end
            if #unknowns > 0 then
                if b == 0 then
                    for i = 1, #unknowns do state[unknowns[i]] = 1 end; Deduct()
                elseif b == #unknowns then
                    for i = 1, #unknowns do state[unknowns[i]] = 2 end; Deduct()
                end
            end
        end
    end
    if not isActive or not GameRunning.Value then ClearAll(); return end

    local prob = {}
    local freeProb = 0.5
    local frontier = {}
    local freeTiles = {}
    local failedParts = {}

    for cascade = 1, CFG.MaxCascade do
        if os.clock() > deadline then break end

        local budget = ComputeBudget()
        local nUnknown = 0
        for i = 1, #greenTiles do
            if state[greenTiles[i]] == 0 then nUnknown += 1 end
        end
        if budget ~= math.huge then
            budget = math.min(budget, nUnknown)
            maxBudget = budget
        end

        prob, frontier, freeTiles = {}, {}, {}
        for i = 1, #greenTiles do
            local t = greenTiles[i]
            if state[t] == 0 then
                if consOf[t] then frontier[#frontier+1] = t
                else freeTiles[#freeTiles+1] = t end
            end
        end

        local parts, visited = {}, {}
        for i = 1, #frontier do
            local seed = frontier[i]
            if not visited[seed] then
                local component = {}
                local q, qh = {seed}, 1
                visited[seed] = true
                while qh <= #q do
                    local cur = q[qh]; qh += 1
                    component[#component+1] = cur
                    local lst = consOf[cur]
                    if lst then
                        for j = 1, #lst do
                            local cListItems = lst[j].List
                            for k = 1, #cListItems do
                                local u = cListItems[k]
                                if not visited[u] then
                                    visited[u] = true; q[#q+1] = u
                                end
                            end
                        end
                    end
                end
                table.sort(component, function(a, b)
                    local ax, az = TileGridPos(a)
                    local bx, bz = TileGridPos(b)
                    if ax and bx then
                        if ax ~= bx then return ax < bx end
                        if az ~= bz then return az < bz end
                    end
                    return (TileIndex[a] or 0) < (TileIndex[b] or 0)
                end)
                parts[#parts+1] = component
            end
        end

        local partData = {}
        failedParts = {}
        for i = 1, #parts do
            local tiles = parts[i]
            local done = false
            if #tiles <= CFG.MaxBruteForce then
                local cbm, freq, total, aborted = Enumerate(tiles)
                if not aborted and total > 0 then
                    partData[#partData+1] = { Tiles=tiles, Cbm=cbm, Freq=freq, Tot=total }
                    done = true
                end
            end
            if not done then
                local cbmS, freqS, valid = SamplePart(tiles)
                if valid > 0 then
                    partData[#partData+1] = { Tiles=tiles, Cbm=cbmS, Freq=freqS, Tot=valid }
                else
                    failedParts[#failedParts+1] = tiles
                end
            end
        end

        if not isActive or not GameRunning.Value then ClearAll(); return end

        if hasMines and budget ~= math.huge and #partData > 0 then
            local frontierMin, frontierMax = 0, 0
            for j = 1, #partData do
                local pdt = partData[j]
                local lo, hi = math.huge, 0
                for k in next, pdt.Cbm do
                    if k < lo then lo = k end
                    if k > hi then hi = k end
                end
                if lo < math.huge then
                    frontierMin += lo
                    frontierMax += hi
                end
            end
            local freeMin = budget - frontierMax
            local freeMax = budget - frontierMin
            local nFree = #freeTiles
            if nFree > 0 then
                if freeMax <= 0 then
                    for j = 1, #freeTiles do
                        local t = freeTiles[j]
                        if state[t] == 0 then state[t] = 1 end
                    end
                    Deduct()
                elseif freeMin >= nFree then
                    for j = 1, #freeTiles do
                        local t = freeTiles[j]
                        if state[t] == 0 then state[t] = 2 end
                    end
                    Deduct()
                end
            end
            for j = 1, #partData do
                local pdt = partData[j]
                local lo, hi = math.huge, 0
                for k in next, pdt.Cbm do
                    if k < lo then lo = k end
                    if k > hi then hi = k end
                end
                if lo == hi and lo < math.huge then
                    local tot = pdt.Tot
                    for v, fk in next, pdt.Freq do
                        local cnt = fk[lo] or 0
                        local t = pdt.Tiles[v]
                        if state[t] == 0 then
                            if cnt == tot then
                                state[t] = 2
                            elseif cnt == 0 then
                                state[t] = 1
                            end
                        end
                    end
                end
            end
        end

        local allUnknown = {}
        for i = 1, #greenTiles do
            local t = greenTiles[i]
            if state[t] == 0 then allUnknown[#allUnknown+1] = t end
        end
        local endgameThreshold = CFG.MaxBruteForce
        if #allUnknown > 0 and #allUnknown <= endgameThreshold
           and #allUnknown <= 60 then
            local cbmG, freqG, totalG, abortedG = Enumerate(allUnknown)
            if not abortedG and totalG > 0 then
                partData = {{ Tiles = allUnknown, Cbm = cbmG, Freq = freqG, Tot = totalG }}
                freeTiles = {}
            end
        end

        local NEG = -math.huge
        local p = #partData
        local weighted = false
        freeProb = 0.5

        local function LogAdd(a, b)
            if a == NEG then return b end
            if b == NEG then return a end
            if a < b then a, b = b, a end
            return a + math.log(1 + math.exp(b - a))
        end

        local function LogComb(n, k)
            if k < 0 or k > n then return NEG end
            k = math.min(k, n - k)
            local s = 0
            for i = 1, k do s += math.log(n-k+i) - math.log(i) end
            return s
        end

        if hasMines and p > 0 then
            local pre = { [0] = { [0] = 0 } }
            for i = 1, p do
                local row = {}
                for m, w in next, pre[i-1] do
                    for k, c in next, partData[i].Cbm do
                        local nm = m + k
                        if nm <= budget then
                            row[nm] = LogAdd(row[nm] or NEG, w + math.log(c))
                        end
                    end
                end
                local mx = NEG
                for _, w in next, row do if w > mx then mx = w end end
                if mx > NEG then
                    local cut = mx - 40
                    for m, w in next, row do if w < cut then row[m] = nil end end
                end
                pre[i] = row
            end

            local suf = { [p+1] = { [0] = 0 } }
            for i = p, 1, -1 do
                local row = {}
                for m, w in next, suf[i+1] do
                    for k, c in next, partData[i].Cbm do
                        local nm = m + k
                        if nm <= budget then
                            row[nm] = LogAdd(row[nm] or NEG, w + math.log(c))
                        end
                    end
                end
                local mx = NEG
                for _, w in next, row do if w > mx then mx = w end end
                if mx > NEG then
                    local cut = mx - 40
                    for m, w in next, row do if w < cut then row[m] = nil end end
                end
                suf[i] = row
            end

            local f = #freeTiles
            local lcCache = {}
            local function LC(k)
                local v = lcCache[k]
                if v == nil then v = LogComb(f, k); lcCache[k] = v end
                return v
            end

            local wTotal = NEG
            for m, wgt in next, pre[p] do
                wTotal = LogAdd(wTotal, wgt + LC(budget - m))
            end

            if wTotal > NEG then
                local ops = 0
                for i = 1, p do
                    local a, b = 0, 0
                    for _ in next, pre[i-1] do a += 1 end
                    for _ in next, suf[i+1] do b += 1 end
                    ops += a * b
                end
                if ops <= CFG.MaxDPOps then
                    weighted = true
                    for i = 1, #partData do
                        local pdt = partData[i]
                        local others = {}
                        for m1, w1 in next, pre[i-1] do
                            for m2, w2 in next, suf[i+1] do
                                local x = m1 + m2
                                others[x] = LogAdd(others[x] or NEG, w1 + w2)
                            end
                        end
                        local wo = {}
                        for k in next, pdt.Cbm do
                            local acc = NEG
                            for x, wgt in next, others do
                                acc = LogAdd(acc, wgt + LC(budget - k - x))
                            end
                            wo[k] = acc
                        end
                        for v, fk in next, pdt.Freq do
                            local num = NEG
                            for k, c in next, fk do
                                num = LogAdd(num, math.log(c) + (wo[k] or NEG))
                            end
                            prob[pdt.Tiles[v]] = math.clamp(math.exp(num - wTotal), 0, 1)
                        end
                        local tiles = pdt.Tiles
                        for j = 1, #tiles do
                            local t = tiles[j]
                            if prob[t] == nil then prob[t] = 0 end
                        end
                    end
                    if f > 0 then
                        local num = NEG
                        for m, wgt in next, pre[p] do
                            local fm = budget - m
                            if fm > 0 then
                                num = LogAdd(num, wgt + LC(fm) + math.log(fm))
                            end
                        end
                        freeProb = math.clamp(math.exp(num - wTotal) / f, 0, 1)
                    else
                        freeProb = 1
                    end
                end
            end
        end

        if not weighted then
            for i = 1, #partData do
                local pdt = partData[i]
                for v, fk in next, pdt.Freq do
                    local s = 0
                    for _, c in next, fk do s += c end
                    prob[pdt.Tiles[v]] = s / pdt.Tot
                end
                local tiles = pdt.Tiles
                for j = 1, #tiles do
                    local t = tiles[j]
                    if prob[t] == nil then prob[t] = 0 end
                end
            end
            if #freeTiles > 0 then
                if hasMines then
                    if TotalTiles then
                        local unrevealed = TotalTiles - TileCount
                        local unknownMines = math.max(0, mineTotal - (#greenTiles - nUnknown))
                        freeProb = math.clamp(unknownMines / math.max(1, unrevealed), 0, 1)
                    else
                        freeProb = math.clamp(budget / math.max(1, nUnknown), 0, 1)
                    end
                else
                    freeProb = 0.25
                end
            end
        end

        local resolved = false
        for t, pv in next, prob do
            if pv <= 1e-7 then
                state[t] = 1; resolved = true
            elseif pv >= 1 - 1e-7 then
                state[t] = 2; resolved = true
            end
        end
        if not resolved or cascade == CFG.MaxCascade then break end
        Deduct()
    end

    BuildConstraints()
    frontier, freeTiles = {}, {}
    for i = 1, #greenTiles do
        local t = greenTiles[i]
        if state[t] == 0 then
            if consOf[t] then frontier[#frontier+1] = t
            else freeTiles[#freeTiles+1] = t end
        end
    end

    local function InfoScore(t)
        local gx, gz = TileGridPos(t)
        local s = 0
        local nbs = Adjacency[t]
        for i = 1, #nbs do
            local nb = nbs[i]
            if state[nb] == 0 then
                s += 1
                if consOf[nb] then s += 2 end
            end
        end
        if gx and IsEdge(gx, gz) then
            s -= 1
            if IsCorner(gx, gz) then s -= 1 end
        end
        return s
    end

    local bestTile, bestProb, bestInfo = nil, math.huge, -1
    local TIE = 0.002

    local function Consider(t, pv)
        if not t then return end
        local inf = InfoScore(t)
        if pv < bestProb - TIE
        or (math.abs(pv - bestProb) <= TIE and inf > bestInfo) then
            bestProb = pv; bestTile = t; bestInfo = inf
        end
    end

    for t, pv in next, prob do
        if state[t] == 0 then Consider(t, pv) end
    end

    local function Centroid(tiles)
        local cx, cy, cz, n = 0, 0, 0, #tiles
        for i = 1, n do
            local p = tiles[i].Position; cx += p.X; cy += p.Y; cz += p.Z
        end
        return Vector3.new(cx/n, cy/n, cz/n)
    end
    local function Nearest(tiles, c)
        local best, bd = tiles[1], math.huge
        for i = 1, #tiles do
            local t = tiles[i]
            local d = (t.Position - c).Magnitude
            if d < bd then bd = d; best = t end
        end
        return best
    end

    for i = 1, #failedParts do
        local tiles = failedParts[i]
        local est = hasMines
            and math.clamp(mineTotal / math.max(1, #greenTiles), 0, 1)
            or 0.5
        Consider(Nearest(tiles, Centroid(tiles)), est)
    end

    if #freeTiles > 0 then
        local bf, bfp, bi = nil, math.huge, -1
        for i = 1, #freeTiles do
            local t = freeTiles[i]
            local inf = InfoScore(t)
            if freeProb < bfp - 1e-9
            or (math.abs(freeProb - bfp) <= 1e-9 and inf > bi) then
                bfp = freeProb; bf = t; bi = inf
            end
        end
        if bf then Consider(bf, bfp) end
    end

    if not isActive or not GameRunning.Value then ClearAll(); return end

    local newSafeList = {}
    local newMineList = {}
    local drawn = {}

    for i = 1, #greenTiles do
        local t = greenTiles[i]
        local s = state[t]
        local onBoundary = false
        local nbs = Adjacency[t]
        for j = 1, #nbs do
            if beigeSet[nbs[j]] then onBoundary = true; break end
        end

        if s == 2 and onBoundary then
            Draw(t, COLOR.Mine, "X", HasFlag(t)); drawn[t] = true
            newMineList[t] = true
        elseif s == 1 and onBoundary then
            Draw(t, COLOR.Safe, "", false); drawn[t] = true
            newSafeList[t] = true
        elseif s == 0 and onBoundary then
            local pv = prob[t]
            local col = (t == bestTile) and COLOR.Best
                     or (pv and ProbColor(pv) or COLOR.Unknown)
            Draw(t, col, "?", false); drawn[t] = true
        elseif s == 0 and t == bestTile then
            Draw(t, COLOR.Best, "?", false); drawn[t] = true
        end
    end
    
    safeTilesToTouch = newSafeList
    mineTilesToFlag = newMineList

    for t in next, Overlays do
        if not drawn[t] then 
            Undraw(t) 
            safeTilesToTouch[t] = nil
            mineTilesToFlag[t] = nil
        end
    end
    LastSig = sig
end

local function HookDescendant(d)
    if d:IsA("TextLabel") and not ConnText[d] then
        ConnText[d] = d:GetPropertyChangedSignal("Text"):Connect(QueueSolve)
    end
end

local function OnFlagEvent(tile, child)
    if child:IsA("Model") then
        if not FlagModelNames[child.Name] then
            Reflag()
            for registeredTile in next, Adjacency do
                ScanTileFlag(registeredTile)
            end
        end
        ScanTileFlag(tile)
        if FlagModelNames[child.Name] then
            QueueSolve()
        end
    end
end

local function RegisterTile(tile, skipQueue)
    if not tile:IsA("BasePart") or Adjacency[tile] then return end
    Adjacency[tile] = {}
    TileCount += 1
    TileIndex[tile] = TileCount
    ScanTileFlag(tile)
    ScanRevealed(tile)

    local gx, gz
    if TileStep then
        gx = math.round(tile.Position.X / TileStep)
        gz = math.round(tile.Position.Z / TileStep)
    else
        if not GridStep then GridStep = { X = tile.Size.X, Z = tile.Size.Z } end
        gx = math.round(tile.Position.X / GridStep.X)
        gz = math.round(tile.Position.Z / GridStep.Z)
    end

    for _, off in ipairs(OFFSETS) do
        local neighbor = Grid[GridKey(gx + off[1], gz + off[2])]
        if neighbor then
            local an = Adjacency[neighbor]
            Adjacency[tile][#Adjacency[tile]+1] = neighbor
            an[#an+1] = tile
        end
    end
    Grid[GridKey(gx, gz)] = tile
    BoundsDirty = true

    ConnColor[tile] = tile:GetPropertyChangedSignal("Color"):Connect(QueueSolve)
    local descendants = tile:GetDescendants()
    for i = 1, #descendants do HookDescendant(descendants[i]) end

    ConnDesc[tile] = tile.DescendantAdded:Connect(function(d)
        HookDescendant(d)
        if d.Name == "NumberGui" or d:FindFirstChild("NumberGui") then
            RevealedCache[tile] = true
            QueueSolve()
        end
    end)

    ConnDescRemoving[tile] = tile.DescendantRemoving:Connect(function(d)
        if d.Name == "NumberGui" or d:FindFirstChild("NumberGui") then
            task.defer(function()
                if tile and tile.Parent then
                    ScanRevealed(tile)
                    QueueSolve()
                else
                    RevealedCache[tile] = nil
                end
            end)
        end
    end)

    ConnFlag[tile] = {
        tile.ChildAdded:Connect(function(child) OnFlagEvent(tile, child) end),
        tile.ChildRemoved:Connect(function(child) OnFlagEvent(tile, child) end),
    }
    if not skipQueue then QueueSolve() end
end

local function SwapRemove(tbl, target)
    for i, v in ipairs(tbl) do
        if v == target then
            tbl[i] = tbl[#tbl]
            tbl[#tbl] = nil
            return
        end
    end
end

local function UnregisterTile(tile)
    Undraw(tile)
    safeTilesToTouch[tile] = nil
    mineTilesToFlag[tile] = nil
    if ConnColor[tile] then ConnColor[tile]:Disconnect(); ConnColor[tile] = nil end
    if ConnDesc[tile] then ConnDesc[tile]:Disconnect(); ConnDesc[tile] = nil end
    if ConnDescRemoving[tile] then ConnDescRemoving[tile]:Disconnect(); ConnDescRemoving[tile] = nil end
    FlagCache[tile] = nil
    RevealedCache[tile] = nil
    if ConnFlag[tile] then
        for i = 1, #ConnFlag[tile] do ConnFlag[tile][i]:Disconnect() end
        ConnFlag[tile] = nil
    end
    local descendants = tile:GetDescendants()
    for i = 1, #descendants do
        local d = descendants[i]
        if ConnText[d] then ConnText[d]:Disconnect(); ConnText[d] = nil end
    end

    local step = TileStep or (GridStep and GridStep.X)
    if step then
        local gx = math.round(tile.Position.X / step)
        local gz = math.round(tile.Position.Z / (TileStep or GridStep.Z))
        local k = GridKey(gx, gz)
        if Grid[k] == tile then Grid[k] = nil end
    end

    if Adjacency[tile] then
        local nbs = Adjacency[tile]
        for i = 1, #nbs do
            local nb = nbs[i]
            if Adjacency[nb] then SwapRemove(Adjacency[nb], tile) end
        end
        Adjacency[tile] = nil
    end
    TileIndex[tile] = nil
    TileCount -= 1
    BoundsDirty = true
end

local function DisconnectAll()
    for _, c in next, ConnColor do c:Disconnect() end
    for _, c in next, ConnDesc do c:Disconnect() end
    for _, c in next, ConnDescRemoving do c:Disconnect() end
    for _, c in next, ConnText do c:Disconnect() end
    for _, cs in next, ConnFlag do for i = 1, #cs do cs[i]:Disconnect() end end
    ConnColor, ConnDesc, ConnDescRemoving, ConnText, ConnFlag = {}, {}, {}, {}, {}
end

local function Setup()
    if not isActive then return end
    DisconnectAll()
    Adjacency, TileIndex, Grid = {}, {}, {}
    FlagCache, RevealedCache = {}, {}
    TileCount, LastSig, BoardBounds, BoundsDirty = 0, nil, nil, true

    GridW, GridH, TileStep, SettingsObj = ReadSettings()
    TotalTiles = GridW and GridH and GridW * GridH or nil
    if MinesVal then TotalMines = MinesVal.Value end

    ClearAll()
    local partsChildren = Parts:GetChildren()
    for i = 1, #partsChildren do RegisterTile(partsChildren[i], true) end
    QueueSolve()
end

local function Cleanup()
    ClearAll()
    DisconnectAll()
    for i = 1, #ConnTop do ConnTop[i]:Disconnect() end
    ConnTop = {}
    for i = 1, #Pool do Pool[i]:Destroy() end
    Pool = {}
    Adjacency, TileIndex, Grid = {}, {}, {}
    FlagCache, RevealedCache = {}, {}
    BoardBounds, LastSig = nil, nil
    if VizFolder and VizFolder.Parent then VizFolder:Destroy() end
end

toggleBtn.MouseButton1Click:Connect(function()
    isActive = not isActive
    if isActive then
        toggleBtn.Text = "ESP: ON"
        styleButton(toggleBtn, true)
        if not VizFolder or not VizFolder.Parent then
            VizFolder = Instance.new("Folder")
            VizFolder.Name = "enjoyViz"
            VizFolder.Parent = workspace
        end
        Setup()
    else
        toggleBtn.Text = "ESP: OFF"
        styleButton(toggleBtn, false)
        isAuto = false
        autoBtn.Text = "AUTO: OFF"
        styleButton(autoBtn, false)
        ClearAll()
        DisconnectAll()
    end
end)

autoBtn.MouseButton1Click:Connect(function()
    if not isActive then return end
    isAuto = not isAuto
    if isAuto then
        autoBtn.Text = "AUTO: ON"
        styleButton(autoBtn, true)
    else
        autoBtn.Text = "AUTO: OFF"
        styleButton(autoBtn, false)
    end
end)

ConnTop[#ConnTop+1] = Parts.ChildAdded:Connect(function(c) if isActive then RegisterTile(c, false) end end)
ConnTop[#ConnTop+1] = Parts.ChildRemoved:Connect(function(c) if isActive then UnregisterTile(c) end end)
ConnTop[#ConnTop+1] = GameRunning:GetPropertyChangedSignal("Value"):Connect(function()
    if GameRunning.Value and isActive then Setup()
    else LastSig = nil; ClearAll() end
end)
if MinesVal then
    ConnTop[#ConnTop+1] = MinesVal:GetPropertyChangedSignal("Value"):Connect(QueueSolve)
end
if SettingsObj then
    ConnTop[#ConnTop+1] = SettingsObj.AttributeChanged:Connect(function(attr)
        if (attr == "GridSize" or attr == "GridSizeX" or
            attr == "GridSizeZ" or attr == "TileSize") and GameRunning.Value and isActive then
            Setup()
        end
    end)
end
