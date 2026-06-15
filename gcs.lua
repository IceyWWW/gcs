local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera           = workspace.CurrentCamera
local LocalPlayer      = Players.LocalPlayer

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local ShowNames     = true
local ShowDistance  = true
local ShowHealth    = true
local ShowTeamOnly  = false
local UseTeamColors = true
local ShowTeamLabel = true

local TracerEnabled = false
local TracerOrigin  = "Bottom"
local TracerThick   = 1.5
local TracerTransp  = 0.2

local AimEnabled    = false
local AimFOV        = 200
local AimBone       = "Head"
local AimTeamCheck  = true
local AimOnKey      = true
local AimPrediction = true
local AimSilent     = false
local AimSmoothing  = 0.08
local AimLocked     = nil

local FOVEnabled    = false
local FOVRadius     = 120
local FOVFilled     = false
local CrosshairOn   = false
local SpeedEnabled  = false

local HighlightColor = Color3.fromRGB(255, 50, 50)
local FillColor      = Color3.fromRGB(255, 50, 50)
local FillTransp     = 0.8
local TracerColor    = Color3.fromRGB(255, 50, 50)
local FOVColor       = Color3.fromRGB(255, 255, 255)

local TEAMMATE_FILL_TRANSP = 0.85

local highlights = {}
local billboards = {}
local tracers    = {}

local function getTeamColor(player)
    if player.Team then return player.Team.TeamColor.Color end
    return Color3.fromRGB(200, 200, 200)
end

local function isSameTeam(player)
    return player.Team == LocalPlayer.Team
end

local function getESPColor(player)
    return UseTeamColors and getTeamColor(player) or HighlightColor
end

local function isPlayerAlive(player)
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    if humanoid.Health <= 0 then return false end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return false end
    return true
end

local function removeESP(player)
    if highlights[player] then highlights[player]:Destroy(); highlights[player] = nil end
    if billboards[player] then billboards[player]:Destroy(); billboards[player] = nil end
end

local function createBillboard(character, player)
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not rootPart or not humanoid then return end

    local espColor = getESPColor(player)

    local bb = Instance.new("BillboardGui")
    bb.Name         = "ESP_BB"
    bb.Adornee      = rootPart
    bb.Size         = UDim2.new(0, 160, 0, 62)
    bb.StudsOffset  = Vector3.new(0, 3.6, 0)
    bb.AlwaysOnTop  = true
    bb.ResetOnSpawn = false
    bb.Parent       = rootPart

    local card = Instance.new("Frame")
    card.Name               = "Card"
    card.Size               = UDim2.new(1, 0, 1, 0)
    card.BackgroundColor3   = Color3.fromRGB(10, 10, 12)
    card.BackgroundTransparency = 0.35
    card.BorderSizePixel    = 0
    card.Parent             = bb

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 6)
    cardCorner.Parent       = card

    local accent = Instance.new("Frame")
    accent.Name             = "Accent"
    accent.Size             = UDim2.new(0, 3, 1, 0)
    accent.Position         = UDim2.new(0, 0, 0, 0)
    accent.BackgroundColor3 = espColor
    accent.BorderSizePixel  = 0
    accent.Parent           = card

    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 6)
    accentCorner.Parent       = accent

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name               = "NameLabel"
    nameLabel.Size               = UDim2.new(1, -14, 0, 22)
    nameLabel.Position           = UDim2.new(0, 10, 0, 4)
    nameLabel.BackgroundTransparency = 1
    local displayName = player.Name
    if ShowTeamLabel and player.Team then
        displayName = player.Name .. "  [" .. player.Team.Name .. "]"
    end
    nameLabel.Text               = displayName
    nameLabel.TextColor3         = espColor
    nameLabel.TextStrokeTransparency = 0.6
    nameLabel.TextStrokeColor3   = Color3.new(0, 0, 0)
    nameLabel.TextSize           = 13
    nameLabel.Font               = Enum.Font.GothamBold
    nameLabel.TextXAlignment     = Enum.TextXAlignment.Left
    nameLabel.TextTruncate       = Enum.TextTruncate.AtEnd
    nameLabel.Parent             = card

    local divider = Instance.new("Frame")
    divider.Name             = "Divider"
    divider.Size             = UDim2.new(1, -14, 0, 1)
    divider.Position         = UDim2.new(0, 10, 0, 27)
    divider.BackgroundColor3 = espColor
    divider.BackgroundTransparency = 0.6
    divider.BorderSizePixel  = 0
    divider.Parent           = card

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name               = "InfoLabel"
    infoLabel.Size               = UDim2.new(1, -14, 0, 16)
    infoLabel.Position           = UDim2.new(0, 10, 0, 30)
    infoLabel.BackgroundTransparency = 1
    infoLabel.TextColor3         = Color3.fromRGB(210, 210, 210)
    infoLabel.TextStrokeTransparency = 0.7
    infoLabel.TextStrokeColor3   = Color3.new(0, 0, 0)
    infoLabel.TextSize           = 11
    infoLabel.Font               = Enum.Font.Gotham
    infoLabel.TextXAlignment     = Enum.TextXAlignment.Left
    infoLabel.Parent             = card

    local hpTrack = Instance.new("Frame")
    hpTrack.Name             = "HPTrack"
    hpTrack.Size             = UDim2.new(1, -14, 0, 4)
    hpTrack.Position         = UDim2.new(0, 10, 1, -8)
    hpTrack.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    hpTrack.BackgroundTransparency = 0.3
    hpTrack.BorderSizePixel  = 0
    hpTrack.Parent           = card

    local hpTrackCorner = Instance.new("UICorner")
    hpTrackCorner.CornerRadius = UDim.new(1, 0)
    hpTrackCorner.Parent       = hpTrack

    local hpFill = Instance.new("Frame")
    hpFill.Name             = "HPFill"
    hpFill.Size             = UDim2.new(1, 0, 1, 0)
    hpFill.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
    hpFill.BorderSizePixel  = 0
    hpFill.Parent           = hpTrack

    local hpFillCorner = Instance.new("UICorner")
    hpFillCorner.CornerRadius = UDim.new(1, 0)
    hpFillCorner.Parent       = hpFill

    billboards[player] = bb
end

local function applyESP(player)
    if player == LocalPlayer then return end
    local sameTeam = isSameTeam(player)
    if ShowTeamOnly and sameTeam then return end

    local character = player.Character
    if not character then return end

    local outlineCol = getESPColor(player)
    local fillCol    = UseTeamColors and outlineCol or FillColor
    local fillTr     = UseTeamColors and (sameTeam and TEAMMATE_FILL_TRANSP or FillTransp) or FillTransp

    local hl = Instance.new("Highlight")
    hl.Name             = "ESP_Highlight"
    hl.OutlineColor     = outlineCol
    hl.FillColor        = fillCol
    hl.FillTransparency = fillTr
    hl.DepthMode        = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee          = character
    hl.Parent           = character
    highlights[player]  = hl

    createBillboard(character, player)
end

local function refreshAll()
    for _, p in ipairs(Players:GetPlayers()) do removeESP(p) end
    if not ESPEnabled then return end
    for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end
end

local function removeTracer(player)
    if tracers[player] then tracers[player]:Remove(); tracers[player] = nil end
end

local function createTracer(player)
    if player == LocalPlayer then return end
    if ShowTeamOnly and isSameTeam(player) then return end
    local line = Drawing.new("Line")
    line.Visible      = false
    line.Color        = UseTeamColors and getTeamColor(player) or TracerColor
    line.Thickness    = TracerThick
    line.Transparency = TracerTransp
    line.ZIndex       = 1
    tracers[player]   = line
end

local function refreshTracers()
    for _, p in ipairs(Players:GetPlayers()) do removeTracer(p) end
    if not TracerEnabled then return end
    for _, p in ipairs(Players:GetPlayers()) do createTracer(p) end
end

local function getClosestPlayerInFOV()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local closest      = nil
    local closestDist  = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if AimTeamCheck and isSameTeam(player) then continue end
        if not isPlayerAlive(player) then continue end

        local character = player.Character
        if not character then continue end

        local targetPart = character:FindFirstChild(AimBone)
            or character:FindFirstChild("HumanoidRootPart")
        if not targetPart then continue end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if not onScreen then continue end

        local pos2D = Vector2.new(screenPos.X, screenPos.Y)
        local dist  = (pos2D - screenCenter).Magnitude

        if dist < AimFOV and dist < closestDist then
            closestDist = dist
            closest     = targetPart
        end
    end

    return closest
end

local function cleanupDeadPlayer(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
    if billboards[player] then
        billboards[player]:Destroy()
        billboards[player] = nil
    end
    if tracers[player] then
        tracers[player]:Remove()
        tracers[player] = nil
    end
end

local function newCircle()
    local c = Drawing.new("Circle")
    c.Visible      = false
    c.Filled       = false
    c.Thickness    = 1.5
    c.Transparency = 1
    c.NumSides     = 64
    c.Radius       = 100
    c.Color        = Color3.fromRGB(255, 255, 255)
    return c
end

local function newLine()
    local l = Drawing.new("Line")
    l.Visible      = false
    l.Thickness    = 1.5
    l.Transparency = 1
    l.Color        = Color3.fromRGB(255, 255, 255)
    return l
end

local fovCircle    = newCircle()
local aimFovCircle = newCircle()
aimFovCircle.Color        = Color3.fromRGB(255, 200, 0)
aimFovCircle.Thickness    = 1
aimFovCircle.Transparency = 0.6
aimFovCircle.Radius       = AimFOV

local crosshairH = newLine()
local crosshairV = newLine()

local speedLabel = Drawing.new("Text")
speedLabel.Visible = false
speedLabel.Color   = Color3.fromRGB(255, 255, 255)
speedLabel.Size    = 16
speedLabel.Font    = 0
speedLabel.Outline = true
speedLabel.Center  = true

RunService.RenderStepped:Connect(function(dt)
    local screenSize = Camera.ViewportSize
    local cx = screenSize.X / 2
    local cy = screenSize.Y / 2

    fovCircle.Visible  = FOVEnabled
    fovCircle.Position = Vector2.new(cx, cy)
    fovCircle.Radius   = FOVRadius
    fovCircle.Color    = FOVColor
    fovCircle.Filled   = FOVFilled

    aimFovCircle.Visible  = AimEnabled
    aimFovCircle.Position = Vector2.new(cx, cy)
    aimFovCircle.Radius   = AimFOV

    local chLen = 10; local chGap = 4
    crosshairH.Visible = CrosshairOn
    crosshairH.From    = Vector2.new(cx - chLen - chGap, cy)
    crosshairH.To      = Vector2.new(cx + chLen + chGap, cy)
    crosshairV.Visible = CrosshairOn
    crosshairV.From    = Vector2.new(cx, cy - chLen - chGap)
    crosshairV.To      = Vector2.new(cx, cy + chLen + chGap)

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if SpeedEnabled and myRoot then
        local vel   = myRoot.AssemblyLinearVelocity
        local speed = math.floor(Vector3.new(vel.X, 0, vel.Z).Magnitude)
        speedLabel.Visible  = true
        speedLabel.Text     = "Speed: " .. speed .. " studs/s"
        speedLabel.Position = Vector2.new(cx, screenSize.Y - 60)
    else
        speedLabel.Visible = false
    end

    if AimEnabled then
        local shouldAim = not AimOnKey or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

        if shouldAim then
            local target = getClosestPlayerInFOV()

            if AimLocked then
                local targetChar = AimLocked.Parent
                local stillAlive = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
                local humanoidValid = stillAlive and stillAlive.Health > 0
                local partStillExists = AimLocked and AimLocked.Parent ~= nil
                if not partStillExists or not humanoidValid then
                    AimLocked = nil
                end
            end

            if target and (not AimLocked or AimLocked == target or not isPlayerAlive(Players:GetPlayerFromCharacter(AimLocked.Parent))) then
                AimLocked = target
            end

            if AimLocked then
                local lockedPlayer = Players:GetPlayerFromCharacter(AimLocked.Parent)
                if lockedPlayer and not isPlayerAlive(lockedPlayer) then
                    AimLocked = nil
                end
            end

            if AimLocked then
                local camPos    = Camera.CFrame.Position
                local targetPos = AimLocked.Position

                if AimPrediction then
                    local rootPart = AimLocked.Parent and AimLocked.Parent:FindFirstChild("HumanoidRootPart")
                    if rootPart then
                        local vel = rootPart.AssemblyLinearVelocity
                        local dist = (targetPos - camPos).Magnitude
                        local travelTime = math.min(dist / 500, 0.3)
                        targetPos = targetPos + vel * travelTime
                    end
                end

                if AimSilent then
                    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                        local desiredCF = CFrame.lookAt(camPos, targetPos)
                        Camera.CFrame   = desiredCF
                    end
                else
                    local desiredCF = CFrame.lookAt(camPos, targetPos)
                    Camera.CFrame   = Camera.CFrame:Lerp(desiredCF, AimSmoothing)
                end

                aimFovCircle.Color = Color3.fromRGB(50, 255, 100)
            else
                AimLocked = nil
                aimFovCircle.Color = Color3.fromRGB(255, 200, 0)
            end
        else
            AimLocked = nil
            aimFovCircle.Color = Color3.fromRGB(255, 200, 0)
        end
    end

    if ESPEnabled then
        for player, bb in pairs(billboards) do
            if not isPlayerAlive(player) then
                if bb then bb.Visible = false end
                continue
            end
            if not bb.Parent then billboards[player] = nil; continue end
            bb.Visible = true
            local character = player.Character
            local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
            local rootPart  = character and character:FindFirstChild("HumanoidRootPart")
            if not humanoid or not rootPart then continue end

            local card      = bb:FindFirstChild("Card")
            local infoLabel = card and card:FindFirstChild("InfoLabel")
            local hpTrack   = card and card:FindFirstChild("HPTrack")
            local hpFill    = hpTrack and hpTrack:FindFirstChild("HPFill")

            if infoLabel then
                local parts = {}
                if ShowDistance and myRoot then
                    local dist = math.floor((rootPart.Position - myRoot.Position).Magnitude)
                    table.insert(parts, dist .. " studs")
                end
                infoLabel.Text = table.concat(parts, "  |  ")
            end

            if hpFill and ShowHealth then
                local pct = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                hpFill.Size = UDim2.new(pct, 0, 1, 0)
                local r = pct < 0.5 and 1 or (1 - (pct - 0.5) * 2)
                local g = pct > 0.5 and 1 or (pct * 2)
                hpFill.BackgroundColor3 = Color3.new(r, g, 0.1)
            elseif hpFill then
                hpFill.Size = UDim2.new(0, 0, 1, 0)
            end
        end
    end

    if TracerEnabled then
        local originPoint = TracerOrigin == "Bottom" and Vector2.new(cx, screenSize.Y)
            or TracerOrigin == "Top" and Vector2.new(cx, 0)
            or Vector2.new(cx, cy)

        for player, line in pairs(tracers) do
            if not line then tracers[player] = nil; continue end
            local character = player.Character
            local rootPart  = character and character:FindFirstChild("HumanoidRootPart")
            if not rootPart or (ShowTeamOnly and isSameTeam(player)) or not isPlayerAlive(player) then
                line.Visible = false; continue
            end
            local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            if onScreen then
                line.Visible = true
                line.From    = originPoint
                line.To      = Vector2.new(screenPos.X, screenPos.Y)
                line.Color   = UseTeamColors and getTeamColor(player) or TracerColor
            else
                line.Visible = false
            end
        end
    else
        for _, line in pairs(tracers) do if line then line.Visible = false end end
    end
end)

local function watchTeamChanges(player)
    player:GetPropertyChangedSignal("Team"):Connect(function()
        if ESPEnabled    then removeESP(player);    applyESP(player)    end
        if TracerEnabled then removeTracer(player); createTracer(player) end
    end)
end

local function onCharacterAdded(player, character)
    character:WaitForChild("HumanoidRootPart", 5)
    if ESPEnabled    then applyESP(player)     end
    if TracerEnabled then createTracer(player) end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Died:Connect(function()
            cleanupDeadPlayer(player)
            if AimLocked and AimLocked.Parent == character then
                AimLocked = nil
            end
        end)
    end
end

local function onPlayerAdded(player)
    watchTeamChanges(player)
    player.CharacterAdded:Connect(function(char) onCharacterAdded(player, char) end)
    if player.Character then onCharacterAdded(player, player.Character) end
end

local function onPlayerRemoving(player)
    removeESP(player)
    removeTracer(player)
end

for _, p in ipairs(Players:GetPlayers()) do onPlayerAdded(p) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

local Window = WindUI:CreateWindow({
    Title      = "Gold's Combat Script",
    Icon       = "shield",
    Author     = "by IceyWWW",
    Folder     = "GCS",
    Size       = UDim2.fromOffset(580, 480),
    ToggleKey  = Enum.KeyCode.RightControl,
    Transparent = true,
    Theme      = "Dark",
    Resizable  = true,
})

local PlayersTab = Window:Tab({ Title = "Players", Icon = "users" })

PlayersTab:Toggle({ Title = "Walkspeed Hack", Desc = "Enable custom walkspeed", Value = false,
    Callback = function(v)
        local char     = LocalPlayer.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = v and _G.OctoWalkspeed or 16
        end
        _G.OctoWalkOn = v

        if v then
            if not _G.OctoWalkConn then
                _G.OctoWalkConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
                    if not _G.OctoWalkOn then
                        _G.OctoWalkConn:Disconnect()
                        _G.OctoWalkConn = nil
                        return
                    end
                    local hum = newChar:WaitForChild("Humanoid", 5)
                    if hum then hum.WalkSpeed = _G.OctoWalkspeed end
                end)
            end
        else
            if _G.OctoWalkConn then
                _G.OctoWalkConn:Disconnect()
                _G.OctoWalkConn = nil
            end
        end
    end })

PlayersTab:Slider({ Title = "Walkspeed", Desc = "Default is 16",
    Step = 1, Value = { Min = 1, Max = 500, Default = 16 },
    Callback = function(v)
        _G.OctoWalkspeed = v
        if _G.OctoWalkOn then
            local char     = LocalPlayer.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            if humanoid then humanoid.WalkSpeed = v end
        end
    end })

local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })

ESPTab:Toggle({ Title = "Enable ESP", Value = false,
    Callback = function(v) ESPEnabled = v; refreshAll() end })

ESPTab:Toggle({ Title = "Show Names", Value = false,
    Callback = function(v) ShowNames = v; if ESPEnabled then refreshAll() end end })

ESPTab:Toggle({ Title = "Show Health", Value = false,
    Callback = function(v) ShowHealth = v end })

ESPTab:Toggle({ Title = "Show Distance", Value = false,
    Callback = function(v) ShowDistance = v end })

ESPTab:Toggle({ Title = "Enemies Only", Desc = "Skip highlighting teammates", Value = false,
    Callback = function(v) ShowTeamOnly = v; if ESPEnabled then refreshAll() end end })

ESPTab:Toggle({ Title = "Use Team Colors", Desc = "Color by team instead of custom color", Value = false,
    Callback = function(v) UseTeamColors = v; if ESPEnabled then refreshAll() end end })

ESPTab:Toggle({ Title = "Show Team Name", Desc = "Show [Team] tag next to name", Value = false,
    Callback = function(v) ShowTeamLabel = v; if ESPEnabled then refreshAll() end end })

ESPTab:Slider({ Title = "Fill Transparency", Desc = "How transparent the body fill is",
    Step = 1, Value = { Min = 0, Max = 100, Default = 80 },
    Callback = function(v)
        FillTransp = v / 100
        for _, hl in pairs(highlights) do hl.FillTransparency = FillTransp end
    end })

ESPTab:Colorpicker({ Title = "Outline Color", Default = Color3.fromRGB(255,50,50),
    Callback = function(v)
        HighlightColor = v
        for _, hl in pairs(highlights) do hl.OutlineColor = HighlightColor end
        for _, bb in pairs(billboards) do
            local card = bb:FindFirstChild("Card")
            local lbl  = card and card:FindFirstChild("NameLabel")
            local acc  = card and card:FindFirstChild("Accent")
            local div  = card and card:FindFirstChild("Divider")
            if lbl then lbl.TextColor3 = HighlightColor end
            if acc then acc.BackgroundColor3 = HighlightColor end
            if div then div.BackgroundColor3 = HighlightColor end
        end
    end })

ESPTab:Colorpicker({ Title = "Fill Color", Default = Color3.fromRGB(255,50,50),
    Callback = function(v)
        FillColor = v
        for _, hl in pairs(highlights) do hl.FillColor = FillColor end
    end })

local TracerTab = Window:Tab({ Title = "Tracers", Icon = "navigation" })

TracerTab:Toggle({ Title = "Enable Tracers", Value = false,
    Callback = function(v) TracerEnabled = v; refreshTracers() end })

TracerTab:Dropdown({ Title = "Tracer Origin", Values = {"Bottom","Center","Top"},
    Value = "Bottom", Multi = false,
    Callback = function(v) TracerOrigin = v end })

TracerTab:Slider({ Title = "Thickness", Step = 1,
    Value = { Min = 1, Max = 5, Default = 2 },
    Callback = function(v)
        TracerThick = v
        for _, line in pairs(tracers) do if line then line.Thickness = TracerThick end end
    end })

TracerTab:Slider({ Title = "Transparency", Desc = "Line opacity",
    Step = 1, Value = { Min = 0, Max = 100, Default = 20 },
    Callback = function(v)
        TracerTransp = v / 100
        for _, line in pairs(tracers) do if line then line.Transparency = TracerTransp end end
    end })

TracerTab:Colorpicker({ Title = "Tracer Color", Default = Color3.fromRGB(255,50,50),
    Callback = function(v)
        TracerColor = v
        if not UseTeamColors then
            for _, line in pairs(tracers) do if line then line.Color = TracerColor end end
        end
    end })

local AimTab = Window:Tab({ Title = "Aimbot", Icon = "crosshair" })

AimTab:Toggle({ Title = "Enable Aimbot", Value = false,
    Callback = function(v) AimEnabled = v; AimLocked = nil end })

AimTab:Toggle({ Title = "Hold RMB to Activate",
    Desc = "ON = hold right-click  |  OFF = always locking", Value = true,
    Callback = function(v) AimOnKey = v; AimLocked = nil end })

AimTab:Toggle({ Title = "Silent Aim",
    Desc = "Camera stays still — only snaps on left click",
    Value = false,
    Callback = function(v) AimSilent = v end })

AimTab:Toggle({ Title = "Velocity Prediction",
    Desc = "Lead moving targets so bullets connect",
    Value = true,
    Callback = function(v) AimPrediction = v end })

AimTab:Toggle({ Title = "Team Check", Desc = "Skip teammates", Value = true,
    Callback = function(v) AimTeamCheck = v end })

AimTab:Dropdown({ Title = "Target Bone",
    Desc = "Head = headshots  |  Torso = easier to hit  |  Root = body center",
    Values = {"Head", "UpperTorso", "HumanoidRootPart"},
    Value = "Head", Multi = false,
    Callback = function(v) AimBone = v; AimLocked = nil end })

AimTab:Slider({ Title = "FOV Radius",
    Desc = "Detection circle size — yellow = searching, green = locked",
    Step = 5, Value = { Min = 20, Max = 600, Default = 200 },
    Callback = function(v)
        AimFOV = v
        aimFovCircle.Radius = AimFOV
    end })

AimTab:Slider({ Title = "Smoothing",
    Desc = "1 = bot-like instant lock  |  100 = slow human-like glide",
    Step = 1, Value = { Min = 1, Max = 100, Default = 20 },
    Callback = function(v)
        AimSmoothing = 0.30 - (v - 1) / 99 * 0.29
    end })

local MiscTab = Window:Tab({ Title = "Misc", Icon = "zap" })

MiscTab:Toggle({ Title = "FOV Circle", Desc = "Draw a visible FOV ring on screen", Value = false,
    Callback = function(v) FOVEnabled = v end })

MiscTab:Slider({ Title = "FOV Circle Radius", Step = 5,
    Value = { Min = 50, Max = 400, Default = 120 },
    Callback = function(v) FOVRadius = v end })

MiscTab:Toggle({ Title = "FOV Filled", Value = false,
    Callback = function(v) FOVFilled = v end })

MiscTab:Colorpicker({ Title = "FOV Color", Default = Color3.fromRGB(255,255,255),
    Callback = function(v) FOVColor = v end })

MiscTab:Toggle({ Title = "Custom Crosshair", Value = false,
    Callback = function(v) CrosshairOn = v end })

MiscTab:Toggle({ Title = "Speed Display", Desc = "Show your horizontal speed", Value = false,
    Callback = function(v) SpeedEnabled = v end })

local Button = MiscTab:Button({
    Title = "Infinite Yield",
    Desc = "Turns on Infinite Yield",
    Locked = false,
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end
})

local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })

SettingsTab:Button({ Title = "Refresh ESP", Desc = "Re-apply all highlights",
    Callback = function()
        refreshAll()
        WindUI:Notify({ Title = "Refreshed", Content = "ESP highlights reapplied.", Duration = 3, Icon = "check" })
    end })

SettingsTab:Button({ Title = "Refresh Tracers", Desc = "Re-apply all tracer lines",
    Callback = function()
        refreshTracers()
        WindUI:Notify({ Title = "Refreshed", Content = "Tracers reapplied.", Duration = 3, Icon = "check" })
    end })

SettingsTab:Button({ Title = "Disable Everything", Desc = "Turn off all features at once",
    Callback = function()
        ESPEnabled    = false; refreshAll()
        TracerEnabled = false; refreshTracers()
        AimEnabled    = false
        FOVEnabled    = false
        CrosshairOn   = false
        SpeedEnabled  = false
        WindUI:Notify({ Title = "All Off", Content = "Everything has been disabled.", Duration = 3, Icon = "power" })
    end })

WindUI:Notify({
    Title   = "Gold Combat Script Loaded",
    Content = "Welcome back, " .. LocalPlayer.Name .. "!",
    Duration = 5,
    Icon    = "shield",
})
