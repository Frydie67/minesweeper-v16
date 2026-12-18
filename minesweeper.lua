local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local pgui = plr:WaitForChild("PlayerGui")

for _, v in ipairs(pgui:GetChildren()) do
	if v.Name == "enjoy" then
		v:Destroy()
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "enjoy"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pgui

local win = Instance.new("Frame")
win.Name = "win"
win.Size = UDim2.new(0, 184, 0, 108)
win.Position = UDim2.new(0.5, -92, 0.14, 0)
win.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
win.BorderSizePixel = 0
win.Parent = gui

Instance.new("UICorner", win).CornerRadius = UDim.new(0, 7)

local winStroke = Instance.new("UIStroke", win)
winStroke.Color = Color3.fromRGB(36, 38, 45)
winStroke.Thickness = 1

local bar = Instance.new("Frame")
bar.Name = "bar"
bar.Size = UDim2.new(1, 0, 0, 28)
bar.BackgroundColor3 = Color3.fromRGB(22, 23, 27)
bar.BorderSizePixel = 0
bar.Parent = win

Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 7)

local barPatch = Instance.new("Frame")
barPatch.Size = UDim2.new(1, 0, 0, 7)
barPatch.Position = UDim2.new(0, 0, 1, -7)
barPatch.BackgroundColor3 = Color3.fromRGB(22, 23, 27)
barPatch.BorderSizePixel = 0
barPatch.Parent = bar

local barLine = Instance.new("Frame")
barLine.Size = UDim2.new(1, 0, 0, 1)
barLine.Position = UDim2.new(0, 0, 1, 0)
barLine.BackgroundColor3 = Color3.fromRGB(36, 38, 45)
barLine.BorderSizePixel = 0
barLine.Parent = bar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "enjoy"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(232, 235, 240)
title.Font = Enum.Font.GothamMedium
title.TextSize = 13
title.Parent = bar

local dragging = false
local dragInput = nil
local dragStart = nil
local frameStart = nil

bar.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = inp.Position
		frameStart = win.Position
		inp.Changed:Connect(function()
			if inp.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

bar.InputChanged:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
		dragInput = inp
	end
end)

UserInputService.InputChanged:Connect(function(inp)
	if dragging and inp == dragInput then
		local d = inp.Position - dragStart
		win.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + d.X, frameStart.Y.Scale, frameStart.Y.Offset + d.Y)
	end
end)

local row = Instance.new("Frame")
row.Size = UDim2.new(1, -18, 1, -36)
row.Position = UDim2.new(0, 9, 0, 32)
row.BackgroundTransparency = 1
row.Parent = win

local list = Instance.new("UIListLayout", row)
list.FillDirection = Enum.FillDirection.Horizontal
list.HorizontalAlignment = Enum.HorizontalAlignment.Center
list.VerticalAlignment = Enum.VerticalAlignment.Center
list.Padding = UDim.new(0, 8)

local function paintBtn(b, on)
	b.BackgroundColor3 = on and Color3.fromRGB(28, 70, 44) or Color3.fromRGB(25, 27, 32)
	b.TextColor3 = on and Color3.fromRGB(135, 240, 175) or Color3.fromRGB(165, 170, 180)
	local s = b:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = on and Color3.fromRGB(52, 130, 82) or Color3.fromRGB(43, 47, 56)
	end
end

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0.5, -4, 0, 34)
espBtn.Text = "ESP: OFF"
espBtn.Font = Enum.Font.GothamMedium
espBtn.TextSize = 12
espBtn.AutoButtonColor = false
espBtn.Parent = row
Instance.new("UICorner", espBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", espBtn).Thickness = 1

local autoBtn = Instance.new("TextButton")
autoBtn.Size = UDim2.new(0.5, -4, 0, 34)
autoBtn.Text = "AUTO: OFF"
autoBtn.Font = Enum.Font.GothamMedium
autoBtn.TextSize = 12
autoBtn.AutoButtonColor = false
autoBtn.Parent = row
Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", autoBtn).Thickness = 1

paintBtn(espBtn, false)
paintBtn(autoBtn, false)

local espOn = false
local autoOn = false

local safeQueue = {}
local flagQueue = {}

local cfg = {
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

local flagFolder = workspace:WaitForChild("Flag")
local tileParts = flagFolder:WaitForChild("Parts")
local infoFolder = RS:WaitForChild("Info")
local gameRunning = infoFolder:WaitForChild("GameRunning")
local minesVal = infoFolder:FindFirstChild("Mines")
local flagsRoot = RS:WaitForChild("Flags")

local function readGridCfg()
	local s = infoFolder:FindFirstChild("Settings")
	local gx = s and (s:GetAttribute("GridSizeX") or s:GetAttribute("GridSize"))
	local gz = s and s:GetAttribute("GridSizeZ") or gx
	local ts = (s and s:GetAttribute("TileSize")) or 4
	if typeof(gx) == "Vector2" then
		gx, gz = gx.X, gx.Y
	elseif typeof(gx) == "Vector3" then
		gx, gz = gx.X, gx.Z
	end
	return gx, gz, ts, s
end

local gridW, gridH, tileStep, settingsObj = readGridCfg()
local totalTiles = gridW and gridH and gridW * gridH or nil
local totalMines = minesVal and minesVal.Value or 0

local vizFolder = Instance.new("Folder")
vizFolder.Name = "enjoyViz"
vizFolder.Parent = workspace

local colors = {
	Safe = Color3.fromRGB(0, 255, 0),
	Mine = Color3.fromRGB(255, 0, 0),
	Best = Color3.fromRGB(170, 0, 255),
	Unknown = Color3.fromRGB(255, 255, 0),
}

local function probColor(p)
	if p < 0.5 then
		return Color3.fromRGB(64, 224, 255):Lerp(Color3.fromRGB(255, 255, 0), p * 2)
	end
	return Color3.fromRGB(255, 255, 0):Lerp(Color3.fromRGB(255, 110, 0), (p - 0.5) * 2)
end

local function rgbKey(c)
	return math.round(c.R * 255) * 65536
		+ math.round(c.G * 255) * 256
		+ math.round(c.B * 255)
end

local pool = {}
local overlays = {}
local drawKeys = {}

local function takeMarker(tile)
	local p = table.remove(pool)
	if not p then
		p = Instance.new("Part")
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
		lb.Size = UDim2.new(1, 0, 1, 0)
		lb.AnchorPoint = Vector2.new(0.5, 0.5)
		lb.Position = UDim2.new(0.5, 0, 0.5, 0)
		lb.Font = Enum.Font.SourceSansBold
		lb.TextColor3 = Color3.new(0, 0, 0)
		lb.TextSize = 70
		lb.TextStrokeTransparency = 0.6
		lb.Parent = sg
	end

	p.Size = tile.Size * 0.8
	p.Position = tile.Position + Vector3.new(0, 1.5, 0)
	p.Parent = vizFolder
	return p
end

local function returnMarker(p)
	p.Parent = nil
	table.insert(pool, p)
end

local function drawTile(tile, col, txt, hide)
	local k = rgbKey(col) * 4 + (hide and 2 or 0) + (txt ~= "" and 1 or 0)
	if drawKeys[tile] == k then return end
	drawKeys[tile] = k

	local p = overlays[tile] or takeMarker(tile)
	overlays[tile] = p
	p.Color = col
	p.Transparency = hide and 1 or 0.3

	local lb = p.SurfaceGui.Label
	lb.Text = txt
	lb.TextTransparency = hide and 1 or 0
end

local function hideTile(tile)
	local p = overlays[tile]
	if not p then return end
	returnMarker(p)
	overlays[tile] = nil
	drawKeys[tile] = nil
end

local function resetViz()
	for t in next, overlays do
		hideTile(t)
	end
	safeQueue = {}
	flagQueue = {}
end

local function cellKey(gx, gz)
	return (gx + 4096) * 8192 + (gz + 4096)
end

local stepVec = nil
local boardMap = {}
local adj = {}
local tileIds = {}
local tileTotal = 0
local boundsStale = true
local bounds = nil
local lastSig = nil

local dirs = {
	{-1, -1}, {0, -1}, {1, -1},
	{-1, 0},           {1, 0},
	{-1, 1},  {0, 1},  {1, 1},
}

local function tileCoords(t)
	local st = tileStep or (stepVec and stepVec.X)
	if not st then return nil, nil end
	return math.round(t.Position.X / st),
		math.round(t.Position.Z / (tileStep or stepVec.Z))
end

local function onEdge(gx, gz)
	return gridW and gridH and (gx <= 1 or gx >= gridW or gz <= 1 or gz >= gridH)
end

local function onCorner(gx, gz)
	return gridW and gridH and (gx <= 1 or gx >= gridW) and (gz <= 1 or gz >= gridH)
end

local function updateBounds()
	boundsStale = false
	if gridW and gridH then
		bounds = { MinX = 1, MinZ = 1, W = gridW, H = gridH }
		return
	end
	local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
	for t in next, adj do
		local gx, gz = tileCoords(t)
		if gx then
			if gx < minX then minX = gx end
			if gx > maxX then maxX = gx end
			if gz < minZ then minZ = gz end
			if gz > maxZ then maxZ = gz end
		end
	end
	bounds = (minX < math.huge)
		and { MinX = minX, MinZ = minZ, W = maxX - minX + 1, H = maxZ - minX + 1 }
		or nil
end

local flagNames = {}

local function refreshFlagNames()
	local names = {}
	local root = flagsRoot or workspace:FindFirstChild("Flag")
	if root then
		for _, sub in ipairs(root:GetChildren()) do
			if sub:IsA("Folder") then
				for _, m in ipairs(sub:GetChildren()) do
					names[m.Name] = true
				end
			end
		end
	end
	flagNames = names
end
refreshFlagNames()

local flagCache = {}

local function checkTileFlag(tile)
	for _, c in ipairs(tile:GetChildren()) do
		if c:IsA("Model") and flagNames[c.Name] then
			flagCache[tile] = true
			return true
		end
	end
	flagCache[tile] = false
	return false
end

local function hasFlag(tile)
	local cached = flagCache[tile]
	if cached == nil then
		return checkTileFlag(tile)
	end
	return cached
end

local function readTileNum(tile)
	local g = tile:FindFirstChild("NumberGui")
	local l = g and g:FindFirstChild("TextLabel")
	return (l and tonumber(l.Text)) or 0
end

local revealedCache = {}

local function checkRevealed(tile)
	if not tile then return false end
	if tile:FindFirstChild("NumberGui") then
		revealedCache[tile] = true
		return true
	end
	for _, d in ipairs(tile:GetDescendants()) do
		if d.Name == "NumberGui" then
			revealedCache[tile] = true
			return true
		end
	end
	revealedCache[tile] = false
	return false
end

local function isRevealed(tile)
	if not tile then return false end
	local cached = revealedCache[tile]
	if cached == nil then
		return checkRevealed(tile)
	end
	return cached
end

local function touchTile(tile)
	if not tile or not tile:IsDescendantOf(workspace) then return end
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - tile.Position).Magnitude > 50 then return end

	local limb = char:FindFirstChild("RightFoot")
		or char:FindFirstChild("Right Leg")
		or char:FindFirstChild("LeftFoot")
		or char:FindFirstChild("Left Leg")
		or hrp

	if typeof(firetouchinterest) == "function" then
		firetouchinterest(limb, tile, 0)
		firetouchinterest(limb, tile, 1)
	end
end

local function flagTile(tile)
	if not tile or not tile:IsDescendantOf(workspace) then return end
	if hasFlag(tile) then return end
	local char = plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or (hrp.Position - tile.Position).Magnitude > 50 then return end

	local cd = tile:FindFirstChildOfClass("ClickDetector") or tile:FindFirstChildWhichIsA("ClickDetector", true)
	if cd and typeof(fireclickdetector) == "function" then
		fireclickdetector(cd, 1)
		fireclickdetector(cd, 0)
	end
end

task.spawn(function()
	while true do
		task.wait(0.05)
		if autoOn and espOn and gameRunning.Value then
			for t in pairs(safeQueue) do
				if t and t.Parent then
					touchTile(t)
				end
			end
			for t in pairs(flagQueue) do
				if t and t.Parent then
					flagTile(t)
				end
			end
		end
	end
end)

local conns = {
	color = {},
	descAdd = {},
	descRem = {},
	text = {},
	flag = {},
	top = {},
}

local runningSolve = false
local queued = false
local dirtyAfterRun = false

local solveBoard

local function scheduleSolve()
	if not espOn or not gameRunning.Value then
		lastSig = nil
		dirtyAfterRun = false
		resetViz()
		return
	end

	if runningSolve then
		dirtyAfterRun = true
		return
	end

	if queued then return end
	queued = true

	task.defer(function()
		queued = false
		if not espOn or not gameRunning.Value then
			dirtyAfterRun = false
			lastSig = nil
			resetViz()
			return
		end

		if runningSolve then
			dirtyAfterRun = true
			return
		end

		runningSolve = true
		repeat
			dirtyAfterRun = false
			local ok, err = pcall(solveBoard)
			if not ok then
				warn("[enjoy] " .. tostring(err))
			end
		until not dirtyAfterRun or not espOn or not gameRunning.Value

		runningSolve = false

		if not espOn or not gameRunning.Value then
			dirtyAfterRun = false
			lastSig = nil
			resetViz()
		elseif dirtyAfterRun then
			scheduleSolve()
		end
	end)
end

function solveBoard()
	if not espOn or not gameRunning.Value then
		resetViz()
		return
	end

	local hasMines = minesVal ~= nil
	local mineCount = hasMines and minesVal.Value or 0
	totalMines = mineCount

	local hiddenTiles = {}
	local openTiles = {}
	local flaggedMap = {}
	local sig = (tileTotal * 2246822519 + mineCount * 3266489917) % 4294967291

	for t in next, adj do
		local k = rgbKey(t.Color)
		if isRevealed(t) then
			openTiles[t] = true
			sig = (sig + (k + readTileNum(t) * 97 + 11) * 31 + 7) % 4294967291
		else
			hiddenTiles[#hiddenTiles + 1] = t
			local fl = hasFlag(t)
			flaggedMap[t] = fl
			sig = (sig + (k + (fl and 6151 or 0)) * 31 + 7) % 4294967291
		end
	end

	if sig == lastSig then return end
	if boundsStale then updateBounds() end

	local state = {}
	for i = 1, #hiddenTiles do
		state[hiddenTiles[i]] = 0
	end
	if cfg.TrustFlags then
		for i = 1, #hiddenTiles do
			local t = hiddenTiles[i]
			if flaggedMap[t] then
				state[t] = 2
			end
		end
	end

	local cons = {}
	local consByTile = {}
	local badState = false

	local function buildRules()
		cons, consByTile, badState = {}, {}, false
		for b in next, openTiles do
			local n = readTileNum(b)
			if n > 0 then
				local rule = { Set = {}, List = {}, Rem = n }
				for _, nb in ipairs(adj[b]) do
					local s = state[nb]
					if s == 0 then
						rule.Set[nb] = true
						rule.List[#rule.List + 1] = nb
						local list = consByTile[nb]
						if not list then
							list = {}
							consByTile[nb] = list
						end
						list[#list + 1] = rule
					elseif s == 2 then
						rule.Rem -= 1
					end
				end
				if #rule.List > 0 then
					cons[#cons + 1] = rule
				elseif rule.Rem ~= 0 then
					badState = true
				end
			end
		end
	end

	local function basicDeduce()
		local changed = false
		for i = 1, #cons do
			local r = cons[i]
			local target = (r.Rem == 0) and 1 or (r.Rem >= #r.List and 2 or 0)
			if target ~= 0 then
				for j = 1, #r.List do
					local t = r.List[j]
					if state[t] == 0 then
						state[t] = target
						changed = true
					end
				end
			end
		end
		return changed
	end

	local function subsetPass()
		local solvedAny = false
		for _ = 1, 32 do
			local count = #cons
			local seen = {}
			local addedRules = {}
			local anyNew = false

			for i = 1, count do
				local ids = {}
				for j = 1, #cons[i].List do
					ids[#ids + 1] = tileIds[cons[i].List[j]]
				end
				table.sort(ids)
				local h = 0
				for j = 1, #ids do
					h = (h * 131 + ids[j]) % 4294967291
				end
				seen[h] = true
			end

			for i = 1, count do
				local a = cons[i]
				local candidates = {}
				for j = 1, #a.List do
					local list = consByTile[a.List[j]]
					if list then
						for k = 1, #list do
							local b = list[k]
							if b ~= a and #b.List > #a.List then
								candidates[b] = true
							end
						end
					end
				end

				for b in next, candidates do
					local isSub = true
					for j = 1, #a.List do
						if not b.Set[a.List[j]] then
							isSub = false
							break
						end
					end
					if isSub then
						local rem = b.Rem - a.Rem
						local diff = {}
						for j = 1, #b.List do
							local t = b.List[j]
							if not a.Set[t] then
								diff[#diff + 1] = t
							end
						end
						if #diff > 0 then
							if rem == 0 or rem == #diff then
								local s = (rem == 0) and 1 or 2
								for j = 1, #diff do
									local t = diff[j]
									if state[t] == 0 then
										state[t] = s
										solvedAny = true
									end
								end
							else
								local ids = {}
								for j = 1, #diff do
									ids[#ids + 1] = tileIds[diff[j]]
								end
								table.sort(ids)
								local h = 0
								for j = 1, #ids do
									h = (h * 131 + ids[j]) % 4294967291
								end
								if not seen[h] then
									seen[h] = true
									local nr = { Set = {}, List = diff, Rem = rem }
									for j = 1, #diff do
										local t = diff[j]
										nr.Set[t] = true
										local list = consByTile[t]
										if not list then
											list = {}
											consByTile[t] = list
										end
										list[#list + 1] = nr
									end
									addedRules[#addedRules + 1] = nr
									anyNew = true
								end
							end
						end
					end
				end
			end

			for i = 1, #addedRules do
				cons[#cons + 1] = addedRules[i]
			end
			if solvedAny or not anyNew then break end
		end
		return solvedAny
	end

	local function gaussMod2()
		if #cons == 0 then return false end
		local vars, varIndex = {}, {}
		for i = 1, #cons do
			for j = 1, #cons[i].List do
				local t = cons[i].List[j]
				if not varIndex[t] then
					vars[#vars + 1] = t
					varIndex[t] = #vars
				end
			end
		end

		local nv = #vars
		local nc = #cons
		if nv == 0 then return false end

		local mat = {}
		for r = 1, nc do
			local row = table.create(nv + 1, 0)
			for j = 1, #cons[r].List do
				row[varIndex[cons[r].List[j]]] = 1
			end
			row[nv + 1] = cons[r].Rem
			mat[r] = row
		end

		local pr = 1
		for col = 1, nv do
			local pivotRow = nil
			for r = pr, nc do
				if mat[r][col] == 1 then
					pivotRow = r
					break
				end
			end
			if pivotRow then
				mat[pr], mat[pivotRow] = mat[pivotRow], mat[pr]
				for r = 1, nc do
					if r ~= pr and mat[r][col] == 1 then
						for c = col, nv + 1 do
							mat[r][c] = mat[r][c] - mat[pr][c]
							if mat[r][c] < 0 then
								mat[r][c] += 2
							end
						end
					end
				end
				pr += 1
			end
		end

		local changed = false
		for r = 1, nc do
			local row = mat[r]
			local rhs = row[nv + 1]
			local nz, lastCol = 0, 0
			for col = 1, nv do
				if row[col] ~= 0 then
					nz += 1
					lastCol = col
				end
			end
			if nz == 1 then
				local t = vars[lastCol]
				if rhs == 0 and state[t] == 0 then
					state[t] = 1
					changed = true
				elseif rhs == 1 and state[t] == 0 then
					state[t] = 2
					changed = true
				end
			end
		end
		return changed
	end

	local function runDeductions()
		for _ = 1, 64 do
			buildRules()
			if badState then return false end
			for i = 1, #cons do
				local r = cons[i]
				if r.Rem < 0 or r.Rem > #r.List then
					return false
				end
			end
			local prog = basicDeduce()
			if subsetPass() then prog = true end
			if gaussMod2() then prog = true end
			if not prog then break end
		end
		return true
	end

	local function remainingMines()
		if not hasMines then return math.huge end
		local found = 0
		for i = 1, #hiddenTiles do
			local t = hiddenTiles[i]
			if state[t] == 2 then
				if not (cfg.MinesValueIsRemaining and cfg.TrustFlags and flaggedMap[t]) then
					found += 1
				end
			end
		end
		return math.max(0, math.floor(
			cfg.MinesValueIsRemaining and (mineCount - found) or (mineCount - found + 0.5)
		))
	end

	local function createSolverCtx(tiles)
		local n = #tiles
		local idxMap = {}
		for i = 1, n do idxMap[tiles[i]] = i end

		local cSet, cArr = {}, {}
		for i = 1, n do
			local list = consByTile[tiles[i]]
			if list then
				for j = 1, #list do
					local r = list[j]
					if not cSet[r] then
						cSet[r] = true
						cArr[#cArr + 1] = r
					end
				end
			end
		end

		local nc = #cArr
		local varRules = table.create(n)
		local ruleVars = table.create(nc)
		local ruleRem = table.create(nc)
		for i = 1, n do varRules[i] = {} end

		for ci = 1, nc do
			local r = cArr[ci]
			ruleRem[ci] = r.Rem
			local vs = {}
			for j = 1, #r.List do
				local vi = idxMap[r.List[j]]
				if vi then
					vs[#vs + 1] = vi
					local vr = varRules[vi]
					vr[#vr + 1] = ci
				end
			end
			ruleVars[ci] = vs
		end

		local placed = table.create(nc, 0)
		local openLeft = table.create(nc, 0)
		for ci = 1, nc do openLeft[ci] = #ruleVars[ci] end

		local asgn = table.create(n, -1)
		local stack = {}
		local mines = {}
		local assignedCount = 0
		local q = {}

		local function setVar(v, val)
			asgn[v] = val
			stack[#stack + 1] = v
			assignedCount += 1
			if val == 1 then
				mines[#mines + 1] = v
			end
			for i = 1, #varRules[v] do
				local ci = varRules[v][i]
				openLeft[ci] -= 1
				if val == 1 then placed[ci] += 1 end
				q[#q + 1] = ci
			end
		end

		local function propagate()
			while #q > 0 do
				local ci = q[#q]
				q[#q] = nil
				local need = ruleRem[ci] - placed[ci]
				local remSlots = openLeft[ci]
				if need < 0 or need > remSlots then
					table.clear(q)
					return false
				end
				if remSlots > 0 then
					local forced = (need == 0) and 0 or (need == remSlots and 1 or -1)
					if forced >= 0 then
						for i = 1, #ruleVars[ci] do
							local vi = ruleVars[ci][i]
							if asgn[vi] == -1 then
								setVar(vi, forced)
							end
						end
					end
				end
			end
			return true
		end

		local function rollback(mark)
			while #stack > mark do
				local v = stack[#stack]
				stack[#stack] = nil
				local val = asgn[v]
				asgn[v] = -1
				assignedCount -= 1
				if val == 1 then
					mines[#mines] = nil
				end
				for i = 1, #varRules[v] do
					local ci = varRules[v][i]
					openLeft[ci] += 1
					if val == 1 then placed[ci] -= 1 end
				end
			end
		end

		return {
			N = n,
			NC = nc,
			VarRules = varRules,
			RuleVars = ruleVars,
			RuleRem = ruleRem,
			Placed = placed,
			OpenLeft = openLeft,
			Asgn = asgn,
			Stack = stack,
			Mines = mines,
			Count = function() return assignedCount end,
			SetVar = setVar,
			Propagate = propagate,
			Rollback = rollback,
		}
	end

	local nodeCounter = { count = 0 }
	local deadline = os.clock() + cfg.MaxSolveTime
	local capMines = math.huge

	local function exactEnum(tiles)
		local ctx = createSolverCtx(tiles)
		local n, nc = ctx.N, ctx.NC
		local countsByMine = {}
		local varMineHist = table.create(n)
		local totalWorlds = 0
		local timedOut = false
		local localSteps = 0

		local function chooseVar()
			local bestV, bestSlack, bestDeg = -1, math.huge, -1
			for ci = 1, nc do
				if ctx.OpenLeft[ci] > 0 then
					local slack = ctx.OpenLeft[ci] - (ctx.RuleRem[ci] - ctx.Placed[ci])
					if slack < bestSlack then
						bestSlack = slack
						bestV = -1
						bestDeg = -1
						for i = 1, #ctx.RuleVars[ci] do
							local v = ctx.RuleVars[ci][i]
							if ctx.Asgn[v] == -1 then
								local deg = #ctx.VarRules[v]
								if deg > bestDeg then
									bestDeg = deg
									bestV = v
								end
							end
						end
					end
				end
			end
			return bestV
		end

		local function dfs()
			if timedOut then return end
			localSteps += 1
			nodeCounter.count += 1
			if localSteps % 512 == 0 and (nodeCounter.count >= cfg.MaxNodes or os.clock() > deadline) then
				timedOut = true
				return
			end

			if ctx.Count() == n then
				totalWorlds += 1
				local m = #ctx.Mines
				countsByMine[m] = (countsByMine[m] or 0) + 1
				for i = 1, m do
					local v = ctx.Mines[i]
					local h = varMineHist[v]
					if not h then
						h = {}
						varMineHist[v] = h
					end
					h[m] = (h[m] or 0) + 1
				end
				if totalWorlds >= cfg.MaxSolutions then
					timedOut = true
				end
				return
			end

			local v = chooseVar()
			if v < 0 then return end

			local mark = #ctx.Stack
			ctx.SetVar(v, 0)
			if ctx.Propagate() then dfs() end
			ctx.Rollback(mark)

			if timedOut then return end

			if #ctx.Mines + 1 <= capMines then
				ctx.SetVar(v, 1)
				if ctx.Propagate() then dfs() end
				ctx.Rollback(mark)
			end
		end

		dfs()
		return countsByMine, varMineHist, totalWorlds, timedOut
	end

	local function mcSample(tiles)
		local ctx = createSolverCtx(tiles)
		local n = ctx.N
		local order = table.create(n)
		for i = 1, n do order[i] = i end

		local baseP
		if hasMines and totalTiles then
			local unrev = math.max(1, totalTiles - tileTotal + #hiddenTiles)
			baseP = math.clamp(mineCount / unrev, 0.02, 0.98)
		elseif hasMines then
			baseP = math.clamp(mineCount / math.max(1, #hiddenTiles), 0.02, 0.98)
		else
			baseP = 0.21
		end

		local mineDist = {}
		local varHist = table.create(n)
		local validSamples = 0

		for s = 1, cfg.MonteCarloSamples do
			if s % 32 == 0 and os.clock() > deadline then break end

			for i = n, 2, -1 do
				local j = math.random(i)
				order[i], order[j] = order[j], order[i]
			end

			local ok = true
			for pos = 1, n do
				local v = order[pos]
				if ctx.Asgn[v] == -1 then
					local allowMine, allowSafe = true, true
					local numP, denP = 0, 0
					for i = 1, #ctx.VarRules[v] do
						local ci = ctx.VarRules[v][i]
						local need = ctx.RuleRem[ci] - ctx.Placed[ci]
						if need <= 0 then allowMine = false end
						if need > ctx.OpenLeft[ci] - 1 then allowSafe = false end
						numP += need
						denP += ctx.OpenLeft[ci]
					end

					if allowMine and allowSafe then
						local pMine = (denP > 0) and (numP / denP) or baseP
						local pick = (math.random() < pMine) and 1 or 0
						ctx.SetVar(v, pick)
						if not ctx.Propagate() then ok = false; break end
					elseif allowMine then
						ctx.SetVar(v, 1)
						if not ctx.Propagate() then ok = false; break end
					elseif allowSafe then
						ctx.SetVar(v, 0)
						if not ctx.Propagate() then ok = false; break end
					else
						ok = false
						break
					end
				end
			end

			if ok and ctx.Count() == n then
				validSamples += 1
				local m = #ctx.Mines
				mineDist[m] = (mineDist[m] or 0) + 1
				for i = 1, m do
					local v = ctx.Mines[i]
					local h = varHist[v]
					if not h then
						h = {}
						varHist[v] = h
					end
					h[m] = (h[m] or 0) + 1
				end
			end
			ctx.Rollback(0)
		end

		return mineDist, varHist, validSamples
	end

	local validBoard = runDeductions()
	if not validBoard and cfg.TrustFlags then
		for i = 1, #hiddenTiles do
			state[hiddenTiles[i]] = 0
		end
		runDeductions()
	end

	do
		local rem = remainingMines()
		if rem ~= math.huge then
			local unknowns = {}
			for i = 1, #hiddenTiles do
				if state[hiddenTiles[i]] == 0 then
					unknowns[#unknowns + 1] = hiddenTiles[i]
				end
			end
			if #unknowns > 0 then
				if rem == 0 then
					for i = 1, #unknowns do state[unknowns[i]] = 1 end
					runDeductions()
				elseif rem == #unknowns then
					for i = 1, #unknowns do state[unknowns[i]] = 2 end
					runDeductions()
				end
			end
		end
	end

	if not espOn or not gameRunning.Value then
		resetViz()
		return
	end

	local mineProb = {}
	local unattachedP = 0.5
	local borderTiles = {}
	local looseTiles = {}
	local stuckGroups = {}

	for _ = 1, cfg.MaxCascade do
		if os.clock() > deadline then break end

		local budget = remainingMines()
		local unkCount = 0
		for i = 1, #hiddenTiles do
			if state[hiddenTiles[i]] == 0 then
				unkCount += 1
			end
		end
		if budget ~= math.huge then
			budget = math.min(budget, unkCount)
			capMines = budget
		end

		mineProb, borderTiles, looseTiles = {}, {}, {}
		for i = 1, #hiddenTiles do
			local t = hiddenTiles[i]
			if state[t] == 0 then
				if consByTile[t] then
					borderTiles[#borderTiles + 1] = t
				else
					looseTiles[#looseTiles + 1] = t
				end
			end
		end

		local groups, seenTile = {}, {}
		for i = 1, #borderTiles do
			local seed = borderTiles[i]
			if not seenTile[seed] then
				local comp = {}
				local q, head = {seed}, 1
				seenTile[seed] = true
				while head <= #q do
					local cur = q[head]
					head += 1
					comp[#comp + 1] = cur
					local rules = consByTile[cur]
					if rules then
						for j = 1, #rules do
							for _, nb in ipairs(rules[j].List) do
								if not seenTile[nb] then
									seenTile[nb] = true
									q[#q + 1] = nb
								end
							end
						end
					end
				end

				table.sort(comp, function(a, b)
					local ax, az = tileCoords(a)
					local bx, bz = tileCoords(b)
					if ax and bx then
						if ax ~= bx then return ax < bx end
						if az ~= bz then return az < bz end
					end
					return (tileIds[a] or 0) < (tileIds[b] or 0)
				end)
				groups[#groups + 1] = comp
			end
		end

		local groupResults = {}
		stuckGroups = {}
		for i = 1, #groups do
			local gTiles = groups[i]
			local solved = false
			if #gTiles <= cfg.MaxBruteForce then
				local dist, hist, tot, ab = exactEnum(gTiles)
				if not ab and tot > 0 then
					groupResults[#groupResults + 1] = { Tiles = gTiles, Dist = dist, Hist = hist, Tot = tot }
					solved = true
				end
			end
			if not solved then
				local dist, hist, valid = mcSample(gTiles)
				if valid > 0 then
					groupResults[#groupResults + 1] = { Tiles = gTiles, Dist = dist, Hist = hist, Tot = valid }
				else
					stuckGroups[#stuckGroups + 1] = gTiles
				end
			end
		end

		if not espOn or not gameRunning.Value then
			resetViz()
			return
		end

		if hasMines and budget ~= math.huge and #groupResults > 0 then
			local bMin, bMax = 0, 0
			for i = 1, #groupResults do
				local lo, hi = math.huge, 0
				for k in next, groupResults[i].Dist do
					if k < lo then lo = k end
					if k > hi then hi = k end
				end
				if lo < math.huge then
					bMin += lo
					bMax += hi
				end
			end

			local looseMin = budget - bMax
			local looseMax = budget - bMin
			if #looseTiles > 0 then
				if looseMax <= 0 then
					for _, t in ipairs(looseTiles) do
						if state[t] == 0 then state[t] = 1 end
					end
					runDeductions()
				elseif looseMin >= #looseTiles then
					for _, t in ipairs(looseTiles) do
						if state[t] == 0 then state[t] = 2 end
					end
					runDeductions()
				end
			end

			for i = 1, #groupResults do
				local gr = groupResults[i]
				local lo, hi = math.huge, 0
				for k in next, gr.Dist do
					if k < lo then lo = k end
					if k > hi then hi = k end
				end
				if lo == hi and lo < math.huge then
					for v, h in next, gr.Hist do
						local cnt = h[lo] or 0
						local t = gr.Tiles[v]
						if state[t] == 0 then
							if cnt == gr.Tot then
								state[t] = 2
							elseif cnt == 0 then
								state[t] = 1
							end
						end
					end
				end
			end
		end

		local remUnknown = {}
		for i = 1, #hiddenTiles do
			if state[hiddenTiles[i]] == 0 then
				remUnknown[#remUnknown + 1] = hiddenTiles[i]
			end
		end
		if #remUnknown > 0 and #remUnknown <= cfg.MaxBruteForce and #remUnknown <= 60 then
			local distG, histG, totG, abG = exactEnum(remUnknown)
			if not abG and totG > 0 then
				groupResults = {{ Tiles = remUnknown, Dist = distG, Hist = histG, Tot = totG }}
				looseTiles = {}
			end
		end

		local NEG = -math.huge
		local gp = #groupResults
		local usedWeights = false
		unattachedP = 0.5

		local function logSum(a, b)
			if a == NEG then return b end
			if b == NEG then return a end
			if a < b then a, b = b, a end
			return a + math.log(1 + math.exp(b - a))
		end

		local function logChoose(n, k)
			if k < 0 or k > n then return NEG end
			k = math.min(k, n - k)
			local acc = 0
			for i = 1, k do
				acc += math.log(n - k + i) - math.log(i)
			end
			return acc
		end

		if hasMines and gp > 0 then
			local prefix = { [0] = { [0] = 0 } }
			for i = 1, gp do
				local row = {}
				for m, w in next, prefix[i - 1] do
					for k, c in next, groupResults[i].Dist do
						local nm = m + k
						if nm <= budget then
							row[nm] = logSum(row[nm] or NEG, w + math.log(c))
						end
					end
				end
				local bestW = NEG
				for _, w in next, row do
					if w > bestW then bestW = w end
				end
				if bestW > NEG then
					local cut = bestW - 40
					for m, w in next, row do
						if w < cut then row[m] = nil end
					end
				end
				prefix[i] = row
			end

			local suffix = { [gp + 1] = { [0] = 0 } }
			for i = gp, 1, -1 do
				local row = {}
				for m, w in next, suffix[i + 1] do
					for k, c in next, groupResults[i].Dist do
						local nm = m + k
						if nm <= budget then
							row[nm] = logSum(row[nm] or NEG, w + math.log(c))
						end
					end
				end
				local bestW = NEG
				for _, w in next, row do
					if w > bestW then bestW = w end
				end
				if bestW > NEG then
					local cut = bestW - 40
					for m, w in next, row do
						if w < cut then row[m] = nil end
					end
				end
				suffix[i] = row
			end

			local looseCount = #looseTiles
			local chooseCache = {}
			local function chooseMemo(k)
				local v = chooseCache[k]
				if v == nil then
					v = logChoose(looseCount, k)
					chooseCache[k] = v
				end
				return v
			end

			local totalWeight = NEG
			for m, w in next, prefix[gp] do
				totalWeight = logSum(totalWeight, w + chooseMemo(budget - m))
			end

			if totalWeight > NEG then
				local ops = 0
				for i = 1, gp do
					local a, b = 0, 0
					for _ in next, prefix[i - 1] do a += 1 end
					for _ in next, suffix[i + 1] do b += 1 end
					ops += a * b
				end

				if ops <= cfg.MaxDPOps then
					usedWeights = true
					for i = 1, gp do
						local gr = groupResults[i]
						local otherWays = {}
						for m1, w1 in next, prefix[i - 1] do
							for m2, w2 in next, suffix[i + 1] do
								local sumM = m1 + m2
								otherWays[sumM] = logSum(otherWays[sumM] or NEG, w1 + w2)
							end
						end

						local kWeight = {}
						for k in next, gr.Dist do
							local acc = NEG
							for x, w in next, otherWays do
								acc = logSum(acc, w + chooseMemo(budget - k - x))
							end
							kWeight[k] = acc
						end

						for v, h in next, gr.Hist do
							local num = NEG
							for k, c in next, h do
								num = logSum(num, math.log(c) + (kWeight[k] or NEG))
							end
							mineProb[gr.Tiles[v]] = math.clamp(math.exp(num - totalWeight), 0, 1)
						end

						for _, t in ipairs(gr.Tiles) do
							if mineProb[t] == nil then
								mineProb[t] = 0
							end
						end
					end

					if looseCount > 0 then
						local num = NEG
						for m, w in next, prefix[gp] do
							local remLoose = budget - m
							if remLoose > 0 then
								num = logSum(num, w + chooseMemo(remLoose) + math.log(remLoose))
							end
						end
						unattachedP = math.clamp(math.exp(num - totalWeight) / looseCount, 0, 1)
					else
						unattachedP = 1
					end
				end
			end
		end

		if not usedWeights then
			for i = 1, gp do
				local gr = groupResults[i]
				for v, h in next, gr.Hist do
					local sumC = 0
					for _, c in next, h do sumC += c end
					mineProb[gr.Tiles[v]] = sumC / gr.Tot
				end
				for _, t in ipairs(gr.Tiles) do
					if mineProb[t] == nil then
						mineProb[t] = 0
					end
				end
			end

			if #looseTiles > 0 then
				if hasMines then
					if totalTiles then
						local unrev = totalTiles - tileTotal
						local estMines = math.max(0, mineCount - (#hiddenTiles - unkCount))
						unattachedP = math.clamp(estMines / math.max(1, unrev), 0, 1)
					else
						unattachedP = math.clamp(budget / math.max(1, unkCount), 0, 1)
					end
				else
					unattachedP = 0.25
				end
			end
		end

		local lockFound = false
		for t, p in next, mineProb do
			if p <= 1e-7 then
				state[t] = 1
				lockFound = true
			elseif p >= 1 - 1e-7 then
				state[t] = 2
				lockFound = true
			end
		end
		if not lockFound or _ == cfg.MaxCascade then break end
		runDeductions()
	end

	buildRules()
	borderTiles, looseTiles = {}, {}
	for i = 1, #hiddenTiles do
		local t = hiddenTiles[i]
		if state[t] == 0 then
			if consByTile[t] then
				borderTiles[#borderTiles + 1] = t
			else
				looseTiles[#looseTiles + 1] = t
			end
		end
	end

	local function tileUtility(t)
		local gx, gz = tileCoords(t)
		local score = 0
		for _, nb in ipairs(adj[t]) do
			if state[nb] == 0 then
				score += 1
				if consByTile[nb] then score += 2 end
			end
		end
		if gx and onEdge(gx, gz) then
			score -= 1
			if onCorner(gx, gz) then score -= 1 end
		end
		return score
	end

	local bestPick, bestP, bestUtil = nil, math.huge, -1
	local tieBand = 0.002

	local function consider(t, p)
		if not t then return end
		local u = tileUtility(t)
		if p < bestP - tieBand or (math.abs(p - bestP) <= tieBand and u > bestUtil) then
			bestP = p
			bestPick = t
			bestUtil = u
		end
	end

	for t, p in next, mineProb do
		if state[t] == 0 then
			consider(t, p)
		end
	end

	local function groupCenter(tiles)
		local sx, sy, sz = 0, 0, 0
		for _, t in ipairs(tiles) do
			sx += t.Position.X
			sy += t.Position.Y
			sz += t.Position.Z
		end
		local n = #tiles
		return Vector3.new(sx / n, sy / n, sz / n)
	end

	local function closestToPoint(tiles, pt)
		local best, bestD = tiles[1], math.huge
		for _, t in ipairs(tiles) do
			local d = (t.Position - pt).Magnitude
			if d < bestD then
				bestD = d
				best = t
			end
		end
		return best
	end

	for i = 1, #stuckGroups do
		local gTiles = stuckGroups[i]
		local fallbackP = hasMines and math.clamp(mineCount / math.max(1, #hiddenTiles), 0, 1) or 0.5
		consider(closestToPoint(gTiles, groupCenter(gTiles)), fallbackP)
	end

	if #looseTiles > 0 then
		local bestLoose, bestLP, bestLU = nil, math.huge, -1
		for _, t in ipairs(looseTiles) do
			local u = tileUtility(t)
			if unattachedP < bestLP - 1e-9 or (math.abs(unattachedP - bestLP) <= 1e-9 and u > bestLU) then
				bestLP = unattachedP
				bestLoose = t
				bestLU = u
			end
		end
		if bestLoose then
			consider(bestLoose, bestLP)
		end
	end

	if not espOn or not gameRunning.Value then
		resetViz()
		return
	end

	local nextSafe = {}
	local nextFlag = {}
	local drawn = {}

	for i = 1, #hiddenTiles do
		local t = hiddenTiles[i]
		local s = state[t]
		local touchesOpen = false
		for _, nb in ipairs(adj[t]) do
			if openTiles[nb] then
				touchesOpen = true
				break
			end
		end

		if s == 2 and touchesOpen then
			drawTile(t, colors.Mine, "X", hasFlag(t))
			drawn[t] = true
			nextFlag[t] = true
		elseif s == 1 and touchesOpen then
			drawTile(t, colors.Safe, "", false)
			drawn[t] = true
			nextSafe[t] = true
		elseif s == 0 and touchesOpen then
			local p = mineProb[t]
			local col = (t == bestPick) and colors.Best or (p and probColor(p) or colors.Unknown)
			drawTile(t, col, "?", false)
			drawn[t] = true
		elseif s == 0 and t == bestPick then
			drawTile(t, colors.Best, "?", false)
			drawn[t] = true
		end
	end

	safeQueue = nextSafe
	flagQueue = nextFlag

	for t in next, overlays do
		if not drawn[t] then
			hideTile(t)
			safeQueue[t] = nil
			flagQueue[t] = nil
		end
	end

	lastSig = sig
end

local function watchText(inst)
	if inst:IsA("TextLabel") and not conns.text[inst] then
		conns.text[inst] = inst:GetPropertyChangedSignal("Text"):Connect(scheduleSolve)
	end
end

local function handleFlagChange(tile, child)
	if child:IsA("Model") then
		if not flagNames[child.Name] then
			refreshFlagNames()
			for registered in next, adj do
				checkTileFlag(registered)
			end
		end
		checkTileFlag(tile)
		if flagNames[child.Name] then
			scheduleSolve()
		end
	end
end

local function addTile(tile, skipRun)
	if not tile:IsA("BasePart") or adj[tile] then return end
	adj[tile] = {}
	tileTotal += 1
	tileIds[tile] = tileTotal
	checkTileFlag(tile)
	checkRevealed(tile)

	local gx, gz
	if tileStep then
		gx = math.round(tile.Position.X / tileStep)
		gz = math.round(tile.Position.Z / tileStep)
	else
		if not stepVec then
			stepVec = { X = tile.Size.X, Z = tile.Size.Z }
		end
		gx = math.round(tile.Position.X / stepVec.X)
		gz = math.round(tile.Position.Z / stepVec.Z)
	end

	for _, d in ipairs(dirs) do
		local nb = boardMap[cellKey(gx + d[1], gz + d[2])]
		if nb then
			adj[nb][#adj[nb] + 1] = tile
			adj[tile][#adj[tile] + 1] = nb
		end
	end
	boardMap[cellKey(gx, gz)] = tile
	boundsStale = true

	conns.color[tile] = tile:GetPropertyChangedSignal("Color"):Connect(scheduleSolve)
	for _, d in ipairs(tile:GetDescendants()) do
		watchText(d)
	end

	conns.descAdd[tile] = tile.DescendantAdded:Connect(function(d)
		watchText(d)
		if d.Name == "NumberGui" or d:FindFirstChild("NumberGui") then
			revealedCache[tile] = true
			scheduleSolve()
		end
	end)

	conns.descRem[tile] = tile.DescendantRemoving:Connect(function(d)
		if d.Name == "NumberGui" or d:FindFirstChild("NumberGui") then
			task.defer(function()
				if tile and tile.Parent then
					checkRevealed(tile)
					scheduleSolve()
				else
					revealedCache[tile] = nil
				end
			end)
		end
	end)

	conns.flag[tile] = {
		tile.ChildAdded:Connect(function(ch) handleFlagChange(tile, ch) end),
		tile.ChildRemoved:Connect(function(ch) handleFlagChange(tile, ch) end),
	}

	if not skipRun then
		scheduleSolve()
	end
end

local function fastRemove(list, item)
	for i = #list, 1, -1 do
		if list[i] == item then
			list[i] = list[#list]
			list[#list] = nil
			return
		end
	end
end

local function removeTile(tile)
	hideTile(tile)
	safeQueue[tile] = nil
	flagQueue[tile] = nil

	if conns.color[tile] then conns.color[tile]:Disconnect(); conns.color[tile] = nil end
	if conns.descAdd[tile] then conns.descAdd[tile]:Disconnect(); conns.descAdd[tile] = nil end
	if conns.descRem[tile] then conns.descRem[tile]:Disconnect(); conns.descRem[tile] = nil end
	flagCache[tile] = nil
	revealedCache[tile] = nil

	if conns.flag[tile] then
		for _, c in ipairs(conns.flag[tile]) do c:Disconnect() end
		conns.flag[tile] = nil
	end

	for _, d in ipairs(tile:GetDescendants()) do
		if conns.text[d] then
			conns.text[d]:Disconnect()
			conns.text[d] = nil
		end
	end

	local st = tileStep or (stepVec and stepVec.X)
	if st then
		local gx = math.round(tile.Position.X / st)
		local gz = math.round(tile.Position.Z / (tileStep or stepVec.Z))
		local k = cellKey(gx, gz)
		if boardMap[k] == tile then
			boardMap[k] = nil
		end
	end

	if adj[tile] then
		for _, nb in ipairs(adj[tile]) do
			if adj[nb] then fastRemove(adj[nb], tile) end
		end
		adj[tile] = nil
	end

	tileIds[tile] = nil
	tileTotal -= 1
	boundsStale = true
end

local function clearConnections()
	for _, c in next, conns.color do c:Disconnect() end
	for _, c in next, conns.descAdd do c:Disconnect() end
	for _, c in next, conns.descRem do c:Disconnect() end
	for _, c in next, conns.text do c:Disconnect() end
	for _, group in next, conns.flag do
		for _, c in ipairs(group) do c:Disconnect() end
	end
	conns.color = {}
	conns.descAdd = {}
	conns.descRem = {}
	conns.text = {}
	conns.flag = {}
end

local function initBoard()
	if not espOn then return end
	clearConnections()
	adj, tileIds, boardMap = {}, {}, {}
	flagCache, revealedCache = {}, {}
	tileTotal, lastSig, bounds, boundsStale = 0, nil, nil, true

	gridW, gridH, tileStep, settingsObj = readGridCfg()
	totalTiles = gridW and gridH and gridW * gridH or nil
	if minesVal then totalMines = minesVal.Value end

	resetViz()
	for _, p in ipairs(tileParts:GetChildren()) do
		addTile(p, true)
	end
	scheduleSolve()
end

local function teardown()
	resetViz()
	clearConnections()
	for _, c in ipairs(conns.top) do c:Disconnect() end
	conns.top = {}
	for _, p in ipairs(pool) do p:Destroy() end
	pool = {}
	adj, tileIds, boardMap = {}, {}, {}
	flagCache, revealedCache = {}, {}
	bounds, lastSig = nil, nil
	if vizFolder and vizFolder.Parent then
		vizFolder:Destroy()
	end
end

espBtn.MouseButton1Click:Connect(function()
	espOn = not espOn
	if espOn then
		espBtn.Text = "ESP: ON"
		paintBtn(espBtn, true)
		if not vizFolder or not vizFolder.Parent then
			vizFolder = Instance.new("Folder")
			vizFolder.Name = "enjoyViz"
			vizFolder.Parent = workspace
		end
		initBoard()
	else
		espBtn.Text = "ESP: OFF"
		paintBtn(espBtn, false)
		autoOn = false
		autoBtn.Text = "AUTO: OFF"
		paintBtn(autoBtn, false)
		resetViz()
		clearConnections()
	end
end)

autoBtn.MouseButton1Click:Connect(function()
	if not espOn then return end
	autoOn = not autoOn
	if autoOn then
		autoBtn.Text = "AUTO: ON"
		paintBtn(autoBtn, true)
	else
		autoBtn.Text = "AUTO: OFF"
		paintBtn(autoBtn, false)
	end
end)

conns.top[#conns.top + 1] = tileParts.ChildAdded:Connect(function(c)
	if espOn then addTile(c, false) end
end)

conns.top[#conns.top + 1] = tileParts.ChildRemoved:Connect(function(c)
	if espOn then removeTile(c) end
end)

conns.top[#conns.top + 1] = gameRunning:GetPropertyChangedSignal("Value"):Connect(function()
	if gameRunning.Value and espOn then
		initBoard()
	else
		lastSig = nil
		resetViz()
	end
end)

if minesVal then
	conns.top[#conns.top + 1] = minesVal:GetPropertyChangedSignal("Value"):Connect(scheduleSolve)
end

if settingsObj then
	conns.top[#conns.top + 1] = settingsObj.AttributeChanged:Connect(function(attr)
		if (attr == "GridSize" or attr == "GridSizeX" or attr == "GridSizeZ" or attr == "TileSize")
			and gameRunning.Value and espOn then
			initBoard()
		end
	end)
end
