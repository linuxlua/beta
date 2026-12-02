local getgenv = getgenv or function()
    return _G
end

local __ObscuraFns = {}

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if getgenv().__VelocityOptimizedLoaded == true then
    return
end

local function safeLoadRemote(url)
    local ok, result = pcall(function()
        local source = game:HttpGet(url)
        local chunk = assert(loadstring(source))
        return chunk()
    end)
    return ok and result or nil
end

local LinoriaRepo = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
local Library = safeLoadRemote(LinoriaRepo .. "Library.lua")
local ThemeManager = safeLoadRemote(LinoriaRepo .. "addons/ThemeManager.lua")
local SaveManager = safeLoadRemote(LinoriaRepo .. "addons/SaveManager.lua")

if not Library or not ThemeManager or not SaveManager then
    return
end

Library.AccentColor = Color3.fromRGB(155, 94, 245)

local Services = {
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    Workspace = game:GetService("Workspace"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    CoreGui = game:GetService("CoreGui")
}

local Players = Services.Players
local ReplicatedStorage = Services.ReplicatedStorage
local Workspace = Services.Workspace
local UserInputService = Services.UserInputService
local RunService = Services.RunService
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local Drawing = Drawing
local LiveFolder = Workspace:FindFirstChild("Live") or Workspace:WaitForChild("Live", 12)
if not LiveFolder then return end

local function clamp(value, minValue, maxValue)
    return math.min(math.max(value, minValue), maxValue)
end

local function safeDisconnect(signal)
    if signal then
        pcall(function()
            signal:Disconnect()
        end)
    end
end

local function safeDestroy(instance)
    if instance then
        pcall(function()
            instance:Destroy()
        end)
    end
end

local Runtime = {
    connections = {},
    cleanup = {},
}

local function registerConnection(connection)
    if connection then
        table.insert(Runtime.connections, connection)
    end
    return connection
end

local function ensureGlobalTable(name, defaults)
    local env = getgenv()
    env[name] = env[name] or {}
    for key, value in pairs(defaults or {}) do
        if env[name][key] == nil then
            env[name][key] = value
        end
    end
    return env[name]
end

local function initializeRuntimeConfig()
    getgenv().AimbotSettings = ensureGlobalTable("AimbotSettings", {
        Enabled = false,
        Npc = false,
        InputMode = "Hold",
        TrackingMode = "Adaptive",
        AdaptiveResponse = 0.90,
        ControllerR3Lock = false,
        ViewStyle = "Classic",
        OverheadPitch = 10,
        CycleTarget = false,
        DirectionalSwitch = false,
        Bone = "HumanoidRootPart",
        AimOffsetY = 0.25,
        CameraHeightOffset = 0,
        FOV = 150,
        ShowFov = false,
        AlignCharacterYaw = false,
        Team_Check = false,
    })

    getgenv().UI = ensureGlobalTable("UI", {
        Streamproof = false,
    })
    getgenv().Performance = ensureGlobalTable("Performance", {
        StabilityMode = true,
        EspUpdateInterval = 0.25,
        NoRender = false,
        Quality = 0,
        FpsCap = 0,
    })

    getgenv().AutoParry = ensureGlobalTable("AutoParry", {
        Enabled = false,
        SoundQueue = true,
        SoundOnPreset = "Classic / Anime Girl",
        SoundVolume = 0.9,
        Range = 19,
        MinDMG = 0.3,
        MaxDMG = 60,
        TriggerCooldown = 0.22,
        BlockImpactCues = true,
        RequireBlockHeld = true,
        ControllerGuardButton = "X / Square",
        ControllerJumpButton = "A / Cross",
        ControllerToggleButton = "D-Pad Down",
        ControllerToggleEnabled = true,
        UseControllerSupport = false,
        ControllerFollowUpMode = "Remote M1",
        RequireNearbyTarget = true,
        IgnoreTeammates = false,
        TargetType = "Both",
        GroundOnly = false,
        FollowUp = "M1",
        ReactionSource = "Hybrid",
        SpacePolicy = "Physical",
        ReleaseDelay = 0.015,
        RecoveryDelay = 0.05,
        Indicator = {
            Visible = false
        }
    })

    getgenv().Force_Jump = ensureGlobalTable("Force_Jump", {
        Enabled = false,
        Key = "C",
        Upward = 35,
        Interval = 0.0045,
        Duration = 0.15
    })

    getgenv().Script = getgenv().Script or {}
    getgenv().Script.Attach_To_Back = getgenv().Script.Attach_To_Back or {
        Enabled = false,
        NPC = false,
        IgnoreTeammates = false,
        Bone = "HumanoidRootPart",
        AttachKey = Enum.KeyCode.X,
        InputMode = "Toggle",
        MaxAttachDistance = 7000,
        Interval = 1,
        BodyPosition = {
            MaxForce = Vector3.new(5e6, 8e5, 5e6),
            P = 5e9,
            D = 23000,
            Name = "StickToBackBodyPosition"
        },
        Offset = {
            Side = 0,
            Back = 0.08,
            Height = 4.15
        }
    }

    getgenv().Macro = getgenv().Macro or {
        Gojo = {
            TripleBlue = false,
            WithM1 = false,
            Key = Enum.KeyCode.V
        },
        Mob = {
    Barrage = false,
    Key1 = Enum.KeyCode.B,
    WeakRepel = false,
    KeyWeakRepel = Enum.KeyCode.N,
},
        Zabuza = {
            Clone = false,
            Auto_Perform_Jump = false,
            Mode = "Legit",
            Key = Enum.KeyCode.Z
        },
        Rikka = {
            Uptilt = false,
            Key = Enum.KeyCode.Z
        },
        ForceUptilt = {
            Enabled = false,
            Jump = false,
            Key = Enum.KeyCode.Z
        },
        Kiri = {
            Knife = false,
            Key = Enum.KeyCode.Z
        },
        Vegeta = {
            Evasive = false,
            Key = Enum.KeyCode.B
        },
        Stark = {
            Uptilt = false,
            Key = Enum.KeyCode.Z
        },
        Dio = {
            Uptilt = false,
            Key = Enum.KeyCode.Z
        },
        Ryoko = {
            Enabled = false,
            Key = Enum.KeyCode.Z
        }
    }

    getgenv().Macro.InfinityBlue = getgenv().Macro.InfinityBlue or {}
    for key, value in pairs({ Enabled = false, Key = Enum.KeyCode.H,
        PreQDelayMs = 0, QToBlueFrames = 0, QHoldMs = 0, BlueHoldMs = 0,
        GuideEnabled = true, GuideWindow = 2.6 }) do
        if getgenv().Macro.InfinityBlue[key] == nil then getgenv().Macro.InfinityBlue[key] = value end
    end

    getgenv().Macro.GojoInfinityEndlag = getgenv().Macro.GojoInfinityEndlag or {}
    for key, value in pairs({ Enabled = false, Key = Enum.KeyCode.J,
        UseControllerSupport = false, ControllerButton = "D-Pad Left",
        RemoteMode = "Auto", DelayMs = 0, HoldMs = 30 }) do
        if getgenv().Macro.GojoInfinityEndlag[key] == nil then getgenv().Macro.GojoInfinityEndlag[key] = value end
    end
    getgenv().Macro.GojoInfinityEndlag.Busy = false
    getgenv().Macro.GojoInfinityEndlag.LastAttempt = "Not attempted"

    getgenv().BlackFlash = ensureGlobalTable("BlackFlash", {
        Nanami = false,
        Universal = false,
        Nanami_Hitchance = 100,
        Nanami_LeadMs = 0,
    })
    getgenv().BlackFlash.Universal = getgenv().BlackFlash.Universal == true
    for _, item in ipairs({
        { "Nanami", "Auto2" },
        { "Tengen", "AutoOsu" },
        { "Kokushibo", "AutoCheck" },
    }) do
        local name, option = item[1], item[2]
        if type(getgenv().Macro[name]) ~= "table" then
            getgenv().Macro[name] = {}
        end
        if getgenv().Macro[name][option] == nil then
            getgenv().Macro[name][option] = false
        end
    end

    getgenv().Esp = ensureGlobalTable("Esp", {
        Self = {
            Enabled = false,
            Healthbar = false,
            Health = false,
            Names = false,
            Distance = false,
            Ultimatives = false,
            Moves = false,
            Info = false,
            Team_Check = false,
            Scaling = false,
            Scale_Size = 1,
            Box = false,
            MaxDistance = 0
        },
        Others = {
            Enabled = false,
            Healthbar = false,
            Health = false,
            Names = false,
            Distance = false,
            Ultimatives = false,
            Moves = false,
            Info = false,
            Team_Check = false,
            Scaling = false,
            Scale_Size = 1,
            Box = false,
            MaxDistance = 0
        }
    })

    getgenv().Spoof = ensureGlobalTable("Spoof", {
        Platform = "Controller",
        AutoSwitchToKeyboardWhileTyping = false,
        KeyboardOverrideEnabled = false,
        KeyboardOverrideKey = "RightControl",
        KeyboardOverrideActive = false,
    })

    getgenv().Cursor = ensureGlobalTable("Cursor", {
        Enabled = true,
        Position = "Centered",
        MouseBehaviorLocked = false,
        PreviousMouseBehavior = nil,
        ConsoleIcon = "rbxasset://textures/Cursors/Gamepad/Pointer.png"
    })
    getgenv().OriginalMouseIcon = getgenv().OriginalMouseIcon or Mouse.Icon
end

initializeRuntimeConfig()
getgenv().Cursor.Enabled = true
getgenv().AimbotSettings.TrackingMode = "Adaptive"
if getgenv().AimbotSettings.InputMode ~= "Toggle" then
    getgenv().AimbotSettings.InputMode = "Hold"
end

function __ObscuraFns.getInputRemote()
    local remote = LocalPlayer:FindFirstChild("Input")
    if remote and remote:IsA("RemoteEvent") then return remote end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    remote = backpack and backpack:FindFirstChild("Input")
    if remote and remote:IsA("RemoteEvent") then return remote end
    local character = LocalPlayer.Character
    remote = character and character:FindFirstChild("Input")
    return remote and remote:IsA("RemoteEvent") and remote or nil
end

function __ObscuraFns.getForceJumpKey(config)
    local key = config and config.Key
    if typeof(key) == "EnumItem" then
        return key
    end
    if type(key) == "string" then
        return Enum.KeyCode[key] or Enum.KeyCode.C
    end
    return Enum.KeyCode.C
end

local previousMouseIconEnabled
local consoleCursorActive = false
local consoleDotGui
local consoleDot

local function updateConsoleDotPosition()
    if not consoleDot then return end
    if getgenv().Cursor.Position == "Centered" then
        consoleDot.Position = UDim2.fromScale(0.5, 0.5)
    else
        local point = UserInputService:GetMouseLocation()
        consoleDot.Position = UDim2.fromOffset(point.X, point.Y)
    end
end

local function ensureConsoleDot()
    if consoleDotGui and consoleDotGui.Parent and consoleDot and consoleDot.Parent then
        return
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "UWU_TinyConsoleDot"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = false
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local outline = Instance.new("Frame")
    outline.Name = "Dot"
    outline.AnchorPoint = Vector2.new(0.5, 0.5)
    outline.Size = UDim2.fromOffset(6, 6)
    outline.BorderSizePixel = 0
    outline.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    outline.Active = false
    outline.Parent = gui
    local outlineRound = Instance.new("UICorner")
    outlineRound.CornerRadius = UDim.new(1, 0)
    outlineRound.Parent = outline

    local dot = Instance.new("Frame")
    dot.Name = "WhiteCenter"
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromScale(0.5, 0.5)
    dot.Size = UDim2.fromOffset(4, 4)
    dot.BorderSizePixel = 0
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.Active = false
    dot.Parent = outline
    local dotRound = Instance.new("UICorner")
    dotRound.CornerRadius = UDim.new(1, 0)
    dotRound.Parent = dot

    consoleDotGui = gui
    consoleDot = outline
    updateConsoleDotPosition()
    registerConnection(UserInputService.InputChanged:Connect(function(input)
        if gui.Enabled and getgenv().Cursor.Position == "Free"
            and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateConsoleDotPosition()
        end
    end))
    table.insert(Runtime.cleanup, function()
        safeDestroy(gui)
        if consoleDotGui == gui then consoleDotGui = nil; consoleDot = nil end
    end)
end

function __ObscuraFns.applyCursor()
    local config = getgenv().Cursor
    local controller = __ObscuraFns.getPlatformSpoofValue
        and __ObscuraFns.getPlatformSpoofValue() == "Controller"
    local enabled = config.Enabled == true and controller
    consoleCursorActive = enabled

    if enabled then
        ensureConsoleDot()
        updateConsoleDotPosition()
        if consoleDotGui and not consoleDotGui.Enabled then
            consoleDotGui.Enabled = true
        end
        if previousMouseIconEnabled == nil then
            previousMouseIconEnabled = UserInputService.MouseIconEnabled
        end
        if UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = false
        end
    else
        if consoleDotGui then consoleDotGui.Enabled = false end
        if previousMouseIconEnabled ~= nil then
            UserInputService.MouseIconEnabled = previousMouseIconEnabled
            previousMouseIconEnabled = nil
        end
    end

    if enabled and config.Position == "Centered" then
        if not config.MouseBehaviorLocked then
            config.PreviousMouseBehavior = UserInputService.MouseBehavior
            config.MouseBehaviorLocked = true
        end
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    elseif config.MouseBehaviorLocked then
        UserInputService.MouseBehavior = config.PreviousMouseBehavior or Enum.MouseBehavior.Default
        config.PreviousMouseBehavior = nil
        config.MouseBehaviorLocked = false
    end
end

registerConnection(UserInputService:GetPropertyChangedSignal("MouseIconEnabled"):Connect(function()
    if consoleCursorActive and UserInputService.MouseIconEnabled then
        UserInputService.MouseIconEnabled = false
    end
end))

registerConnection(RunService.RenderStepped:Connect(function()
    if not consoleCursorActive then return end
    if UserInputService.MouseIconEnabled then
        UserInputService.MouseIconEnabled = false
    end
    if not consoleDotGui or not consoleDotGui.Parent then
        ensureConsoleDot()
    end
    if consoleDotGui and not consoleDotGui.Enabled then
        consoleDotGui.Enabled = true
    end
    if getgenv().Cursor.Position == "Free" then
        updateConsoleDotPosition()
    end
end))

function __ObscuraFns.getTargetRoot(model, boneName)
    if not model or not model:IsA("Model") then
        return nil
    end
    return model:FindFirstChild(boneName or "HumanoidRootPart")
end

function __ObscuraFns.getHumanoid(model)
    return model and model:FindFirstChildOfClass("Humanoid")
end

function __ObscuraFns.getCharacterRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

function __ObscuraFns.getTargetPart(character)
    local boneName = getgenv().AimbotSettings.Bone or "Head"
    local part = character and character:FindFirstChild(boneName)
    if part and part:IsA("BasePart") then
        return part
    end
    local root = __ObscuraFns.getCharacterRoot(character)
    if root and root:IsA("BasePart") then
        return root
    end
    local head = character and character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        return head
    end
    return nil
end

function __ObscuraFns.getAimPositionFromPosition(position)
    local aimPosition = position
    local boneName = getgenv().AimbotSettings.Bone or "HumanoidRootPart"
    local offsetY = tonumber(getgenv().AimbotSettings.AimOffsetY) or 0.35
    if boneName == "Head" then
        aimPosition += Vector3.new(0, -0.35 + offsetY * 0.25, 0)
    else
        aimPosition += Vector3.new(0, offsetY, 0)
    end
    return aimPosition
end

function __ObscuraFns.getAimbotAimPosition(character)
    local bone = __ObscuraFns.getTargetPart(character)
    if not bone then
        return nil
    end
    return __ObscuraFns.getAimPositionFromPosition(bone.Position)
end

registerConnection(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end))

function __ObscuraFns.isStreamproof()
    return getgenv().UI and getgenv().UI.Streamproof == true
end

local NewAttachConfig = getgenv().Script and getgenv().Script.Attach_To_Back
if not NewAttachConfig then
    return
end

NewAttachConfig.InputMode = NewAttachConfig.InputMode == "Hold" and "Hold" or "Toggle"
NewAttachConfig.V2 = NewAttachConfig.V2 or {}
for key, default in pairs({
    Enabled = true,
    Prediction = 0.05,
    MaxLead = 6,
    Smoothing = 0.97,
    AdaptiveTracking = true,
    StablePrediction = true,
    VelocityDamping = 0.35,
    MaxRecoveryDistance = 90,
    RecoveryGrace = 0.5,
    PhysicsMode = "Classic",
    BehindTarget = false,
    SnapOnDash = true,
    SnapThreshold = 5,
    CatchUpDistance = 2,
}) do
    if NewAttachConfig.V2[key] == nil then NewAttachConfig.V2[key] = default end
end

local Attached = false
local AttachConnection, AttachBodyPosition, AttachTarget
local AttachKeyConn, AttachKeyEndConn, AttachFocusConn, AttachCharacterConn
local attachHeldKey

function __ObscuraFns.cleanupAttach()
    Attached = false
    AttachTarget = nil
    attachHeldKey = nil
    if AttachConnection then
        safeDisconnect(AttachConnection)
        AttachConnection = nil
    end
    if AttachBodyPosition then
        safeDestroy(AttachBodyPosition)
        AttachBodyPosition = nil
    end
    if NewAttachConfig.__AlignPosition then
        safeDestroy(NewAttachConfig.__AlignPosition)
        NewAttachConfig.__AlignPosition = nil
    end
    if NewAttachConfig.__Attachment then
        safeDestroy(NewAttachConfig.__Attachment)
        NewAttachConfig.__Attachment = nil
    end
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end
end

function __ObscuraFns.getAllValidNPCs()
    local npcs = {}
    for _, model in ipairs(LiveFolder:GetChildren()) do
        if not Players:GetPlayerFromCharacter(model) and model:IsA("Model") then
            local humanoid = __ObscuraFns.getHumanoid(model)
            local root = __ObscuraFns.getTargetRoot(model, NewAttachConfig.Bone or "HumanoidRootPart")
            if humanoid and root and humanoid.Health > 0 then
                table.insert(npcs, model)
            end
        end
    end
    return npcs
end

function __ObscuraFns.isValidAttachTarget(model)
    if not model or model == LocalPlayer.Character or not model:IsA("Model") then
        return false
    end
    local humanoid = __ObscuraFns.getHumanoid(model)
    local root = __ObscuraFns.getTargetRoot(model, NewAttachConfig.Bone or "HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    local player = Players:GetPlayerFromCharacter(model)
    if player and NewAttachConfig.IgnoreTeammates and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
        return false
    end
    return player ~= nil or NewAttachConfig.NPC
end

function __ObscuraFns.getAttachTarget()
    local mouseTarget = Mouse and Mouse.Target
    if mouseTarget and mouseTarget.Parent then
        local model = mouseTarget:FindFirstAncestorOfClass("Model")
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot = model and __ObscuraFns.getTargetRoot(model, NewAttachConfig.Bone or "HumanoidRootPart")
        if myRoot and __ObscuraFns.isValidAttachTarget(model)
            and (myRoot.Position - targetRoot.Position).Magnitude <= (NewAttachConfig.MaxAttachDistance or 9999) then
            return model
        end
    end

    local myCharacter = LocalPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return nil
    end

    local best, bestDistance = nil, math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and __ObscuraFns.isValidAttachTarget(player.Character) then
            local character = player.Character
            local humanoid = __ObscuraFns.getHumanoid(character)
            local root = __ObscuraFns.getTargetRoot(character, NewAttachConfig.Bone or "HumanoidRootPart")
            if humanoid and root and humanoid.Health > 0 then
                local distance = (myRoot.Position - root.Position).Magnitude
                if distance < bestDistance and distance <= (NewAttachConfig.MaxAttachDistance or 9999) then
                    bestDistance, best = distance, character
                end
            end
        end
    end

    if NewAttachConfig.NPC then
        for _, model in ipairs(__ObscuraFns.getAllValidNPCs()) do
            local humanoid = __ObscuraFns.getHumanoid(model)
            local root = __ObscuraFns.getTargetRoot(model, NewAttachConfig.Bone or "HumanoidRootPart")
            if humanoid and root and humanoid.Health > 0 then
                local distance = (myRoot.Position - root.Position).Magnitude
                if distance < bestDistance and distance <= (NewAttachConfig.MaxAttachDistance or 9999) then
                    bestDistance, best = distance, model
                end
            end
        end
    end

    return best
end

function __ObscuraFns.getAttachOffset()
    local offset = NewAttachConfig.Offset
    local behind = NewAttachConfig.V2 and NewAttachConfig.V2.BehindTarget
    return Vector3.new(offset.Side, offset.Height, behind and offset.Back or -offset.Back)
end

function __ObscuraFns.attachToBack()
    if AttachConnection then
        safeDisconnect(AttachConnection)
        AttachConnection = nil
    end

    local filteredPosition = nil
    local previousTargetPosition = nil
    local filteredVelocity = nil
    local outsideSince = nil
    local cachedTarget, cachedTargetBone, cachedTargetRoot, cachedTargetHumanoid, cachedPoseRoot
    local cachedCharacter, cachedMyRoot, cachedMyHumanoid
    AttachConnection = RunService.Stepped:Connect(function(_, deltaTime)
        if not NewAttachConfig.Enabled or not Attached then
            __ObscuraFns.cleanupAttach()
            return
        end

        local target = AttachTarget
        local boneName = NewAttachConfig.Bone or "HumanoidRootPart"
        if target ~= cachedTarget or boneName ~= cachedTargetBone
            or not cachedTargetRoot or cachedTargetRoot.Parent ~= target then
            cachedTarget, cachedTargetBone = target, boneName
            cachedTargetRoot = target and __ObscuraFns.getTargetRoot(target, boneName)
            cachedTargetHumanoid = target and __ObscuraFns.getHumanoid(target)
            cachedPoseRoot = target and target:FindFirstChild("HumanoidRootPart")
        end
        if target and (not cachedTargetHumanoid or cachedTargetHumanoid.Parent ~= target) then
            cachedTargetHumanoid = __ObscuraFns.getHumanoid(target)
        end
        if target and (not cachedPoseRoot or cachedPoseRoot.Parent ~= target) then
            cachedPoseRoot = target:FindFirstChild("HumanoidRootPart")
        end
        local myCharacter = LocalPlayer.Character
        if myCharacter ~= cachedCharacter or not cachedMyRoot or cachedMyRoot.Parent ~= myCharacter then
            cachedCharacter = myCharacter
            cachedMyRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
            cachedMyHumanoid = myCharacter and __ObscuraFns.getHumanoid(myCharacter)
        end
        if myCharacter and (not cachedMyHumanoid or cachedMyHumanoid.Parent ~= myCharacter) then
            cachedMyHumanoid = __ObscuraFns.getHumanoid(myCharacter)
        end
        local targetRoot, targetHumanoid = cachedTargetRoot, cachedTargetHumanoid
        local myRoot, myHumanoid = cachedMyRoot, cachedMyHumanoid
        if not targetRoot or not myRoot or not myHumanoid or myHumanoid.Health <= 0
            or not targetHumanoid or targetHumanoid.Health <= 0
            or not targetRoot:IsDescendantOf(Workspace) then
            __ObscuraFns.cleanupAttach()
            return
        end

        local distance = (myRoot.Position - targetRoot.Position).Magnitude
        local maxDistance = tonumber(NewAttachConfig.MaxAttachDistance) or 7000
        local v2 = NewAttachConfig.V2
        local recoveryDistance = tonumber(v2.MaxRecoveryDistance) or 90
        if distance > math.min(maxDistance, recoveryDistance > 0 and recoveryDistance or maxDistance) then
            outsideSince = outsideSince or os.clock()
            local grace = math.clamp(tonumber(v2.RecoveryGrace) or 0.16, 0, 0.5)
            if os.clock() - outsideSince >= grace then
                __ObscuraFns.cleanupAttach()
                return
            end
        else
            outsideSince = nil
        end

        local offset = __ObscuraFns.getAttachOffset()
        local poseRoot = cachedPoseRoot or targetRoot
        local targetPosition = targetRoot.Position + poseRoot.CFrame:VectorToWorldSpace(offset)
        local desiredPosition = targetPosition
        if v2.Enabled then
            local velocity = targetRoot.AssemblyLinearVelocity
            if v2.StablePrediction then
                local dt = math.clamp(tonumber(deltaTime) or (1 / 60), 1 / 240, 1 / 15)
                local alpha = 1 - math.exp(-24 * dt)
                if filteredVelocity and velocity:Dot(filteredVelocity) < 0 then
                    alpha = math.max(alpha, 0.78)
                end
                filteredVelocity = filteredVelocity and filteredVelocity:Lerp(velocity, alpha) or velocity
                velocity = filteredVelocity
            else
                filteredVelocity = nil
            end
            local prediction = math.clamp(tonumber(v2.Prediction) or 0, 0, 0.15)
            local maxLead = math.clamp(tonumber(v2.MaxLead) or 5, 0, 12)
            local lead = velocity * prediction
            if lead.Magnitude > maxLead then lead = lead.Unit * maxLead end
            desiredPosition = targetPosition + lead

            local response = math.clamp(tonumber(v2.Smoothing) or 0.77, 0.1, 1)
            local targetJump = previousTargetPosition and (targetPosition - previousTargetPosition).Magnitude or 0
            if v2.AdaptiveTracking and targetJump > 2 then
                response = math.max(response, 0.98)
            end
            local catchUp = math.clamp(tonumber(v2.CatchUpDistance) or 4, 1, 20)
            if (myRoot.Position - desiredPosition).Magnitude > catchUp then
                response = math.max(response, 0.995)
            end

            local dt = math.clamp(tonumber(deltaTime) or (1 / 60), 1 / 240, 1 / 15)
            local alpha = 1 - (1 - response) ^ (dt * 60)
            local dashThreshold = math.clamp(tonumber(v2.SnapThreshold) or 8, 3, 40)
            if not filteredPosition or (v2.SnapOnDash and targetJump > dashThreshold)
                or (desiredPosition - filteredPosition).Magnitude > 35 then
                filteredPosition = desiredPosition
            else
                filteredPosition = filteredPosition:Lerp(desiredPosition, alpha)
            end
            desiredPosition = filteredPosition
        end
        previousTargetPosition = targetPosition

        if v2.PhysicsMode == "Constraint" then
            if AttachBodyPosition then safeDestroy(AttachBodyPosition); AttachBodyPosition = nil end
            local attachment = NewAttachConfig.__Attachment
            local align = NewAttachConfig.__AlignPosition
            if not attachment or attachment.Parent ~= myRoot then
                if attachment then safeDestroy(attachment) end
                if align then safeDestroy(align) end
                attachment = Instance.new("Attachment")
                attachment.Name = "VelocityRideAttachment"
                attachment.Parent = myRoot
                align = Instance.new("AlignPosition")
                align.Name = "VelocityRideAlign"
                align.Mode = Enum.PositionAlignmentMode.OneAttachment
                align.Attachment0 = attachment
                align.MaxForce = 100000000
                align.MaxVelocity = math.huge
                align.Responsiveness = 200
                align.RigidityEnabled = false
                align.ApplyAtCenterOfMass = true
                align.Parent = myRoot
                NewAttachConfig.__Attachment = attachment
                NewAttachConfig.__AlignPosition = align
            end
            align.Position = desiredPosition
        else
            if NewAttachConfig.__AlignPosition then
                safeDestroy(NewAttachConfig.__AlignPosition)
                NewAttachConfig.__AlignPosition = nil
            end
            if NewAttachConfig.__Attachment then
                safeDestroy(NewAttachConfig.__Attachment)
                NewAttachConfig.__Attachment = nil
            end
            if not AttachBodyPosition or AttachBodyPosition.Parent ~= myRoot then
                if AttachBodyPosition then safeDestroy(AttachBodyPosition) end
                local bodyPosition = Instance.new("BodyPosition")
                for key, value in pairs(NewAttachConfig.BodyPosition) do
                    if key ~= "Name" then bodyPosition[key] = value end
                end
                bodyPosition.Name = NewAttachConfig.BodyPosition.Name
                bodyPosition.Parent = myRoot
                AttachBodyPosition = bodyPosition
            end
            if (AttachBodyPosition.Position - desiredPosition).Magnitude > 0.015 then
                AttachBodyPosition.Position = desiredPosition
            end
        end

        if not myHumanoid.PlatformStand then myHumanoid.PlatformStand = true end
        local damping = v2.Enabled and math.clamp(tonumber(v2.VelocityDamping) or 0.35, 0, 1) or 0.35
        myRoot.AssemblyLinearVelocity *= damping
        myRoot.AssemblyAngularVelocity *= damping
    end)
end

local function beginAttachFromKey()
    if not NewAttachConfig.Enabled then
        __ObscuraFns.cleanupAttach()
        return
    end
    local target = __ObscuraFns.getAttachTarget()
    if not target then
        __ObscuraFns.cleanupAttach()
        return
    end
    AttachTarget = target
    Attached = true
    __ObscuraFns.attachToBack()
end

function __ObscuraFns.setupAttachKeyListener()
    safeDisconnect(AttachKeyConn)
    safeDisconnect(AttachKeyEndConn)
    safeDisconnect(AttachFocusConn)
    AttachKeyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or UserInputService:GetFocusedTextBox() then return end
        local key = NewAttachConfig.AttachKey or Enum.KeyCode.X
        if input.KeyCode ~= key then return end
        if NewAttachConfig.InputMode == "Hold" then
            if attachHeldKey then return end
            attachHeldKey = key
            beginAttachFromKey()
        elseif Attached then
            __ObscuraFns.cleanupAttach()
        else
            beginAttachFromKey()
        end
    end)
    AttachKeyEndConn = UserInputService.InputEnded:Connect(function(input)
        if attachHeldKey and input.KeyCode == attachHeldKey then
            attachHeldKey = nil
            if NewAttachConfig.InputMode == "Hold" then
                __ObscuraFns.cleanupAttach()
            end
        end
    end)
    AttachFocusConn = UserInputService.WindowFocusReleased:Connect(function()
        if NewAttachConfig.InputMode == "Hold" and (attachHeldKey or Attached) then
            __ObscuraFns.cleanupAttach()
        end
    end)
end

function __ObscuraFns.attachToBackLoad()
    __ObscuraFns.setupAttachKeyListener()
    if AttachCharacterConn then
        safeDisconnect(AttachCharacterConn)
    end
    AttachCharacterConn = LocalPlayer.CharacterAdded:Connect(function()
        __ObscuraFns.cleanupAttach()
    end)
end

local Window = Library:CreateWindow({
    Title = "Obscura™ | Friends Only",
    Center = true,
    AutoShow = not getgenv().UI.Streamproof,
    TabPadding = 15,
    MenuFadeTime = 0.3
})

local Tabs = {
    Main = Window:AddTab("Combat"),
    Movement = Window:AddTab("Movement"),
    Macro = Window:AddTab("Macros"),
    Misc = Window:AddTab("Visuals"),
    ["UI Settings"] = Window:AddTab("Config")
}

local ObscuraBootStatus = { Stage = "TabsCreated", CheckError = nil, ChecksInstalled = false }
getgenv().ObscuraBootStatus = ObscuraBootStatus

local MiscESPSelf = Tabs.Misc:AddLeftGroupbox("Local Player • ESP")
local MiscESPOthers = Tabs.Misc:AddRightGroupbox("Other Players • ESP")
local MiscConnections = {}
local ESPObjects = {}
local ESPPlayerConnections = {}
local espUpdateConnection
local ESPAsset = nil

function __ObscuraFns.cleanupESPObject(player)
    local entry = ESPObjects[player]
    if not entry then
        return
    end
    if entry.Connection then
        safeDisconnect(entry.Connection)
    end
    if entry.Gui then
        safeDestroy(entry.Gui)
    end
    ESPObjects[player] = nil
end

local ESP_MODE_CANDIDATES = {
    { "SungJinWooBar", Color3.fromRGB(53, 211, 255) },
    { "BrolyBar" },
    { "GatesBar", Color3.fromRGB(149, 0, 255) },
    { "PucciPieces", Color3.fromRGB(184, 143, 255) },
    { "AstaBar", Color3.fromRGB(255, 48, 51) },
    { "RagnaBar", Color3.fromRGB(140, 180, 255) },
    { "RoomBar", Color3.fromRGB(116, 211, 255) },
    { "BloodBar", Color3.fromRGB(57, 0, 0) },
}

function __ObscuraFns.getESPModeValue(player)
    for _, item in ipairs(ESP_MODE_CANDIDATES) do
        local value = player:FindFirstChild(item[1])
        if value then
            return value, item[2]
        end
    end

    if player.Character then
        local value = player.Character:FindFirstChild("IndraArrowBar") or player.Character:FindFirstChild("HamonMeter")
        if value then
            return value
        end
    end

    return player:FindFirstChild("SecondBar")
end

function __ObscuraFns.getESPSlot(config)
    for _, child in ipairs(config:GetChildren()) do
        if child.Name:match("Slot") then
            return child.Name:split("Slot")[2]
        elseif child.Name == "M2Skill" then
            return "5"
        end
    end
end

function __ObscuraFns.readMoveCooldown(move)
    if not move then return nil end
    local value = tonumber(move:GetAttribute("COOLDOWN"))
    if not value or value ~= value or value == math.huge or value == -math.huge then return nil end
    return math.max(0, value)
end

function __ObscuraFns.attachVelocityESP(player)
    __ObscuraFns.cleanupESPObject(player)
    if not ESPAsset then
        local ok, objects = pcall(function()
            return game:GetObjects("rbxassetid://99131262255411")
        end)
        ESPAsset = ok and objects and objects[1] or nil
    end
    if not ESPAsset then return end
    local gui = ESPAsset:Clone()
    gui.Parent = game.CoreGui

    local frame = gui:FindFirstChild("Target")
    if not frame then
        gui:Destroy()
        return
    end

    local health = frame.Health
    local mode = frame.Mode
    local info = frame.Info
    local moves = frame.Moves
    local boxStrokes = {}
    local moveFrames = {}

    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("UIStroke") then
            table.insert(boxStrokes, child)
        end
    end

    for _, child in ipairs(moves:GetChildren()) do
        if child:IsA("Frame") then
            table.insert(moveFrames, child)
        end
    end

    local function createESPLabel(name, position, size)
        local label = Instance.new("TextLabel")
        label.Name = name
        label.BackgroundTransparency = 1
        label.Position = position
        label.Size = size
        label.Font = Enum.Font.SourceSansBold
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextSize = 13
        label.TextStrokeTransparency = 0.35
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.Visible = false
        label.ZIndex = 10
        label.Parent = frame
        return label
    end

    local nameLabel = createESPLabel("ESPName", UDim2.new(-0.5, 0, -0.8, 0), UDim2.new(2, 0, 0.55, 0))
    local distanceLabel = createESPLabel("ESPDistance", UDim2.new(-0.5, 0, 1, 0), UDim2.new(2, 0, 0.5, 0))
    local healthLabel = createESPLabel("ESPHealth", UDim2.new(1, 3, 0, 0), UDim2.new(1.25, 0, 0.5, 0))
    healthLabel.TextXAlignment = Enum.TextXAlignment.Left

    local status = {
        Maka = info.Maka,
        BlackFlash = info.BlackFlash,
        Mahoraga = info.Mahoraga,
        Crow = info.Crow,
        Boa = info.Boa,
        Iframe = info.Iframe,
        Nanami = info.Nanami
    }

    local function write(instance, property, value)
        if instance[property] ~= value then instance[property] = value end
    end

    local function updateESP(heavy)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and __ObscuraFns.getCharacterRoot(character)
        if not humanoid or not root then
            write(gui, "Enabled", false)
            return
        end

        local esp = getgenv().Esp
        local config = player == LocalPlayer and esp.Self or esp.Others
        write(gui, "Enabled", config.Enabled)
        if not gui.Enabled then
            return
        end
        if __ObscuraFns.isStreamproof() then
            write(gui, "Enabled", false)
            return
        end

        if config.Team_Check and player ~= LocalPlayer and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
            write(frame, "Visible", false)
            return
        end

        local distance = (Camera.CFrame.Position - root.Position).Magnitude
        local maxDist = tonumber(config.MaxDistance) or 0
        if maxDist > 0 and distance > maxDist then
            write(frame, "Visible", false)
            return
        end

        write(frame, "Visible", true)
        write(gui, "Adornee", root)

        local size = config.Scaling and clamp((distance / 2) * config.Scale_Size, 20, 60) or 20
        write(gui, "Size", UDim2.fromScale(size, size))

        write(health, "Visible", config.Healthbar)
        write(nameLabel, "Visible", config.Names)
        if config.Names then
            write(nameLabel, "Text", player.DisplayName or player.Name)
        end

        write(distanceLabel, "Visible", config.Distance)
        if config.Distance then
            write(distanceLabel, "Text", string.format("%d studs", math.floor(distance + 0.5)))
        end

        write(healthLabel, "Visible", config.Health)
        if config.Health then
            write(healthLabel, "Text", string.format("%d/%d", math.floor(humanoid.Health + 0.5), math.floor(humanoid.MaxHealth + 0.5)))
        end

        write(mode, "Visible", config.Ultimatives)
        write(info, "Visible", config.Info)
        write(moves, "Visible", config.Moves)

        for _, stroke in ipairs(boxStrokes) do
            write(stroke, "Enabled", config.Box)
        end

        if config.Info and heavy then
            local maka = player:FindFirstChild("KishinEgg")
            write(status.Maka, "Visible", maka ~= nil)
            if maka then
                write(status.Maka.AmountText, "Text", tostring(maka.Value))
            end

            local ratio = character:GetAttribute("RatioCounter")
            write(status.Nanami, "Visible", ratio and ratio > 0 or false)
            if ratio and ratio > 0 then
                write(status.Nanami.AmountText, "Text", tostring(ratio))
            end

            write(status.Iframe, "Visible", character:FindFirstChild("i") ~= nil or character:FindFirstChild("ip") ~= nil)
            write(status.Crow, "Visible", character:FindFirstChild("CrowClone") ~= nil)

            local charmedAt = character:GetAttribute("CharmedAt")
            write(status.Boa, "Visible", charmedAt ~= nil)
            if charmedAt then
                write(status.Boa.AmountText, "Text", string.format("%.1f", tick() - charmedAt))
            end

            local spins = character:FindFirstChild("WheelSpins")
            write(status.Mahoraga, "Visible", spins ~= nil)
            if spins then
                write(status.Mahoraga.AmountText, "Text", tostring(spins.Value))
            end

            local blackFlash = character:FindFirstChild("BlackFlashRequirement")
            write(status.BlackFlash, "Visible", blackFlash ~= nil)
            if blackFlash then
                write(status.BlackFlash.AmountText, "Text", tostring(math.floor((blackFlash.Value / math.max(blackFlash.MaxValue, 1)) * 100)) .. "%")
            end
        end

        if config.Moves and heavy then
            for _, moveFrame in ipairs(moveFrames) do
                write(moveFrame, "Visible", false)
            end

            local backpack = player:FindFirstChildOfClass("Backpack")
            if backpack then
                local hasM2Skill = backpack:FindFirstChild("M2Skill", true) ~= nil
                for index, move in ipairs(backpack:GetChildren()) do
                    if move:IsA("Configuration") then
                        local configObject = move:FindFirstChild(".Config")
                        local slot = configObject and __ObscuraFns.getESPSlot(configObject)
                        local slotIndex = slot or tostring(index - 4)
                        local moveFrame = moves:FindFirstChild(slotIndex)
                        if moveFrame then
                            write(moveFrame, "Visible", true)

                            local hunterName
                            local isGuardbreak = move:HasTag("Guardbreaks")
                            if move.Name == "Skill Hunter" then
                                local skillHunter = character:FindFirstChild("SkillHunter")
                                if skillHunter then
                                    hunterName = skillHunter:GetAttribute("Move")
                                    isGuardbreak = isGuardbreak or skillHunter:GetAttribute("Selected") == "Guardbreak"
                                end
                            end

                            local infoTag = moveFrame:FindFirstChild("InfoTag")
                            if infoTag then
                                write(infoTag, "Text", "Guardbreaks")
                                write(infoTag, "Visible", isGuardbreak)
                            end

                            local moveColor = Color3.fromRGB(223, 43, 43)
                            if player.Team then
                                moveColor = player.TeamColor.Color
                            end

                            local usingSkill = character:FindFirstChild("UsingSkill")
                            if usingSkill and move.Name == usingSkill.Value then
                                moveColor = Color3.fromRGB(255, 255, 255)
                            end

                            local moveName = move.Name
                            local newName = move:FindFirstChild("NewName", true)
                            if newName then
                                moveName = newName.Value
                            end

                            local cooldown = __ObscuraFns.readMoveCooldown(move) or 20
                            local coverSize = clamp(1 - cooldown / 20, 0, 1)

                            write(moveFrame.ImageLabel, "ImageColor3", moveColor)
                            write(moveFrame.TextLabel, "Text", hunterName or moveName)
                            write(moveFrame.DisableCover, "Visible", true)
                            write(moveFrame.DisableCover, "Size", UDim2.fromScale(1, coverSize))
                        end
                    end
                end

                local fifthMove = moves:FindFirstChild("5")
                if fifthMove and not hasM2Skill then
                    write(fifthMove, "Visible", false)
                end
            end
        end

        if config.Ultimatives then
            local secondMode, secondColor = __ObscuraFns.getESPModeValue(player)
            local ultimate2 = mode.Ultimate2
            write(ultimate2, "Visible", secondMode ~= nil)
            if secondMode then
                write(ultimate2.Bar, "Size", UDim2.fromScale(secondMode.Value / math.max(secondMode.MaxValue, 1), 0.78))
                write(ultimate2.Bar, "BackgroundColor3", secondColor or Color3.fromRGB(149, 0, 255))
            end

            local charge = player:FindFirstChild("Charge")
            local ultimate = mode.Ultimate
            write(ultimate.Bar, "Size", UDim2.fromScale(charge and charge.Value / math.max(charge.MaxValue, 1) or 0, 0.912))
            write(ultimate.Bar, "BackgroundColor3", character:FindFirstChild("IfDied") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 0, 0))
        end

        if config.Healthbar then
            write(health.Bar, "Size", UDim2.fromScale(clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1), 1))
        end
    end

    local now = os.clock()
    ESPObjects[player] = { Gui = gui, Update = updateESP, NextUpdate = now, NextHeavy = now }
end

function __ObscuraFns.refreshVelocityESP()
    for _, connection in pairs(ESPPlayerConnections) do
        safeDisconnect(connection)
    end
    table.clear(ESPPlayerConnections)
    if espUpdateConnection then
        safeDisconnect(espUpdateConnection)
        espUpdateConnection = nil
    end
    for player in pairs(ESPObjects) do
        __ObscuraFns.cleanupESPObject(player)
    end

    local esp = getgenv().Esp
    if not esp.Self.Enabled and not esp.Others.Enabled then
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if (player == LocalPlayer and esp.Self.Enabled)
            or (player ~= LocalPlayer and esp.Others.Enabled) then
            __ObscuraFns.attachVelocityESP(player)
        end
    end

    ESPPlayerConnections.Added = Players.PlayerAdded:Connect(function(player)
        if getgenv().Esp.Others.Enabled then
            __ObscuraFns.attachVelocityESP(player)
        end
    end)
    ESPPlayerConnections.Removed = Players.PlayerRemoving:Connect(__ObscuraFns.cleanupESPObject)

    espUpdateConnection = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local config = getgenv().Performance
        local base = math.max(config.StabilityMode and 0.3 or 0.16, tonumber(config.EspUpdateInterval) or 0.25)
        local budget = config.StabilityMode and 3 or 6
        for _, entry in pairs(ESPObjects) do
            if budget <= 0 then break end
            if now >= entry.NextUpdate then
                entry.NextUpdate = now + base
                local heavy = now >= entry.NextHeavy
                if heavy then entry.NextHeavy = now + math.max(0.75, base * 3) end
                entry.Update(heavy)
                budget -= 1
            end
        end
    end)
end

function __ObscuraFns.addESPControls(group, config, prefix)
    group:AddToggle(prefix .. "Enabled", {
        Text = "Enabled",
        Default = config.Enabled,
        Tooltip = "Turns this ESP overlay on or off.",
        Callback = function(value)
            config.Enabled = value
            __ObscuraFns.refreshVelocityESP()
        end
    })

    group:AddToggle(prefix .. "Healthbar", { Text = "Health Bar", Default = config.Healthbar, Tooltip = "Shows the character's health as a bar.", Callback = function(value) config.Healthbar = value end })
    group:AddToggle(prefix .. "Health", { Text = "HP Text", Default = config.Health, Tooltip = "Shows current and maximum health as text.", Callback = function(value) config.Health = value end })
    group:AddToggle(prefix .. "Names", { Text = "Nametags", Default = config.Names, Tooltip = "Shows the character's display name.", Callback = function(value) config.Names = value end })
    group:AddToggle(prefix .. "Distance", { Text = "Range Display", Default = config.Distance, Tooltip = "Shows the character's distance from you.", Callback = function(value) config.Distance = value end })
    group:AddToggle(prefix .. "Ultimates", { Text = "Ultimate Meters", Default = config.Ultimatives, Tooltip = "Shows ultimate and secondary charge meters when available.", Callback = function(value) config.Ultimatives = value end })
    group:AddToggle(prefix .. "Moves", { Text = "Skill Slots", Default = config.Moves, Tooltip = "Shows equipped skills and their cooldown state.", Callback = function(value) config.Moves = value end })
    group:AddToggle(prefix .. "Info", { Text = "Status Icons", Default = config.Info, Tooltip = "Shows detected character status indicators.", Callback = function(value) config.Info = value end })
    group:AddToggle(prefix .. "TeamCheck", { Text = "Ignore Teammates", Default = config.Team_Check, Tooltip = "When used on Others ESP, hides teammate overlays.", Callback = function(value) config.Team_Check = value end })
    group:AddToggle(prefix .. "Scaling", { Text = "Distance Scale", Default = config.Scaling, Tooltip = "Scales the overlay according to character distance.", Callback = function(value) config.Scaling = value end })
    group:AddToggle(prefix .. "Box", { Text = "Bounding Box", Default = config.Box, Tooltip = "Draws the ESP outline around the character.", Callback = function(value) config.Box = value end })

    group:AddSlider(prefix .. "ScaleSize", {
        Text = "Scale Factor",
        Default = config.Scale_Size,
        Min = 1,
        Max = 5,
        Rounding = 1,
        Tooltip = "Adjusts the distance-based ESP size multiplier.",
        Callback = function(value)
            config.Scale_Size = value
        end
    })

    group:AddSlider(prefix .. "MaxDistance", {
        Text = "Max Distance",
        Default = config.MaxDistance or 0,
        Min = 0,
        Max = 2000,
        Rounding = 0,
        Suffix = " studs",
        Tooltip = "0 = unlimited. Hides this ESP beyond this range.",
        Callback = function(value)
            config.MaxDistance = value
        end
    })
end

__ObscuraFns.addESPControls(MiscESPSelf, getgenv().Esp.Self, "VelocityESPSelf")
__ObscuraFns.addESPControls(MiscESPOthers, getgenv().Esp.Others, "VelocityESPOthers")

function __ObscuraFns.getPlatformSpoofValue()
    local platform = getgenv().Spoof.Platform or "Controller"
    if platform == "Touch/Mobile" then
        platform = "Mobile"
    end

    if getgenv().Spoof.KeyboardOverrideEnabled and getgenv().Spoof.KeyboardOverrideActive then
        return "Keyboard"
    end

    if platform == "Controller"
        and getgenv().Spoof.AutoSwitchToKeyboardWhileTyping
        and not UserInputService.TouchEnabled
        and UserInputService:GetFocusedTextBox() then
        platform = "Keyboard"
    end

    return platform
end

local lastSentPlatform
local lastPlatformRemote
local lastPlatformRemoteAt = -math.huge
local PLATFORM_REMOTE_MIN_GAP = 0.6

function __ObscuraFns.syncPlatformRemote(force, observedMismatch)
    local platform = __ObscuraFns.getPlatformSpoofValue()
    local remote = ReplicatedStorage:FindFirstChild("Platform")
    local now = os.clock()
    if not remote then return false end
    local needsSend = force == true
        or platform ~= lastSentPlatform
        or remote ~= lastPlatformRemote
        or (observedMismatch and now - lastPlatformRemoteAt >= PLATFORM_REMOTE_MIN_GAP)
    if not needsSend then return false end

    local ok = pcall(function() remote:FireServer(platform) end)
    if ok then
        lastSentPlatform = platform
        lastPlatformRemote = remote
        lastPlatformRemoteAt = now
    end
    return ok
end

function __ObscuraFns.applyPlatformSpoof(force)
    local platform = __ObscuraFns.getPlatformSpoofValue()
    local observedMismatch = LocalPlayer:GetAttribute("Platform") ~= platform
    if observedMismatch then
        pcall(function() LocalPlayer:SetAttribute("Platform", platform) end)
    end
    __ObscuraFns.syncPlatformRemote(force, observedMismatch)
    __ObscuraFns.applyCursor()
    if __ObscuraFns.consoleGui then
        local visible = platform == "Controller"
        if __ObscuraFns.consoleGui.Enabled ~= visible then
            __ObscuraFns.consoleGui.Enabled = visible
        end
    end
    if __ObscuraFns.refreshModePrompt then
        __ObscuraFns.refreshModePrompt()
    end
end

function __ObscuraFns.forcePlatformSpoofBurst()
    __ObscuraFns.applyPlatformSpoof(true)
end

local SLOT_TO_KEYCODE = {
    ["1"] = Enum.KeyCode.ButtonL1,
    ["2"] = Enum.KeyCode.ButtonL2,
    ["3"] = Enum.KeyCode.ButtonR1,
    ["4"] = Enum.KeyCode.ButtonR2,
    ["LB"] = Enum.KeyCode.ButtonL1,
    ["LT"] = Enum.KeyCode.ButtonL2,
    ["RB"] = Enum.KeyCode.ButtonR1,
    ["RT"] = Enum.KeyCode.ButtonR2,
    ["X"] = Enum.KeyCode.ButtonX,
    ["A"] = Enum.KeyCode.ButtonA,
    ["Y"] = Enum.KeyCode.ButtonY,
    ["B"] = Enum.KeyCode.ButtonB,
}

local FALLBACK_ICONS = {
    ["1"] = "rbxasset://textures/ui/Controls/XboxController/ButtonLB@3x.png",
    ["2"] = "rbxasset://textures/ui/Controls/XboxController/ButtonLT@3x.png",
    ["3"] = "rbxasset://textures/ui/Controls/XboxController/ButtonRB@3x.png",
    ["4"] = "rbxasset://textures/ui/Controls/XboxController/ButtonRT@3x.png",
    ["LB"] = "rbxasset://textures/ui/Controls/XboxController/ButtonLB@3x.png",
    ["LT"] = "rbxasset://textures/ui/Controls/XboxController/ButtonLT@3x.png",
    ["RB"] = "rbxasset://textures/ui/Controls/XboxController/ButtonRB@3x.png",
    ["RT"] = "rbxasset://textures/ui/Controls/XboxController/ButtonRT@3x.png",
    ["X"] = "rbxasset://textures/ui/Controls/XboxController/ButtonX@3x.png",
    ["A"] = "rbxasset://textures/ui/Controls/XboxController/ButtonA@3x.png",
    ["Y"] = "rbxasset://textures/ui/Controls/XboxController/ButtonY@3x.png",
    ["B"] = "rbxasset://textures/ui/Controls/XboxController/ButtonB@3x.png",
}

local ACTION_TO_KEY = {
    Block = "X",
    Jump = "A",
    Dodge = "Y",
    Punch = "B",
}

local controllerIconCache = {}
function __ObscuraFns.getControllerIcon(key)
    local cached = controllerIconCache[key]
    if cached then return cached end
    local keyCode = SLOT_TO_KEYCODE[key]
    if keyCode then
        local success, image = pcall(function()
            return UserInputService:GetImageForKeyCode(keyCode)
        end)
        if success and type(image) == "string" and image ~= "" then
            controllerIconCache[key] = image
            return image
        end
    end
    local fallback = FALLBACK_ICONS[key]
    if fallback then controllerIconCache[key] = fallback end
    return fallback
end

function __ObscuraFns.isControllerSpoofActive()
    return __ObscuraFns.getPlatformSpoofValue() == "Controller"
end

do
    local gui = Instance.new("ScreenGui")
    gui.Name = "VelocityConsoleSideControls"
    __ObscuraFns.consoleGui = gui
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 10
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    table.insert(Runtime.cleanup, function() safeDestroy(gui) end)

    local function addButton(action, key, right, y)
        local holder = Instance.new("Frame")
        holder.Name = action
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.fromOffset(180, 48)
        holder.AnchorPoint = Vector2.new(right and 1 or 0, 0.5)
        holder.Position = UDim2.new(
            right and 1 or 0,
            right and -12 or 12,
            y, 0
        )
        holder.Parent = gui

        local icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Size = UDim2.fromOffset(60, 60)
        icon.Position = right
        and UDim2.new(1, -60, 0, -6)
        or UDim2.new(0, 0, 0, -6)
            icon.Image = __ObscuraFns.getControllerIcon(key)

            local buttonColors = {
                X = Color3.fromRGB(135, 130, 225),
                A = Color3.fromRGB(105, 225, 115),
                Y = Color3.fromRGB(255, 225, 105),
                B = Color3.fromRGB(235, 105, 105)
            }

            icon.ImageColor3 = buttonColors[key] or Color3.new(1, 1, 1)
            icon.Parent = holder

        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromOffset(120, 48)
        label.Position = right
            and UDim2.new(0, 0, 0, 0)
            or UDim2.new(0, 61, 0, 0)
        label.Font = Enum.Font.GothamMedium
        label.TextSize = 25
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0.35
        label.TextXAlignment = right
            and Enum.TextXAlignment.Right
            or Enum.TextXAlignment.Left
        label.Text = action
        label.Parent = holder
    end

    addButton("Block", "X", false, 0.723)
    addButton("Jump", "A", false, 0.795)
    addButton("Dodge", "Y", true, 0.723)
    addButton("Punch", "B", true, 0.795)

    gui.Enabled = __ObscuraFns.isControllerSpoofActive()

end

local trackedLocalSkillLabels = {}
local localSkillGuiConnections = {}
local trackedPlayerGui

function __ObscuraFns.getLocalSkillSlot(label)
    local slot = label.Text:match("^%s*([1-4])%s*$")
    return slot
end

local LOCAL_ACTIONS = { block = "Block", jump = "Jump", dodge = "Dodge", punch = "Punch" }
function __ObscuraFns.getLocalAction(label)
    local text = label.Text:match("^%s*(.-)%s*$")
    return LOCAL_ACTIONS[text:lower()]
end

function __ObscuraFns.isLeaderboardLabel(label)
    local ancestor = label
    while ancestor and ancestor ~= trackedPlayerGui do
        local name = ancestor.Name:lower()
        if name:find("leaderboard", 1, true)
            or name:find("playerlist", 1, true)
            or name:find("scoreboard", 1, true)
            or name:find("leader", 1, true) then
            return true
        end
        ancestor = ancestor.Parent
    end
    return false
end

function __ObscuraFns.findNearbyActionImage(label)
    local labelCenter = label.AbsolutePosition + label.AbsoluteSize / 2
    local bestImage
    local bestDistance = math.huge
    local ancestor = label.Parent

    for _ = 1, 4 do
        if not ancestor or ancestor == trackedPlayerGui then
            break
        end

        for _, child in ipairs(ancestor:GetChildren()) do
            if (child:IsA("ImageLabel") or child:IsA("ImageButton"))
                and child.Name ~= "VelocityControllerIcon"
                and child.Visible
                and child.AbsoluteSize.X > 8
                and child.AbsoluteSize.Y > 8 then
                local imageCenter = child.AbsolutePosition + child.AbsoluteSize / 2
                local offset = imageCenter - labelCenter
                local distance = offset.X * offset.X + offset.Y * offset.Y
                if distance < bestDistance then
                    bestDistance = distance
                    bestImage = child
                end
            end
        end
        ancestor = ancestor.Parent
    end

    if bestDistance <= 180 * 180 then
        return bestImage
    end
end

local originalActionImages = {}

function __ObscuraFns.updateLocalActionIcon(tracked, action)
    local image = tracked.ActionImage
    if not image or not image.Parent then
        image = __ObscuraFns.findNearbyActionImage(tracked.Label)
        tracked.ActionImage = image
    end
    if not image then
        return
    end

    if __ObscuraFns.isControllerSpoofActive() then
        if originalActionImages[image] == nil then
            originalActionImages[image] = image.Image
        end
        local desiredImage = __ObscuraFns.getControllerIcon(ACTION_TO_KEY[action])
        if desiredImage and image.Image ~= desiredImage then
            image.Image = desiredImage
        end
    else
        local originalImage = originalActionImages[image]
        if originalImage ~= nil then
            image.Image = originalImage
            originalActionImages[image] = nil
        end
    end
end

function __ObscuraFns.isLocalSkillSlotLabel(label)
    local ancestor = label
    while ancestor and ancestor ~= trackedPlayerGui do
        local name = ancestor.Name:lower()
        if name:find("leaderboard", 1, true)
            or name:find("playerlist", 1, true)
            or name:find("scoreboard", 1, true)
            or name:find("leader", 1, true) then
            return false
        end

        if name:find("skill", 1, true)
            or name:find("move", 1, true)
            or name:find("hotbar", 1, true)
            or name:find("ability", 1, true) then
            return true
        end
        ancestor = ancestor.Parent
    end
    return false
end

local LOCAL_SLOT_ICON_SIZE = UDim2.fromScale(1.3, 1.3)
local LOCAL_SLOT_ICON_POSITION = UDim2.fromScale(-0.15, -0.15)
function __ObscuraFns.setLocalSkillSlotIcon(label, slot, tracked)
    if __ObscuraFns.isControllerSpoofActive() then
        local icon = tracked.Icon
        if not icon or not icon.Parent then
            icon = Instance.new("ImageLabel")
            icon.Name = "VelocityControllerIcon"
            icon.BackgroundTransparency = 1
            icon.ScaleType = Enum.ScaleType.Fit
            icon.Parent = label
            tracked.Icon = icon
        end

        if icon.Size ~= LOCAL_SLOT_ICON_SIZE then icon.Size = LOCAL_SLOT_ICON_SIZE end
        if icon.Position ~= LOCAL_SLOT_ICON_POSITION then icon.Position = LOCAL_SLOT_ICON_POSITION end
        if icon.AnchorPoint ~= Vector2.zero then icon.AnchorPoint = Vector2.zero end
        if icon.ZIndex ~= label.ZIndex then icon.ZIndex = label.ZIndex end
        local desiredImage = __ObscuraFns.getControllerIcon(slot)
        if desiredImage and icon.Image ~= desiredImage then icon.Image = desiredImage end
        if not icon.Visible then icon.Visible = true end
        if label.TextTransparency ~= 1 then label.TextTransparency = 1 end
        if label.TextStrokeTransparency ~= 1 then label.TextStrokeTransparency = 1 end
    else
        if tracked.Icon then
            tracked.Icon.Visible = false
        end
        label.TextTransparency = tracked.TextTransparency
        label.TextStrokeTransparency = tracked.TextStrokeTransparency
    end
end

function __ObscuraFns.updateLocalSkillLabel(label, tracked)
    local action = __ObscuraFns.getLocalAction(label)
    if action then
        if tracked.Icon then
            tracked.Icon.Visible = false
        end
        label.TextTransparency = tracked.TextTransparency
        label.TextStrokeTransparency = tracked.TextStrokeTransparency
        tracked.Action = action
        __ObscuraFns.updateLocalActionIcon(tracked, action)
        return
    end

    local slot = __ObscuraFns.getLocalSkillSlot(label)
    if slot and __ObscuraFns.isLocalSkillSlotLabel(label) then
        tracked.Slot = slot
        __ObscuraFns.setLocalSkillSlotIcon(label, slot, tracked)
        return
    end

    if tracked.ActionImage then
        local originalImage = originalActionImages[tracked.ActionImage]
        if originalImage ~= nil then
            tracked.ActionImage.Image = originalImage
            originalActionImages[tracked.ActionImage] = nil
        end
        tracked.ActionImage = nil
        tracked.Action = nil
    end

    if tracked.Icon then
        tracked.Icon.Visible = false
    end
    label.TextTransparency = tracked.TextTransparency
    label.TextStrokeTransparency = tracked.TextStrokeTransparency
end

function __ObscuraFns.trackLocalSkillLabel(label)
    if trackedLocalSkillLabels[label] or not (label:IsA("TextLabel") or label:IsA("TextButton")) then
        return
    end

    local action = __ObscuraFns.getLocalAction(label)
    local slot = __ObscuraFns.getLocalSkillSlot(label)
    if __ObscuraFns.isLeaderboardLabel(label) or (not action and (not slot or not __ObscuraFns.isLocalSkillSlotLabel(label))) then
        return
    end

    local tracked = {
        Label = label,
        Action = action,
        Slot = slot,
        TextTransparency = label.TextTransparency,
        TextStrokeTransparency = label.TextStrokeTransparency,
    }
    trackedLocalSkillLabels[label] = tracked
    tracked.Connection = label:GetPropertyChangedSignal("Text"):Connect(function()
        __ObscuraFns.updateLocalSkillLabel(label, tracked)
    end)
    __ObscuraFns.updateLocalSkillLabel(label, tracked)
end

function __ObscuraFns.updateLocalSkillSlotIcons()
    for label, tracked in pairs(trackedLocalSkillLabels) do
        __ObscuraFns.updateLocalSkillLabel(label, tracked)
    end
end

local actionIconRefreshPending = false
function __ObscuraFns.scheduleLocalActionIconRefresh()
    if actionIconRefreshPending or not __ObscuraFns.isControllerSpoofActive() then
        return
    end
    actionIconRefreshPending = true
    local function flush()
        actionIconRefreshPending = false
        if not trackedPlayerGui or not trackedPlayerGui.Parent then return end
        for _, tracked in pairs(trackedLocalSkillLabels) do
            if tracked.Action and tracked.Label and tracked.Label.Parent then
                __ObscuraFns.updateLocalActionIcon(tracked, tracked.Action)
            end
        end
    end
    if getgenv().Performance.StabilityMode then
        task.delay(0.25, flush)
    else
        task.defer(flush)
    end
end

function __ObscuraFns.trackLocalPlayerGui(playerGui)
    if trackedPlayerGui == playerGui then
        return
    end

    for _, connection in ipairs(localSkillGuiConnections) do
        safeDisconnect(connection)
    end
    table.clear(localSkillGuiConnections)
    for label, tracked in pairs(trackedLocalSkillLabels) do
        safeDisconnect(tracked.Connection)
        trackedLocalSkillLabels[label] = nil
    end

    trackedPlayerGui = playerGui
    if not playerGui then
        return
    end

    for _, descendant in ipairs(playerGui:GetDescendants()) do
        __ObscuraFns.trackLocalSkillLabel(descendant)
    end
    table.insert(localSkillGuiConnections, playerGui.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
            task.defer(__ObscuraFns.trackLocalSkillLabel, descendant)
        elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
            __ObscuraFns.scheduleLocalActionIconRefresh()
        end
    end))
    table.insert(localSkillGuiConnections, playerGui.DescendantRemoving:Connect(function(descendant)
        local tracked = trackedLocalSkillLabels[descendant]
        if tracked then
            safeDisconnect(tracked.Connection)
            if tracked.ActionImage then
                local originalImage = originalActionImages[tracked.ActionImage]
                if originalImage ~= nil and tracked.ActionImage.Parent then
                    tracked.ActionImage.Image = originalImage
                    originalActionImages[tracked.ActionImage] = nil
                end
            end
            trackedLocalSkillLabels[descendant] = nil
        end
    end))
end

__ObscuraFns.trackLocalPlayerGui(LocalPlayer:FindFirstChild("PlayerGui"))
table.insert(MiscConnections, LocalPlayer.ChildAdded:Connect(function(child)
    if child.Name == "PlayerGui" then
        __ObscuraFns.trackLocalPlayerGui(child)
    end
end))
table.insert(MiscConnections, LocalPlayer.ChildRemoved:Connect(function(child)
    if child == trackedPlayerGui then
        __ObscuraFns.trackLocalPlayerGui(nil)
    end
end))

local oldForcePlatformSpoofBurst = __ObscuraFns.forcePlatformSpoofBurst

__ObscuraFns.forcePlatformSpoofBurst = function()
    oldForcePlatformSpoofBurst()

    __ObscuraFns.updateLocalSkillSlotIcons()
end

__ObscuraFns.forcePlatformSpoofBurst()
local platformChanged = LocalPlayer:GetAttributeChangedSignal("Platform")
if platformChanged then
    table.insert(MiscConnections, platformChanged:Connect(function()
        local wanted = __ObscuraFns.getPlatformSpoofValue()
        if LocalPlayer:GetAttribute("Platform") ~= wanted then
            __ObscuraFns.applyPlatformSpoof()
        end
    end))
end

table.insert(MiscConnections, UserInputService.TextBoxFocused:Connect(function()
    __ObscuraFns.forcePlatformSpoofBurst()
end))
table.insert(MiscConnections, UserInputService.TextBoxFocusReleased:Connect(function()
    __ObscuraFns.forcePlatformSpoofBurst()
end))

local platformResyncActive = true
function __ObscuraFns.hookPlatformOnCharacter(character)
    if not character then return end
    __ObscuraFns.forcePlatformSpoofBurst()
    for _, delaySeconds in ipairs({ 0.4, 1.5, 3.0 }) do
        task.delay(delaySeconds, function()
            if platformResyncActive and LocalPlayer.Character == character then
                __ObscuraFns.syncPlatformRemote(true, false)
            end
        end)
    end
end

if LocalPlayer.Character then
    __ObscuraFns.hookPlatformOnCharacter(LocalPlayer.Character)
end
table.insert(MiscConnections, LocalPlayer.CharacterAdded:Connect(__ObscuraFns.hookPlatformOnCharacter))

task.spawn(function()
    while platformResyncActive do
        task.wait(4.0)
        if platformResyncActive then
            __ObscuraFns.syncPlatformRemote(true, false)
        end
    end
end)
table.insert(Runtime.cleanup, function()
    platformResyncActive = false
end)

local AimbotSelectionBox
function __ObscuraFns.clearAimbotSelectionBox()
    if AimbotSelectionBox then
        safeDestroy(AimbotSelectionBox)
        AimbotSelectionBox = nil
    end
end

function __ObscuraFns.addKeyPickerTooltip(control, text)
    local textLabel = control and control.TextLabel
    local keyPickerFrame = textLabel and textLabel:FindFirstChildOfClass("Frame")
    if keyPickerFrame then
        Library:AddToolTip(text, keyPickerFrame)
    end
end

local LeftGroup1 = Tabs.Main:AddLeftGroupbox("Camera Lock-On")

LeftGroup1:AddToggle("AimbotEnabled", {
    Text = "Enabled",
    Default = false,
    Tooltip = "Tracks a selected target using the selected RMB input mode.",
    Callback = function(value)
        getgenv().AimbotSettings.Enabled = value
    end
})

LeftGroup1:AddDropdown("AimbotInputMode", {
    Values = { "Hold", "Toggle" },
    Default = getgenv().AimbotSettings.InputMode == "Toggle" and 2 or 1,
    Multi = false,
    Text = "Right Click Mode",
    Tooltip = "Hold RMB to track, or click RMB to toggle tracking.",
    Callback = function(value)
        getgenv().AimbotSettings.InputMode = value
    end
})

LeftGroup1:AddLabel("Camera Response: Adaptive (fixed)")

LeftGroup1:AddToggle("VelocityControllerR3Lock", {
    Text = "Experimental R3 Lock Toggle",
    Default = getgenv().AimbotSettings.ControllerR3Lock,
    Tooltip = "Lets controller R3 toggle Velocity's own camera lock. May conflict with ABA native controller lock-on; keep off until tested.",
    Callback = function(value) getgenv().AimbotSettings.ControllerR3Lock = value end
})

LeftGroup1:AddDropdown("VelocityCameraViewStyle", {
    Values = { "Classic", "Overhead" },
    Default = getgenv().AimbotSettings.ViewStyle == "Overhead" and 2 or 1,
    Multi = false,
    Text = "Camera Framing",
    Tooltip = "Classic preserves the current angle. Overhead adds a controlled downward pitch while locked on.",
    Callback = function(value)
        getgenv().AimbotSettings.ViewStyle = value
    end
})

LeftGroup1:AddSlider("VelocityCameraOverheadPitch", {
    Text = "Overhead Tilt",
    Default = getgenv().AimbotSettings.OverheadPitch,
    Min = 0,
    Max = 20,
    Rounding = 0,
    Suffix = " degrees",
    Tooltip = "Additional downward camera pitch in Overhead mode. Set to zero for the classic angle.",
    Callback = function(value)
        getgenv().AimbotSettings.OverheadPitch = value
    end
})

LeftGroup1:AddToggle("VelocityCameraCycleTarget", {
    Text = "Switch Target with T",
    Default = getgenv().AimbotSettings.CycleTarget,
    Tooltip = "While locked on, press T to select the next valid target inside your acquisition radius.",
    Callback = function(value)
        getgenv().AimbotSettings.CycleTarget = value
    end
})

LeftGroup1:AddToggle("VelocityDirectionalSwitch", {
    Text = "Directional Target Switching",
    Default = getgenv().AimbotSettings.DirectionalSwitch,
    Tooltip = "While locked, Y selects a target on the left and U selects a target on the right. T still switches normally.",
    Callback = function(value)
        getgenv().AimbotSettings.DirectionalSwitch = value
    end
})

LeftGroup1:AddToggle("AimbotNpc", {
    Text = "Target NPCs",
    Default = false,
    Tooltip = "Allows the aimbot to acquire NPCs as targets.",
    Callback = function(value)
        getgenv().AimbotSettings.Npc = value
    end
})

LeftGroup1:AddToggle("AimbotTeamCheck", {
    Text = "Ignore Teammates",
    Default = getgenv().AimbotSettings.Team_Check,
    Tooltip = "Prevents the aimbot from selecting players on your team.",
    Callback = function(value)
        getgenv().AimbotSettings.Team_Check = value
    end
})

LeftGroup1:AddDropdown("AimbotBone", {
    Values = { "Head", "HumanoidRootPart" },
    Default = 2,
    Multi = false,
    Text = "Aim Point",
    Tooltip = "Choose whether the aimbot aims at the head or lower torso.",
    Callback = function(value)
        getgenv().AimbotSettings.Bone = value
    end
})

LeftGroup1:AddSlider("AimbotOffsetY", {
    Text = "Aim Offset Y",
    Default = getgenv().AimbotSettings.AimOffsetY,
    Min = -4,
    Max = 4,
    Rounding = 2,
    Suffix = " studs",
    Tooltip = "Adjusts the vertical aim point. Small positive values on the character root target the lower torso.",
    Callback = function(value)
        getgenv().AimbotSettings.AimOffsetY = value
    end
})

LeftGroup1:AddSlider("AimbotCameraHeight", {
    Text = "Camera Height Offset",
    Default = getgenv().AimbotSettings.CameraHeightOffset or 0,
    Min = -2,
    Max = 4,
    Rounding = 2,
    Suffix = " studs",
    Tooltip = "Raises or lowers the camera instantly while locked on and smoothly returns when aim is released.",
    Callback = function(value)
        getgenv().AimbotSettings.CameraHeightOffset = value
    end
})

LeftGroup1:AddSlider("AimbotFOV", {
    Text = "Acquisition FOV",
    Default = getgenv().AimbotSettings.FOV,
    Min = 5,
    Max = 600,
    Rounding = 0,
    Suffix = " px",
    Tooltip = "Sets the screen radius used to acquire targets.",
    Callback = function(value)
        getgenv().AimbotSettings.FOV = value
    end
})

LeftGroup1:AddToggle("AimbotAlignCharacterYaw", {
    Text = "Perfect Facing Auto-Alignment",
    Default = getgenv().AimbotSettings.AlignCharacterYaw,
    Tooltip = "Faces your character toward the target while aiming; pauses while either Shift key is held",
    Callback = function(value)
        getgenv().AimbotSettings.AlignCharacterYaw = value
    end
})

LeftGroup1:AddToggle("AimbotShowFov", {
    Text = "Visualize FOV",
    Default = false,
    Tooltip = "Displays the target acquisition radius around the cursor.",
    Callback = function(value)
        getgenv().AimbotSettings.ShowFov = value
    end
})

LeftGroup1:AddToggle("AimbotSelectionBox", {
    Text = "Highlight Lock",
    Default = true,
    Tooltip = "Shows a selection outline around the current target.",
    Callback = function(value)
        if not value then
            __ObscuraFns.clearAimbotSelectionBox()
        end
    end
})

local LeftGroup2 = Tabs.Main:AddRightGroupbox("Auto Parry & Reactions")

local autoParrySound
local lastAutoParrySoundState = getgenv().AutoParry.Enabled
local indGui
local indLbl

local AUTO_PARRY_ENABLED_SOUNDS = {
    ["Classic / Anime Girl"] = "rbxassetid://105767502455945",
    ["Hollow Purple"] = "rbxassetid://140280722011349",
    ["Gojo Domain"] = "rbxassetid://138283818946733",
    ["Wow"] = "rbxassetid://136357088509992",
    ["Kurumi"] = "rbxassetid://101155349183317",
}
local AUTO_PARRY_SOUND_PRESETS = {
    "Classic / Anime Girl", "Hollow Purple", "Gojo Domain", "Wow", "Kurumi"
}

local function normalizeEnabledSoundPreset(preset)
    if preset == "Classic" or preset == "UwU Girl" then
        return "Classic / Anime Girl"
    end
    if AUTO_PARRY_ENABLED_SOUNDS[preset] then
        return preset
    end
    return "Classic / Anime Girl"
end
getgenv().AutoParry.SoundOnPreset = normalizeEnabledSoundPreset(getgenv().AutoParry.SoundOnPreset)

function __ObscuraFns.playAutoParryEnabledCue(preview)
    local config = getgenv().AutoParry
    if config.SoundQueue == false and not preview then return false end
    local preset = normalizeEnabledSoundPreset(config.SoundOnPreset)
    local soundId = AUTO_PARRY_ENABLED_SOUNDS[preset]
    if not soundId then return false end

    if not autoParrySound then
        autoParrySound = Instance.new("Sound")
        autoParrySound.Name = "AutoParryEnabledSound"
        autoParrySound.Looped = false
        autoParrySound.Parent = game:GetService("SoundService")
    end

    local ok = pcall(function()
        autoParrySound:Stop()
        autoParrySound.Volume = clamp(tonumber(config.SoundVolume) or 0.9, 0, 2)
        autoParrySound.SoundId = soundId
        autoParrySound:Play()
    end)
    return ok
end

function __ObscuraFns.setAutoParryEnabled(value)
    local enabled = value == true
    getgenv().AutoParry.Enabled = enabled
    if not enabled and __ObscuraFns.cancelAutoParryReaction then
        __ObscuraFns.cancelAutoParryReaction(true)
    end
    if lastAutoParrySoundState == enabled then
        return
    end
    lastAutoParrySoundState = enabled
    if __ObscuraFns.setupAutoParryCharacter and LocalPlayer.Character then
        __ObscuraFns.setupAutoParryCharacter(LocalPlayer.Character)
    end
    if enabled then
        __ObscuraFns.playAutoParryEnabledCue()
    end
end

function __ObscuraFns.refreshIndicator()
    if __ObscuraFns.isStreamproof() then
        if indLbl then
            if indLbl.Text ~= "" then indLbl.Text = "" end
            if indLbl.Visible then indLbl.Visible = false end
        end
        if indGui and indGui.Enabled then
            indGui.Enabled = false
        end
        return
    end
    if indGui and not indGui.Enabled then
        indGui.Enabled = true
    end
    local config = getgenv().AutoParry
    local label = getgenv().__AutoParryIndicatorLbl
    if not label then
        return
    end
    local active = config
        and config.Enabled == true
        and config.Indicator
        and config.Indicator.Visible == true
    local desiredText = active and "A" or ""
    if label.Text ~= desiredText then label.Text = desiredText end
    if label.Visible ~= (active == true) then label.Visible = active == true end
end

local AUTO_PARRY_GAMEPAD_BUTTONS = {
    ["X / Square"] = Enum.KeyCode.ButtonX,
    ["A / Cross"] = Enum.KeyCode.ButtonA,
    ["B / Circle"] = Enum.KeyCode.ButtonB,
    ["Y / Triangle"] = Enum.KeyCode.ButtonY,
    ["LB / L1"] = Enum.KeyCode.ButtonL1,
    ["LT / L2"] = Enum.KeyCode.ButtonL2,
    ["RB / R1"] = Enum.KeyCode.ButtonR1,
    ["RT / R2"] = Enum.KeyCode.ButtonR2,
    ["L3"] = Enum.KeyCode.ButtonL3,
    ["R3"] = Enum.KeyCode.ButtonR3,
    ["D-Pad Up"] = Enum.KeyCode.DPadUp,
    ["D-Pad Down"] = Enum.KeyCode.DPadDown,
    ["D-Pad Left"] = Enum.KeyCode.DPadLeft,
    ["D-Pad Right"] = Enum.KeyCode.DPadRight,
}
local AUTO_PARRY_GAMEPAD_CHOICES = {
    "X / Square", "A / Cross", "B / Circle", "Y / Triangle",
    "LB / L1", "LT / L2", "RB / R1", "RT / R2",
    "L3", "R3", "D-Pad Up", "D-Pad Down", "D-Pad Left", "D-Pad Right"
}

local MACRO_CONTROLLER_DEFAULTS = {
    { config = getgenv().Macro.Gojo },
    { config = getgenv().Macro.GojoInfinityEndlag },
    { config = getgenv().Macro.InfinityBlue },
    { config = getgenv().Macro.Mob, enabledField = "UseControllerSupportBarrage", buttonField = "ControllerButtonBarrage" },
    { config = getgenv().Macro.Mob, enabledField = "UseControllerSupportWeakRepel", buttonField = "ControllerButtonWeakRepel" },
    { config = getgenv().Macro.Vegeta },
    { config = getgenv().Macro.Zabuza },
    { config = getgenv().Macro.Rikka },
    { config = getgenv().Macro.Stark },
    { config = getgenv().Macro.Kiri },
    { config = getgenv().Macro.Dio },
    { config = getgenv().Macro.Ryoko },
    { config = getgenv().Macro.ForceUptilt },
}
for _, binding in ipairs(MACRO_CONTROLLER_DEFAULTS) do
    local cfg = binding.config
    local enabledField = binding.enabledField or "UseControllerSupport"
    local buttonField = binding.buttonField or "ControllerButton"
    if cfg[enabledField] == nil then cfg[enabledField] = false end
    if not AUTO_PARRY_GAMEPAD_BUTTONS[cfg[buttonField]] then
        cfg[buttonField] = "D-Pad Up"
    end
end

local function addMacroControllerControls(group, cfg, id, enabledField, buttonField)
    enabledField = enabledField or "UseControllerSupport"
    buttonField = buttonField or "ControllerButton"
    group:AddToggle(id .. "ControllerSupport", {
        Text = "Use Controller Support",
        Default = cfg[enabledField] == true,
        Tooltip = "Use a real controller button for this macro. OFF keeps its keyboard hotkey.",
        Callback = function(value) cfg[enabledField] = value == true end,
    })
    group:AddDropdown(id .. "ControllerButton", {
        Text = "Controller Macro Button",
        Values = AUTO_PARRY_GAMEPAD_CHOICES,
        Default = cfg[buttonField],
        Multi = false,
        Tooltip = "Xbox / PlayStation button. If multiple macros use the same button, only the first enabled macro runs.",
        Callback = function(value) cfg[buttonField] = value end,
    })
end

local function isMacroControllerBinding(cfg, input, enabledField, buttonField)
    enabledField = enabledField or "UseControllerSupport"
    buttonField = buttonField or "ControllerButton"
    return cfg and cfg[enabledField] == true
        and AUTO_PARRY_GAMEPAD_BUTTONS[cfg[buttonField]] == input.KeyCode
end

function __ObscuraFns.isPhysicalGamepadButtonHeld(settingName)
    local selected = getgenv().AutoParry[settingName]
    local keyCode = AUTO_PARRY_GAMEPAD_BUTTONS[selected]
    if not keyCode then return false end

    for _, gamepad in ipairs(UserInputService:GetConnectedGamepads()) do
        local ok, held = pcall(function()
            return UserInputService:IsGamepadButtonDown(gamepad, keyCode)
        end)
        if ok and held then return true end
    end
    return false
end

function __ObscuraFns.isAutoParryGuardHeld()
    return UserInputService:IsKeyDown(Enum.KeyCode.F)
        or __ObscuraFns.isPhysicalGamepadButtonHeld("ControllerGuardButton")
end

function __ObscuraFns.isAutoParryJumpHeld()
    return UserInputService:IsKeyDown(Enum.KeyCode.Space)
        or __ObscuraFns.isPhysicalGamepadButtonHeld("ControllerJumpButton")
end

local AutoParryToggle = LeftGroup2:AddToggle("AutoParryEnabled", {
    Text = "Enabled",
    Default = getgenv().AutoParry.Enabled,
    Tooltip = "Automatically parries eligible damage while Block is held, within the configured range and damage limits. Use the key picker to set its toggle key.",
    Callback = function(value)
        __ObscuraFns.setAutoParryEnabled(value)
        __ObscuraFns.refreshIndicator()
    end
})

AutoParryToggle:AddKeyPicker("AutoParryKeybind", {
    Default = "LeftControl",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Keybind",
    NoUI = false,
    Callback = function(value)
        __ObscuraFns.setAutoParryEnabled(value)
        __ObscuraFns.refreshIndicator()
    end,
})
__ObscuraFns.addKeyPickerTooltip(AutoParryToggle, "Choose the key that toggles Auto Parry.")

LeftGroup2:AddToggle("AutoParryUseControllerSupport", {
    Text = "Use Controller Support",
    Default = getgenv().AutoParry.UseControllerSupport == true,
    Tooltip = "When enabled with a physical controller, attempts a B/Circle punch for valid Auto Parry M1 follow-ups. Falls back to normal M1 if unavailable.",
    Callback = function(value)
        getgenv().AutoParry.UseControllerSupport = value
    end,
})

LeftGroup2:AddDropdown("AutoParryControllerFollowUpMode", {
    Text = "Controller Follow-up",
    Values = { "Remote M1", "Guard Only (diagnostic)" },
    Default = getgenv().AutoParry.ControllerFollowUpMode or "Remote M1",
    Multi = false,
    Tooltip = "Remote M1 submits one game attack request. Guard Only disables the automatic counter to isolate any repeating-input issue. Neither injects mouse or B key presses.",
    Callback = function(value)
        getgenv().AutoParry.ControllerFollowUpMode = value
    end,
})

LeftGroup2:AddDropdown("AutoParryControllerGuard", {
    Text = "Controller Guard Button",
    Values = AUTO_PARRY_GAMEPAD_CHOICES,
    Default = getgenv().AutoParry.ControllerGuardButton,
    Multi = false,
    Tooltip = "Physical Xbox / PS4 / PS5 button for hold-to-guard detection.",
    Callback = function(value) getgenv().AutoParry.ControllerGuardButton = value end,
})
LeftGroup2:AddDropdown("AutoParryControllerJump", {
    Text = "Controller Jump Button",
    Values = AUTO_PARRY_GAMEPAD_CHOICES,
    Default = getgenv().AutoParry.ControllerJumpButton,
    Multi = false,
    Tooltip = "Physical controller jump button for Auto Parry recovery.",
    Callback = function(value) getgenv().AutoParry.ControllerJumpButton = value end,
})
LeftGroup2:AddToggle("AutoParryControllerToggleEnabled", {
    Text = "Controller Toggle Enabled",
    Default = getgenv().AutoParry.ControllerToggleEnabled,
    Tooltip = "Allow a physical controller button to toggle Auto Parry.",
    Callback = function(value) getgenv().AutoParry.ControllerToggleEnabled = value end,
})
LeftGroup2:AddDropdown("AutoParryControllerToggleButton", {
    Text = "Controller Toggle Button",
    Values = AUTO_PARRY_GAMEPAD_CHOICES,
    Default = getgenv().AutoParry.ControllerToggleButton,
    Multi = false,
    Tooltip = "Button used to switch Auto Parry on or off, default D-Pad Down.",
    Callback = function(value) getgenv().AutoParry.ControllerToggleButton = value end,
})

local lastControllerParryToggleAt = -math.huge
registerConnection(UserInputService.InputBegan:Connect(function(input, processed)
    if processed or not input.UserInputType.Name:match("^Gamepad") then return end
    local config = getgenv().AutoParry
    if not config.ControllerToggleEnabled then return end
    local toggleButton = AUTO_PARRY_GAMEPAD_BUTTONS[config.ControllerToggleButton]
    if not toggleButton or input.KeyCode ~= toggleButton then return end
    local now = os.clock()
    if now - lastControllerParryToggleAt < 0.25 then return end
    lastControllerParryToggleAt = now
    local nextValue = not config.Enabled

    if Toggles and Toggles.AutoParryEnabled then
        Toggles.AutoParryEnabled:SetValue(nextValue)
    else
        __ObscuraFns.setAutoParryEnabled(nextValue)
        __ObscuraFns.refreshIndicator()
    end
end))

LeftGroup2:AddToggle("AutoParryIndicator", {
    Text = "Status Indicator",
    Default = getgenv().AutoParry.Indicator.Visible,
    Tooltip = "Shows or hides the on-screen Auto Parry status indicator.",
    Callback = function(value)
        getgenv().AutoParry.Indicator.Visible = value
        __ObscuraFns.refreshIndicator()
    end
})

LeftGroup2:AddToggle("AutoParrySoundQueue", {
    Text = "Enabled Sound Queue",
    Default = getgenv().AutoParry.SoundQueue ~= false,
    Tooltip = "Play the chosen sound only when Auto Parry is enabled (turning it off is silent).",
    Callback = function(value)
        getgenv().AutoParry.SoundQueue = value
    end
})

LeftGroup2:AddDropdown("AutoParrySoundOnPreset", {
    Text = "Enabled Sound",
    Values = AUTO_PARRY_SOUND_PRESETS,
    Default = getgenv().AutoParry.SoundOnPreset,
    Multi = false,
    Tooltip = "Choose the sound for enabling Auto Parry. Roblox audio permissions may affect playback.",
    Callback = function(value)
        getgenv().AutoParry.SoundOnPreset = normalizeEnabledSoundPreset(value)
    end,
})

LeftGroup2:AddSlider("AutoParrySoundVolume", {
    Text = "Sound Volume",
    Default = getgenv().AutoParry.SoundVolume,
    Min = 0,
    Max = 2,
    Rounding = 2,
    Tooltip = "Adjust the local enabled-cue volume.",
    Callback = function(value) getgenv().AutoParry.SoundVolume = value end,
})

LeftGroup2:AddButton({
    Text = "Preview Enabled Sound",
    Tooltip = "Test the chosen sound without turning Auto Parry on.",
    Func = function() __ObscuraFns.playAutoParryEnabledCue(true) end,
})

LeftGroup2:AddSlider("AutoParryRange", {
    Text = "Detection Range",
    Default = getgenv().AutoParry.Range,
    Min = 0,
    Max = 50,
    Rounding = 1,
    Suffix = " studs",
    Tooltip = "Sets the maximum distance for Auto Parry target detection.",
    Callback = function(value)
        getgenv().AutoParry.Range = value
    end
})

LeftGroup2:AddSlider("AutoParryMinDMG", {
    Text = "Min Trigger Damage",
    Default = getgenv().AutoParry.MinDMG,
    Min = 0,
    Max = 5,
    Rounding = 10,
    Tooltip = "Damage below this amount will not trigger Auto Parry.",
    Callback = function(value)
        getgenv().AutoParry.MinDMG = value
    end
})

LeftGroup2:AddSlider("AutoParryMaxDMG", {
    Text = "Max Trigger Damage",
    Default = getgenv().AutoParry.MaxDMG,
    Min = 0,
    Max = 100,
    Rounding = 10,
    Tooltip = "Damage above this amount will not trigger Auto Parry.",
    Callback = function(value)
        getgenv().AutoParry.MaxDMG = value
    end
})

LeftGroup2:AddLabel("Activation & Filtering")

LeftGroup2:AddToggle("AutoParryBlockImpactCues", {
    Text = "Block-Impact Counter (beta)",
    Default = getgenv().AutoParry.BlockImpactCues ~= false,
    Tooltip = "Also react to recognized block-impact cues on your character even when HP does not change. Game-specific effects may be undetectable.",
    Callback = function(value)
        getgenv().AutoParry.BlockImpactCues = value
        if __ObscuraFns.setupAutoParryCharacter and LocalPlayer.Character then
            __ObscuraFns.setupAutoParryCharacter(LocalPlayer.Character)
        end
    end,
})
LeftGroup2:AddDropdown("AutoParryReactionSource", {
    Text = "Reaction Evidence",
    Values = { "Hybrid", "Block Impact Only", "Damage Only" },
    Default = getgenv().AutoParry.ReactionSource or "Hybrid",
    Multi = false,
    Tooltip = "Block Impact Only avoids counters after ordinary HP loss. Hybrid also accepts damage while guarding. Impact cues depend on game audio/effects.",
    Callback = function(value) getgenv().AutoParry.ReactionSource = value end,
})
LeftGroup2:AddToggle("AutoParryRequireBlock", {
    Text = "Manual Guard Requirement",
    Default = getgenv().AutoParry.RequireBlockHeld,
    Tooltip = "Only react while the block key is held.",
    Callback = function(value) getgenv().AutoParry.RequireBlockHeld = value end
})

LeftGroup2:AddToggle("AutoParryRequireTarget", {
    Text = "Proximity Verification",
    Default = getgenv().AutoParry.RequireNearbyTarget,
    Tooltip = "Skip reactions when no eligible target is inside detection range.",
    Callback = function(value) getgenv().AutoParry.RequireNearbyTarget = value end
})

LeftGroup2:AddToggle("AutoParryIgnoreTeam", {
    Text = "Ignore Teammates",
    Default = getgenv().AutoParry.IgnoreTeammates,
    Tooltip = "Do not select teammates as nearby targets.",
    Callback = function(value) getgenv().AutoParry.IgnoreTeammates = value end
})

LeftGroup2:AddToggle("AutoParryGroundOnly", {
    Text = "Grounded Activation Only",
    Default = getgenv().AutoParry.GroundOnly,
    Tooltip = "Do not trigger while jumping or falling.",
    Callback = function(value) getgenv().AutoParry.GroundOnly = value end
})

LeftGroup2:AddDropdown("AutoParryTargetType", {
    Values = { "Both", "Players", "NPCs" },
    Default = getgenv().AutoParry.TargetType,
    Multi = false,
    Text = "Eligible Targets",
    Tooltip = "Choose which characters count as nearby targets.",
    Callback = function(value) getgenv().AutoParry.TargetType = value end
})

LeftGroup2:AddLabel("Reaction Timing")

LeftGroup2:AddSlider("AutoParryCooldown", {
    Text = "Reaction Cooldown",
    Default = getgenv().AutoParry.TriggerCooldown,
    Min = 0,
    Max = 1.5,
    Rounding = 2,
    Suffix = " sec",
    Tooltip = "Prevents repeated parry sequences from rapidly triggering.",
    Callback = function(value) getgenv().AutoParry.TriggerCooldown = value end
})
LeftGroup2:AddDropdown("VelocityParryFollowUp", {
    Values = { "M1", "Grounded M1", "Guard Only" },
    Default = getgenv().AutoParry.FollowUp == "Guard Only" and 3
        or getgenv().AutoParry.FollowUp == "Grounded M1" and 2 or 1,
    Multi = false,
    Text = "Reaction Follow-Up",
    Tooltip = "M1 auto-downslams in air without Space; Grounded M1 disables airborne follow-ups.",
    Callback = function(value) getgenv().AutoParry.FollowUp = value end
})
LeftGroup2:AddDropdown("VelocityParrySpacePolicy", {
    Values = { "Physical", "Downslam" },
    Default = getgenv().AutoParry.SpacePolicy == "Downslam" and 2 or 1,
    Multi = false,
    Text = "Aerial Input Policy",
    Tooltip = "Physical preserves held Space; airborne without Space auto-downslams. Downslam forces downslam for all aerial follow-ups.",
    Callback = function(value) getgenv().AutoParry.SpacePolicy = value end
})
LeftGroup2:AddSlider("VelocityParryReleaseDelay", {
    Text = "Release Timing", Default = getgenv().AutoParry.ReleaseDelay,
    Min = 0, Max = 0.1, Rounding = 3, Suffix = "s",
    Callback = function(value) getgenv().AutoParry.ReleaseDelay = value end
})
LeftGroup2:AddSlider("VelocityParryRecoveryDelay", {
    Text = "Recovery Timing", Default = getgenv().AutoParry.RecoveryDelay,
    Min = 0, Max = 0.2, Rounding = 3, Suffix = "s",
    Callback = function(value) getgenv().AutoParry.RecoveryDelay = value end
})

local LeftGroup3 = Tabs.Movement:AddLeftGroupbox("Jump & Movement")

local ForceJumpToggle = LeftGroup3:AddToggle("ForceJumpEnabled", {
    Text = "Enabled",
    Default = getgenv().Force_Jump.Enabled,
    Tooltip = "Enables repeated jump pulses for the configured burst after the assigned key is pressed.",
    Callback = function(value)
        getgenv().Force_Jump.Enabled = value
    end
})

ForceJumpToggle:AddKeyPicker("ForceJumpKey", {
    Default = getgenv().Force_Jump.Key,
    SyncToggleState = true,
    Mode = "Hold",
    Text = "Keybind",
    NoUI = false,
    ChangedCallback = function(newKey)
        if typeof(newKey) == "EnumItem" then
            getgenv().Force_Jump.Key = newKey
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(ForceJumpToggle, "Choose the key to hold for the Force Jump burst.")

LeftGroup3:AddSlider("ForceJumpUpward", {
    Text = "Lift Force",
    Default = getgenv().Force_Jump.Upward,
    Min = 30,
    Max = 35,
    Rounding = 10,
    Tooltip = "Sets the upward velocity applied during each jump pulse.",
    Callback = function(value)
        getgenv().Force_Jump.Upward = value
    end
})

LeftGroup3:AddSlider("ForceJumpInterval", {
    Text = "Pulse Rate",
    Default = getgenv().Force_Jump.Interval,
    Min = 0.001,
    Max = 0.01,
    Rounding = 4,
    Tooltip = "Sets the delay between jump pulses.",
    Callback = function(value)
        getgenv().Force_Jump.Interval = value
    end
})

LeftGroup3:AddSlider("ForceJumpDuration", {
    Text = "Burst Length",
    Default = getgenv().Force_Jump.Duration,
    Min = 0.05,
    Max = 0.3,
    Rounding = 3,
    Tooltip = "Sets how long the jump pulses continue after pressing the key.",
    Callback = function(value)
        getgenv().Force_Jump.Duration = value
    end
})

local RightGroup1 = Tabs.Movement:AddRightGroupbox("Target Positioning")

RightGroup1:AddToggle("AttachToBackEnabled", {
    Text = "Enabled",
    Default = NewAttachConfig.Enabled,
    Tooltip = "Enables the attach-to-back feature; use the latch key to attach or release.",
    Callback = function(value)
        NewAttachConfig.Enabled = value
        if not value then __ObscuraFns.cleanupAttach() end
    end
})

local HeadrideKeyLabel = RightGroup1:AddLabel("Headride Key")
HeadrideKeyLabel:AddKeyPicker("HeadrideLatchKey", {
    Default = typeof(NewAttachConfig.AttachKey) == "EnumItem" and NewAttachConfig.AttachKey.Name or "X",
    Text = "Latch / Release", Mode = "Toggle", NoUI = true, SyncToggleState = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" and key ~= NewAttachConfig.AttachKey then
            NewAttachConfig.AttachKey = key
            __ObscuraFns.cleanupAttach()
        end
    end
})

RightGroup1:AddDropdown("HeadrideInputMode", {
    Values = { "Toggle", "Hold" },
    Default = NewAttachConfig.InputMode,
    Multi = false,
    Text = "Headride Key Mode",
    Tooltip = "Toggle: press X to attach or detach. Hold: release X to detach.",
    Callback = function(value)
        if value ~= NewAttachConfig.InputMode then
            NewAttachConfig.InputMode = value
            __ObscuraFns.cleanupAttach()
        end
    end
})

RightGroup1:AddToggle("AttachNPC", {
    Text = "Include NPCs",
    Default = NewAttachConfig.NPC,
    Tooltip = "Allows the latch key to select NPCs as targets.",
    Callback = function(value)
        NewAttachConfig.NPC = value
    end
})

RightGroup1:AddToggle("AttachIgnoreTeammates", {
    Text = "Ignore Teammates",
    Default = NewAttachConfig.IgnoreTeammates == true,
    Tooltip = "Excludes teammates when selecting a player target.",
    Callback = function(value)
        NewAttachConfig.IgnoreTeammates = value
    end
})

RightGroup1:AddDropdown("AttachBone", {
    Values = { "HumanoidRootPart", "Head" },
    Default = NewAttachConfig.Bone == "Head" and 2 or 1,
    Multi = false,
    Text = "Latch Point",
    Tooltip = "Choose the target body part used to position the attachment.",
    Callback = function(value)
        NewAttachConfig.Bone = value
    end
})

RightGroup1:AddSlider("AttachMaxDist", {
    Text = "Latch Range",
    Default = NewAttachConfig.MaxAttachDistance,
    Min = 5,
    Max = 10000,
    Rounding = 0,
    Suffix = " studs",
    Tooltip = "Sets the maximum distance at which a target can be latched.",
    Callback = function(value)
        NewAttachConfig.MaxAttachDistance = value
    end
})

RightGroup1:AddSlider("AttachHeight", {
    Text = "Vertical Offset",
    Default = NewAttachConfig.Offset.Height,
    Min = 3,
    Max = 6,
    Rounding = 2,
    Tooltip = "Adjusts how high above the target the attachment places you.",
    Callback = function(value)
        NewAttachConfig.Offset.Height = value
    end
})

RightGroup1:AddSlider("AttachSide", {
    Text = "Lateral Offset",
    Default = NewAttachConfig.Offset.Side,
    Min = -2,
    Max = 2,
    Rounding = 2,
    Tooltip = "Moves the attachment left or right relative to the target.",
    Callback = function(value)
        NewAttachConfig.Offset.Side = value
    end
})

RightGroup1:AddSlider("AttachBack", {
    Text = "Depth Offset",
    Default = NewAttachConfig.Offset.Back,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Tooltip = "Adjusts the distance behind the target where you are positioned.",
    Callback = function(value)
        NewAttachConfig.Offset.Back = value
    end
})

RightGroup1:AddLabel("Toggle: press X twice. Hold: release X to detach.", true)

local HeadrideV2Group = Tabs.Movement:AddLeftGroupbox("Headride • Response")
HeadrideV2Group:AddToggle("HeadrideV2Enabled", {
    Text = "Enhanced Tracking", Default = NewAttachConfig.V2.Enabled,
    Tooltip = "Velocity prediction and adaptive smoothing. Disable for original behavior.",
    Callback = function(value) NewAttachConfig.V2.Enabled = value end
})
HeadrideV2Group:AddToggle("HeadrideV2Adaptive", {
    Text = "Adaptive Aerial Response", Default = NewAttachConfig.V2.AdaptiveTracking,
    Tooltip = "Respond faster when the target suddenly moves vertically or is launched.",
    Callback = function(value) NewAttachConfig.V2.AdaptiveTracking = value end
})
HeadrideV2Group:AddToggle("HeadrideStablePrediction", {
    Text = "Stabilize Sudden Reversals", Default = NewAttachConfig.V2.StablePrediction,
    Tooltip = "Filters noisy velocity lead while keeping fast changes responsive. Disable for the original prediction.",
    Callback = function(value) NewAttachConfig.V2.StablePrediction = value end
})
HeadrideV2Group:AddSlider("HeadrideV2Lead", {
    Text = "Movement Prediction", Default = NewAttachConfig.V2.Prediction,
    Min = 0, Max = 0.15, Rounding = 3, Suffix = " s",
    Tooltip = "Short velocity lead; zero disables prediction.",
    Callback = function(value) NewAttachConfig.V2.Prediction = value end
})
HeadrideV2Group:AddSlider("HeadrideV2Response", {
    Text = "Tracking Response", Default = NewAttachConfig.V2.Smoothing,
    Min = 0.1, Max = 1, Rounding = 2,
    Tooltip = "Higher means faster tracking; 1 is immediate.",
    Callback = function(value) NewAttachConfig.V2.Smoothing = value end
})
HeadrideV2Group:AddSlider("HeadrideV2Damping", {
    Text = "Momentum Retention", Default = NewAttachConfig.V2.VelocityDamping,
    Min = 0, Max = 1, Rounding = 2,
    Tooltip = "Higher retains more momentum; original setting is 0.35.",
    Callback = function(value) NewAttachConfig.V2.VelocityDamping = value end
})
HeadrideV2Group:AddSlider("HeadrideV2Recovery", {
    Text = "Auto Detach Distance", Default = NewAttachConfig.V2.MaxRecoveryDistance,
    Min = 10, Max = 250, Rounding = 0, Suffix = " studs",
    Tooltip = "Detach when the target exceeds this distance beyond the grace period.",
    Callback = function(value) NewAttachConfig.V2.MaxRecoveryDistance = value end
})
HeadrideV2Group:AddSlider("VelocityRideRecoveryGrace", {
    Text = "Launch Recovery Grace", Default = NewAttachConfig.V2.RecoveryGrace,
    Min = 0, Max = 0.5, Rounding = 2, Suffix = " s",
    Tooltip = "Wait briefly before detaching after a sudden launch.",
    Callback = function(value) NewAttachConfig.V2.RecoveryGrace = value end
})
HeadrideV2Group:AddDropdown("VelocityRidePhysics", {
    Values = { "Classic", "Constraint" },
    Default = NewAttachConfig.V2.PhysicsMode == "Constraint" and 2 or 1, Multi = false,
    Text = "Positioning Physics",
    Tooltip = "Classic preserves existing movement. Constraint is an experimental AlignPosition alternative.",
    Callback = function(value) NewAttachConfig.V2.PhysicsMode = value end
})
HeadrideV2Group:AddToggle("VelocityRideBehind", {
    Text = "Position Behind Target", Default = NewAttachConfig.V2.BehindTarget,
    Tooltip = "Use the target's back-facing direction for the depth offset.",
    Callback = function(value) NewAttachConfig.V2.BehindTarget = value end
})
HeadrideV2Group:AddToggle("UWUHeadrideSnapDash", {
    Text = "Re-anchor After Target Dash", Default = NewAttachConfig.V2.SnapOnDash,
    Tooltip = "Reacquires the target position after a sharp dash, using the existing active latch update; no added loop.",
    Callback = function(value) NewAttachConfig.V2.SnapOnDash = value end
})
HeadrideV2Group:AddSlider("UWUHeadrideSnapThreshold", {
    Text = "Dash Re-anchor Distance", Default = NewAttachConfig.V2.SnapThreshold,
    Min = 3, Max = 40, Rounding = 0, Suffix = " studs",
    Callback = function(value) NewAttachConfig.V2.SnapThreshold = value end
})
HeadrideV2Group:AddSlider("UWUHeadrideCatchUp", {
    Text = "Catch-up Distance", Default = NewAttachConfig.V2.CatchUpDistance,
    Min = 1, Max = 20, Rounding = 1, Suffix = " studs",
    Callback = function(value) NewAttachConfig.V2.CatchUpDistance = value end
})
HeadrideV2Group:AddSlider("UWUHeadrideLeadCap", {
    Text = "Max Prediction Lead", Default = NewAttachConfig.V2.MaxLead,
    Min = 0, Max = 12, Rounding = 1, Suffix = " studs",
    Callback = function(value) NewAttachConfig.V2.MaxLead = value end
})

local ObscuraDisabledKeysScripts = {}
local ObscuraASUConnections = {}
local ObscuraASUCallbacks = {}

local function releaseObscuraASU()
    for _, connection in ipairs(ObscuraASUConnections) do
        safeDisconnect(connection)
    end
    table.clear(ObscuraASUConnections)
    for script, state in pairs(ObscuraDisabledKeysScripts) do
        if script and script.Parent then
            pcall(function() script.Disabled = state end)
        end
        ObscuraDisabledKeysScripts[script] = nil
    end
    for name, item in pairs(ObscuraASUCallbacks) do
        local remote = item.remote
        if remote and remote.Parent then
            -- RemoteFunction callbacks are write-only. Reading OnClientInvoke throws.
            -- Best-effort cleanup: unbind our callback on unload. The game's
            -- own minigame LocalScript may re-register its callback afterward.
            pcall(function() remote.OnClientInvoke = nil end)
        end
        ObscuraASUCallbacks[name] = nil
    end
end

local function obscuraRegisterCheck(remoteName, fn)
    local remote = ReplicatedStorage:FindFirstChild(remoteName)
    if not remote or not remote:IsA('RemoteFunction') then return false end
    -- OnClientInvoke is a write-only callback, NOT a readable property.
    -- Never attempt to inspect or save its previous value here.
    local success = pcall(function() remote.OnClientInvoke = fn end)
    if not success then return false end
    ObscuraASUCallbacks[remoteName] = {remote = remote, wrapper = fn}
    return true
end

    local v_u_100 = {};

    local function obscuraKokushiboCheck(p101, p102)
        local v103 = p101 * 2
        local v104 = p102 * 2
        local v105 = v103 - v104
        local v_u_106 = game.ReplicatedStorage.FrenchKokushibo:Clone()
        for _, v107 in pairs(v_u_106:GetChildren()) do
            game.TweenService:Create(v107, TweenInfo.new(v105, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                ["Position"] = UDim2.new(v107.Position.X.Scale + math.random(1, 2) / 60 * (math.random(0, 1) == 0 and -1 or 1), 0, v107.Position.Y.Scale + math.random(1, 3) / 90 * (math.random(0, 1) == 0 and -1 or 1), 0)
            }):Play()
        end
        v_u_106.Parent = game.Players.LocalPlayer.PlayerGui
        local v108 = game:GetService("UserInputService")
        local v_u_109 = false
        local v_u_110 = false
        local v_u_111 = false
        local v_u_112 = tick()
        local v117 = v108.InputBegan:Connect(function(p113)
            if v_u_109 then
                return
            elseif not table.find({}, game.Players.LocalPlayer.UserId) then
                if p113.UserInputType == Enum.UserInputType.MouseButton2 or p113.KeyCode == Enum.KeyCode.DPadRight then
                    if v_u_110 then
                        v_u_111 = true
                        local v114 = v_u_100
                        local v115 = tick() - v_u_112
                        table.insert(v114, v115)
                        for _, v116 in pairs(v_u_106:GetChildren()) do
                            game.TweenService:Create(v116.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                                ["Scale"] = 1.2
                            }):Play()
                            game.TweenService:Create(v116, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                                ["ImageTransparency"] = 1
                            }):Play()
                            v116.ImageColor3 = Color3.new(0.345098, 0.847059, 1)
                        end
                        return
                    end
                    v_u_109 = true
                end
            end
        end)
        wait(v105)
        local v118 = tick()
        v_u_110 = true
        if v104 <= 0 then
            if v_u_106 then
                v_u_106:Destroy()
            end
            v117:Disconnect()
            return false
        end
        wait(v104)
        for _, v120 in pairs(v_u_106:GetChildren()) do
            game:GetService('TweenService'):Create(v120, TweenInfo.new(v104, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                ["Rotation"] = v120.Rotation + 360
            }):Play()
        end
        v_u_110 = false
        if #v_u_100 > 3 then
            local v121 = -1
            for _, v122 in pairs(v_u_100) do
                if v118 == v122 then
                    v121 = v121 + 1
                end
            end
            if v121 >= 4 then

            end
        end
        v117:Disconnect();
        v_u_111 = ((getgenv().Macro.Kokushibo.AutoCheck == true) and true) or v_u_111
        if not v_u_111 then
            for _, v124 in pairs(v_u_106:GetChildren()) do
                game.TweenService:Create(v124.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    ["Scale"] = 0.6
                }):Play()
                game.TweenService:Create(v124, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    ["ImageTransparency"] = 1
                }):Play()
            end
        end
        game.Debris:AddItem(v_u_106, 0.65)
        for _, v116 in pairs(v_u_106:GetChildren()) do
            if v116.ImageTransparency ~= 1 then
                game.TweenService:Create(v116.UIScale, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    ["Scale"] = 1.2
                }):Play()
                    game.TweenService:Create(v116, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    ["ImageTransparency"] = 1
                }):Play()
                v116.ImageColor3 = Color3.new(0.345098, 0.847059, 1)
            end
        end
        return v_u_111;
    end

    local function obscuraBlackFlashCheck(p90, p91)
        local v92 = p90 - p91
        game.TweenService:Create(workspace.CurrentCamera, TweenInfo.new(v92, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
            ["FieldOfView"] = 6
        }):Play()
        local v93 = game:GetService("UserInputService")
        local v_u_94 = false
        local v_u_95 = false
        local v_u_96 = false
        local v98 = v93.InputBegan:Connect(function(p97)
            if not v_u_94 then
                if p97.UserInputType == Enum.UserInputType.MouseButton1 or p97.KeyCode == Enum.KeyCode.ButtonB then
                    if v_u_95 then
                        v_u_96 = true
                        return
                    end
                    v_u_94 = true
                end
            end
        end)
        wait(v92)
        v_u_95 = true
        if p91 <= 0 then
            workspace.CurrentCamera.FieldOfView = 70
            task.spawn(function()
                wait(0.1)
                workspace.CurrentCamera.FieldOfView = 70
            end)
            v98:Disconnect()
            return false
        end
        game.TweenService:Create(workspace.CurrentCamera, TweenInfo.new(p91), {
            ["FieldOfView"] = 70
        }):Play()
        wait(p91)
        workspace.CurrentCamera.FieldOfView = 70
        task.spawn(function()
            wait(0.1)
            workspace.CurrentCamera.FieldOfView = 70
        end)
        v_u_95 = false
        v98:Disconnect()
        return (
            (p91 ~= 0 and ((getgenv().BlackFlash.Universal == true) and true)) or v_u_96
        ), true
    end

local function obscuraTengenCheckFactory(Child)
    return function(p4, p5, p6, p_u_7, p_u_8)
                        local _ = p4 - p5
                        local v_u_9 = Child.Ring:Clone()
                        local v_u_10 = Child.Circle:Clone()
                        v_u_9.Name = "Img"
                        v_u_10.Name = "Img"
                        local v11 = Random.new()
                        v_u_10.Position = UDim2.new(v11:NextNumber(0, 1), 0, v11:NextNumber(0, 1), 0)
                        v_u_9.Position = v_u_10.Position
                        game.Debris:AddItem(v_u_10, p4 + p5 + 0.3)
                        game.Debris:AddItem(v_u_9, p4 + p5 + 0.3)
                        v_u_10:FindFirstChild("TextLabel").Text = p6
                        v_u_10.Visible = true
                        v_u_9.Visible = true
                        v_u_10.Parent = Child
                        v_u_9.Parent = Child
                        game.TweenService:Create(v_u_9, TweenInfo.new(p4, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
                            ["Size"] = UDim2.new(0.158, 0, 0.187, 0),
                            ["Position"] = v_u_10.Position
                        }):Play()
                        local v12 = game:GetService("UserInputService")
                        local v_u_13 = false
                        local v_u_14 = false
                        local v_u_15 = false
                        local v17 = v12.InputBegan:Connect(function(p16)
                            if not v_u_13 then
                                if p16.KeyCode == p_u_7 or p16.KeyCode == p_u_8 then
                                    v_u_15 = true
                                        task.spawn(function()
                                            game.TweenService:Create(v_u_9, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
                                                ["ImageTransparency"] = 1,
                                                ["Size"] = UDim2.new(v_u_9.Size.X.Scale * 1.2, 0, v_u_9.Size.Y.Scale * 2, 0)
                                            }):Play()
                                            game.TweenService:Create(v_u_10, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
                                                ["ImageTransparency"] = 1,
                                                ["Size"] = UDim2.new(v_u_10.Size.X.Scale * 1.2, 0, v_u_10.Size.Y.Scale * 2, 0)
                                            }):Play()
                                            v_u_10:FindFirstChild("TextLabel").Text = ""
                                            return true;
                                        end)
                                    v_u_13 = true
                                    task.spawn(function()
                                        v_u_9.ImageColor3 = Color3.new(1, 0.152941, 0.152941)
                                        v_u_10.ImageColor3 = Color3.new(1, 0.152941, 0.152941)
                                        game.TweenService:Create(v_u_9, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
                                            ["ImageTransparency"] = 1,
                                            ["ImageColor3"] = Color3.new(1, 0.152941, 0.152941)
                                        }):Play()
                                        game.TweenService:Create(v_u_10, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
                                            ["ImageTransparency"] = 1
                                        }):Play()
                                        v_u_10:FindFirstChild("TextLabel").Text = ""
                                        return true;
                                    end)
                                end
                            end
                        end)
                        wait(p4)
                        v_u_14 = true
                        wait(p5)
                        v_u_14 = false
                        v17:Disconnect()
                        return ((getgenv().Macro.Tengen.AutoOsu == true) and true) or v_u_15;
                    end
end

local function obscuraInstallASUChecks()
    obscuraRegisterCheck('KokushiboCheck', obscuraKokushiboCheck)
    obscuraRegisterCheck('BlackFlashCheck', obscuraBlackFlashCheck)
end

local ObscuraTengenFrames = {}
local function obscuraHandleTengenFrame(frame)
    if not frame or frame.Name ~= 'KeysFrame' then return end
    local function disableScript(localScript)
        if localScript and localScript:IsA('LocalScript') then
            if ObscuraDisabledKeysScripts[localScript] == nil then
                ObscuraDisabledKeysScripts[localScript] = localScript.Disabled
            end
            localScript.Disabled = true
        end
    end
    if not ObscuraTengenFrames[frame] then
        ObscuraTengenFrames[frame] = obscuraTengenCheckFactory(frame)
        table.insert(ObscuraASUConnections, frame.ChildAdded:Connect(function(child)
            if child:IsA('LocalScript') then
                disableScript(child)
                obscuraRegisterCheck('OsuCheck', ObscuraTengenFrames[frame])
            end
        end))
    end
    disableScript(frame:FindFirstChild('LocalScript') or frame:WaitForChild('LocalScript', 3))
    local hud = frame.Parent
    if hud and hud.Name == 'HUD' then
        obscuraRegisterCheck('OsuCheck', ObscuraTengenFrames[frame])
    end
end

function __ObscuraFns.setCharacterCheckEnabled(remoteName, enabled)
    local map = {
        KokushiboCheck = obscuraKokushiboCheck,
        BlackFlashCheck = obscuraBlackFlashCheck,
    }
    if remoteName == 'OsuCheck' then
        local gui = LocalPlayer:FindFirstChild('PlayerGui')
        local hud = gui and gui:FindFirstChild('HUD')
        local frame = hud and hud:FindFirstChild('KeysFrame')
        if frame then
            obscuraHandleTengenFrame(frame)
            return ReplicatedStorage:FindFirstChild('OsuCheck') ~= nil
        end
        return false
    end
    local fn = map[remoteName]
    return fn and obscuraRegisterCheck(remoteName, fn) or false
end

local function obscuraWatchTengenHud(hud)
    if not hud or hud.Name ~= 'HUD' then return end
    for _, child in ipairs(hud:GetChildren()) do
        if child.Name == 'KeysFrame' then
            obscuraHandleTengenFrame(child)
        end
    end
    table.insert(ObscuraASUConnections, hud.ChildAdded:Connect(function(child)
        if child.Name == 'KeysFrame' then
            obscuraHandleTengenFrame(child)
        end
    end))
end

-- Install game callbacks only AFTER the entire menu has been built.
-- A missing game asset or handler failure must not leave Linoria half initialized.
local obscuraASUWatchersStarted = false
local function obscuraStartASUWatchers()
    if obscuraASUWatchersStarted then return end
    obscuraASUWatchersStarted = true
    obscuraInstallASUChecks()
    local gui = LocalPlayer:FindFirstChild('PlayerGui')
    if gui then
        if gui:FindFirstChild('HUD') then obscuraWatchTengenHud(gui.HUD) end
        table.insert(ObscuraASUConnections, gui.ChildAdded:Connect(obscuraWatchTengenHud))
    end
    table.insert(ObscuraASUConnections, ReplicatedStorage.ChildAdded:Connect(function(child)
        if child.Name == 'KokushiboCheck' or child.Name == 'BlackFlashCheck' then
            task.defer(function()
                pcall(obscuraInstallASUChecks)
            end)
        end
    end))
end

table.insert(Runtime.cleanup, releaseObscuraASU)

local nanamiAuto2CharacterConnection
local nanamiAuto2RespawnConnection
local nanamiAuto2Epoch = 0
local function releaseNanamiAuto2()
    nanamiAuto2Epoch += 1
    safeDisconnect(nanamiAuto2CharacterConnection)
    safeDisconnect(nanamiAuto2RespawnConnection)
    nanamiAuto2CharacterConnection = nil
    nanamiAuto2RespawnConnection = nil
end

function __ObscuraFns.setNanamiAuto2Enabled(enabled)
    releaseNanamiAuto2()
    if not enabled then return end
    local function attach(character)
        safeDisconnect(nanamiAuto2CharacterConnection)
        if not character then return end
        nanamiAuto2CharacterConnection = character.ChildAdded:Connect(function(child)
            if child.Name ~= "UsingSkill" or not child:IsA("StringValue") or child.Value ~= "7:3 Combo" then return end
            local epoch = nanamiAuto2Epoch
            task.spawn(function()
                for _ = 1, 5 do
                    if epoch ~= nanamiAuto2Epoch or not getgenv().Macro.Nanami.Auto2
                        or character ~= LocalPlayer.Character or not character.Parent then return end
                    local target = __ObscuraFns.getClosestTarget and __ObscuraFns.getClosestTarget()
                    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
                    local remote = (backpack and backpack:FindFirstChild("Input")) or character:FindFirstChild("Input")
                    local camera = Workspace.CurrentCamera
                    if not target or not remote or not remote:IsA("RemoteEvent") or not camera then return end
                    pcall(function()
                        remote:FireServer("UseMove", {
                            air = false, neutral = true,
                            campos = camera.CFrame.Position,
                            range = "2", ToolName = "7:3 Combo",
                            camdir = camera.CFrame.LookVector,
                            targ = target, teamtarg = target,
                            mousehit = Mouse.Hit,
                        })
                    end)
                    task.wait(0.1)
                end
            end)
        end)
    end
    attach(LocalPlayer.Character)
    nanamiAuto2RespawnConnection = LocalPlayer.CharacterAdded:Connect(attach)
end

local NanamiMacroGroup = Tabs.Macro:AddRightGroupbox("Nanami")
local NanamiStatusLabel = NanamiMacroGroup:AddLabel("Nanami: waiting for timing bar")
NanamiMacroGroup:AddToggle("BlackFlashNanami", {
    Text = "Black Flash",
    Default = getgenv().BlackFlash.Nanami,
    Tooltip = "Automatically clicks when Nanami's timing marker reaches the target zone.",
    Callback = function(value)
        getgenv().BlackFlash.Nanami = value
        if __ObscuraFns.updateCutterState then __ObscuraFns.updateCutterState() end
    end
})

NanamiMacroGroup:AddSlider("BlackFlashNamamiChance", {
    Text = "Nanami Success Rate",
    Default = getgenv().BlackFlash.Nanami_Hitchance,
    Min = 1,
    Max = 100,
    Rounding = 10,
    Suffix = "%",
    Tooltip = "Sets the chance that a detected Nanami timing window is acted on.",
    Callback = function(value)
        getgenv().BlackFlash.Nanami_Hitchance = value
    end
})

NanamiMacroGroup:AddSlider("NanamiTimingLeadMs", {
    Text = "Timing Lead",
    Default = getgenv().BlackFlash.Nanami_LeadMs or 0,
    Min = 0,
    Max = 70,
    Rounding = 0,
    Suffix = " ms",
    Tooltip = "Compensates for visual/input delay. Start at zero and increase only if hits consistently register late.",
    Callback = function(value)
        getgenv().BlackFlash.Nanami_LeadMs = value
    end
})
NanamiMacroGroup:AddLabel("Yuji, Todo, Geto Patched")

NanamiMacroGroup:AddToggle("ObscuraUniversalBlackFlash", {
    Text = "Universal Black Flash",
    Default = getgenv().BlackFlash.Universal,
    Tooltip = "not for nanami but other jjk chars that require a blackflash",
    Callback = function(value)
        getgenv().BlackFlash.Universal = value
        __ObscuraFns.setCharacterCheckEnabled("BlackFlashCheck", value)
    end
})

NanamiMacroGroup:AddToggle("ObscuraNanamiAuto2", {
    Text = "Auto Press 2",
    Default = getgenv().Macro.Nanami.Auto2,
    Tooltip = "Automatically triggers the 7:3 Combo follow-up when Nanami begins that skill.",
    Callback = function(value)
        getgenv().Macro.Nanami.Auto2 = value
        __ObscuraFns.setNanamiAuto2Enabled(value)
    end
})

local TengenMacroGroup = Tabs.Macro:AddRightGroupbox("Tengen")
TengenMacroGroup:AddToggle("ObscuraTengenOsu", {
    Text = "Auto Tengen Osu",
    Default = getgenv().Macro.Tengen.AutoOsu,
    Tooltip = "Handles Tengen OsuCheck when its game event fires. Requires the game RemoteFunction.",
    Callback = function(value)
        getgenv().Macro.Tengen.AutoOsu = value
        __ObscuraFns.setCharacterCheckEnabled("OsuCheck", value)
    end
})

local KokushiboMacroGroup = Tabs.Macro:AddRightGroupbox("Kokushibo")
KokushiboMacroGroup:AddToggle("ObscuraKokushiboCheck", {
    Text = "Auto Kokushibo Check",
    Default = getgenv().Macro.Kokushibo.AutoCheck,
    Tooltip = "Handles KokushiboCheck when its game event fires. Requires the game RemoteFunction.",
    Callback = function(value)
        getgenv().Macro.Kokushibo.AutoCheck = value
        __ObscuraFns.setCharacterCheckEnabled("KokushiboCheck", value)
    end
})

do
    local cfg = getgenv().Macro.Gojo
    if cfg.Mode == "Frame-Sync Infinity Blues" then cfg.Mode = "Frame-Sync Triple Blue" end
    cfg.Mode = cfg.Mode or "Triple Blue"
    cfg.BlueDelayMs = cfg.BlueDelayMs or 60
    cfg.FifthM1DelayMs = cfg.FifthM1DelayMs or 0
    cfg.QToBlueMs = cfg.QToBlueMs or 35
    cfg.OverlapMs = cfg.OverlapMs or 25
    cfg.InputHoldMs = cfg.InputHoldMs or 30
    cfg.DashRepeats = cfg.DashRepeats or 3
    cfg.FrameSyncFrames = math.clamp(tonumber(cfg.FrameSyncFrames) or 0, 0, 8)
    cfg.CancelRequested = false
    if cfg.HotkeyEnabled == nil then cfg.HotkeyEnabled = true end
    cfg.Busy = false
    local group = Tabs.Macro:AddLeftGroupbox("Gojo | Blue Techniques")
    local enabled = group:AddToggle("GojoTripleBlue", {
        Text = "Enable Gojo Techniques", Default = cfg.TripleBlue,
        Callback = function(v) cfg.TripleBlue = v end
    })
    enabled:AddKeyPicker("GojoTripleBlueKey", {
        Default = cfg.Key.Name, Mode = "Hold", Text = "Technique Hotkey",
        NoUI = false, SyncToggleState = false,
        ChangedCallback = function(k) if typeof(k) == "EnumItem" then cfg.Key = k end end
    })
    addMacroControllerControls(group, cfg, "GojoTripleBlue")
    group:AddDropdown("GojoBlueMode", {
        Text = "Technique", Values = {"Triple Blue", "Blue Dash", "Triple Blue + Fifth M1", "Frame-Sync Triple Blue"},
        Default = table.find({"Triple Blue", "Blue Dash", "Triple Blue + Fifth M1", "Frame-Sync Triple Blue"}, cfg.Mode) or 1,
        Callback = function(v) cfg.Mode = v end
    })
    group:AddSlider("GojoBlueDelay", {
        Text = "3-to-Q Delay", Default = cfg.BlueDelayMs, Min = 50, Max = 100,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.BlueDelayMs = v end
    })
    group:AddSlider("GojoFifthDelay", {
        Text = "M1-to-Blue Offset", Default = cfg.FifthM1DelayMs,
        Min = 0, Max = 80, Rounding = 0, Suffix = " ms",
        Callback = function(v) cfg.FifthM1DelayMs = v end
    })
    group:AddSlider("GojoQToBlue", {
        Text = "Q-to-Second-Blue", Default = cfg.QToBlueMs,
        Min = 0, Max = 120, Rounding = 0, Suffix = " ms",
        Callback = function(v) cfg.QToBlueMs = v end
    })
    group:AddSlider("GojoInputHold", {
        Text = "Input Hold", Default = cfg.InputHoldMs,
        Min = 10, Max = 80, Rounding = 0, Suffix = " ms",
        Callback = function(v) cfg.InputHoldMs = v end
    })
    group:AddSlider("GojoOverlap", {
        Text = "M1 + Blue Overlap", Default = cfg.OverlapMs,
        Min = 0, Max = 80, Rounding = 0, Suffix = " ms",
        Callback = function(v) cfg.OverlapMs = v end
    })
    group:AddSlider("GojoDashRepeats", {
        Text = "Blue Dash Repeats", Default = cfg.DashRepeats,
        Min = 1, Max = 6, Rounding = 0,
        Callback = function(v) cfg.DashRepeats = v end
    })
    group:AddSlider("GojoFrameSyncFrames", {
        Text = "Q -> Blue Frame Offset", Default = cfg.FrameSyncFrames,
        Min = 0, Max = 8, Rounding = 0, Suffix = " frames",
        Tooltip = "0 sends Q and 3 in the same client frame; 1+ waits that many rendered frames. This cannot guarantee a server frame.",
        Callback = function(v) cfg.FrameSyncFrames = v end
    })
    group:AddLabel("Frame-Sync Triple: 3 > Q+3 > Q+3. Infinity Blue has its own independent controls.", true)
    group:AddLabel("After 4 manual M1s, the legacy fifth-M1 mode overlaps that hit with Blue; its timing is game-dependent.", true)
end

do
    local cfg = getgenv().Macro.GojoInfinityEndlag
    local group = Tabs.Macro:AddLeftGroupbox("Gojo | Infinity Endlag")
    local toggle = group:AddToggle("GojoInfinityEndlagEnabled", {
        Text = "Emote Infinity Endlag Macro", Default = cfg.Enabled,
        Tooltip = "Experimental Laugh emote request followed by move 4. Visual effect and remote acceptance are unverified.",
        Callback = function(v) cfg.Enabled = v end
    })
    toggle:AddKeyPicker("GojoInfinityEndlagKey", {
        Default = cfg.Key.Name, Mode = "Hold", Text = "Infinity Endlag Hotkey",
        NoUI = false, SyncToggleState = false,
        ChangedCallback = function(k) if typeof(k) == "EnumItem" then cfg.Key = k end end
    })
    addMacroControllerControls(group, cfg, "GojoInfinityEndlag")
    local modes = {"Auto", "Shared Input", "Dedicated Emote"}
    group:AddDropdown("GojoInfinityEndlagRemoteMode", {
        Text = "Emote Method", Values = modes,
        Default = table.find(modes, cfg.RemoteMode) or 1,
        Multi = false, Callback = function(v) cfg.RemoteMode = v end
    })
    group:AddSlider("GojoInfinityEndlagDelay", {
        Text = "Emote to 4 Delay", Default = cfg.DelayMs, Min = 0, Max = 250,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.DelayMs = v end
    })
    group:AddSlider("GojoInfinityEndlagHold", {
        Text = "Move 4 Hold", Default = cfg.HoldMs, Min = 10, Max = 100,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.HoldMs = v end
    })
    local status = group:AddLabel("Last attempt: " .. cfg.LastAttempt, true)
    cfg.UpdateStatus = function(message)
        cfg.LastAttempt = message
        if not Library.Unloaded then pcall(function() status:SetText("Last attempt: " .. message) end) end
    end
    table.insert(Runtime.cleanup, function()
        cfg.Busy = false
        cfg.Cancelled = true
        cfg.UpdateStatus = nil
    end)
    cfg.Cancelled = false
end

do
    local cfg = getgenv().Macro.InfinityBlue
    local group = Tabs.Macro:AddRightGroupbox("Gojo | Infinity Blue Dash Assist")
    local toggle = group:AddToggle("InfinityBlueEnabled", {
        Text = "Enable Infinity Blue", Default = cfg.Enabled,
        Callback = function(v) cfg.Enabled = v end
    })
    toggle:AddKeyPicker("InfinityBlueHotkey", {
        Default = cfg.Key.Name, Mode = "Hold", Text = "Infinity Hotkey",
        NoUI = false, SyncToggleState = false,
        ChangedCallback = function(k) if typeof(k) == "EnumItem" then cfg.Key = k end end
    })
    addMacroControllerControls(group, cfg, "InfinityBlue")
    group:AddSlider("InfinityBluePreQDelay", {
        Text = "Before Q Delay", Default = cfg.PreQDelayMs, Min = 0, Max = 150,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.PreQDelayMs = v end
    })
    group:AddSlider("InfinityBlueFrameOffset", {
        Text = "Q -> 3 Frame Offset", Default = cfg.QToBlueFrames, Min = 0, Max = 8,
        Rounding = 0, Suffix = " frames", Callback = function(v) cfg.QToBlueFrames = v end
    })
    group:AddSlider("InfinityBlueQHold", {
        Text = "Q Hold", Default = cfg.QHoldMs, Min = 0, Max = 100,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.QHoldMs = v end
    })
    group:AddSlider("InfinityBlue3Hold", {
        Text = "Second 3 Hold", Default = cfg.BlueHoldMs, Min = 0, Max = 100,
        Rounding = 0, Suffix = " ms", Callback = function(v) cfg.BlueHoldMs = v end
    })
    group:AddLabel("Press 3 yourself for Blue overlay, then Infinity hotkey: Q -> 3 -> STOP. No initial 3, no repeat.", true)
    group:AddToggle("InfinityBlueGuide", {
        Text = "Blue Follow-up Indicator",
        Default = cfg.GuideEnabled,
        Tooltip = "Uses BlueBuff, UsingBlue, and the existing ESP cooldown attribute with lightweight event listeners. Advisory only.",
        Callback = function(value)
            cfg.GuideEnabled = value
            if __ObscuraFns.refreshInfinityBlueGuide then
                __ObscuraFns.refreshInfinityBlueGuide()
            end
        end
    })
    group:AddSlider("InfinityBlueGuideWindow", {
        Text = "Indicator Window",
        Default = cfg.GuideWindow,
        Min = 1, Max = 4, Rounding = 1, Suffix = " s",
        Tooltip = "How long to analyze positioning after the Blue buff activates.",
        Callback = function(value) cfg.GuideWindow = value end
    })
    group:AddLabel("BlueBuff confirms active state; the ESP cooldown attribute is only treated as remaining time after it changes. Read-only guidance.", true)
end

local MobGroup = Tabs.Macro:AddLeftGroupbox("Mob • Combos")
local MobToggle = MobGroup:AddToggle("MobBarrage", {
    Text = "Barrage",
    Default = getgenv().Macro.Mob.Barrage,
    Tooltip = "Enables the Mob barrage sequence while its assigned key is pressed.",
    Callback = function(value)
        getgenv().Macro.Mob.Barrage = value
    end
})
MobToggle:AddKeyPicker("MobBarrageKey", {
    Default = getgenv().Macro.Mob.Key1.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Mob.Key1 = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(MobToggle, "Choose the key that triggers the Mob barrage.")
addMacroControllerControls(MobGroup, getgenv().Macro.Mob, "MobBarrage", "UseControllerSupportBarrage", "ControllerButtonBarrage")

local MobWeakRepelToggle = MobGroup:AddToggle("MobWeakRepel", {
    Text = "Weak Repel",
    Default = getgenv().Macro.Mob.WeakRepel,
    Tooltip = "Same as Barrage but uses move 1 (Weak Repel) instead of move 2.",
    Callback = function(value)
        getgenv().Macro.Mob.WeakRepel = value
    end
})
MobWeakRepelToggle:AddKeyPicker("MobWeakRepelKey", {
    Default = (getgenv().Macro.Mob.KeyWeakRepel and getgenv().Macro.Mob.KeyWeakRepel.Name) or "N",
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Mob.KeyWeakRepel = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(MobWeakRepelToggle, "Choose the key that triggers Mob Weak Repel.")
addMacroControllerControls(MobGroup, getgenv().Macro.Mob, "MobWeakRepel", "UseControllerSupportWeakRepel", "ControllerButtonWeakRepel")

local VegetaGroup = Tabs.Macro:AddLeftGroupbox("Vegeta • Combos")
local VegetaToggle = VegetaGroup:AddToggle("VegetaEvasive", {
    Text = "Evasive",
    Default = getgenv().Macro.Vegeta.Evasive,
    Tooltip = "Enables the Vegeta evasive sequence while its assigned key is pressed.",
    Callback = function(value)
        getgenv().Macro.Vegeta.Evasive = value
    end
})
VegetaToggle:AddKeyPicker("VegetaEvasiveKey", {
    Default = getgenv().Macro.Vegeta.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Vegeta.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(VegetaToggle, "Choose the key that triggers the Vegeta evasive sequence.")
addMacroControllerControls(VegetaGroup, getgenv().Macro.Vegeta, "VegetaEvasive")

local ZabuzaGroup = Tabs.Macro:AddRightGroupbox("Zabuza • Combos")
local ZabuzaToggle = ZabuzaGroup:AddToggle("ZabuzaClone", {
    Text = "Clone Head Ride",
    Default = getgenv().Macro.Zabuza.Clone,
    Tooltip = "Enables the Zabuza clone head-ride sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Zabuza.Clone = value
    end
})
ZabuzaToggle:AddKeyPicker("ZabuzaCloneKey", {
    Default = getgenv().Macro.Zabuza.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Zabuza.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(ZabuzaToggle, "Choose the key that triggers the Zabuza clone sequence.")
addMacroControllerControls(ZabuzaGroup, getgenv().Macro.Zabuza, "ZabuzaClone")
ZabuzaGroup:AddDropdown("ZabuzaCloneMode", {
    Values = { "Legit", "Blatant" },
    Default = getgenv().Macro.Zabuza.Mode or "Legit",
    Text = "Clone Mode",
    Tooltip = "Legit = jump and clone input. Blatant = ride on the clone head.",
    Callback = function(value)
        getgenv().Macro.Zabuza.Mode = value
    end
})
ZabuzaGroup:AddToggle("ZabuzaCloneJump", {
    Text = "Auto Perform Jump",
    Default = getgenv().Macro.Zabuza.Auto_Perform_Jump,
    Tooltip = "Performs the jump setup automatically before the Zabuza sequence.",
    Callback = function(value)
        getgenv().Macro.Zabuza.Auto_Perform_Jump = value
    end
})

local RikkaGroup = Tabs.Macro:AddRightGroupbox("Rikka • Combos")
local RikkaToggle = RikkaGroup:AddToggle("RikkaUptilt", {
    Text = "Uptilt",
    Default = getgenv().Macro.Rikka.Uptilt,
    Tooltip = "Enables the Rikka uptilt sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Rikka.Uptilt = value
    end
})
RikkaToggle:AddKeyPicker("RikkaUptiltKey", {
    Default = getgenv().Macro.Rikka.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Rikka.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(RikkaToggle, "Choose the key that triggers Rikka's uptilt.")
addMacroControllerControls(RikkaGroup, getgenv().Macro.Rikka, "RikkaUptilt")

local StarkGroup = Tabs.Macro:AddRightGroupbox("Stark • Combos")
local StarkToggle = StarkGroup:AddToggle("StarkUptilt", {
    Text = "Sonido Strike Uptilt",
    Default = getgenv().Macro.Stark.Uptilt,
    Tooltip = "Enables the Stark Sonido Strike and uptilt sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Stark.Uptilt = value
    end
})
StarkToggle:AddKeyPicker("StarkUptiltKey", {
    Default = getgenv().Macro.Stark.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Stark.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(StarkToggle, "Choose the key that triggers Stark's sequence.")
addMacroControllerControls(StarkGroup, getgenv().Macro.Stark, "StarkUptilt")

local KiriGroup = Tabs.Macro:AddRightGroupbox("Kiritsugu • Combos")
local KiriToggle = KiriGroup:AddToggle("KiriKnife", {
    Text = "Combat Knife",
    Default = getgenv().Macro.Kiri.Knife,
    Tooltip = "Enables the Kiritsugu Combat Knife sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Kiri.Knife = value
    end
})
KiriToggle:AddKeyPicker("KiriKnifeKey", {
    Default = getgenv().Macro.Kiri.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Kiri.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(KiriToggle, "Choose the key that triggers the Combat Knife sequence.")
addMacroControllerControls(KiriGroup, getgenv().Macro.Kiri, "KiriKnife")

local DioGroup = Tabs.Macro:AddRightGroupbox("DIO • Combos")
local DioToggle = DioGroup:AddToggle("DIOUptilt", {
    Text = "Time Shift Uptilt",
    Default = getgenv().Macro.Dio.Uptilt,
    Tooltip = "Enables the DIO Time Shift uptilt sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Dio.Uptilt = value
    end
})
DioToggle:AddKeyPicker("DIOUptiltKey", {
    Default = getgenv().Macro.Dio.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Dio.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(DioToggle, "Choose the key that triggers DIO's Time Shift sequence.")
addMacroControllerControls(DioGroup, getgenv().Macro.Dio, "DIOUptilt")

local RyokoGroup = Tabs.Macro:AddLeftGroupbox("Ryoko • Combos")
local RyokoToggle = RyokoGroup:AddToggle("RyokoEnabled", {
    Text = "Clone Launch",
    Default = getgenv().Macro.Ryoko.Enabled,
    Tooltip = "Enables the Ryoko clone-launch sequence on its assigned key.",
    Callback = function(value)
        getgenv().Macro.Ryoko.Enabled = value
    end
})
RyokoToggle:AddKeyPicker("RyokoKey", {
    Default = getgenv().Macro.Ryoko.Key.Name,
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.Ryoko.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(RyokoToggle, "Choose the key that triggers the Ryoko clone-launch sequence.")
addMacroControllerControls(RyokoGroup, getgenv().Macro.Ryoko, "RyokoLaunch")
RyokoGroup:AddLabel("Requires a perfect setup; launch timing is RNG and can be inconsistent.")

local ForceUptiltGroup = Tabs.Macro:AddLeftGroupbox("Universal • Uptilt")
local ForceUptiltToggle = ForceUptiltGroup:AddToggle("ForceUptiltEnabled", {
    Text = "Enabled",
    Default = getgenv().Macro.ForceUptilt.Enabled,
    Tooltip = "Runs the Rikka-style M1 uptilt sequence without using a character move.",
    Callback = function(value)
        getgenv().Macro.ForceUptilt.Enabled = value
    end
})
ForceUptiltToggle:AddKeyPicker("ForceUptiltKey", {
    Default = getgenv().Macro.ForceUptilt.Key.Name,
    SyncToggleState = false,
    Mode = "Toggle",
    Text = "Macro Key",
    NoUI = false,
    ChangedCallback = function(key)
        if typeof(key) == "EnumItem" then
            getgenv().Macro.ForceUptilt.Key = key
        end
    end
})
__ObscuraFns.addKeyPickerTooltip(ForceUptiltToggle, "Choose the key that triggers Force Uptilt.")
addMacroControllerControls(ForceUptiltGroup, getgenv().Macro.ForceUptilt, "ForceUptilt")
ForceUptiltGroup:AddToggle("ForceUptiltJump", {
    Text = "Add Jump",
    Default = getgenv().Macro.ForceUptilt.Jump,
    Tooltip = "Applies a jump impulse when the Force Uptilt macro is triggered.",
    Callback = function(value)
        getgenv().Macro.ForceUptilt.Jump = value
    end
})

local FovCircle = Drawing and Drawing.new("Circle")
if FovCircle then
    FovCircle.Visible = false
    FovCircle.Transparency = 1
    FovCircle.Thickness = 2
    FovCircle.Color = Color3.fromRGB(86, 114, 214)
    FovCircle.Filled = false
end

function __ObscuraFns.updateFovCircle()
    Camera = Workspace.CurrentCamera
    if not FovCircle or not Camera then
        return
    end
    if __ObscuraFns.isStreamproof() then
        FovCircle.Visible = false
        return
    end
    if getgenv().AimbotSettings.ShowFov then
        local mousePos = UserInputService:GetMouseLocation()
        FovCircle.Position = Vector2.new(mousePos.X, mousePos.Y)
        FovCircle.Radius = getgenv().AimbotSettings.FOV
        FovCircle.Visible = true
    else
        FovCircle.Visible = false
    end
end

function __ObscuraFns.getDistanceFromCursorToWorldPos(worldPos, viewCamera, cursorPosition)
    local camera = viewCamera or Workspace.CurrentCamera
    if not camera then return math.huge end
    local vector, onScreen = camera:WorldToViewportPoint(worldPos)
    if not onScreen then return math.huge end
    local mousePos = cursorPosition or UserInputService:GetMouseLocation()
    local dx, dy = vector.X - mousePos.X, vector.Y - mousePos.Y
    return dx * dx + dy * dy
end

function __ObscuraFns.isValidTarget(character)
    if not character or not character:IsA("Model") then
        return false
    end
    local humanoid = __ObscuraFns.getHumanoid(character)
    local bone = __ObscuraFns.getTargetPart(character)
    if not (humanoid and bone and humanoid.Health > 0) then
        return false
    end
    if character:FindFirstChild("NoTarg") or character:FindFirstChild("ForceUnlock") then
        return false
    end
    local torso = character:FindFirstChild("Torso")
    if torso and torso:IsA("BasePart") and torso.Transparency > 0.991 then
        return false
    end

    local owner = Players:GetPlayerFromCharacter(character)
    if owner and owner == LocalPlayer then
        return false
    end

    if owner then
        if getgenv().AimbotSettings.Team_Check and owner.Team and LocalPlayer.Team and owner.Team == LocalPlayer.Team then
            return false
        end
        return true
    end

    if getgenv().AimbotSettings.Npc then
        return true
    end

    return false
end

function __ObscuraFns.getClosestAimbotTarget(excluded)
    local minDist = math.huge
    local bestCharacter = nil
    local fov = math.max(tonumber(getgenv().AimbotSettings.FOV) or 120, 0)
    local fovSquared = fov * fov
    local viewCamera = Workspace.CurrentCamera
    if not viewCamera then return nil end
    local cursorPosition = UserInputService:GetMouseLocation()

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character ~= excluded
            and player.Character and __ObscuraFns.isValidTarget(player.Character) then
            local aimPosition = __ObscuraFns.getAimbotAimPosition(player.Character)
            if aimPosition then
                local dist = __ObscuraFns.getDistanceFromCursorToWorldPos(aimPosition, viewCamera, cursorPosition)
                if dist <= fovSquared and dist < minDist then
                    minDist = dist
                    bestCharacter = player.Character
                end
            end
        end
    end

    if getgenv().AimbotSettings.Npc then
        local live = Workspace:FindFirstChild("Live")
        if live then
            for _, npc in ipairs(live:GetChildren()) do
                if npc ~= excluded and not Players:GetPlayerFromCharacter(npc)
                    and __ObscuraFns.isValidTarget(npc) then
                    local aimPosition = __ObscuraFns.getAimbotAimPosition(npc)
                    if aimPosition then
                        local dist = __ObscuraFns.getDistanceFromCursorToWorldPos(aimPosition, viewCamera, cursorPosition)
                        if dist <= fovSquared and dist < minDist then
                            minDist = dist
                            bestCharacter = npc
                        end
                    end
                end
            end
        end
    end

    return bestCharacter
end

function __ObscuraFns.getDirectionalAimbotTarget(currentTarget, side)
    local camera = Workspace.CurrentCamera
    if not camera or not currentTarget then return nil end
    local currentPart = __ObscuraFns.getTargetPart(currentTarget)
    if not currentPart then return nil end
    local currentScreen, visible = camera:WorldToViewportPoint(currentPart.Position)
    if not visible then return nil end
    local best, bestScore
    local maxRadius = math.max(tonumber(getgenv().AimbotSettings.FOV) or 120, 0)
    local cursorPosition = UserInputService:GetMouseLocation()
    local function consider(character)
        if character == currentTarget or not __ObscuraFns.isValidTarget(character) then return end
        local position = __ObscuraFns.getAimbotAimPosition(character)
        if not position then return end
        local point, onScreen = camera:WorldToViewportPoint(position)
        if not onScreen then return end
        local dx = point.X - currentScreen.X
        if dx * side <= 8 then return end
        local cursorDist = __ObscuraFns.getDistanceFromCursorToWorldPos(position, camera, cursorPosition)
        if cursorDist > maxRadius * maxRadius then return end
        local score = math.abs(dx) + math.abs(point.Y - currentScreen.Y) * 0.5
        if not bestScore or score < bestScore then
            best, bestScore = character, score
        end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then consider(player.Character) end
    end
    if getgenv().AimbotSettings.Npc then
        local live = Workspace:FindFirstChild("Live")
        if live then
            for _, npc in ipairs(live:GetChildren()) do
                if not Players:GetPlayerFromCharacter(npc) then consider(npc) end
            end
        end
    end
    return best
end

local AimbotRenderStepName = "VelocityAimbotCamera"
local AimbotRenderStepBound = false
local FovDrawConnection = nil
local LockedAimbotTarget = nil
local AimRotationHumanoid
local AimRotationOriginalAutoRotate
local AimbotSelectionBoxTarget
local AimbotSelectionBoxPart

function __ObscuraFns.clearAimbotSelectionBoxSafely()
    if AimbotSelectionBox then
        AimbotSelectionBox:Destroy()
        AimbotSelectionBox = nil
    end
    AimbotSelectionBoxTarget = nil
    AimbotSelectionBoxPart = nil
end

function __ObscuraFns.updateAimbotSelectionBox(target, targetPart)
    if not Toggles.AimbotSelectionBox.Value or not target then
        __ObscuraFns.clearAimbotSelectionBoxSafely()
        return
    end

    if not AimbotSelectionBox then
        local template = game.StarterGui:FindFirstChild("SelectionBox", true)
        if not template then
            return
        end
        AimbotSelectionBox = template:Clone()
    end

    targetPart = targetPart or target
    if AimbotSelectionBoxTarget ~= target
        or AimbotSelectionBoxPart ~= targetPart
        or AimbotSelectionBox.Parent ~= target
        or AimbotSelectionBox.Adornee ~= targetPart
        or not AimbotSelectionBox.Enabled then
        AimbotSelectionBox.Parent = target
        AimbotSelectionBox.Adornee = targetPart
        AimbotSelectionBox.Enabled = true
        AimbotSelectionBoxTarget = target
        AimbotSelectionBoxPart = targetPart
    end
end

function __ObscuraFns.restoreAimbotCharacterRotation()
    if AimRotationHumanoid and AimRotationHumanoid.Parent and AimRotationOriginalAutoRotate ~= nil then
        AimRotationHumanoid.AutoRotate = AimRotationOriginalAutoRotate
    end
    AimRotationHumanoid = nil
    AimRotationOriginalAutoRotate = nil
end

function __ObscuraFns.alignAimbotCharacter(root, humanoid, targetPosition)
    local settings = getgenv().AimbotSettings
    if not settings.AlignCharacterYaw then
        __ObscuraFns.restoreAimbotCharacterRotation()
        return
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
        or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
        __ObscuraFns.restoreAimbotCharacterRotation()
        return
    end
    if AimRotationHumanoid ~= humanoid then
        __ObscuraFns.restoreAimbotCharacterRotation()
        AimRotationHumanoid = humanoid
        AimRotationOriginalAutoRotate = humanoid.AutoRotate
    end
    humanoid.AutoRotate = false
    local flatTarget = Vector3.new(targetPosition.X, root.Position.Y, targetPosition.Z)
    if (flatTarget - root.Position).Magnitude > 0.001 then
        root.CFrame = CFrame.lookAt(root.Position, flatTarget)
    end
end

function __ObscuraFns.startAimbot()
    if AimbotRenderStepBound then
        RunService:UnbindFromRenderStep(AimbotRenderStepName)
        AimbotRenderStepBound = false
    end

    if FovDrawConnection then
        safeDisconnect(FovDrawConnection)
        FovDrawConnection = nil
    end

    if _G.__AimbotMouseConn then
        safeDisconnect(_G.__AimbotMouseConn)
        _G.__AimbotMouseConn = nil
    end
    if _G.__AimbotMouseConn2 then
        safeDisconnect(_G.__AimbotMouseConn2)
        _G.__AimbotMouseConn2 = nil
    end
    if _G.__VelocityAimFocusConn then
        safeDisconnect(_G.__VelocityAimFocusConn)
        _G.__VelocityAimFocusConn = nil
    end
    if _G.__VelocityAimRespawnConn then
        safeDisconnect(_G.__VelocityAimRespawnConn)
        _G.__VelocityAimRespawnConn = nil
    end
    if _G.__VelocityAimTiltConn then
        safeDisconnect(_G.__VelocityAimTiltConn)
        _G.__VelocityAimTiltConn = nil
    end
    __ObscuraFns.restoreAimbotCharacterRotation()
    __ObscuraFns.clearAimbotSelectionBoxSafely()
    LockedAimbotTarget = nil

    if not getgenv().AimbotSettings.Enabled then
        LockedAimbotTarget = nil
        if FovCircle then
            FovCircle.Visible = false
        end
        return
    end

    local fovElapsed = 0
    FovDrawConnection = RunService.Heartbeat:Connect(function(dt)
        if not getgenv().AimbotSettings.ShowFov then return end
        fovElapsed += dt
        if fovElapsed >= 0.05 then
            fovElapsed = 0
            __ObscuraFns.updateFovCircle()
        end
    end)
    __ObscuraFns.updateFovCircle()

    if _G.__AimbotMouseConn then
        safeDisconnect(_G.__AimbotMouseConn)
    end
    if _G.__AimbotMouseConn2 then
        safeDisconnect(_G.__AimbotMouseConn2)
    end

    local cachedBone
    local cachedBoneName
    local lastBonePosition
    local missFrames = 0
    local acquireElapsed = 0
    local appliedCameraHeight = 0
    local maxMissFrames = 12
    local toggleAimActive = false
    local controllerAimActive = false
    local function resetAimInput()
        toggleAimActive = false
        controllerAimActive = false
        LockedAimbotTarget = nil
        cachedBone = nil
        cachedBoneName = nil
        lastBonePosition = nil
        missFrames = 0
        acquireElapsed = 0
        __ObscuraFns.clearAimbotSelectionBoxSafely()
        __ObscuraFns.restoreAimbotCharacterRotation()
    end

    _G.__AimbotMouseConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe and not (input.KeyCode == Enum.KeyCode.ButtonR3
            and getgenv().AimbotSettings.ControllerR3Lock
            and not UserInputService:GetFocusedTextBox()) then return end
        if input.KeyCode == Enum.KeyCode.ButtonR3 and getgenv().AimbotSettings.ControllerR3Lock then
            controllerAimActive = not controllerAimActive
            if controllerAimActive then
                LockedAimbotTarget = __ObscuraFns.getClosestAimbotTarget()
                cachedBone, cachedBoneName, lastBonePosition = nil, nil, nil
                missFrames, acquireElapsed = 0, 0
            elseif not toggleAimActive
                and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                resetAimInput()
            end
            return
        end
        local directionalSide = input.KeyCode == Enum.KeyCode.Y and -1
            or (input.KeyCode == Enum.KeyCode.U and 1 or nil)
        if directionalSide and getgenv().AimbotSettings.DirectionalSwitch then
            local isToggle = getgenv().AimbotSettings.InputMode == "Toggle"
            local active = controllerAimActive or (isToggle and toggleAimActive or
                (not isToggle and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)))
            if active and LockedAimbotTarget then
                local candidate = __ObscuraFns.getDirectionalAimbotTarget(LockedAimbotTarget, directionalSide)
                if candidate then
                    LockedAimbotTarget = candidate
                    cachedBone = nil
                    cachedBoneName = nil
                    lastBonePosition = nil
                    missFrames = 0
                    acquireElapsed = 0
                end
            end
            return
        end
        if input.KeyCode == Enum.KeyCode.T and getgenv().AimbotSettings.CycleTarget then
            local isToggle = getgenv().AimbotSettings.InputMode == "Toggle"
            local active = controllerAimActive or (isToggle and toggleAimActive or
                (not isToggle and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)))
            if active and LockedAimbotTarget then
                local candidate = __ObscuraFns.getClosestAimbotTarget(LockedAimbotTarget)
                if candidate then
                    LockedAimbotTarget = candidate
                    cachedBone = nil
                    cachedBoneName = nil
                    lastBonePosition = nil
                    missFrames = 0
                    acquireElapsed = 0
                end
            end
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
        if getgenv().AimbotSettings.InputMode == "Toggle" then
            toggleAimActive = not toggleAimActive
            if not toggleAimActive then
                if not controllerAimActive then resetAimInput() end
                return
            end
        end
        LockedAimbotTarget = __ObscuraFns.getClosestAimbotTarget()
        cachedBone = nil
        cachedBoneName = nil
        lastBonePosition = nil
        missFrames = 0
        acquireElapsed = 0
    end)

    _G.__AimbotMouseConn2 = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2
            and getgenv().AimbotSettings.InputMode ~= "Toggle"
            and not controllerAimActive then
            resetAimInput()
        end
    end)

    if _G.__VelocityAimFocusConn then safeDisconnect(_G.__VelocityAimFocusConn) end
    if _G.__VelocityAimRespawnConn then safeDisconnect(_G.__VelocityAimRespawnConn) end
    _G.__VelocityAimFocusConn = UserInputService.WindowFocusReleased:Connect(resetAimInput)
    _G.__VelocityAimRespawnConn = LocalPlayer.CharacterAdded:Connect(resetAimInput)

    RunService:BindToRenderStep(AimbotRenderStepName, Enum.RenderPriority.Camera.Value + 8, function(dt)
        if not getgenv().AimbotSettings.Enabled then
            return
        end

        Camera = Workspace.CurrentCamera
        if not Camera then return end
        local cameraCFrame = Camera and Camera.CFrame
        local cameraFocus = Camera and Camera.Focus
        local aimTargetPosition
        local aimBlend
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local aiming
        if getgenv().AimbotSettings.InputMode == "Toggle" then
            aiming = toggleAimActive or controllerAimActive
        else
            aiming = controllerAimActive or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        end

        local settings = getgenv().AimbotSettings
        if aiming then
            local target = LockedAimbotTarget
            if not target then
                acquireElapsed += dt
                if acquireElapsed >= 0.1 then
                    acquireElapsed = 0
                    target = __ObscuraFns.getClosestAimbotTarget()
                    LockedAimbotTarget = target
                    cachedBone = nil
                    cachedBoneName = nil
                    lastBonePosition = nil
                    missFrames = 0
                end
            else
                acquireElapsed = 0
            end

            if target then
                local boneName = settings.Bone or "HumanoidRootPart"
                if cachedBoneName ~= boneName or not cachedBone or cachedBone.Parent ~= target then
                    cachedBone = __ObscuraFns.getTargetPart(target)
                    cachedBoneName = boneName
                end

                local targetHumanoid = __ObscuraFns.getHumanoid(target)
                local targetAlive = target.Parent ~= nil
                    and targetHumanoid ~= nil
                    and targetHumanoid.Health > 0
                    and not target:FindFirstChild("ForceUnlock")
                    and not target:FindFirstChild("NoTarg")
                if targetAlive then
                    missFrames = 0
                else
                    missFrames += 1
                end

                if missFrames >= maxMissFrames then
                    LockedAimbotTarget = nil
                    cachedBone = nil
                    cachedBoneName = nil
                    lastBonePosition = nil
                    missFrames = 0
                    __ObscuraFns.clearAimbotSelectionBoxSafely()
                    __ObscuraFns.restoreAimbotCharacterRotation()
                    target = nil
                end

                if target then
                    local targetPosition
                    if cachedBone and cachedBone.Parent == target then
                        targetPosition = cachedBone.Position
                        lastBonePosition = targetPosition
                        __ObscuraFns.updateAimbotSelectionBox(target, cachedBone)
                    elseif lastBonePosition then
                        targetPosition = lastBonePosition
                    end

                    if targetPosition then
                        aimTargetPosition = __ObscuraFns.getAimPositionFromPosition(targetPosition)

                        aimBlend = true
                    else
                        __ObscuraFns.clearAimbotSelectionBoxSafely()
                        __ObscuraFns.restoreAimbotCharacterRotation()
                    end
                end
            else
                __ObscuraFns.clearAimbotSelectionBoxSafely()
                __ObscuraFns.restoreAimbotCharacterRotation()
            end
        else
            if LockedAimbotTarget then
                LockedAimbotTarget = nil
                cachedBone = nil
                cachedBoneName = nil
                lastBonePosition = nil
                missFrames = 0
                acquireElapsed = 0
                __ObscuraFns.clearAimbotSelectionBoxSafely()
                __ObscuraFns.restoreAimbotCharacterRotation()
            end
        end

        if aiming and aimTargetPosition and root and humanoid and humanoid.Health > 0 and not Attached then
            __ObscuraFns.alignAimbotCharacter(root, humanoid, aimTargetPosition)
        else
            __ObscuraFns.restoreAimbotCharacterRotation()
        end

        local cameraHeightTarget = 0

        if aiming and aimTargetPosition then
            cameraHeightTarget = math.clamp(
                tonumber(getgenv().AimbotSettings.CameraHeightOffset) or 0,
                -2, 4
            )
        end

        if Camera and cameraCFrame and aiming and aimTargetPosition then

            if Camera.CameraType == Enum.CameraType.Scriptable then
                appliedCameraHeight = 0
                return
            end

           appliedCameraHeight = cameraHeightTarget

            if cameraHeightTarget == 0
                and math.abs(appliedCameraHeight) < 0.005 then
                appliedCameraHeight = 0
            end

            local cameraTranslation = Vector3.new(
                0,
                appliedCameraHeight,
                0
            )

            local cameraPosition =
                cameraCFrame.Position + cameraTranslation

            local cameraRotation = cameraCFrame.Rotation

            if aimTargetPosition and aimBlend then
                local direction = aimTargetPosition - cameraPosition
                if direction.Magnitude > 0.01 then
                    local horizontalDirection = Vector3.new(direction.X, 0, direction.Z)
                    local horizontalDistance = horizontalDirection.Magnitude
                    local cameraForward = cameraRotation.LookVector
                    local flatForward = Vector3.new(cameraForward.X, 0, cameraForward.Z)
                    if flatForward.Magnitude < 0.001 then
                        flatForward = Vector3.new(0, 0, -1)
                    end
                    local stableHorizontal = flatForward.Unit
                    if horizontalDistance > 0.05 then
                        local headingWeight = clamp((horizontalDistance - 1.0) / 2.0, 0, 1)
                        local heading = stableHorizontal * (1 - headingWeight)
                            + horizontalDirection.Unit * headingWeight
                        if heading.Magnitude > 0.001 then
                            stableHorizontal = heading.Unit
                        end
                    end

                    local nativePitch = math.asin(clamp(cameraForward.Y, -1, 1))
                    local desiredPitch = math.atan2(direction.Y, math.max(horizontalDistance, 3.5))
                    local pitchWeight = clamp((horizontalDistance - 1.0) / 5.0, 0, 1)
                    local pitch = nativePitch + (desiredPitch - nativePitch) * pitchWeight
                    if settings.ViewStyle == "Overhead" then
                        local overhead = math.rad(clamp(tonumber(settings.OverheadPitch) or 10, 0, 20))
                        pitch = clamp(pitch - overhead, math.rad(-70), math.rad(60))
                    end
                    local correctedDirection = stableHorizontal * math.cos(pitch)
                        + Vector3.yAxis * math.sin(pitch)
                    local targetRotation = CFrame.lookAt(
                        cameraPosition, cameraPosition + correctedDirection
                    ).Rotation

                    local strength = clamp(tonumber(settings.AdaptiveResponse) or 8.5, 0.1, 1)
                    local blocking = character and character:FindFirstChild("Blocking")
                    if blocking and blocking:IsA("BoolValue") and blocking.Value then
                        strength = math.max(strength - 0.10, 0.74)
                    end
                    if cachedBone and cachedBone:IsA("BasePart") then
                        local velocity = cachedBone.AssemblyLinearVelocity
                        local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
                        if horizontalSpeed > 25 or
                            (LockedAimbotTarget and LockedAimbotTarget:FindFirstChild("Dodging")) then
                            strength = math.max(strength, 0.94)
                        end
                        if root and cachedBone.Position.Y > root.Position.Y + 20 then
                            strength = math.max(strength, 0.86)
                        end
                    end
                    local frameAlpha = clamp(strength, 0.05, 1)
                    local alpha = 1 - math.pow(1 - frameAlpha, math.max(dt, 0) * 110)
                    cameraRotation = cameraRotation:Lerp(targetRotation, clamp(alpha, 0, 1))
                end
            end

            Camera.CFrame = CFrame.new(cameraPosition) * cameraRotation
        end
    end)
    AimbotRenderStepBound = true
end

local parryRunning = false
local parryPending = false
local parryEpoch = 0
local parrySequenceSerial = 0
local healthConnection = nil
local inputRemote = nil
local inputChildConnection = nil
local inputRemovedConnection = nil
local backpackChildConnection = nil
local backpackRemovedConnection = nil
local playerInputAddedConnection = nil
local playerInputRemovedConnection = nil
local autoParryCharacterConnection = nil

function __ObscuraFns.refreshInputRemote()
    inputRemote = __ObscuraFns.getInputRemote()
    return inputRemote ~= nil
end

function __ObscuraFns.watchInputRemote(character)
    if playerInputAddedConnection then
        safeDisconnect(playerInputAddedConnection)
        playerInputAddedConnection = nil
    end
    if playerInputRemovedConnection then
        safeDisconnect(playerInputRemovedConnection)
        playerInputRemovedConnection = nil
    end
    playerInputAddedConnection = LocalPlayer.ChildAdded:Connect(function(child)
        if child.Name == "Input" then __ObscuraFns.refreshInputRemote() end
    end)
    playerInputRemovedConnection = LocalPlayer.ChildRemoved:Connect(function(child)
        if child == inputRemote then __ObscuraFns.refreshInputRemote() end
    end)
    if inputChildConnection then
        safeDisconnect(inputChildConnection)
        inputChildConnection = nil
    end
    if inputRemovedConnection then
        safeDisconnect(inputRemovedConnection)
        inputRemovedConnection = nil
    end
    if backpackChildConnection then
        safeDisconnect(backpackChildConnection)
        backpackChildConnection = nil
    end
    if backpackRemovedConnection then
        safeDisconnect(backpackRemovedConnection)
        backpackRemovedConnection = nil
    end

    if character then
        inputChildConnection = character.ChildAdded:Connect(function(child)
            if child.Name == "Input" then
                __ObscuraFns.refreshInputRemote()
            end
        end)
        inputRemovedConnection = character.ChildRemoved:Connect(function(child)
            if child == inputRemote then
                __ObscuraFns.refreshInputRemote()
            end
        end)
    end

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        backpackChildConnection = backpack.ChildAdded:Connect(function(child)
            if child.Name == "Input" then
                __ObscuraFns.refreshInputRemote()
            end
        end)
        backpackRemovedConnection = backpack.ChildRemoved:Connect(function(child)
            if child == inputRemote then
                __ObscuraFns.refreshInputRemote()
            end
        end)
    end

    __ObscuraFns.refreshInputRemote()
end

function __ObscuraFns.getParryTarget()
    local character = LocalPlayer.Character
    local config = getgenv().AutoParry
    local range = math.max(tonumber(config and config.Range) or 25, 0)
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local closest, minDistSq = nil, range * range
    local myPos = hrp.Position
    local seen = {}
    local targetType = config.TargetType or "Both"

    local function consider(model)
        if not model or model == character or not model:IsA("Model") or seen[model] then return end
        seen[model] = true
        local player = Players:GetPlayerFromCharacter(model)
        if targetType == "Players" and not player then return end
        if targetType == "NPCs" and player then return end
        if config.IgnoreTeammates and player and player.Team and LocalPlayer.Team
            and player.Team == LocalPlayer.Team then return end
        if model:FindFirstChild("NoTarg") or model:FindFirstChild("ForceUnlock") then return end

        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return end
        local delta = root.Position - myPos
        local distSq = delta:Dot(delta)
        if distSq <= minDistSq then
            minDistSq, closest = distSq, root
        end
    end

    if targetType ~= "NPCs" then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then consider(player.Character) end
        end
    end

    if targetType ~= "Players" then
        local live = Workspace:FindFirstChild("Live")
        if live then
            for _, model in ipairs(live:GetChildren()) do consider(model) end
        end
    elseif Workspace:FindFirstChild("Live") then

        for _, model in ipairs(LiveFolder:GetChildren()) do
            if Players:GetPlayerFromCharacter(model) then consider(model) end
        end
    end
    return closest
end

function __ObscuraFns.canAutoParry()
    local config = getgenv().AutoParry
    return config and config.Enabled
end

function __ObscuraFns.fireInput(...)
    if not inputRemote or not inputRemote.Parent then
        __ObscuraFns.refreshInputRemote()
    end
    if not inputRemote then
        return false
    end

    local args = { ... }
    local remote = inputRemote
    local success = pcall(function()
        remote:FireServer(table.unpack(args))
    end)
    if not success then
        __ObscuraFns.refreshInputRemote()
        remote = inputRemote
        if remote then
            success = pcall(function()
                remote:FireServer(table.unpack(args))
            end)
        end
    end
    return success
end

local AutoParryDebug = {
    DamageEvents = 0,
    ImpactCuesSeen = 0,
    ImpactReactions = 0,
    AcceptedReactions = 0,
    RejectedCooldown = 0,
    M1Requests = 0,
    M1Failed = 0,
    ControllerSkipped = 0,
    LastInputMethod = "none",
    LastDamage = 0,
    LastAcceptedAt = 0,
    LastTriggerSource = "none",
    LastCueName = "none",
}
getgenv().AutoParryDiagnostics = AutoParryDebug

local parryImpactConnections = {}
local parrySoundConnections = {}
local function clearParryImpactConnections()
    for _, connection in ipairs(parryImpactConnections) do
        safeDisconnect(connection)
    end
    table.clear(parryImpactConnections)
    for sound, connection in pairs(parrySoundConnections) do
        safeDisconnect(connection)
        parrySoundConnections[sound] = nil
    end
end

function __ObscuraFns.cancelAutoParryReaction(restoreGuard)
    parryEpoch += 1
    parrySequenceSerial += 1
    local interrupted = parryRunning
    parryRunning = false
    parryPending = false
    if restoreGuard and interrupted and LocalPlayer.Character then
        __ObscuraFns.fireInput(__ObscuraFns.isAutoParryJumpHeld() and "SpaceOn" or "SpaceOff")
        __ObscuraFns.fireInput(__ObscuraFns.isAutoParryGuardHeld() and "BlockOn" or "BlockOff")
    end
end

function __ObscuraFns.parrySequence(forceTarget)
    if parryRunning then return end
    parryRunning = true
    parrySequenceSerial += 1
    local serial = parrySequenceSerial
    local epoch = parryEpoch
    local character = LocalPlayer.Character
    local function active()
        return epoch == parryEpoch
            and serial == parrySequenceSerial
            and character == LocalPlayer.Character
            and getgenv().AutoParry.Enabled == true
    end
    local ok = pcall(function()
        local config = getgenv().AutoParry
        if not active() or not character or not __ObscuraFns.refreshInputRemote() then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end
        if config.RequireBlockHeld and not __ObscuraFns.isAutoParryGuardHeld() then return end
        local followUp = config.FollowUp or "M1"
        if followUp == "Guard Only" then return end
        local target = forceTarget
        if not target or not target:IsDescendantOf(Workspace) then
            target = __ObscuraFns.getParryTarget()
        end
        local myRoot = character:FindFirstChild("HumanoidRootPart")
        if not myRoot or not target or not target.Parent
            or (myRoot.Position - target.Position).Magnitude > (tonumber(config.Range) or 19)
            or target.Parent:FindFirstChild("NoTarg") then return end

        local state = humanoid:GetState()
        local airborne = humanoid.FloorMaterial == Enum.Material.Air
            or state == Enum.HumanoidStateType.Jumping
            or state == Enum.HumanoidStateType.Freefall
            or state == Enum.HumanoidStateType.FallingDown
        local heldSpace = __ObscuraFns.isAutoParryJumpHeld()
        local useM1 = followUp == "M1"
            or (followUp == "Grounded M1" and not airborne and not heldSpace)
        if not useM1 then return end
        if config.UseControllerSupport == true
            and config.ControllerFollowUpMode == "Guard Only (diagnostic)" then
            local connected, pads = pcall(function() return UserInputService:GetConnectedGamepads() end)
            if connected and pads and #pads > 0 then return end
        end

        local released = __ObscuraFns.fireInput("BlockOff")
        if not released then return end
        task.wait(math.clamp(tonumber(config.ReleaseDelay) or 0.015, 0.005, 0.1))
        if not active() or humanoid.Health <= 0 then return end
        if config.RequireBlockHeld and not __ObscuraFns.isAutoParryGuardHeld() then return end

        -- Recheck the current state after releasing guard, so a landing or jump
        -- during the delay does not send the wrong attack type.
        state = humanoid:GetState()
        airborne = humanoid.FloorMaterial == Enum.Material.Air
            or state == Enum.HumanoidStateType.Jumping
            or state == Enum.HumanoidStateType.Freefall
            or state == Enum.HumanoidStateType.FallingDown
        heldSpace = __ObscuraFns.isAutoParryJumpHeld()
        if followUp == "Grounded M1" and (airborne or heldSpace) then return end
        local downslam = airborne and (not heldSpace or config.SpacePolicy == "Downslam")
        local airAttack = airborne and heldSpace and not downslam
        __ObscuraFns.fireInput(airAttack and "SpaceOn" or "SpaceOff")
        if useM1 and active() then
            local usesGamepad = false
            if config.UseControllerSupport == true then
                local padsOk, pads = pcall(function()
                    return UserInputService:GetConnectedGamepads()
                end)
                usesGamepad = padsOk and pads ~= nil and #pads > 0
            end
            local mode = config.ControllerFollowUpMode or "Remote M1"
            if usesGamepad and mode == "Guard Only (diagnostic)" then
                AutoParryDebug.ControllerSkipped += 1
                AutoParryDebug.LastInputMethod = "Controller guard only"
            else
                if not target:IsDescendantOf(Workspace)
                    or (myRoot.Position - target.Position).Magnitude > (tonumber(config.Range) or 19) then return end
                local sHeld = UserInputService:IsKeyDown(Enum.KeyCode.S)
                local requestOk = __ObscuraFns.fireInput("M1", {
                    air = airborne,
                    skeyreal = sHeld,
                    skeydown = sHeld or downslam,
                    mousehit = target.CFrame,
                    md = Vector3.zero,
                })
                AutoParryDebug.M1Requests += 1
                if not requestOk then AutoParryDebug.M1Failed += 1 end
                AutoParryDebug.LastInputMethod = usesGamepad
                    and "Controller remote M1" or "KBM remote M1"
            end
        end
        task.wait(math.clamp(tonumber(config.RecoveryDelay) or 0.05, 0.01, 0.2))
    end)
    if serial == parrySequenceSerial then
        if character and character == LocalPlayer.Character then
            __ObscuraFns.fireInput(__ObscuraFns.isAutoParryJumpHeld() and "SpaceOn" or "SpaceOff")
            __ObscuraFns.fireInput(__ObscuraFns.isAutoParryGuardHeld() and "BlockOn" or "BlockOff")
        end
        parryRunning = false
    end
    if not ok and serial == parrySequenceSerial then
        __ObscuraFns.refreshInputRemote()
    end
end

local lastParryTrigger = -math.huge
local function isBlockImpactName(name)
    if type(name) ~= "string" then return false end
    local lowerName = name:lower()
    if not (lowerName:find("block", 1, true)
        or lowerName:find("guard", 1, true)
        or lowerName:find("shield", 1, true)
        or lowerName:find("parry", 1, true)) then
        return false
    end
    local token = lowerName:gsub("[^a-z0-9]", "")
    if token == "guardbreak" or token == "blockbreak"
        or token == "blockon" or token == "blockoff"
        or token == "blocking" or token == "blockstart"
        or token == "guardstart" or token == "guardon" then
        return false
    end
    if token == "perfectblock" or token == "perfectguard"
        or token == "perfectparry" or token == "parryimpact"
        or token == "parrysuccess" then return true end
    local guardWord = token:find("block", 1, true)
        or token:find("guard", 1, true)
        or token:find("shield", 1, true)
    return guardWord ~= nil and (
        token:find("hit", 1, true) ~= nil
        or token:find("impact", 1, true) ~= nil
        or token:find("contact", 1, true) ~= nil
    )
end

function __ObscuraFns.requestAutoParryReaction(source, damage, forcedTarget, cueName)
    local character = LocalPlayer.Character
    local config = getgenv().AutoParry
    if not character or not config or not config.Enabled then return false end
    if source == "BlockImpact" and config.BlockImpactCues == false then return false end
    if source == "Damage" and config.ReactionSource == "Block Impact Only" then return false end
    if source == "BlockImpact" and config.ReactionSource == "Damage Only" then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    if config.RequireBlockHeld and not __ObscuraFns.isAutoParryGuardHeld() then return false end
    local blockState = character:FindFirstChild("Blocking")
    if blockState and blockState:IsA("BoolValue") and not blockState.Value then return false end

    if config.GroundOnly then
        local state = humanoid:GetState()
        if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
            return false
        end
    end
    if source == "Damage" then
        local minD = tonumber(config.MinDMG) or 0
        local maxD = tonumber(config.MaxDMG) or math.huge
        if minD > maxD or damage < minD or damage > maxD then return false end
    end
    if parryRunning or parryPending then return false end
    local now = os.clock()
    local cooldown = math.max(tonumber(config.TriggerCooldown) or 0.18, 0.05)
    if now - lastParryTrigger < cooldown then
        AutoParryDebug.RejectedCooldown += 1
        return false
    end

    local target = forcedTarget
    if not target or not target:IsDescendantOf(Workspace) then
        if source == "BlockImpact" or config.RequireNearbyTarget then
            target = __ObscuraFns.getParryTarget()
            if not target then return false end
        end
    end
    lastParryTrigger = now
    AutoParryDebug.AcceptedReactions += 1
    AutoParryDebug.LastAcceptedAt = now
    AutoParryDebug.LastTriggerSource = source
    if cueName then AutoParryDebug.LastCueName = cueName end
    if source == "BlockImpact" then AutoParryDebug.ImpactReactions += 1 end

    parryPending = true
    local queuedEpoch = parryEpoch
    task.spawn(function()
        if queuedEpoch ~= parryEpoch or character ~= LocalPlayer.Character
            or getgenv().AutoParry.Enabled ~= true then
            return
        end
        parryPending = false
        __ObscuraFns.parrySequence(target)
    end)
    return true
end

function __ObscuraFns.setupAutoParryCharacter(character)
    __ObscuraFns.cancelAutoParryReaction(false)
    clearParryImpactConnections()
    if healthConnection then
        safeDisconnect(healthConnection)
        healthConnection = nil
    end
    if character ~= LocalPlayer.Character then return end
    local humanoid = character:WaitForChild("Humanoid", 4)
    if not humanoid or character ~= LocalPlayer.Character then return end

    lastParryTrigger = -math.huge
    local lastHealth = humanoid.Health
    healthConnection = humanoid.HealthChanged:Connect(function(newHealth)
        if character ~= LocalPlayer.Character then return end
        local damage = lastHealth - newHealth
        lastHealth = newHealth
        if damage > 0 then
            AutoParryDebug.DamageEvents += 1
            AutoParryDebug.LastDamage = damage
        end
        if damage <= 0 or newHealth <= 0 or humanoid.Health <= 0 then return end
        __ObscuraFns.requestAutoParryReaction("Damage", damage)
    end)

    local config = getgenv().AutoParry
    if not config.Enabled or config.BlockImpactCues == false then return end

    local lastCueAt = setmetatable({}, { __mode = "k" })
    local function emitImpactCue(instance, cueName)
        local now = os.clock()
        if now - (lastCueAt[instance] or -math.huge) < 0.09 then return end
        lastCueAt[instance] = now
        AutoParryDebug.ImpactCuesSeen += 1
        __ObscuraFns.requestAutoParryReaction("BlockImpact", 0, nil, cueName)
    end
    local function attachImpactCue(instance, justAdded)
        if not instance or not isBlockImpactName(instance.Name) then return end
        if instance:IsA("Sound") then
            if parrySoundConnections[instance] then return end
            local sound = instance
            parrySoundConnections[sound] = sound.Played:Connect(function()
                if character == LocalPlayer.Character then
                    emitImpactCue(sound, sound.Name)
                end
            end)
            if justAdded then
                task.defer(function()
                    if character == LocalPlayer.Character and sound.Parent and sound.IsPlaying then
                        emitImpactCue(sound, sound.Name)
                    end
                end)
            end
        end
    end

    for _, child in ipairs(character:GetDescendants()) do
        attachImpactCue(child, false)
    end
    table.insert(parryImpactConnections, character.DescendantAdded:Connect(function(child)
        attachImpactCue(child, true)
    end))
    table.insert(parryImpactConnections, character.DescendantRemoving:Connect(function(child)
        local connection = parrySoundConnections[child]
        if connection then
            safeDisconnect(connection)
            parrySoundConnections[child] = nil
        end
    end))
end

function __ObscuraFns.setupAutoParry(character)
    character = character or LocalPlayer.Character
    __ObscuraFns.watchInputRemote(character)
    if character then
        __ObscuraFns.setupAutoParryCharacter(character)
    end
end

autoParryCharacterConnection = LocalPlayer.CharacterAdded:Connect(function(character)
    __ObscuraFns.setupAutoParry(character)
    task.defer(function()
        if LocalPlayer.Character == character then
            __ObscuraFns.refreshInputRemote()
        end
    end)
end)

if LocalPlayer.Character then
    __ObscuraFns.setupAutoParry()
end

local cg = game:GetService("CoreGui")
indGui = cg:FindFirstChild("AutoParryIndicator") or Instance.new("ScreenGui")
indGui.Name = "AutoParryIndicator"
indGui.ResetOnSpawn = false
indGui.Parent = cg

indLbl = indGui:FindFirstChild("A_Indicator") or Instance.new("TextLabel")
indLbl.Name = "A_Indicator"
indLbl.Size = UDim2.new(0, 36, 0, 36)
indLbl.Position = UDim2.new(0, 15, 0.5, -18)
indLbl.BackgroundTransparency = 1
indLbl.TextColor3 = Color3.fromRGB(100, 255, 140)
indLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
indLbl.TextStrokeTransparency = 0
indLbl.TextScaled = true
indLbl.Font = Enum.Font.GothamBold
indLbl.Text = ""
indLbl.Visible = false
indLbl.Parent = indGui

getgenv().__AutoParryIndicatorLbl = indLbl

__ObscuraFns.refreshIndicator()

function __ObscuraFns.applyStreamproofVisuals()
    local hide = __ObscuraFns.isStreamproof()

    if FovCircle and hide then
        FovCircle.Visible = false
    end

    if indGui then
        indGui.Enabled = not hide
    end
    if indLbl and hide then
        indLbl.Visible = false
        indLbl.Text = ""
    elseif not hide then
        __ObscuraFns.refreshIndicator()
    end

    for _, entry in pairs(ESPObjects) do
        if entry and entry.Gui and hide then
            entry.Gui.Enabled = false
        end
    end

    pcall(function()
        if hide and typeof(syn) == "table" and typeof(syn.protect_gui) == "function" and indGui then
            syn.protect_gui(indGui)
        end
    end)

    pcall(function()
        if typeof(setwindowdisplayaffinity) == "function" then
            setwindowdisplayaffinity(hide and 0x11 or 0)
        end
    end)
end

__ObscuraFns.applyStreamproofVisuals()

local forceJumpBeganConn
local forceJumpEndedConn
local forceJumpCharacterConn
local forceJumpHeld = false
local forceJumpToken = 0

function __ObscuraFns.forceJumpOnce(config)
    if not config or not config.Enabled then
        return
    end

    local character = LocalPlayer.Character
    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then
        return
    end

    local upward = tonumber(config.Upward)
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    humanoid.Jump = true
    root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, upward, root.AssemblyLinearVelocity.Z)
end

function __ObscuraFns.setupForceJump()
    forceJumpHeld = false
    forceJumpToken += 1

    if forceJumpBeganConn then
        safeDisconnect(forceJumpBeganConn)
        forceJumpBeganConn = nil
    end
    if forceJumpEndedConn then
        safeDisconnect(forceJumpEndedConn)
        forceJumpEndedConn = nil
    end

    local config = getgenv().Force_Jump
    if not config then
        return
    end

    forceJumpBeganConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not config.Enabled then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        local jumpKey = __ObscuraFns.getForceJumpKey(config)
        if input.KeyCode ~= jumpKey then return end

        forceJumpHeld = true
        forceJumpToken += 1
        local myToken = forceJumpToken
        local startedAt = tick()
        local interval = clamp(tonumber(config.Interval), 0.008, 0.10)
        local duration = clamp(tonumber(config.Duration), 0.08, 0.50)

        task.spawn(function()
            while forceJumpHeld and config.Enabled and myToken == forceJumpToken and tick() - startedAt < duration do
                __ObscuraFns.forceJumpOnce(config)
                task.wait(interval)
            end
        end)
    end)

    forceJumpEndedConn = UserInputService.InputEnded:Connect(function(input)
        local configNow = getgenv().Force_Jump
        if not configNow then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode == __ObscuraFns.getForceJumpKey(configNow) then
            forceJumpHeld = false
            forceJumpToken += 1
        end
    end)
end

__ObscuraFns.setupForceJump()
if typeof(LocalPlayer.CharacterAdded) == "RBXScriptSignal" then
    forceJumpCharacterConn = LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.15)
        __ObscuraFns.setupForceJump()
    end)
end

function __ObscuraFns.getClosestTarget()
    local target = nil
    local smallestDist = math.huge
    local mousePos = Vector2.new(Mouse.X, Mouse.Y)

    for _, model in ipairs(LiveFolder:GetChildren()) do
        local human = model:FindFirstChildOfClass("Humanoid")
        local root = model:FindFirstChild("HumanoidRootPart")
        if model ~= LocalPlayer.Character and human and human.Health > 0 and root then
            local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                if dist < smallestDist then
                    smallestDist = dist
                    target = model
                end
            end
        end
    end

    return target
end

function __ObscuraFns.macroInfinityBlue()
    local cfg = getgenv().Macro.InfinityBlue
    if not cfg.Enabled or cfg.Busy then return end
    cfg.Busy = true
    local vim = game:GetService("VirtualInputManager")
    local qDown, blueDown = false, false
    pcall(function()
        local preDelay = math.clamp(tonumber(cfg.PreQDelayMs) or 0, 0, 150) / 1000
        local frames = math.clamp(math.floor(tonumber(cfg.QToBlueFrames) or 0), 0, 8)
        local qHold = math.clamp(tonumber(cfg.QHoldMs) or 0, 0, 100) / 1000
        local blueHold = math.clamp(tonumber(cfg.BlueHoldMs) or 0, 0, 100) / 1000
        if preDelay > 0 then task.wait(preDelay) end
        if not cfg.Enabled then return end
        vim:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
        qDown = true
        for _ = 1, frames do
            if not cfg.Enabled then return end
            RunService.RenderStepped:Wait()
        end
        if not cfg.Enabled then return end
        vim:SendKeyEvent(true, Enum.KeyCode.Three, false, game)
        blueDown = true
        task.wait(blueHold)
        vim:SendKeyEvent(false, Enum.KeyCode.Three, false, game)
        blueDown = false
        if qHold > blueHold then task.wait(qHold - blueHold) end
    end)
    if blueDown then pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Three, false, game) end) end
    if qDown then pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Q, false, game) end) end
    cfg.Busy = false
end

function __ObscuraFns.macroGojoInfinityEndlag()
    local cfg = getgenv().Macro.GojoInfinityEndlag
    if not cfg.Enabled or cfg.Busy or cfg.Cancelled then return end
    cfg.Busy = true
    local vim, pressed
    local function report(message)
        cfg.LastAttempt = message
        if cfg.UpdateStatus then cfg.UpdateStatus(message) end
    end
    local ok, err = pcall(function()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then report("No living character"); return end
        local function dedicatedRemote()
            local function find(parent)
                local remote = parent and parent:FindFirstChild("Emote")
                return remote and remote:IsA("RemoteEvent") and remote or nil
            end
            return find(LocalPlayer) or find(character) or find(LocalPlayer:FindFirstChild("Backpack")) or find(ReplicatedStorage)
        end
        local mode = cfg.RemoteMode
        local remote = mode ~= "Shared Input" and dedicatedRemote() or nil
        if remote then
            remote:FireServer("Laugh")
            report("Dedicated request sent; unconfirmed")
        elseif mode ~= "Dedicated Emote" then
            remote = __ObscuraFns.getInputRemote()
            if not remote then report("Input remote not found"); return end
            remote:FireServer("Emote", "Laugh")
            report("Shared request sent; unconfirmed")
        else
            report("Dedicated Emote remote not found")
            return
        end
        local delay = math.clamp(tonumber(cfg.DelayMs) or 0, 0, 250) / 1000
        if delay > 0 then task.wait(delay) end
        if not cfg.Enabled or cfg.Cancelled or LocalPlayer.Character ~= character or humanoid.Health <= 0 then return end
        vim = game:GetService("VirtualInputManager")
        vim:SendKeyEvent(true, Enum.KeyCode.Four, false, game)
        pressed = true
        task.wait(math.clamp(tonumber(cfg.HoldMs) or 30, 10, 100) / 1000)
    end)
    if pressed and vim then pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Four, false, game) end) end
    if not ok then report("Client error: " .. tostring(err)) end
    cfg.Busy = false
end

function __ObscuraFns.macroGojoTripleBlue()
    local cfg = getgenv().Macro.Gojo
    if cfg.Busy then
        if cfg.Mode == "Frame-Sync Triple Blue" then
            cfg.CancelRequested = true
        end
        return
    end
    cfg.Busy = true
    cfg.CancelRequested = false

    local pressed = {}
    local vim = game:GetService("VirtualInputManager")
    local function keyDown(key)
        vim:SendKeyEvent(true, key, false, game)
        pressed[key] = true
    end
    local function keyUp(key)
        if pressed[key] then
            vim:SendKeyEvent(false, key, false, game)
            pressed[key] = nil
        end
    end
    local function tap(key, seconds)
        keyDown(key)
        task.wait(seconds)
        keyUp(key)
    end
    local function stopped()
        return cfg.CancelRequested or not cfg.TripleBlue
    end
    pcall(function()
        local hold = math.clamp(tonumber(cfg.InputHoldMs) or 30, 10, 80) / 1000
        local qDelay = math.clamp(tonumber(cfg.BlueDelayMs) or 60, 50, 100) / 1000
        local secondDelay = math.clamp(tonumber(cfg.QToBlueMs) or 35, 0, 120) / 1000
        local function legacyTriple(firstAlreadyPressed)
            if not firstAlreadyPressed then tap(Enum.KeyCode.Three, hold) end
            task.wait(math.max(0, qDelay - hold))
            tap(Enum.KeyCode.Q, hold)
            task.wait(secondDelay)
            tap(Enum.KeyCode.Three, hold)
        end
        local function frameSyncChain(count)
            local frames = math.clamp(math.floor(tonumber(cfg.FrameSyncFrames) or 0), 0, 8)
            count = math.clamp(math.floor(count), 2, 3)
            tap(Enum.KeyCode.Three, hold)
            for _ = 2, count do
                if stopped() then break end
                task.wait(math.max(0, qDelay - hold))
                if stopped() then break end
                keyDown(Enum.KeyCode.Q)
                for _ = 1, frames do
                    if stopped() then break end
                    RunService.RenderStepped:Wait()
                end
                if stopped() then
                    keyUp(Enum.KeyCode.Q)
                    break
                end
                keyDown(Enum.KeyCode.Three)
                task.wait(hold)
                keyUp(Enum.KeyCode.Three)
                keyUp(Enum.KeyCode.Q)
            end
        end

        if cfg.Mode == "Frame-Sync Triple Blue" then
            frameSyncChain(3)
        elseif cfg.Mode == "Blue Dash" then
            local count = math.clamp(math.floor(tonumber(cfg.DashRepeats) or 3), 1, 6)
            for iteration = 1, count do
                if stopped() then break end
                keyDown(Enum.KeyCode.Three)
                keyDown(Enum.KeyCode.Q)
                task.wait(hold)
                keyUp(Enum.KeyCode.Q)
                keyUp(Enum.KeyCode.Three)
                if iteration < count and not stopped() then
                    task.wait(math.clamp(tonumber(cfg.BlueDelayMs) or 60, 50, 100) / 1000)
                end
            end
        elseif cfg.Mode == "Triple Blue + Fifth M1" then
            vim:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(math.clamp(tonumber(cfg.FifthM1DelayMs) or 0, 0, 80) / 1000)
            keyDown(Enum.KeyCode.Three)
            task.wait(math.clamp(tonumber(cfg.OverlapMs) or 25, 0, 80) / 1000)
            vim:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            task.wait(math.max(0, hold - math.clamp(tonumber(cfg.OverlapMs) or 25, 0, 80) / 1000))
            keyUp(Enum.KeyCode.Three)
            legacyTriple(true)
        else
            legacyTriple(false)
        end
    end)
    for key in pairs(pressed) do
        pcall(function() vim:SendKeyEvent(false, key, false, game) end)
        pressed[key] = nil
    end
    cfg.Busy = false
    cfg.CancelRequested = false
end

function __ObscuraFns.macroMobBarrage()
    local VIM = game:GetService("VirtualInputManager")
    for _ = 1, 6 do
        VIM:SendKeyEvent(true, Enum.KeyCode.G, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.G, false, game)
        task.wait(0.03)
        VIM:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
        task.wait(0.03)
    end
end

function __ObscuraFns.macroMobWeakRepel()
    local VIM = game:GetService("VirtualInputManager")
    for _ = 1, 6 do
        VIM:SendKeyEvent(true, Enum.KeyCode.G, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.G, false, game)
        task.wait(0.03)
        VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
        task.wait(0.03)
    end
end

function __ObscuraFns.macroVegetaEvasive()
    local VIM = game:GetService("VirtualInputManager")
    for _ = 1, 6 do
        VIM:SendKeyEvent(true, Enum.KeyCode.G, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.G, false, game)
        task.wait(0.025)
        VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
        VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
        VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)
        task.wait(0.025)
    end
end

function __ObscuraFns.macroRikkaUptilt()
    local target = __ObscuraFns.getClosestTarget()
    if not target then return end
    local root = target:FindFirstChild("HumanoidRootPart")
    if not root or not root.CFrame then return end

    local input = __ObscuraFns.getInputRemote()
    if not input then return end

    task.spawn(function()
        input:FireServer("SprintOff")
        input:FireServer("SprintOn")
        input:FireServer("SpaceOn")
        for _ = 1, 6 do
            input:FireServer("M1", {
                air = false,
                skeyreal = false,
                skeydown = true,
                running = false,
                mousehit = Mouse.Hit,
                md = Vector3.zero
            })
            task.wait(0.013)
        end
        task.wait(0.0589)
        input:FireServer("SpaceOff")
    end)

    task.wait(0.01)
    local args = {
        "UseMove",
        {
            air = true,
            neutral = true,
            campos = Camera.CFrame.Position,
            range = "2",
            ToolName = "Chuuni-charge",
            running = true,
            camdir = Camera.CFrame.LookVector,
            targ = target,
            teamtarg = target,
            mousehit = root.CFrame
        }
    }
    input:FireServer(unpack(args))
end

function __ObscuraFns.macroForceUptilt()
    local input = __ObscuraFns.getInputRemote()
    if not input then return end

    task.spawn(function()
        if getgenv().Macro.ForceUptilt.Jump then
            local forceJumpConfig = getgenv().Force_Jump
            __ObscuraFns.forceJumpOnce({
                Enabled = true,
                Upward = forceJumpConfig and forceJumpConfig.Upward or 35
            })
            task.wait(0.01)
        end

        input:FireServer("SprintOff")
        input:FireServer("SprintOn")
        input:FireServer("SpaceOn")
        for _ = 1, 7 do
            input:FireServer("M1", {
                air = false,
                skeyreal = false,
                skeydown = true,
                running = false,
                mousehit = Mouse.Hit,
                md = Vector3.zero
            })
            task.wait(0.0135)
        end
        task.wait(0.0588)
        input:FireServer("SpaceOff")
    end)
end

function __ObscuraFns.macroKiriKnife()
    if not getgenv().Macro.Kiri.Knife then
        return
    end

    local originalCFrame = Camera.CFrame
    local target = __ObscuraFns.getClosestTarget()
    if not target then return end

    local root = target:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local args = {
        "UseMove",
        {
            air = true,
            neutral = true,
            campos = Camera.CFrame.Position,
            range = "2",
            ToolName = "Combat Knife",
            running = true,
            camdir = Camera.CFrame.LookVector,
            targ = target,
            teamtarg = target,
            mousehit = root.CFrame
        }
    }

    local inputRemote = __ObscuraFns.getInputRemote()
    if inputRemote then
        inputRemote:FireServer(unpack(args))
    end

    task.wait(1.78)
    Camera.CFrame *= CFrame.Angles(0, math.rad(181), 0)
    task.wait(0.178)
    Camera.CFrame = originalCFrame
end

function __ObscuraFns.macroZabuzaCloneHeadride()
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end

    local mode = getgenv().Macro.Zabuza.Mode or "Legit"
    local inputRemote = __ObscuraFns.getInputRemote()
    if not inputRemote then return end
    local target = __ObscuraFns.getClosestTarget()
    if not target then return end
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
    local VIM = game:GetService("VirtualInputManager")

    local function fireClone()
        inputRemote:FireServer("UseMove", {
            air = true,
            neutral = true,
            campos = Camera.CFrame.Position,
            range = "2",
            ToolName = "Water Clone",
            running = true,
            camdir = Camera.CFrame.LookVector,
            targ = target,
            teamtarg = target,
            mousehit = targetRoot and targetRoot.CFrame or (Mouse and Mouse.Hit) or CFrame.new()
        })
    end

    local function findNewClone(entitiesBefore, exclude)
        local deadline = tick() + 0.55
        while tick() < deadline do
            for _, model in ipairs(LiveFolder:GetChildren()) do
                if model:IsA("Model")
                    and model ~= character
                    and model ~= exclude
                    and not entitiesBefore[model] then
                    local human = model:FindFirstChildOfClass("Humanoid")
                    local hrp = model:FindFirstChild("HumanoidRootPart")
                    if human and human.Health > 0 and hrp then
                        return model
                    end
                end
            end
            task.wait(0.025)
        end
        return nil
    end

    if mode == "Legit" then
        VIM:SendKeyEvent(true, Enum.KeyCode.W, false, game)
        pcall(function()
            inputRemote:FireServer("SprintOn")
        end)
        task.wait(0.02)

        VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        root.AssemblyLinearVelocity = Vector3.new(
            root.AssemblyLinearVelocity.X,
            math.max(root.AssemblyLinearVelocity.Y, 28),
            root.AssemblyLinearVelocity.Z
        )
        task.wait(0.031)
        VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)

        task.wait(0.055)

        fireClone()
        VIM:SendKeyEvent(true, Enum.KeyCode.One, false, game)
        task.wait(0.021)
        VIM:SendKeyEvent(false, Enum.KeyCode.One, false, game)

        task.wait(0.2)
        VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game)
        pcall(function()
            inputRemote:FireServer("SprintOff")
        end)
        return
    end

    local entitiesBefore = {}
    for _, model in ipairs(LiveFolder:GetChildren()) do
        if model:IsA("Model") and model ~= character then
            entitiesBefore[model] = true
        end
    end

    if getgenv().Macro.Zabuza.Auto_Perform_Jump then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 30, root.AssemblyLinearVelocity.Z)
        task.wait(0.05)
    end

    fireClone()
    local newClone = findNewClone(entitiesBefore, target)
    if not newClone then return end

    local ridePart = newClone:FindFirstChild("Head") or newClone:FindFirstChild("HumanoidRootPart")
    if not ridePart then return end

    local rideUntil = tick() + 1.0
    local rideConn
    rideConn = RunService.Heartbeat:Connect(function()
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot or not ridePart.Parent or tick() > rideUntil then
            if rideConn then
                rideConn:Disconnect()
                rideConn = nil
            end
            return
        end

        local yOffset = (ridePart.Size.Y * 0.5) + (myRoot.Size.Y * 0.5) + 0.12
        local pos = ridePart.Position + Vector3.new(0, yOffset, 0)
        local look = ridePart.CFrame.LookVector
        myRoot.CFrame = CFrame.new(pos, pos + Vector3.new(look.X, 0, look.Z))
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function __ObscuraFns.macroStarkUptilt()
    local target = __ObscuraFns.getClosestTarget()
    if not target then return end
    local root = target:FindFirstChild("HumanoidRootPart")
    if not root or not root.CFrame then return end

    local input = __ObscuraFns.getInputRemote()
    if not input then return end

    local args = {
        "UseMove",
        {
            air = true,
            neutral = true,
            campos = Camera.CFrame.Position,
            range = "2",
            ToolName = "Sonido Strike",
            running = true,
            camdir = Camera.CFrame.LookVector,
            targ = target,
            teamtarg = target,
            mousehit = root.CFrame
        }
    }
    input:FireServer(unpack(args))
    task.wait(1.89)
    task.spawn(function()
        input:FireServer("SprintOff")
        input:FireServer("SprintOn")
        input:FireServer("SpaceOn")
        for _ = 1, 6 do
            input:FireServer("M1", {
                air = false,
                skeyreal = false,
                skeydown = true,
                running = false,
                mousehit = Mouse.Hit,
                md = Vector3.zero
            })
            task.wait(0.013)
        end
        task.wait(0.0589)
        input:FireServer("SpaceOff")
    end)
end

function __ObscuraFns.macroDioUptilt()
    local target = __ObscuraFns.getClosestTarget()
    if not target then return end
    local root = target:FindFirstChild("HumanoidRootPart")
    if not root or not root.CFrame then return end

    local input = __ObscuraFns.getInputRemote()
    if not input then return end

    input:FireServer("SprintOff")
    input:FireServer("SprintOn")
    input:FireServer("SpaceOff")
    input:FireServer("M1", {
        air = false,
        skeyreal = false,
        skeydown = true,
        running = false,
        mousehit = Mouse.Hit,
        md = Vector3.zero
    })
    task.wait(0.3)
    input:FireServer("SprintOff")
    input:FireServer("SprintOn")
    input:FireServer("SpaceOn")
    for _ = 1, 7 do
        input:FireServer("M1", {
            air = false,
            skeyreal = false,
            skeydown = true,
            running = false,
            mousehit = Mouse.Hit,
            md = Vector3.zero
        })
        task.wait(0.013)
    end
    task.wait(0.0589)

    local args = {
        "UseMove",
        {
            air = true,
            neutral = true,
            campos = Camera.CFrame.Position,
            range = "2",
            ToolName = "Time Shift",
            running = true,
            camdir = Camera.CFrame.LookVector,
            targ = target,
            teamtarg = target,
            mousehit = root.CFrame
        }
    }
    input:FireServer(unpack(args))
end

function __ObscuraFns.macroRyokoLaunch()
    local VIM = game:GetService("VirtualInputManager")
    task.wait(0.0015)
    VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
    task.wait(0.0075)
    VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
    task.wait(0.0075)
    VIM:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
    VIM:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
    task.wait(0.005)
    VIM:SendKeyEvent(true, Enum.KeyCode.Four, false, game)
    VIM:SendKeyEvent(false, Enum.KeyCode.Four, false, game)
end

local MacroInputConnection = UserInputService.InputBegan:Connect(function(input, gp)
    if gp or UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType.Name:match("^Gamepad") then
        if #UserInputService:GetConnectedGamepads() == 0 then return end
        local macro = getgenv().Macro
        local function run(cfg, hot, fn, enabledField, buttonField)
            if hot and isMacroControllerBinding(cfg, input, enabledField, buttonField) then
                task.spawn(fn)
                return true
            end
            return false
        end
        if run(macro.InfinityBlue, macro.InfinityBlue.Enabled, __ObscuraFns.macroInfinityBlue) then return end
        if run(macro.Gojo, macro.Gojo.TripleBlue, __ObscuraFns.macroGojoTripleBlue) then return end
        if run(macro.GojoInfinityEndlag, macro.GojoInfinityEndlag.Enabled, __ObscuraFns.macroGojoInfinityEndlag) then return end
        if run(macro.Mob, macro.Mob.Barrage, __ObscuraFns.macroMobBarrage,
            "UseControllerSupportBarrage", "ControllerButtonBarrage") then return end
        if run(macro.Mob, macro.Mob.WeakRepel, __ObscuraFns.macroMobWeakRepel,
            "UseControllerSupportWeakRepel", "ControllerButtonWeakRepel") then return end
        if run(macro.Vegeta, macro.Vegeta.Evasive, __ObscuraFns.macroVegetaEvasive) then return end
        if run(macro.Zabuza, macro.Zabuza.Clone, __ObscuraFns.macroZabuzaCloneHeadride) then return end
        if run(macro.Rikka, macro.Rikka.Uptilt, __ObscuraFns.macroRikkaUptilt) then return end
        if run(macro.Stark, macro.Stark.Uptilt, __ObscuraFns.macroStarkUptilt) then return end
        if run(macro.Kiri, macro.Kiri.Knife, __ObscuraFns.macroKiriKnife) then return end
        if run(macro.Dio, macro.Dio.Uptilt, __ObscuraFns.macroDioUptilt) then return end
        if run(macro.Ryoko, macro.Ryoko.Enabled, __ObscuraFns.macroRyokoLaunch) then return end
        if run(macro.ForceUptilt, macro.ForceUptilt.Enabled, __ObscuraFns.macroForceUptilt) then return end
        return
    end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local function keyboardMacroMatch(cfg, configuredKey)
        return not cfg.UseControllerSupport and input.KeyCode == configuredKey
    end

    local infinity = getgenv().Macro.InfinityBlue
    if infinity.Enabled and keyboardMacroMatch(infinity, infinity.Key) then
        task.spawn(__ObscuraFns.macroInfinityBlue)
    end
    if getgenv().Macro.Gojo.TripleBlue and keyboardMacroMatch(getgenv().Macro.Gojo, getgenv().Macro.Gojo.Key)
        and not (infinity.Enabled and keyboardMacroMatch(infinity, infinity.Key)) then
        task.spawn(__ObscuraFns.macroGojoTripleBlue)
    end

    do
        local cfg = getgenv().Macro.GojoInfinityEndlag
        local gojo = getgenv().Macro.Gojo
        if cfg.Enabled and keyboardMacroMatch(cfg, cfg.Key)
            and not (infinity.Enabled and keyboardMacroMatch(infinity, infinity.Key))
            and not (gojo.TripleBlue and keyboardMacroMatch(gojo, gojo.Key)) then
            task.spawn(__ObscuraFns.macroGojoInfinityEndlag)
            return
        end
    end

    if getgenv().Macro.Ryoko.Enabled and keyboardMacroMatch(getgenv().Macro.Ryoko, getgenv().Macro.Ryoko.Key) then
        __ObscuraFns.macroRyokoLaunch()
    end

    if getgenv().Macro.Mob.Barrage and not getgenv().Macro.Mob.UseControllerSupportBarrage and input.KeyCode == getgenv().Macro.Mob.Key1 then
        __ObscuraFns.macroMobBarrage()
    end

    if getgenv().Macro.Mob.WeakRepel and not getgenv().Macro.Mob.UseControllerSupportWeakRepel and input.KeyCode == getgenv().Macro.Mob.KeyWeakRepel then
        __ObscuraFns.macroMobWeakRepel()
    end

    if getgenv().Macro.Vegeta.Evasive and keyboardMacroMatch(getgenv().Macro.Vegeta, getgenv().Macro.Vegeta.Key) then
        __ObscuraFns.macroVegetaEvasive()
    end

    if getgenv().Macro.Rikka.Uptilt and keyboardMacroMatch(getgenv().Macro.Rikka, getgenv().Macro.Rikka.Key) then
        __ObscuraFns.macroRikkaUptilt()
    end

    if getgenv().Macro.ForceUptilt.Enabled and keyboardMacroMatch(getgenv().Macro.ForceUptilt, getgenv().Macro.ForceUptilt.Key) then
        __ObscuraFns.macroForceUptilt()
    end

    if getgenv().Macro.Stark.Uptilt and keyboardMacroMatch(getgenv().Macro.Stark, getgenv().Macro.Stark.Key) then
        __ObscuraFns.macroStarkUptilt()
    end

    if getgenv().Macro.Dio.Uptilt and keyboardMacroMatch(getgenv().Macro.Dio, getgenv().Macro.Dio.Key) then
        __ObscuraFns.macroDioUptilt()
    end

    if getgenv().Macro.Kiri.Knife and keyboardMacroMatch(getgenv().Macro.Kiri, getgenv().Macro.Kiri.Key) then
        __ObscuraFns.macroKiriKnife()
    end

    if getgenv().Macro.Zabuza.Clone and keyboardMacroMatch(getgenv().Macro.Zabuza, getgenv().Macro.Zabuza.Key) then
        __ObscuraFns.macroZabuzaCloneHeadride()
    end
end)

local Allconns = Runtime.connections
local currentConnection = nil

function __ObscuraFns.disconnectCurrentConnection()
    if currentConnection then
        safeDisconnect(currentConnection)
        currentConnection = nil
    end
end

local NanamiDiagnostics = { Attempts = 0, LastMethod = "Old source OnClientInvoke", LastError = "", GuiFound = false }
getgenv().NanamiDiagnostics = NanamiDiagnostics
local NanamiInput = Services.UserInputService
local NanamiTween = game:GetService("TweenService")
local NanamiDebris = game:GetService("Debris")
local NanamiLive = workspace:FindFirstChild("Live")
local nanamiRemote = ReplicatedStorage:FindFirstChild("NanamiCheck")
local nanamiGuiTemplate = ReplicatedStorage:FindFirstChild("NanamiCutGUI")

if nanamiRemote and nanamiRemote:IsA("RemoteFunction") and nanamiGuiTemplate then
    nanamiRemote.OnClientInvoke = function(Target, TimeDur, User)
        NanamiDiagnostics.Attempts += 1
        local config = getgenv().BlackFlash or {}
        local root = NanamiLive and Target and NanamiLive:FindFirstChild(Target.Name)
        root = root and root:FindFirstChild("HumanoidRootPart")
        if not root or not User or type(TimeDur) ~= "number" or TimeDur <= 0 then
            NanamiDiagnostics.LastError = "Missing target, user, or timing duration"
            return false, nil, true
        end
        local tempGui = nanamiGuiTemplate:Clone()
        local mainBar = tempGui:FindFirstChild("MainBar")
        local cutter = mainBar and mainBar:FindFirstChild("Cutter")
        if not mainBar or not cutter then
            NanamiDiagnostics.LastError = "Nanami GUI structure changed"
            tempGui:Destroy()
            return false, nil, true
        end
        NanamiDiagnostics.GuiFound = true
        mainBar.Rotation = -80
        tempGui.Parent = root
        tempGui.Adornee = root
        local pressed, inWindow, success = false, false, false
        local inputConnection = NanamiInput.InputBegan:Connect(function(input)
            if pressed then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonB then
                if inWindow then success = true else pressed = true end
            end
        end)
        local counter = 0.005
        while counter < 1 and User:GetAttribute("NANAMIAIM") and not (success or pressed) do
            local elapsed = task.wait()
            local division = elapsed / TimeDur
            local difference = math.abs(0.7 - counter)
            if counter < 0.7 then
                mainBar.Rotation = counter / 0.7 * 80 - 80
            else
                mainBar.Rotation = 0
            end
            if difference < 0.025 then division /= 8
            elseif difference < 0.05 then division /= 4 end
            counter += division
            cutter.Position = UDim2.fromScale(counter, 0.5)
            inWindow = difference < 0.02
            if inWindow and config.Nanami then
                local chance = math.clamp(tonumber(config.Nanami_Hitchance) or 100, 0, 100)
                if math.random(1, 100) <= chance then success = true end
            end
        end
        inputConnection:Disconnect()
        if success and User:GetAttribute("NANAMIAIM") then
            cutter.Position = UDim2.fromScale(0.7, 0.5)
            NanamiTween:Create(tempGui, TweenInfo.new(0.25), {Size = UDim2.new(10, 200, 10, 200)}):Play()
            cutter.Size = UDim2.fromScale(0.016, 12)
            NanamiTween:Create(cutter, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
                Size = UDim2.fromScale(0, 24),
                BackgroundColor3 = Color3.new(1, 0, 0),
                BackgroundTransparency = 1
            }):Play()
            local effect = Instance.new("ColorCorrectionEffect")
            effect.TintColor = Color3.new(0, 0, 0)
            effect.Parent = game:GetService("Lighting")
            NanamiDebris:AddItem(effect, 0.15)
        end
        NanamiDebris:AddItem(tempGui, 0.5)
        NanamiDiagnostics.LastMethod = "Old source OnClientInvoke"
        return success, nil, true
    end
else
    NanamiDiagnostics.LastError = "NanamiCheck or NanamiCutGUI missing"
end

;(function()
    local config = getgenv().ObscuraAntis
    if type(config) ~= "table" then
        config = {}
        getgenv().ObscuraAntis = config
    end

    local options = {
        { "AntiPools", "Anti Akainu / Gray Pools", "Remove future local pool touch handlers when detected." },
        { "AntiGiorno", "Anti Giorno Flowers", "Remove future local flower touch handlers when detected." },
        { "AntiSnail", "Anti Weather Report Snail", "ASU experimental: relocate local BecomeSnail object until disabled." },
        { "AntiSubway", "Anti Subway", "ASU experimental: relocate local SubwayHit object until disabled." },
        { "AntiConfusion", "Anti Confusion", "Remove locally replicated Confuse markers as they appear." },
        { "AntiDownslam", "Anti Downslam (Launch)", "ASU launch-on-GotSlammed effect. Changes your movement; separate from Auto Parry." },
        { "AntiDeidara", "Anti Deidara Traps", "Remove matching local mine touch handlers when they appear." },
        { "AntiRaiden", "Anti Raiden Claymores", "Remove matching local claymore touch handlers when they appear." },
        { "AntiTobi", "Anti Tobi Explosive Tags", "Remove matching local explosive-tag hitboxes when they appear." },
        { "AntiRisotto", "Anti Risotto Traps", "Remove matching local trap touch handlers when they appear." },
        { "RevealDeidara", "Reveal Deidara Mines", "Display locally hidden Deidara mine balls." },
        { "RevealRisotto", "Reveal Risotto Traps", "Make locally hidden Risotto traps partly visible." },
    }
    for _, item in ipairs(options) do
        if config[item[1]] == nil then config[item[1]] = false end
    end

    local watchers = {}
    local moved = {}
    local function disconnect(name)
        if watchers[name] then
            safeDisconnect(watchers[name])
            watchers[name] = nil
        end
    end
    local function enabled(name)
        return config[name] == true
    end
    local function removeTouch(object, delaySeconds)
        if not object or not object.Parent then return end
        local touch = object:FindFirstChild("TouchInterest", true)
        if not touch and delaySeconds and delaySeconds > 0 then
            touch = object:WaitForChild("TouchInterest", delaySeconds)
        end
        if touch then safeDestroy(touch) end
    end

    local function matchDeidara(object)
        if not object or object.Name ~= "Ball" then return false end
        return object:FindFirstChild("explode_1.wav") ~= nil
    end
    local function handleThrown(object)
        if not object or not object.Parent then return end
        local name = object.Name
        if enabled("AntiPools") and (name == "LavaPool" or name == "GrayFloor") then
            task.spawn(removeTouch, object, 1.25)
        elseif enabled("AntiGiorno") and object:IsA("BasePart") and (name == "Existing" or name:find("Flower", 1, true)) then
            task.spawn(removeTouch, object, 1.25)
        end
        if name:find("Server", 1, true) then
            if enabled("AntiRisotto") then task.spawn(removeTouch, object, 1.25) end
            if enabled("RevealRisotto") and object:IsA("BasePart") then
                pcall(function() object.Transparency = 0.5 end)
            end
        end
        if name == "Ball" and (enabled("AntiDeidara") or enabled("RevealDeidara")) then
            task.spawn(function()
                if not matchDeidara(object) then
                    object:WaitForChild("explode_1.wav", 1.5)
                end
                if not matchDeidara(object) or not object.Parent then return end
                if enabled("RevealDeidara") and object:IsA("BasePart") then
                    pcall(function() object.Transparency = 0 end)
                end
                if enabled("AntiDeidara") then
                    task.wait(0.5)
                    if enabled("AntiDeidara") then removeTouch(object, 0.25) end
                end
            end)
        end
    end
    local function needsThrown()
        for _, key in ipairs({"AntiPools", "AntiGiorno", "AntiDeidara", "AntiRisotto", "RevealDeidara", "RevealRisotto"}) do
            if enabled(key) then return true end
        end
        return false
    end
    local bindThrown
    bindThrown = function()
        local folder = Workspace:FindFirstChild("Thrown")
        if folder then
            disconnect("thrownWait")
            if not watchers.thrown then watchers.thrown = folder.ChildAdded:Connect(handleThrown) end
            for _, child in ipairs(folder:GetChildren()) do handleThrown(child) end
        elseif not watchers.thrownWait then
            watchers.thrownWait = Workspace.ChildAdded:Connect(function(child)
                if child.Name == "Thrown" and needsThrown() then bindThrown() end
            end)
        end
    end
    local function refreshThrown()
        if needsThrown() then bindThrown() else disconnect("thrown"); disconnect("thrownWait") end
    end

    local function handleCharacterChild(character, object)
        if not object then return end
        if object.Name == "Confuse" and enabled("AntiConfusion") then
            safeDestroy(object)
        elseif object.Name == "GotSlammed" and enabled("AntiDownslam") then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                local impulse = Instance.new("BodyVelocity")
                impulse.MaxForce = Vector3.new(0, 1e9, 0)
                impulse.P = 1250
                impulse.Velocity = Vector3.new(0, 140, 0)
                impulse.Parent = root
                game:GetService("Debris"):AddItem(impulse, 0.2)
            end
        end
    end
    local function bindCharacter(character)
        disconnect("charChild")
        if not character then return end
        watchers.charChild = character.ChildAdded:Connect(function(child)
            handleCharacterChild(character, child)
        end)
        if enabled("AntiConfusion") then
            local current = character:FindFirstChild("Confuse")
            if current then safeDestroy(current) end
        end
    end
    local function refreshCharacter()
        if enabled("AntiConfusion") or enabled("AntiDownslam") then
            if not watchers.characterAdded then
                watchers.characterAdded = LocalPlayer.CharacterAdded:Connect(bindCharacter)
            end
            bindCharacter(LocalPlayer.Character)
        else
            disconnect("charChild")
            disconnect("characterAdded")
        end
    end

    local function handleTobi(object)
        if object.Name ~= "ExplosiveTagTrap" or not enabled("AntiTobi") then return end
        task.spawn(function()
            local hitbox = object:FindFirstChild("HB") or object:WaitForChild("HB", 1.5)
            if enabled("AntiTobi") and hitbox then safeDestroy(hitbox) end
        end)
    end
    local function refreshTobi()
        if enabled("AntiTobi") then
            if not watchers.tobi then watchers.tobi = Workspace.ChildAdded:Connect(handleTobi) end
            for _, object in ipairs(Workspace:GetChildren()) do handleTobi(object) end
        else
            disconnect("tobi")
        end
    end

    local function handleRaiden(object)
        if object.Name ~= "Claymore" or not enabled("AntiRaiden") then return end
        task.spawn(function()
            removeTouch(object, 1.25)
            local toucher = object:FindFirstChild("Toucher") or object:WaitForChild("Toucher", 1.25)
            if enabled("AntiRaiden") and toucher then safeDestroy(toucher) end
        end)
    end
    local function bindRaiden(folder)
        if not folder then return end
        disconnect("raidenChild")
        watchers.raidenChild = folder.ChildAdded:Connect(handleRaiden)
        for _, child in ipairs(folder:GetChildren()) do handleRaiden(child) end
    end
    local function refreshRaiden()
        if enabled("AntiRaiden") then
            if not watchers.raidenFolder then
                watchers.raidenFolder = Workspace.ChildAdded:Connect(function(child)
                    if child.Name == "ClearEachMatch" then bindRaiden(child) end
                end)
            end
            bindRaiden(Workspace:FindFirstChild("ClearEachMatch"))
        else
            disconnect("raidenChild")
            disconnect("raidenFolder")
        end
    end

    local function swapLocalObject(key, name, newState)
        local first = game:GetService("ReplicatedFirst")
        if newState then
            local object = ReplicatedStorage:FindFirstChild(name)
            if object and not moved[key] then
                moved[key] = { Instance = object, Parent = object.Parent }
                pcall(function() object.Parent = first end)
            end
        elseif moved[key] then
            local original = moved[key]
            if original.Instance and original.Instance.Parent then
                pcall(function() original.Instance.Parent = original.Parent end)
            end
            moved[key] = nil
        end
    end
    local function refresh(key)
        if key == "AntiConfusion" or key == "AntiDownslam" then
            refreshCharacter()
        elseif key == "AntiTobi" then
            refreshTobi()
        elseif key == "AntiRaiden" then
            refreshRaiden()
        elseif key == "AntiSnail" then
            swapLocalObject(key, "BecomeSnail", enabled(key))
        elseif key == "AntiSubway" then
            swapLocalObject(key, "SubwayHit", enabled(key))
        else
            refreshThrown()
        end
    end

    local group = Tabs.Main:AddRightGroupbox("Anti")
    for _, item in ipairs(options) do
        local key = item[1]
        group:AddToggle("Obscura" .. key, {
            Text = item[2],
            Default = enabled(key),
            Tooltip = item[3],
            Callback = function(value)
                config[key] = value == true
                refresh(key)
            end
        })
        if key == "AntiRisotto" then group:AddLabel("Trap visibility") end
    end
    group:AddLabel("Solar Flare Blind: ASU has a toggle, but no handler")

    for _, item in ipairs(options) do
        if enabled(item[1]) then refresh(item[1]) end
    end
    table.insert(Runtime.cleanup, function()
        for name in pairs(watchers) do disconnect(name) end
        for key, name in pairs({AntiSnail = "BecomeSnail", AntiSubway = "SubwayHit"}) do
            swapLocalObject(key, name, false)
        end
    end)
end)()

local MenuGroup = Tabs["UI Settings"]:AddLeftGroupbox("Interface & Privacy")
MenuGroup:AddToggle("Streamproof", {
    Text = "Streamproof (hide UI + overlays)",
    Default = getgenv().UI.Streamproof,
    Tooltip = "Hides menu on load and hides Drawing/ESP/indicator overlays so they are less likely to show on stream. Does not hide the Roblox game itself from game capture.",
    Callback = function(value)
        getgenv().UI.Streamproof = value
        if value then
            pcall(function()
                if Library.Toggled or (Window.Holder and Window.Holder.Visible) then
                    Library:Toggle()
                end
            end)
        end
        __ObscuraFns.applyStreamproofVisuals()
        if not value then
            __ObscuraFns.updateFovCircle()
            if type(__ObscuraFns.refreshIndicator) == "function" then
                __ObscuraFns.refreshIndicator()
            end
        end
    end
})

local PerfGroup = Tabs["UI Settings"]:AddRightGroupbox("Graphics & Frame Rate")
getgenv().Performance = getgenv().Performance or {
    NoRender = false,
    Quality = 0,
    FpsCap = 0,
}

local function applyQualityLevel(value)
    local quality = math.floor(clamp(tonumber(value) or 0, 0, 10))
    local qualityName = quality == 10 and "Level10" or string.format("Level%02d", math.max(quality, 1))
    pcall(function()
        local rendering = settings().Rendering
        if quality <= 0 then
            rendering.QualityLevel = Enum.QualityLevel.Automatic
        else
            rendering.QualityLevel = Enum.QualityLevel[qualityName] or Enum.QualityLevel.Level01
        end
    end)
end

PerfGroup:AddToggle("NoRender", {
    Text = "Low detail (quality floor)",
    Default = getgenv().Performance.NoRender,
    Tooltip = "Forces lowest rendering quality via Roblox client settings.",
    Callback = function(value)
        getgenv().Performance.NoRender = value
        if value then
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
        else
            applyQualityLevel(getgenv().Performance.Quality)
        end
    end
})

PerfGroup:AddSlider("GraphicsQuality", {
    Text = "Quality Level",
    Default = getgenv().Performance.Quality,
    Min = 0,
    Max = 10,
    Rounding = 0,
    Tooltip = "0 = Automatic. 1-10 maps to QualityLevel when NoRender is off.",
    Callback = function(value)
        getgenv().Performance.Quality = value
        if not getgenv().Performance.NoRender then
            applyQualityLevel(value)
        end
    end
})

PerfGroup:AddToggle("VelocityStabilityMode", {
    Text = "Stability Mode (recommended)",
    Default = getgenv().Performance.StabilityMode,
    Tooltip = "Coalesces controller HUD image updates and reduces unused UI work. Does not change camera tracking or mouse tilt.",
    Callback = function(value)
        getgenv().Performance.StabilityMode = value
    end
})

PerfGroup:AddSlider("VelocityEspUpdateInterval", {
    Text = "ESP Refresh Interval",
    Default = getgenv().Performance.EspUpdateInterval,
    Min = 0.12,
    Max = 0.5,
    Rounding = 2,
    Suffix = " s",
    Tooltip = "When Stability Mode is on, higher values reduce ESP CPU cost but refresh overlays less often. 0.25 is recommended.",
    Callback = function(value)
        getgenv().Performance.EspUpdateInterval = value
    end
})

PerfGroup:AddSlider("FpsCap", {
    Text = "FPS Cap",
    Default = getgenv().Performance.FpsCap,
    Min = 0,
    Max = 240,
    Rounding = 0,
    Tooltip = "0 = no cap. Uses executor setfpscap when available.",
    Callback = function(value)
        getgenv().Performance.FpsCap = value
        pcall(function()
            if typeof(setfpscap) == "function" then
                setfpscap(value <= 0 and 999 or value)
            end
        end)
    end
})

;(function()
    local modeHud = (function()
        local playerGui = LocalPlayer:WaitForChild("PlayerGui")
        local enabled = false
        local listening = false
        local lastRefresh = 0
        local records = {}
        local addedConnection
        local heartbeatConnection
        local overlay = Instance.new("ScreenGui")
        overlay.Name = "VelocityModeDPadOverlay"
        overlay.ResetOnSpawn = false
        overlay.IgnoreGuiInset = false
        overlay.DisplayOrder = 50
        overlay.Enabled = false
        local previous = playerGui:FindFirstChild(overlay.Name)
        if previous then safeDestroy(previous) end
        overlay.Parent = playerGui

        local function visibleThroughAncestors(label)
            if not label or not label.Parent or not label.Visible then return false end
            local ancestor = label.Parent
            while ancestor and ancestor ~= playerGui do
                if ancestor:IsA("GuiObject") and not ancestor.Visible then return false end
                if ancestor:IsA("ScreenGui") and not ancestor.Enabled then return false end
                ancestor = ancestor.Parent
            end
            return ancestor == playerGui
        end

        local function findBar(label)
            local viewport = Camera and Camera.ViewportSize
            local xLimit = viewport and math.min(90, viewport.X * 0.08) or 90
            local position, size = label.AbsolutePosition, label.AbsoluteSize
            local rotation = (label.Rotation or 0) % 180
            local nearSide = position.X <= xLimit and (size.Y >= 90 or math.abs(rotation - 90) < 12)
            local node = label.Parent
            local horizontal, hScore = nil, math.huge
            local vertical, vScore = nil, math.huge
            for depth = 1, 10 do
                if not node or node == playerGui then break end
                if node:IsA("GuiObject") then
                    local p, s = node.AbsolutePosition, node.AbsoluteSize
                    if p.X >= -18 and p.X <= xLimit and s.X >= 18 and s.X <= 95
                        and s.Y >= 140 and s.Y >= s.X * 3 then
                        local score = math.abs(s.X - 36) + depth
                        if score < vScore then vertical, vScore = node, score end
                    end
                    if s.X >= 180 and s.Y >= 12 and s.Y <= 95 then
                        local score = math.abs(s.Y - 34) + depth * 2
                        if score < hScore then horizontal, hScore = node, score end
                    end
                end
                node = node.Parent
            end
            local side = nearSide or (vertical ~= nil and position.X < vertical.AbsolutePosition.X + vertical.AbsoluteSize.X + 38)
            return side, side and (vertical or label) or (horizontal or label)
        end

        local function rewritePrompt(label, rec, side)
            if rec.Writing or not label.Parent then return end
            local current = label.Text
            if current:find("PRESS G", 1, true) then
                rec.Original = current
            elseif rec.Applied and current ~= rec.Applied then
                rec.Original = current
                rec.Applied = nil
            end
            local replacement = side and "PRESS UP" or "D-PAD UP"
            local newText = current
            if current:find("PRESS G", 1, true) then
                newText = current:gsub("PRESS G", replacement)
            elseif current:find("D-PAD UP", 1, true) and side then
                newText = current:gsub("D-PAD UP", replacement)
            elseif current:find("PRESS UP", 1, true) and not side then
                newText = current:gsub("PRESS UP", replacement)
            end
            if newText ~= current then
                rec.Writing = true
                label.Text = newText
                rec.Writing = false
                rec.Applied = newText
            end
            rec.Side = side
        end

        local function removePrompt(label, rec, restore)
            if rec.Connection then safeDisconnect(rec.Connection); rec.Connection = nil end
            if restore and label.Parent and rec.Applied and label.Text == rec.Applied then
                rec.Writing = true
                label.Text = rec.Original
                rec.Writing = false
            end
            if rec.Icon then safeDestroy(rec.Icon); rec.Icon = nil end
            records[label] = nil
        end

        local function watchPrompt(label)
            if not listening or not label or not label.Parent then return end
            if not (label:IsA("TextLabel") or label:IsA("TextButton")) or records[label] then return end
            local content = label.Text
            if not (content:find("PRESS G", 1, true)
                or content:find("PRESS UP", 1, true)
                or content:find("D-PAD UP", 1, true)) then return end
            local rec = { Original = content, Writing = false, Side = nil }
            records[label] = rec
            rec.Connection = label:GetPropertyChangedSignal("Text"):Connect(function()
                if not listening or rec.Writing then return end
                local newContent = label.Text
                if newContent:find("PRESS G", 1, true)
                    or newContent:find("PRESS UP", 1, true)
                    or newContent:find("D-PAD UP", 1, true) then
                    local side = findBar(label)
                    rewritePrompt(label, rec, side)
                else
                    rec.Original = newContent
                    rec.Applied = nil
                    if rec.Icon then rec.Icon.Visible = false end
                end
            end)
            local side = findBar(label)
            rewritePrompt(label, rec, side)
        end

        local function startTracking()
            if listening then return end
            listening = true
            for _, item in ipairs(playerGui:GetDescendants()) do
                watchPrompt(item)
            end
            addedConnection = playerGui.DescendantAdded:Connect(function(item)
                if not listening then return end
                if item:IsA("TextLabel") or item:IsA("TextButton") then
                    watchPrompt(item)
                end
            end)
        end

        local function stopTracking()
            if addedConnection then safeDisconnect(addedConnection); addedConnection = nil end
            listening = false
            for label, rec in pairs(records) do
                removePrompt(label, rec, true)
            end
            if overlay.Enabled then overlay.Enabled = false end
        end

        local function refresh()
            local active = enabled and __ObscuraFns.isControllerSpoofActive()
            if not active then
                if listening then stopTracking() end
                return
            end
            if not listening then startTracking() end
            local now = os.clock()
            if now - lastRefresh < 0.35 then return end
            lastRefresh = now
            if overlay.Parent ~= playerGui then overlay.Parent = playerGui end
            local visibleCount = 0
            for label, rec in pairs(records) do
                if not label:IsDescendantOf(playerGui) then
                    removePrompt(label, rec, false)
                else
                    local show = visibleThroughAncestors(label)
                        and (label.Text:find("PRESS UP", 1, true)
                            or label.Text:find("D-PAD UP", 1, true))
                    if show then
                        local side, bar = findBar(label)
                        if side ~= rec.Side then rewritePrompt(label, rec, side) end
                        if not rec.Icon then
                            local icon = Instance.new("ImageLabel")
                            icon.Name = "DPadUpForMode"
                            icon.BackgroundTransparency = 1
                            icon.Image = "rbxasset://textures/ui/Controls/XboxController/DPadUp@3x.png"
                            icon.ScaleType = Enum.ScaleType.Fit
                            icon.ImageColor3 = Color3.fromRGB(216, 219, 226)
                            icon.ImageTransparency = 0.06
                            icon.ZIndex = 20
                            icon.Parent = overlay
                            rec.Icon = icon
                        end
                        local icon = rec.Icon
                        local p, s = bar.AbsolutePosition, bar.AbsoluteSize
                        local size = side and UDim2.fromOffset(44, 44) or UDim2.fromOffset(56, 56)
                        local position
                        if side then
                            position = UDim2.fromOffset(math.floor(math.max(0, p.X + s.X) + 16),
                                math.floor(p.Y + s.Y / 2 - 22))
                        else
                            position = UDim2.fromOffset(math.floor(p.X + s.X / 2 - 28),
                                math.floor(p.Y + s.Y + 14))
                        end
                        if icon.Size ~= size then icon.Size = size end
                        if icon.Position ~= position then icon.Position = position end
                        if not icon.Visible then icon.Visible = true end
                        visibleCount += 1
                    elseif rec.Icon and rec.Icon.Visible then
                        rec.Icon.Visible = false
                    end
                end
            end
            local shouldShow = visibleCount > 0
            if overlay.Enabled ~= shouldShow then overlay.Enabled = shouldShow end
        end

        return {
            Refresh = refresh,
            Destroy = function()
                if heartbeatConnection then
                    safeDisconnect(heartbeatConnection)
                    heartbeatConnection = nil
                end
                stopTracking()
                safeDestroy(overlay)
            end
        }
    end)()
    __ObscuraFns.refreshModePrompt = modeHud.Refresh
    table.insert(Runtime.cleanup, modeHud.Destroy)
end)()

;(function()
    local cfg = getgenv().Macro.InfinityBlue
    local hud, mainLabel, detailLabel
    local activeConnection, activeTarget
    local armedAt = -math.huge
    local lastCheck = -math.huge
    local lastAcquire = -math.huge
    local lastCooldownHudAt = -math.huge
    local previousDistance, previousSampleAt
    local lastStatus, lastDetail
    local trackedCharacter, trackedBackpack, trackedMove
    local cooldownValue, cooldownChanged = nil, false
    local characterAdded, characterRemoved, backpackAdded, backpackRemoved
    local moveCooldownConnection, characterConnection
    local inputConnection, buffEnabledConnection, trackedBuff
    local disposed = false

    local colors = {
        TP = Color3.fromRGB(102, 173, 255),
        EXTEND = Color3.fromRGB(169, 123, 255),
        WAIT = Color3.fromRGB(220, 220, 229),
    }

    local function ensureHud()
        if hud and hud.Parent then return end
        local rootGui = Instance.new("ScreenGui")
        rootGui.Name = "ObscuraBlueGuide"
        rootGui.ResetOnSpawn = false
        rootGui.IgnoreGuiInset = true
        rootGui.DisplayOrder = 130
        rootGui.Enabled = false
        rootGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

        local panel = Instance.new("Frame")
        panel.Name = "Panel"
        panel.AnchorPoint = Vector2.new(0.5, 1)
        panel.Position = UDim2.fromScale(0.5, 0.77)
        panel.Size = UDim2.fromOffset(270, 57)
        panel.BackgroundColor3 = Color3.fromRGB(18, 18, 27)
        panel.BackgroundTransparency = 0.13
        panel.BorderSizePixel = 0
        panel.Parent = rootGui
        local corners = Instance.new("UICorner")
        corners.CornerRadius = UDim.new(0, 8)
        corners.Parent = panel
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(126, 93, 225)
        stroke.Thickness = 1
        stroke.Parent = panel

        local title = Instance.new("TextLabel")
        title.Name = "Suggestion"
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(8, 4)
        title.Size = UDim2.new(1, -16, 0, 28)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 19
        title.Text = "WAIT"
        title.TextColor3 = colors.WAIT
        title.TextXAlignment = Enum.TextXAlignment.Center
        title.Parent = panel

        local detail = Instance.new("TextLabel")
        detail.Name = "Details"
        detail.BackgroundTransparency = 1
        detail.Position = UDim2.fromOffset(8, 32)
        detail.Size = UDim2.new(1, -16, 0, 19)
        detail.Font = Enum.Font.Gotham
        detail.TextSize = 11
        detail.Text = "Waiting for Blue state"
        detail.TextColor3 = Color3.fromRGB(187, 187, 203)
        detail.TextXAlignment = Enum.TextXAlignment.Center
        detail.Parent = panel

        hud, mainLabel, detailLabel = rootGui, title, detail
    end

    local function show(status, details)
        if not cfg.GuideEnabled then return end
        ensureHud()
        if not hud.Enabled then hud.Enabled = true end
        if lastStatus ~= status then
            mainLabel.Text = status == "TP" and "TP NOW" or (status == "EXTEND" and "EXTEND / VORTEX" or "WAIT")
            mainLabel.TextColor3 = colors[status] or colors.WAIT
            lastStatus = status
        end
        if lastDetail ~= details then
            detailLabel.Text = details
            lastDetail = details
        end
        cfg.GuideLastState = status
    end

    local function stopTracking()
        if activeConnection then
            safeDisconnect(activeConnection)
            activeConnection = nil
        end
        activeTarget = nil
        previousDistance, previousSampleAt = nil, nil
    end

    local function stop()
        stopTracking()
        if hud and hud.Parent then hud.Enabled = false end
        lastStatus, lastDetail = nil, nil
        cfg.GuideLastState = "OFF"
    end
    __ObscuraFns.stopInfinityBlueGuide = stop

    local function getBuff()
        local char = LocalPlayer.Character
        local buff = char and char:FindFirstChild("BlueBuff")
        if buff and buff:IsA("Highlight") and not buff.Enabled then return nil end
        return buff
    end

    local function hasUsingBlue()
        local char = LocalPlayer.Character
        return char ~= nil and char:FindFirstChild("UsingBlue") ~= nil
    end

    local function cooldownInProgress()
        return cooldownChanged and cooldownValue ~= nil and cooldownValue > 0 and cooldownValue <= 120
    end

    local function cooldownDetail()
        if cooldownInProgress() then
            return string.format("Blue cooldown %.1f (ESP attribute)", cooldownValue)
        end
        if cooldownChanged and cooldownValue == 0 then
            return "Blue cooldown cleared | awaiting buff"
        end
        return "Waiting for BlueBuff | cooldown not confirmed"
    end

    local function validTarget(character)
        if not character or not character:IsA("Model") or character == LocalPlayer.Character then return false end
        if character:FindFirstChild("NoTarg") or character:FindFirstChild("ForceUnlock") then return false end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root then return false end
        local player = Players:GetPlayerFromCharacter(character)
        if player and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team
            and getgenv().AimbotSettings.Team_Check then return false end
        return player ~= nil or character.Parent == LiveFolder
    end

    local function sample()
        local now = os.clock()
        if not cfg.GuideEnabled or now - armedAt > math.clamp(tonumber(cfg.GuideWindow) or 2.6, 1, 4) then
            stopTracking()
            if cfg.GuideEnabled then show("WAIT", cooldownDetail()) end
            return
        end
        if not getBuff() then
            show("WAIT", hasUsingBlue() and "Using Blue | waiting for buff" or cooldownDetail())
            return
        end
        local myCharacter = LocalPlayer.Character
        local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
        if not myRoot then show("WAIT", "Character unavailable") return end

        if not validTarget(activeTarget) then
            if now - lastAcquire < 0.3 then
                show("WAIT", "Acquiring target")
                return
            end
            lastAcquire = now
            local locked = LockedAimbotTarget
            if validTarget(locked) then
                activeTarget = locked
            else
                local closest = __ObscuraFns.getClosestAimbotTarget()
                if not validTarget(closest) then closest = __ObscuraFns.getClosestTarget() end
                activeTarget = validTarget(closest) and closest or nil
            end
            previousDistance, previousSampleAt = nil, nil
        end
        if not activeTarget then show("WAIT", "No valid target") return end

        local enemyRoot = activeTarget:FindFirstChild("HumanoidRootPart")
        if not enemyRoot then show("WAIT", "Target unavailable") return end
        local delta = enemyRoot.Position - myRoot.Position
        local planar = Vector3.new(delta.X, 0, delta.Z)
        local distance = planar.Magnitude
        local awaySpeed = 0
        if distance > 0.05 then
            local relativeVelocity = enemyRoot.AssemblyLinearVelocity - myRoot.AssemblyLinearVelocity
            awaySpeed = relativeVelocity:Dot(planar.Unit)
        end
        if previousDistance and previousSampleAt and now > previousSampleAt then
            awaySpeed = math.max(awaySpeed, (distance - previousDistance) / (now - previousSampleAt))
        end
        previousDistance, previousSampleAt = distance, now

        if now - armedAt < 0.18 then
            show("WAIT", "Blue buff active | checking spacing")
        elseif distance >= 11 and distance <= 32 and math.abs(delta.Y) <= 28 and (distance >= 17 or awaySpeed > 7) then
            show("TP", string.format("Buff active | target %.0f studs", distance))
        elseif distance <= 11 and math.abs(delta.Y) <= 13 and awaySpeed < 15 then
            show("EXTEND", string.format("Buff active | target %.0f studs", distance))
        else
            show("WAIT", string.format("Buff active | spacing %.0f studs", distance))
        end
    end

    local function arm()
        if not cfg.GuideEnabled or not getBuff() then return end
        stopTracking()
        armedAt = os.clock()
        lastCheck = -math.huge
        lastAcquire = -math.huge
        show("WAIT", "Blue buff detected | checking spacing")
        activeConnection = RunService.Heartbeat:Connect(function()
            local now = os.clock()
            if now - lastCheck < 0.12 then return end
            lastCheck = now
            sample()
        end)
    end

    local function onStateChanged()
        if not cfg.GuideEnabled or disposed then return end
        local char = LocalPlayer.Character
        local rawBuff = char and char:FindFirstChild("BlueBuff")
        if rawBuff ~= trackedBuff then
            safeDisconnect(buffEnabledConnection)
            buffEnabledConnection = nil
            trackedBuff = rawBuff
            if rawBuff and rawBuff:IsA("Highlight") then
                buffEnabledConnection = rawBuff:GetPropertyChangedSignal("Enabled"):Connect(onStateChanged)
            end
        end
        if getBuff() then
            if not activeConnection then arm() end
        else
            stopTracking()
            show("WAIT", hasUsingBlue() and "Using Blue | waiting for buff" or cooldownDetail())
        end
    end

    local function onCooldownChanged()
        local value = __ObscuraFns.readMoveCooldown(trackedMove)
        if cooldownValue ~= nil and value ~= nil and value ~= cooldownValue then
            cooldownChanged = true
        end
        cooldownValue = value
        local now = os.clock()
        if cfg.GuideEnabled and not getBuff() and (now - lastCooldownHudAt >= 0.3 or value == 0) then
            lastCooldownHudAt = now
            onStateChanged()
        end
    end

    local function bindMove()
        local char = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local candidate = (backpack and backpack:FindFirstChild("Blue"))
            or (char and char:FindFirstChild("Blue"))
        if candidate ~= trackedMove then
            safeDisconnect(moveCooldownConnection)
            moveCooldownConnection = nil
            trackedMove = candidate
            cooldownValue, cooldownChanged = nil, false
            if trackedMove then
                moveCooldownConnection = trackedMove:GetAttributeChangedSignal("COOLDOWN"):Connect(onCooldownChanged)
            end
        end
        onCooldownChanged()
    end

    local function bindCharacter()
        safeDisconnect(characterAdded)
        safeDisconnect(characterRemoved)
        safeDisconnect(backpackAdded)
        safeDisconnect(backpackRemoved)
        characterAdded, characterRemoved, backpackAdded, backpackRemoved = nil, nil, nil, nil
        trackedCharacter = LocalPlayer.Character
        trackedBackpack = LocalPlayer:FindFirstChildOfClass("Backpack")

        if trackedCharacter then
            characterAdded = trackedCharacter.ChildAdded:Connect(function(child)
                if child.Name == "Blue" then bindMove() end
                if child.Name == "BlueBuff" or child.Name == "UsingBlue" then onStateChanged() end
            end)
            characterRemoved = trackedCharacter.ChildRemoved:Connect(function(child)
                if child.Name == "Blue" then bindMove() end
                if child.Name == "BlueBuff" or child.Name == "UsingBlue" then onStateChanged() end
            end)
        end
        if trackedBackpack then
            backpackAdded = trackedBackpack.ChildAdded:Connect(function(child)
                if child.Name == "Blue" then bindMove() end
            end)
            backpackRemoved = trackedBackpack.ChildRemoved:Connect(function(child)
                if child.Name == "Blue" then bindMove() end
            end)
        end
        bindMove()
        onStateChanged()
    end

    local function disableWatchers()
        stop()
        safeDisconnect(characterAdded)
        safeDisconnect(characterRemoved)
        safeDisconnect(backpackAdded)
        safeDisconnect(backpackRemoved)
        safeDisconnect(moveCooldownConnection)
        safeDisconnect(characterConnection)
        safeDisconnect(inputConnection)
        safeDisconnect(buffEnabledConnection)
        buffEnabledConnection, trackedBuff = nil, nil
        characterAdded, characterRemoved, backpackAdded, backpackRemoved = nil, nil, nil, nil
        moveCooldownConnection, characterConnection, inputConnection = nil, nil, nil
        trackedCharacter, trackedBackpack, trackedMove = nil, nil, nil
        cooldownValue, cooldownChanged = nil, false
    end

    function __ObscuraFns.refreshInfinityBlueGuide()
        disableWatchers()
        if not cfg.GuideEnabled or disposed then return end
        characterConnection = LocalPlayer.CharacterAdded:Connect(function()
            stopTracking()
            task.defer(function()
                if cfg.GuideEnabled and not disposed then bindCharacter() end
            end)
        end)
        inputConnection = UserInputService.InputBegan:Connect(function(input, processed)
            if processed or UserInputService:GetFocusedTextBox() then return end
            if input.KeyCode == Enum.KeyCode.Three or input.KeyCode == Enum.KeyCode.ButtonR1 then
                if not getBuff() then
                    show("WAIT", cooldownInProgress() and cooldownDetail() or "Blue input | waiting for buff")
                elseif not activeConnection then
                    arm()
                end
            end
        end)
        bindCharacter()
    end

    table.insert(Runtime.cleanup, function()
        disposed = true
        disableWatchers()
        safeDestroy(hud)
        hud = nil
    end)
    __ObscuraFns.refreshInfinityBlueGuide()
end)()
;(function()
    local unloadButton = MenuGroup:AddButton("Unload", function()
        Library:Unload()
    end)
    unloadButton:AddTooltip("Stops the script and runs its cleanup handler.")
    local menuBindLabel = MenuGroup:AddLabel("Menu bind")
    menuBindLabel:AddKeyPicker("MenuKeybind", { Default = "LeftAlt", NoUI = true, Text = "Menu keybind" })
    __ObscuraFns.addKeyPickerTooltip(menuBindLabel, "Choose the key used to open or close the menu.")
end)()

Library.ToggleKeybind = Options and Options.MenuKeybind or nil

Library:OnUnload(function()
    if __ObscuraFns.cancelAutoParryReaction then
        __ObscuraFns.cancelAutoParryReaction(false)
    end
    for _, fn in ipairs(Runtime.cleanup) do pcall(fn) end
    __ObscuraFns.cleanupAttach()
    if AimbotRenderStepBound then
        RunService:UnbindFromRenderStep(AimbotRenderStepName)
        AimbotRenderStepBound = false
    end
    if FovDrawConnection then
        safeDisconnect(FovDrawConnection)
        FovDrawConnection = nil
    end
    LockedAimbotTarget = nil
    if FovCircle then
        pcall(function() FovCircle:Remove() end)
        FovCircle = nil
    end
    safeDestroy(indGui)
    getgenv().__AutoParryIndicatorLbl = nil
    safeDestroy(autoParrySound)
    autoParrySound = nil
    if AttachKeyConn then
        safeDisconnect(AttachKeyConn)
        AttachKeyConn = nil
    end
    if AttachKeyEndConn then
        safeDisconnect(AttachKeyEndConn)
        AttachKeyEndConn = nil
    end
    if AttachFocusConn then
        safeDisconnect(AttachFocusConn)
        AttachFocusConn = nil
    end
    if AttachCharacterConn then
        safeDisconnect(AttachCharacterConn)
        AttachCharacterConn = nil
    end
    if healthConnection then
        safeDisconnect(healthConnection)
        healthConnection = nil
    end
    clearParryImpactConnections()
    if inputChildConnection then
        safeDisconnect(inputChildConnection)
        inputChildConnection = nil
    end
    if inputRemovedConnection then
        safeDisconnect(inputRemovedConnection)
        inputRemovedConnection = nil
    end
    if backpackChildConnection then
        safeDisconnect(backpackChildConnection)
        backpackChildConnection = nil
    end
    if backpackRemovedConnection then
        safeDisconnect(backpackRemovedConnection)
        backpackRemovedConnection = nil
    end
    if playerInputAddedConnection then
        safeDisconnect(playerInputAddedConnection)
        playerInputAddedConnection = nil
    end
    if playerInputRemovedConnection then
        safeDisconnect(playerInputRemovedConnection)
        playerInputRemovedConnection = nil
    end
    if autoParryCharacterConnection then
        safeDisconnect(autoParryCharacterConnection)
        autoParryCharacterConnection = nil
    end
    if forceJumpBeganConn then
        safeDisconnect(forceJumpBeganConn)
        forceJumpBeganConn = nil
    end
    if forceJumpEndedConn then
        safeDisconnect(forceJumpEndedConn)
        forceJumpEndedConn = nil
    end
    if forceJumpCharacterConn then
        safeDisconnect(forceJumpCharacterConn)
        forceJumpCharacterConn = nil
    end
    if MacroInputConnection then
        safeDisconnect(MacroInputConnection)
        MacroInputConnection = nil
    end
    for _, connection in ipairs(Allconns) do
        safeDisconnect(connection)
    end
    __ObscuraFns.disconnectCurrentConnection()
    for _, connection in pairs(ESPPlayerConnections) do
        safeDisconnect(connection)
    end
    if espUpdateConnection then
        safeDisconnect(espUpdateConnection)
        espUpdateConnection = nil
    end
    for _, entry in pairs(ESPObjects) do
        if entry.Connection then
            safeDisconnect(entry.Connection)
        end
        if entry.Gui then
            safeDestroy(entry.Gui)
        end
    end
    for _, connection in ipairs(MiscConnections) do
        safeDisconnect(connection)
    end
    for image, original in pairs(originalActionImages) do
        if image and image.Parent then
            pcall(function() image.Image = original end)
        end
        originalActionImages[image] = nil
    end
    for _, tracked in pairs(trackedLocalSkillLabels) do
        if tracked.Label and tracked.Label.Parent then
            pcall(function()
                tracked.Label.TextTransparency = tracked.TextTransparency
                tracked.Label.TextStrokeTransparency = tracked.TextStrokeTransparency
            end)
        end
        if tracked.Icon then safeDestroy(tracked.Icon) end
    end
    for _, connection in ipairs(localSkillGuiConnections) do safeDisconnect(connection) end
    for _, tracked in pairs(trackedLocalSkillLabels) do safeDisconnect(tracked.Connection) end
    for _, connection in ipairs(Runtime.connections) do safeDisconnect(connection) end

    getgenv().Cursor.Enabled = false
    __ObscuraFns.applyCursor()
    if _G.__AimbotMouseConn then
        safeDisconnect(_G.__AimbotMouseConn)
    end
    if _G.__AimbotMouseConn2 then
        safeDisconnect(_G.__AimbotMouseConn2)
    end
    if _G.__VelocityAimFocusConn then
        safeDisconnect(_G.__VelocityAimFocusConn)
        _G.__VelocityAimFocusConn = nil
    end
    if _G.__VelocityAimRespawnConn then
        safeDisconnect(_G.__VelocityAimRespawnConn)
        _G.__VelocityAimRespawnConn = nil
    end
    if _G.__VelocityAimTiltConn then
        safeDisconnect(_G.__VelocityAimTiltConn)
        _G.__VelocityAimTiltConn = nil
    end
    __ObscuraFns.restoreAimbotCharacterRotation()
    __ObscuraFns.clearAimbotSelectionBoxSafely()
    if ClipRingGui then
        safeDestroy(ClipRingGui)
        ClipRingGui, ClipRingFrame = nil, nil
    end
    table.clear(ESPPlayerConnections)
    table.clear(ESPObjects)
    table.clear(MiscConnections)
    table.clear(Allconns)
    getgenv().__VelocityOptimizedLoaded = nil
end)

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("uwu")
SaveManager:SetFolder("uwu/ABA")

local function migrateUwuConfigs()
    if not (isfolder and isfile and readfile and writefile and listfiles) then return end
    local dest = "uwu/ABA/settings/"
    local sources = { "Velocity/ABA/settings", "stuffnstuff/ABA/settings" }
    for _, old in ipairs(sources) do
        local ok, paths = pcall(function() return isfolder(old) and listfiles(old) or {} end)
        if ok and type(paths) == "table" then
            for i = 1, math.min(#paths, 100) do
                local source = paths[i]
                if type(source) == "string" then
                    local filename = source:match("([^/\\]+)$")
                    if filename and (filename:sub(-5):lower() == ".json" or filename == "autoload.txt") then
                        local target = dest .. filename
                        pcall(function()
                            if not isfile(target) then writefile(target, readfile(source)) end
                        end)
                    end
                end
            end
        end
    end
end
pcall(migrateUwuConfigs)
pcall(function()
    if not isfolder("uwu/ABA/Macros") then makefolder("uwu/ABA/Macros") end
end)
SaveManager:BuildConfigSection(Tabs["UI Settings"])
ThemeManager:ApplyToTab(Tabs["UI Settings"])

Toggles.AimbotEnabled:OnChanged(function()
    __ObscuraFns.startAimbot()
end)
Options.AimbotInputMode:OnChanged(function()
    __ObscuraFns.startAimbot()
end)
Options.AimbotFOV:OnChanged(function()
    __ObscuraFns.updateFovCircle()
end)
Toggles.AimbotShowFov:OnChanged(function()
    __ObscuraFns.updateFovCircle()
end)

Toggles.AttachToBackEnabled:OnChanged(function(value)
    NewAttachConfig.Enabled = value
end)
Toggles.AttachNPC:OnChanged(function(value)
    NewAttachConfig.NPC = value
end)
Toggles.AttachIgnoreTeammates:OnChanged(function(value)
    NewAttachConfig.IgnoreTeammates = value
end)
Options.AttachBone:OnChanged(function(value)
    NewAttachConfig.Bone = value
end)
Options.AttachMaxDist:OnChanged(function(value)
    NewAttachConfig.MaxAttachDistance = value
end)

Toggles.AutoParryEnabled:OnChanged(function(value)
    __ObscuraFns.setAutoParryEnabled(value)
    __ObscuraFns.refreshIndicator()
end)
Toggles.AutoParryIndicator:OnChanged(function(value)
    getgenv().AutoParry.Indicator.Visible = value
    __ObscuraFns.refreshIndicator()
end)

if getgenv().AimbotSettings.Enabled then
    __ObscuraFns.startAimbot()
end

__ObscuraFns.attachToBackLoad()

pcall(function() SaveManager:LoadAutoloadConfig() end)
for _, item in ipairs({
    { "OsuCheck", getgenv().Macro.Tengen.AutoOsu },
    { "KokushiboCheck", getgenv().Macro.Kokushibo.AutoCheck },
    { "BlackFlashCheck", getgenv().BlackFlash.Universal },
}) do
    if item[2] then __ObscuraFns.setCharacterCheckEnabled(item[1], true) end
end
if getgenv().Macro.Nanami.Auto2 then
    __ObscuraFns.setNanamiAuto2Enabled(true)
end
__ObscuraFns.updateCutterState()
for _, item in ipairs({
    { "InfinityBluePreQDelay", "PreQDelayMs" },
    { "InfinityBlueFrameOffset", "QToBlueFrames" },
    { "InfinityBlueQHold", "QHoldMs" },
    { "InfinityBlue3Hold", "BlueHoldMs" },
}) do
    getgenv().Macro.InfinityBlue[item[2]] = 0
    local slider = Options and Options[item[1]]
    if slider and slider.SetValue then slider:SetValue(0) end
end

getgenv().AimbotSettings.TrackingMode = "Adaptive"
ObscuraBootStatus.Stage = "MenuReady"
getgenv().__VelocityOptimizedLoaded = true

task.defer(function()
    local ok, err = pcall(obscuraStartASUWatchers)
    ObscuraBootStatus.ChecksInstalled = ok
    if not ok then
        ObscuraBootStatus.CheckError = tostring(err)
       
    end
end)