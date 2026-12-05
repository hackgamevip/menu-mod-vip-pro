-- ============================================================================
-- MENU VIP PRO MAX V1.52.0 (LUXURY CYBER-GLASS & BENTO SIDEBAR EDITION)
-- ============================================================================
-- MỤC LỤC CẤU TRÚC CODE:
--   [PHẦN 01] Khởi tạo Services & Người chơi
--   [PHẦN 02] Quản lý vòng đời, Drag Manager, State, Theme & Config
--   [PHẦN 03] Giao diện chính (ScreenGui, Nút Rồng, Header, Sidebar & Tìm kiếm)
--   [PHẦN 04] Bộ Component UI 3D Cyber-Glass Neon (Toggle, Slider, Sub-Tab...)
--   [PHẦN 05] Tab 2 - Tính năng (Chống choáng, Noclip, Anti-Sit, ESP, XRay...)
--   [PHẦN 06] Tab 3 - Nhân vật (Bay, Tốc độ, Freecam, Safe Spot, FOV, Đèn...)
--   [PHẦN 07] Tab 4 - Tiện ích (Chủ đề & RGB, Anti-AFK, Server, Phím tắt nổi...)
--   [PHẦN 08] Tab 5 - Nhạc ID (Thùng rác 3 chế độ, Đổi bài, Âm lượng 0-10, Tự lọc)
--   [PHẦN 09] Tab 6 - TP Save (Lưu tọa độ theo PlaceId, ESP 3D & Auto Loop)
--   [PHẦN 10] Hệ thống quét Người chơi & Bot Map phụ (Dùng chung ESP & TP Player)
--   [PHẦN 11] Tab 7 - TP Người chơi (TP / Bay / Chạy đến, Xoay mặt, Xem góc nhìn)
--   [PHẦN 12] Tab 8 - Auto Skill (Bàn phím cơ 3D 4 cột, Combo/Burst, Hold chiêu)
--   [PHẦN 13] Tab 9 - Cấu hình & Giảm Lag (3 Preset, FPS Cap, Đồ họa, Culling)
--   [PHẦN 14] Tab 1 - Dashboard Bento & Quản lý Server
--   [PHẦN 14B] Tab 10 - Tab Mới 1 (Trống - chờ thêm tính năng)
--   [PHẦN 14C] Tab 11 - Mini Game (Chế độ khóa game chính & Kho Mini Game)
--   [PHẦN 15] Vòng lặp nền: Auto Click, Instant Prompt & Auto Collect
--   [PHẦN 16] Vòng lặp ESP, Hitbox & Vật lý chuyển động (Stepped / Heartbeat)
-- ============================================================================

-- ============================================================================
-- [PHẦN 01] KHỞI TẠO SERVICES & NGƯỜI CHƠI
-- ============================================================================
repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Vim = game:GetService("VirtualInputManager")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Stats = game:GetService("Stats")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer

-- ============================================================================
-- [PHẦN 02] QUẢN LÝ VÒNG ĐỜI, DRAG MANAGER, STATE, THEME & CONFIG
-- ============================================================================
pcall(function()
    if getgenv and type(getgenv) == "function" then
        local env = getgenv()
        if env and type(env.MenuVipProMaxCleanup) == "function" then
            pcall(env.MenuVipProMaxCleanup)
        end
    end
end)

local ScriptActive = true
local ActiveConnections = {}
local function trackConn(conn)
    if conn then table.insert(ActiveConnections, conn) end
    return conn
end

local DragHandlers = {}
local function registerDragHandler(targetInputGetter, onMove, onEnd)
    table.insert(DragHandlers, {
        getInput = targetInputGetter,
        onMove = onMove,
        onEnd = onEnd
    })
end

trackConn(UIS.InputChanged:Connect(function(input)
    if not ScriptActive then return end
    for _, h in ipairs(DragHandlers) do
        local activeInp = h.getInput()
        if activeInp and (input == activeInp or (activeInp.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            h.onMove(input)
        end
    end
end))

trackConn(UIS.InputEnded:Connect(function(input)
    if not ScriptActive then return end
    for _, h in ipairs(DragHandlers) do
        local activeInp = h.getInput()
        if activeInp and input == activeInp then
            h.onEnd(input)
        end
    end
end))

local State = {
    Instant = false, Noclip = false, LowGfx = false, Speed = false, Jump = false,
    InfJump = false, PlayerLight = false, ESP = false, AntiAfk = true, AntiStun = false,
    XRay = false, LockPosition = false, AutoCollect = false, Fly = false, FlySpeed = 50,
    SpinBot = false, SpinSpeed = 50, Hitbox = false, HitboxSize = 15, AutoClick = false, RGB = false,
    Reach = false, ReachSize = 15, AutoDash = false, DashSpeed = 10, AutoSave = false, Astral = false,
    ShiftLock = false, SpeedValue = 60, JumpValue = 120, LightRange = 60, LightBrightness = 3,
    MusicVolume = 1, MusicLoop = false, MusicShuffle = false, MusicSpeedIdx = 2, MusicEqIdx = 1, LightColorIdx = 1, ThemeIdx = 1, NoFog = false,
    FpsCapValue = 60, Disable3D = false, AfkModeScreen = false, RemoveTextures = false,
    HidePlayers = false, OptimizeTerrain = false, NoShadows = false,
    DisableParticles = false, DisablePostEffects = false, HidePetsAccessories = false, AutoClearRAM = false,
    AutoSkillMaster = true, AutoSkillDelay = 5, AutoSkillModeIdx = 1, AutoSkillHoldIdx = 1,
    AutoSkillPauseOnChat = true, AutoEquipNumberTools = false,
    AutoSkillZ = false, AutoSkillX = false, AutoSkillC = false, AutoSkillV = false,
    AutoSkillE = false, AutoSkillF = false, AutoSkillQ = false, AutoSkillR = false,
    AutoSkillG = false, AutoSkillT = false, AutoSkillY = false, AutoSkillB = false,
    AutoSkill1 = false, AutoSkill2 = false, AutoSkill3 = false, AutoSkill4 = false,
    AutoSkill5 = false, AutoSkill6 = false, AutoSkill7 = false, AutoSkill8 = false,
    TpPositionIdx = 1, TpMoveMethodIdx = 1, TpDistance = 4,
    TpSaveESP = false, TpSaveLoop = false, TpSaveLoopDelay = 2,
    AirWalk = false,
    HidePopups = false, MuteSFX = false, DisableAnims = false, DarkMap = false, DisableLights = false, GfxQualityLevel = 3,
    DistanceCulling = false, DistanceCullRange = 200, DisableHighlights = false,
    Freecam = false, FreecamSpeed = 60, AntiSit = false,
    CustomFOV = false, FovValue = 70,
    LookAtTarget = false,
    SafeSpotRetreat = false, SafeSpotHpPct = 30,
    QuickShortcuts = false, IncludeMatchBots = true,
    AutoReconnect = true, MiniGameLock = false
}

local Theme = {
    MainBg = Color3.fromRGB(12, 14, 22),
    SidebarBg = Color3.fromRGB(16, 18, 28),
    HeaderBg = Color3.fromRGB(20, 23, 35),
    ItemBg = Color3.fromRGB(23, 27, 40),
    ItemActive = Color3.fromRGB(22, 44, 42),
    Stroke = Color3.fromRGB(48, 56, 78),
    TextTitle = Color3.fromRGB(235, 242, 255),
    TextDim = Color3.fromRGB(142, 154, 178),
    AccentOn = Color3.fromRGB(46, 218, 142),
    AccentOff = Color3.fromRGB(235, 84, 104),
    Brand = Color3.fromRGB(78, 190, 255),
    BrandSoft = Color3.fromRGB(28, 52, 82)
}

local ThemePresets = {
    {Name = "🌌 Cyber Blue", Brand = Color3.fromRGB(88, 182, 242), Soft = Color3.fromRGB(32, 52, 76), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40)},
    {Name = "💜 Neon Purple", Brand = Color3.fromRGB(182, 120, 255), Soft = Color3.fromRGB(48, 32, 78), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40)},
    {Name = "💚 Emerald Matrix", Brand = Color3.fromRGB(56, 218, 148), Soft = Color3.fromRGB(24, 58, 44), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40)},
    {Name = "🌸 Crimson Rose", Brand = Color3.fromRGB(255, 105, 148), Soft = Color3.fromRGB(70, 28, 46), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40)},
    {Name = "✨ Luxury Gold", Brand = Color3.fromRGB(245, 192, 78), Soft = Color3.fromRGB(68, 52, 24), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40)},
    {Name = "🌈 Viền RGB", Brand = Color3.fromRGB(165, 130, 245), Soft = Color3.fromRGB(40, 32, 68), On = Color3.fromRGB(56, 204, 136), ActiveBg = Color3.fromRGB(24, 42, 40), IsRGB = true}
}

local PlayerLightColors = {
    {Name = "Trắng", Value = Color3.fromRGB(255, 255, 255)},
    {Name = "Đỏ", Value = Color3.fromRGB(255, 0, 0)},
    {Name = "Cam", Value = Color3.fromRGB(255, 128, 0)},
    {Name = "Vàng", Value = Color3.fromRGB(255, 255, 0)},
    {Name = "Xanh lá", Value = Color3.fromRGB(0, 255, 0)},
    {Name = "Xanh lơ", Value = Color3.fromRGB(0, 255, 255)},
    {Name = "Xanh dương", Value = Color3.fromRGB(0, 0, 255)},
    {Name = "Tím", Value = Color3.fromRGB(128, 0, 255)},
    {Name = "Hồng", Value = Color3.fromRGB(255, 105, 180)}
}

local TpPositions = {
    {Name = "Sau lưng", Upper = "SAU LƯNG", IsHorizontal = false, GetOffset = function(d) return CFrame.new(0, 0, d) end},
    {Name = "Trước mặt", Upper = "TRƯỚC MẶT", IsHorizontal = false, GetOffset = function(d) return CFrame.new(0, 0, -d) * CFrame.Angles(0, math.pi, 0) end},
    {Name = "Trên đầu", Upper = "TRÊN ĐẦU", IsHorizontal = true, GetOffset = function(d) return CFrame.new(0, d, 0) * CFrame.Angles(math.rad(-90), 0, 0) end},
    {Name = "Dưới chân", Upper = "DƯỚI CHÂN", IsHorizontal = true, GetOffset = function(d) return CFrame.new(0, -d, 0) * CFrame.Angles(math.rad(90), 0, 0) end}
}

local TpMoveMethods = {
    {Key = "tp", Name = "TP đến", Icon = "⚡", BtnOnce = "⚡ TP ĐẾN (1 LẦN)", BtnAuto = "🔁 AUTO TP"},
    {Key = "fly", Name = "Bay đến", Icon = "🕊️", BtnOnce = "🕊️ BAY ĐẾN (1 LẦN)", BtnAuto = "🔁 AUTO BAY"},
    {Key = "walk", Name = "Chạy đến", Icon = "🏃", BtnOnce = "🏃 CHẠY ĐẾN (1 LẦN)", BtnAuto = "🔁 AUTO CHẠY"}
}

local RGBElements = {}
local BrandCallbacks = {}
local SyncCallbacks = {}
local ActiveESPs = {}
local SavedTpESPs = {}
local originalHitboxSizes = {}
local originalToolSizes = {}
local cachedPrompts = {}
local xrayMats = {}
local OriginalGFX = {}

local function cleanRGBElements()
    local cleaned = {}
    for _, obj in ipairs(RGBElements) do
        if obj.Stroke and obj.Stroke.Parent then
            table.insert(cleaned, obj)
        end
    end
    RGBElements = cleaned
end

local function registerBrandUpdater(fn)
    table.insert(BrandCallbacks, fn)
end

local function getSoftBrandColor(c)
    local base = c or Theme.Brand
    return base:Lerp(Color3.fromRGB(195, 205, 222), 0.26)
end

local function isDragUpdateInput(input, activeInput)
    if not activeInput then return false end
    if input == activeInput then return true end
    if activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
        return true
    end
    return false
end

local function utf8SafeTruncate(str, maxChars)
    if not str then return "" end
    if type(utf8) == "table" and utf8.len and utf8.offset then
        local ok, len = pcall(utf8.len, str)
        if ok and len and len > maxChars then
            local byteOffset = utf8.offset(str, maxChars + 1)
            if byteOffset then
                return string.sub(str, 1, byteOffset - 1) .. ".."
            end
        end
    end
    return str
end

local function registerSync(varName, fn)
    if not SyncCallbacks[varName] then SyncCallbacks[varName] = {} end
    table.insert(SyncCallbacks[varName], fn)
end

local function fireSync(varName, isOn, instant)
    if SyncCallbacks[varName] then
        for _, fn in ipairs(SyncCallbacks[varName]) do
            pcall(fn, isOn, instant)
        end
    end
end

local guiParent = player:WaitForChild("PlayerGui")
pcall(function()
    if gethui and type(gethui) == "function" then
        local hui = gethui()
        if hui then guiParent = hui end
    elseif game:GetService("CoreGui") then
        guiParent = game:GetService("CoreGui")
    end
end)

pcall(function()
    for _, v in pairs(guiParent:GetChildren()) do
        if v.Name == "MenuVipProMax" then v:Destroy() end
    end
end)

local configFileName = "MenuVipProMax"
pcall(function()
    if isfile and isfile(configFileName) then
        local data = HttpService:JSONDecode(readfile(configFileName))
        for k, v in pairs(data) do if State[k] ~= nil then State[k] = v end end
    end
end)
-- Luôn tắt các chế độ khóa màn hình/camera khi vừa vào game để tránh bị kẹt do AutoSave
State.Freecam = false
State.MiniGameLock = false
if not TpPositions[State.TpPositionIdx] then State.TpPositionIdx = 1 end
if not TpMoveMethods[State.TpMoveMethodIdx] then State.TpMoveMethodIdx = 1 end
local MusicSpeedPresets = {
    {Name = "0.8x (Slowed)", Badge = "0.8x", Speed = 0.8},
    {Name = "1x (Chuẩn)", Badge = "1x", Speed = 1.0},
    {Name = "1.15x (Fast)", Badge = "1.15x", Speed = 1.15},
    {Name = "1.25x (Nightcore)", Badge = "1.25x", Speed = 1.25},
    {Name = "1.5x (Remix)", Badge = "1.5x", Speed = 1.5},
    {Name = "2x (Siêu tốc)", Badge = "2x", Speed = 2.0}
}
if not MusicSpeedPresets[State.MusicSpeedIdx] then State.MusicSpeedIdx = 2 end
State.MusicVolume = math.clamp(math.floor((tonumber(State.MusicVolume) or 1) + 0.5), 0, 10)
if not PlayerLightColors[State.LightColorIdx] then State.LightColorIdx = 1 end
if State.RGB and (not ThemePresets[State.ThemeIdx] or not ThemePresets[State.ThemeIdx].IsRGB) then State.ThemeIdx = #ThemePresets end
if not ThemePresets[State.ThemeIdx] then State.ThemeIdx = 1 end
do local p = ThemePresets[State.ThemeIdx]; Theme.Brand = p.Brand; Theme.BrandSoft = p.Soft; Theme.AccentOn = p.On; Theme.ItemActive = p.ActiveBg; State.RGB = p.IsRGB and true or false end

local function saveConfig()
    pcall(function() if writefile then writefile(configFileName, HttpService:JSONEncode(State)) end end)
end

local function addSoftGradient(parent, c1, c2, rot)
    local grad = Instance.new("UIGradient", parent)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2)
    })
    grad.Rotation = rot or 90
    return grad
end

local function getUniversalRoot(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Head")
        or char.PrimaryPart
        or char:FindFirstChildWhichIsA("BasePart")
end

local function getCharacterCFrame(char)
    if not char then return nil end
    local root = getUniversalRoot(char)
    if root then return root.CFrame end
    if char:IsA("Model") then
        local ok, cf = pcall(function() return char:GetPivot() end)
        if ok and cf then return cf end
    end
    return nil
end

-- ============================================================================
-- [PHẦN 03] GIAO DIỆN CHÍNH (SCREENGUI, NÚT RỒNG, HEADER, SIDEBAR & TÌM KIẾM)
-- ============================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "MenuVipProMax"
gui.ResetOnSpawn = false
gui.DisplayOrder = 99999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

local notifGui = Instance.new("Frame", gui)
notifGui.Size = UDim2.new(0, 200, 0.8, 0); notifGui.Position = UDim2.new(1, -210, 0.1, 0)
notifGui.BackgroundTransparency = 1; notifGui.ZIndex = 9999
local notifLayout = Instance.new("UIListLayout", notifGui)
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder; notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom; notifLayout.Padding = UDim.new(0, 6)

local function MakeToast(title, desc, color)
    local toast = Instance.new("Frame", notifGui)
    toast.Size = UDim2.new(1, 0, 0, 44); toast.BackgroundColor3 = Theme.HeaderBg
    toast.BackgroundTransparency = 1; Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke", toast); stroke.Color = color; stroke.Thickness = 1.1; stroke.Transparency = 1

    local glowBar = Instance.new("Frame", toast)
    glowBar.Size = UDim2.new(0, 3, 1, -12); glowBar.Position = UDim2.new(0, 6, 0, 6)
    glowBar.BackgroundColor3 = color; glowBar.BorderSizePixel = 0; Instance.new("UICorner", glowBar).CornerRadius = UDim.new(1, 0)
    glowBar.BackgroundTransparency = 1

    local tLabel = Instance.new("TextLabel", toast)
    tLabel.Size = UDim2.new(1, -22, 0, 16); tLabel.Position = UDim2.new(0, 15, 0, 5)
    tLabel.BackgroundTransparency = 1; tLabel.Text = title; tLabel.TextColor3 = color; tLabel.Font = Enum.Font.GothamBold; tLabel.TextSize = 10.5; tLabel.TextXAlignment = Enum.TextXAlignment.Left; tLabel.TextTransparency = 1

    local dLabel = Instance.new("TextLabel", toast)
    dLabel.Size = UDim2.new(1, -22, 0, 16); dLabel.Position = UDim2.new(0, 15, 0, 22)
    dLabel.BackgroundTransparency = 1; dLabel.Text = desc; dLabel.TextColor3 = Theme.TextTitle; dLabel.Font = Enum.Font.Gotham; dLabel.TextSize = 9.5; dLabel.TextXAlignment = Enum.TextXAlignment.Left; dLabel.TextTransparency = 1; dLabel.TextTruncate = Enum.TextTruncate.AtEnd

    TweenService:Create(toast, TweenInfo.new(0.25), {BackgroundTransparency = 0.05}):Play()
    TweenService:Create(stroke, TweenInfo.new(0.25), {Transparency = 0.2}):Play()
    TweenService:Create(glowBar, TweenInfo.new(0.25), {BackgroundTransparency = 0}):Play()
    TweenService:Create(tLabel, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
    TweenService:Create(dLabel, TweenInfo.new(0.25), {TextTransparency = 0}):Play()

    task.delay(2.2, function()
        TweenService:Create(toast, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.35), {Transparency = 1}):Play()
        TweenService:Create(glowBar, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
        TweenService:Create(tLabel, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
        TweenService:Create(dLabel, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
        task.wait(0.35); toast:Destroy()
    end)
end

local screenOverlay = Instance.new("Frame", gui)
screenOverlay.Size = UDim2.new(2, 0, 2, 0); screenOverlay.Position = UDim2.new(-0.5, 0, -0.5, 0)
screenOverlay.BackgroundColor3 = Color3.new(0, 0, 0); screenOverlay.ZIndex = 0; screenOverlay.Visible = false

-- Nút đóng/mở Menu hình Huy Hiệu Rồng 3D Glossy viền trắng (Mở: Rồng Lửa Đỏ Cam | Đóng: Rồng Tím Hắc Ám)
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.new(0, 48, 0, 48); openBtn.Position = UDim2.new(0, 14, 0.05, 0)
openBtn.Text = ""; openBtn.BackgroundColor3 = Color3.fromRGB(16, 10, 18); openBtn.BackgroundTransparency = 0
openBtn.AutoButtonColor = false; openBtn.ZIndex = 10
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Color = Color3.fromRGB(236, 242, 250); openStroke.Thickness = 2; openStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local syncDragonButtonState
do
    local innerSphere = Instance.new("Frame", openBtn)
    innerSphere.Size = UDim2.new(1, -6, 1, -6); innerSphere.Position = UDim2.new(0, 3, 0, 3)
    innerSphere.BackgroundColor3 = Color3.fromRGB(255, 255, 255); innerSphere.BorderSizePixel = 0; innerSphere.ZIndex = 11
    Instance.new("UICorner", innerSphere).CornerRadius = UDim.new(1, 0)

    local sphereGrad = Instance.new("UIGradient", innerSphere)
    sphereGrad.Rotation = 125

    local sphereRim = Instance.new("UIStroke", innerSphere)
    sphereRim.Thickness = 1; sphereRim.Transparency = 0.25

    -- 2 vệt bóng kính góc trên phải giống mẫu 1000085170.png
    local shineDot = Instance.new("Frame", innerSphere)
    shineDot.Size = UDim2.new(0, 4, 0, 4); shineDot.Position = UDim2.new(0.56, 0, 0.10, 0)
    shineDot.BorderSizePixel = 0; shineDot.BackgroundTransparency = 0.35; shineDot.ZIndex = 16
    Instance.new("UICorner", shineDot).CornerRadius = UDim.new(1, 0)

    local shineOval = Instance.new("Frame", innerSphere)
    shineOval.Size = UDim2.new(0, 8, 0, 4); shineOval.Position = UDim2.new(0.66, 0, 0.14, 0); shineOval.Rotation = 28
    shineOval.BorderSizePixel = 0; shineOval.BackgroundTransparency = 0.3; shineOval.ZIndex = 16
    Instance.new("UICorner", shineOval).CornerRadius = UDim.new(1, 0)

    local artHolder = Instance.new("Frame", innerSphere)
    artHolder.Size = UDim2.new(1, 0, 1, 0); artHolder.BackgroundTransparency = 1; artHolder.ZIndex = 12

    local bodyGrads = {}
    local function addDragonSeg(xScale, yScale, w, h, rot, radiusScale, zIdx)
        local seg = Instance.new("Frame", artHolder)
        seg.Size = UDim2.new(0, w, 0, h)
        seg.AnchorPoint = Vector2.new(0.5, 0.5)
        seg.Position = UDim2.new(xScale, 0, yScale, 0)
        if rot then seg.Rotation = rot end
        seg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        seg.BorderSizePixel = 0
        seg.ZIndex = zIdx or 14
        Instance.new("UICorner", seg).CornerRadius = UDim.new(radiusScale or 0.45, 0)
        local g = Instance.new("UIGradient", seg)
        g.Rotation = 90
        table.insert(bodyGrads, g)
        return seg
    end

    -- Thân rồng uốn hình chữ C (từ cổ xuống bụng và vút lên đuôi nhọn bên phải)
    addDragonSeg(0.36, 0.34, 8, 7, -25, 0.5, 14)
    addDragonSeg(0.28, 0.44, 8.5, 8, -50, 0.5, 14)
    addDragonSeg(0.25, 0.56, 8.5, 8, -80, 0.5, 14)
    addDragonSeg(0.29, 0.68, 8.5, 7.5, -115, 0.5, 14)
    addDragonSeg(0.38, 0.77, 9, 7, -145, 0.5, 14)
    addDragonSeg(0.50, 0.81, 9, 6.5, -175, 0.5, 14)
    addDragonSeg(0.62, 0.79, 8.5, 5.5, 155, 0.5, 14)
    addDragonSeg(0.72, 0.72, 7.5, 4.2, 130, 0.5, 14)
    addDragonSeg(0.78, 0.63, 6, 2.8, 110, 0.5, 14)

    -- 5 gai bờm sắc nhọn dọc sống lưng bên trái
    addDragonSeg(0.28, 0.27, 9, 3.2, 15, 0.45, 13)
    addDragonSeg(0.20, 0.36, 10, 3.4, -8, 0.45, 13)
    addDragonSeg(0.16, 0.48, 10, 3.4, -30, 0.45, 13)
    addDragonSeg(0.17, 0.61, 9.5, 3.2, -52, 0.45, 13)
    addDragonSeg(0.23, 0.73, 8.5, 3.0, -72, 0.45, 13)

    -- 2 sừng dài vuốt ngược lên đỉnh đầu
    addDragonSeg(0.39, 0.19, 12, 3.2, 32, 0.45, 14)
    addDragonSeg(0.29, 0.13, 6, 2.2, 40, 0.5, 14)
    addDragonSeg(0.49, 0.19, 9.5, 2.6, 40, 0.45, 13)

    -- Đầu rồng, hàm trên, mũi quặp và hàm dưới há rộng
    addDragonSeg(0.50, 0.29, 11, 5.8, 12, 0.4, 15)
    addDragonSeg(0.63, 0.34, 10.5, 4.6, 22, 0.4, 15)
    addDragonSeg(0.74, 0.38, 4.2, 3.8, 48, 0.35, 15)
    addDragonSeg(0.42, 0.39, 6.5, 2.8, -18, 0.45, 14)
    addDragonSeg(0.58, 0.46, 9.5, 3.2, 36, 0.4, 14)
    addDragonSeg(0.51, 0.49, 5, 2.2, -25, 0.45, 14)

    -- Răng nanh trên & dưới
    local fang1 = Instance.new("Frame", artHolder)
    fang1.Size = UDim2.new(0, 2, 0, 3); fang1.AnchorPoint = Vector2.new(0.5, 0.5); fang1.Position = UDim2.new(0.69, 0, 0.41, 0)
    fang1.Rotation = 15; fang1.BackgroundColor3 = Color3.fromRGB(255, 245, 220); fang1.BorderSizePixel = 0; fang1.ZIndex = 14
    Instance.new("UICorner", fang1).CornerRadius = UDim.new(0.4, 0)

    local fang2 = Instance.new("Frame", artHolder)
    fang2.Size = UDim2.new(0, 1.8, 0, 2.6); fang2.AnchorPoint = Vector2.new(0.5, 0.5); fang2.Position = UDim2.new(0.64, 0, 0.47, 0)
    fang2.Rotation = -15; fang2.BackgroundColor3 = Color3.fromRGB(255, 245, 220); fang2.BorderSizePixel = 0; fang2.ZIndex = 14
    Instance.new("UICorner", fang2).CornerRadius = UDim.new(0.4, 0)

    -- Mắt rồng phát sáng
    local eyeSocket = Instance.new("Frame", artHolder)
    eyeSocket.Size = UDim2.new(0, 5.2, 0, 2.5); eyeSocket.AnchorPoint = Vector2.new(0.5, 0.5)
    eyeSocket.Position = UDim2.new(0.57, 0, 0.31, 0); eyeSocket.Rotation = 22
    eyeSocket.BackgroundColor3 = Color3.fromRGB(20, 6, 12); eyeSocket.BorderSizePixel = 0; eyeSocket.ZIndex = 16
    Instance.new("UICorner", eyeSocket).CornerRadius = UDim.new(1, 0)

    local eyeGlow = Instance.new("Frame", eyeSocket)
    eyeGlow.Size = UDim2.new(0, 3.4, 0, 1.5); eyeGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    eyeGlow.Position = UDim2.new(0.55, 0, 0.5, 0); eyeGlow.BorderSizePixel = 0; eyeGlow.ZIndex = 17
    Instance.new("UICorner", eyeGlow).CornerRadius = UDim.new(1, 0)

    -- Luồng lửa phun ra từ miệng rồng (chỉ hiện khi Menu đang MỞ)
    local fireHolder = Instance.new("Frame", artHolder)
    fireHolder.Size = UDim2.new(1, 0, 1, 0); fireHolder.BackgroundTransparency = 1; fireHolder.ZIndex = 13

    local function addFlameTongue(xS, yS, w, h, rot, col1, col2, zI)
        local fl = Instance.new("Frame", fireHolder)
        fl.Size = UDim2.new(0, w, 0, h); fl.AnchorPoint = Vector2.new(0.5, 0.5)
        fl.Position = UDim2.new(xS, 0, yS, 0); fl.Rotation = rot
        fl.BackgroundColor3 = Color3.fromRGB(255, 255, 255); fl.BorderSizePixel = 0; fl.ZIndex = zI
        Instance.new("UICorner", fl).CornerRadius = UDim.new(0.5, 0)
        addSoftGradient(fl, col1, col2, 45)
    end
    addFlameTongue(0.71, 0.51, 13, 5.5, 32, Color3.fromRGB(255, 120, 20), Color3.fromRGB(220, 35, 10), 13)
    addFlameTongue(0.78, 0.58, 12, 6.5, 42, Color3.fromRGB(255, 95, 15), Color3.fromRGB(195, 20, 10), 13)
    addFlameTongue(0.74, 0.47, 10, 4.0, 18, Color3.fromRGB(255, 180, 30), Color3.fromRGB(245, 75, 15), 14)
    addFlameTongue(0.69, 0.50, 9.5, 3.8, 34, Color3.fromRGB(255, 245, 130), Color3.fromRGB(255, 165, 25), 15)
    addFlameTongue(0.77, 0.55, 8.5, 4.2, 38, Color3.fromRGB(255, 235, 95), Color3.fromRGB(255, 130, 20), 15)

    syncDragonButtonState = function(isOpen)
        fireHolder.Visible = isOpen
        if isOpen then
            -- Trạng thái MỞ: Rồng Lửa Đỏ Cam (giống hình trái trong 1000085170.png)
            sphereGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 22, 14)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(64, 10, 10)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 4, 6))
            })
            sphereRim.Color = Color3.fromRGB(225, 75, 35)
            shineDot.BackgroundColor3 = Color3.fromRGB(245, 110, 85)
            shineOval.BackgroundColor3 = Color3.fromRGB(245, 110, 85)
            eyeGlow.BackgroundColor3 = Color3.fromRGB(255, 245, 150)
            fang1.BackgroundColor3 = Color3.fromRGB(255, 235, 180)
            fang2.BackgroundColor3 = Color3.fromRGB(255, 235, 180)
            local dragonFireSeq = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 210, 55)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(250, 125, 22)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 42, 12))
            })
            for _, g in ipairs(bodyGrads) do g.Color = dragonFireSeq end
        else
            -- Trạng thái ĐÓNG: Rồng Tím Hắc Ám (giống hình phải trong 1000085170.png)
            sphereGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(86, 28, 155)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(36, 12, 74)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 4, 28))
            })
            sphereRim.Color = Color3.fromRGB(155, 85, 240)
            shineDot.BackgroundColor3 = Color3.fromRGB(165, 115, 240)
            shineOval.BackgroundColor3 = Color3.fromRGB(165, 115, 240)
            eyeGlow.BackgroundColor3 = Color3.fromRGB(255, 75, 245)
            fang1.BackgroundColor3 = Color3.fromRGB(235, 215, 255)
            fang2.BackgroundColor3 = Color3.fromRGB(235, 215, 255)
            local dragonPurpleSeq = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(225, 190, 255)),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(162, 105, 245)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(98, 48, 185))
            })
            for _, g in ipairs(bodyGrads) do g.Color = dragonPurpleSeq end
        end
        if not State.RGB then
            openStroke.Color = Color3.fromRGB(236, 242, 250)
        end
    end
    syncDragonButtonState(true)
end
local function clickAnimate(obj)
    local scale = obj:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", obj)
    TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 0.95}):Play()
    task.delay(0.08, function()
        if scale and scale.Parent then
            TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end
    end)
end

do
    local btnDragInput, btnDragStart, btnStartPos = nil, nil, nil
    openBtn.InputBegan:Connect(function(input)
        if not btnDragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            btnDragInput = input; btnDragStart = input.Position; btnStartPos = openBtn.Position
        end
    end)
    trackConn(UIS.InputChanged:Connect(function(input)
        if isDragUpdateInput(input, btnDragInput) then
            openBtn.Position = UDim2.new(btnStartPos.X.Scale, btnStartPos.X.Offset + (input.Position.X - btnDragStart.X), btnStartPos.Y.Scale, btnStartPos.Y.Offset + (input.Position.Y - btnDragStart.Y))
        end
    end))
    trackConn(UIS.InputEnded:Connect(function(input)
        if input == btnDragInput then btnDragInput = nil end
    end))
end
local OPEN_POS = UDim2.new(0.5, -220, 0.5, -166)
local CLOSE_POS = UDim2.new(0.5, -220, 1.25, 0)

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 440, 0, 332)
frame.Position = OPEN_POS
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.BackgroundTransparency = 0.02
frame.ZIndex = 10
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
addSoftGradient(frame, Color3.fromRGB(22, 26, 40), Color3.fromRGB(12, 14, 22), 135)

local frameStroke = Instance.new("UIStroke", frame); frameStroke.Color = Theme.Brand; frameStroke.Thickness = 1.5; frameStroke.Transparency = 0.2
table.insert(RGBElements, {Type = "Frame", Stroke = frameStroke})

local avatarStroke, titleLabel, headerStatText, refreshThemeVisuals
local page1, page2, page3, page4, page5, page6, page7, page8, page9, page10, page11
local onTab9Shown = nil
local opened = true
local frameScale = Instance.new("UIScale", frame)
do
    -- HEADER 3D CYBER-GLASS SANG TRỌNG VỚI DẢI LASER NEON ĐA SẮC
    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 38); header.BackgroundColor3 = Color3.fromRGB(255, 255, 255); header.BackgroundTransparency = 0; header.BorderSizePixel = 0; header.ZIndex = 11
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
    addSoftGradient(header, Color3.fromRGB(28, 34, 54), Color3.fromRGB(16, 19, 32), 90)

    local headerTopShine = Instance.new("Frame", header)
    headerTopShine.Size = UDim2.new(1, -24, 0, 1); headerTopShine.Position = UDim2.new(0, 12, 0, 1)
    headerTopShine.BackgroundColor3 = Color3.fromRGB(165, 225, 255); headerTopShine.BackgroundTransparency = 0.65; headerTopShine.BorderSizePixel = 0; headerTopShine.ZIndex = 12

    local headerCover = Instance.new("Frame", header)
    headerCover.Size = UDim2.new(1, 0, 0, 12); headerCover.Position = UDim2.new(0, 0, 1, -12); headerCover.BackgroundColor3 = Color3.fromRGB(16, 19, 32); headerCover.BorderSizePixel = 0; headerCover.ZIndex = 11

    local headerLine = Instance.new("Frame", header)
    headerLine.Size = UDim2.new(1, 0, 0, 1.6); headerLine.Position = UDim2.new(0, 0, 1, -1.6); headerLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255); headerLine.BorderSizePixel = 0; headerLine.ZIndex = 12
    local hLineGrad = Instance.new("UIGradient", headerLine)
    hLineGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 240, 255)),
        ColorSequenceKeypoint.new(0.5, Theme.Brand),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 75, 255))
    })

    local avatarImg = Instance.new("ImageLabel", header)
    avatarImg.Size = UDim2.new(0, 26, 0, 26); avatarImg.Position = UDim2.new(0, 10, 0.5, -13); avatarImg.BackgroundColor3 = Theme.ItemBg; avatarImg.ZIndex = 12
    pcall(function() avatarImg.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end)
    Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)
    avatarStroke = Instance.new("UIStroke", avatarImg); avatarStroke.Color = Theme.Brand; avatarStroke.Thickness = 1.5

    local onlineDot = Instance.new("Frame", avatarImg)
    onlineDot.Size = UDim2.new(0, 7, 0, 7); onlineDot.Position = UDim2.new(1, -6, 1, -6)
    onlineDot.BackgroundColor3 = Theme.AccentOn; onlineDot.ZIndex = 13
    Instance.new("UICorner", onlineDot).CornerRadius = UDim.new(1, 0)
    local dotStroke = Instance.new("UIStroke", onlineDot); dotStroke.Color = Theme.HeaderBg; dotStroke.Thickness = 1.3

    titleLabel = Instance.new("TextLabel", header)
    titleLabel.Size = UDim2.new(0, 175, 0, 16); titleLabel.Position = UDim2.new(0, 43, 0, 5); titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "⚡ MENU VIP PRO MAX"
    titleLabel.TextColor3 = Color3.fromRGB(210, 218, 232); titleLabel.Font = Enum.Font.GothamSemibold; titleLabel.TextSize = 11.5; titleLabel.TextXAlignment = Enum.TextXAlignment.Left; titleLabel.ZIndex = 12
    local titleGrad = Instance.new("UIGradient", titleLabel)
    titleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(210, 218, 232)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(152, 205, 224)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 152, 220))
    })

    local subTitleLabel = Instance.new("TextLabel", header)
    subTitleLabel.Size = UDim2.new(0, 180, 0, 12); subTitleLabel.Position = UDim2.new(0, 43, 0, 21); subTitleLabel.BackgroundTransparency = 1
    subTitleLabel.RichText = true; subTitleLabel.Text = "@" .. player.Name .. " • <font color='#48F0A8'>VIP PRO ACTIVE</font>"
    subTitleLabel.TextColor3 = Theme.TextDim; subTitleLabel.Font = Enum.Font.GothamSemibold; subTitleLabel.TextSize = 8.4; subTitleLabel.TextXAlignment = Enum.TextXAlignment.Left; subTitleLabel.ZIndex = 12

    local headerStatPill = Instance.new("Frame", header)
    headerStatPill.Size = UDim2.new(0, 102, 0, 22); headerStatPill.Position = UDim2.new(1, -218, 0.5, -11)
    headerStatPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); headerStatPill.ZIndex = 12
    Instance.new("UICorner", headerStatPill).CornerRadius = UDim.new(1, 0)
    addSoftGradient(headerStatPill, Color3.fromRGB(18, 22, 36), Color3.fromRGB(11, 14, 24), 90)
    local hspStroke = Instance.new("UIStroke", headerStatPill); hspStroke.Color = Color3.fromRGB(58, 125, 215); hspStroke.Thickness = 1; hspStroke.Transparency = 0.25

    headerStatText = Instance.new("TextLabel", headerStatPill)
    headerStatText.Size = UDim2.new(1, 0, 1, 0); headerStatText.BackgroundTransparency = 1
    headerStatText.RichText = true; headerStatText.Text = "<font color='#38CC88'>60 FPS</font> • <font color='#58B6F2'>0ms</font>"
    headerStatText.TextColor3 = Theme.TextTitle; headerStatText.Font = Enum.Font.GothamBold; headerStatText.TextSize = 9; headerStatText.ZIndex = 13

    -- Huy hiệu V1.52 nền tối sâu, chữ sáng rõ nét trên Mobile
    local verBadge = Instance.new("TextLabel", header)
    verBadge.Size = UDim2.new(0, 46, 0, 21); verBadge.Position = UDim2.new(1, -110, 0.5, -10.5)
    verBadge.BackgroundColor3 = Color3.fromRGB(18, 22, 36); verBadge.Text = "V1.52"; verBadge.TextColor3 = getSoftBrandColor(Theme.Brand)
    verBadge.Font = Enum.Font.GothamBold; verBadge.TextSize = 9.5; verBadge.ZIndex = 12
    Instance.new("UICorner", verBadge).CornerRadius = UDim.new(0, 7)
    local verStroke = Instance.new("UIStroke", verBadge); verStroke.Color = Theme.Brand; verStroke.Thickness = 1.0; verStroke.Transparency = 0.25

    local globalSearchBtn = Instance.new("TextButton", header)
    globalSearchBtn.Size = UDim2.new(0, 24, 0, 22); globalSearchBtn.Position = UDim2.new(1, -58, 0.5, -11)
    globalSearchBtn.BackgroundColor3 = Color3.fromRGB(22, 28, 44); globalSearchBtn.Text = "🔍"; globalSearchBtn.TextColor3 = Color3.fromRGB(168, 205, 228)
    globalSearchBtn.Font = Enum.Font.GothamSemibold; globalSearchBtn.TextSize = 10; globalSearchBtn.AutoButtonColor = false; globalSearchBtn.ZIndex = 12
    Instance.new("UICorner", globalSearchBtn).CornerRadius = UDim.new(0, 7)
    local gsStroke = Instance.new("UIStroke", globalSearchBtn); gsStroke.Color = Color3.fromRGB(68, 128, 195); gsStroke.Thickness = 0.95; gsStroke.Transparency = 0.25

    local minBtn = Instance.new("TextButton", header)
    minBtn.Size = UDim2.new(0, 24, 0, 22); minBtn.Position = UDim2.new(1, -29, 0.5, -11)
    minBtn.BackgroundColor3 = Color3.fromRGB(26, 32, 50); minBtn.Text = "—"; minBtn.TextColor3 = Color3.fromRGB(220, 238, 255)
    minBtn.Font = Enum.Font.GothamBlack; minBtn.TextSize = 11; minBtn.AutoButtonColor = false; minBtn.ZIndex = 12
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)
    local minStroke = Instance.new("UIStroke", minBtn); minStroke.Color = Color3.fromRGB(72, 138, 225); minStroke.Thickness = 1; minStroke.Transparency = 0.25

    do
        local dragInput, dragStart, startPos = nil, nil, nil
        header.InputBegan:Connect(function(input)
            if not dragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                dragInput = input; dragStart = input.Position; startPos = frame.Position
            end
        end)
        trackConn(UIS.InputChanged:Connect(function(input)
            if isDragUpdateInput(input, dragInput) then
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (input.Position.X - dragStart.X), startPos.Y.Scale, startPos.Y.Offset + (input.Position.Y - dragStart.Y))
                OPEN_POS = frame.Position
            end
        end))
        trackConn(UIS.InputEnded:Connect(function(input)
            if input == dragInput then dragInput = nil end
        end))
    end

    -- SIDEBAR BENTO PILL HIỆN ĐẠI (TỐI ƯU KHOẢNG THỞ 9 TAB KHÔNG CHẠM ĐÁY)
    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 114, 1, -38); sidebar.Position = UDim2.new(0, 0, 0, 38)
    sidebar.BackgroundColor3 = Theme.SidebarBg; sidebar.BorderSizePixel = 0; sidebar.ZIndex = 10
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 14)

    local sidebarPatchTop = Instance.new("Frame", sidebar)
    sidebarPatchTop.Size = UDim2.new(1, 0, 0, 14); sidebarPatchTop.Position = UDim2.new(0, 0, 0, 0)
    sidebarPatchTop.BackgroundColor3 = Theme.SidebarBg; sidebarPatchTop.BorderSizePixel = 0; sidebarPatchTop.ZIndex = 10

    local sidebarPatchRight = Instance.new("Frame", sidebar)
    sidebarPatchRight.Size = UDim2.new(0, 14, 1, 0); sidebarPatchRight.Position = UDim2.new(1, -14, 0, 0)
    sidebarPatchRight.BackgroundColor3 = Theme.SidebarBg; sidebarPatchRight.BorderSizePixel = 0; sidebarPatchRight.ZIndex = 10

    local sidebarDivider = Instance.new("Frame", sidebar)
    sidebarDivider.Size = UDim2.new(0, 1.5, 1, 0); sidebarDivider.Position = UDim2.new(1, -1.5, 0, 0)
    sidebarDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255); sidebarDivider.BorderSizePixel = 0; sidebarDivider.ZIndex = 11
    local sbDivGrad = Instance.new("UIGradient", sidebarDivider)
    sbDivGrad.Rotation = 90
    sbDivGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 235, 255)),
        ColorSequenceKeypoint.new(0.5, Theme.Brand),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 75, 255))
    })
    sbDivGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.5, 0.25),
        NumberSequenceKeypoint.new(1, 0.45)
    })

    local tabBar = Instance.new("ScrollingFrame", sidebar)
    tabBar.Size = UDim2.new(1, 0, 1, 0); tabBar.BackgroundTransparency = 1; tabBar.BorderSizePixel = 0; tabBar.ZIndex = 11
    tabBar.ScrollBarThickness = 0; tabBar.ScrollingDirection = Enum.ScrollingDirection.Y

    local tabPad = Instance.new("UIPadding", tabBar)
    tabPad.PaddingLeft = UDim.new(0, 6); tabPad.PaddingRight = UDim.new(0, 7)
    tabPad.PaddingTop = UDim.new(0, 4); tabPad.PaddingBottom = UDim.new(0, 4)

    local tabLayout = Instance.new("UIListLayout", tabBar)
    tabLayout.FillDirection = Enum.FillDirection.Vertical
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 2.5)
    tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        tabBar.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 8)
    end)

    -- Bộ vẽ 9 Biểu Tượng 3D Neon cho Sidebar theo đúng mẫu ảnh 3x3 (1000085240.png)
    local function drawSidebarNeonIcon(box, iconKey)
        local function part(xS, yS, wS, hS, col1, col2, rot, rad, zOff)
            local f = Instance.new("Frame", box)
            f.Size = UDim2.new(wS, 0, hS, 0)
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.new(xS, 0, yS, 0)
            if rot and rot ~= 0 then f.Rotation = rot end
            f.BackgroundColor3 = col2 and Color3.fromRGB(255, 255, 255) or col1
            f.BorderSizePixel = 0
            f.ZIndex = 13 + (zOff or 0)
            Instance.new("UICorner", f).CornerRadius = UDim.new(rad or 0.35, 0)
            if col2 then addSoftGradient(f, col1, col2, 90) end
            return f
        end

        local function ring(xS, yS, wS, hS, strokeCol, thick, rot, zOff)
            local r = Instance.new("Frame", box)
            r.Size = UDim2.new(wS, 0, hS, 0)
            r.AnchorPoint = Vector2.new(0.5, 0.5)
            r.Position = UDim2.new(xS, 0, yS, 0)
            if rot and rot ~= 0 then r.Rotation = rot end
            r.BackgroundTransparency = 1
            r.ZIndex = 13 + (zOff or 0)
            Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
            local st = Instance.new("UIStroke", r)
            st.Color = strokeCol; st.Thickness = thick or 1.2
            return r
        end

        if iconKey == "Info" then
            -- 1. THÔNG TIN: Bảng biểu đồ 4 cột cầu vồng + vòng chữ (i) xanh dương + quầng tím-xanh
            ring(0.5, 0.62, 0.92, 0.42, Color3.fromRGB(165, 95, 255), 1.2, -14, 0)
            local board = part(0.5, 0.48, 0.80, 0.68, Color3.fromRGB(20, 52, 115), Color3.fromRGB(12, 26, 68), -6, 0.22, 1)
            local bSt = Instance.new("UIStroke", board); bSt.Color = Color3.fromRGB(65, 195, 255); bSt.Thickness = 1.1
            ring(0.30, 0.44, 0.28, 0.28, Color3.fromRGB(85, 215, 255), 1.1, 0, 2)
            part(0.30, 0.46, 0.07, 0.14, Color3.fromRGB(160, 235, 255), nil, 0, 0.5, 3)
            part(0.46, 0.62, 0.10, 0.18, Color3.fromRGB(55, 210, 255), Color3.fromRGB(25, 135, 235), 0, 0.25, 2)
            part(0.58, 0.56, 0.10, 0.30, Color3.fromRGB(85, 245, 120), Color3.fromRGB(25, 175, 75), 0, 0.25, 2)
            part(0.70, 0.49, 0.10, 0.44, Color3.fromRGB(255, 225, 65), Color3.fromRGB(235, 145, 20), 0, 0.25, 2)
            part(0.82, 0.42, 0.10, 0.56, Color3.fromRGB(255, 95, 85), Color3.fromRGB(215, 25, 45), 0, 0.25, 2)
        elseif iconKey == "Feature" then
            -- 2. TÍNH NĂNG: Tia sét vàng cam giữa vòng xoáy điện xanh lam
            ring(0.5, 0.54, 0.86, 0.52, Color3.fromRGB(55, 185, 255), 1.4, -22, 0)
            ring(0.5, 0.48, 0.68, 0.68, Color3.fromRGB(35, 115, 235), 1.0, 15, 0)
            part(0.54, 0.32, 0.22, 0.48, Color3.fromRGB(255, 238, 85), Color3.fromRGB(245, 140, 20), 26, 0.3, 2)
            part(0.50, 0.49, 0.44, 0.17, Color3.fromRGB(255, 215, 55), Color3.fromRGB(240, 120, 15), -12, 0.3, 3)
            part(0.45, 0.67, 0.20, 0.48, Color3.fromRGB(255, 195, 45), Color3.fromRGB(230, 75, 15), 26, 0.3, 2)
        elseif iconKey == "Character" then
            -- 3. NHÂN VẬT: Người vàng chạy tốc độ + vệt gió vàng cam
            ring(0.52, 0.60, 0.88, 0.46, Color3.fromRGB(255, 155, 25), 1.3, -16, 0)
            part(0.24, 0.36, 0.32, 0.08, Color3.fromRGB(255, 215, 65), Color3.fromRGB(240, 125, 15), 0, 1, 1)
            part(0.20, 0.50, 0.36, 0.08, Color3.fromRGB(255, 195, 50), Color3.fromRGB(235, 105, 15), 0, 1, 1)
            part(0.24, 0.64, 0.28, 0.08, Color3.fromRGB(255, 175, 40), Color3.fromRGB(225, 85, 15), 0, 1, 1)
            -- Đầu, thân, tay & chân đang chạy
            part(0.68, 0.22, 0.24, 0.24, Color3.fromRGB(255, 235, 80), Color3.fromRGB(245, 155, 20), 0, 1, 3)
            part(0.56, 0.46, 0.18, 0.34, Color3.fromRGB(255, 215, 65), Color3.fromRGB(240, 130, 18), 28, 0.45, 2)
            part(0.72, 0.38, 0.24, 0.11, Color3.fromRGB(255, 220, 70), Color3.fromRGB(240, 135, 20), -35, 0.5, 2)
            part(0.42, 0.38, 0.22, 0.11, Color3.fromRGB(255, 205, 55), Color3.fromRGB(235, 115, 15), 35, 0.5, 2)
            part(0.66, 0.68, 0.14, 0.30, Color3.fromRGB(255, 205, 55), Color3.fromRGB(235, 110, 15), -28, 0.45, 2)
            part(0.40, 0.72, 0.30, 0.13, Color3.fromRGB(255, 190, 45), Color3.fromRGB(225, 95, 15), -32, 0.45, 2)
        elseif iconKey == "TpPlayer" then
            -- 4. TP PLAYER: Avatar người xanh dương trong vòng tròn + nút tam giác vàng cam góc phải dưới
            ring(0.48, 0.50, 0.84, 0.84, Color3.fromRGB(55, 195, 255), 1.3, 0, 0)
            part(0.44, 0.36, 0.32, 0.32, Color3.fromRGB(135, 225, 255), Color3.fromRGB(35, 135, 235), 0, 1, 2)
            part(0.44, 0.68, 0.54, 0.30, Color3.fromRGB(115, 210, 255), Color3.fromRGB(25, 115, 220), 0, 0.5, 2)
            -- Huy hiệu tam giác vàng cam góc dưới phải
            part(0.74, 0.66, 0.34, 0.34, Color3.fromRGB(255, 215, 65), Color3.fromRGB(235, 95, 15), 15, 0.3, 3)
            part(0.75, 0.66, 0.18, 0.18, Color3.fromRGB(255, 245, 155), nil, 45, 0.25, 4)
        elseif iconKey == "TpSave" then
            -- 5. TP SAVE: Ghim vị trí đỏ bóng (Pin) trên vòng tâm đỏ-cam-xanh
            ring(0.5, 0.74, 0.88, 0.34, Color3.fromRGB(65, 195, 255), 1.1, 0, 0)
            ring(0.5, 0.72, 0.62, 0.22, Color3.fromRGB(255, 135, 35), 1.2, 0, 1)
            part(0.5, 0.56, 0.24, 0.28, Color3.fromRGB(245, 55, 55), Color3.fromRGB(175, 15, 25), 45, 0.2, 2)
            part(0.5, 0.36, 0.46, 0.46, Color3.fromRGB(255, 85, 75), Color3.fromRGB(195, 18, 28), 0, 1, 3)
            part(0.42, 0.28, 0.14, 0.10, Color3.fromRGB(255, 215, 215), nil, -25, 1, 4)
        elseif iconKey == "AutoSkill" then
            -- 6. AUTO SKILL: Bàn phím RGB nghiêng viền xanh-tím
            ring(0.5, 0.56, 0.92, 0.44, Color3.fromRGB(215, 75, 255), 1.2, -16, 0)
            local kb = part(0.5, 0.50, 0.84, 0.56, Color3.fromRGB(28, 42, 95), Color3.fromRGB(16, 20, 52), -8, 0.22, 1)
            local kSt = Instance.new("UIStroke", kb); kSt.Color = Color3.fromRGB(65, 205, 255); kSt.Thickness = 1.1
            -- Hàng phím nhỏ & thanh Space cầu vồng
            part(0.28, 0.40, 0.13, 0.11, Color3.fromRGB(75, 215, 255), nil, -8, 0.25, 2)
            part(0.45, 0.38, 0.13, 0.11, Color3.fromRGB(95, 185, 255), nil, -8, 0.25, 2)
            part(0.62, 0.36, 0.13, 0.11, Color3.fromRGB(165, 115, 255), nil, -8, 0.25, 2)
            part(0.77, 0.34, 0.12, 0.11, Color3.fromRGB(225, 85, 245), nil, -8, 0.25, 2)
            part(0.54, 0.60, 0.46, 0.11, Color3.fromRGB(95, 245, 165), Color3.fromRGB(255, 185, 55), -8, 0.3, 2)
        elseif iconKey == "Music" then
            -- 7. NHẠC ID: Nốt nhạc đôi trắng-tím (♫) giữa vòng xoáy tím-xanh
            ring(0.5, 0.56, 0.90, 0.50, Color3.fromRGB(215, 75, 255), 1.3, -20, 0)
            ring(0.5, 0.48, 0.78, 0.44, Color3.fromRGB(55, 205, 255), 1.0, 18, 0)
            part(0.32, 0.70, 0.28, 0.22, Color3.fromRGB(250, 245, 255), Color3.fromRGB(195, 135, 255), -18, 1, 3)
            part(0.68, 0.64, 0.28, 0.22, Color3.fromRGB(250, 245, 255), Color3.fromRGB(195, 135, 255), -18, 1, 3)
            part(0.41, 0.46, 0.11, 0.46, Color3.fromRGB(250, 245, 255), Color3.fromRGB(205, 155, 255), 0, 0.3, 2)
            part(0.77, 0.40, 0.11, 0.46, Color3.fromRGB(250, 245, 255), Color3.fromRGB(205, 155, 255), 0, 0.3, 2)
            part(0.59, 0.24, 0.48, 0.16, Color3.fromRGB(255, 250, 255), Color3.fromRGB(210, 165, 255), -12, 0.35, 3)
        elseif iconKey == "Utility" then
            -- 8. TIỆN ÍCH: Cờ lê bạc chéo tua vít cán vàng trên nền bánh răng xanh
            ring(0.5, 0.5, 0.76, 0.76, Color3.fromRGB(55, 145, 235), 1.6, 0, 0)
            -- Tua vít chéo (45 độ) với cán vàng cam
            part(0.62, 0.38, 0.12, 0.52, Color3.fromRGB(185, 220, 255), nil, 45, 0.3, 1)
            part(0.34, 0.66, 0.24, 0.38, Color3.fromRGB(255, 205, 45), Color3.fromRGB(235, 105, 15), 45, 0.35, 2)
            -- Cờ lê bạc chéo ngược (-45 độ)
            part(0.52, 0.52, 0.18, 0.72, Color3.fromRGB(240, 248, 255), Color3.fromRGB(145, 175, 215), -45, 0.35, 3)
            part(0.30, 0.30, 0.28, 0.24, Color3.fromRGB(245, 250, 255), Color3.fromRGB(165, 195, 230), -45, 1, 3)
        elseif iconKey == "Config" then
            -- 9. CẤU HÌNH: Tên lửa trắng-đỏ phun lửa vàng cam trong vòng xoáy xanh
            ring(0.52, 0.56, 0.88, 0.46, Color3.fromRGB(45, 195, 255), 1.2, -25, 0)
            -- Lửa đuôi tên lửa
            part(0.26, 0.74, 0.26, 0.34, Color3.fromRGB(255, 235, 75), Color3.fromRGB(245, 85, 20), 45, 0.5, 1)
            -- Cánh đỏ 2 bên & mũi đỏ
            part(0.36, 0.44, 0.26, 0.14, Color3.fromRGB(245, 45, 75), nil, 15, 0.35, 1)
            part(0.56, 0.64, 0.14, 0.26, Color3.fromRGB(245, 45, 75), nil, 15, 0.35, 1)
            -- Thân tên lửa trắng bạc & mũi đỏ
            part(0.56, 0.44, 0.28, 0.58, Color3.fromRGB(248, 252, 255), Color3.fromRGB(185, 205, 235), 45, 0.45, 2)
            part(0.73, 0.27, 0.22, 0.24, Color3.fromRGB(255, 55, 65), Color3.fromRGB(195, 15, 35), 45, 0.4, 3)
            -- Cửa sổ tròn xanh dương
            part(0.58, 0.42, 0.17, 0.17, Color3.fromRGB(65, 185, 255), Color3.fromRGB(20, 75, 185), 0, 1, 4)
        elseif iconKey == "Extra1" then
            -- 10. TAB MỚI 1: Ngôi sao tinh thể 4 cánh xanh ngọc - cyan
            ring(0.5, 0.52, 0.86, 0.48, Color3.fromRGB(58, 225, 195), 1.2, -18, 0)
            part(0.5, 0.5, 0.24, 0.72, Color3.fromRGB(135, 250, 225), Color3.fromRGB(42, 185, 165), 0, 1, 2)
            part(0.5, 0.5, 0.72, 0.24, Color3.fromRGB(135, 250, 225), Color3.fromRGB(42, 185, 165), 0, 1, 2)
            part(0.5, 0.5, 0.22, 0.22, Color3.fromRGB(245, 255, 255), nil, 45, 0.4, 3)
        elseif iconKey == "MiniGame" then
            -- 11. MINI GAME: Tay cầm chơi game 3D Cyber-Neon tím-cyan nổi bật
            ring(0.5, 0.54, 0.90, 0.48, Color3.fromRGB(195, 92, 255), 1.2, -16, 0)
            local padBody = part(0.5, 0.50, 0.78, 0.44, Color3.fromRGB(58, 128, 235), Color3.fromRGB(138, 52, 225), 0, 0.45, 2)
            local pSt = Instance.new("UIStroke", padBody); pSt.Color = Color3.fromRGB(115, 235, 255); pSt.Thickness = 0.9
            part(0.30, 0.50, 0.16, 0.06, Color3.fromRGB(235, 248, 255), nil, 0, 0.4, 3)
            part(0.30, 0.50, 0.06, 0.16, Color3.fromRGB(235, 248, 255), nil, 0, 0.4, 3)
            part(0.65, 0.44, 0.10, 0.10, Color3.fromRGB(95, 245, 175), nil, 0, 1, 3)
            part(0.74, 0.55, 0.10, 0.10, Color3.fromRGB(255, 215, 85), nil, 0, 1, 3)
        end
    end

    local allTabs = {}
    local currentActiveTab = nil
    local function createTab(iconKey, name)
        local btn = Instance.new("TextButton", tabBar)
        btn.Size = UDim2.new(1, 0, 0, 23)
        btn.Text = ""; btn.BackgroundColor3 = Theme.BrandSoft
        btn.BackgroundTransparency = 1; btn.BorderSizePixel = 0; btn.AutoButtonColor = false; btn.ZIndex = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
        local tStroke = Instance.new("UIStroke", btn)
        tStroke.Color = Theme.Brand; tStroke.Thickness = 1; tStroke.Transparency = 1

        local indicator = Instance.new("Frame", btn)
        indicator.Size = UDim2.new(0, 3, 0, 13); indicator.Position = UDim2.new(0, 2, 0.5, -6.5)
        indicator.BackgroundColor3 = Theme.Brand; indicator.BorderSizePixel = 0; indicator.Visible = false; indicator.ZIndex = 12
        Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

        local iconBox = Instance.new("Frame", btn)
        iconBox.Size = UDim2.new(0, 18, 0, 18); iconBox.Position = UDim2.new(0, 6, 0.5, -9)
        iconBox.BackgroundColor3 = Color3.fromRGB(18, 22, 34); iconBox.BorderSizePixel = 0; iconBox.ZIndex = 12
        Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 5)
        local ibStroke = Instance.new("UIStroke", iconBox)
        ibStroke.Color = Theme.Brand; ibStroke.Thickness = 0.9; ibStroke.Transparency = 0.65

        drawSidebarNeonIcon(iconBox, iconKey)

        local txtLbl = Instance.new("TextLabel", btn)
        txtLbl.Size = UDim2.new(1, -30, 1, 0); txtLbl.Position = UDim2.new(0, 28, 0, 0)
        txtLbl.BackgroundTransparency = 1; txtLbl.Text = name; txtLbl.TextColor3 = Theme.TextDim
        txtLbl.Font = Enum.Font.GothamBold; txtLbl.TextSize = 9.2; txtLbl.TextXAlignment = Enum.TextXAlignment.Left; txtLbl.ZIndex = 12

        table.insert(allTabs, {Btn = btn, Ind = indicator, Txt = txtLbl, IconBox = iconBox, IconStroke = ibStroke, Stroke = tStroke})
        return btn, indicator, txtLbl
    end

    local tab1, ind1 = createTab("Info", "THÔNG TIN")
    local tab2, ind2 = createTab("Feature", "TÍNH NĂNG")
    local tab3, ind3 = createTab("Character", "NHÂN VẬT")
    local tab7, ind7 = createTab("TpPlayer", "TP PLAYER")
    local tab6, ind6 = createTab("TpSave", "TP SAVE")
    local tab8, ind8 = createTab("AutoSkill", "AUTO SKILL")
    local tab5, ind5 = createTab("Music", "NHẠC ID")
    local tab4, ind4 = createTab("Utility", "TIỆN ÍCH")
    local tab9, ind9 = createTab("Config", "CẤU HÌNH")
    local tab10, ind10 = createTab("Extra1", "TAB MỚI 1")
    local tab11, ind11 = createTab("MiniGame", "MINI GAME")

    -- Tự động giãn đều chiều cao & khoảng cách toàn bộ Tab bên Sidebar khi mở hoặc phóng to/thu nhỏ Menu
    local function updateSidebarProportions()
        local tabCount = math.max(1, #allTabs)
        local availH = math.max(254, frame.Size.Y.Offset - 38)
        local padY = math.clamp(math.floor((availH - 254) * 0.035) + 3, 3, 9)
        tabPad.PaddingTop = UDim.new(0, padY)
        tabPad.PaddingBottom = UDim.new(0, padY)
        local spacing = math.clamp(2.0 + ((availH - 254) * 0.015), 2.0, 5.5)
        tabLayout.Padding = UDim.new(0, spacing)
        local totalUsable = availH - (padY * 2) - (spacing * (tabCount - 1)) - 2
        local btnH = math.clamp(math.floor(totalUsable / tabCount), 20, 34)
        local boxSz = math.clamp(btnH - 5, 15, 22)
        local indH = math.clamp(btnH - 9, 11, 18)
        local txtSz = math.clamp(8.8 + ((btnH - 22) * 0.1), 8.6, 10.2)
        for _, item in ipairs(allTabs) do
            item.Btn.Size = UDim2.new(1, 0, 0, btnH)
            item.IconBox.Size = UDim2.new(0, boxSz, 0, boxSz)
            item.IconBox.Position = UDim2.new(0, 7, 0.5, -boxSz / 2)
            item.Txt.Position = UDim2.new(0, 11 + boxSz, 0, 0)
            item.Txt.Size = UDim2.new(1, -(13 + boxSz), 1, 0)
            item.Txt.TextSize = txtSz
            item.Ind.Position = UDim2.new(0, 2, 0.5, -indH / 2)
            if item.Ind.Visible then
                item.Ind.Size = UDim2.new(0, 3, 0, indH)
            end
        end
    end
    frame:GetPropertyChangedSignal("Size"):Connect(updateSidebarProportions)
    updateSidebarProportions()

    local pageContainer = Instance.new("Frame", frame)
    pageContainer.Size = UDim2.new(1, -114, 1, -38); pageContainer.Position = UDim2.new(0, 114, 0, 38)
    pageContainer.BackgroundTransparency = 1; pageContainer.ZIndex = 10

    local function createPage()
        local pg = Instance.new("ScrollingFrame", pageContainer)
        pg.Size = UDim2.new(1, 0, 1, 0); pg.BackgroundTransparency = 1
        pg.ScrollBarThickness = 3; pg.ScrollBarImageColor3 = Theme.Brand; pg.Visible = false; pg.BorderSizePixel = 0; pg.ZIndex = 10
        local layout = Instance.new("UIListLayout", pg)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center; layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder
        local pad = Instance.new("UIPadding", pg)
        pad.PaddingTop = UDim.new(0, 6); pad.PaddingBottom = UDim.new(0, 14)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pg.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20) end)
        return pg
    end

    page1, page2, page3, page4, page8, page9, page10, page11 = createPage(), createPage(), createPage(), createPage(), createPage(), createPage(), createPage(), createPage()

    page5 = Instance.new("Frame", pageContainer)
    page5.Size = UDim2.new(1, 0, 1, 0); page5.BackgroundTransparency = 1; page5.Visible = false; page5.ZIndex = 10
    local l5 = Instance.new("UIListLayout", page5); l5.HorizontalAlignment = Enum.HorizontalAlignment.Center; l5.Padding = UDim.new(0, 4); l5.SortOrder = Enum.SortOrder.LayoutOrder; Instance.new("UIPadding", page5).PaddingTop = UDim.new(0, 5)

    page6 = Instance.new("Frame", pageContainer)
    page6.Size = UDim2.new(1, 0, 1, 0); page6.BackgroundTransparency = 1; page6.Visible = false; page6.ZIndex = 10
    local l6 = Instance.new("UIListLayout", page6); l6.HorizontalAlignment = Enum.HorizontalAlignment.Center; l6.Padding = UDim.new(0, 5); l6.SortOrder = Enum.SortOrder.LayoutOrder; Instance.new("UIPadding", page6).PaddingTop = UDim.new(0, 6)

    page7 = Instance.new("Frame", pageContainer)
    page7.Size = UDim2.new(1, 0, 1, 0); page7.BackgroundTransparency = 1; page7.Visible = false; page7.ZIndex = 10
    local l7 = Instance.new("UIListLayout", page7); l7.HorizontalAlignment = Enum.HorizontalAlignment.Center; l7.Padding = UDim.new(0, 5); l7.SortOrder = Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding", page7).PaddingTop = UDim.new(0, 6)

    local function showTab(pg, tb, ind)
        currentActiveTab = tb
        for _, p in pairs({page1, page2, page3, page4, page5, page6, page7, page8, page9, page10, page11}) do p.Visible = false end
        for _, item in ipairs(allTabs) do
            local isSel = (item.Btn == tb)
            item.Txt.TextColor3 = isSel and Theme.TextTitle or Theme.TextDim
            TweenService:Create(item.Btn, TweenInfo.new(0.18), {
                BackgroundTransparency = isSel and 0.12 or 1,
                BackgroundColor3 = Theme.BrandSoft
            }):Play()
            TweenService:Create(item.IconBox, TweenInfo.new(0.18), {
                BackgroundColor3 = isSel and Color3.fromRGB(14, 18, 28) or Color3.fromRGB(20, 24, 36)
            }):Play()
            if item.IconStroke then
                TweenService:Create(item.IconStroke, TweenInfo.new(0.18), {
                    Transparency = isSel and 0.15 or 0.7,
                    Color = Theme.Brand
                }):Play()
            end
            TweenService:Create(item.Stroke, TweenInfo.new(0.18), {
                Transparency = isSel and 0.45 or 1,
                Color = Theme.Brand
            }):Play()
            item.Ind.BackgroundColor3 = Theme.Brand
            item.Ind.Visible = isSel
        end
        pg.Visible = true
        local targetIndH = math.clamp(tb.Size.Y.Offset - 10, 13, 18)
        ind.Position = UDim2.new(0, 2, 0.5, -targetIndH / 2)
        ind.Size = UDim2.new(0, 3, 0, 0)
        TweenService:Create(ind, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 3, 0, targetIndH)}):Play()

        if pg == page9 and onTab9Shown then
            task.spawn(onTab9Shown)
        end
    end

    refreshThemeVisuals = function()
        local preset = ThemePresets[State.ThemeIdx] or ThemePresets[1]
        State.RGB = preset.IsRGB and true or false
        Theme.Brand = preset.Brand
        Theme.BrandSoft = preset.Soft
        Theme.AccentOn = preset.On
        Theme.ItemActive = preset.ActiveBg

        if not State.RGB then
            titleLabel.TextColor3 = Theme.TextTitle
            frameStroke.Color = Theme.Brand
            avatarStroke.Color = Theme.Brand
            openStroke.Color = Color3.fromRGB(236, 242, 250)
        end
        verBadge.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
        verBadge.TextColor3 = getSoftBrandColor(Theme.Brand)
        verStroke.Color = Theme.Brand
        onlineDot.BackgroundColor3 = Theme.AccentOn
        hLineGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Brand),
            ColorSequenceKeypoint.new(0.5, Theme.AccentOn),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 115, 255))
        })
        for _, pg in pairs({page1, page2, page3, page4, page8, page9, page10, page11}) do
            pg.ScrollBarImageColor3 = Theme.Brand
        end
        for _, item in ipairs(allTabs) do
            local isSel = (item.Btn == currentActiveTab)
            item.Btn.BackgroundColor3 = Theme.BrandSoft
            item.Ind.BackgroundColor3 = Theme.Brand
            item.Stroke.Color = Theme.Brand
            item.IconBox.BackgroundColor3 = isSel and Color3.fromRGB(14, 18, 28) or Color3.fromRGB(20, 24, 36)
            if item.IconStroke then
                item.IconStroke.Color = Theme.Brand
                item.IconStroke.Transparency = isSel and 0.15 or 0.7
            end
        end
        cleanRGBElements()
        for _, obj in ipairs(RGBElements) do
            if obj.UseBrand then
                obj.DefaultColor = Theme.Brand
            end
            if not State.RGB and obj.Stroke and obj.Stroke.Parent then
                if obj.Type == "Frame" then
                    obj.Stroke.Color = Theme.Brand
                elseif obj.Type == "Toggle" then
                    obj.Stroke.Color = obj.State() and Color3.fromRGB(54, 140, 98) or Theme.Stroke
                elseif obj.Type == "Button" then
                    obj.Stroke.Color = obj.UseBrand and Theme.Brand or obj.DefaultColor
                elseif obj.Type == "Slider" or obj.Type == "Info" or obj.Type == "Container" then
                    obj.Stroke.Color = Theme.Stroke
                end
            end
        end
        for _, fn in ipairs(BrandCallbacks) do
            pcall(fn, Theme.Brand)
        end
        for k, _ in pairs(SyncCallbacks) do
            fireSync(k, State[k] and true or false, true)
        end
    end

    tab1.MouseButton1Click:Connect(function() clickAnimate(tab1); showTab(page1, tab1, ind1) end)
    tab2.MouseButton1Click:Connect(function() clickAnimate(tab2); showTab(page2, tab2, ind2) end)
    tab3.MouseButton1Click:Connect(function() clickAnimate(tab3); showTab(page3, tab3, ind3) end)
    tab4.MouseButton1Click:Connect(function() clickAnimate(tab4); showTab(page4, tab4, ind4) end)
    tab5.MouseButton1Click:Connect(function() clickAnimate(tab5); showTab(page5, tab5, ind5) end)
    tab6.MouseButton1Click:Connect(function() clickAnimate(tab6); showTab(page6, tab6, ind6) end)
    tab7.MouseButton1Click:Connect(function() clickAnimate(tab7); showTab(page7, tab7, ind7) end)
    tab8.MouseButton1Click:Connect(function() clickAnimate(tab8); showTab(page8, tab8, ind8) end)
    tab9.MouseButton1Click:Connect(function() clickAnimate(tab9); showTab(page9, tab9, ind9) end)
    tab10.MouseButton1Click:Connect(function() clickAnimate(tab10); showTab(page10, tab10, ind10) end)
    tab11.MouseButton1Click:Connect(function() clickAnimate(tab11); showTab(page11, tab11, ind11) end)

    -- THANH TÌM KIẾM TÍNH NĂNG NHANH TOÀN MENU (Bấm 🔍 trên Header)
    local searchOverlay = Instance.new("Frame", pageContainer)
    searchOverlay.Size = UDim2.new(1, -8, 1, -8); searchOverlay.Position = UDim2.new(0, 4, 0, 4)
    searchOverlay.BackgroundColor3 = Color3.fromRGB(14, 17, 27); searchOverlay.Visible = false; searchOverlay.ZIndex = 30
    Instance.new("UICorner", searchOverlay).CornerRadius = UDim.new(0, 10)
    local soStroke = Instance.new("UIStroke", searchOverlay); soStroke.Color = Color3.fromRGB(68, 158, 205); soStroke.Thickness = 1.1

    local soTop = Instance.new("Frame", searchOverlay)
    soTop.Size = UDim2.new(1, -12, 0, 26); soTop.Position = UDim2.new(0, 6, 0, 6)
    soTop.BackgroundColor3 = Color3.fromRGB(19, 23, 36); soTop.ZIndex = 31
    Instance.new("UICorner", soTop).CornerRadius = UDim.new(0, 7)
    local soTopStroke = Instance.new("UIStroke", soTop); soTopStroke.Color = Color3.fromRGB(58, 118, 178); soTopStroke.Thickness = 0.9

    local soInput = Instance.new("TextBox", soTop)
    soInput.Size = UDim2.new(1, -34, 1, 0); soInput.Position = UDim2.new(0, 8, 0, 0)
    soInput.BackgroundTransparency = 1; soInput.PlaceholderText = "Gõ tên tính năng cần tìm (vd: Fly, ESP, Lag, Nhạc)..."
    soInput.PlaceholderColor3 = Color3.fromRGB(130, 142, 165); soInput.Text = ""; soInput.TextColor3 = Color3.fromRGB(205, 215, 230)
    soInput.Font = Enum.Font.GothamSemibold; soInput.TextSize = 9.2; soInput.TextXAlignment = Enum.TextXAlignment.Left; soInput.ClearTextOnFocus = false; soInput.ZIndex = 32

    local soClose = Instance.new("TextButton", soTop)
    soClose.Size = UDim2.new(0, 22, 0, 20); soClose.Position = UDim2.new(1, -25, 0.5, -10)
    soClose.BackgroundColor3 = Color3.fromRGB(36, 24, 30); soClose.Text = "✕"; soClose.TextColor3 = Color3.fromRGB(220, 128, 140)
    soClose.Font = Enum.Font.GothamSemibold; soClose.TextSize = 9.5; soClose.AutoButtonColor = false; soClose.ZIndex = 32
    Instance.new("UICorner", soClose).CornerRadius = UDim.new(0, 5)

    local soScroll = Instance.new("ScrollingFrame", searchOverlay)
    soScroll.Size = UDim2.new(1, -12, 1, -40); soScroll.Position = UDim2.new(0, 6, 0, 36)
    soScroll.BackgroundTransparency = 1; soScroll.BorderSizePixel = 0; soScroll.ScrollBarThickness = 3; soScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; soScroll.CanvasSize = UDim2.new(0, 0, 0, 0); soScroll.ZIndex = 31
    local soLayout = Instance.new("UIListLayout", soScroll); soLayout.Padding = UDim.new(0, 4); soLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local function rebuildGlobalSearchResults()
        for _, ch in ipairs(soScroll:GetChildren()) do
            if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
        end
        local kw = string.lower((soInput.Text or ""):gsub("^%s*(.-)%s*$", "%1"))
        local tabMap = {
            {pg = page2, tb = tab2, ind = ind2, name = "TÍNH NĂNG"},
            {pg = page3, tb = tab3, ind = ind3, name = "NHÂN VẬT"},
            {pg = page4, tb = tab4, ind = ind4, name = "TIỆN ÍCH"},
            {pg = page5, tb = tab5, ind = ind5, name = "NHẠC ID"},
            {pg = page6, tb = tab6, ind = ind6, name = "TP SAVE"},
            {pg = page7, tb = tab7, ind = ind7, name = "TP PLAYER"},
            {pg = page8, tb = tab8, ind = ind8, name = "AUTO SKILL"},
            {pg = page9, tb = tab9, ind = ind9, name = "CẤU HÌNH"},
            {pg = page10, tb = tab10, ind = ind10, name = "TAB MỚI 1"},
            {pg = page11, tb = tab11, ind = ind11, name = "MINI GAME"}
        }
        local count = 0
        for _, tm in ipairs(tabMap) do
            for _, desc in ipairs(tm.pg:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Text and #desc.Text >= 3 then
                    local cleanTxt = desc.Text:gsub("<[^>]+>", "")
                    if kw == "" or string.find(string.lower(cleanTxt), kw, 1, true) then
                        if not string.find(cleanTxt, "◆") and cleanTxt ~= "ON" and cleanTxt ~= "OFF" and cleanTxt ~= "BẬT" and cleanTxt ~= "TẮT" and cleanTxt ~= "CHỌN" and cleanTxt ~= "ĐANG CHỌN" then
                            count = count + 1
                            if count <= 30 then
                                local resBtn = Instance.new("TextButton", soScroll)
                                resBtn.Size = UDim2.new(1, -4, 0, 26); resBtn.BackgroundColor3 = Color3.fromRGB(20, 25, 38)
                                resBtn.Text = ""; resBtn.AutoButtonColor = false; resBtn.ZIndex = 32
                                Instance.new("UICorner", resBtn).CornerRadius = UDim.new(0, 6)
                                local rSt = Instance.new("UIStroke", resBtn); rSt.Color = Color3.fromRGB(46, 56, 78); rSt.Thickness = 0.85

                                local rTitle = Instance.new("TextLabel", resBtn)
                                rTitle.Size = UDim2.new(1, -86, 1, 0); rTitle.Position = UDim2.new(0, 8, 0, 0); rTitle.BackgroundTransparency = 1
                                rTitle.Text = cleanTxt; rTitle.TextColor3 = Color3.fromRGB(195, 206, 222); rTitle.Font = Enum.Font.GothamMedium; rTitle.TextSize = 8.8
                                rTitle.TextXAlignment = Enum.TextXAlignment.Left; rTitle.TextTruncate = Enum.TextTruncate.AtEnd; rTitle.ZIndex = 33

                                local rTag = Instance.new("TextLabel", resBtn)
                                rTag.Size = UDim2.new(0, 74, 0, 16); rTag.Position = UDim2.new(1, -78, 0.5, -8)
                                rTag.BackgroundColor3 = Color3.fromRGB(14, 24, 38); rTag.Text = tm.name
                                rTag.TextColor3 = Color3.fromRGB(122, 188, 218); rTag.Font = Enum.Font.GothamSemibold; rTag.TextSize = 7.2; rTag.ZIndex = 33
                                Instance.new("UICorner", rTag).CornerRadius = UDim.new(0, 5)

                                resBtn.MouseButton1Click:Connect(function()
                                    clickAnimate(resBtn)
                                    searchOverlay.Visible = false
                                    showTab(tm.pg, tm.tb, tm.ind)
                                end)
                            end
                        end
                    end
                end
            end
        end
        if count == 0 then
            local emptyLbl = Instance.new("TextLabel", soScroll)
            emptyLbl.Size = UDim2.new(1, 0, 0, 32); emptyLbl.BackgroundTransparency = 1
            emptyLbl.Text = "Không tìm thấy tính năng phù hợp!"; emptyLbl.TextColor3 = Color3.fromRGB(140, 152, 175)
            emptyLbl.Font = Enum.Font.GothamMedium; emptyLbl.TextSize = 9; emptyLbl.ZIndex = 32
        end
    end

    soInput:GetPropertyChangedSignal("Text"):Connect(rebuildGlobalSearchResults)
    globalSearchBtn.MouseButton1Click:Connect(function()
        clickAnimate(globalSearchBtn)
        searchOverlay.Visible = not searchOverlay.Visible
        if searchOverlay.Visible then
            rebuildGlobalSearchResults()
            soInput:CaptureFocus()
        end
    end)
    soClose.MouseButton1Click:Connect(function()
        clickAnimate(soClose)
        searchOverlay.Visible = false
    end)
    showTab(page1, tab1, ind1)

    local currentMenuScale = 1

    -- Góc kéo phóng to / thu nhỏ Menu (Drag-to-Resize)
    local resizeHandle = Instance.new("TextButton", frame)
    resizeHandle.Name = "ResizeGrip"
    resizeHandle.Size = UDim2.new(0, 22, 0, 22)
    resizeHandle.Position = UDim2.new(1, -22, 1, -22)
    resizeHandle.BackgroundTransparency = 1
    resizeHandle.Text = "◢"
    resizeHandle.TextColor3 = getSoftBrandColor(Theme.Brand)
    resizeHandle.TextTransparency = 0.25
    resizeHandle.Font = Enum.Font.GothamBold
    resizeHandle.TextSize = 12
    resizeHandle.AutoButtonColor = false
    resizeHandle.ZIndex = 25

    registerBrandUpdater(function(newBrand)
        if resizeHandle and resizeHandle.Parent then
            resizeHandle.TextColor3 = getSoftBrandColor(newBrand)
        end
    end)

    do
        local resizingInput = nil
        local resizeStartPos = nil
        local startWidth, startHeight, startScale = 440, 332, 1
        local anchorAbsPos = nil
        local lastTapTick = 0

        resizeHandle.InputBegan:Connect(function(input)
            if not resizingInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                local now = tick()
                if now - lastTapTick < 0.32 then
                    lastTapTick = 0
                    currentMenuScale = 1
                    frameScale.Scale = 1
                    frame.Size = UDim2.new(0, 440, 0, 332)
                    frame.Position = UDim2.new(0.5, -220, 0.5, -166)
                    OPEN_POS = frame.Position
                    MakeToast("Kích thước Menu", "Đã khôi phục kích thước & căn giữa menu!", Theme.Brand)
                    return
                end
                lastTapTick = now

                resizingInput = input
                resizeStartPos = input.Position
                startWidth = frame.Size.X.Offset
                startHeight = frame.Size.Y.Offset
                startScale = currentMenuScale
                anchorAbsPos = frame.AbsolutePosition
                TweenService:Create(resizeHandle, TweenInfo.new(0.12), {TextTransparency = 0}):Play()
            end
        end)

        trackConn(UIS.InputChanged:Connect(function(input)
            if isDragUpdateInput(input, resizingInput) then
                local delta = input.Position - resizeStartPos
                local targetVisualW = math.clamp((startWidth * startScale) + delta.X, 310, 680)
                local targetVisualH = math.clamp((startHeight * startScale) + delta.Y, 206, 460)

                if targetVisualW < 440 or targetVisualH < 270 then
                    local scaleW = targetVisualW / 440
                    local scaleH = targetVisualH / 332
                    currentMenuScale = math.clamp(math.min(scaleW, scaleH), 0.70, 1.0)
                    frameScale.Scale = currentMenuScale
                    local unscaledW = math.clamp(math.floor(targetVisualW / currentMenuScale), 440, 680)
                    local unscaledH = math.clamp(math.floor(targetVisualH / currentMenuScale), 280, 460)
                    frame.Size = UDim2.new(0, unscaledW, 0, unscaledH)
                else
                    currentMenuScale = 1
                    frameScale.Scale = 1
                    frame.Size = UDim2.new(0, math.floor(targetVisualW), 0, math.floor(targetVisualH))
                end

                if anchorAbsPos and frame.Parent and frame.Parent:IsA("GuiBase2d") then
                    local parentAbs = frame.Parent.AbsolutePosition
                    frame.Position = UDim2.new(0, anchorAbsPos.X - parentAbs.X, 0, anchorAbsPos.Y - parentAbs.Y)
                    OPEN_POS = frame.Position
                end
            end
        end))

        trackConn(UIS.InputEnded:Connect(function(input)
            if input == resizingInput then
                resizingInput = nil
                TweenService:Create(resizeHandle, TweenInfo.new(0.2), {TextTransparency = 0.25}):Play()
            end
        end))
    end

    local function toggleMenuWindow()
        opened = not opened
        if syncDragonButtonState then syncDragonButtonState(opened) end
        if not State.RGB then
            openStroke.Color = Color3.fromRGB(236, 242, 250)
        end
        if opened then
            frameScale.Scale = currentMenuScale * 0.88
            TweenService:Create(frameScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = currentMenuScale}):Play()
        else
            TweenService:Create(frameScale, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = currentMenuScale * 0.88}):Play()
        end
        frame:TweenPosition(opened and OPEN_POS or CLOSE_POS, "Out", "Back", 0.36, true)
    end

    openBtn.MouseButton1Click:Connect(function() clickAnimate(openBtn); toggleMenuWindow() end)
    minBtn.MouseButton1Click:Connect(function() clickAnimate(minBtn); toggleMenuWindow() end)
end

-- ============================================================================
-- [PHẦN 04] BỘ COMPONENT UI 3D CYBER-GLASS NEON (TOGGLE, SLIDER, SUB-TAB...)
-- ============================================================================
local function splitLeadingIcon(rawText)
    local str = tostring(rawText or "")
    local sp = string.find(str, " ")
    if sp and sp > 1 and sp <= 12 then
        local firstTok = string.sub(str, 1, sp - 1)
        if not string.match(firstTok, "[A-Za-z0-9]") then
            local cleanTok = (firstTok == "•") and "⚡" or firstTok
            return cleanTok, string.sub(str, sp + 1)
        end
    end
    return "⚡", str
end

local function applyCyberSliderFillGrad(fillFrame, isActive)
    local g = fillFrame:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", fillFrame)
    g.Rotation = 0
    if isActive then
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 238, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(52, 232, 168)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(135, 255, 205))
        })
    else
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(68, 232, 255)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(78, 152, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(192, 85, 255))
        })
    end
end

local function createDivider(parent, text)
    local dFrame = Instance.new("Frame", parent)
    dFrame.Size = UDim2.new(0.94, 0, 0, 22); dFrame.BackgroundTransparency = 1; dFrame.ZIndex = 10

    local lineLeft = Instance.new("Frame", dFrame)
    lineLeft.Size = UDim2.new(1, 0, 0, 1.5); lineLeft.Position = UDim2.new(0, 0, 0.5, 0)
    lineLeft.BackgroundColor3 = Color3.fromRGB(255, 255, 255); lineLeft.BorderSizePixel = 0; lineLeft.ZIndex = 10
    local lineGrad = Instance.new("UIGradient", lineLeft)
    lineGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 235, 255)),
        ColorSequenceKeypoint.new(0.5, Theme.Brand),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 85, 255))
    })
    lineGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.92),
        NumberSequenceKeypoint.new(0.2, 0.28),
        NumberSequenceKeypoint.new(0.5, 0.05),
        NumberSequenceKeypoint.new(0.8, 0.28),
        NumberSequenceKeypoint.new(1, 0.92)
    })

    local pill = Instance.new("TextLabel", dFrame)
    pill.AutomaticSize = Enum.AutomaticSize.X; pill.Size = UDim2.new(0, 0, 0, 18)
    pill.AnchorPoint = Vector2.new(0.5, 0.5); pill.Position = UDim2.new(0.5, 0, 0.5, 0)
    pill.BackgroundColor3 = Color3.fromRGB(14, 18, 30); pill.Text = "  ◆ " .. text .. " ◆  "
    pill.TextColor3 = getSoftBrandColor(Theme.Brand); pill.Font = Enum.Font.GothamBold; pill.TextSize = 8.6; pill.ZIndex = 11
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    local pStroke = Instance.new("UIStroke", pill); pStroke.Color = Theme.Brand; pStroke.Thickness = 1; pStroke.Transparency = 0.32
    table.insert(RGBElements, {Type = "Button", Stroke = pStroke, DefaultColor = Theme.Brand, UseBrand = true})
    registerBrandUpdater(function(newBrand)
        if pill and pill.Parent then pill.TextColor3 = getSoftBrandColor(newBrand) end
    end)
    return dFrame
end

-- Hàm dựng Biểu tượng 4 Mũi Tên Đóng/Mở (KHÔNG khung vuông bao quanh, màu dịu không chói sáng)
local function createFourCornerArrowIcon(parent, sizePx, posUDim, anchorPt)
    local box = Instance.new("Frame", parent)
    box.Size = UDim2.new(0, sizePx, 0, sizePx)
    box.Position = posUDim
    if anchorPt then box.AnchorPoint = anchorPt end
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.ZIndex = 12

    local sc = sizePx / 22
    local expandLayer = Instance.new("Frame", box)
    expandLayer.Size = UDim2.new(1, 0, 1, 0)
    expandLayer.BackgroundTransparency = 1
    expandLayer.ZIndex = 13

    local collapseLayer = Instance.new("Frame", box)
    collapseLayer.Size = UDim2.new(1, 0, 1, 0)
    collapseLayer.BackgroundTransparency = 1
    collapseLayer.Visible = false
    collapseLayer.ZIndex = 13

    local function makeArrowBar(holder, w, h, xOff, yOff, rot, isCollapse)
        local p = Instance.new("Frame", holder)
        p.Size = UDim2.new(0, w * sc, 0, h * sc)
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Position = UDim2.new(0.5, xOff * sc, 0.5, yOff * sc)
        if rot and rot ~= 0 then p.Rotation = rot end
        p.BackgroundColor3 = isCollapse and Color3.fromRGB(168, 186, 218) or Color3.fromRGB(142, 192, 220)
        p.BorderSizePixel = 0
        p.ZIndex = 14
        Instance.new("UICorner", p).CornerRadius = UDim.new(0.45, 0)
        return p
    end

    for _, sx in ipairs({-1, 1}) do
        for _, sy in ipairs({-1, 1}) do
            local diagRot = (sx * sy > 0) and 45 or -45
            -- 1. Trạng thái ĐÓNG (4 mũi tên hướng RA NGOÀI 4 góc)
            makeArrowBar(expandLayer, 4.8, 1.9, sx * 5.0, sy * 6.5, 0, false)
            makeArrowBar(expandLayer, 1.9, 4.8, sx * 6.5, sy * 5.0, 0, false)
            makeArrowBar(expandLayer, 5.2, 1.9, sx * 4.1, sy * 4.1, diagRot, false)

            -- 2. Trạng thái MỞ (4 mũi tên chụm VÀO TRONG tâm)
            makeArrowBar(collapseLayer, 4.8, 1.9, sx * 3.8, sy * 2.2, 0, true)
            makeArrowBar(collapseLayer, 1.9, 4.8, sx * 2.2, sy * 3.8, 0, true)
            makeArrowBar(collapseLayer, 5.2, 1.9, sx * 4.8, sy * 4.8, diagRot, true)
        end
    end

    local function setExpanded(isOpen)
        expandLayer.Visible = not isOpen
        collapseLayer.Visible = isOpen
    end

    return box, setExpanded
end

local function createCycleBtn(parent, prefix, options, stateVar, callback)
    local _, cleanPrefix = splitLeadingIcon(prefix)
    local isOpen = false

    local cols = (#options >= 4) and 2 or 1
    local rows = math.ceil(#options / cols)
    local cellH = 26
    local padY = 4
    local subTotalH = rows * cellH + math.max(0, rows - 1) * padY + 12

    local btnFrame = Instance.new("Frame", parent)
    btnFrame.Size = UDim2.new(0.94, 0, 0, 34)
    btnFrame.BackgroundTransparency = 1
    btnFrame.ClipsDescendants = true
    btnFrame.ZIndex = 10

    local btn = Instance.new("TextButton", btnFrame)
    btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 11
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    addSoftGradient(btn, Color3.fromRGB(26, 31, 48), Color3.fromRGB(17, 20, 32), 90)
    local stroke = Instance.new("UIStroke", btn); stroke.Color = Theme.Stroke; stroke.Thickness = 1.05; stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    table.insert(RGBElements, {Type = "Button", Stroke = stroke, DefaultColor = Theme.Stroke, UseBrand = false})

    local prefixLbl = Instance.new("TextLabel", btn)
    prefixLbl.Size = UDim2.new(0.46, -12, 1, 0); prefixLbl.Position = UDim2.new(0, 12, 0, 0)
    prefixLbl.BackgroundTransparency = 1; prefixLbl.Text = cleanPrefix
    prefixLbl.TextColor3 = Color3.fromRGB(198, 206, 222); prefixLbl.Font = Enum.Font.GothamSemibold; prefixLbl.TextSize = 9.8
    prefixLbl.TextXAlignment = Enum.TextXAlignment.Left; prefixLbl.TextTruncate = Enum.TextTruncate.AtEnd; prefixLbl.ZIndex = 12

    -- Thanh hiển thị giá trị hiện tại + Nút 4 mũi tên không khung vuông ở bên phải
    local valPill = Instance.new("Frame", btn)
    valPill.Size = UDim2.new(0.52, -32, 0, 22); valPill.Position = UDim2.new(0.48, 0, 0.5, -11)
    valPill.BackgroundColor3 = Color3.fromRGB(14, 18, 30); valPill.BorderSizePixel = 0; valPill.ZIndex = 12
    Instance.new("UICorner", valPill).CornerRadius = UDim.new(0, 7)
    local vpStroke = Instance.new("UIStroke", valPill); vpStroke.Color = Theme.Stroke; vpStroke.Thickness = 0.9; vpStroke.Transparency = 0.25

    local valTxt = Instance.new("TextLabel", valPill)
    valTxt.Size = UDim2.new(1, -10, 1, 0); valTxt.Position = UDim2.new(0, 5, 0, 0)
    valTxt.BackgroundTransparency = 1; valTxt.TextColor3 = Color3.fromRGB(168, 192, 218)
    valTxt.Font = Enum.Font.GothamMedium; valTxt.TextSize = 8.6; valTxt.TextTruncate = Enum.TextTruncate.AtEnd; valTxt.ZIndex = 13

    local arrowIconBox, setArrowExpanded = createFourCornerArrowIcon(
        btn, 20, UDim2.new(1, -26, 0.5, -10)
    )

    -- TAB NHỎ BÊN TRONG MENU (Gọn gàng, không chữ gợi ý, không icon thừa, màu chữ dịu)
    local subTab = Instance.new("Frame", btnFrame)
    subTab.Size = UDim2.new(1, -4, 0, subTotalH)
    subTab.Position = UDim2.new(0, 2, 0, 38)
    subTab.BackgroundColor3 = Color3.fromRGB(13, 16, 26)
    subTab.Visible = false
    subTab.ZIndex = 11
    Instance.new("UICorner", subTab).CornerRadius = UDim.new(0, 9)
    local subStroke = Instance.new("UIStroke", subTab)
    subStroke.Color = Color3.fromRGB(58, 125, 175)
    subStroke.Thickness = 1.0
    subStroke.Transparency = 0.25

    local subGridHolder = Instance.new("Frame", subTab)
    subGridHolder.Size = UDim2.new(1, -12, 1, -12)
    subGridHolder.Position = UDim2.new(0, 6, 0, 6)
    subGridHolder.BackgroundTransparency = 1
    subGridHolder.ZIndex = 12

    local subGrid = Instance.new("UIGridLayout", subGridHolder)
    subGrid.CellSize = UDim2.new(cols == 2 and 0.488 or 1, 0, 0, cellH)
    subGrid.CellPadding = UDim2.new(0.024, 0, 0, padY)
    subGrid.SortOrder = Enum.SortOrder.LayoutOrder

    local optionCardRefs = {}

    local function stripIconForOption(rawName)
        local _, clean = splitLeadingIcon(tostring(rawName or ""))
        return clean
    end

    local function syncOptionSelectionVisuals()
        local curIdx = State[stateVar] or 1
        local curItem = options[curIdx] or options[1]
        valTxt.Text = stripIconForOption(curItem.Name)

        for idx, ref in ipairs(optionCardRefs) do
            local isSel = (idx == curIdx)
            ref.Btn.BackgroundColor3 = isSel and Color3.fromRGB(22, 40, 48) or Color3.fromRGB(19, 23, 36)
            ref.Stroke.Color = isSel and Color3.fromRGB(64, 152, 138) or Color3.fromRGB(42, 50, 72)
            ref.Stroke.Transparency = isSel and 0.15 or 0.45
            ref.Dot.BackgroundColor3 = isSel and Color3.fromRGB(92, 178, 148) or (ref.SwatchColor or Color3.fromRGB(72, 82, 108))
            ref.Label.TextColor3 = isSel and Color3.fromRGB(142, 202, 180) or Color3.fromRGB(182, 192, 210)
            ref.Badge.Text = isSel and "ĐANG CHỌN" or "CHỌN"
            ref.Badge.TextColor3 = isSel and Color3.fromRGB(115, 186, 160) or Color3.fromRGB(96, 108, 130)
        end
    end

    local function toggleSubTab(forceState)
        if forceState ~= nil then
            isOpen = forceState
        else
            isOpen = not isOpen
        end
        setArrowExpanded(isOpen)
        if not State.RGB then
            stroke.Color = isOpen and Color3.fromRGB(64, 148, 195) or Theme.Stroke
        end
        vpStroke.Color = isOpen and Color3.fromRGB(72, 156, 205) or Theme.Stroke

        if isOpen then
            subTab.Visible = true
            local targetH = 34 + 6 + subTotalH
            TweenService:Create(btnFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(0.94, 0, 0, targetH)
            }):Play()
            task.delay(0.19, function()
                if isOpen and parent and parent:IsA("ScrollingFrame") then
                    pcall(function()
                        local bottomY = btnFrame.AbsolutePosition.Y + targetH
                        local viewBottom = parent.AbsolutePosition.Y + parent.AbsoluteSize.Y
                        if bottomY > viewBottom then
                            local extra = bottomY - viewBottom + 14
                            TweenService:Create(parent, TweenInfo.new(0.18), {
                                CanvasPosition = Vector2.new(0, parent.CanvasPosition.Y + extra)
                            }):Play()
                        end
                    end)
                end
            end)
        else
            local tw = TweenService:Create(btnFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(0.94, 0, 0, 34)
            })
            tw:Play()
            task.delay(0.16, function()
                if not isOpen and subTab and subTab.Parent then
                    subTab.Visible = false
                end
            end)
        end
    end

    for idx, opt in ipairs(options) do
        local cleanOptName = stripIconForOption(opt.Name)
        local optBtn = Instance.new("TextButton", subGridHolder)
        optBtn.LayoutOrder = idx
        optBtn.Text = ""
        optBtn.AutoButtonColor = false
        optBtn.BackgroundColor3 = Color3.fromRGB(19, 23, 36)
        optBtn.ZIndex = 13
        Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 6)
        local oStroke = Instance.new("UIStroke", optBtn)
        oStroke.Thickness = 0.95

        local swatchCol = opt.Value or opt.Brand
        local dot = Instance.new("Frame", optBtn)
        dot.Size = UDim2.new(0, 7, 0, 7)
        dot.Position = UDim2.new(0, 8, 0.5, -3.5)
        dot.BackgroundColor3 = swatchCol or Color3.fromRGB(72, 82, 108)
        dot.BorderSizePixel = 0
        dot.ZIndex = 14
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local oLbl = Instance.new("TextLabel", optBtn)
        oLbl.Size = UDim2.new(1, -66, 1, 0)
        oLbl.Position = UDim2.new(0, 20, 0, 0)
        oLbl.BackgroundTransparency = 1
        oLbl.Text = cleanOptName
        oLbl.Font = Enum.Font.GothamMedium
        oLbl.TextSize = 8.6
        oLbl.TextXAlignment = Enum.TextXAlignment.Left
        oLbl.TextTruncate = Enum.TextTruncate.AtEnd
        oLbl.ZIndex = 14

        local oBadge = Instance.new("TextLabel", optBtn)
        oBadge.Size = UDim2.new(0, 44, 1, 0)
        oBadge.Position = UDim2.new(1, -48, 0, 0)
        oBadge.BackgroundTransparency = 1
        oBadge.Font = Enum.Font.GothamSemibold
        oBadge.TextSize = 7.0
        oBadge.TextXAlignment = Enum.TextXAlignment.Right
        oBadge.ZIndex = 14

        optionCardRefs[idx] = {
            Btn = optBtn,
            Stroke = oStroke,
            Dot = dot,
            Label = oLbl,
            Badge = oBadge,
            SwatchColor = swatchCol
        }

        optBtn.MouseButton1Click:Connect(function()
            clickAnimate(optBtn)
            State[stateVar] = idx
            syncOptionSelectionVisuals()
            if callback then pcall(callback, idx) end
            MakeToast("Đã chọn " .. cleanPrefix:gsub(":", ""), cleanOptName, Theme.AccentOn)
            if State.AutoSave then saveConfig() end
            toggleSubTab(false)
        end)
    end

    syncOptionSelectionVisuals()

    btn.MouseButton1Click:Connect(function()
        clickAnimate(arrowIconBox)
        toggleSubTab()
    end)

    return btnFrame
end

local function createToggle(parent, text, varName, callback)
    local iconGlyph, cleanTitle = splitLeadingIcon(text)
    local btnFrame = Instance.new("Frame", parent)
    btnFrame.Size = UDim2.new(0.94, 0, 0, 35); btnFrame.BackgroundTransparency = 1

    local btn = Instance.new("TextButton", btnFrame)
    btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 10
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    local cardGrad = addSoftGradient(btn, Color3.fromRGB(26, 31, 48), Color3.fromRGB(17, 20, 32), 90)
    local stroke = Instance.new("UIStroke", btn); stroke.Thickness = 1.05

    -- Vệt bóng kính mỏng phía trên thẻ 3D
    local topShine = Instance.new("Frame", btn)
    topShine.Size = UDim2.new(1, -18, 0, 1); topShine.Position = UDim2.new(0, 9, 0, 1)
    topShine.BackgroundColor3 = Color3.fromRGB(165, 225, 255); topShine.BackgroundTransparency = 0.82; topShine.BorderSizePixel = 0; topShine.ZIndex = 11

    local leftBar = Instance.new("Frame", btn)
    leftBar.Size = UDim2.new(0, 3.5, 0, 18); leftBar.Position = UDim2.new(0, 5, 0.5, -9)
    leftBar.BorderSizePixel = 0; leftBar.ZIndex = 11
    Instance.new("UICorner", leftBar).CornerRadius = UDim.new(1, 0)

    -- Hộp Icon 3D Cyber-Neon bên trái (đồng bộ với Sidebar)
    local iconBox = Instance.new("Frame", btn)
    iconBox.Size = UDim2.new(0, 24, 0, 24); iconBox.Position = UDim2.new(0, 13, 0.5, -12)
    iconBox.BackgroundColor3 = Color3.fromRGB(14, 18, 30); iconBox.BorderSizePixel = 0; iconBox.ZIndex = 11
    Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 7)
    local iconStroke = Instance.new("UIStroke", iconBox); iconStroke.Thickness = 0.95; iconStroke.Transparency = 0.25

    local iconShine = Instance.new("Frame", iconBox)
    iconShine.Size = UDim2.new(0, 6, 0, 2); iconShine.Position = UDim2.new(0, 3, 0, 2); iconShine.Rotation = -25
    iconShine.BackgroundColor3 = Color3.fromRGB(215, 245, 255); iconShine.BackgroundTransparency = 0.55; iconShine.BorderSizePixel = 0; iconShine.ZIndex = 12
    Instance.new("UICorner", iconShine).CornerRadius = UDim.new(1, 0)

    local iconLbl = Instance.new("TextLabel", iconBox)
    iconLbl.Size = UDim2.new(1, 0, 1, 0); iconLbl.BackgroundTransparency = 1
    iconLbl.Text = iconGlyph; iconLbl.TextColor3 = Theme.TextTitle; iconLbl.Font = Enum.Font.GothamBold; iconLbl.TextSize = 11.5; iconLbl.ZIndex = 12

    local title = Instance.new("TextLabel", btn)
    title.Size = UDim2.new(1, -102, 1, 0); title.Position = UDim2.new(0, 43, 0, 0)
    title.BackgroundTransparency = 1; title.Text = cleanTitle; title.TextColor3 = Theme.TextTitle
    title.Font = Enum.Font.GothamSemibold; title.TextSize = 10.2; title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd; title.ZIndex = 11

    -- Công tắc 3D Cyber-Neon có nhãn ON/OFF bên trong
    local switchTrack = Instance.new("Frame", btn)
    switchTrack.Size = UDim2.new(0, 44, 0, 20); switchTrack.Position = UDim2.new(1, -52, 0.5, -10)
    switchTrack.BorderSizePixel = 0; switchTrack.ZIndex = 11
    Instance.new("UICorner", switchTrack).CornerRadius = UDim.new(1, 0)
    local switchStroke = Instance.new("UIStroke", switchTrack); switchStroke.Thickness = 1.1; switchStroke.Transparency = 0.15

    local switchStateTxt = Instance.new("TextLabel", switchTrack)
    switchStateTxt.Size = UDim2.new(0, 22, 1, 0); switchStateTxt.BackgroundTransparency = 1
    switchStateTxt.Font = Enum.Font.GothamSemibold; switchStateTxt.TextSize = 7.2; switchStateTxt.ZIndex = 12

    local switchKnob = Instance.new("Frame", switchTrack)
    switchKnob.Size = UDim2.new(0, 14, 0, 14); switchKnob.BorderSizePixel = 0; switchKnob.ZIndex = 13
    Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)
    local knobStroke = Instance.new("UIStroke", switchKnob); knobStroke.Thickness = 1; knobStroke.Transparency = 0.25

    local active = State[varName] and true or false

    local function applyVisual(isOn, instant)
        active = isOn
        local tInfo = TweenInfo.new(instant and 0 or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local trackCol = isOn and Color3.fromRGB(22, 118, 92) or Color3.fromRGB(13, 16, 26)
        local knobCol = isOn and Color3.fromRGB(242, 255, 250) or Color3.fromRGB(138, 150, 174)
        local knobPos = isOn and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        local barCol = isOn and Color3.fromRGB(62, 238, 172) or Color3.fromRGB(58, 68, 92)
        local borderCol = isOn and Color3.fromRGB(58, 195, 145) or Theme.Stroke

        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, isOn and Color3.fromRGB(22, 52, 50) or Color3.fromRGB(26, 31, 48)),
            ColorSequenceKeypoint.new(1, isOn and Color3.fromRGB(14, 32, 34) or Color3.fromRGB(17, 20, 32))
        })

        switchStateTxt.Text = isOn and "ON" or "OFF"
        switchStateTxt.Position = isOn and UDim2.new(0, 4, 0, 0) or UDim2.new(1, -24, 0, 0)
        switchStateTxt.TextColor3 = isOn and Color3.fromRGB(142, 206, 176) or Color3.fromRGB(98, 110, 134)

        TweenService:Create(switchTrack, tInfo, {BackgroundColor3 = trackCol}):Play()
        TweenService:Create(switchStroke, tInfo, {Color = isOn and Color3.fromRGB(72, 242, 178) or Color3.fromRGB(48, 58, 82)}):Play()
        TweenService:Create(switchKnob, tInfo, {Position = knobPos, BackgroundColor3 = knobCol}):Play()
        TweenService:Create(knobStroke, tInfo, {Color = isOn and Color3.fromRGB(115, 255, 210) or Color3.fromRGB(75, 86, 112)}):Play()
        TweenService:Create(leftBar, tInfo, {BackgroundColor3 = barCol}):Play()
        TweenService:Create(iconBox, tInfo, {BackgroundColor3 = isOn and Color3.fromRGB(14, 36, 38) or Color3.fromRGB(14, 18, 30)}):Play()
        TweenService:Create(iconStroke, tInfo, {Color = isOn and Color3.fromRGB(68, 238, 175) or Color3.fromRGB(58, 115, 195)}):Play()
        TweenService:Create(title, tInfo, {TextColor3 = isOn and Color3.fromRGB(205, 216, 228) or Color3.fromRGB(186, 196, 214)}):Play()
        if not State.RGB then
            TweenService:Create(stroke, tInfo, {Color = borderCol}):Play()
        end
    end

    applyVisual(active, true)
    registerSync(varName, applyVisual)
    table.insert(RGBElements, {Type = "Toggle", Stroke = stroke, State = function() return State[varName] end})

    btn.MouseButton1Click:Connect(function()
        clickAnimate(btn)
        State[varName] = not State[varName]
        active = State[varName]
        fireSync(varName, active, false)
        if varName ~= "AutoSave" then
            if active then MakeToast("Đã Bật", text, Theme.AccentOn) else MakeToast("Đã Tắt", text, Theme.AccentOff) end
            if State.AutoSave then saveConfig() end
        end
        if callback then callback(active) end
    end)

    if active and callback then task.spawn(callback, active) end
    return btnFrame, applyVisual
end

local function createButton(parent, text, color, callback)
    local isBrandColor = (color == Theme.Brand)
    local iconGlyph, cleanTitle = splitLeadingIcon(text)
    local btnFrame = Instance.new("Frame", parent)
    btnFrame.Size = UDim2.new(0.94, 0, 0, 33); btnFrame.BackgroundTransparency = 1
    local btn = Instance.new("TextButton", btnFrame)
    btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 10
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    addSoftGradient(btn, Color3.fromRGB(28, 34, 52), Color3.fromRGB(18, 22, 35), 90)
    local stroke = Instance.new("UIStroke", btn); stroke.Color = color; stroke.Thickness = 1.1; stroke.Transparency = 0.22; stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local rgbEntry = {Type = "Button", Stroke = stroke, DefaultColor = color, UseBrand = isBrandColor}
    table.insert(RGBElements, rgbEntry)

    local iconBox = Instance.new("Frame", btn)
    iconBox.Size = UDim2.new(0, 22, 0, 22); iconBox.Position = UDim2.new(0, 8, 0.5, -11)
    iconBox.BackgroundColor3 = Color3.fromRGB(14, 18, 30); iconBox.BorderSizePixel = 0; iconBox.ZIndex = 11
    Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 6)
    local ibStroke = Instance.new("UIStroke", iconBox); ibStroke.Color = color; ibStroke.Thickness = 0.9; ibStroke.Transparency = 0.35

    local iconLbl = Instance.new("TextLabel", iconBox)
    iconLbl.Size = UDim2.new(1, 0, 1, 0); iconLbl.BackgroundTransparency = 1
    iconLbl.Text = iconGlyph; iconLbl.TextColor3 = Theme.TextTitle; iconLbl.Font = Enum.Font.GothamBold; iconLbl.TextSize = 11; iconLbl.ZIndex = 12

    local title = Instance.new("TextLabel", btn)
    title.Size = UDim2.new(1, -64, 1, 0); title.Position = UDim2.new(0, 36, 0, 0)
    title.BackgroundTransparency = 1; title.Text = cleanTitle
    title.TextColor3 = isBrandColor and getSoftBrandColor(color) or color
    title.Font = Enum.Font.GothamBold; title.TextSize = 10.0; title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 11

    local arrowBadge = Instance.new("TextLabel", btn)
    arrowBadge.Size = UDim2.new(0, 20, 0, 20); arrowBadge.Position = UDim2.new(1, -26, 0.5, -10)
    arrowBadge.BackgroundColor3 = Color3.fromRGB(14, 18, 30); arrowBadge.Text = "›"
    arrowBadge.TextColor3 = isBrandColor and getSoftBrandColor(color) or color
    arrowBadge.Font = Enum.Font.GothamBlack; arrowBadge.TextSize = 13; arrowBadge.ZIndex = 11
    Instance.new("UICorner", arrowBadge).CornerRadius = UDim.new(1, 0)

    if isBrandColor then
        registerBrandUpdater(function(newBrand)
            if title and title.Parent then title.TextColor3 = getSoftBrandColor(newBrand) end
            if arrowBadge and arrowBadge.Parent then arrowBadge.TextColor3 = getSoftBrandColor(newBrand) end
            if ibStroke and ibStroke.Parent then ibStroke.Color = newBrand end
        end)
    end
    btn.MouseButton1Click:Connect(function()
        local activeCol = isBrandColor and Theme.Brand or color
        clickAnimate(btn); if not State.RGB then TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Theme.TextTitle}):Play() end
        task.wait(0.15); if not State.RGB then TweenService:Create(stroke, TweenInfo.new(0.3), {Color = activeCol}):Play() end
        MakeToast("Đã thực thi", text, activeCol); callback()
    end)
    return btnFrame
end

local function createDualButtons(parent, text1, color1, cb1, text2, color2, cb2)
    local dFrame = Instance.new("Frame", parent)
    dFrame.Size = UDim2.new(0.94, 0, 0, 32); dFrame.BackgroundTransparency = 1
    local function makeBtn(xPos, txt, col, cb)
        local isBrandColor = (col == Theme.Brand)
        local btn = Instance.new("TextButton", dFrame)
        btn.Size = UDim2.new(0.486, 0, 1, 0); btn.Position = UDim2.new(xPos, 0, 0, 0); btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255); btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 10
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
        addSoftGradient(btn, Color3.fromRGB(28, 33, 50), Color3.fromRGB(18, 22, 34), 90)
        local stroke = Instance.new("UIStroke", btn); stroke.Color = col; stroke.Thickness = 1.1; stroke.Transparency = 0.24; stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        table.insert(RGBElements, {Type = "Button", Stroke = stroke, DefaultColor = col, UseBrand = isBrandColor})
        local title = Instance.new("TextLabel", btn)
        title.Size = UDim2.new(1, -8, 1, 0); title.Position = UDim2.new(0, 4, 0, 0); title.BackgroundTransparency = 1; title.Text = txt; title.TextColor3 = isBrandColor and getSoftBrandColor(col) or col; title.Font = Enum.Font.GothamBold; title.TextSize = 9.4; title.TextTruncate = Enum.TextTruncate.AtEnd; title.ZIndex = 10
        if isBrandColor then
            registerBrandUpdater(function(newBrand)
                if title and title.Parent then title.TextColor3 = getSoftBrandColor(newBrand) end
            end)
        end
        btn.MouseButton1Click:Connect(function()
            local activeCol = isBrandColor and Theme.Brand or col
            clickAnimate(btn); if not State.RGB then TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Theme.TextTitle}):Play() end
            task.wait(0.15); if not State.RGB then TweenService:Create(stroke, TweenInfo.new(0.3), {Color = activeCol}):Play() end
            if txt ~= "🗑️ XÓA TẤT CẢ" then MakeToast("Đã thực thi", txt, activeCol) end; cb()
        end)
    end
    makeBtn(0, text1, color1, cb1); makeBtn(0.514, text2, color2, cb2)
    return dFrame
end

local function createSlider(parent, text, min, max, varName, callback)
    local sFrame = Instance.new("Frame", parent)
    sFrame.Size = UDim2.new(0.94, 0, 0, 40); sFrame.BackgroundTransparency = 1
    local bg = Instance.new("Frame", sFrame); bg.Size = UDim2.new(1, 0, 1, 0); bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255); bg.ZIndex = 10
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 9)
    addSoftGradient(bg, Color3.fromRGB(26, 31, 48), Color3.fromRGB(17, 20, 32), 90)
    local stroke = Instance.new("UIStroke", bg); stroke.Color = Theme.Stroke; stroke.Thickness = 1.05
    table.insert(RGBElements, {Type = "Slider", Stroke = stroke})

    local titleLabel = Instance.new("TextLabel", bg)
    titleLabel.Size = UDim2.new(0.72, 0, 0, 18); titleLabel.Position = UDim2.new(0, 12, 0, 3)
    titleLabel.BackgroundTransparency = 1; titleLabel.Text = text; titleLabel.TextColor3 = Theme.TextTitle
    titleLabel.Font = Enum.Font.GothamSemibold; titleLabel.TextSize = 9.8; titleLabel.TextXAlignment = Enum.TextXAlignment.Left; titleLabel.ZIndex = 10

    local valBadge = Instance.new("Frame", bg)
    valBadge.Size = UDim2.new(0, 46, 0, 16); valBadge.Position = UDim2.new(1, -56, 0, 4)
    valBadge.BackgroundColor3 = Color3.fromRGB(13, 16, 26); valBadge.ZIndex = 10
    Instance.new("UICorner", valBadge).CornerRadius = UDim.new(1, 0)
    local valStroke = Instance.new("UIStroke", valBadge); valStroke.Color = Theme.Brand; valStroke.Thickness = 0.9; valStroke.Transparency = 0.3

    local valLabel = Instance.new("TextLabel", valBadge)
    valLabel.Size = UDim2.new(1, 0, 1, 0); valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(State[varName]); valLabel.TextColor3 = getSoftBrandColor(Theme.Brand)
    valLabel.Font = Enum.Font.GothamBold; valLabel.TextSize = 9.2; valLabel.ZIndex = 11

    local track = Instance.new("Frame", bg)
    track.Size = UDim2.new(1, -24, 0, 6); track.Position = UDim2.new(0, 12, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(12, 15, 24); track.ZIndex = 10
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local trkStroke = Instance.new("UIStroke", track); trkStroke.Color = Color3.fromRGB(38, 46, 68); trkStroke.Thickness = 0.7

    local initPos = math.clamp((State[varName] - min) / (max - min), 0, 1)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new(initPos, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); fill.ZIndex = 11
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    applyCyberSliderFillGrad(fill, false)

    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.new(0, 12, 0, 12); knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(initPos, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(245, 250, 255); knob.ZIndex = 12
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local knobStroke = Instance.new("UIStroke", knob); knobStroke.Color = Color3.fromRGB(68, 232, 255); knobStroke.Thickness = 1.5

    registerBrandUpdater(function(newBrand)
        if valLabel and valLabel.Parent then valLabel.TextColor3 = getSoftBrandColor(newBrand) end
        if valStroke and valStroke.Parent then valStroke.Color = newBrand end
    end)

    local dragInput = nil
    local function updateSlider(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + ((max - min) * pos))
        valLabel.Text = tostring(value)
        TweenService:Create(fill, TweenInfo.new(0.08), {Size = UDim2.new(pos, 0, 1, 0)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.08), {Position = UDim2.new(pos, 0, 0.5, 0)}):Play()
        State[varName] = value
        if callback then callback(value) end
        if State.AutoSave then saveConfig() end
    end
    bg.InputBegan:Connect(function(input)
        if not dragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragInput = input; updateSlider(input)
        end
    end)
    trackConn(UIS.InputChanged:Connect(function(input)
        if isDragUpdateInput(input, dragInput) then
            updateSlider(input)
        end
    end))
    trackConn(UIS.InputEnded:Connect(function(input)
        if input == dragInput then
            dragInput = nil
        end
    end))
    if callback then task.spawn(callback, State[varName]) end
    return sFrame
end

local function createCombinedToggleSlider(parent, toggleText, toggleVar, sliderText, min, max, sliderVar, toggleCb, sliderCb)
    local iconGlyph, cleanTitle = splitLeadingIcon(toggleText)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(0.94, 0, 0, 66)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.ZIndex = 10
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local cardGrad = addSoftGradient(card, Color3.fromRGB(26, 31, 48), Color3.fromRGB(16, 19, 30), 90)
    local stroke = Instance.new("UIStroke", card); stroke.Thickness = 1.05

    local topBtn = Instance.new("TextButton", card)
    topBtn.Size = UDim2.new(1, 0, 0, 33); topBtn.BackgroundTransparency = 1
    topBtn.Text = ""; topBtn.AutoButtonColor = false; topBtn.ZIndex = 11

    local leftBar = Instance.new("Frame", topBtn)
    leftBar.Size = UDim2.new(0, 3.5, 0, 17); leftBar.Position = UDim2.new(0, 5, 0.5, -8.5)
    leftBar.BorderSizePixel = 0; leftBar.ZIndex = 12
    Instance.new("UICorner", leftBar).CornerRadius = UDim.new(1, 0)

    local iconBox = Instance.new("Frame", topBtn)
    iconBox.Size = UDim2.new(0, 23, 0, 23); iconBox.Position = UDim2.new(0, 13, 0.5, -11.5)
    iconBox.BackgroundColor3 = Color3.fromRGB(14, 18, 30); iconBox.BorderSizePixel = 0; iconBox.ZIndex = 12
    Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 7)
    local iconStroke = Instance.new("UIStroke", iconBox); iconStroke.Thickness = 0.9; iconStroke.Transparency = 0.25

    local iconLbl = Instance.new("TextLabel", iconBox)
    iconLbl.Size = UDim2.new(1, 0, 1, 0); iconLbl.BackgroundTransparency = 1
    iconLbl.Text = iconGlyph; iconLbl.TextColor3 = Theme.TextTitle; iconLbl.Font = Enum.Font.GothamBold; iconLbl.TextSize = 11; iconLbl.ZIndex = 13

    local title = Instance.new("TextLabel", topBtn)
    title.Size = UDim2.new(1, -100, 1, 0); title.Position = UDim2.new(0, 42, 0, 0)
    title.BackgroundTransparency = 1; title.Text = cleanTitle; title.TextColor3 = Theme.TextTitle
    title.Font = Enum.Font.GothamBold; title.TextSize = 10.2
    title.TextXAlignment = Enum.TextXAlignment.Left; title.TextTruncate = Enum.TextTruncate.AtEnd; title.ZIndex = 12

    local switchTrack = Instance.new("Frame", topBtn)
    switchTrack.Size = UDim2.new(0, 44, 0, 19); switchTrack.Position = UDim2.new(1, -52, 0.5, -9.5)
    switchTrack.BorderSizePixel = 0; switchTrack.ZIndex = 12
    Instance.new("UICorner", switchTrack).CornerRadius = UDim.new(1, 0)
    local switchStroke = Instance.new("UIStroke", switchTrack); switchStroke.Thickness = 1.1; switchStroke.Transparency = 0.15

    local switchStateTxt = Instance.new("TextLabel", switchTrack)
    switchStateTxt.Size = UDim2.new(0, 22, 1, 0); switchStateTxt.BackgroundTransparency = 1
    switchStateTxt.Font = Enum.Font.GothamSemibold; switchStateTxt.TextSize = 7.2; switchStateTxt.ZIndex = 13

    local switchKnob = Instance.new("Frame", switchTrack)
    switchKnob.Size = UDim2.new(0, 13, 0, 13); switchKnob.BorderSizePixel = 0; switchKnob.ZIndex = 14
    Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

    local divider = Instance.new("Frame", card)
    divider.Size = UDim2.new(1, -20, 0, 1); divider.Position = UDim2.new(0, 10, 0, 33)
    divider.BackgroundColor3 = Theme.Stroke; divider.BackgroundTransparency = 0.45; divider.BorderSizePixel = 0; divider.ZIndex = 11

    local sliderArea = Instance.new("Frame", card)
    sliderArea.Size = UDim2.new(1, 0, 0, 32); sliderArea.Position = UDim2.new(0, 0, 0, 34)
    sliderArea.BackgroundTransparency = 1; sliderArea.ZIndex = 11

    local sTitle = Instance.new("TextLabel", sliderArea)
    sTitle.Size = UDim2.new(0.68, 0, 0, 14); sTitle.Position = UDim2.new(0, 14, 0, 2)
    sTitle.BackgroundTransparency = 1; sTitle.Text = "▸ " .. sliderText
    sTitle.Font = Enum.Font.GothamSemibold; sTitle.TextSize = 9.2; sTitle.TextXAlignment = Enum.TextXAlignment.Left; sTitle.ZIndex = 12

    local valBadge = Instance.new("Frame", sliderArea)
    valBadge.Size = UDim2.new(0, 46, 0, 15); valBadge.Position = UDim2.new(1, -54, 0, 2)
    valBadge.BackgroundColor3 = Color3.fromRGB(13, 16, 26); valBadge.ZIndex = 12
    Instance.new("UICorner", valBadge).CornerRadius = UDim.new(1, 0)
    local valStroke = Instance.new("UIStroke", valBadge); valStroke.Color = Theme.Stroke; valStroke.Thickness = 0.85

    local valLabel = Instance.new("TextLabel", valBadge)
    valLabel.Size = UDim2.new(1, 0, 1, 0); valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(State[sliderVar]); valLabel.Font = Enum.Font.GothamBold; valLabel.TextSize = 9.0; valLabel.ZIndex = 13

    local track = Instance.new("Frame", sliderArea)
    track.Size = UDim2.new(1, -26, 0, 5.5); track.Position = UDim2.new(0, 13, 0, 21)
    track.BackgroundColor3 = Color3.fromRGB(12, 15, 24); track.ZIndex = 12
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local trkStroke = Instance.new("UIStroke", track); trkStroke.Color = Color3.fromRGB(38, 46, 68); trkStroke.Thickness = 0.7

    local initPos = math.clamp((State[sliderVar] - min) / (max - min), 0, 1)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new(initPos, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); fill.ZIndex = 13
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.new(0, 11.5, 0, 11.5); knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(initPos, 0, 0.5, 0); knob.BackgroundColor3 = Color3.fromRGB(245, 250, 255); knob.ZIndex = 14
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local knobStroke = Instance.new("UIStroke", knob); knobStroke.Thickness = 1.4

    local active = State[toggleVar] and true or false

    local function syncVisual(isOn, instant)
        active = isOn
        local tInfo = TweenInfo.new(instant and 0 or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local trackCol = isOn and Color3.fromRGB(22, 118, 92) or Color3.fromRGB(13, 16, 26)
        local knobCol = isOn and Color3.fromRGB(242, 255, 250) or Color3.fromRGB(138, 150, 174)
        local knobPos = isOn and UDim2.new(1, -16, 0.5, -6.5) or UDim2.new(0, 3, 0.5, -6.5)
        local barCol = isOn and Color3.fromRGB(62, 238, 172) or Color3.fromRGB(58, 68, 92)
        local borderCol = isOn and Color3.fromRGB(58, 195, 145) or Theme.Stroke
        local sliderAccent = isOn and Color3.fromRGB(72, 242, 178) or Color3.fromRGB(68, 225, 255)

        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, isOn and Color3.fromRGB(22, 52, 50) or Color3.fromRGB(26, 31, 48)),
            ColorSequenceKeypoint.new(1, isOn and Color3.fromRGB(14, 30, 34) or Color3.fromRGB(16, 19, 30))
        })

        switchStateTxt.Text = isOn and "ON" or "OFF"
        switchStateTxt.Position = isOn and UDim2.new(0, 4, 0, 0) or UDim2.new(1, -24, 0, 0)
        switchStateTxt.TextColor3 = isOn and Color3.fromRGB(142, 206, 176) or Color3.fromRGB(98, 110, 134)

        applyCyberSliderFillGrad(fill, isOn)

        TweenService:Create(switchTrack, tInfo, {BackgroundColor3 = trackCol}):Play()
        TweenService:Create(switchStroke, tInfo, {Color = isOn and Color3.fromRGB(72, 242, 178) or Color3.fromRGB(48, 58, 82)}):Play()
        TweenService:Create(switchKnob, tInfo, {Position = knobPos, BackgroundColor3 = knobCol}):Play()
        TweenService:Create(leftBar, tInfo, {BackgroundColor3 = barCol}):Play()
        TweenService:Create(iconBox, tInfo, {BackgroundColor3 = isOn and Color3.fromRGB(14, 36, 38) or Color3.fromRGB(14, 18, 30)}):Play()
        TweenService:Create(iconStroke, tInfo, {Color = isOn and Color3.fromRGB(68, 238, 175) or Color3.fromRGB(58, 115, 195)}):Play()
        TweenService:Create(knobStroke, tInfo, {Color = sliderAccent}):Play()
        TweenService:Create(valStroke, tInfo, {Color = sliderAccent}):Play()
        TweenService:Create(valLabel, tInfo, {TextColor3 = sliderAccent}):Play()
        TweenService:Create(sTitle, tInfo, {TextColor3 = isOn and Theme.TextTitle or Theme.TextDim}):Play()

        if not State.RGB then
            TweenService:Create(stroke, tInfo, {Color = borderCol}):Play()
        end
    end

    syncVisual(active, true)
    registerSync(toggleVar, syncVisual)
    table.insert(RGBElements, {Type = "Toggle", Stroke = stroke, State = function() return State[toggleVar] end})

    topBtn.MouseButton1Click:Connect(function()
        clickAnimate(card)
        State[toggleVar] = not State[toggleVar]
        active = State[toggleVar]
        fireSync(toggleVar, active, false)
        MakeToast(active and "Đã Bật" or "Đã Tắt", toggleText, active and Theme.AccentOn or Theme.AccentOff)
        if State.AutoSave then saveConfig() end
        if toggleCb then toggleCb(active) end
    end)

    local dragInput = nil
    local function updateSlider(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + ((max - min) * pos))
        valLabel.Text = tostring(value)
        TweenService:Create(fill, TweenInfo.new(0.08), {Size = UDim2.new(pos, 0, 1, 0)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.08), {Position = UDim2.new(pos, 0, 0.5, 0)}):Play()
        State[sliderVar] = value
        if sliderCb then sliderCb(value) end
        if State.AutoSave then saveConfig() end
    end

    sliderArea.InputBegan:Connect(function(input)
        if not dragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragInput = input; updateSlider(input)
        end
    end)
    trackConn(UIS.InputChanged:Connect(function(input)
        if isDragUpdateInput(input, dragInput) then
            updateSlider(input)
        end
    end))
    trackConn(UIS.InputEnded:Connect(function(input)
        if input == dragInput then
            dragInput = nil
        end
    end))

    if active and toggleCb then task.spawn(toggleCb, active) end
    if sliderCb then task.spawn(sliderCb, State[sliderVar]) end
    return card
end

task.spawn(function()
    while ScriptActive and task.wait(0.06) do
        if opened and State.RGB then
            local hue = tick() % 5 / 5; local color = Color3.fromHSV(hue, 0.75, 0.95)
            titleLabel.TextColor3 = color; frameStroke.Color = color; avatarStroke.Color = color; openStroke.Color = color
            for _, obj in pairs(RGBElements) do
                if obj.Stroke and obj.Stroke.Parent then obj.Stroke.Color = color end
            end
        end
    end
end)

local fps = 60
trackConn(RunService.RenderStepped:Connect(function(dt) fps = math.floor(1 / math.max(dt, 0.001)) end))

task.spawn(function()
    while ScriptActive and task.wait(0.7) do
        if opened and frame.Visible then
            local pingNum = 0
            pcall(function()
                if Stats and Stats:FindFirstChild("Network") and Stats.Network:FindFirstChild("ServerStatsItem") then
                    local raw = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
                    pingNum = tonumber(raw and raw:match("%d+")) or math.floor(player:GetNetworkPing() * 1000)
                else
                    pingNum = math.floor(player:GetNetworkPing() * 1000)
                end
            end)
            local fCol = fps >= 45 and "#38CC88" or (fps >= 25 and "#E5B85B" or "#E05666")
            headerStatText.Text = string.format("<font color='%s'>%d FPS</font> • <font color='#58B6F2'>%dms</font>", fCol, fps, pingNum)
        end
    end
end)

-- ============================================================================
-- [PHẦN 05] TAB 2: TÍNH NĂNG (CHỐNG CHOÁNG, FREECAM, SAFE SPOT, ESP, XRAY)
-- ============================================================================
local wasHorizontalTp = false
local noclipOrigCollide = {}
local airWalkY = nil
local getFootOffset
local savedTpList = {}
do

-- Sửa lỗi không bật lại trạng thái FallingDown/Ragdoll khi tắt AntiStun
createDivider(page2, "DI CHUYỂN & CHỐNG KHỐNG CHẾ")
createToggle(page2, "🛡️ Chống ngã & Chống văng xa", "AntiStun", function(v)
    if not v and player.Character then
        pcall(function()
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                if not State.Fly and not wasHorizontalTp then
                    hum.PlatformStand = false
                end
            end
        end)
    end
end)

createToggle(page2, "🔒 Khóa vị trí nhân vật (Anchor)", "LockPosition", function(v)
    if not v and player.Character then
        local r = getUniversalRoot(player.Character)
        if r then r.Anchored = false end
    end
end)
createToggle(page2, "🚀 Nhảy trên không (Inf Jump)", "InfJump")
trackConn(UIS.JumpRequest:Connect(function()
    if State.InfJump and player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

local airWalkPart, airWalkConn = nil, nil
getFootOffset = function(char)
    local root = getUniversalRoot(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if root and hum then
        if hum.RigType == Enum.HumanoidRigType.R15 then
            return hum.HipHeight + (root.Size.Y * 0.5) + 0.35
        else
            return 3.0 + (root.Size.Y * 0.5) + 0.35
        end
    end
    return 3.6
end

createToggle(page2, "☁️ Đi bộ trên không (Air Walk)", "AirWalk", function(v)
    if v then
        if airWalkPart then airWalkPart:Destroy() end
        airWalkPart = Instance.new("Part")
        airWalkPart.Name = "VipAirWalk"; airWalkPart.Size = Vector3.new(12, 0.5, 12)
        airWalkPart.Anchored = true; airWalkPart.CanCollide = true; airWalkPart.Transparency = 0.45
        airWalkPart.Material = Enum.Material.Neon; airWalkPart.Color = Theme.Brand; airWalkPart.Parent = workspace

        local char = player.Character
        local root = getUniversalRoot(char)
        if root then
            airWalkY = root.Position.Y - getFootOffset(char)
            airWalkPart.CFrame = CFrame.new(root.Position.X, airWalkY, root.Position.Z)
        end

        if airWalkConn then airWalkConn:Disconnect() end
        airWalkConn = trackConn(RunService.Heartbeat:Connect(function()
            local c = player.Character
            local r = getUniversalRoot(c)
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if r and h and airWalkPart then
                local offset = getFootOffset(c)
                if airWalkY == nil then airWalkY = r.Position.Y - offset end
                if h.Jump and (r.Position.Y - offset) > airWalkY + 0.5 then
                    airWalkY = r.Position.Y - offset
                end
                airWalkPart.CFrame = CFrame.new(r.Position.X, airWalkY, r.Position.Z)
            end
        end))
    else
        if airWalkConn then airWalkConn:Disconnect(); airWalkConn = nil end
        if airWalkPart then airWalkPart:Destroy(); airWalkPart = nil end
        airWalkY = nil
    end
end)

createToggle(page2, "🚷 Đi xuyên tường (Noclip)", "Noclip", function(v)
    local char = player.Character
    if v and char then
        pcall(function()
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    if noclipOrigCollide[p] == nil then
                        noclipOrigCollide[p] = true
                    end
                    p.CanCollide = false
                end
            end
        end)
    elseif not v and char then
        pcall(function()
            local hrp = getUniversalRoot(char)
            if hrp then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            for part, orig in pairs(noclipOrigCollide) do
                if part and part.Parent and part:IsA("BasePart") then
                    part.CanCollide = orig
                end
            end
            noclipOrigCollide = {}
        end)
    end
end)

createToggle(page2, "🪑 Chống ngồi ghế (Anti-Sit)", "AntiSit", function(v)
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not v) end)
        if v and hum.Sit then hum.Sit = false end
    end
end)

createDivider(page2, "THU THẬP TỰ ĐỘNG & QUAN SÁT BẢN ĐỒ")
createToggle(page2, "⚡ Lấy đồ nhanh (Instant Prompt)", "Instant")
createToggle(page2, "🧲 Auto nhặt đồ & Tool xung quanh", "AutoCollect")

createToggle(page2, "🔴 Định vị người chơi (ESP)", "ESP")

local xrayTick = 0
createToggle(page2, "👀 Nhìn xuyên bản đồ (Xray)", "XRay", function(v)
    xrayTick = xrayTick + 1; local currentTick = xrayTick
    task.spawn(function()
        if v then
            for i, obj in ipairs(workspace:GetDescendants()) do
                if currentTick ~= xrayTick then return end
                if obj:IsA("BasePart") and (not player.Character or not obj:IsDescendantOf(player.Character)) and obj.Name ~= "Terrain" and obj.Transparency < 1 then
                    if not xrayMats[obj] then xrayMats[obj] = obj.Transparency end; obj.Transparency = 0.5
                end
                if i % 300 == 0 then task.wait() end
            end
        else
            local count = 0
            for obj, origTrans in pairs(xrayMats) do
                if currentTick ~= xrayTick then return end
                if obj and obj.Parent then obj.Transparency = origTrans end
                count = count + 1; if count % 300 == 0 then task.wait() end
            end
            if currentTick == xrayTick then xrayMats = {} end
        end
    end)
end)

createDivider(page2, "CÔNG CỤ HỖ TRỢ ĐẶC BIỆT")
createButton(page2, "⚡ NHẬN GẬY CLICK TP", Theme.Brand, function()
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then return end
    if backpack:FindFirstChild("⚡ Click TP") or (player.Character and player.Character:FindFirstChild("⚡ Click TP")) then
        MakeToast("Thông báo", "Bạn đã có Gậy Click TP trong túi!", Theme.Brand)
        return
    end
    local tool = Instance.new("Tool")
    tool.Name = "⚡ Click TP"; tool.RequiresHandle = false
    tool.Activated:Connect(function()
        local mouse = player:GetMouse()
        if mouse and mouse.Hit and player.Character then
            local root = getUniversalRoot(player.Character)
            if root then
                root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3.5, 0))
                if State.AirWalk then airWalkY = root.Position.Y - getFootOffset(player.Character) end
            end
        end
    end)
    tool.Parent = backpack
end)

createDualButtons(
    page2, "🔭 MỞ KHÓA ZOOM CAM", Theme.Brand,
    function()
        pcall(function()
            player.CameraMaxZoomDistance = 10000
            player.CameraMinZoomDistance = 0.5
            player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
            workspace.CurrentCamera.FieldOfView = 105
        end)
    end,
    "👥 TẠO PHÂN THÂN", Theme.Brand,
    function()
        local char = player.Character
        if char then
            char.Archivable = true
            local clone = char:Clone()
            clone.Name = player.Name .. "_Clone"
            for _, v in ipairs(clone:GetDescendants()) do
                if v:IsA("LuaSourceContainer") then v:Destroy() end
            end
            clone.Parent = workspace
            local cRoot = getUniversalRoot(clone)
            if cRoot then cRoot.Anchored = true end
        end
    end
)

end

-- ============================================================================
-- [PHẦN 06] TAB 3: NHÂN VẬT (BAY, TỐC ĐỘ, NHẢY CAO, HITBOX, FOV & ĐÈN)
-- ============================================================================
do
local defaultWalkSpeed = 16
local defaultJumpPower = 50

createDivider(page3, "TỐC ĐỘ DI CHUYỂN & BAY LƯỢN")
createCombinedToggleSlider(page3, "🕊️ Bay trên bầu trời (Fly)", "Fly", "Tốc độ bay", 10, 1000, "FlySpeed", function(v)
    local char = player.Character
    if char then
        local root = getUniversalRoot(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if v then
            if root then
                local att = root:FindFirstChild("FlyAttachment") or Instance.new("Attachment")
                att.Name = "FlyAttachment"; att.Parent = root
                if not root:FindFirstChild("FlyLinearVel") then
                    local lv = Instance.new("LinearVelocity")
                    lv.Name = "FlyLinearVel"; lv.Attachment0 = att
                    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                    lv.MaxForce = math.huge; lv.VectorVelocity = Vector3.zero; lv.Parent = root
                end
                if not root:FindFirstChild("FlyAlignOri") then
                    local ao = Instance.new("AlignOrientation")
                    ao.Name = "FlyAlignOri"; ao.Attachment0 = att
                    ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
                    ao.RigidityEnabled = true; ao.MaxTorque = math.huge; ao.Parent = root
                end
            end
        else
            if root then
                if root:FindFirstChild("FlyLinearVel") then root.FlyLinearVel:Destroy() end
                if root:FindFirstChild("FlyAlignOri") then root.FlyAlignOri:Destroy() end
                if root:FindFirstChild("FlyAttachment") then root.FlyAttachment:Destroy() end
            end
            if hum then hum.PlatformStand = false end
        end
    end
end)

createCombinedToggleSlider(page3, "🏃 Chạy nhanh (WalkSpeed)", "Speed", "Tốc độ chạy", 1, 1000, "SpeedValue", function(v)
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if v then
            if hum.WalkSpeed ~= State.SpeedValue then defaultWalkSpeed = hum.WalkSpeed end
            hum.WalkSpeed = State.SpeedValue
        else
            hum.WalkSpeed = defaultWalkSpeed
        end
    end
end, function(val)
    if State.Speed and player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = val end
    end
end)

createCombinedToggleSlider(page3, "🦘 Nhảy cao (JumpPower)", "Jump", "Lực nhảy", 1, 1000, "JumpValue", function(v)
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        if v then
            defaultJumpPower = player.Character.Humanoid.JumpPower
        else
            player.Character.Humanoid.UseJumpPower = true
            player.Character.Humanoid.JumpPower = defaultJumpPower
        end
    end
end)

createCombinedToggleSlider(page3, "💨 Lướt liên tục (Auto Dash)", "AutoDash", "Tốc độ lướt", 1, 50, "DashSpeed")

createDivider(page3, "CHIẾN ĐẤU & MỞ RỘNG TẦM ĐÁNH")
createToggle(page3, "🖱️ Auto Click Vũ Khí", "AutoClick")
createCombinedToggleSlider(page3, "⚔️ Đánh xa (Reach Vũ Khí)", "Reach", "Kích thước vũ khí", 0, 300, "ReachSize")
createCombinedToggleSlider(page3, "🎯 Mở rộng Hitbox", "Hitbox", "Kích thước Hitbox", 0, 100, "HitboxSize")
createCombinedToggleSlider(page3, "🌪️ Xoay vòng tròn (SpinBot)", "SpinBot", "Tốc độ xoay", 0, 100, "SpinSpeed")

createDivider(page3, "CAMERA & BẢO VỆ NHÂN VẬT")
do
    createCombinedToggleSlider(page3, "👁️ Chỉnh Góc nhìn rộng (FOV)", "CustomFOV", "Độ rộng góc nhìn (FOV)", 50, 120, "FovValue", function(v)
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = v and State.FovValue or 70
        end
    end, function(val)
        if State.CustomFOV and workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = val
        end
    end)
end
do
    -- 1. Camera Tự Do (Freecam V1.45 - Xoay vuốt cảm ứng/chuột mượt + Joystick Mobile & PC WASD + Nút Lên/Xuống)
    local freecamStepName = "MenuVipProMax_FreecamStep"
    local freecamPos = nil
    local freecamYaw = 0
    local freecamPitch = 0
    local freecamOrigAnchor = false
    local freecamActive = false
    local fcLookInput = nil
    local fcLastTouchPos = nil
    local fcHoldUp = false
    local fcHoldDown = false
    local fcConns = {}

    -- Cụm 2 nút Lên / Xuống gọn nhẹ nổi bên phải màn hình khi bật Freecam (hỗ trợ Mobile bay cao/thấp)
    local fcElevDock = Instance.new("Frame", gui)
    fcElevDock.Name = "FreecamElevDock"
    fcElevDock.Size = UDim2.new(0, 38, 0, 82)
    fcElevDock.Position = UDim2.new(1, -50, 0.5, -41)
    fcElevDock.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
    fcElevDock.BackgroundTransparency = 0.2
    fcElevDock.Visible = false
    fcElevDock.ZIndex = 20
    Instance.new("UICorner", fcElevDock).CornerRadius = UDim.new(0, 12)
    local fcDockStroke = Instance.new("UIStroke", fcElevDock)
    fcDockStroke.Color = Color3.fromRGB(72, 168, 225); fcDockStroke.Thickness = 1.1; fcDockStroke.Transparency = 0.25

    local function makeFcElevBtn(yPos, txt, onState)
        local b = Instance.new("TextButton", fcElevDock)
        b.Size = UDim2.new(0, 30, 0, 34)
        b.Position = UDim2.new(0.5, -15, 0, yPos)
        b.BackgroundColor3 = Color3.fromRGB(24, 30, 48)
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(192, 214, 236)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.AutoButtonColor = false
        b.ZIndex = 21
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        local st = Instance.new("UIStroke", b)
        st.Color = Color3.fromRGB(64, 132, 195); st.Thickness = 0.9; st.Transparency = 0.35
        b.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                onState(true)
                b.BackgroundColor3 = Color3.fromRGB(22, 58, 54)
                st.Color = Color3.fromRGB(72, 215, 165)
            end
        end)
        b.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                onState(false)
                b.BackgroundColor3 = Color3.fromRGB(24, 30, 48)
                st.Color = Color3.fromRGB(64, 132, 195)
            end
        end)
        return b
    end
    makeFcElevBtn(5, "▲", function(on) fcHoldUp = on end)
    makeFcElevBtn(43, "▼", function(on) fcHoldDown = on end)

    local function stopFreecamClean()
        freecamActive = false
        fcLookInput = nil
        fcLastTouchPos = nil
        fcHoldUp = false
        fcHoldDown = false
        fcElevDock.Visible = false
        pcall(function() RunService:UnbindFromRenderStep(freecamStepName) end)
        for _, c in ipairs(fcConns) do pcall(function() c:Disconnect() end) end
        fcConns = {}
        local cam = workspace.CurrentCamera
        local char = player.Character
        if cam then
            cam.CameraType = Enum.CameraType.Custom
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then cam.CameraSubject = hum end
        end
        local root = char and getUniversalRoot(char)
        if root and not State.LockPosition then
            root.Anchored = freecamOrigAnchor
        end
        freecamPos = nil
    end

    gui.Destroying:Connect(function()
        if freecamActive then stopFreecamClean() end
    end)

    createCombinedToggleSlider(page3, "🎥 Camera Tự Do (Freecam)", "Freecam", "Tốc độ bay Camera", 15, 250, "FreecamSpeed", function(v)
        if v then
            stopFreecamClean()
            local cam = workspace.CurrentCamera
            local char = player.Character
            local root = char and getUniversalRoot(char)
            if cam then
                local initCF = cam.CFrame
                freecamPos = initCF.Position
                local rx, ry = initCF:ToEulerAnglesYXZ()
                freecamPitch = math.clamp(rx, -1.48, 1.48)
                freecamYaw = ry
                cam.CameraType = Enum.CameraType.Scriptable
            end
            if root then
                freecamOrigAnchor = root.Anchored
                root.Anchored = true
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
            end
            freecamActive = true
            fcElevDock.Visible = true

            -- Vuốt màn hình (Mobile) hoặc giữ chuột phải (PC) để xoay góc nhìn tự do
            table.insert(fcConns, UIS.InputBegan:Connect(function(inp, gp)
                if not freecamActive or gp then return end
                if inp.UserInputType == Enum.UserInputType.Touch and not fcLookInput then
                    fcLookInput = inp
                    fcLastTouchPos = inp.Position
                elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
                    fcLookInput = inp
                end
            end))

            table.insert(fcConns, UIS.InputChanged:Connect(function(inp)
                if not freecamActive then return end
                if inp == fcLookInput and inp.UserInputType == Enum.UserInputType.Touch then
                    if fcLastTouchPos then
                        local delta = inp.Position - fcLastTouchPos
                        freecamYaw = freecamYaw - delta.X * 0.0055
                        freecamPitch = math.clamp(freecamPitch - delta.Y * 0.0055, -1.48, 1.48)
                    end
                    fcLastTouchPos = inp.Position
                elseif inp.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    local d = inp.Delta
                    freecamYaw = freecamYaw - d.X * 0.0045
                    freecamPitch = math.clamp(freecamPitch - d.Y * 0.0045, -1.48, 1.48)
                end
            end))

            table.insert(fcConns, UIS.InputEnded:Connect(function(inp)
                if inp == fcLookInput then
                    fcLookInput = nil
                    fcLastTouchPos = nil
                end
            end))

            RunService:BindToRenderStep(freecamStepName, Enum.RenderPriority.Camera.Value + 5, function(dt)
                if not ScriptActive or not State.Freecam or not freecamActive then
                    stopFreecamClean()
                    return
                end
                local c = workspace.CurrentCamera
                if not c then return end
                if c.CameraType ~= Enum.CameraType.Scriptable then
                    c.CameraType = Enum.CameraType.Scriptable
                end
                if not freecamPos then freecamPos = c.CFrame.Position end

                local rotCF = CFrame.fromEulerAnglesYXZ(freecamPitch, freecamYaw, 0)
                local camLook = rotCF.LookVector
                local camRight = rotCF.RightVector
                local moveVec = Vector3.zero

                -- Hỗ trợ Joystick Mobile (MoveDirection)
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.MoveDirection.Magnitude > 0.05 then
                    local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
                    local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
                    local fUnit = flatLook.Magnitude > 0.001 and flatLook.Unit or Vector3.zero
                    local rUnit = flatRight.Magnitude > 0.001 and flatRight.Unit or Vector3.zero
                    local fwdAmt = hum.MoveDirection:Dot(fUnit)
                    local rightAmt = hum.MoveDirection:Dot(rUnit)
                    moveVec = moveVec + (camLook * fwdAmt) + (camRight * rightAmt)
                end

                -- Hỗ trợ bàn phím PC (WASD + E/Q/Space/Ctrl) khi không gõ chat
                if not UIS:GetFocusedTextBox() then
                    if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + camLook end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - camLook end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + camRight end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - camRight end
                    if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then
                        moveVec = moveVec + Vector3.new(0, 1, 0)
                    end
                    if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
                        moveVec = moveVec - Vector3.new(0, 1, 0)
                    end
                end

                -- Hỗ trợ nút ▲ / ▼ trên Mobile
                if fcHoldUp then moveVec = moveVec + Vector3.new(0, 1, 0) end
                if fcHoldDown then moveVec = moveVec - Vector3.new(0, 1, 0) end

                local spd = math.clamp(tonumber(State.FreecamSpeed) or 60, 15, 250)
                if moveVec.Magnitude > 0.001 then
                    freecamPos = freecamPos + (moveVec.Unit * spd * dt)
                end

                c.CFrame = CFrame.new(freecamPos) * rotCF
            end)
        else
            stopFreecamClean()
        end
    end)

    -- 5. Chế độ An toàn tự rút lui khi yếu máu (Safe Spot / Auto Retreat)
    local retreatActive = false
    local retreatOrigCF = nil
    createCombinedToggleSlider(page3, "🛟 Tự rút lui khi yếu máu (Safe Spot)", "SafeSpotRetreat", "Ngưỡng máu rút lui (%)", 10, 80, "SafeSpotHpPct", function(v)
        if not v then
            retreatActive = false
            retreatOrigCF = nil
        end
    end)

    task.spawn(function()
        while ScriptActive and task.wait(0.3) do
            if State.SafeSpotRetreat and player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                local root = getUniversalRoot(player.Character)
                if hum and root and hum.MaxHealth > 0 and hum.Health > 0 then
                    local hpPct = (hum.Health / hum.MaxHealth) * 100
                    local threshold = tonumber(State.SafeSpotHpPct) or 30
                    if not retreatActive and hpPct <= threshold then
                        retreatActive = true
                        retreatOrigCF = root.CFrame
                        root.AssemblyLinearVelocity = Vector3.zero
                        if savedTpList and #savedTpList > 0 and savedTpList[1].cframe then
                            root.CFrame = CFrame.new(table.unpack(savedTpList[1].cframe))
                            MakeToast("🛟 Đã Rút Lui An Toàn", "Máu dưới " .. tostring(threshold) .. "%! Đã TP về " .. tostring(savedTpList[1].name), Theme.AccentOn)
                        else
                            root.CFrame = root.CFrame + Vector3.new(0, 120, 0)
                            MakeToast("🛟 Đã Rút Lui An Toàn", "Máu dưới " .. tostring(threshold) .. "%! Đã bay lên cao tránh đòn", Theme.AccentOn)
                        end
                    elseif retreatActive and hpPct >= math.min(95, threshold + 40) then
                        retreatActive = false
                        if retreatOrigCF then
                            root.CFrame = retreatOrigCF
                            retreatOrigCF = nil
                            MakeToast("💚 Đã Hồi Máu", "Máu đã hồi ổn định, quay lại vị trí cũ!", Theme.Brand)
                        end
                    end
                end
            end
        end
    end)
end


createDivider(page3, "HIỆU ỨNG ÁNH SÁNG NHÂN VẬT")
createCombinedToggleSlider(page3, "💡 Ánh sáng quanh người", "PlayerLight", "Phạm vi sáng (Max 60)", 0, 60, "LightRange", function(v)
    if not v and player.Character then
        local root = getUniversalRoot(player.Character)
        if root then
            local light = root:FindFirstChild("PlayerPointLight")
            if light then light:Destroy() end
        end
    end
end)
createSlider(page3, "• Độ sáng đèn", 0, 5, "LightBrightness")
createCycleBtn(page3, "🎨 Đổi màu sáng:", PlayerLightColors, "LightColorIdx")
end

-- ============================================================================
-- [PHẦN 07] TAB 4: TIỆN ÍCH (CHỦ ĐỀ & RGB, ANTI-AFK, SERVER & PHÍM TẮT NỔI)
-- ============================================================================
do
local function hopServer(sortOrder)
    local api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. sortOrder .. "&limit=100"
    local function getServers(cursor)
        local url = api .. (cursor and "&cursor=" .. cursor or "")
        local success, res = pcall(function() return game:HttpGet(url) end)
        if success then return HttpService:JSONDecode(res) end
    end
    local nextCursor, targetServer = nil, nil
    repeat
        local data = getServers(nextCursor); if not data or not data.data then break end
        for _, s in pairs(data.data) do
            if s.playing and s.maxPlayers and s.playing < s.maxPlayers and s.id ~= game.JobId then
                if sortOrder == "Asc" then if s.playing > 0 then targetServer = s; break end else targetServer = s; break end
            end
        end
        if targetServer then break end; nextCursor = data.nextPageCursor
    until not nextCursor
    if targetServer then TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer.id, player) end
end

local function rejoinServer()
    if #Players:GetPlayers() <= 1 then
        player:Kick("\nĐang vào lại server..."); task.wait(); TeleportService:Teleport(game.PlaceId, player)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end
end

createDivider(page4, "GIAO DIỆN & CÀI ĐẶT MENU")
createCycleBtn(page4, "🎨 Chủ đề giao diện:", ThemePresets, "ThemeIdx", function()
    if refreshThemeVisuals then refreshThemeVisuals() end
end)
createToggle(page4, "💾 Lưu Cài Đặt Tự Động", "AutoSave", function(v)
    if v then saveConfig(); MakeToast("Đã Bật", "Đã lưu cấu hình hiện tại!", Theme.AccentOn)
    else pcall(function() if isfile and isfile(configFileName) then delfile(configFileName) end end); MakeToast("Đã Tắt", "Đã xóa cấu hình cũ!", Theme.AccentOff) end
end)

createToggle(page4, "💫 Mở khóa ShiftLock Mobile", "ShiftLock", function(v) pcall(function() player.DevEnableMouseLock = v end) end)

createDivider(page4, "TREO MÁY AN TOÀN (AFK GUARD)")
createToggle(page4, "🛡️ Chống AFK (Anti-AFK)", "AntiAfk")
trackConn(player.Idled:Connect(function()
    if State.AntiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(0.5)
            VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end)
    end
end))

createToggle(page4, "🔌 Tự động vào lại khi văng game (Reconnect)", "AutoReconnect")
pcall(function()
    trackConn(GuiService.ErrorMessageChanged:Connect(function(msg)
        if msg and msg ~= "" and State.AutoReconnect then
            MakeToast("🔌 Auto Reconnect", "Phát hiện mất kết nối! Đang vào lại...", Theme.Brand)
            task.wait(2)
            pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        end
    end))
end)

createDivider(page4, "ĐIỀU KHIỂN SERVER & MÔI TRƯỜNG")
createDualButtons(
    page4, "☀️ TRỜI SÁNG", Theme.Brand,
    function() pcall(function() Lighting.ClockTime = 12; Lighting.Brightness = 2 end) end,
    "🌙 TRỜI TỐI", Theme.Brand,
    function() pcall(function() Lighting.ClockTime = 0; Lighting.Brightness = 1 end) end
)
createDualButtons(page4, "🔄 VÀO LẠI SV", Theme.Brand, rejoinServer, "🎲 ĐỔI SV NGẪU NHIÊN", Theme.Brand, function() hopServer("Desc") end)
createDualButtons(page4, "📉 ĐỔI SV ÍT NGƯỜI", Theme.Brand, function() hopServer("Asc") end, "📈 ĐỔI SV ĐÔNG NGƯỜI", Theme.Brand, function() hopServer("Desc") end)

-- Cụm Nút Bật/Tắt Nhanh Ngoài Màn Hình (Quick Floating Shortcuts: Fly / Noclip / Auto TP)
do
    local quickDock = Instance.new("Frame", gui)
    quickDock.Name = "QuickShortcutsDock"
    quickDock.Size = UDim2.new(0, 118, 0, 28)
    quickDock.Position = UDim2.new(0, 14, 0.05, 54)
    quickDock.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
    quickDock.BackgroundTransparency = 0.12
    quickDock.Visible = State.QuickShortcuts
    quickDock.ZIndex = 12
    Instance.new("UICorner", quickDock).CornerRadius = UDim.new(1, 0)
    local qdStroke = Instance.new("UIStroke", quickDock); qdStroke.Color = Color3.fromRGB(68, 128, 185); qdStroke.Thickness = 1

    local qDragInput, qDragStart, qStartPos = nil, nil, nil
    quickDock.InputBegan:Connect(function(inp)
        if not qDragInput and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            qDragInput = inp; qDragStart = inp.Position; qStartPos = quickDock.Position
        end
    end)
    registerDragHandler(
        function() return qDragInput end,
        function(inp)
            quickDock.Position = UDim2.new(qStartPos.X.Scale, qStartPos.X.Offset + (inp.Position.X - qDragStart.X), qStartPos.Y.Scale, qStartPos.Y.Offset + (inp.Position.Y - qDragStart.Y))
        end,
        function() qDragInput = nil end
    )

    local function makeQuickShortcutBtn(idx, labelTxt, stateVar, customToggleFn)
        local b = Instance.new("TextButton", quickDock)
        b.Size = UDim2.new(0, 52, 0, 20)
        b.Position = UDim2.new(0, 5 + (idx - 1) * 56, 0.5, -10)
        b.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
        b.Text = labelTxt
        b.TextColor3 = Color3.fromRGB(178, 190, 210)
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 8.4
        b.AutoButtonColor = false
        b.ZIndex = 13
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", b); st.Color = Color3.fromRGB(52, 62, 86); st.Thickness = 0.9

        local function syncBtn(isOn)
            b.BackgroundColor3 = isOn and Color3.fromRGB(22, 48, 44) or Color3.fromRGB(22, 26, 40)
            b.TextColor3 = isOn and Color3.fromRGB(132, 206, 174) or Color3.fromRGB(178, 190, 210)
            st.Color = isOn and Color3.fromRGB(64, 165, 132) or Color3.fromRGB(52, 62, 86)
        end

        if stateVar then
            syncBtn(State[stateVar] and true or false)
            registerSync(stateVar, syncBtn)
            b.MouseButton1Click:Connect(function()
                clickAnimate(b)
                State[stateVar] = not State[stateVar]
                fireSync(stateVar, State[stateVar], false)
                MakeToast(State[stateVar] and "Đã Bật Nhanh" or "Đã Tắt Nhanh", labelTxt, State[stateVar] and Theme.AccentOn or Theme.AccentOff)
                if State.AutoSave then saveConfig() end
            end)
        elseif customToggleFn then
            b.MouseButton1Click:Connect(function()
                clickAnimate(b)
                local nowOn = customToggleFn()
                syncBtn(nowOn)
            end)
        end
    end

    makeQuickShortcutBtn(1, "Fly", "Fly", nil)
    makeQuickShortcutBtn(2, "Noclip", "Noclip", nil)

    createToggle(page4, "📌 Nút Bật/Tắt nhanh ngoài màn hình", "QuickShortcuts", function(v)
        quickDock.Visible = v
    end)

    createDualButtons(
        page4, "📤 XUẤT CẤU HÌNH", Theme.Brand,
        function()
            local ok, encoded = pcall(function() return HttpService:JSONEncode(State) end)
            if ok and encoded then
                if setclipboard then
                    pcall(setclipboard, encoded)
                    MakeToast("📤 Đã Xuất Cấu Hình", "Đã copy chuỗi cấu hình vào bộ nhớ tạm!", Theme.AccentOn)
                else
                    MakeToast("⚠️ Không Hỗ Trợ Clipboard", "Trình chạy không có hàm setclipboard!", Theme.AccentOff)
                end
            end
        end,
        "📥 NHẬP CẤU HÌNH", Theme.AccentOn,
        function()
            local raw = nil
            pcall(function() if getclipboard then raw = getclipboard() end end)
            if not raw or raw == "" then
                MakeToast("⚠️ Bộ Nhớ Trống", "Hãy copy chuỗi cấu hình JSON trước khi bấm Nhập!", Theme.AccentOff)
                return
            end
            local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
            if ok and type(decoded) == "table" then
                for k, v in pairs(decoded) do
                    if State[k] ~= nil then
                        State[k] = v
                        fireSync(k, v, false)
                    end
                end
                if refreshThemeVisuals then refreshThemeVisuals() end
                if State.AutoSave then saveConfig() end
                MakeToast("📥 Đã Nhập Cấu Hình", "Đã áp dụng toàn bộ thiết lập từ chuỗi JSON!", Theme.AccentOn)
            else
                MakeToast("⚠️ Chuỗi Không Hợp Lệ", "Dữ liệu trong bộ nhớ tạm không phải JSON cấu hình!", Theme.AccentOff)
            end
        end
    )
end

local function runExternalScript(label, url)
    task.spawn(function()
        MakeToast("⏳ Đang Tải", "Đang tải " .. label .. "...", Theme.Brand)
        local okGet, src = pcall(function() return game:HttpGet(url) end)
        if not okGet or type(src) ~= "string" or #src < 10 then
            MakeToast("⚠️ Lỗi Tải Script", "Không thể tải " .. label .. " (link hỏng hoặc bị chặn)!", Theme.AccentOff)
            return
        end
        local fn, loadErr = loadstring(src)
        if not fn then
            MakeToast("⚠️ Lỗi Cú Pháp", label .. ": " .. tostring(loadErr), Theme.AccentOff)
            return
        end
        local okRun, runErr = pcall(fn)
        if not okRun then
            MakeToast("⚠️ Lỗi Thực Thi", label .. ": " .. tostring(runErr), Theme.AccentOff)
        end
    end)
end

createDivider(page4, "CÔNG CỤ SCRIPT NGOÀI")
createDualButtons(
    page4, "💻 LỆNH ADMIN", Theme.Brand,
    function() runExternalScript("Lệnh Admin", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source") end,
    "📁 MENU TP SAVE", Theme.Brand,
    function() runExternalScript("Menu TP Save", "https://raw.githubusercontent.com/haudeptrai2k6/menu-hack-vip13/refs/heads/main/menu-save.lua") end
)
createDualButtons(
    page4, "🕊️ FLY V1", Theme.Brand,
    function() runExternalScript("Fly V1", "https://gist.githubusercontent.com/meozoneYT/bf037dff9f0a70017304ddd67fdcd370/raw/e14e74f425b060df523343cf30b787074eb3c5d2/arceus%2520x%2520fly%25202%2520obflucator") end,
    "🕊️ FLY V2", Theme.Brand,
    function() runExternalScript("Fly V2", "https://raw.githubusercontent.com/XNEOFF/FlyGuiV3/main/FlyGuiV3.txt") end
)
createDualButtons(
    page4, "🕊️ FLY V3", Theme.Brand,
    function() runExternalScript("Fly V3", "https://raw.githubusercontent.com/haudeptrai2k6/menu-hack-vip/refs/heads/main/menu-fly.lua") end,
    "🎯 TP PLAYS", Theme.Brand,
    function() runExternalScript("TP Plays", "https://raw.githubusercontent.com/haudeptrai2k6/hack.lua/refs/heads/main/menu-tp-play.lua") end
)

end

-- ============================================================================
-- [PHẦN 08] TAB 5: NHẠC ID (THÙNG RÁC 3 CHẾ ĐỘ, ĐỔI BÀI, ÂM LƯỢNG 0-10 & TỰ LỌC)
-- ============================================================================
do
    local currentSound = nil; local currentMusicId = ""; local savedMusicList = {}; local isMusicPaused = false
    local timerActive = false
    local timerEndTime = 0

    local GlossPalette = {
        RimWhite = Color3.fromRGB(95, 225, 255),
        RimActive = Color3.fromRGB(85, 255, 190),
        OuterBevel = Color3.fromRGB(10, 14, 34),
        InnerTop = Color3.fromRGB(30, 74, 172),
        InnerMid = Color3.fromRGB(20, 42, 112),
        InnerBottom = Color3.fromRGB(14, 16, 56),
        InnerActiveTop = Color3.fromRGB(32, 132, 145),
        InnerActiveMid = Color3.fromRGB(22, 92, 108),
        InnerActiveBottom = Color3.fromRGB(14, 48, 68),
        InnerStroke = Color3.fromRGB(78, 128, 235),
        IconWhite = Color3.fromRGB(244, 248, 255),
        IconShadow = Color3.fromRGB(182, 198, 225),
        Shine = Color3.fromRGB(215, 250, 255)
    }

    local NeonIconColors = {
        CyanTop = Color3.fromRGB(175, 248, 255),
        BlueMid = Color3.fromRGB(108, 158, 255),
        PurpleBot = Color3.fromRGB(228, 118, 255),
        MagentaTop = Color3.fromRGB(238, 135, 255),
        MagentaBot = Color3.fromRGB(178, 62, 245),
        RimCyan = Color3.fromRGB(62, 242, 255),
        RimBlue = Color3.fromRGB(58, 128, 255),
        RimPurple = Color3.fromRGB(212, 58, 255),
        DarkOutline = Color3.fromRGB(10, 14, 38)
    }

    local function applyNeonTriGrad(parent, rot)
        local g = Instance.new("UIGradient", parent)
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, NeonIconColors.CyanTop),
            ColorSequenceKeypoint.new(0.52, NeonIconColors.BlueMid),
            ColorSequenceKeypoint.new(1, NeonIconColors.PurpleBot)
        })
        g.Rotation = rot or 90
        return g
    end

    local function applyRimNeonGrad(strokeObj, isActive)
        local g = strokeObj:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", strokeObj)
        g.Rotation = 90
        if isActive then
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(135, 255, 220)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(55, 235, 185)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(65, 200, 255))
            })
        else
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, NeonIconColors.RimCyan),
                ColorSequenceKeypoint.new(0.5, NeonIconColors.RimBlue),
                ColorSequenceKeypoint.new(1, NeonIconColors.RimPurple)
            })
        end
        return g
    end

    -- Hàm tạo nút tròn 3D Cyber-Neon Glossy theo đúng mẫu 1000085251.png
    local function createGlossyCircleBtn(parent, diameter, posUDim, anchorPt)
        local outer = Instance.new("TextButton", parent)
        outer.Size = UDim2.new(0, diameter, 0, diameter)
        outer.Position = posUDim
        if anchorPt then outer.AnchorPoint = anchorPt end
        outer.BackgroundColor3 = GlossPalette.OuterBevel
        outer.Text = ""
        outer.AutoButtonColor = false
        outer.ZIndex = 11
        Instance.new("UICorner", outer).CornerRadius = UDim.new(1, 0)

        local rimStroke = Instance.new("UIStroke", outer)
        rimStroke.Color = Color3.fromRGB(255, 255, 255)
        rimStroke.Thickness = 1.65
        rimStroke.Transparency = 0.02
        rimStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        applyRimNeonGrad(rimStroke, false)

        local pad = math.max(2, math.floor(diameter * 0.10))
        local inner = Instance.new("Frame", outer)
        inner.Name = "InnerFace"
        inner.Size = UDim2.new(1, -pad * 2, 1, -pad * 2)
        inner.Position = UDim2.new(0, pad, 0, pad)
        inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        inner.BorderSizePixel = 0
        inner.ZIndex = 12
        Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)

        local innerGrad = addSoftGradient(inner, GlossPalette.InnerTop, GlossPalette.InnerBottom, 90)
        local innerStroke = Instance.new("UIStroke", inner)
        innerStroke.Color = GlossPalette.InnerStroke
        innerStroke.Thickness = 0.85
        innerStroke.Transparency = 0.32

        local sDot = math.max(2, math.floor(diameter * 0.08))
        local shineOval = Instance.new("Frame", inner)
        shineOval.Size = UDim2.new(0, math.max(4, math.floor(diameter * 0.22)), 0, sDot)
        shineOval.Position = UDim2.new(0.14, 0, 0.14, 0)
        shineOval.Rotation = -34
        shineOval.BackgroundColor3 = GlossPalette.Shine
        shineOval.BackgroundTransparency = 0.22
        shineOval.BorderSizePixel = 0
        shineOval.ZIndex = 13
        Instance.new("UICorner", shineOval).CornerRadius = UDim.new(1, 0)

        local shineDot = Instance.new("Frame", inner)
        shineDot.Size = UDim2.new(0, sDot, 0, sDot)
        shineDot.Position = UDim2.new(0.38, 0, 0.08, 0)
        shineDot.BackgroundColor3 = GlossPalette.Shine
        shineDot.BackgroundTransparency = 0.35
        shineDot.BorderSizePixel = 0
        shineDot.ZIndex = 13
        Instance.new("UICorner", shineDot).CornerRadius = UDim.new(1, 0)

        local iconHolder = Instance.new("Frame", inner)
        iconHolder.Name = "IconHolder"
        iconHolder.Size = UDim2.new(1, 0, 1, 0)
        iconHolder.BackgroundTransparency = 1
        iconHolder.ZIndex = 14

        return outer, iconHolder, rimStroke, innerGrad
    end

    -- Hàm tạo thanh Pill dài 3D Cyber-Neon Glossy đồng bộ viền Cyan-Blue-Purple
    local function createGlossyPillFrame(parent, sizeUDim, posUDim, order)
        local outer = Instance.new("Frame", parent)
        outer.Size = sizeUDim
        if posUDim then outer.Position = posUDim end
        if order then outer.LayoutOrder = order end
        outer.BackgroundColor3 = GlossPalette.OuterBevel
        outer.BorderSizePixel = 0
        outer.ZIndex = 10
        Instance.new("UICorner", outer).CornerRadius = UDim.new(1, 0)

        local rimStroke = Instance.new("UIStroke", outer)
        rimStroke.Color = Color3.fromRGB(255, 255, 255)
        rimStroke.Thickness = 1.45
        rimStroke.Transparency = 0.06
        applyRimNeonGrad(rimStroke, false)

        local inner = Instance.new("Frame", outer)
        inner.Name = "InnerPill"
        inner.Size = UDim2.new(1, -4, 1, -4)
        inner.Position = UDim2.new(0, 2, 0, 2)
        inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        inner.BorderSizePixel = 0
        inner.ZIndex = 11
        Instance.new("UICorner", inner).CornerRadius = UDim.new(1, 0)
        local innerGrad = addSoftGradient(inner, GlossPalette.InnerTop, GlossPalette.InnerBottom, 90)

        local innerStroke = Instance.new("UIStroke", inner)
        innerStroke.Color = GlossPalette.InnerStroke
        innerStroke.Thickness = 0.8
        innerStroke.Transparency = 0.38

        return outer, inner, rimStroke, innerGrad
    end

    -- Hàm dựng Logo 3D PUBLIC (Xanh Băng), PRIVATE (Lửa Vàng) và LOADING (Đa sắc Xanh-Tím-Hồng-Cam-Vàng theo mẫu 1000085253.png)
    local function createStatusLogoEmblem(parent, statusType, posUDim, sizeUDim)
        local btn = Instance.new("TextButton", parent)
        btn.Size = sizeUDim or UDim2.new(0, 56, 0, 19)
        btn.Position = posUDim or UDim2.new(1, -110, 0.5, -9.5)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 14

        local aura1 = Instance.new("Frame", btn)
        aura1.Size = UDim2.new(1, 0, 0.78, 0)
        aura1.AnchorPoint = Vector2.new(0.5, 0.5)
        aura1.Position = UDim2.new(0.5, 0, 0.5, 0)
        aura1.Rotation = -10
        aura1.BackgroundTransparency = 1
        aura1.ZIndex = 14
        Instance.new("UICorner", aura1).CornerRadius = UDim.new(1, 0)
        local aura1Stroke = Instance.new("UIStroke", aura1)
        aura1Stroke.Thickness = 1.35
        local aura1Grad = Instance.new("UIGradient", aura1Stroke)

        local aura2 = Instance.new("Frame", btn)
        aura2.Size = UDim2.new(0.92, 0, 0.68, 0)
        aura2.AnchorPoint = Vector2.new(0.5, 0.5)
        aura2.Position = UDim2.new(0.5, 0, 0.5, 0)
        aura2.Rotation = 9
        aura2.BackgroundTransparency = 1
        aura2.ZIndex = 14
        Instance.new("UICorner", aura2).CornerRadius = UDim.new(1, 0)
        local aura2Stroke = Instance.new("UIStroke", aura2)
        aura2Stroke.Thickness = 1.05

        local coreShield = Instance.new("Frame", btn)
        coreShield.Size = UDim2.new(0.94, 0, 0.76, 0)
        coreShield.AnchorPoint = Vector2.new(0.5, 0.5)
        coreShield.Position = UDim2.new(0.5, 0, 0.5, 0)
        coreShield.Rotation = -3
        coreShield.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        coreShield.BorderSizePixel = 0
        coreShield.ZIndex = 15
        Instance.new("UICorner", coreShield).CornerRadius = UDim.new(0.38, 0)
        local shieldGrad = Instance.new("UIGradient", coreShield)
        shieldGrad.Rotation = 90
        local shieldStroke = Instance.new("UIStroke", coreShield)
        shieldStroke.Thickness = 1.0

        local shadowTxt = Instance.new("TextLabel", btn)
        shadowTxt.Size = UDim2.new(1, 6, 1, 0)
        shadowTxt.AnchorPoint = Vector2.new(0.5, 0.5)
        shadowTxt.Position = UDim2.new(0.5, 1, 0.5, 1.4)
        shadowTxt.Rotation = -4
        shadowTxt.BackgroundTransparency = 1
        shadowTxt.Font = Enum.Font.GothamBlack
        shadowTxt.ZIndex = 16

        local mainTxt = Instance.new("TextLabel", btn)
        mainTxt.Size = UDim2.new(1, 6, 1, 0)
        mainTxt.AnchorPoint = Vector2.new(0.5, 0.5)
        mainTxt.Position = UDim2.new(0.5, 0, 0.5, 0)
        mainTxt.Rotation = -4
        mainTxt.BackgroundTransparency = 1
        mainTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
        mainTxt.Font = Enum.Font.GothamBlack
        mainTxt.ZIndex = 17
        local txtGrad = Instance.new("UIGradient", mainTxt)
        txtGrad.Rotation = 90
        local txtStroke = Instance.new("UIStroke", mainTxt)
        txtStroke.Thickness = 1.1

        local function applyMode(mode)
            if mode == "public" then
                txtGrad.Rotation = 90
                aura1Grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 235, 255)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(35, 115, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 55, 255))
                })
                aura2Stroke.Color = Color3.fromRGB(65, 215, 255)
                shieldGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 38, 88)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 14, 38))
                })
                shieldStroke.Color = Color3.fromRGB(65, 210, 255)
                shadowTxt.Text = "PUBLIC"
                shadowTxt.TextSize = 8.2
                shadowTxt.TextColor3 = Color3.fromRGB(6, 12, 34)
                mainTxt.Text = "PUBLIC"
                mainTxt.TextSize = 8.2
                txtStroke.Color = Color3.fromRGB(10, 24, 62)
                txtGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(248, 254, 255)),
                    ColorSequenceKeypoint.new(0.52, Color3.fromRGB(95, 218, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(42, 118, 255))
                })
            elseif mode == "private" then
                txtGrad.Rotation = 90
                aura1Grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 230, 65)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 95, 18)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 18, 15))
                })
                aura2Stroke.Color = Color3.fromRGB(255, 135, 25)
                shieldGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(78, 16, 10)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 6, 6))
                })
                shieldStroke.Color = Color3.fromRGB(255, 145, 30)
                shadowTxt.Text = "PRIVATE"
                shadowTxt.TextSize = 7.6
                shadowTxt.TextColor3 = Color3.fromRGB(28, 4, 4)
                mainTxt.Text = "PRIVATE"
                mainTxt.TextSize = 7.6
                txtStroke.Color = Color3.fromRGB(48, 10, 6)
                txtGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 250, 125)),
                    ColorSequenceKeypoint.new(0.52, Color3.fromRGB(255, 182, 28)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 68, 14))
                })
            else
                -- Logo 3D LOADING (Chuyển sắc ngang Xanh Băng -> Lam -> Tím -> Hồng -> Đỏ Cam -> Vàng theo đúng mẫu 1000085253.png)
                aura1Grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 240, 255)),
                    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(195, 55, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 195, 35))
                })
                aura2Stroke.Color = Color3.fromRGB(205, 85, 255)
                shieldGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 22, 58)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 14, 52)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 18, 18))
                })
                shieldStroke.Color = Color3.fromRGB(195, 85, 255)
                shadowTxt.Text = "LOADING"
                shadowTxt.TextSize = 7.3
                shadowTxt.TextColor3 = Color3.fromRGB(12, 8, 28)
                mainTxt.Text = "LOADING"
                mainTxt.TextSize = 7.3
                txtStroke.Color = Color3.fromRGB(22, 10, 42)
                txtGrad.Rotation = 0
                txtGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(165, 252, 255)),
                    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(68, 168, 255)),
                    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(178, 88, 255)),
                    ColorSequenceKeypoint.new(0.64, Color3.fromRGB(255, 78, 198)),
                    ColorSequenceKeypoint.new(0.84, Color3.fromRGB(255, 98, 35)),
                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 232, 65))
                })
            end
        end

        applyMode(statusType)
        return btn, applyMode
    end

    -- Bộ vẽ biểu tượng 3D Cyber-Neon theo mẫu ảnh 1000085251.png
    local function drawGlossyIcon(holder, iconType, scale)
        local sc = scale or 1
        local function makeNeonPart(w, h, xOff, yOff, rot, radiusScale, zIdx, customGradMode, withStroke)
            local f = Instance.new("Frame", holder)
            f.Size = UDim2.new(0, w * sc, 0, h * sc)
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.new(0.5, xOff * sc, 0.5, yOff * sc)
            if rot and rot ~= 0 then f.Rotation = rot end
            f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            f.BorderSizePixel = 0
            f.ZIndex = zIdx or 15
            Instance.new("UICorner", f).CornerRadius = UDim.new(radiusScale or 0.42, 0)
            if customGradMode == "cyan_blue" then
                addSoftGradient(f, NeonIconColors.CyanTop, NeonIconColors.BlueMid, 90)
            elseif customGradMode == "purple_magenta" then
                addSoftGradient(f, NeonIconColors.MagentaTop, NeonIconColors.MagentaBot, 90)
            else
                applyNeonTriGrad(f, 90)
            end
            if withStroke ~= false then
                local st = Instance.new("UIStroke", f)
                st.Color = NeonIconColors.DarkOutline
                st.Thickness = 0.8
                st.Transparency = 0.18
            end
            return f
        end

        local function makeDarkCutout(w, h, xOff, yOff, rot, radiusScale, zIdx)
            local f = Instance.new("Frame", holder)
            f.Size = UDim2.new(0, w * sc, 0, h * sc)
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.new(0.5, xOff * sc, 0.5, yOff * sc)
            if rot and rot ~= 0 then f.Rotation = rot end
            f.BackgroundColor3 = GlossPalette.OuterBevel
            f.BorderSizePixel = 0
            f.ZIndex = zIdx or 16
            Instance.new("UICorner", f).CornerRadius = UDim.new(radiusScale or 0.3, 0)
            return f
        end

        if iconType == "Play" then
            makeNeonPart(3.2, 12.6, -3.4, 0, 0, 1, 15, nil, false)
            makeNeonPart(3.2, 10.2, -1.5, 0, 0, 1, 15, nil, false)
            makeNeonPart(3.2, 7.6, 0.4, 0, 0, 1, 15, nil, false)
            makeNeonPart(3.2, 5.2, 2.3, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.6, 3.0, 4.0, 0, 0, 1, 15, nil, false)
        elseif iconType == "Pause" then
            makeNeonPart(4.2, 12.4, -3.3, 0, 0, 0.38, 15, nil, true)
            makeNeonPart(4.2, 12.4, 3.3, 0, 0, 0.38, 15, nil, true)
        elseif iconType == "NextTrack" then
            makeNeonPart(2.7, 11.0, -4.2, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.7, 8.4, -2.5, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.7, 5.8, -0.8, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.5, 3.4, 0.8, 0, 0, 1, 15, nil, false)
            makeNeonPart(3.0, 11.2, 3.9, 0, 0, 0.4, 16, nil, true)
        elseif iconType == "PrevTrack" then
            makeNeonPart(3.0, 11.2, -3.9, 0, 0, 0.4, 16, nil, true)
            makeNeonPart(2.5, 3.4, -0.8, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.7, 5.8, 0.8, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.7, 8.4, 2.5, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.7, 11.0, 4.2, 0, 0, 1, 15, nil, false)
        elseif iconType == "FastForward" then
            makeNeonPart(2.2, 9.8, -5.6, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.2, 7.2, -4.1, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.2, 4.6, -2.6, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.0, 2.6, -1.2, 0, 0, 1, 15, nil, false)

            makeNeonPart(2.2, 9.8, 0.8, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.2, 7.2, 2.3, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.2, 4.6, 3.8, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.0, 2.6, 5.2, 0, 0, 1, 16, nil, false)
        elseif iconType == "Rewind" then
            makeNeonPart(2.0, 2.6, -5.2, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.2, 4.6, -3.8, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.2, 7.2, -2.3, 0, 0, 1, 16, nil, false)
            makeNeonPart(2.2, 9.8, -0.8, 0, 0, 1, 16, nil, false)

            makeNeonPart(2.0, 2.6, 1.2, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.2, 4.6, 2.6, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.2, 7.2, 4.1, 0, 0, 1, 15, nil, false)
            makeNeonPart(2.2, 9.8, 5.6, 0, 0, 1, 15, nil, false)
        elseif iconType == "Shuffle" then
            makeNeonPart(4.2, 2.4, -4.8, -3.4, 0, 0.5, 15, "purple_magenta", false)
            makeNeonPart(7.8, 2.4, -0.4, 0, 42, 0.5, 15, "purple_magenta", false)
            makeNeonPart(3.8, 2.4, 3.2, 3.4, 0, 0.5, 15, "purple_magenta", false)
            makeNeonPart(3.6, 2.1, 4.8, 2.3, 35, 0.45, 16, "purple_magenta", false)
            makeNeonPart(3.6, 2.1, 4.8, 4.5, -35, 0.45, 16, "purple_magenta", false)

            makeNeonPart(4.2, 2.4, -4.8, 3.4, 0, 0.5, 17, "cyan_blue", false)
            makeNeonPart(7.8, 2.4, -0.4, 0, -42, 0.5, 17, "cyan_blue", false)
            makeNeonPart(3.8, 2.4, 3.2, -3.4, 0, 0.5, 17, "cyan_blue", false)
            makeNeonPart(3.6, 2.1, 4.8, -4.5, 35, 0.45, 18, "cyan_blue", false)
            makeNeonPart(3.6, 2.1, 4.8, -2.3, -35, 0.45, 18, "cyan_blue", false)
        elseif iconType == "Cross" then
            makeNeonPart(13.0, 3.2, 0, 0, 45, 0.5, 15, nil, false)
            makeNeonPart(13.0, 3.2, 0, 0, -45, 0.5, 15, nil, false)
        elseif iconType == "MusicNote" then
            makeNeonPart(6.4, 4.6, -1.8, 3.5, -22, 1, 16, "purple_magenta", false)
            makeNeonPart(2.5, 11.0, 0.8, -1.0, 8, 0.4, 15, nil, false)
            makeNeonPart(5.8, 2.6, 3.0, -4.4, 24, 0.5, 16, "cyan_blue", false)
        elseif iconType == "PlaylistNote" then
            makeNeonPart(10.2, 2.6, -1.8, -4.0, 0, 0.5, 15, "cyan_blue", true)
            makeNeonPart(10.2, 2.6, -1.8, -0.2, 0, 0.5, 15, "cyan_blue", true)
            makeNeonPart(7.0, 2.6, -3.4, 3.6, 0, 0.5, 15, "purple_magenta", true)
            makeNeonPart(3.6, 2.8, 2.0, 4.6, -18, 1, 17, "purple_magenta", false)
            makeNeonPart(3.6, 2.8, 5.8, 3.6, -18, 1, 17, "purple_magenta", false)
            makeNeonPart(1.8, 7.0, 3.0, 1.4, 0, 0.35, 16, nil, false)
            makeNeonPart(1.8, 7.0, 6.8, 0.4, 0, 0.35, 16, nil, false)
            makeNeonPart(5.4, 2.1, 4.9, -1.8, -14, 0.4, 17, "cyan_blue", false)
        elseif iconType == "Floppy" then
            makeNeonPart(13.0, 13.0, 0, 0, 0, 0.22, 15, nil, true)
            makeDarkCutout(7.4, 4.6, -0.4, -4.0, 0, 0.25, 16)
            makeNeonPart(2.4, 3.2, 1.2, -4.0, 0, 0.3, 17, "cyan_blue", false)
            makeDarkCutout(9.8, 6.0, 0, 3.5, 0, 0.22, 16)
            local lblPart = Instance.new("Frame", holder)
            lblPart.Size = UDim2.new(0, 8.0 * sc, 0, 4.8 * sc); lblPart.AnchorPoint = Vector2.new(0.5, 0.5)
            lblPart.Position = UDim2.new(0.5, 0, 0.5, 3.6 * sc); lblPart.BackgroundColor3 = Color3.fromRGB(235, 245, 255)
            lblPart.BorderSizePixel = 0; lblPart.ZIndex = 17
            Instance.new("UICorner", lblPart).CornerRadius = UDim.new(0.2, 0)
            makeDarkCutout(5.2, 1.0, 0, 2.8, 0, 0.5, 18)
            makeDarkCutout(5.2, 1.0, 0, 4.4, 0, 0.5, 18)
        elseif iconType == "DoubleLoop" then
            local r = 5.2
            for a = -152, -32, 15 do
                local rad = math.rad(a)
                makeNeonPart(3.0, 2.6, math.cos(rad) * r, math.sin(rad) * r, a + 90, 1, 16, "cyan_blue", false)
            end
            makeNeonPart(5.0, 2.4, 4.6, -1.5, -32, 0.45, 17, "cyan_blue", false)
            makeNeonPart(5.0, 2.4, 5.4, -2.9, -112, 0.45, 17, "cyan_blue", false)
            makeNeonPart(3.2, 2.8, 4.7, -2.1, 18, 0.45, 17, "cyan_blue", false)

            for a = 28, 148, 15 do
                local rad = math.rad(a)
                makeNeonPart(3.0, 2.6, math.cos(rad) * r, math.sin(rad) * r, a + 90, 1, 16, "purple_magenta", false)
            end
            makeNeonPart(5.0, 2.4, -4.6, 1.5, -32, 0.45, 17, "purple_magenta", false)
            makeNeonPart(5.0, 2.4, -5.4, 2.9, -112, 0.45, 17, "purple_magenta", false)
            makeNeonPart(3.2, 2.8, -4.7, 2.1, 18, 0.45, 17, "purple_magenta", false)
        elseif iconType == "Stopwatch" then
            makeNeonPart(5.2, 2.0, 0, -6.9, 0, 0.45, 16, "cyan_blue", false)
            makeNeonPart(2.2, 2.0, 0, -5.5, 0, 0.2, 15, "cyan_blue", false)

            local dial = Instance.new("Frame", holder)
            dial.Size = UDim2.new(0, 11.8 * sc, 0, 11.8 * sc)
            dial.AnchorPoint = Vector2.new(0.5, 0.5)
            dial.Position = UDim2.new(0.5, 0, 0.5, 1.2 * sc)
            dial.BackgroundTransparency = 1
            dial.ZIndex = 15
            Instance.new("UICorner", dial).CornerRadius = UDim.new(1, 0)
            local dSt = Instance.new("UIStroke", dial)
            dSt.Color = Color3.fromRGB(255, 255, 255)
            dSt.Thickness = 2.2 * sc
            applyNeonTriGrad(dSt, 90)

            makeNeonPart(2.0, 4.2, -0.5, 0.1, 0, 0.45, 17, "cyan_blue", false)
            makeNeonPart(3.6, 2.0, 0.8, 1.2, 0, 0.45, 17, "purple_magenta", false)
        end
    end

    local function formatTime(sec)
        sec = math.max(0, math.floor(tonumber(sec) or 0))
        local hrs = math.floor(sec / 3600)
        local mins = math.floor((sec % 3600) / 60)
        local remSec = sec % 60
        if hrs > 0 then
            return string.format("%02d:%02d:%02d", hrs, mins, remSec)
        end
        return string.format("%02d:%02d", mins, remSec)
    end

    -- 1. KHUNG TRÊN CÙNG (LayoutOrder = 1): NÚT NỐT NHẠC + PILL NHẬP ID + NÚT XÓA NHANH ID (THÙNG RÁC 3 CHẾ ĐỘ) + NÚT LƯU (💾) + LOGO LOADING/PUBLIC/PRIVATE
    local musicIdBox, clearIdBtn, playTrashClearAnim, saveIdBtn, nowPlayingLabel, musicTimeLabel, seekFill, seekKnob
    local topStatusBtn, setTopStatusMode
    local seekDragInput = nil
    local noteBadge
    do
        local topMusicCard = Instance.new("Frame", page5)
        topMusicCard.Size = UDim2.new(0.94, 0, 0, 56)
        topMusicCard.BackgroundColor3 = Theme.ItemBg
        topMusicCard.LayoutOrder = 1; topMusicCard.ZIndex = 10
        Instance.new("UICorner", topMusicCard).CornerRadius = UDim.new(0, 10)
        local tmStroke = Instance.new("UIStroke", topMusicCard); tmStroke.Color = Theme.Stroke; tmStroke.Thickness = 1
        table.insert(RGBElements, {Type = "Info", Stroke = tmStroke})

        local noteHolder
        noteBadge, noteHolder = createGlossyCircleBtn(topMusicCard, 25, UDim2.new(0, 6, 0, 4))
        drawGlossyIcon(noteHolder, "MusicNote", 0.78)

        -- Mở chỗ cho nút Xóa ID nhanh (Thùng rác 3D 3 trạng thái) + nút Lưu (💾) ở bên phải thanh nhập ID
        local inputPillOuter, inputPillInner = createGlossyPillFrame(topMusicCard, UDim2.new(1, -96, 0, 25), UDim2.new(0, 34, 0, 4))
        musicIdBox = Instance.new("TextBox", inputPillInner)
        musicIdBox.Size = UDim2.new(1, -18, 1, 0); musicIdBox.Position = UDim2.new(0, 9, 0, 0)
        musicIdBox.BackgroundTransparency = 1; musicIdBox.PlaceholderText = "Nhập ID Nhạc để phát..."
        musicIdBox.PlaceholderColor3 = Color3.fromRGB(168, 184, 204); musicIdBox.Text = ""
        musicIdBox.TextColor3 = GlossPalette.IconWhite
        musicIdBox.Font = Enum.Font.GothamSemibold; musicIdBox.TextSize = 8.8
        musicIdBox.TextXAlignment = Enum.TextXAlignment.Left
        musicIdBox.ClearTextOnFocus = false; musicIdBox.ZIndex = 13

        -- Nút Xóa ID Nhanh với Mô hình Thùng Rác 3D Cyber-Neon 3 Trạng Thái (Đóng -> Mở nắp tia sáng -> Nghiêng văng mảnh vỡ)
        local clearHolder, clearRimStroke
        clearIdBtn, clearHolder, clearRimStroke = createGlossyCircleBtn(topMusicCard, 25, UDim2.new(1, -59, 0, 4))
        do
            local canGroup = Instance.new("Frame", clearHolder)
            canGroup.Size = UDim2.new(1, 0, 1, 0)
            canGroup.AnchorPoint = Vector2.new(0.5, 0.5)
            canGroup.Position = UDim2.new(0.5, 0, 0.5, 0)
            canGroup.BackgroundTransparency = 1
            canGroup.ZIndex = 15

            -- Thân thùng rác (Cyan -> Blue -> Purple) + 3 khe dọc tối
            local canBody = Instance.new("Frame", canGroup)
            canBody.Size = UDim2.new(0, 9, 0, 8.5)
            canBody.AnchorPoint = Vector2.new(0.5, 0.5)
            canBody.Position = UDim2.new(0.5, 0, 0.5, 2.6)
            canBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            canBody.BorderSizePixel = 0
            canBody.ZIndex = 15
            Instance.new("UICorner", canBody).CornerRadius = UDim.new(0, 2)
            applyNeonTriGrad(canBody, 135)
            local cbStroke = Instance.new("UIStroke", canBody)
            cbStroke.Color = NeonIconColors.DarkOutline; cbStroke.Thickness = 0.85

            for _, xOff in ipairs({-2.5, 0, 2.5}) do
                local slot = Instance.new("Frame", canBody)
                slot.Size = UDim2.new(0, 1.3, 0, 5.2)
                slot.AnchorPoint = Vector2.new(0.5, 0.5)
                slot.Position = UDim2.new(0.5, xOff, 0.5, 0.2)
                slot.BackgroundColor3 = Color3.fromRGB(14, 20, 56)
                slot.BorderSizePixel = 0
                slot.ZIndex = 16
                Instance.new("UICorner", slot).CornerRadius = UDim.new(1, 0)
            end

            -- Miệng viền trên thân thùng
            local canRim = Instance.new("Frame", canGroup)
            canRim.Size = UDim2.new(0, 10.6, 0, 1.8)
            canRim.AnchorPoint = Vector2.new(0.5, 0.5)
            canRim.Position = UDim2.new(0.5, 0, 0.5, -2.0)
            canRim.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            canRim.BorderSizePixel = 0
            canRim.ZIndex = 16
            Instance.new("UICorner", canRim).CornerRadius = UDim.new(1, 0)
            applyNeonTriGrad(canRim, 135)

            -- Nhóm nắp thùng rác xoay quanh bản lề trái (Chế độ 1: đóng 0°, Chế độ 2: mở -34°, Chế độ 3: mở toang -56°)
            local lidPivot = Instance.new("Frame", canGroup)
            lidPivot.Size = UDim2.new(0, 11, 0, 4.4)
            lidPivot.AnchorPoint = Vector2.new(0, 1)
            lidPivot.Position = UDim2.new(0.5, -5.5, 0.5, -2.2)
            lidPivot.BackgroundTransparency = 1
            lidPivot.ZIndex = 17

            local lidBar = Instance.new("Frame", lidPivot)
            lidBar.Size = UDim2.new(1, 0, 0, 2.2)
            lidBar.Position = UDim2.new(0, 0, 1, -2.2)
            lidBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            lidBar.BorderSizePixel = 0
            lidBar.ZIndex = 17
            Instance.new("UICorner", lidBar).CornerRadius = UDim.new(1, 0)
            applyNeonTriGrad(lidBar, 135)
            local lbStroke = Instance.new("UIStroke", lidBar)
            lbStroke.Color = NeonIconColors.DarkOutline; lbStroke.Thickness = 0.75

            local lidHandle = Instance.new("Frame", lidPivot)
            lidHandle.Size = UDim2.new(0, 4.6, 0, 2.2)
            lidHandle.AnchorPoint = Vector2.new(0.5, 1)
            lidHandle.Position = UDim2.new(0.5, 0, 1, -1.8)
            lidHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            lidHandle.BorderSizePixel = 0
            lidHandle.ZIndex = 16
            Instance.new("UICorner", lidHandle).CornerRadius = UDim.new(0, 2)
            applyNeonTriGrad(lidHandle, 90)
            local lhHole = Instance.new("Frame", lidHandle)
            lhHole.Size = UDim2.new(0, 2.2, 0, 1.0)
            lhHole.AnchorPoint = Vector2.new(0.5, 1)
            lhHole.Position = UDim2.new(0.5, 0, 1, -0.3)
            lhHole.BackgroundColor3 = Color3.fromRGB(14, 20, 56)
            lhHole.BorderSizePixel = 0
            lhHole.ZIndex = 17
            Instance.new("UICorner", lhHole).CornerRadius = UDim.new(1, 0)

            -- Chế độ 2: 2 tia sáng neon bật ra bên phải khi mở nắp (theo mẫu 3)
            local sparks = {}
            for idx, spCfg in ipairs({
                {x = 5.4, y = -5.6, rot = -38, w = 3.4, h = 1.6},
                {x = 6.4, y = -3.4, rot = -12, w = 3.6, h = 1.5}
            }) do
                local sp = Instance.new("Frame", clearHolder)
                sp.Size = UDim2.new(0, spCfg.w, 0, spCfg.h)
                sp.AnchorPoint = Vector2.new(0.5, 0.5)
                sp.Position = UDim2.new(0.5, spCfg.x, 0.5, spCfg.y)
                sp.Rotation = spCfg.rot
                sp.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                sp.BorderSizePixel = 0
                sp.Visible = false
                sp.ZIndex = 18
                Instance.new("UICorner", sp).CornerRadius = UDim.new(0, 1)
                applyNeonTriGrad(sp, 90)
                sparks[idx] = sp
            end

            -- Chế độ 3: 5 mảnh vuông/kim cương neon Cyan & Tím văng ra khi xóa (theo mẫu 2)
            local burstBits = {}
            local bitSpecs = {
                {sx = -1.5, sy = -3.0, ex = -5.5, ey = -9.5, sz = 2.4, col = Color3.fromRGB(238, 120, 255)},
                {sx = 0.5,  sy = -3.2, ex = 0.2,  ey = -10.5, sz = 2.6, col = Color3.fromRGB(115, 245, 255)},
                {sx = 2.0,  sy = -3.0, ex = 5.8,  ey = -9.2, sz = 3.0, col = Color3.fromRGB(145, 220, 255)},
                {sx = 3.0,  sy = -2.2, ex = 7.6,  ey = -5.4, sz = 2.2, col = Color3.fromRGB(220, 140, 255)},
                {sx = -0.2, sy = -2.5, ex = -3.0, ey = -7.5, sz = 2.0, col = Color3.fromRGB(95, 225, 255)}
            }
            for idx, bs in ipairs(bitSpecs) do
                local bit = Instance.new("Frame", clearHolder)
                bit.Size = UDim2.new(0, bs.sz, 0, bs.sz)
                bit.AnchorPoint = Vector2.new(0.5, 0.5)
                bit.Position = UDim2.new(0.5, bs.sx, 0.5, bs.sy)
                bit.Rotation = 45
                bit.BackgroundColor3 = bs.col
                bit.BorderSizePixel = 0
                bit.Visible = false
                bit.ZIndex = 19
                Instance.new("UICorner", bit).CornerRadius = UDim.new(0, 1)
                burstBits[idx] = {obj = bit, spec = bs}
            end

            local trashAnimTicket = 0
            playTrashClearAnim = function()
                trashAnimTicket = trashAnimTicket + 1
                local myTicket = trashAnimTicket
                task.spawn(function()
                    -- Trạng thái 2: Mở nắp thùng + bật 2 tia sáng neon
                    applyRimNeonGrad(clearRimStroke, true)
                    TweenService:Create(lidPivot, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Rotation = -34,
                        Position = UDim2.new(0.5, -6.0, 0.5, -3.0)
                    }):Play()
                    for _, sp in ipairs(sparks) do
                        sp.Visible = true
                        sp.BackgroundTransparency = 0
                    end
                    task.wait(0.14)
                    if myTicket ~= trashAnimTicket then return end

                    -- Trạng thái 3: Nghiêng thùng, mở toang nắp + văng các mảnh neon xóa ID
                    for _, sp in ipairs(sparks) do sp.Visible = false end
                    TweenService:Create(canGroup, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Rotation = -11,
                        Position = UDim2.new(0.5, 0, 0.5, 1)
                    }):Play()
                    TweenService:Create(lidPivot, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Rotation = -56,
                        Position = UDim2.new(0.5, -6.8, 0.5, -3.5)
                    }):Play()
                    for _, b in ipairs(burstBits) do
                        b.obj.Position = UDim2.new(0.5, b.spec.sx, 0.5, b.spec.sy)
                        b.obj.Rotation = 45
                        b.obj.BackgroundTransparency = 0
                        b.obj.Visible = true
                        TweenService:Create(b.obj, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.new(0.5, b.spec.ex, 0.5, b.spec.ey),
                            Rotation = 135,
                            BackgroundTransparency = 1
                        }):Play()
                    end
                    task.wait(0.30)
                    if myTicket ~= trashAnimTicket then return end

                    -- Trở về Trạng thái 1: Đóng nắp thùng gọn gàng
                    for _, b in ipairs(burstBits) do b.obj.Visible = false end
                    TweenService:Create(canGroup, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Rotation = 0,
                        Position = UDim2.new(0.5, 0, 0.5, 0)
                    }):Play()
                    TweenService:Create(lidPivot, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Rotation = 0,
                        Position = UDim2.new(0.5, -5.5, 0.5, -2.2)
                    }):Play()
                    applyRimNeonGrad(clearRimStroke, false)
                end)
            end
        end

        local saveHolder
        saveIdBtn, saveHolder = createGlossyCircleBtn(topMusicCard, 25, UDim2.new(1, -31, 0, 4))
        drawGlossyIcon(saveHolder, "Floppy", 0.78)

        -- Huy hiệu Logo 3D LOADING / PUBLIC / PRIVATE ngay trên thanh trạng thái khi kiểm tra hoặc phát nhạc
        topStatusBtn, setTopStatusMode = createStatusLogoEmblem(
            topMusicCard,
            "loading",
            UDim2.new(0, 8, 0, 29),
            UDim2.new(0, 52, 0, 15)
        )
        topStatusBtn.Visible = false

        nowPlayingLabel = Instance.new("TextLabel", topMusicCard)
        nowPlayingLabel.Size = UDim2.new(1, -96, 0, 14); nowPlayingLabel.Position = UDim2.new(0, 10, 0, 30)
        nowPlayingLabel.BackgroundTransparency = 1; nowPlayingLabel.RichText = true
        nowPlayingLabel.Text = "<font color='#9AA4B8'>🎵 Dán ID để tự phát • Bấm 🗑️ để xóa nhanh</font>"
        nowPlayingLabel.Font = Enum.Font.GothamSemibold; nowPlayingLabel.TextSize = 8.5
        nowPlayingLabel.TextXAlignment = Enum.TextXAlignment.Left
        nowPlayingLabel.TextTruncate = Enum.TextTruncate.AtEnd; nowPlayingLabel.ZIndex = 11

        musicTimeLabel = Instance.new("TextLabel", topMusicCard)
        musicTimeLabel.Size = UDim2.new(0, 78, 0, 14); musicTimeLabel.Position = UDim2.new(1, -88, 0, 30)
        musicTimeLabel.BackgroundTransparency = 1; musicTimeLabel.Text = "00:00 / 00:00"
        musicTimeLabel.TextColor3 = getSoftBrandColor(Theme.Brand)
        musicTimeLabel.Font = Enum.Font.GothamSemibold; musicTimeLabel.TextSize = 8.5
        musicTimeLabel.TextXAlignment = Enum.TextXAlignment.Right; musicTimeLabel.ZIndex = 11
        registerBrandUpdater(function(newBrand)
            if musicTimeLabel and musicTimeLabel.Parent then musicTimeLabel.TextColor3 = getSoftBrandColor(newBrand) end
        end)

        local seekContainer = Instance.new("Frame", topMusicCard)
        seekContainer.Size = UDim2.new(1, -20, 0, 11); seekContainer.Position = UDim2.new(0, 10, 0, 44)
        seekContainer.BackgroundTransparency = 1; seekContainer.ZIndex = 11

        local seekTrack = Instance.new("Frame", seekContainer)
        seekTrack.Size = UDim2.new(1, 0, 0, 4); seekTrack.Position = UDim2.new(0, 0, 0.5, -2)
        seekTrack.BackgroundColor3 = Color3.fromRGB(16, 22, 34); seekTrack.BorderSizePixel = 0; seekTrack.ZIndex = 11
        Instance.new("UICorner", seekTrack).CornerRadius = UDim.new(1, 0)

        seekFill = Instance.new("Frame", seekTrack)
        seekFill.Size = UDim2.new(0, 0, 1, 0); seekFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); seekFill.BorderSizePixel = 0; seekFill.ZIndex = 12
        Instance.new("UICorner", seekFill).CornerRadius = UDim.new(1, 0)
        applyNeonTriGrad(seekFill, 0)

        seekKnob = Instance.new("Frame", seekTrack)
        seekKnob.Size = UDim2.new(0, 9, 0, 9); seekKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        seekKnob.Position = UDim2.new(0, 0, 0.5, 0); seekKnob.BackgroundColor3 = GlossPalette.IconWhite; seekKnob.ZIndex = 13
        Instance.new("UICorner", seekKnob).CornerRadius = UDim.new(1, 0)
        local seekKnobStroke = Instance.new("UIStroke", seekKnob); seekKnobStroke.Color = Theme.Brand; seekKnobStroke.Thickness = 1.1

        registerBrandUpdater(function(newBrand)
            if seekKnobStroke and seekKnobStroke.Parent then seekKnobStroke.Color = newBrand end
        end)

        local function scrubMusicToInput(input)
            local pos = math.clamp((input.Position.X - seekTrack.AbsolutePosition.X) / math.max(1, seekTrack.AbsoluteSize.X), 0, 1)
            seekFill.Size = UDim2.new(pos, 0, 1, 0)
            seekKnob.Position = UDim2.new(pos, 0, 0.5, 0)
            if currentSound and currentSound.TimeLength > 0 then
                local targetSec = pos * currentSound.TimeLength
                pcall(function() currentSound.TimePosition = targetSec end)
                musicTimeLabel.Text = formatTime(targetSec) .. " / " .. formatTime(currentSound.TimeLength)
            end
        end

        seekContainer.InputBegan:Connect(function(input)
            if not seekDragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                seekDragInput = input; scrubMusicToInput(input)
            end
        end)
        trackConn(UIS.InputChanged:Connect(function(input)
            if isDragUpdateInput(input, seekDragInput) then scrubMusicToInput(input) end
        end))
        trackConn(UIS.InputEnded:Connect(function(input)
            if input == seekDragInput then seekDragInput = nil end
        end))
    end

    local function showTopStatusBadge(mode, textMsg)
        if not mode then
            topStatusBtn.Visible = false
            nowPlayingLabel.Position = UDim2.new(0, 10, 0, 30)
            nowPlayingLabel.Size = UDim2.new(1, -96, 0, 14)
        else
            setTopStatusMode(mode)
            topStatusBtn.Visible = true
            nowPlayingLabel.Position = UDim2.new(0, 64, 0, 30)
            nowPlayingLabel.Size = UDim2.new(1, -150, 0, 14)
        end
        if textMsg then
            nowPlayingLabel.Text = textMsg
        end
    end

    local function getCurrentSpeedPreset()
        return MusicSpeedPresets[State.MusicSpeedIdx] or MusicSpeedPresets[2]
    end

    local function getSongName(id)
        local numId = tonumber(id); if not numId then return "File MP3 / Custom" end
        local s, info = pcall(function() return MarketplaceService:GetProductInfo(numId) end)
        return (s and info and info.Name) or "Ẩn danh"
    end

    local syncPlayPauseBtnVisual
    local renderSavedMusic
    local saveMusicData

    local function markSongStatusById(soundId, newStatus)
        local changed = false
        for _, item in ipairs(savedMusicList) do
            if tostring(item.id) == tostring(soundId) and item.status ~= newStatus then
                item.status = newStatus
                changed = true
            end
        end
        if changed then
            if saveMusicData then saveMusicData() end
            if renderSavedMusic then renderSavedMusic() end
        end
    end

    local function probeSongStatus(songData)
        if not songData or not songData.id then return end
        songData.status = "checking"
        if renderSavedMusic then renderSavedMusic() end
        task.spawn(function()
            local probe = Instance.new("Sound")
            probe.Name = "MenuVipProbe_" .. tostring(songData.id)
            probe.SoundId = "rbxassetid://" .. tostring(songData.id)
            probe.Volume = 0
            probe.Parent = SoundService
            local elapsed = 0
            while ScriptActive and elapsed < 2.8 do
                if probe.IsLoaded and probe.TimeLength > 0 then
                    break
                end
                task.wait(0.2)
                elapsed = elapsed + 0.2
            end
            local isPublic = (probe.IsLoaded and probe.TimeLength > 0)
            pcall(function() probe:Destroy() end)
            songData.status = isPublic and "public" or "private"
            if saveMusicData then saveMusicData() end
            if renderSavedMusic then renderSavedMusic() end
        end)
    end

    -- Tính năng Kiểm tra ID trực tiếp (hiển thị Logo 3D LOADING -> PUBLIC / PRIVATE)
    local function checkInputIdStatus()
        local rawTxt = tostring(musicIdBox.Text or ""):gsub("^%s*(.-)%s*$", "%1")
        local soundId = rawTxt:match("%d+")
        if not soundId or soundId == "" then
            MakeToast("🔍 Kiểm Tra ID", "Hãy nhập hoặc dán ID Nhạc vào ô trước khi kiểm tra!", Theme.AccentOff)
            musicIdBox:CaptureFocus()
            return
        end
        showTopStatusBadge("loading", "<font color='#C2CCDC'>Đang kiểm tra ID: " .. soundId .. "...</font>")
        MakeToast("🔍 Đang Kiểm Tra ID", "Đang kiểm tra trạng thái Public / Private cho ID " .. soundId, Theme.Brand)

        task.spawn(function()
            local sName = getSongName(soundId)
            showTopStatusBadge("loading", "<font color='#C2CCDC'>Đang kiểm tra: </font><font color='#D8B868'>" .. sName .. "</font>")

            local probe = Instance.new("Sound")
            probe.Name = "MenuVipDirectCheck_" .. tostring(soundId)
            probe.SoundId = "rbxassetid://" .. tostring(soundId)
            probe.Volume = 0
            probe.Parent = SoundService

            local elapsed = 0
            while ScriptActive and elapsed < 2.8 do
                if probe.IsLoaded and probe.TimeLength > 0 then
                    break
                end
                task.wait(0.2)
                elapsed = elapsed + 0.2
            end
            local isPublic = (probe.IsLoaded and probe.TimeLength > 0)
            pcall(function() probe:Destroy() end)

            if isPublic then
                markSongStatusById(soundId, "public")
                showTopStatusBadge("public", "<font color='#58D5FF'>Hợp lệ: </font><font color='#D8B868'>" .. sName .. "</font>")
                MakeToast("✅ ID PUBLIC", "Bài '" .. sName .. "' phát được bình thường!", Theme.AccentOn)
            else
                markSongStatusById(soundId, "private")
                showTopStatusBadge("private", "<font color='#E05666'>Bị khóa: </font><font color='#D8B868'>" .. sName .. "</font>")
                MakeToast("⚠️ ID PRIVATE", "Bài '" .. sName .. "' bị khóa bản quyền ở game này!", Theme.AccentOff)
            end
        end)
    end

    local setMusicIdBoxProgrammatically
    clearIdBtn.MouseButton1Click:Connect(function()
        clickAnimate(clearIdBtn)
        if playTrashClearAnim then playTrashClearAnim() end
        local hadText = tostring(musicIdBox.Text or "") ~= ""
        if setMusicIdBoxProgrammatically then
            setMusicIdBoxProgrammatically("")
        else
            musicIdBox.Text = ""
        end
        if hadText then
            MakeToast("🗑️ Đã Xóa Nhanh ID", "Đã dọn sạch ô nhập ID nhạc!", Theme.AccentOn)
        else
            MakeToast("🗑️ Ô ID Đang Trống", "Sẵn sàng nhập hoặc dán ID nhạc mới!", Theme.Brand)
        end
        if musicIdBox:IsFocused() then
            pcall(function() musicIdBox:ReleaseFocus(false) end)
        end
    end)

    topStatusBtn.MouseButton1Click:Connect(function()
        clickAnimate(topStatusBtn)
        checkInputIdStatus()
    end)

    local MusicEqPresets = {
        {Name = "Mặc định", Low = 0, Mid = 0, High = 0, Reverb = false},
        {Name = "Tăng Bass", Low = 10, Mid = -1, High = 1, Reverb = false},
        {Name = "Trong trẻo", Low = -2, Mid = 6, High = 5, Reverb = false},
        {Name = "Vang nhẹ", Low = 3, Mid = 1, High = 2, Reverb = true}
    }
    if not MusicEqPresets[State.MusicEqIdx] then State.MusicEqIdx = 1 end

    local function applyMusicEQ(soundObj)
        if not soundObj or not soundObj.Parent then return end
        local preset = MusicEqPresets[State.MusicEqIdx] or MusicEqPresets[1]
        pcall(function()
            local eq = soundObj:FindFirstChild("MenuVipEQ")
            if not eq then
                eq = Instance.new("EqualizerSoundEffect")
                eq.Name = "MenuVipEQ"
                eq.Parent = soundObj
            end
            eq.LowGain = preset.Low
            eq.MidGain = preset.Mid
            eq.HighGain = preset.High
            eq.Enabled = (State.MusicEqIdx ~= 1)

            local rev = soundObj:FindFirstChild("MenuVipReverb")
            if preset.Reverb then
                if not rev then
                    rev = Instance.new("ReverbSoundEffect")
                    rev.Name = "MenuVipReverb"
                    rev.DecayTime = 1.8
                    rev.Density = 0.65
                    rev.Diffusion = 0.7
                    rev.DryLevel = 0
                    rev.WetLevel = -8
                    rev.Parent = soundObj
                end
                rev.Enabled = true
            elseif rev then
                rev.Enabled = false
            end
        end)
    end

    local syncPlayingRowHighlights
    local function stopMusic()
        if currentSound then
            currentSound:Stop(); currentSound:Destroy(); currentSound = nil
        end
        currentMusicId = ""; isMusicPaused = false
        showTopStatusBadge(nil, "<font color='#9AA4B8'>⏹ Đã dừng phát nhạc</font>")
        seekFill.Size = UDim2.new(0, 0, 1, 0)
        seekKnob.Position = UDim2.new(0, 0, 0.5, 0)
        musicTimeLabel.Text = "00:00 / 00:00"
        if syncPlayPauseBtnVisual then syncPlayPauseBtnVisual() end
        if syncPlayingRowHighlights then syncPlayingRowHighlights() end
    end

    local stepPlaylistTrack
    local function playMusic(rawInput)
        if currentSound then currentSound:Destroy(); currentSound = nil end
        local rawStr = tostring(rawInput or ""):gsub("^%s*(.-)%s*$", "%1")
        local isUrlMp3 = rawStr:lower():match("^https?://") ~= nil
        local soundId = isUrlMp3 and rawStr or rawStr:match("%d+")

        if not soundId or soundId == "" then
            MakeToast("Chưa có ID Nhạc", "Hãy nhập hoặc chọn 1 bài nhạc để phát!", Theme.AccentOff)
            if syncPlayPauseBtnVisual then syncPlayPauseBtnVisual() end
            return
        end

        currentMusicId = soundId; isMusicPaused = false
        showTopStatusBadge("loading", "<font color='#C2CCDC'>Đang kiểm tra & tải nhạc...</font>")
        local songTitle = isUrlMp3 and (rawStr:match("([^/]+%.mp3)") or "Nhạc MP3 Trực Tuyến") or "Ẩn danh"

        local resolvedAsset = "rbxassetid://" .. soundId
        if isUrlMp3 then
            local getAssetFn = getcustomasset or getsynasset
            if getAssetFn and writefile then
                local okDl, mp3Data = pcall(function() return game:HttpGet(rawStr) end)
                if okDl and mp3Data and #mp3Data > 64 then
                    local tempMp3 = "MenuVipProMax_TempTrack.mp3"
                    pcall(function() writefile(tempMp3, mp3Data) end)
                    local okAsset, customUri = pcall(function() return getAssetFn(tempMp3) end)
                    if okAsset and customUri then
                        resolvedAsset = customUri
                    end
                end
            end
        else
            task.spawn(function()
                songTitle = getSongName(soundId)
                if currentMusicId == soundId and currentSound then
                    if currentSound.IsLoaded and currentSound.TimeLength > 0 then
                        showTopStatusBadge("public", "<font color='#D8B868'>" .. songTitle .. "</font>")
                    else
                        showTopStatusBadge("loading", "<font color='#D8B868'>" .. songTitle .. "</font>")
                    end
                end
            end)
        end

        local soundObj = Instance.new("Sound")
        soundObj.Name = "MenuVipMusic"
        soundObj.SoundId = resolvedAsset
        soundObj.Volume = State.MusicVolume
        soundObj.PlaybackSpeed = getCurrentSpeedPreset().Speed
        soundObj.Looped = State.MusicLoop
        soundObj.Parent = SoundService
        applyMusicEQ(soundObj)
        currentSound = soundObj
        if syncPlayingRowHighlights then syncPlayingRowHighlights() end

        soundObj.Loaded:Connect(function()
            if currentSound == soundObj and currentMusicId == soundId then
                if soundObj.TimeLength > 0 then
                    showTopStatusBadge("public", "<font color='#D8B868'>" .. songTitle .. "</font>")
                    if not isUrlMp3 then markSongStatusById(soundId, "public") end
                end
            end
        end)

        soundObj.Ended:Connect(function()
            if not State.MusicLoop then
                if #savedMusicList > 0 then
                    stepPlaylistTrack(1)
                else
                    stopMusic()
                end
            end
        end)
        soundObj:Play()
        if syncPlayPauseBtnVisual then syncPlayPauseBtnVisual() end

        task.delay(3.5, function()
            if currentSound == soundObj and currentMusicId == soundId then
                if not soundObj.IsLoaded or soundObj.TimeLength <= 0 then
                    if currentSound then currentSound:Stop(); currentSound:Destroy(); currentSound = nil end
                    currentMusicId = ""; isMusicPaused = false
                    if syncPlayPauseBtnVisual then syncPlayPauseBtnVisual() end
                    if not isUrlMp3 then markSongStatusById(soundId, "private") end
                    showTopStatusBadge("private", "<font color='#E05666'>Bị khóa (" .. songTitle .. ")</font>")
                    MakeToast("⚠️ ID Private / Bị Khóa", "Bài '" .. songTitle .. "' là ID Private (chỉ dùng cho game gốc/Boombox)!", Theme.AccentOff)
                else
                    if not isUrlMp3 then markSongStatusById(soundId, "public") end
                    showTopStatusBadge("public", "<font color='#D8B868'>" .. songTitle .. "</font>")
                end
            end
        end)
    end

    stepPlaylistTrack = function(dir)
        if #savedMusicList == 0 then
            MakeToast("Kho nhạc trống", "Hãy lưu ít nhất 1 bài nhạc vào danh sách!", Theme.AccentOff)
            return
        end
        -- Ưu tiên chuyển trong các bài Public/chưa bị khóa (nếu có); nếu tất cả đều Private thì dùng toàn bộ
        local pool = {}
        for _, v in ipairs(savedMusicList) do
            if v.status ~= "private" then table.insert(pool, v) end
        end
        if #pool == 0 then pool = savedMusicList end

        local curIdx = 0
        for i, v in ipairs(pool) do
            if tostring(v.id) == tostring(currentMusicId) then curIdx = i; break end
        end
        local nextIdx
        if State.MusicShuffle and #pool > 1 then
            repeat
                nextIdx = math.random(1, #pool)
            until nextIdx ~= curIdx
        else
            if curIdx == 0 then
                nextIdx = (dir < 0) and #pool or 1
            else
                nextIdx = curIdx + dir
                if nextIdx > #pool then nextIdx = 1 end
                if nextIdx < 1 then nextIdx = #pool end
            end
        end
        local chosen = pool[nextIdx]
        if chosen then
            if setMusicIdBoxProgrammatically then
                setMusicIdBoxProgrammatically(chosen.id)
            else
                musicIdBox.Text = tostring(chosen.id or "")
            end
            playMusic(chosen.id)
            MakeToast(dir < 0 and "⏮ Lùi Bài" or "⏭ Qua Bài", tostring(chosen.name or chosen.id), Theme.Brand)
        end
    end

    local function skipCurrentTime(deltaSec)
        if not currentSound or not currentSound.Parent or currentSound.TimeLength <= 0 then
            MakeToast("Chưa có nhạc phát", "Hãy phát 1 bài nhạc trước khi tua nhanh/lùi!", Theme.AccentOff)
            return
        end
        local newPos = math.clamp(currentSound.TimePosition + deltaSec, 0, currentSound.TimeLength)
        pcall(function() currentSound.TimePosition = newPos end)
        local ratio = math.clamp(newPos / currentSound.TimeLength, 0, 1)
        seekFill.Size = UDim2.new(ratio, 0, 1, 0)
        seekKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
        musicTimeLabel.Text = formatTime(newPos) .. " / " .. formatTime(currentSound.TimeLength)
    end

    local suppressAutoPlayOnTextChange = false
    local lastObservedInputText = ""

    setMusicIdBoxProgrammatically = function(txt)
        suppressAutoPlayOnTextChange = true
        lastObservedInputText = tostring(txt or "")
        musicIdBox.Text = lastObservedInputText
        suppressAutoPlayOnTextChange = false
    end

    -- Khi người dùng dán (Paste) ID hoặc link .mp3 vào ô nhập -> Tự động phát nhạc ngay lập tức!
    musicIdBox:GetPropertyChangedSignal("Text"):Connect(function()
        if suppressAutoPlayOnTextChange then return end
        local nowTxt = tostring(musicIdBox.Text or "")
        local diffLen = math.abs(#nowTxt - #lastObservedInputText)
        lastObservedInputText = nowTxt

        local trimmed = nowTxt:gsub("^%s*(.-)%s*$", "%1")
        local isUrl = trimmed:lower():match("^https?://") ~= nil
        local digits = trimmed:match("^%d+$")
        -- Phát hiện thao tác Dán (Paste): văn bản thay đổi từ 5 ký tự trở lên trong 1 bước và là ID hợp lệ (>= 5 chữ số) hoặc link http
        if diffLen >= 5 and ((digits and #digits >= 5) or (isUrl and #trimmed >= 12)) then
            task.defer(function()
                if musicIdBox:IsFocused() then
                    pcall(function() musicIdBox:ReleaseFocus(false) end)
                end
                if tostring(currentMusicId) ~= tostring(digits or trimmed) then
                    MakeToast("🎶 Tự Động Phát", "Đã nhận ID dán vào và tự động phát ngay!", Theme.AccentOn)
                    playMusic(trimmed)
                end
            end)
        end
    end)

    -- Khi người dùng nhập xong ID và đóng bàn phím / nhấn Enter -> Tự động phát luôn
    musicIdBox.FocusLost:Connect(function(enterPressed)
        local trimmed = tostring(musicIdBox.Text or ""):gsub("^%s*(.-)%s*$", "%1")
        local isUrl = trimmed:lower():match("^https?://") ~= nil
        local soundId = isUrl and trimmed or trimmed:match("%d+")
        if soundId and soundId ~= "" then
            if enterPressed or tostring(soundId) ~= tostring(currentMusicId) then
                playMusic(trimmed)
            end
        end
    end)

    noteBadge.MouseButton1Click:Connect(function()
        clickAnimate(noteBadge)
        local pasted = nil
        pcall(function() if getclipboard then pasted = getclipboard() end end)
        if pasted and (tostring(pasted):match("%d+") or tostring(pasted):lower():match("^https?://")) then
            local clean = tostring(pasted):lower():match("^https?://") and tostring(pasted) or tostring(pasted):match("%d+")
            setMusicIdBoxProgrammatically(clean)
            MakeToast("🎶 Đã Dán & Phát Ngay", "Đang phát ID: " .. clean, Theme.AccentOn)
            playMusic(clean)
        else
            musicIdBox:CaptureFocus()
        end
    end)

    -- 2. HÀNG 8 NÚT TRÒN 3D ĐIỀU KHIỂN ĐA PHƯƠNG TIỆN (LayoutOrder = 2)
    do
        local dockRow = Instance.new("Frame", page5)
        dockRow.Size = UDim2.new(0.94, 0, 0, 38)
        dockRow.BackgroundTransparency = 1
        dockRow.LayoutOrder = 2

        local totalDockBtns = 8
        local function makeDockItem(idx, iconName, labelTxt)
            local slot = Instance.new("Frame", dockRow)
            slot.Size = UDim2.new(1 / totalDockBtns, 0, 1, 0)
            slot.Position = UDim2.new((idx - 1) / totalDockBtns, 0, 0, 0)
            slot.BackgroundTransparency = 1

            local circleBtn, holder, rimSt, inGrad = createGlossyCircleBtn(slot, 27, UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0))
            if iconName then
                drawGlossyIcon(holder, iconName, 0.80)
            end

            local subLbl = Instance.new("TextLabel", slot)
            subLbl.Size = UDim2.new(1, 6, 0, 10)
            subLbl.Position = UDim2.new(0.5, 0, 0, 28)
            subLbl.AnchorPoint = Vector2.new(0.5, 0)
            subLbl.BackgroundTransparency = 1
            subLbl.Text = labelTxt
            subLbl.TextColor3 = Color3.fromRGB(168, 180, 204)
            subLbl.Font = Enum.Font.GothamSemibold
            subLbl.TextSize = 7.4
            subLbl.ZIndex = 12

            return circleBtn, holder, subLbl, rimSt, inGrad
        end

        local btnPrev = makeDockItem(1, "PrevTrack", "Lùi bài")
        btnPrev.MouseButton1Click:Connect(function()
            clickAnimate(btnPrev)
            stepPlaylistTrack(-1)
        end)

        local btnRewind = makeDockItem(2, "Rewind", "-10s")
        btnRewind.MouseButton1Click:Connect(function()
            clickAnimate(btnRewind)
            skipCurrentTime(-10)
        end)

        local btnPlayPause, playPauseHolder, lblPlayPause, rimPlayPause, gradPlayPause = makeDockItem(3, nil, "Phát")
        local playIconContainer = Instance.new("Frame", playPauseHolder)
        playIconContainer.Size = UDim2.new(1, 0, 1, 0); playIconContainer.BackgroundTransparency = 1; playIconContainer.ZIndex = 15
        drawGlossyIcon(playIconContainer, "Play", 0.82)

        local pauseIconContainer = Instance.new("Frame", playPauseHolder)
        pauseIconContainer.Size = UDim2.new(1, 0, 1, 0); pauseIconContainer.BackgroundTransparency = 1; pauseIconContainer.Visible = false; pauseIconContainer.ZIndex = 15
        drawGlossyIcon(pauseIconContainer, "Pause", 0.82)

        syncPlayPauseBtnVisual = function()
            local hasSound = (currentSound ~= nil and currentSound.Parent ~= nil)
            local isActivelyPlaying = (hasSound and not isMusicPaused)
            playIconContainer.Visible = not isActivelyPlaying
            pauseIconContainer.Visible = isActivelyPlaying
            lblPlayPause.Text = isActivelyPlaying and "Dừng" or "Phát"
            lblPlayPause.TextColor3 = isActivelyPlaying and GlossPalette.RimActive or Color3.fromRGB(168, 180, 204)
            applyRimNeonGrad(rimPlayPause, isActivelyPlaying)
            gradPlayPause.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, isActivelyPlaying and GlossPalette.InnerActiveTop or GlossPalette.InnerTop),
                ColorSequenceKeypoint.new(1, isActivelyPlaying and GlossPalette.InnerActiveBottom or GlossPalette.InnerBottom)
            })
        end
        syncPlayPauseBtnVisual()

        btnPlayPause.MouseButton1Click:Connect(function()
            clickAnimate(btnPlayPause)
            local rawTxt = tostring(musicIdBox.Text):gsub("^%s*(.-)%s*$", "%1")
            local typedId = rawTxt:lower():match("^https?://") and rawTxt or rawTxt:match("%d+")
            if currentSound and currentSound.Parent then
                if typedId and typedId ~= "" and typedId ~= currentMusicId then
                    playMusic(typedId)
                elseif isMusicPaused then
                    currentSound:Resume(); isMusicPaused = false
                    syncPlayPauseBtnVisual()
                    MakeToast("Tiếp tục phát", "Đã tiếp tục bài nhạc", Theme.AccentOn)
                else
                    currentSound:Pause(); isMusicPaused = true
                    syncPlayPauseBtnVisual()
                    MakeToast("Tạm dừng", "Đã tạm dừng bài nhạc", Theme.Brand)
                end
            else
                playMusic(musicIdBox.Text)
            end
        end)

        local btnFastFwd = makeDockItem(4, "FastForward", "+10s")
        btnFastFwd.MouseButton1Click:Connect(function()
            clickAnimate(btnFastFwd)
            skipCurrentTime(10)
        end)

        local btnNext = makeDockItem(5, "NextTrack", "Qua bài")
        btnNext.MouseButton1Click:Connect(function()
            clickAnimate(btnNext)
            stepPlaylistTrack(1)
        end)

        local btnShuffle, _, lblShuffle, rimShuffle, gradShuffle = makeDockItem(6, "Shuffle", "Trộn bài")
        local function syncShuffleVisual()
            local on = State.MusicShuffle
            lblShuffle.TextColor3 = on and GlossPalette.RimActive or Color3.fromRGB(168, 180, 204)
            applyRimNeonGrad(rimShuffle, on)
            gradShuffle.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, on and GlossPalette.InnerActiveTop or GlossPalette.InnerTop),
                ColorSequenceKeypoint.new(1, on and GlossPalette.InnerActiveBottom or GlossPalette.InnerBottom)
            })
        end
        syncShuffleVisual()

        btnShuffle.MouseButton1Click:Connect(function()
            clickAnimate(btnShuffle)
            State.MusicShuffle = not State.MusicShuffle
            syncShuffleVisual()
            MakeToast(
                "🔀 Trộn Bài Ngẫu Nhiên",
                State.MusicShuffle and "Đã BẬT phát ngẫu nhiên trong Kho Nhạc!" or "Đã TẮT phát ngẫu nhiên",
                State.MusicShuffle and Theme.AccentOn or Theme.AccentOff
            )
            if State.AutoSave then saveConfig() end
        end)

        local btnLoop, _, lblLoop, rimLoop, gradLoop = makeDockItem(7, "DoubleLoop", "Lặp lại")
        local function syncLoopVisual()
            local on = State.MusicLoop
            lblLoop.TextColor3 = on and GlossPalette.RimActive or Color3.fromRGB(168, 180, 204)
            applyRimNeonGrad(rimLoop, on)
            gradLoop.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, on and GlossPalette.InnerActiveTop or GlossPalette.InnerTop),
                ColorSequenceKeypoint.new(1, on and GlossPalette.InnerActiveBottom or GlossPalette.InnerBottom)
            })
        end
        syncLoopVisual()

        btnLoop.MouseButton1Click:Connect(function()
            clickAnimate(btnLoop)
            State.MusicLoop = not State.MusicLoop
            if currentSound then currentSound.Looped = State.MusicLoop end
            syncLoopVisual()
            MakeToast(
                "🔁 Lặp Lại Nhạc",
                State.MusicLoop and "Đã BẬT lặp lại bài nhạc hiện tại!" or "Đã TẮT lặp lại nhạc",
                State.MusicLoop and Theme.AccentOn or Theme.AccentOff
            )
            if State.AutoSave then saveConfig() end
        end)

        local btnSpeed, speedHolder, lblSpeed = makeDockItem(8, nil, "Tốc độ")
        local speedBadgeLbl = Instance.new("TextLabel", speedHolder)
        speedBadgeLbl.Size = UDim2.new(1, 2, 1, 0)
        speedBadgeLbl.Position = UDim2.new(0.5, 0, 0.5, 0)
        speedBadgeLbl.AnchorPoint = Vector2.new(0.5, 0.5)
        speedBadgeLbl.BackgroundTransparency = 1
        speedBadgeLbl.Font = Enum.Font.GothamBlack
        speedBadgeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        speedBadgeLbl.ZIndex = 16
        applyNeonTriGrad(speedBadgeLbl, 90)
        local speedTxtStroke = Instance.new("UIStroke", speedBadgeLbl)
        speedTxtStroke.Color = NeonIconColors.DarkOutline
        speedTxtStroke.Thickness = 1.15
        speedTxtStroke.Transparency = 0.12

        local function syncSpeedBadgeVisual()
            local preset = getCurrentSpeedPreset()
            local badgeTxt = preset.Badge or "1x"
            speedBadgeLbl.Text = badgeTxt
            local len = #badgeTxt
            if len <= 2 then
                speedBadgeLbl.TextSize = 9.8
            elseif len <= 4 then
                speedBadgeLbl.TextSize = 8.2
            else
                speedBadgeLbl.TextSize = 7.0
            end
        end
        syncSpeedBadgeVisual()

        btnSpeed.MouseButton1Click:Connect(function()
            clickAnimate(btnSpeed)
            State.MusicSpeedIdx = (State.MusicSpeedIdx % #MusicSpeedPresets) + 1
            local preset = getCurrentSpeedPreset()
            syncSpeedBadgeVisual()
            if currentSound then currentSound.PlaybackSpeed = preset.Speed end
            MakeToast("Tốc Độ Nhạc", "Chế độ: " .. preset.Name, Theme.Brand)
            if State.AutoSave then saveConfig() end
        end)
    end

    -- 3. HÀNG DƯỚI (LayoutOrder = 3): HẸN GIỜ (TRÁI) & ÂM THANH: 1 (PHẢI) - ĐÃ XOÁ CHỮ TRONG DẤU ()
    local subControlRow = Instance.new("Frame", page5)
    subControlRow.Size = UDim2.new(0.94, 0, 0, 35)
    subControlRow.BackgroundTransparency = 1
    subControlRow.LayoutOrder = 3

    -- 3A. Cụm Trái: Hẹn giờ không giới hạn (Chữ dưới gọn gàng: "Hẹn giờ")
    do
        local timerGroup = Instance.new("Frame", subControlRow)
        timerGroup.Size = UDim2.new(0.485, 0, 1, 0)
        timerGroup.Position = UDim2.new(0, 0, 0, 0)
        timerGroup.BackgroundTransparency = 1

        local timerPillOuter, timerPillInner, timerPillRim = createGlossyPillFrame(
            timerGroup, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 0, 0)
        )

        local timerBtn, timerIconHolder, rimTimer, gradTimer = createGlossyCircleBtn(
            timerGroup, 24, UDim2.new(0, 0, 0, 0)
        )
        timerBtn.ZIndex = 14
        drawGlossyIcon(timerIconHolder, "Stopwatch", 0.74)

        local timerInputBox = Instance.new("TextBox", timerPillInner)
        timerInputBox.Size = UDim2.new(1, -28, 1, 0)
        timerInputBox.Position = UDim2.new(0, 25, 0, 0)
        timerInputBox.BackgroundTransparency = 1
        timerInputBox.PlaceholderText = "Nhập phút hẹn giờ..."
        timerInputBox.PlaceholderColor3 = Color3.fromRGB(162, 178, 202)
        timerInputBox.Text = ""
        timerInputBox.TextColor3 = GlossPalette.IconWhite
        timerInputBox.Font = Enum.Font.GothamBold
        timerInputBox.TextSize = 8.4
        timerInputBox.TextXAlignment = Enum.TextXAlignment.Center
        timerInputBox.ClearTextOnFocus = false
        timerInputBox.ZIndex = 13

        local lblTimer = Instance.new("TextLabel", timerGroup)
        lblTimer.Size = UDim2.new(1, 0, 0, 10)
        lblTimer.Position = UDim2.new(0.5, 0, 0, 25)
        lblTimer.AnchorPoint = Vector2.new(0.5, 0)
        lblTimer.BackgroundTransparency = 1
        lblTimer.Text = "Hẹn giờ"
        lblTimer.TextColor3 = Color3.fromRGB(168, 180, 204)
        lblTimer.Font = Enum.Font.GothamSemibold
        lblTimer.TextSize = 7.6
        lblTimer.ZIndex = 12

        local function syncTimerVisual()
            local active = (timerActive and timerEndTime > tick())
            applyRimNeonGrad(rimTimer, active)
            applyRimNeonGrad(timerPillRim, active)
            gradTimer.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, active and GlossPalette.InnerActiveTop or GlossPalette.InnerTop),
                ColorSequenceKeypoint.new(1, active and GlossPalette.InnerActiveBottom or GlossPalette.InnerBottom)
            })
            if not active then
                lblTimer.Text = "Hẹn giờ"
                lblTimer.TextColor3 = Color3.fromRGB(168, 180, 204)
            else
                lblTimer.TextColor3 = GlossPalette.RimActive
            end
        end
        syncTimerVisual()

        local function startOrUpdateTimerFromInput(rawText)
            local num = tonumber(tostring(rawText):match("%d+%.?%d*"))
            if not num or num <= 0 then
                timerActive = false
                timerEndTime = 0
                timerInputBox.Text = ""
                syncTimerVisual()
                MakeToast("⏰ Hẹn Giờ Tắt Nhạc", "Đã tắt hẹn giờ nhạc", Theme.AccentOff)
                return
            end
            num = math.floor(num)
            if num < 1 then num = 1 end
            timerInputBox.Text = tostring(num) .. " phút"
            timerActive = true
            timerEndTime = tick() + (num * 60)
            lblTimer.Text = "Hẹn giờ: " .. formatTime(num * 60)
            syncTimerVisual()
            MakeToast("⏰ Đã Bật Hẹn Giờ", "Sẽ tự động tắt nhạc sau " .. tostring(num) .. " phút!", Theme.AccentOn)
        end

        timerInputBox.FocusLost:Connect(function()
            if timerInputBox.Text ~= "" then
                startOrUpdateTimerFromInput(timerInputBox.Text)
            elseif timerActive then
                timerActive = false
                timerEndTime = 0
                syncTimerVisual()
                MakeToast("⏰ Hẹn Giờ Tắt Nhạc", "Đã hủy hẹn giờ nhạc", Theme.AccentOff)
            end
        end)

        timerBtn.MouseButton1Click:Connect(function()
            clickAnimate(timerBtn)
            if timerActive then
                timerActive = false
                timerEndTime = 0
                timerInputBox.Text = ""
                syncTimerVisual()
                MakeToast("⏰ Hẹn Giờ Tắt Nhạc", "Đã tắt hẹn giờ nhạc", Theme.AccentOff)
            else
                local typed = tostring(timerInputBox.Text):match("%d+")
                if typed and tonumber(typed) and tonumber(typed) > 0 then
                    startOrUpdateTimerFromInput(typed)
                else
                    timerInputBox:CaptureFocus()
                    MakeToast("⏰ Nhập Số Phút", "Hãy nhập số phút bất kỳ vào ô hẹn giờ!", Theme.Brand)
                end
            end
        end)

        task.spawn(function()
            while ScriptActive and task.wait(0.25) do
                if timerActive and timerEndTime > 0 then
                    local remain = timerEndTime - tick()
                    if remain <= 0 then
                        timerActive = false
                        timerEndTime = 0
                        timerInputBox.Text = ""
                        stopMusic()
                        syncTimerVisual()
                        MakeToast("⏰ Hết Giờ Hẹn", "Đã tự động tắt nhạc theo thời gian hẹn!", Theme.Brand)
                    else
                        lblTimer.Text = "Hẹn giờ: " .. formatTime(remain)
                    end
                end

                if page5.Visible and not seekDragInput then
                    if currentSound and currentSound.Parent and currentSound.TimeLength > 0 then
                        local cur = currentSound.TimePosition
                        local len = currentSound.TimeLength
                        local ratio = math.clamp(cur / len, 0, 1)
                        seekFill.Size = UDim2.new(ratio, 0, 1, 0)
                        seekKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
                        musicTimeLabel.Text = formatTime(cur) .. " / " .. formatTime(len)
                    else
                        seekFill.Size = UDim2.new(0, 0, 1, 0)
                        seekKnob.Position = UDim2.new(0, 0, 0.5, 0)
                        musicTimeLabel.Text = "00:00 / 00:00"
                    end
                end
            end
        end)
    end

    -- 3B. Cụm Phải: Nút Âm thanh 3D Loa Phễu Hình Thang + Sóng Âm Cong (theo đúng mẫu 1000085258.jpg & 1000085259.jpg)
    do
        local volGroup = Instance.new("Frame", subControlRow)
        volGroup.Size = UDim2.new(0.485, 0, 1, 0)
        volGroup.Position = UDim2.new(0.515, 0, 0, 0)
        volGroup.BackgroundTransparency = 1

        local volPillOuter, volPillInner, volPillRim = createGlossyPillFrame(
            volGroup, UDim2.new(1, 0, 0, 24), UDim2.new(0, 0, 0, 0)
        )

        local speakerBtn, spkHolder, rimSpeaker = createGlossyCircleBtn(
            volGroup, 24, UDim2.new(0, 0, 0, 0)
        )
        speakerBtn.ZIndex = 14

        local function makeSpkPart(parent, w, h, xOff, yOff, rot, radScale, zIdx)
            local p = Instance.new("Frame", parent)
            p.Size = UDim2.new(0, w, 0, h)
            p.AnchorPoint = Vector2.new(0.5, 0.5)
            p.Position = UDim2.new(0.5, xOff, 0.5, yOff)
            if rot and rot ~= 0 then p.Rotation = rot end
            p.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            p.BorderSizePixel = 0
            p.ZIndex = zIdx or 15
            Instance.new("UICorner", p).CornerRadius = UDim.new(radScale or 0.45, 0)
            applyNeonTriGrad(p, 90)
            return p
        end

        -- 1. Hộp đuôi loa bên trái (có khe tách rõ nét với phễu loa như ảnh 1000085258.jpg & 1000085259.jpg)
        makeSpkPart(spkHolder, 2.6, 4.8, -5.2, 0, 0, 0.35, 15)

        -- 2. Phễu loa hình thang loe dần từ trái sang phải (4 lát bậc thang liền khối tạo cạnh chéo sắc nét)
        makeSpkPart(spkHolder, 1.5, 5.4, -2.6, 0, 0, 0.4, 15)
        makeSpkPart(spkHolder, 1.5, 7.2, -1.7, 0, 0, 0.4, 15)
        makeSpkPart(spkHolder, 1.5, 9.0, -0.8, 0, 0, 0.4, 15)
        makeSpkPart(spkHolder, 1.7, 10.8, 0.2, 0, 0, 0.45, 15)

        -- 3. Vòng cung sóng âm 1 (Sóng nhỏ bên trong - ghép 3 đoạn cong vòng cung)
        local wave1Container = Instance.new("Frame", spkHolder)
        wave1Container.Size = UDim2.new(1, 0, 1, 0)
        wave1Container.BackgroundTransparency = 1
        wave1Container.ZIndex = 15
        makeSpkPart(wave1Container, 1.6, 2.5, 2.6, -1.8, -32, 1, 15)
        makeSpkPart(wave1Container, 1.6, 2.8, 3.2, 0.0, 0, 1, 15)
        makeSpkPart(wave1Container, 1.6, 2.5, 2.6, 1.8, 32, 1, 15)

        -- 4. Vòng cung sóng âm 2 (Sóng lớn bên ngoài - ghép 5 đoạn cong vòng cung)
        local wave2Container = Instance.new("Frame", spkHolder)
        wave2Container.Size = UDim2.new(1, 0, 1, 0)
        wave2Container.BackgroundTransparency = 1
        wave2Container.ZIndex = 15
        makeSpkPart(wave2Container, 1.6, 2.5, 4.3, -3.5, -40, 1, 15)
        makeSpkPart(wave2Container, 1.6, 2.6, 5.2, -1.8, -20, 1, 15)
        makeSpkPart(wave2Container, 1.6, 2.8, 5.5, 0.0, 0, 1, 15)
        makeSpkPart(wave2Container, 1.6, 2.6, 5.2, 1.8, 20, 1, 15)
        makeSpkPart(wave2Container, 1.6, 2.5, 4.3, 3.5, 40, 1, 15)

        -- 5. Dấu X tắt tiếng (Mute - theo đúng mẫu 1000085259.jpg)
        local muteContainer = Instance.new("Frame", spkHolder)
        muteContainer.Size = UDim2.new(1, 0, 1, 0)
        muteContainer.BackgroundTransparency = 1
        muteContainer.Visible = false
        muteContainer.ZIndex = 16
        makeSpkPart(muteContainer, 6.2, 1.9, 4.0, 0, 45, 1, 16)
        makeSpkPart(muteContainer, 6.2, 1.9, 4.0, 0, -45, 1, 16)

        local function syncSpeakerIcon(val)
            if val <= 0 then
                wave1Container.Visible = false
                wave2Container.Visible = false
                muteContainer.Visible = true
            elseif val <= 4 then
                wave1Container.Visible = true
                wave2Container.Visible = false
                muteContainer.Visible = false
            else
                wave1Container.Visible = true
                wave2Container.Visible = true
                muteContainer.Visible = false
            end
        end

        local volTitle = Instance.new("TextLabel", volGroup)
        volTitle.Size = UDim2.new(1, 0, 0, 10)
        volTitle.Position = UDim2.new(0.5, 0, 0, 25)
        volTitle.AnchorPoint = Vector2.new(0.5, 0)
        volTitle.BackgroundTransparency = 1
        volTitle.Text = "Âm thanh: " .. tostring(State.MusicVolume)
        volTitle.TextColor3 = Color3.fromRGB(168, 180, 204)
        volTitle.Font = Enum.Font.GothamSemibold
        volTitle.TextSize = 7.6
        volTitle.TextXAlignment = Enum.TextXAlignment.Center
        volTitle.ZIndex = 12

        local volTrack = Instance.new("Frame", volPillInner)
        volTrack.Size = UDim2.new(1, -34, 0, 4.5)
        volTrack.Position = UDim2.new(0, 26, 0.5, -2.25)
        volTrack.BackgroundColor3 = Color3.fromRGB(14, 18, 32)
        volTrack.BorderSizePixel = 0
        volTrack.ZIndex = 13
        Instance.new("UICorner", volTrack).CornerRadius = UDim.new(1, 0)

        local function getVolFillRatio(val)
            local v = tonumber(val) or 0
            if v <= 0 then return 0 end
            return math.clamp(v / 10, 0, 1)
        end

        local initVolPos = getVolFillRatio(State.MusicVolume)
        local volFill = Instance.new("Frame", volTrack)
        volFill.Size = UDim2.new(initVolPos, 0, 1, 0)
        volFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        volFill.BorderSizePixel = 0
        volFill.ZIndex = 14
        Instance.new("UICorner", volFill).CornerRadius = UDim.new(1, 0)
        applyNeonTriGrad(volFill, 0)

        local volKnob = Instance.new("Frame", volTrack)
        volKnob.Size = UDim2.new(0, 9, 0, 9)
        volKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        volKnob.Position = UDim2.new(initVolPos, 0, 0.5, 0)
        volKnob.BackgroundColor3 = GlossPalette.IconWhite
        volKnob.ZIndex = 15
        Instance.new("UICorner", volKnob).CornerRadius = UDim.new(1, 0)

        syncSpeakerIcon(State.MusicVolume)

        local savedUnmuteVol = (State.MusicVolume >= 1 and State.MusicVolume <= 10) and State.MusicVolume or 1
        local function applyVolValue(value)
            if value >= 1 then savedUnmuteVol = value end
            local pos = getVolFillRatio(value)
            volTitle.Text = "Âm thanh: " .. tostring(value)
            syncSpeakerIcon(value)
            TweenService:Create(volFill, TweenInfo.new(0.08), {Size = UDim2.new(pos, 0, 1, 0)}):Play()
            TweenService:Create(volKnob, TweenInfo.new(0.08), {Position = UDim2.new(pos, 0, 0.5, 0)}):Play()
            State.MusicVolume = value
            if currentSound then currentSound.Volume = value end
            if State.AutoSave then saveConfig() end
        end

        speakerBtn.MouseButton1Click:Connect(function()
            clickAnimate(speakerBtn)
            if State.MusicVolume > 0 then
                applyVolValue(0)
            else
                applyVolValue(savedUnmuteVol)
            end
        end)

        local volDragInput = nil
        local function updateVolSlider(input)
            local pos = math.clamp((input.Position.X - volTrack.AbsolutePosition.X) / math.max(1, volTrack.AbsoluteSize.X), 0, 1)
            local value = math.clamp(math.floor(pos * 10 + 0.5), 0, 10)
            applyVolValue(value)
        end
        volPillOuter.InputBegan:Connect(function(input)
            if not volDragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                if input.Position.X >= volTrack.AbsolutePosition.X - 6 then
                    volDragInput = input; updateVolSlider(input)
                end
            end
        end)
        trackConn(UIS.InputChanged:Connect(function(input)
            if isDragUpdateInput(input, volDragInput) then updateVolSlider(input) end
        end))
        trackConn(UIS.InputEnded:Connect(function(input)
            if input == volDragInput then volDragInput = nil end
        end))
    end

    -- 4. KHUNG DANH SÁCH NHẠC ĐÃ LƯU (LayoutOrder = 4, LOGO 3D LOADING / PUBLIC / PRIVATE)
    do
        local currentMusicFilter = "all"

        local musicListCard = Instance.new("Frame", page5)
        musicListCard.Size = UDim2.new(0.94, 0, 1, -150)
        musicListCard.BackgroundColor3 = Color3.fromRGB(20, 22, 31)
        musicListCard.LayoutOrder = 4
        musicListCard.ZIndex = 10
        Instance.new("UICorner", musicListCard).CornerRadius = UDim.new(0, 8)
        local mlStroke = Instance.new("UIStroke", musicListCard); mlStroke.Color = Theme.Stroke; mlStroke.Thickness = 1; table.insert(RGBElements, {Type = "Info", Stroke = mlStroke})

        local playlistIconBox = Instance.new("TextButton", musicListCard)
        playlistIconBox.Size = UDim2.new(0, 17, 0, 17); playlistIconBox.Position = UDim2.new(0, 8, 0, 4)
        playlistIconBox.BackgroundTransparency = 1; playlistIconBox.Text = ""; playlistIconBox.AutoButtonColor = false; playlistIconBox.ZIndex = 12
        drawGlossyIcon(playlistIconBox, "PlaylistNote", 0.88)

        local mlHeader = Instance.new("TextButton", musicListCard)
        mlHeader.Size = UDim2.new(0.35, 0, 0, 19); mlHeader.Position = UDim2.new(0, 29, 0, 3); mlHeader.BackgroundTransparency = 1
        mlHeader.Text = "KHO NHẠC (0)"; mlHeader.TextColor3 = Color3.fromRGB(178, 190, 210); mlHeader.Font = Enum.Font.GothamSemibold; mlHeader.TextSize = 8.4
        mlHeader.TextXAlignment = Enum.TextXAlignment.Left; mlHeader.TextTruncate = Enum.TextTruncate.AtEnd; mlHeader.AutoButtonColor = false; mlHeader.ZIndex = 11

        -- Bấm vào tiêu đề KHO NHẠC để kiểm tra lại toàn bộ ID với hiệu ứng LOADING 3D
        local function recheckAllSavedIds()
            if #savedMusicList == 0 then
                MakeToast("Kho nhạc trống", "Chưa có bài nhạc nào để kiểm tra ID!", Theme.AccentOff)
                return
            end
            MakeToast("🔍 Đang Kiểm Tra Kho Nhạc", "Đang chạy LOADING kiểm tra lại toàn bộ ID...", Theme.Brand)
            task.spawn(function()
                for _, item in ipairs(savedMusicList) do
                    item.status = "checking"
                end
                if renderSavedMusic then renderSavedMusic() end
                for _, item in ipairs(savedMusicList) do
                    probeSongStatus(item)
                    task.wait(0.35)
                end
            end)
        end
        playlistIconBox.MouseButton1Click:Connect(function() clickAnimate(playlistIconBox); recheckAllSavedIds() end)
        mlHeader.MouseButton1Click:Connect(function() clickAnimate(mlHeader); recheckAllSavedIds() end)

        local filterBar = Instance.new("Frame", musicListCard)
        filterBar.Size = UDim2.new(0, 184, 0, 18); filterBar.Position = UDim2.new(1, -188, 0, 4)
        filterBar.BackgroundTransparency = 1; filterBar.ZIndex = 11

        local function makeMusicFilterBtn(xPos, width, txt)
            local b = Instance.new("TextButton", filterBar)
            b.Size = UDim2.new(0, width, 1, 0); b.Position = UDim2.new(0, xPos, 0, 0)
            b.BackgroundColor3 = Color3.fromRGB(14, 16, 23); b.Text = txt
            b.TextColor3 = Color3.fromRGB(132, 142, 162); b.Font = Enum.Font.GothamMedium; b.TextSize = 7.8
            b.TextStrokeColor3 = Color3.fromRGB(8, 10, 16); b.TextStrokeTransparency = 0.45
            b.AutoButtonColor = false; b.ZIndex = 12
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            local st = Instance.new("UIStroke", b); st.Color = Color3.fromRGB(42, 48, 66); st.Thickness = 0.8; st.Transparency = 0.45
            return b, st
        end

        local fBtnAll, fStAll = makeMusicFilterBtn(0, 56, "Tất cả")
        local fBtnPub, fStPub = makeMusicFilterBtn(60, 60, "Public")
        local fBtnPriv, fStPriv = makeMusicFilterBtn(124, 60, "Private")

        local function syncMusicFilterTabs()
            local pubCount, privCount = 0, 0
            for _, item in ipairs(savedMusicList) do
                if item.status == "public" then pubCount = pubCount + 1
                elseif item.status == "private" then privCount = privCount + 1 end
            end
            fBtnAll.Text = "Tất cả (" .. #savedMusicList .. ")"
            fBtnPub.Text = "Public (" .. pubCount .. ")"
            fBtnPriv.Text = "Private (" .. privCount .. ")"

            local tabs = {
                {
                    btn = fBtnAll, st = fStAll, key = "all",
                    col = Color3.fromRGB(198, 208, 224),
                    bg = Color3.fromRGB(22, 26, 38),
                    border = Color3.fromRGB(88, 102, 132)
                },
                {
                    btn = fBtnPub, st = fStPub, key = "public",
                    col = Color3.fromRGB(125, 198, 240),
                    bg = Color3.fromRGB(16, 28, 44),
                    border = Color3.fromRGB(58, 138, 195)
                },
                {
                    btn = fBtnPriv, st = fStPriv, key = "private",
                    col = Color3.fromRGB(228, 178, 95),
                    bg = Color3.fromRGB(34, 22, 18),
                    border = Color3.fromRGB(175, 105, 42)
                }
            }
            for _, t in ipairs(tabs) do
                local isSel = (currentMusicFilter == t.key)
                t.btn.BackgroundColor3 = isSel and t.bg or Color3.fromRGB(14, 16, 23)
                t.btn.TextColor3 = isSel and t.col or Color3.fromRGB(124, 134, 154)
                t.st.Color = isSel and t.border or Color3.fromRGB(40, 46, 62)
                t.st.Transparency = isSel and 0.25 or 0.55
            end
        end

        -- Hàng công cụ nhanh: Ô tìm kiếm Kho Nhạc 3D Cyber-Neon + Nút EQ / Bass Boost
        local musicSearchQuery = ""
        local musicToolRow = Instance.new("Frame", musicListCard)
        musicToolRow.Size = UDim2.new(1, -12, 0, 22); musicToolRow.Position = UDim2.new(0, 6, 0, 24)
        musicToolRow.BackgroundTransparency = 1; musicToolRow.ZIndex = 12

        local mSearchOuter, mSearchInner = createGlossyPillFrame(musicToolRow, UDim2.new(1, -100, 1, 0), UDim2.new(0, 0, 0, 0))
        local mSearchBox = Instance.new("TextBox", mSearchInner)
        mSearchBox.Size = UDim2.new(1, -26, 1, 0); mSearchBox.Position = UDim2.new(0, 9, 0, 0)
        mSearchBox.BackgroundTransparency = 1; mSearchBox.PlaceholderText = "🔍 Tìm tên bài hoặc ID nhạc..."
        mSearchBox.PlaceholderColor3 = Color3.fromRGB(142, 156, 182); mSearchBox.Text = ""
        mSearchBox.TextColor3 = Color3.fromRGB(205, 216, 232)
        mSearchBox.Font = Enum.Font.GothamSemibold; mSearchBox.TextSize = 8.2
        mSearchBox.TextXAlignment = Enum.TextXAlignment.Left; mSearchBox.ClearTextOnFocus = false; mSearchBox.ZIndex = 13

        local mSearchClear = Instance.new("TextButton", mSearchInner)
        mSearchClear.Size = UDim2.new(0, 16, 0, 16); mSearchClear.Position = UDim2.new(1, -19, 0.5, -8)
        mSearchClear.BackgroundTransparency = 1; mSearchClear.Text = "✕"
        mSearchClear.TextColor3 = Color3.fromRGB(165, 178, 200); mSearchClear.Font = Enum.Font.GothamSemibold; mSearchClear.TextSize = 8.4
        mSearchClear.Visible = false; mSearchClear.ZIndex = 14

        local eqPillOuter, eqPillInner = createGlossyPillFrame(musicToolRow, UDim2.new(0, 95, 1, 0), UDim2.new(1, -95, 0, 0))
        local eqRimStroke = eqPillOuter:FindFirstChildOfClass("UIStroke")
        local eqInnerGrad = eqPillInner:FindFirstChildOfClass("UIGradient")
        if eqRimStroke then eqRimStroke.Thickness = 1.75 end

        -- Biểu tượng 3 cột sóng Equalizer 3D nổi bật bên trái nút EQ (tự đổi độ cao theo chế độ)
        local eqBarsHolder = Instance.new("Frame", eqPillInner)
        eqBarsHolder.Size = UDim2.new(0, 14, 0, 11); eqBarsHolder.Position = UDim2.new(0, 7, 0.5, -5.5)
        eqBarsHolder.BackgroundTransparency = 1; eqBarsHolder.ZIndex = 14
        local eqBars = {}
        local barColors = {
            Color3.fromRGB(68, 232, 255),
            Color3.fromRGB(108, 238, 178),
            Color3.fromRGB(214, 128, 255)
        }
        for bIdx = 1, 3 do
            local bar = Instance.new("Frame", eqBarsHolder)
            bar.Size = UDim2.new(0, 2.8, 0, 6)
            bar.AnchorPoint = Vector2.new(0, 1)
            bar.Position = UDim2.new(0, (bIdx - 1) * 4.5, 1, 0)
            bar.BackgroundColor3 = barColors[bIdx]
            bar.BorderSizePixel = 0; bar.ZIndex = 15
            Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
            eqBars[bIdx] = bar
        end

        local eqCycleBtn = Instance.new("TextButton", eqPillInner)
        eqCycleBtn.Size = UDim2.new(1, -24, 1, 0); eqCycleBtn.Position = UDim2.new(0, 22, 0, 0)
        eqCycleBtn.BackgroundTransparency = 1
        eqCycleBtn.Text = "EQ: Mặc định"
        eqCycleBtn.TextColor3 = Color3.fromRGB(162, 214, 240); eqCycleBtn.Font = Enum.Font.GothamBold; eqCycleBtn.TextSize = 7.8
        eqCycleBtn.TextXAlignment = Enum.TextXAlignment.Left; eqCycleBtn.AutoButtonColor = false; eqCycleBtn.ZIndex = 14

        local eqModeStyles = {
            [1] = {
                top = Color3.fromRGB(28, 54, 108), bot = Color3.fromRGB(18, 26, 62),
                txt = Color3.fromRGB(168, 216, 242),
                rim = {Color3.fromRGB(68, 235, 255), Color3.fromRGB(98, 155, 255), Color3.fromRGB(215, 95, 255)},
                heights = {6, 9, 5}
            },
            [2] = {
                top = Color3.fromRGB(92, 46, 18), bot = Color3.fromRGB(44, 18, 14),
                txt = Color3.fromRGB(238, 192, 102),
                rim = {Color3.fromRGB(255, 215, 78), Color3.fromRGB(255, 125, 38), Color3.fromRGB(235, 62, 52)},
                heights = {11, 7, 4}
            },
            [3] = {
                top = Color3.fromRGB(18, 72, 66), bot = Color3.fromRGB(14, 38, 42),
                txt = Color3.fromRGB(132, 218, 188),
                rim = {Color3.fromRGB(78, 245, 205), Color3.fromRGB(52, 215, 165), Color3.fromRGB(72, 185, 255)},
                heights = {5, 11, 9}
            },
            [4] = {
                top = Color3.fromRGB(68, 28, 102), bot = Color3.fromRGB(32, 14, 58),
                txt = Color3.fromRGB(212, 162, 240),
                rim = {Color3.fromRGB(232, 128, 255), Color3.fromRGB(165, 88, 255), Color3.fromRGB(82, 218, 255)},
                heights = {8, 6, 11}
            }
        }

        local function syncEqBtnVisual()
            local preset = MusicEqPresets[State.MusicEqIdx] or MusicEqPresets[1]
            local st = eqModeStyles[State.MusicEqIdx] or eqModeStyles[1]
            eqCycleBtn.Text = "EQ: " .. preset.Name
            eqCycleBtn.TextColor3 = st.txt
            if eqInnerGrad then
                eqInnerGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, st.top),
                    ColorSequenceKeypoint.new(1, st.bot)
                })
            end
            if eqRimStroke then
                local g = eqRimStroke:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", eqRimStroke)
                g.Rotation = 0
                g.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, st.rim[1]),
                    ColorSequenceKeypoint.new(0.5, st.rim[2]),
                    ColorSequenceKeypoint.new(1, st.rim[3])
                })
            end
            for bIdx = 1, 3 do
                if eqBars[bIdx] then
                    TweenService:Create(eqBars[bIdx], TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, 2.8, 0, st.heights[bIdx]),
                        BackgroundColor3 = st.rim[bIdx]
                    }):Play()
                end
            end
        end
        syncEqBtnVisual()

        eqCycleBtn.MouseButton1Click:Connect(function()
            clickAnimate(eqCycleBtn)
            State.MusicEqIdx = (State.MusicEqIdx % #MusicEqPresets) + 1
            syncEqBtnVisual()
            if currentSound then applyMusicEQ(currentSound) end
            if State.AutoSave then saveConfig() end
            local preset = MusicEqPresets[State.MusicEqIdx] or MusicEqPresets[1]
            MakeToast("🎚️ Hiệu Ứng Âm Thanh", "Chế độ EQ: " .. preset.Name, State.MusicEqIdx ~= 1 and Theme.AccentOn or Theme.Brand)
        end)

        local emptyMusicState = Instance.new("TextLabel", musicListCard)
        emptyMusicState.Size = UDim2.new(1, -24, 1, -50); emptyMusicState.Position = UDim2.new(0, 12, 0, 49)
        emptyMusicState.BackgroundTransparency = 1; emptyMusicState.RichText = true
        emptyMusicState.Text = "🎶 Chưa có bài nhạc nào được lưu.\n<font color='#7E889E'>Nhập ID Nhạc ở trên rồi bấm nút Lưu đĩa mềm bên phải để thêm!</font>"
        emptyMusicState.TextColor3 = Theme.TextDim; emptyMusicState.Font = Enum.Font.GothamSemibold; emptyMusicState.TextSize = 8.8
        emptyMusicState.LineHeight = 1.25; emptyMusicState.TextWrapped = true
        emptyMusicState.TextXAlignment = Enum.TextXAlignment.Center; emptyMusicState.TextYAlignment = Enum.TextYAlignment.Center; emptyMusicState.ZIndex = 11

        local savedMusicContent = Instance.new("ScrollingFrame", musicListCard)
        savedMusicContent.Size = UDim2.new(1, -10, 1, -50); savedMusicContent.Position = UDim2.new(0, 5, 0, 49)
        savedMusicContent.BackgroundTransparency = 1; savedMusicContent.ScrollBarThickness = 3; savedMusicContent.ScrollBarImageColor3 = Theme.Brand; savedMusicContent.BorderSizePixel = 0; savedMusicContent.ZIndex = 10
        local sLayout = Instance.new("UIListLayout", savedMusicContent); sLayout.SortOrder = Enum.SortOrder.LayoutOrder; sLayout.Padding = UDim.new(0, 4)
        local sPad = Instance.new("UIPadding", savedMusicContent); sPad.PaddingTop = UDim.new(0, 2); sPad.PaddingBottom = UDim.new(0, 6); sPad.PaddingLeft = UDim.new(0, 2); sPad.PaddingRight = UDim.new(0, 4)
        sLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() savedMusicContent.CanvasSize = UDim2.new(0, 0, 0, sLayout.AbsoluteContentSize.Y + 10) end)

        registerBrandUpdater(function(newBrand)
            if savedMusicContent and savedMusicContent.Parent then savedMusicContent.ScrollBarImageColor3 = newBrand end
            syncMusicFilterTabs()
        end)

        local fileName = "MenuVipProMax_SavedMusic.json"
        pcall(function() if isfile and isfile(fileName) then local decoded = HttpService:JSONDecode(readfile(fileName)); if type(decoded) == "table" then savedMusicList = decoded end end end)
        saveMusicData = function() pcall(function() if writefile then writefile(fileName, HttpService:JSONEncode(savedMusicList)) end end) end

        -- Cơ chế tự lọc trùng ID âm thanh đã lưu (CHỈ xóa ID bị trùng lặp, giữ nguyên toàn bộ bài Public & Private)
        local function normalizeSavedAudioId(raw)
            local s = tostring(raw or ""):gsub("^%s*(.-)%s*$", "%1")
            if s == "" then return nil end
            if s:lower():match("^https?://") then return s end
            return s:match("%d+")
        end

        local function autoFilterSavedMusicList()
            local seen = {}
            local cleaned = {}
            local removedDupes = 0

            for _, item in ipairs(savedMusicList) do
                if type(item) == "table" then
                    local normId = normalizeSavedAudioId(item.id)
                    if normId and normId ~= "" then
                        if seen[normId] then
                            removedDupes = removedDupes + 1
                            local prev = seen[normId]
                            if prev.status ~= "public" and item.status == "public" then
                                prev.status = "public"
                            end
                        else
                            item.id = normId
                            if not item.name or tostring(item.name) == "" then item.name = "ID " .. normId end
                            if not item.status then item.status = "checking" end
                            seen[normId] = item
                            table.insert(cleaned, item)
                        end
                    end
                end
            end

            savedMusicList = cleaned
            if removedDupes > 0 then
                saveMusicData()
            end
            return removedDupes
        end

        local renderedSongRows = {}
        syncPlayingRowHighlights = function()
            for _, ref in ipairs(renderedSongRows) do
                if ref.outer and ref.outer.Parent then
                    local isPlaying = (currentMusicId ~= "" and tostring(ref.id) == tostring(currentMusicId))
                    if ref.rimStroke and ref.rimStroke.Parent then
                        applyRimNeonGrad(ref.rimStroke, isPlaying)
                    end
                    if ref.nameBox and ref.nameBox.Parent then
                        ref.nameBox.TextColor3 = isPlaying and Color3.fromRGB(132, 224, 186) or GlossPalette.IconWhite
                    end
                    if ref.innerGrad and ref.innerGrad.Parent then
                        ref.innerGrad.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, isPlaying and GlossPalette.InnerActiveTop or GlossPalette.InnerTop),
                            ColorSequenceKeypoint.new(1, isPlaying and GlossPalette.InnerActiveBottom or GlossPalette.InnerBottom)
                        })
                    end
                end
            end
        end

        renderSavedMusic = function()
            for _, child in pairs(savedMusicContent:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
            renderedSongRows = {}
            cleanRGBElements()
            mlHeader.Text = "KHO NHẠC (" .. #savedMusicList .. ")"
            syncMusicFilterTabs()

            -- Đưa các bài ghim yêu thích (★) lên đầu danh sách nhưng giữ nguyên thứ tự gốc trong mỗi nhóm
            local orderedIndices = {}
            for i, data in ipairs(savedMusicList) do
                if data.fav then table.insert(orderedIndices, i) end
            end
            for i, data in ipairs(savedMusicList) do
                if not data.fav then table.insert(orderedIndices, i) end
            end

            local q = string.lower(tostring(musicSearchQuery or ""):gsub("^%s*(.-)%s*$", "%1"))
            local visibleCount = 0
            for orderPos, i in ipairs(orderedIndices) do
                local data = savedMusicList[i]
                local st = data.status or "checking"
                local matchFilter = (currentMusicFilter == "all")
                    or (currentMusicFilter == "public" and st == "public")
                    or (currentMusicFilter == "private" and st == "private")
                local matchQuery = (q == "")
                    or string.find(string.lower(tostring(data.name or "")), q, 1, true) ~= nil
                    or string.find(string.lower(tostring(data.id or "")), q, 1, true) ~= nil

                if matchFilter and matchQuery then
                    visibleCount = visibleCount + 1
                    local rowOuter, rowInner = createGlossyPillFrame(savedMusicContent, UDim2.new(1, -2, 0, 30), nil, orderPos)
                    local rowRimStroke = rowOuter:FindFirstChildOfClass("UIStroke")
                    local rowInnerGrad = rowInner:FindFirstChildOfClass("UIGradient")

                    local songIconBtn, songIconHolder = createGlossyCircleBtn(rowInner, 21, UDim2.new(0, 3, 0.5, 0), Vector2.new(0, 0.5))
                    drawGlossyIcon(songIconHolder, "MusicNote", 0.65)

                    -- Nút Ghim Yêu Thích (★) đặt gọn ngay bên trái tên bài
                    local favBtn = Instance.new("TextButton", rowInner)
                    favBtn.Size = UDim2.new(0, 16, 0, 18); favBtn.Position = UDim2.new(0, 25, 0.5, -9)
                    favBtn.BackgroundTransparency = 1
                    favBtn.Text = data.fav and "★" or "☆"
                    favBtn.TextColor3 = data.fav and Color3.fromRGB(238, 198, 92) or Color3.fromRGB(115, 128, 152)
                    favBtn.Font = Enum.Font.GothamBold; favBtn.TextSize = 11.5; favBtn.ZIndex = 14
                    favBtn.MouseButton1Click:Connect(function()
                        clickAnimate(favBtn)
                        data.fav = not data.fav
                        saveMusicData()
                        renderSavedMusic()
                    end)

                    local nameBox = Instance.new("TextBox", rowInner)
                    nameBox.Size = UDim2.new(1, -158, 1, 0); nameBox.Position = UDim2.new(0, 42, 0, 0)
                    nameBox.Text = data.name; nameBox.TextColor3 = GlossPalette.IconWhite
                    nameBox.Font = Enum.Font.GothamSemibold; nameBox.TextSize = 8.6
                    nameBox.BackgroundTransparency = 1; nameBox.TextXAlignment = Enum.TextXAlignment.Left
                    nameBox.TextTruncate = Enum.TextTruncate.AtEnd
                    nameBox.ClearTextOnFocus = false; nameBox.ZIndex = 13
                    nameBox.FocusLost:Connect(function()
                        if nameBox.Text ~= "" then data.name = nameBox.Text; saveMusicData() else nameBox.Text = data.name end
                    end)

                    -- Logo 3D LOADING (Đa sắc) / PUBLIC (Xanh Băng) / PRIVATE (Lửa Vàng)
                    local statusBadge = createStatusLogoEmblem(
                        rowInner,
                        st,
                        UDim2.new(1, -110, 0.5, -9.5),
                        UDim2.new(0, 56, 0, 19)
                    )

                    statusBadge.MouseButton1Click:Connect(function()
                        clickAnimate(statusBadge)
                        probeSongStatus(data)
                        MakeToast("🔍 Kiểm Tra Lại ID", "Đang kiểm tra lại bài '" .. data.name .. "'...", Theme.Brand)
                    end)

                    local playItemBtn, playItemHolder = createGlossyCircleBtn(rowInner, 21, UDim2.new(1, -48, 0.5, 0), Vector2.new(0, 0.5))
                    drawGlossyIcon(playItemHolder, "Play", 0.65)

                    local delItemBtn, delItemHolder = createGlossyCircleBtn(rowInner, 21, UDim2.new(1, -24, 0.5, 0), Vector2.new(0, 0.5))
                    drawGlossyIcon(delItemHolder, "Cross", 0.65)

                    table.insert(renderedSongRows, {
                        id = data.id,
                        outer = rowOuter,
                        rimStroke = rowRimStroke,
                        innerGrad = rowInnerGrad,
                        nameBox = nameBox
                    })

                    songIconBtn.MouseButton1Click:Connect(function() clickAnimate(songIconBtn); setMusicIdBoxProgrammatically(data.id); playMusic(data.id) end)
                    playItemBtn.MouseButton1Click:Connect(function() clickAnimate(playItemBtn); setMusicIdBoxProgrammatically(data.id); playMusic(data.id) end)
                    delItemBtn.MouseButton1Click:Connect(function() clickAnimate(delItemBtn); table.remove(savedMusicList, i); saveMusicData(); renderSavedMusic() end)
                end
            end

            syncPlayingRowHighlights()

            if #savedMusicList == 0 then
                emptyMusicState.Text = "🎶 Chưa có bài nhạc nào được lưu.\n<font color='#7E889E'>Nhập ID Nhạc ở trên rồi bấm nút Lưu đĩa mềm bên phải để thêm!</font>"
                emptyMusicState.Visible = true
            elseif visibleCount == 0 then
                if q ~= "" then
                    emptyMusicState.Text = "🔎 Không tìm thấy bài nhạc khớp từ khóa <font color='#F0C868'>" .. musicSearchQuery .. "</font>."
                else
                    local filterName = currentMusicFilter == "public" and "PUBLIC" or "PRIVATE"
                    emptyMusicState.Text = "🔎 Không có bài nhạc nào thuộc nhóm <font color='#F0C868'>" .. filterName .. "</font>.\n<font color='#7E889E'>Bấm sang mục 'Tất cả' để xem toàn bộ danh sách!</font>"
                end
                emptyMusicState.Visible = true
            else
                emptyMusicState.Visible = false
            end
        end

        mSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            musicSearchQuery = mSearchBox.Text or ""
            mSearchClear.Visible = (musicSearchQuery ~= "")
            renderSavedMusic()
        end)
        mSearchClear.MouseButton1Click:Connect(function()
            clickAnimate(mSearchClear)
            mSearchBox.Text = ""
            if mSearchBox:IsFocused() then pcall(function() mSearchBox:ReleaseFocus(false) end) end
        end)

        fBtnAll.MouseButton1Click:Connect(function() clickAnimate(fBtnAll); currentMusicFilter = "all"; renderSavedMusic() end)
        fBtnPub.MouseButton1Click:Connect(function() clickAnimate(fBtnPub); currentMusicFilter = "public"; renderSavedMusic() end)
        fBtnPriv.MouseButton1Click:Connect(function() clickAnimate(fBtnPriv); currentMusicFilter = "private"; renderSavedMusic() end)

        -- Tự động lọc trùng & phân loại lại toàn bộ ID thành Public / Private ĐÚNG 1 LẦN khi mở Menu hoặc vào Tab Nhạc ID (KHÔNG xóa bài Private)
        local hasAutoFilteredMusicOnce = false
        local function runAutoFilterMusicOnce()
            if hasAutoFilteredMusicOnce then return end
            hasAutoFilteredMusicOnce = true
            if #savedMusicList == 0 then return end
            task.spawn(function()
                local removedDupes = autoFilterSavedMusicList()
                -- Quét phân loại lại Public / Private theo game hiện tại theo nhóm 5 bài (không vẽ lại liên tục để giữ mượt FPS)
                local batchSize = 5
                local idx = 1
                while ScriptActive and idx <= #savedMusicList do
                    local finished = 0
                    local batchCount = 0
                    for b = 0, batchSize - 1 do
                        local item = savedMusicList[idx + b]
                        if not item then break end
                        batchCount = batchCount + 1
                        local isUrl = tostring(item.id):lower():match("^https?://") ~= nil
                        if isUrl then
                            item.status = "public"
                            finished = finished + 1
                        else
                            task.spawn(function()
                                local probe = Instance.new("Sound")
                                probe.Name = "MenuVipCheckGame_" .. tostring(item.id)
                                probe.SoundId = "rbxassetid://" .. tostring(item.id)
                                probe.Volume = 0
                                probe.Parent = SoundService
                                local elapsed = 0
                                while ScriptActive and elapsed < 2.2 do
                                    if probe.IsLoaded and probe.TimeLength > 0 then break end
                                    task.wait(0.2)
                                    elapsed = elapsed + 0.2
                                end
                                local isPublic = (probe.IsLoaded and probe.TimeLength > 0)
                                pcall(function() probe:Destroy() end)
                                item.status = isPublic and "public" or "private"
                                finished = finished + 1
                            end)
                        end
                    end
                    local waitT = 0
                    while ScriptActive and finished < batchCount and waitT < 2.8 do
                        task.wait(0.15)
                        waitT = waitT + 0.15
                    end
                    idx = idx + batchSize
                end
                if not ScriptActive then return end

                local pubCount, privCount = 0, 0
                for _, item in ipairs(savedMusicList) do
                    if item.status == "public" then pubCount = pubCount + 1
                    elseif item.status == "private" then privCount = privCount + 1 end
                end
                saveMusicData()
                renderSavedMusic()
                local msg = string.format("Public: %d • Private: %d", pubCount, privCount)
                if removedDupes > 0 then
                    msg = msg .. string.format(" (xóa %d trùng)", removedDupes)
                end
                MakeToast("🎵 Đã Phân Loại Kho Nhạc", msg, Theme.AccentOn)
            end)
        end

        trackConn(frame:GetPropertyChangedSignal("Visible"):Connect(function()
            if frame.Visible then runAutoFilterMusicOnce() end
        end))
        trackConn(page5:GetPropertyChangedSignal("Visible"):Connect(function()
            if page5.Visible then runAutoFilterMusicOnce() end
        end))
        if frame.Visible or page5.Visible then
            task.delay(0.8, runAutoFilterMusicOnce)
        end

        saveIdBtn.MouseButton1Click:Connect(function()
            clickAnimate(saveIdBtn)
            local rawTxt = tostring(musicIdBox.Text):gsub("^%s*(.-)%s*$", "%1")
            local isUrlMp3 = rawTxt:lower():match("^https?://") ~= nil
            local rawId = isUrlMp3 and rawTxt or rawTxt:match("%d+")
            if rawId and rawId ~= "" then
                for _, existing in ipairs(savedMusicList) do
                    if tostring(existing.id) == tostring(rawId) then
                        MakeToast("⚠️ ID Đã Có Sẵn", "Bài '" .. tostring(existing.name or rawId) .. "' đã có trong Kho Nhạc (tự chặn trùng)!", Theme.Brand)
                        return
                    end
                end
                task.spawn(function()
                    local name = isUrlMp3 and (rawTxt:match("([^/]+%.mp3)") or "Nhạc MP3 Trực Tuyến") or getSongName(rawId)
                    local newSong = {id = rawId, name = name, status = isUrlMp3 and "public" or "checking"}
                    table.insert(savedMusicList, newSong)
                    autoFilterSavedMusicList()
                    saveMusicData(); renderSavedMusic()
                    MakeToast("Đã lưu & Đang kiểm tra", "Đang kiểm tra LOADING cho: " .. name, Theme.Brand)
                    if not isUrlMp3 then probeSongStatus(newSong) end
                end)
            else
                MakeToast("Chưa có ID", "Hãy nhập ID Nhạc trước khi bấm nút Lưu!", Theme.AccentOff)
            end
        end)

        renderSavedMusic()
    end
end

-- ============================================================================
-- [PHẦN 09] TAB 6: TP SAVE (LƯU TỌA ĐỘ THEO PLACEID, ESP 3D & AUTO LOOP)
-- ============================================================================
local clearSavedTpESPs
do
    local tpFileName = "MenuVipProMax_SavedTPs_" .. tostring(game.PlaceId) .. ".json"
    pcall(function() if isfile and isfile(tpFileName) then local decoded = HttpService:JSONDecode(readfile(tpFileName)); if type(decoded) == "table" then savedTpList = decoded end end end)
    local function saveTpData() pcall(function() if writefile then local d = {}; for _, v in ipairs(savedTpList) do if not v.isTemp then table.insert(d, v) end end; writefile(tpFileName, HttpService:JSONEncode(d)) end end) end
    local pendingDeleteAll = false
    local renderSavedTps

    clearSavedTpESPs = function()
        for _, item in pairs(SavedTpESPs) do
            if item.Anchor then item.Anchor:Destroy() end
            if item.Billboard then item.Billboard:Destroy() end
        end
        SavedTpESPs = {}
    end

    local tpControlFrame_New = createDualButtons(page6, "📍 LƯU VỊ TRÍ HIỆN TẠI", Theme.Brand, function()
        if player.Character then
            local root = getUniversalRoot(player.Character)
            if root then
                local cf = {root.CFrame:GetComponents()}; local mx = 0
                for _, v in ipairs(savedTpList) do local num = string.match(v.name, "Lưu Vị Trí (%d+)"); if num then mx = math.max(mx, tonumber(num)) end end
                table.insert(savedTpList, {name = "Lưu Vị Trí " .. (mx + 1), cframe = cf, isTemp = false}); saveTpData(); renderSavedTps()
            end
        end
    end, "🗑️ XÓA TẤT CẢ", Theme.AccentOff, function()
        if not pendingDeleteAll then pendingDeleteAll = true; MakeToast("⚠️ CẢNH BÁO", "Ấn lần nữa để xác nhận xóa sạch!", Theme.AccentOff); task.delay(3, function() pendingDeleteAll = false end)
        else savedTpList = {}; saveTpData(); clearSavedTpESPs(); renderSavedTps(); MakeToast("Thành công", "Đã xóa toàn bộ tọa độ!", Theme.Brand); pendingDeleteAll = false end
    end); tpControlFrame_New.LayoutOrder = 1

    local tpListCard = Instance.new("Frame", page6)
    tpListCard.Size = UDim2.new(0.94, 0, 1, -46); tpListCard.BackgroundColor3 = Color3.fromRGB(20, 22, 31); tpListCard.LayoutOrder = 2; tpListCard.ZIndex = 10
    Instance.new("UICorner", tpListCard).CornerRadius = UDim.new(0, 8)
    local tlStroke = Instance.new("UIStroke", tpListCard); tlStroke.Color = Theme.Stroke; tlStroke.Thickness = 1; table.insert(RGBElements, {Type = "Info", Stroke = tlStroke})

    local tlHeader = Instance.new("TextLabel", tpListCard)
    tlHeader.Size = UDim2.new(1, -16, 0, 18); tlHeader.Position = UDim2.new(0, 10, 0, 3); tlHeader.BackgroundTransparency = 1
    tlHeader.Text = "📍 DANH SÁCH TỌA ĐỘ ĐÃ LƯU"; tlHeader.TextColor3 = Theme.Brand; tlHeader.Font = Enum.Font.GothamBold; tlHeader.TextSize = 9; tlHeader.TextXAlignment = Enum.TextXAlignment.Left; tlHeader.ZIndex = 10

    local savedTpContent = Instance.new("ScrollingFrame", tpListCard)
    savedTpContent.Size = UDim2.new(1, -10, 1, -24); savedTpContent.Position = UDim2.new(0, 5, 0, 22)
    savedTpContent.BackgroundTransparency = 1; savedTpContent.ScrollBarThickness = 3; savedTpContent.ScrollBarImageColor3 = Theme.Brand; savedTpContent.BorderSizePixel = 0; savedTpContent.ZIndex = 10
    local tpLayout = Instance.new("UIListLayout", savedTpContent); tpLayout.SortOrder = Enum.SortOrder.LayoutOrder; tpLayout.Padding = UDim.new(0, 4)
    tpLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() savedTpContent.CanvasSize = UDim2.new(0, 0, 0, tpLayout.AbsoluteContentSize.Y + 10) end)

    registerBrandUpdater(function(newBrand)
        if tlHeader and tlHeader.Parent then tlHeader.TextColor3 = newBrand end
        if savedTpContent and savedTpContent.Parent then savedTpContent.ScrollBarImageColor3 = newBrand end
    end)

    renderSavedTps = function()
        for _, child in pairs(savedTpContent:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
        cleanRGBElements()
        tlHeader.Text = "📍 DANH SÁCH TỌA ĐỘ ĐÃ LƯU (" .. #savedTpList .. ")"
        if #savedTpList == 0 then
            local empty = Instance.new("Frame", savedTpContent); empty.Size = UDim2.new(1, 0, 0, 42); empty.BackgroundTransparency = 1
            local lbl = Instance.new("TextLabel", empty); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
            lbl.Text = "Chưa có vị trí nào được lưu.\nBấm '📍 LƯU VỊ TRÍ HIỆN TẠI' để lưu & tự hiện ESP!"; lbl.TextColor3 = Theme.TextDim; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 9; lbl.ZIndex = 10
            return
        end
        for i, data in ipairs(savedTpList) do
            local item = Instance.new("Frame", savedTpContent); item.Size = UDim2.new(1, -4, 0, 32); item.BackgroundColor3 = Theme.ItemBg; item.ZIndex = 10; Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
            local stroke = Instance.new("UIStroke", item); stroke.Color = Theme.Stroke; stroke.Thickness = 1; table.insert(RGBElements, {Type = "Info", Stroke = stroke})

            local nameBox = Instance.new("TextBox", item); nameBox.Size = UDim2.new(0.56, 0, 1, 0); nameBox.Position = UDim2.new(0.03, 0, 0, 0); nameBox.Text = data.name; nameBox.TextColor3 = Theme.TextTitle; nameBox.Font = Enum.Font.GothamSemibold; nameBox.TextSize = 9.5; nameBox.BackgroundTransparency = 1; nameBox.TextXAlignment = Enum.TextXAlignment.Left; nameBox.ClearTextOnFocus = false; nameBox.ZIndex = 10
            nameBox.FocusLost:Connect(function() if nameBox.Text ~= "" then data.name = nameBox.Text; saveTpData() else nameBox.Text = data.name end end)

            local tpBtn = Instance.new("TextButton", item); tpBtn.Size = UDim2.new(0.18, 0, 0.68, 0); tpBtn.Position = UDim2.new(0.61, 0, 0.16, 0); tpBtn.Text = "⚡ TP"; tpBtn.BackgroundColor3 = Color3.fromRGB(20, 26, 36); tpBtn.TextColor3 = getSoftBrandColor(Theme.Brand); tpBtn.Font = Enum.Font.GothamSemibold; tpBtn.TextSize = 9; tpBtn.ZIndex = 10; Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 5)
            local tpSt = Instance.new("UIStroke", tpBtn); tpSt.Color = Theme.Brand; tpSt.Thickness = 0.9; tpSt.Transparency = 0.35
            table.insert(RGBElements, {Type = "Button", Stroke = tpSt, DefaultColor = Theme.Brand, UseBrand = true})

            local delBtn = Instance.new("TextButton", item); delBtn.Size = UDim2.new(0.16, 0, 0.68, 0); delBtn.Position = UDim2.new(0.81, 0, 0.16, 0); delBtn.Text = "Xóa"; delBtn.BackgroundColor3 = Color3.fromRGB(32, 20, 26); delBtn.TextColor3 = Color3.fromRGB(190, 115, 128); delBtn.Font = Enum.Font.GothamSemibold; delBtn.TextSize = 9; delBtn.ZIndex = 10; Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 5)
            local dlSt = Instance.new("UIStroke", delBtn); dlSt.Color = Theme.AccentOff; dlSt.Thickness = 0.9; dlSt.Transparency = 0.4

            tpBtn.MouseButton1Click:Connect(function()
                clickAnimate(tpBtn)
                if player.Character then
                    local r = getUniversalRoot(player.Character)
                    if r then
                        r.CFrame = CFrame.new(unpack(data.cframe))
                        if State.AirWalk then airWalkY = r.Position.Y - getFootOffset(player.Character) end
                        MakeToast("Dịch chuyển", "Đến " .. data.name, Theme.Brand)
                    end
                end
            end)
            delBtn.MouseButton1Click:Connect(function()
                clickAnimate(delBtn)
                table.remove(savedTpList, i)
                saveTpData(); clearSavedTpESPs(); renderSavedTps()
            end)
        end
    end
    renderSavedTps()
end

-- ============================================================================
-- [PHẦN 10] HỆ THỐNG QUÉT NGƯỜI CHƠI & BOT MAP PHỤ (DÙNG CHUNG ESP & TP PLAYER)
-- ============================================================================
local function resolveTargetCharacter(target)
    if not target then return nil end
    if typeof(target) == "Instance" then
        if target:IsA("Player") then
            if target.Character and target.Character.Parent then
                return target.Character
            end
            -- Fallback khi game map phụ di chuyển model nhân vật vào thư mục riêng trong workspace
            local direct = workspace:FindFirstChild(target.Name)
            if direct and direct:IsA("Model") then return direct end
            for _, folderName in ipairs({"Players", "Alive", "Characters", "InGame", "Entities"}) do
                local f = workspace:FindFirstChild(folderName)
                if f then
                    local m = f:FindFirstChild(target.Name)
                    if m and m:IsA("Model") then return m end
                end
            end
            return nil
        elseif target:IsA("Model") and target.Parent then
            return target
        end
    end
    return nil
end

local function getTargetInfoText(target)
    if not target or typeof(target) ~= "Instance" then return "Ẩn danh", "" end
    if target:IsA("Player") then
        return target.DisplayName, "@" .. target.Name
    else
        return target.Name, "[BOT / AI Map Phụ]"
    end
end

local function isTargetStillValid(target)
    if not target or typeof(target) ~= "Instance" then return false end
    if target:IsA("Player") then
        return target.Parent == Players
    elseif target:IsA("Model") then
        if not target.Parent or not target:IsDescendantOf(workspace) then return false end
        local hum = target:FindFirstChildOfClass("Humanoid")
        return hum ~= nil and hum.Health > 0
    end
    return false
end

local function getAllMatchTargets(includeBots)
    local results = {}
    local playerCharSet = {}
    local playerNameSet = {}

    if player.Character then playerCharSet[player.Character] = true end
    playerNameSet[player.Name] = true
    playerNameSet[player.Name .. "_Clone"] = true

    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then playerCharSet[p.Character] = true end
        playerNameSet[p.Name] = true
        if p ~= player then
            table.insert(results, {
                Key = p,
                IsPlayer = true,
                DisplayName = p.DisplayName,
                SubName = "@" .. p.Name,
                UserId = p.UserId
            })
        end
    end

    if includeBots then
        local seenModels = {}
        local containers = {workspace}
        for _, fName in ipairs({"Players", "Alive", "Bots", "AI", "Characters", "InGame", "Match", "Competitors", "Runners", "Survivors", "Killers", "NPCs", "Enemies"}) do
            local folder = workspace:FindFirstChild(fName)
            if folder then table.insert(containers, folder) end
        end

        for _, container in ipairs(containers) do
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("Model") and not seenModels[child] and not playerCharSet[child] and not playerNameSet[child.Name] then
                    local hum = child:FindFirstChildOfClass("Humanoid")
                    local root = getUniversalRoot(child)
                    if hum and hum.Health > 0 and root and child:FindFirstChild("Head") then
                        -- Loại bỏ tượng/NPC đứng yên bị khóa cứng (Anchored) trừ khi nằm trong thư mục trận đấu
                        if (not root.Anchored) or (container ~= workspace) then
                            seenModels[child] = true
                            table.insert(results, {
                                Key = child,
                                IsPlayer = false,
                                DisplayName = child.Name,
                                SubName = "[BOT / AI]",
                                UserId = nil
                            })
                        end
                    end
                end
            end
        end
    end

    return results
end

-- ============================================================================
-- [PHẦN 11] TAB 7: TP NGƯỜI CHƠI (TP / BAY / CHẠY ĐẾN, XOAY MẶT & XEM GÓC NHÌN)
-- ============================================================================
local targetTpPlayer = nil
local autoTpPlayerEnabled = false
local spectatePlayerEnabled = false
local spectateProxyPart = nil
local lastSpectateStreamTick = 0
local teleportToSelectedPlayer

do
    local playerListContainer, playerListScroll
    local playerDistLabels = {}
    local playerCardRefs = {}
    local manualApproachActive = false
    local manualApproachTicket = 0
    local usedWalkMoveTo = false
    local tpOrigCollide = {}
    local updateTpActionButtonsUI

    local function disableCharCollisionForTp(myChar)
        if not myChar then return end
        for _, part in ipairs(myChar:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                if tpOrigCollide[part] == nil then
                    tpOrigCollide[part] = true
                end
                part.CanCollide = false
            end
        end
    end

    local function restoreNormalPosture()
        local myChar = player.Character
        if not myChar then
            wasHorizontalTp = false
            usedWalkMoveTo = false
            tpOrigCollide = {}
            return
        end
        local myRoot = getUniversalRoot(myChar)
        local myHum = myChar:FindFirstChildOfClass("Humanoid")
        if myHum then
            if not State.Fly then myHum.PlatformStand = false end
            if not State.LookAtTarget then myHum.AutoRotate = true end
            if usedWalkMoveTo and myRoot then
                pcall(function() myHum:MoveTo(myRoot.Position) end)
            end
        end
        usedWalkMoveTo = false
        if myRoot then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            if wasHorizontalTp then
                local pos = myRoot.Position
                local look = myRoot.CFrame.LookVector
                local flatLook = Vector3.new(look.X, 0, look.Z)
                if flatLook.Magnitude > 0.001 then
                    myRoot.CFrame = CFrame.lookAt(pos, pos + flatLook.Unit)
                else
                    myRoot.CFrame = CFrame.new(pos)
                end
            end
        end
        if not State.Noclip then
            for part, orig in pairs(tpOrigCollide) do
                if part and part.Parent and part:IsA("BasePart") then
                    part.CanCollide = orig
                end
            end
        end
        tpOrigCollide = {}
        wasHorizontalTp = false
    end

    local function stopManualApproach()
        manualApproachTicket = manualApproachTicket + 1
        if manualApproachActive then
            manualApproachActive = false
            restoreNormalPosture()
            if updateTpActionButtonsUI then updateTpActionButtonsUI() end
        end
    end

    local lastStreamRequest = 0
    local lastWalkMoveTick = 0
    local walkRayParams = RaycastParams.new()
    walkRayParams.FilterType = Enum.RaycastFilterType.Exclude

    -- Hàm tính toán CFrame đích dựa theo Vị trí đứng (Sau lưng / Trước mặt / Trên đầu / Dưới chân) & Khoảng cách
    local function computeTargetDestination(isInstantMode, isManualClick)
        local tChar = resolveTargetCharacter(targetTpPlayer)
        if not tChar then return nil, nil, nil end
        local targetCF = getCharacterCFrame(tChar)
        local targetHum = tChar:FindFirstChildOfClass("Humanoid")
        if not targetCF or (targetHum and targetHum.Health <= 0) then return nil, nil, nil end

        local mode = TpPositions[State.TpPositionIdx] or TpPositions[1]
        local targetPos = targetCF.Position
        local _, targetYaw, _ = targetCF:ToEulerAnglesYXZ()
        local baseCFrame = CFrame.new(targetPos) * CFrame.Angles(0, targetYaw, 0)
        local finalCFrame = baseCFrame * mode.GetOffset(State.TpDistance)

        if mode.IsHorizontal and (not isInstantMode or (isManualClick and not autoTpPlayerEnabled)) then
            finalCFrame = CFrame.new(finalCFrame.Position) * CFrame.Angles(0, targetYaw, 0)
        end
        return finalCFrame, targetPos, mode
    end

    -- Thực thi 1 bước tiếp cận mục tiêu theo kiểu đã chọn (1: TP đến | 2: Bay đến | 3: Chạy đến)
    local function stepApproachToTarget(dt, isManualOnce)
        local myChar = player.Character
        if not myChar then return false, 0 end
        local myRoot = getUniversalRoot(myChar)
        local myHum = myChar:FindFirstChildOfClass("Humanoid")
        if not myRoot or (myHum and myHum.Health <= 0) then return false, 0 end

        local methodIdx = State.TpMoveMethodIdx or 1
        local isInstant = (methodIdx == 1)
        local finalCF, rawTargetPos, posMode = computeTargetDestination(isInstant, isManualOnce)
        if not finalCF then return false, 0 end

        local destPos = finalCF.Position
        local curPos = myRoot.Position
        local distToDest = (destPos - curPos).Magnitude
        local distToTarget = (rawTargetPos - curPos).Magnitude

        local tCharStream = resolveTargetCharacter(targetTpPlayer)
        if (distToTarget > 250 or (tCharStream and not getUniversalRoot(tCharStream))) and (tick() - lastStreamRequest > 0.6) then
            lastStreamRequest = tick()
            task.spawn(function() pcall(function() player:RequestStreamAroundAsync(rawTargetPos, 3) end) end)
        end

        if methodIdx == 1 then
            -- KIỂU 1: ⚡ TP ĐẾN (Dịch chuyển tức thì)
            if posMode.IsHorizontal and autoTpPlayerEnabled then
                if myHum then myHum.PlatformStand = true end
                wasHorizontalTp = true
                disableCharCollisionForTp(myChar)
            elseif wasHorizontalTp then
                restoreNormalPosture()
            end

            myRoot.CFrame = finalCF
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            if State.AirWalk then airWalkY = myRoot.Position.Y - getFootOffset(myChar) end
            return true, 0

        elseif methodIdx == 2 then
            -- KIỂU 2: 🕊️ BAY ĐẾN (Bay lướt mượt mà xuyên vật cản tới mục tiêu)
            disableCharCollisionForTp(myChar)
            wasHorizontalTp = true
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero

            local flySpeed = 185 -- Studs/giây (bay mượt & chống giật lại)
            local stepDist = flySpeed * math.clamp(dt or 0.03, 0.01, 0.1)
            if distToDest <= math.max(stepDist, 2.2) then
                myRoot.CFrame = finalCF
            else
                local dir = (destPos - curPos).Unit
                local nextPos = curPos + dir * stepDist
                local flatLook = Vector3.new(rawTargetPos.X - nextPos.X, 0, rawTargetPos.Z - nextPos.Z)
                if flatLook.Magnitude > 0.05 then
                    myRoot.CFrame = CFrame.lookAt(nextPos, nextPos + flatLook.Unit)
                else
                    myRoot.CFrame = CFrame.new(nextPos)
                end
            end
            if State.AirWalk then airWalkY = myRoot.Position.Y - getFootOffset(myChar) end
            return true, distToDest

        else
            -- KIỂU 3: 🏃 CHẠY ĐẾN (Chạy bộ thông minh tới mục tiêu + tự nhảy vượt chướng ngại vật)
            if wasHorizontalTp then restoreNormalPosture() end
            if myHum then
                if myHum.PlatformStand and not State.Fly then myHum.PlatformStand = false end
                if myHum.Sit then myHum.Sit = false end

                if distToDest > 2.8 then
                    if tick() - lastWalkMoveTick > 0.12 then
                        lastWalkMoveTick = tick()
                        usedWalkMoveTo = true
                        myHum:MoveTo(destPos)
                    end
                    -- Tự động nhảy nếu phía trước có vật cản hoặc mục tiêu ở vị trí cao hơn
                    local moveDir = (Vector3.new(destPos.X, curPos.Y, destPos.Z) - curPos)
                    if moveDir.Magnitude > 1.5 then
                        walkRayParams.FilterDescendantsInstances = {myChar, resolveTargetCharacter(targetTpPlayer)}
                        local hit = workspace:Raycast(curPos, moveDir.Unit * 4.5, walkRayParams)
                        if hit or (destPos.Y - curPos.Y > 3.5) then
                            myHum.Jump = true
                        end
                    end
                else
                    myHum:MoveTo(curPos)
                end
            end
            return true, distToDest
        end
    end

    teleportToSelectedPlayer = function(isManualClick)
        local tCharNow = resolveTargetCharacter(targetTpPlayer)
        if not tCharNow then return false end
        local methodIdx = State.TpMoveMethodIdx or 1

        -- Khi đang ở trong vòng lặp Heartbeat của Auto TP / Auto Bay / Auto Chạy
        if not isManualClick then
            local ok = stepApproachToTarget(0.03, false)
            return ok
        end

        -- Khi người dùng bấm nút hành động 1 LẦN
        if methodIdx == 1 then
            stopManualApproach()
            local ok = stepApproachToTarget(0.03, true)
            if ok then
                local myChar = player.Character
                local myRoot = getUniversalRoot(myChar)
                local tCF = getCharacterCFrame(resolveTargetCharacter(targetTpPlayer))
                if myRoot and tCF and (myRoot.Position - tCF.Position).Magnitude > 500 then
                    local myTpTicket = manualApproachTicket
                    task.spawn(function()
                        for _ = 1, 4 do
                            task.wait(0.12)
                            if manualApproachTicket ~= myTpTicket or not ScriptActive then break end
                            if not resolveTargetCharacter(targetTpPlayer) then break end
                            stepApproachToTarget(0.12, true)
                        end
                    end)
                end
            end
            return ok
        else
            -- Nếu đang trong quá trình Bay đến / Chạy đến 1 lần mà bấm lại -> Dừng ngay
            if manualApproachActive then
                stopManualApproach()
                MakeToast("⏹ Đã Dừng Di Chuyển", "Đã dừng quá trình di chuyển đến mục tiêu", Theme.AccentOff)
                return true
            end
            manualApproachTicket = manualApproachTicket + 1
            local myTicket = manualApproachTicket
            manualApproachActive = true
            if updateTpActionButtonsUI then updateTpActionButtonsUI() end

            task.spawn(function()
                local startTick = tick()
                while ScriptActive and manualApproachActive and manualApproachTicket == myTicket do
                    if not resolveTargetCharacter(targetTpPlayer) then break end
                    local myChar = player.Character
                    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
                    if not myChar or not myHum or myHum.Health <= 0 then break end

                    -- Nếu đang ở chế độ Chạy đến mà người chơi chủ động chạm nút nhảy/kéo joystick sau 0.6s hoặc quá 25s thì dừng
                    if tick() - startTick > 25 then break end

                    local ok, remDist = stepApproachToTarget(0.03, true)
                    if not ok or remDist <= 3.0 then
                        break
                    end
                    task.wait(0.03)
                end
                if manualApproachTicket == myTicket then
                    manualApproachActive = false
                    if not autoTpPlayerEnabled then
                        restoreNormalPosture()
                    end
                    if updateTpActionButtonsUI then updateTpActionButtonsUI() end
                end
            end)
            return true
        end
    end

    local function resetCameraSubject()
        pcall(function()
            if spectateProxyPart then spectateProxyPart:Destroy(); spectateProxyPart = nil end
            player.ReplicationFocus = nil
            local cam = workspace.CurrentCamera
            if cam and player.Character then
                local myHum = player.Character:FindFirstChildOfClass("Humanoid")
                if myHum then cam.CameraType = Enum.CameraType.Custom; cam.CameraSubject = myHum end
            end
        end)
    end

    -- KHUNG ĐIỀU KHIỂN TRUNG TÂM TAB 7 (Nút Đóng/Mở 4 Mũi Tên 3D mở Tab Nhỏ chọn Kiểu Di Chuyển & Vị Trí Đứng)
    local tpControlCard = Instance.new("Frame", page7)
    tpControlCard.Size = UDim2.new(0.94, 0, 0, 90); tpControlCard.BackgroundColor3 = Theme.ItemBg
    tpControlCard.LayoutOrder = 1; tpControlCard.ZIndex = 10
    Instance.new("UICorner", tpControlCard).CornerRadius = UDim.new(0, 9)
    local tpCardStroke = Instance.new("UIStroke", tpControlCard); tpCardStroke.Color = Theme.Stroke; tpCardStroke.Thickness = 1
    table.insert(RGBElements, {Type = "Info", Stroke = tpCardStroke})

    -- Hàng 1: Mục tiêu đang chọn + Nút XEM
    local targetHeaderRow = Instance.new("Frame", tpControlCard)
    targetHeaderRow.Size = UDim2.new(1, -12, 0, 30); targetHeaderRow.Position = UDim2.new(0, 6, 0, 4)
    targetHeaderRow.BackgroundColor3 = Color3.fromRGB(16, 18, 26); targetHeaderRow.ZIndex = 10
    Instance.new("UICorner", targetHeaderRow).CornerRadius = UDim.new(0, 7)
    local thrStroke = Instance.new("UIStroke", targetHeaderRow); thrStroke.Color = Theme.Stroke; thrStroke.Thickness = 0.8; thrStroke.Transparency = 0.35

    local selectedAvatarImg = Instance.new("ImageLabel", targetHeaderRow)
    selectedAvatarImg.Size = UDim2.new(0, 22, 0, 22); selectedAvatarImg.Position = UDim2.new(0, 6, 0.5, -11)
    selectedAvatarImg.BackgroundColor3 = Color3.fromRGB(30, 34, 46); selectedAvatarImg.Image = "rbxassetid://0"; selectedAvatarImg.ZIndex = 10
    Instance.new("UICorner", selectedAvatarImg).CornerRadius = UDim.new(1, 0)
    local selAvaStroke = Instance.new("UIStroke", selectedAvatarImg); selAvaStroke.Color = Theme.Brand; selAvaStroke.Thickness = 1.2

    local targetStatusLabel = Instance.new("TextLabel", targetHeaderRow)
    targetStatusLabel.Size = UDim2.new(1, -112, 1, 0); targetStatusLabel.Position = UDim2.new(0, 33, 0, 0)
    targetStatusLabel.BackgroundTransparency = 1; targetStatusLabel.RichText = true
    targetStatusLabel.Text = "🎯 <font color='#C97A86'>Chưa chọn mục tiêu</font>"; targetStatusLabel.TextColor3 = Theme.TextTitle
    targetStatusLabel.Font = Enum.Font.GothamBold; targetStatusLabel.TextSize = 10.5; targetStatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
    targetStatusLabel.TextXAlignment = Enum.TextXAlignment.Left; targetStatusLabel.ZIndex = 10

    local spectateBtn = Instance.new("TextButton", targetHeaderRow)
    spectateBtn.Size = UDim2.new(0, 72, 0, 21); spectateBtn.Position = UDim2.new(1, -76, 0.5, -10.5)
    spectateBtn.BackgroundColor3 = Color3.fromRGB(22, 20, 28); spectateBtn.Text = "👁️ XEM [TẮT]"
    spectateBtn.TextColor3 = Color3.fromRGB(185, 115, 126); spectateBtn.Font = Enum.Font.GothamSemibold; spectateBtn.TextSize = 8.4
    spectateBtn.AutoButtonColor = false; spectateBtn.ZIndex = 10
    Instance.new("UICorner", spectateBtn).CornerRadius = UDim.new(0, 5)
    local spectateStroke = Instance.new("UIStroke", spectateBtn); spectateStroke.Color = Color3.fromRGB(165, 85, 98); spectateStroke.Thickness = 0.9; spectateStroke.Transparency = 0.45

    -- Hàng 2: 2 Nút Mở Tab Nhỏ (Bên trái: Kiểu tiếp cận [TP đến / Bay đến / Chạy đến] | Bên phải: Vị trí đứng [Sau lưng / Trước mặt / Trên đầu / Dưới chân])
    local selectorRow = Instance.new("Frame", tpControlCard)
    selectorRow.Size = UDim2.new(1, -12, 0, 24); selectorRow.Position = UDim2.new(0, 6, 0, 37)
    selectorRow.BackgroundTransparency = 1; selectorRow.ZIndex = 10

    -- Nút 1 (Trái): Mở Tab Nhỏ chọn Kiểu Di Chuyển (TP đến / Bay đến / Chạy đến)
    local tpMethodBtn = Instance.new("TextButton", selectorRow)
    tpMethodBtn.Size = UDim2.new(0.49, 0, 1, 0); tpMethodBtn.Position = UDim2.new(0, 0, 0, 0)
    tpMethodBtn.BackgroundColor3 = Color3.fromRGB(16, 20, 32); tpMethodBtn.Text = ""; tpMethodBtn.AutoButtonColor = false; tpMethodBtn.ZIndex = 11
    Instance.new("UICorner", tpMethodBtn).CornerRadius = UDim.new(0, 7)
    local tpMethodStroke = Instance.new("UIStroke", tpMethodBtn); tpMethodStroke.Color = Theme.Brand; tpMethodStroke.Thickness = 0.95; tpMethodStroke.Transparency = 0.3

    local tpMethodLabel = Instance.new("TextLabel", tpMethodBtn)
    tpMethodLabel.Size = UDim2.new(1, -28, 1, 0); tpMethodLabel.Position = UDim2.new(0, 6, 0, 0)
    tpMethodLabel.BackgroundTransparency = 1; tpMethodLabel.RichText = true
    tpMethodLabel.Font = Enum.Font.GothamSemibold; tpMethodLabel.TextSize = 8.6; tpMethodLabel.TextXAlignment = Enum.TextXAlignment.Left
    tpMethodLabel.TextTruncate = Enum.TextTruncate.AtEnd; tpMethodLabel.ZIndex = 12

    local methodArrowBox, setMethodArrowExpanded = createFourCornerArrowIcon(
        tpMethodBtn, 18, UDim2.new(1, -21, 0.5, -9)
    )

    -- Nút 2 (Phải): Mở Tab Nhỏ chọn Vị Trí Đứng (Sau lưng / Trước mặt / Trên đầu / Dưới chân)
    local tpPosBtn = Instance.new("TextButton", selectorRow)
    tpPosBtn.Size = UDim2.new(0.49, 0, 1, 0); tpPosBtn.Position = UDim2.new(0.51, 0, 0, 0)
    tpPosBtn.BackgroundColor3 = Color3.fromRGB(16, 20, 32); tpPosBtn.Text = ""; tpPosBtn.AutoButtonColor = false; tpPosBtn.ZIndex = 11
    Instance.new("UICorner", tpPosBtn).CornerRadius = UDim.new(0, 7)
    local tpPosStroke = Instance.new("UIStroke", tpPosBtn); tpPosStroke.Color = Theme.Brand; tpPosStroke.Thickness = 0.95; tpPosStroke.Transparency = 0.3

    local tpPosLabel = Instance.new("TextLabel", tpPosBtn)
    tpPosLabel.Size = UDim2.new(1, -28, 1, 0); tpPosLabel.Position = UDim2.new(0, 6, 0, 0)
    tpPosLabel.BackgroundTransparency = 1; tpPosLabel.RichText = true
    tpPosLabel.Font = Enum.Font.GothamSemibold; tpPosLabel.TextSize = 8.6; tpPosLabel.TextXAlignment = Enum.TextXAlignment.Left
    tpPosLabel.TextTruncate = Enum.TextTruncate.AtEnd; tpPosLabel.ZIndex = 12

    local posArrowBox, setPosArrowExpanded = createFourCornerArrowIcon(
        tpPosBtn, 18, UDim2.new(1, -21, 0.5, -9)
    )

    -- TAB NHỎ MỞ RA TRONG TAB TP PLAYER (Sub-Tab Drawer hiển thị danh sách tùy chọn)
    local activeTpSubTabMode = nil -- nil | "method" | "position"
    local tpSubTabDrawer = Instance.new("Frame", page7)
    tpSubTabDrawer.Size = UDim2.new(0.94, 0, 0, 0)
    tpSubTabDrawer.BackgroundColor3 = Color3.fromRGB(13, 16, 26)
    tpSubTabDrawer.LayoutOrder = 2
    tpSubTabDrawer.Visible = false
    tpSubTabDrawer.ClipsDescendants = true
    tpSubTabDrawer.ZIndex = 15
    Instance.new("UICorner", tpSubTabDrawer).CornerRadius = UDim.new(0, 9)
    local tpSubStroke = Instance.new("UIStroke", tpSubTabDrawer)
    tpSubStroke.Color = Color3.fromRGB(65, 215, 255)
    tpSubStroke.Thickness = 1.05
    tpSubStroke.Transparency = 0.15

    local tpSubGridHolder = Instance.new("Frame", tpSubTabDrawer)
    tpSubGridHolder.Size = UDim2.new(1, -12, 1, -12)
    tpSubGridHolder.Position = UDim2.new(0, 6, 0, 6)
    tpSubGridHolder.BackgroundTransparency = 1
    tpSubGridHolder.ZIndex = 16

    local function syncTpSelectorTexts()
        local mItem = TpMoveMethods[State.TpMoveMethodIdx] or TpMoveMethods[1]
        tpMethodLabel.Text = "<font color='#8E9BAE'>Kiểu:</font> <font color='#92C5DA'>" .. mItem.Name .. "</font>"

        local pItem = TpPositions[State.TpPositionIdx] or TpPositions[1]
        tpPosLabel.Text = "<font color='#8E9BAE'>Vị trí:</font> <font color='#C9B27C'>" .. pItem.Upper .. "</font>"

        if updateTpActionButtonsUI then updateTpActionButtonsUI() end
    end

    local function updatePlayerListHeight()
        if not playerListContainer then return end
        local extraH = tpSubTabDrawer.Visible and (tpSubTabDrawer.Size.Y.Offset + 5) or 0
        playerListContainer.Size = UDim2.new(0.94, 0, 1, -(132 + extraH))
    end

    local function openOrToggleTpSubTab(mode)
        if activeTpSubTabMode == mode then
            activeTpSubTabMode = nil
            setMethodArrowExpanded(false)
            setPosArrowExpanded(false)
            tpMethodStroke.Color = Theme.Stroke
            tpPosStroke.Color = Theme.Stroke
            tpSubTabDrawer.Visible = false
            tpSubTabDrawer.Size = UDim2.new(0.94, 0, 0, 0)
            updatePlayerListHeight()
            return
        end

        activeTpSubTabMode = mode
        setMethodArrowExpanded(mode == "method")
        setPosArrowExpanded(mode == "position")
        tpMethodStroke.Color = (mode == "method") and Color3.fromRGB(72, 152, 195) or Theme.Stroke
        tpPosStroke.Color = (mode == "position") and Color3.fromRGB(72, 152, 195) or Theme.Stroke

        for _, ch in ipairs(tpSubGridHolder:GetChildren()) do
            if not ch:IsA("UIGridLayout") then ch:Destroy() end
        end
        local grid = tpSubGridHolder:FindFirstChildOfClass("UIGridLayout") or Instance.new("UIGridLayout", tpSubGridHolder)
        grid.SortOrder = Enum.SortOrder.LayoutOrder

        if mode == "method" then
            grid.CellSize = UDim2.new(0.32, 0, 0, 26)
            grid.CellPadding = UDim2.new(0.02, 0, 0, 4)
            tpSubTabDrawer.Size = UDim2.new(0.94, 0, 0, 38)

            for idx, mInfo in ipairs(TpMoveMethods) do
                local isSel = (State.TpMoveMethodIdx == idx)
                local ob = Instance.new("TextButton", tpSubGridHolder)
                ob.LayoutOrder = idx
                ob.BackgroundColor3 = isSel and Color3.fromRGB(22, 42, 52) or Color3.fromRGB(19, 23, 36)
                ob.Text = mInfo.Name
                ob.TextColor3 = isSel and Color3.fromRGB(132, 198, 186) or Color3.fromRGB(180, 190, 208)
                ob.Font = Enum.Font.GothamSemibold
                ob.TextSize = 8.8
                ob.AutoButtonColor = false
                ob.ZIndex = 17
                Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 6)
                local ost = Instance.new("UIStroke", ob)
                ost.Color = isSel and Color3.fromRGB(68, 158, 148) or Color3.fromRGB(42, 50, 72)
                ost.Thickness = 0.95

                ob.MouseButton1Click:Connect(function()
                    clickAnimate(ob)
                    stopManualApproach()
                    State.TpMoveMethodIdx = idx
                    syncTpSelectorTexts()
                    MakeToast("Kiểu Di Chuyển", "Đã chọn: " .. mInfo.Name, Theme.AccentOn)
                    if State.AutoSave then saveConfig() end
                    openOrToggleTpSubTab(mode)
                end)
            end
        else
            grid.CellSize = UDim2.new(0.488, 0, 0, 25)
            grid.CellPadding = UDim2.new(0.024, 0, 0, 4)
            tpSubTabDrawer.Size = UDim2.new(0.94, 0, 0, 66)

            for idx, pInfo in ipairs(TpPositions) do
                local isSel = (State.TpPositionIdx == idx)
                local ob = Instance.new("TextButton", tpSubGridHolder)
                ob.LayoutOrder = idx
                ob.BackgroundColor3 = isSel and Color3.fromRGB(24, 40, 48) or Color3.fromRGB(19, 23, 36)
                ob.Text = pInfo.Upper
                ob.TextColor3 = isSel and Color3.fromRGB(205, 182, 124) or Color3.fromRGB(180, 190, 208)
                ob.Font = Enum.Font.GothamSemibold
                ob.TextSize = 8.6
                ob.AutoButtonColor = false
                ob.ZIndex = 17
                Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 6)
                local ost = Instance.new("UIStroke", ob)
                ost.Color = isSel and Color3.fromRGB(168, 146, 92) or Color3.fromRGB(42, 50, 72)
                ost.Thickness = 0.95

                ob.MouseButton1Click:Connect(function()
                    clickAnimate(ob)
                    State.TpPositionIdx = idx
                    syncTpSelectorTexts()
                    if not pInfo.IsHorizontal and wasHorizontalTp then restoreNormalPosture() end
                    MakeToast("Vị Trí Đứng", "Đã chọn: " .. pInfo.Upper, Theme.Brand)
                    if State.AutoSave then saveConfig() end
                    openOrToggleTpSubTab(mode)
                end)
            end
        end

        tpSubTabDrawer.Visible = true
        updatePlayerListHeight()
    end

    tpMethodBtn.MouseButton1Click:Connect(function()
        clickAnimate(methodArrowBox)
        openOrToggleTpSubTab("method")
    end)

    tpPosBtn.MouseButton1Click:Connect(function()
        clickAnimate(posArrowBox)
        openOrToggleTpSubTab("position")
    end)

    -- Hàng 3: Khoảng cách đứng (Studs)
    local tpDistContainer = Instance.new("Frame", tpControlCard)
    tpDistContainer.Size = UDim2.new(1, -12, 0, 22); tpDistContainer.Position = UDim2.new(0, 6, 0, 64)
    tpDistContainer.BackgroundTransparency = 1; tpDistContainer.ZIndex = 10

    local tpDistTitle = Instance.new("TextLabel", tpDistContainer)
    tpDistTitle.Size = UDim2.new(0.7, 0, 0, 11); tpDistTitle.Position = UDim2.new(0, 2, 0, 0)
    tpDistTitle.BackgroundTransparency = 1; tpDistTitle.Text = "📏 Khoảng cách đứng (Studs):"
    tpDistTitle.TextColor3 = Theme.TextDim; tpDistTitle.Font = Enum.Font.GothamSemibold; tpDistTitle.TextSize = 9.2; tpDistTitle.TextXAlignment = Enum.TextXAlignment.Left; tpDistTitle.ZIndex = 10

    local tpDistValLabel = Instance.new("TextLabel", tpDistContainer)
    tpDistValLabel.Size = UDim2.new(0.3, -4, 0, 11); tpDistValLabel.Position = UDim2.new(0.7, 0, 0, 0)
    tpDistValLabel.BackgroundTransparency = 1; tpDistValLabel.Text = tostring(State.TpDistance) .. " m"
    tpDistValLabel.TextColor3 = Color3.fromRGB(240, 200, 104); tpDistValLabel.Font = Enum.Font.GothamBold; tpDistValLabel.TextSize = 9.8; tpDistValLabel.TextXAlignment = Enum.TextXAlignment.Right; tpDistValLabel.ZIndex = 10

    local tpDistTrack = Instance.new("Frame", tpDistContainer)
    tpDistTrack.Size = UDim2.new(1, -4, 0, 5); tpDistTrack.Position = UDim2.new(0, 2, 0, 14)
    tpDistTrack.BackgroundColor3 = Color3.fromRGB(14, 17, 26); tpDistTrack.ZIndex = 10
    Instance.new("UICorner", tpDistTrack).CornerRadius = UDim.new(1, 0)

    local initTpPos = math.clamp((State.TpDistance - 1) / 24, 0, 1)
    local tpDistFill = Instance.new("Frame", tpDistTrack)
    tpDistFill.Size = UDim2.new(initTpPos, 0, 1, 0); tpDistFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); tpDistFill.ZIndex = 11
    Instance.new("UICorner", tpDistFill).CornerRadius = UDim.new(1, 0)
    applyCyberSliderFillGrad(tpDistFill, false)

    local tpKnob = Instance.new("Frame", tpDistTrack)
    tpKnob.Size = UDim2.new(0, 10, 0, 10); tpKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    tpKnob.Position = UDim2.new(initTpPos, 0, 0.5, 0); tpKnob.BackgroundColor3 = Color3.fromRGB(240, 248, 255); tpKnob.ZIndex = 12
    Instance.new("UICorner", tpKnob).CornerRadius = UDim.new(1, 0)

    local tpDistDragInput = nil
    local function updateTpDistSlider(input)
        local pos = math.clamp((input.Position.X - tpDistTrack.AbsolutePosition.X) / tpDistTrack.AbsoluteSize.X, 0, 1)
        local value = math.floor(1 + (24 * pos))
        tpDistValLabel.Text = tostring(value) .. " m"
        TweenService:Create(tpDistFill, TweenInfo.new(0.08), {Size = UDim2.new(pos, 0, 1, 0)}):Play()
        TweenService:Create(tpKnob, TweenInfo.new(0.08), {Position = UDim2.new(pos, 0, 0.5, 0)}):Play()
        State.TpDistance = value
        if State.AutoSave then saveConfig() end
    end
    tpDistContainer.InputBegan:Connect(function(input)
        if not tpDistDragInput and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            tpDistDragInput = input; updateTpDistSlider(input)
        end
    end)
    trackConn(UIS.InputChanged:Connect(function(input)
        if isDragUpdateInput(input, tpDistDragInput) then
            updateTpDistSlider(input)
        end
    end))
    trackConn(UIS.InputEnded:Connect(function(input)
        if input == tpDistDragInput then
            tpDistDragInput = nil
        end
    end))

    local function updateTargetLabel()
        if targetTpPlayer and isTargetStillValid(targetTpPlayer) then
            local dName, sName = getTargetInfoText(targetTpPlayer)
            targetStatusLabel.Text = string.format("🎯 <font color='#68C496'>%s</font> <font color='#BFA872'>(%s)</font>", dName, sName)
            selAvaStroke.Color = Color3.fromRGB(86, 194, 139)
            if targetTpPlayer:IsA("Player") then
                task.spawn(function()
                    pcall(function() selectedAvatarImg.Image = Players:GetUserThumbnailAsync(targetTpPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end)
                end)
            else
                selectedAvatarImg.Image = "rbxassetid://0"
            end
        else
            targetStatusLabel.Text = "🎯 <font color='#C97A86'>Chưa chọn mục tiêu</font>"
            selAvaStroke.Color = Color3.fromRGB(185, 115, 126)
            selectedAvatarImg.Image = "rbxassetid://0"
        end
    end

    -- Hàng nút hành động (TP 1 LẦN / BAY ĐẾN / CHẠY ĐẾN + AUTO BÁM THEO)
    -- Nút Bật/Tắt Tự xoay mặt về mục tiêu (Aim / Look At Target) gọn gàng ngay trong Tab TP Player
    local lookAtBtn = Instance.new("TextButton", tpControlCard)
    lookAtBtn.Size = UDim2.new(0, 72, 0, 21); lookAtBtn.Position = UDim2.new(1, -156, 0, 8.5)
    lookAtBtn.BackgroundColor3 = Color3.fromRGB(22, 20, 28); lookAtBtn.Text = "🎯 XOAY [TẮT]"
    lookAtBtn.TextColor3 = Color3.fromRGB(185, 115, 126); lookAtBtn.Font = Enum.Font.GothamSemibold; lookAtBtn.TextSize = 8.0
    lookAtBtn.AutoButtonColor = false; lookAtBtn.ZIndex = 12
    Instance.new("UICorner", lookAtBtn).CornerRadius = UDim.new(0, 5)
    local lookAtStroke = Instance.new("UIStroke", lookAtBtn); lookAtStroke.Color = Color3.fromRGB(165, 85, 98); lookAtStroke.Thickness = 0.9; lookAtStroke.Transparency = 0.45

    -- Thu gọn width của targetStatusLabel để chừa chỗ cho nút XOAY + XEM
    targetStatusLabel.Size = UDim2.new(1, -190, 1, 0)

    local function syncLookAtBtnUI()
        local on = State.LookAtTarget
        lookAtBtn.Text = on and "🎯 XOAY [BẬT]" or "🎯 XOAY [TẮT]"
        lookAtBtn.TextColor3 = on and Color3.fromRGB(115, 198, 158) or Color3.fromRGB(185, 115, 126)
        lookAtBtn.BackgroundColor3 = on and Color3.fromRGB(18, 32, 26) or Color3.fromRGB(22, 20, 28)
        lookAtStroke.Color = on and Color3.fromRGB(70, 165, 115) or Color3.fromRGB(165, 85, 98)
    end
    syncLookAtBtnUI()
    registerSync("LookAtTarget", syncLookAtBtnUI)

    lookAtBtn.MouseButton1Click:Connect(function()
        clickAnimate(lookAtBtn)
        if not targetTpPlayer then MakeToast("⚠️ Chưa chọn ai", "Hãy chọn 1 mục tiêu ở danh sách dưới trước!", Theme.AccentOff); return end
        State.LookAtTarget = not State.LookAtTarget
        fireSync("LookAtTarget", State.LookAtTarget, false)
        MakeToast(
            State.LookAtTarget and "🎯 Tự Xoay Mặt [BẬT]" or "🎯 Tự Xoay Mặt [TẮT]",
            State.LookAtTarget and ("Đang tự động hướng mặt về " .. (select(1, getTargetInfoText(targetTpPlayer)))) or "Đã tắt tự xoay mặt",
            State.LookAtTarget and Theme.AccentOn or Theme.AccentOff
        )
        if State.AutoSave then saveConfig() end
    end)

    local tpActionRow = Instance.new("Frame", page7)
    tpActionRow.Size = UDim2.new(0.94, 0, 0, 26); tpActionRow.BackgroundTransparency = 1; tpActionRow.LayoutOrder = 3

    local tpOnceBtn = Instance.new("TextButton", tpActionRow)
    tpOnceBtn.Size = UDim2.new(0.486, 0, 1, 0); tpOnceBtn.BackgroundColor3 = Color3.fromRGB(19, 24, 34)
    tpOnceBtn.Text = "⚡ TP ĐẾN (1 LẦN)"; tpOnceBtn.TextColor3 = getSoftBrandColor(Theme.Brand); tpOnceBtn.Font = Enum.Font.GothamSemibold; tpOnceBtn.TextSize = 9.0
    tpOnceBtn.AutoButtonColor = false; tpOnceBtn.ZIndex = 10
    Instance.new("UICorner", tpOnceBtn).CornerRadius = UDim.new(0, 6)
    local tpOnceStroke = Instance.new("UIStroke", tpOnceBtn); tpOnceStroke.Color = Theme.Brand; tpOnceStroke.Thickness = 1; tpOnceStroke.Transparency = 0.35
    table.insert(RGBElements, {Type = "Button", Stroke = tpOnceStroke, DefaultColor = Theme.Brand, UseBrand = true})

    local autoTpBtn = Instance.new("TextButton", tpActionRow)
    autoTpBtn.Size = UDim2.new(0.486, 0, 1, 0); autoTpBtn.Position = UDim2.new(0.514, 0, 0, 0)
    autoTpBtn.BackgroundColor3 = Color3.fromRGB(22, 20, 28); autoTpBtn.Text = "🔁 AUTO TP [TẮT]"
    autoTpBtn.TextColor3 = Color3.fromRGB(185, 115, 126); autoTpBtn.Font = Enum.Font.GothamSemibold; autoTpBtn.TextSize = 9.0
    autoTpBtn.AutoButtonColor = false; autoTpBtn.ZIndex = 10
    Instance.new("UICorner", autoTpBtn).CornerRadius = UDim.new(0, 6)
    local autoTpStroke = Instance.new("UIStroke", autoTpBtn); autoTpStroke.Color = Color3.fromRGB(165, 85, 98); autoTpStroke.Thickness = 1; autoTpStroke.Transparency = 0.45
    table.insert(RGBElements, {Type = "Toggle", Stroke = autoTpStroke, State = function() return autoTpPlayerEnabled end})

    updateTpActionButtonsUI = function()
        local mInfo = TpMoveMethods[State.TpMoveMethodIdx] or TpMoveMethods[1]
        if manualApproachActive then
            tpOnceBtn.Text = "⏹ DỪNG " .. string.upper(mInfo.Name)
            tpOnceBtn.TextColor3 = Color3.fromRGB(245, 195, 95)
            tpOnceBtn.BackgroundColor3 = Color3.fromRGB(36, 28, 18)
        else
            tpOnceBtn.Text = mInfo.BtnOnce
            tpOnceBtn.TextColor3 = getSoftBrandColor(Theme.Brand)
            tpOnceBtn.BackgroundColor3 = Color3.fromRGB(19, 24, 34)
        end

        autoTpBtn.Text = mInfo.BtnAuto .. (autoTpPlayerEnabled and " [BẬT]" or " [TẮT]")
        autoTpBtn.TextColor3 = autoTpPlayerEnabled and Color3.fromRGB(86, 194, 139) or Color3.fromRGB(185, 115, 126)
        autoTpBtn.BackgroundColor3 = autoTpPlayerEnabled and Color3.fromRGB(18, 32, 26) or Color3.fromRGB(22, 20, 28)
        if not State.RGB then autoTpStroke.Color = autoTpPlayerEnabled and Color3.fromRGB(70, 165, 115) or Color3.fromRGB(165, 85, 98) end
    end

    registerBrandUpdater(function()
        if updateTpActionButtonsUI then updateTpActionButtonsUI() end
    end)
    syncTpSelectorTexts()

    local function updateSpectateBtnUI()
        spectateBtn.Text = spectatePlayerEnabled and "👁️ XEM [BẬT]" or "👁️ XEM [TẮT]"
        spectateBtn.TextColor3 = spectatePlayerEnabled and Color3.fromRGB(86, 194, 139) or Color3.fromRGB(185, 115, 126)
        spectateBtn.BackgroundColor3 = spectatePlayerEnabled and Color3.fromRGB(18, 32, 26) or Color3.fromRGB(22, 20, 28)
        spectateStroke.Color = spectatePlayerEnabled and Color3.fromRGB(70, 165, 115) or Color3.fromRGB(165, 85, 98)
    end

    tpOnceBtn.MouseButton1Click:Connect(function()
        clickAnimate(tpOnceBtn)
        if not targetTpPlayer then MakeToast("⚠️ Chưa chọn ai", "Hãy bấm chọn 1 người chơi ở danh sách dưới!", Theme.AccentOff); return end
        local wasActive = manualApproachActive
        if teleportToSelectedPlayer(true) then
            if not wasActive then
                local mInfo = TpMoveMethods[State.TpMoveMethodIdx] or TpMoveMethods[1]
                local posName = (TpPositions[State.TpPositionIdx] or TpPositions[1]).Name
                MakeToast(mInfo.Icon .. " " .. mInfo.Name, "Đến " .. (select(1, getTargetInfoText(targetTpPlayer))) .. " (" .. posName .. ")", Theme.Brand)
            end
        else
            MakeToast("Lỗi", "Người chơi chưa tải nhân vật hoặc đã chết!", Theme.AccentOff)
        end
    end)

    autoTpBtn.MouseButton1Click:Connect(function()
        clickAnimate(autoTpBtn)
        if not targetTpPlayer then MakeToast("⚠️ Chưa chọn ai", "Hãy bấm chọn 1 người chơi ở danh sách dưới!", Theme.AccentOff); return end
        stopManualApproach()
        autoTpPlayerEnabled = not autoTpPlayerEnabled
        updateTpActionButtonsUI()
        local mInfo = TpMoveMethods[State.TpMoveMethodIdx] or TpMoveMethods[1]
        if autoTpPlayerEnabled then
            MakeToast("Đã Bật " .. mInfo.BtnAuto, "Đang " .. string.lower(mInfo.Name) .. " bám theo " .. (select(1, getTargetInfoText(targetTpPlayer))), Theme.AccentOn)
        else
            manualApproachTicket = manualApproachTicket + 1
            restoreNormalPosture()
            MakeToast("Đã Tắt " .. mInfo.BtnAuto, "Đã dừng bám theo mục tiêu", Theme.AccentOff)
        end
    end)

    spectateBtn.MouseButton1Click:Connect(function()
        clickAnimate(spectateBtn)
        if not targetTpPlayer then MakeToast("⚠️ Chưa chọn ai", "Hãy bấm chọn 1 người chơi ở danh sách dưới!", Theme.AccentOff); return end
        spectatePlayerEnabled = not spectatePlayerEnabled
        updateSpectateBtnUI()
        if spectatePlayerEnabled then
            MakeToast("Đã Bật Spectate", "Đang xem góc nhìn của " .. (select(1, getTargetInfoText(targetTpPlayer))), Theme.AccentOn)
        else
            resetCameraSubject()
            MakeToast("Đã Tắt Spectate", "Đã trả góc nhìn về nhân vật của bạn", Theme.AccentOff)
        end
    end)

    playerListContainer = Instance.new("Frame", page7)
    playerListContainer.Size = UDim2.new(0.94, 0, 1, -132); playerListContainer.BackgroundColor3 = Color3.fromRGB(20, 22, 31)
    playerListContainer.LayoutOrder = 4; playerListContainer.ZIndex = 10
    Instance.new("UICorner", playerListContainer).CornerRadius = UDim.new(0, 8)
    local listContainerStroke = Instance.new("UIStroke", playerListContainer); listContainerStroke.Color = Theme.Stroke; listContainerStroke.Thickness = 1
    table.insert(RGBElements, {Type = "Info", Stroke = listContainerStroke})

    local searchBar = Instance.new("Frame", playerListContainer)
    searchBar.Size = UDim2.new(1, -8, 0, 22); searchBar.Position = UDim2.new(0, 4, 0, 4)
    searchBar.BackgroundColor3 = Color3.fromRGB(16, 18, 26); searchBar.ZIndex = 11
    Instance.new("UICorner", searchBar).CornerRadius = UDim.new(0, 6)
    local sStroke = Instance.new("UIStroke", searchBar); sStroke.Color = Theme.Brand; sStroke.Thickness = 0.9; sStroke.Transparency = 0.35
    table.insert(RGBElements, {Type = "Button", Stroke = sStroke, DefaultColor = Theme.Brand, UseBrand = true})

    local searchBox = Instance.new("TextBox", searchBar)
    searchBox.Size = UDim2.new(1, -96, 1, 0); searchBox.Position = UDim2.new(0, 8, 0, 0)
    searchBox.BackgroundTransparency = 1; searchBox.PlaceholderText = "🔍 Tìm tên người chơi / bot..."
    searchBox.PlaceholderColor3 = Theme.TextDim; searchBox.Text = ""; searchBox.TextColor3 = Theme.TextTitle
    searchBox.Font = Enum.Font.GothamSemibold; searchBox.TextSize = 9.2; searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.ClearTextOnFocus = false; searchBox.ZIndex = 11

    local botFilterBtn = Instance.new("TextButton", searchBar)
    botFilterBtn.Size = UDim2.new(0, 56, 0, 16); botFilterBtn.Position = UDim2.new(1, -84, 0.5, -8)
    botFilterBtn.BackgroundColor3 = Color3.fromRGB(22, 40, 48); botFilterBtn.Text = "BOT: BẬT"
    botFilterBtn.TextColor3 = Color3.fromRGB(132, 198, 180); botFilterBtn.Font = Enum.Font.GothamSemibold; botFilterBtn.TextSize = 7.4
    botFilterBtn.AutoButtonColor = false; botFilterBtn.ZIndex = 12
    Instance.new("UICorner", botFilterBtn).CornerRadius = UDim.new(0, 4)
    local bfStroke = Instance.new("UIStroke", botFilterBtn); bfStroke.Color = Color3.fromRGB(64, 148, 138); bfStroke.Thickness = 0.8

    local refreshListBtn = Instance.new("TextButton", searchBar)
    refreshListBtn.Size = UDim2.new(0, 22, 0, 16); refreshListBtn.Position = UDim2.new(1, -25, 0.5, -8)
    refreshListBtn.BackgroundColor3 = Color3.fromRGB(22, 28, 44); refreshListBtn.Text = "🔄"
    refreshListBtn.TextColor3 = Color3.fromRGB(168, 196, 220); refreshListBtn.Font = Enum.Font.GothamSemibold; refreshListBtn.TextSize = 8.5
    refreshListBtn.AutoButtonColor = false; refreshListBtn.ZIndex = 12
    Instance.new("UICorner", refreshListBtn).CornerRadius = UDim.new(0, 4)
    local rlStroke = Instance.new("UIStroke", refreshListBtn); rlStroke.Color = Color3.fromRGB(64, 118, 175); rlStroke.Thickness = 0.8

    playerListScroll = Instance.new("ScrollingFrame", playerListContainer)
    playerListScroll.Size = UDim2.new(1, -6, 1, -30); playerListScroll.Position = UDim2.new(0, 3, 0, 28)
    playerListScroll.BackgroundTransparency = 1; playerListScroll.BorderSizePixel = 0
    playerListScroll.ScrollBarThickness = 3; playerListScroll.ScrollBarImageColor3 = Theme.Brand
    playerListScroll.ScrollingDirection = Enum.ScrollingDirection.Y; playerListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    playerListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; playerListScroll.ZIndex = 10

    registerBrandUpdater(function(newBrand)
        if playerListScroll and playerListScroll.Parent then playerListScroll.ScrollBarImageColor3 = newBrand end
    end)

    local playerScrollLayout = Instance.new("UIListLayout", playerListScroll)
    playerScrollLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center; playerScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder; playerScrollLayout.Padding = UDim.new(0, 4)

    local playerScrollPad = Instance.new("UIPadding", playerListScroll)
    playerScrollPad.PaddingTop = UDim.new(0, 2); playerScrollPad.PaddingBottom = UDim.new(0, 6); playerScrollPad.PaddingRight = UDim.new(0, 4)

    local function filterPlayerCards()
        local keyword = string.lower(searchBox.Text:gsub("^%s*(.-)%s*$", "%1"))
        for _, item in ipairs(playerListScroll:GetChildren()) do
            if item.Name == "PaddingFrame" then
                if keyword == "" then
                    item.Visible = true
                else
                    local matched = false
                    for _, desc in ipairs(item:GetDescendants()) do
                        if desc:IsA("TextLabel") and string.find(string.lower(desc.Text), keyword, 1, true) then
                            matched = true; break
                        end
                    end
                    item.Visible = matched
                end
            end
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(filterPlayerCards)

    local function syncBotFilterBtnUI()
        local on = (State.IncludeMatchBots ~= false)
        botFilterBtn.Text = on and "BOT: BẬT" or "BOT: TẮT"
        botFilterBtn.BackgroundColor3 = on and Color3.fromRGB(22, 40, 48) or Color3.fromRGB(22, 24, 34)
        botFilterBtn.TextColor3 = on and Color3.fromRGB(132, 198, 180) or Color3.fromRGB(132, 142, 162)
        bfStroke.Color = on and Color3.fromRGB(64, 148, 138) or Color3.fromRGB(52, 58, 76)
    end
    syncBotFilterBtnUI()

    local function refreshPlayerSelectionVisuals()
        for keyObj, ref in pairs(playerCardRefs) do
            if ref and ref.Btn and ref.Btn.Parent then
                local isSelected = (targetTpPlayer == keyObj)
                ref.Btn.BackgroundColor3 = isSelected and Theme.ItemActive or Theme.ItemBg
                if not State.RGB then
                    ref.Stroke.Color = isSelected and Theme.AccentOn or Theme.Stroke
                    ref.AvaStroke.Color = isSelected and Theme.AccentOn or (ref.IsPlayer and Theme.Brand or Color3.fromRGB(195, 162, 88))
                end
                ref.NameLabel.Text = (isSelected and "✅ " or "") .. ref.DisplayName
                ref.NameLabel.TextColor3 = isSelected and Color3.fromRGB(125, 202, 164) or (ref.IsPlayer and Color3.fromRGB(198, 208, 224) or Color3.fromRGB(210, 186, 128))
            end
        end
    end

    local lastRosterSignature = ""
    local function buildRosterSignature(targets)
        local parts = {}
        for _, t in ipairs(targets) do
            table.insert(parts, (t.IsPlayer and "P:" or "B:") .. tostring(t.DisplayName) .. ":" .. tostring(t.Key))
        end
        return table.concat(parts, "|")
    end

    local function updatePlayerList(forceRebuild)
        local targets = getAllMatchTargets(State.IncludeMatchBots ~= false)
        local sig = buildRosterSignature(targets)
        if not forceRebuild and sig == lastRosterSignature then
            return
        end
        lastRosterSignature = sig

        local savedCanvasPos = playerListScroll.CanvasPosition
        playerDistLabels = {}
        playerCardRefs = {}
        for _, child in pairs(playerListScroll:GetChildren()) do
            if child.Name == "PaddingFrame" then child:Destroy() end
        end
        cleanRGBElements()

        for _, t in ipairs(targets) do
            local keyObj = t.Key
            local isSelected = (targetTpPlayer == keyObj)
            local pFrame = Instance.new("Frame", playerListScroll)
            pFrame.Name = "PaddingFrame"; pFrame.Size = UDim2.new(1, -2, 0, 32); pFrame.BackgroundTransparency = 1; pFrame.ZIndex = 10

            local btn = Instance.new("TextButton", pFrame)
            btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundColor3 = isSelected and Theme.ItemActive or Theme.ItemBg
            btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 10
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

            local stroke = Instance.new("UIStroke", btn); stroke.Color = isSelected and Theme.AccentOn or Theme.Stroke; stroke.Thickness = 1
            table.insert(RGBElements, {Type = "Info", Stroke = stroke})

            local targetAvatar = Instance.new("ImageLabel", btn)
            targetAvatar.Size = UDim2.new(0, 22, 0, 22); targetAvatar.Position = UDim2.new(0, 6, 0.5, -11)
            targetAvatar.BackgroundColor3 = t.IsPlayer and Color3.fromRGB(30, 34, 46) or Color3.fromRGB(40, 34, 24); targetAvatar.ZIndex = 11
            Instance.new("UICorner", targetAvatar).CornerRadius = UDim.new(1, 0)

            local targetStroke = Instance.new("UIStroke", targetAvatar)
            targetStroke.Color = isSelected and Theme.AccentOn or (t.IsPlayer and Theme.Brand or Color3.fromRGB(195, 162, 88)); targetStroke.Thickness = 1
            targetStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            table.insert(RGBElements, {Type = "Info", Stroke = targetStroke})

            if not t.IsPlayer then
                local botIcon = Instance.new("TextLabel", targetAvatar)
                botIcon.Size = UDim2.new(1, 0, 1, 0); botIcon.BackgroundTransparency = 1
                botIcon.Text = "🤖"; botIcon.TextSize = 11; botIcon.ZIndex = 12
            end

            local nLabel = Instance.new("TextLabel", btn)
            nLabel.Size = UDim2.new(1, -110, 0, 14); nLabel.Position = UDim2.new(0, 34, 0, 3)
            nLabel.BackgroundTransparency = 1; nLabel.Text = (isSelected and "✅ " or "") .. t.DisplayName
            nLabel.TextColor3 = isSelected and Color3.fromRGB(125, 202, 164) or (t.IsPlayer and Color3.fromRGB(198, 208, 224) or Color3.fromRGB(210, 186, 128))
            nLabel.Font = Enum.Font.GothamSemibold; nLabel.TextSize = 9.8
            nLabel.TextTruncate = Enum.TextTruncate.AtEnd; nLabel.TextXAlignment = Enum.TextXAlignment.Left; nLabel.ZIndex = 11

            local subLabel = Instance.new("TextLabel", btn)
            subLabel.Size = UDim2.new(1, -110, 0, 12); subLabel.Position = UDim2.new(0, 34, 0, 16)
            subLabel.BackgroundTransparency = 1; subLabel.Text = t.SubName
            subLabel.TextColor3 = t.IsPlayer and Theme.TextDim or Color3.fromRGB(185, 158, 98); subLabel.Font = Enum.Font.GothamMedium; subLabel.TextSize = 8.2
            subLabel.TextTruncate = Enum.TextTruncate.AtEnd; subLabel.TextXAlignment = Enum.TextXAlignment.Left; subLabel.ZIndex = 11

            local distPill = Instance.new("TextLabel", btn)
            distPill.Size = UDim2.new(0, 68, 0, 18); distPill.Position = UDim2.new(1, -74, 0.5, -9)
            distPill.BackgroundColor3 = Color3.fromRGB(18, 20, 29); distPill.RichText = true; distPill.Text = "-- m"
            distPill.TextColor3 = Color3.fromRGB(132, 186, 215); distPill.Font = Enum.Font.GothamSemibold; distPill.TextSize = 8.2; distPill.ZIndex = 11
            Instance.new("UICorner", distPill).CornerRadius = UDim.new(0, 5)
            playerDistLabels[keyObj] = distPill
            playerCardRefs[keyObj] = {Btn = btn, Stroke = stroke, AvaStroke = targetStroke, NameLabel = nLabel, DisplayName = t.DisplayName, IsPlayer = t.IsPlayer}

            if t.IsPlayer and t.UserId then
                task.spawn(function()
                    pcall(function() targetAvatar.Image = Players:GetUserThumbnailAsync(t.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420) end)
                end)
            end

            btn.MouseButton1Click:Connect(function()
                clickAnimate(btn)
                targetTpPlayer = keyObj
                updateTargetLabel()
                refreshPlayerSelectionVisuals()
                MakeToast("Đã chọn mục tiêu", t.DisplayName .. " (" .. t.SubName .. ")", Theme.AccentOn)
            end)
        end

        filterPlayerCards()
        task.defer(function()
            if playerListScroll and playerListScroll.Parent then
                playerListScroll.CanvasPosition = savedCanvasPos
            end
        end)
    end
    updatePlayerList(true)

    botFilterBtn.MouseButton1Click:Connect(function()
        clickAnimate(botFilterBtn)
        State.IncludeMatchBots = not (State.IncludeMatchBots ~= false)
        syncBotFilterBtnUI()
        updatePlayerList(true)
        MakeToast("Lọc Bot / AI Map Phụ", State.IncludeMatchBots and "Đang hiển thị cả Người chơi + Bot thay thế!" or "Chỉ hiển thị Người chơi thật", Theme.Brand)
        if State.AutoSave then saveConfig() end
    end)

    refreshListBtn.MouseButton1Click:Connect(function()
        clickAnimate(refreshListBtn)
        updatePlayerList(true)
        MakeToast("🔄 Đã Làm Mới", "Đã quét lại toàn bộ người chơi & bot trong map!", Theme.Brand)
    end)

    -- Vòng lặp tự động đồng bộ danh sách người chơi & bot mới vào map phụ (tránh mất danh sách khi chuyển ván / có người thay thế)
    task.spawn(function()
        local syncCounter = 0
        while ScriptActive and task.wait(0.5) do
            syncCounter = syncCounter + 1
            -- Kiểm tra nếu mục tiêu hiện tại đã thoát/biến mất
            if targetTpPlayer and not isTargetStillValid(targetTpPlayer) then
                local oldName = select(1, getTargetInfoText(targetTpPlayer))
                stopManualApproach()
                targetTpPlayer = nil
                if autoTpPlayerEnabled then autoTpPlayerEnabled = false; restoreNormalPosture() end
                if spectatePlayerEnabled then spectatePlayerEnabled = false; resetCameraSubject(); updateSpectateBtnUI() end
                updateTargetLabel(); updateTpActionButtonsUI()
                MakeToast("Mục tiêu đã rời trận", oldName .. " không còn trong bản đồ!", Theme.AccentOff)
                updatePlayerList(true)
            end

            -- Tự quét lại danh sách mỗi 1.5 giây để bắt ngay người chơi mới vào map phụ hoặc bot thay thế
            if syncCounter % 3 == 0 then
                updatePlayerList(false)
            end

            if opened and page7.Visible then
                local myRoot = getUniversalRoot(player.Character)
                for keyObj, lbl in pairs(playerDistLabels) do
                    if lbl and lbl.Parent then
                        local tChar = resolveTargetCharacter(keyObj)
                        local tCF = tChar and getCharacterCFrame(tChar)
                        local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
                        local hpPct = (tHum and tHum.MaxHealth > 0) and math.floor((tHum.Health / tHum.MaxHealth) * 100) or nil
                        if myRoot and tCF then
                            local d = math.floor((myRoot.Position - tCF.Position).Magnitude)
                            if hpPct then
                                local hpCol = hpPct > 50 and "#68C496" or (hpPct > 20 and "#CCA862" or "#CC6E7A")
                                lbl.Text = string.format("%dm • <font color='%s'>%d%%</font>", d, hpCol, hpPct)
                            else
                                lbl.Text = tostring(d) .. " m"
                            end
                        else
                            lbl.Text = "-- m"
                        end
                    end
                end
            end
        end
    end)

    trackConn(Players.PlayerAdded:Connect(function(newP)
        task.wait(0.4)
        updatePlayerList(true)
        -- Khi nhân vật của người chơi mới vừa spawn trong map phụ, cập nhật lại ngay
        trackConn(newP.CharacterAdded:Connect(function()
            task.wait(0.3)
            updatePlayerList(false)
        end))
    end))

    trackConn(Players.PlayerRemoving:Connect(function(leavingPlayer)
        if leavingPlayer == targetTpPlayer then
            stopManualApproach()
            targetTpPlayer = nil
            if autoTpPlayerEnabled then autoTpPlayerEnabled = false; restoreNormalPosture() end
            if spectatePlayerEnabled then spectatePlayerEnabled = false; resetCameraSubject(); updateSpectateBtnUI() end
            updateTargetLabel(); updateTpActionButtonsUI()
            MakeToast("Mục tiêu đã thoát", leavingPlayer.DisplayName .. " đã rời khỏi server!", Theme.AccentOff)
        end
        task.delay(0.25, function()
            if ScriptActive then updatePlayerList(true) end
        end)
    end))
end

-- ============================================================================
-- [PHẦN 12] TAB 8: AUTO SKILL (BÀN PHÍM CƠ 3D 4 CỘT, COMBO/BURST & HOLD CHIÊU)
-- ============================================================================
do
    local SkillLetterDefs = {
        {Key = "Z", Var = "AutoSkillZ", Code = Enum.KeyCode.Z},
        {Key = "X", Var = "AutoSkillX", Code = Enum.KeyCode.X},
        {Key = "C", Var = "AutoSkillC", Code = Enum.KeyCode.C},
        {Key = "V", Var = "AutoSkillV", Code = Enum.KeyCode.V},
        {Key = "E", Var = "AutoSkillE", Code = Enum.KeyCode.E},
        {Key = "F", Var = "AutoSkillF", Code = Enum.KeyCode.F},
        {Key = "Q", Var = "AutoSkillQ", Code = Enum.KeyCode.Q},
        {Key = "R", Var = "AutoSkillR", Code = Enum.KeyCode.R},
        {Key = "G", Var = "AutoSkillG", Code = Enum.KeyCode.G},
        {Key = "T", Var = "AutoSkillT", Code = Enum.KeyCode.T},
        {Key = "Y", Var = "AutoSkillY", Code = Enum.KeyCode.Y},
        {Key = "B", Var = "AutoSkillB", Code = Enum.KeyCode.B}
    }

    local SkillNumberDefs = {
        {Key = "1", Var = "AutoSkill1", Code = Enum.KeyCode.One, Slot = 1},
        {Key = "2", Var = "AutoSkill2", Code = Enum.KeyCode.Two, Slot = 2},
        {Key = "3", Var = "AutoSkill3", Code = Enum.KeyCode.Three, Slot = 3},
        {Key = "4", Var = "AutoSkill4", Code = Enum.KeyCode.Four, Slot = 4},
        {Key = "5", Var = "AutoSkill5", Code = Enum.KeyCode.Five, Slot = 5},
        {Key = "6", Var = "AutoSkill6", Code = Enum.KeyCode.Six, Slot = 6},
        {Key = "7", Var = "AutoSkill7", Code = Enum.KeyCode.Seven, Slot = 7},
        {Key = "8", Var = "AutoSkill8", Code = Enum.KeyCode.Eight, Slot = 8}
    }

    local AllSkillDefs = {}
    for _, d in ipairs(SkillLetterDefs) do table.insert(AllSkillDefs, d) end
    for _, d in ipairs(SkillNumberDefs) do table.insert(AllSkillDefs, d) end

    local SkillSpamModes = {
        {Name = "Tuần tự (Combo)", Desc = "Nhấn lần lượt từng phím mượt mà"},
        {Name = "Đồng loạt (Xả chiêu)", Desc = "Nhấn tất cả phím đang bật cùng lúc"}
    }
    if not SkillSpamModes[State.AutoSkillModeIdx] then State.AutoSkillModeIdx = 1 end

    local SkillHoldPresets = {
        {Name = "Nhấn nhả (0.03s)", Hold = 0.03},
        {Name = "Giữ nhẹ (0.15s)", Hold = 0.15},
        {Name = "Giữ vừa (0.35s)", Hold = 0.35},
        {Name = "Giữ lâu (0.65s)", Hold = 0.65}
    }
    if not SkillHoldPresets[State.AutoSkillHoldIdx] then State.AutoSkillHoldIdx = 1 end

    local KeyPulseCallbacks = {}
    local updateDashboardSummary

    -- 1. KHUNG TRUNG TÂM ĐIỀU KHIỂN AUTO SKILL (MASTER SWITCH + TRẠNG THÁI + 3 NÚT NHANH)
    do
        local dashCard = Instance.new("Frame", page8)
        dashCard.Size = UDim2.new(0.94, 0, 0, 82)
        dashCard.BackgroundColor3 = Theme.ItemBg
        dashCard.ZIndex = 10
        Instance.new("UICorner", dashCard).CornerRadius = UDim.new(0, 10)
        local dashStroke = Instance.new("UIStroke", dashCard)
        dashStroke.Color = Theme.Stroke; dashStroke.Thickness = 1
        table.insert(RGBElements, {Type = "Info", Stroke = dashStroke})

        -- Nút Tổng Bật/Tắt Auto Skill (giữ nguyên danh sách phím đã chọn khi tạm dừng)
        local masterBtn = Instance.new("TextButton", dashCard)
        masterBtn.Size = UDim2.new(0, 118, 0, 24)
        masterBtn.Position = UDim2.new(0, 8, 0, 7)
        masterBtn.AutoButtonColor = false
        masterBtn.Font = Enum.Font.GothamBold
        masterBtn.TextSize = 8.6
        masterBtn.ZIndex = 12
        Instance.new("UICorner", masterBtn).CornerRadius = UDim.new(0, 7)
        local masterStroke = Instance.new("UIStroke", masterBtn)
        masterStroke.Thickness = 1.1

        local statusSummaryLbl = Instance.new("TextLabel", dashCard)
        statusSummaryLbl.Size = UDim2.new(1, -138, 0, 24)
        statusSummaryLbl.Position = UDim2.new(0, 132, 0, 7)
        statusSummaryLbl.BackgroundTransparency = 1
        statusSummaryLbl.RichText = true
        statusSummaryLbl.Font = Enum.Font.GothamSemibold
        statusSummaryLbl.TextSize = 8.4
        statusSummaryLbl.TextXAlignment = Enum.TextXAlignment.Left
        statusSummaryLbl.TextTruncate = Enum.TextTruncate.AtEnd
        statusSummaryLbl.ZIndex = 11

        local subInfoLbl = Instance.new("TextLabel", dashCard)
        subInfoLbl.Size = UDim2.new(1, -16, 0, 14)
        subInfoLbl.Position = UDim2.new(0, 8, 0, 33)
        subInfoLbl.BackgroundTransparency = 1
        subInfoLbl.RichText = true
        subInfoLbl.Font = Enum.Font.GothamMedium
        subInfoLbl.TextSize = 7.8
        subInfoLbl.TextColor3 = Theme.TextDim
        subInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
        subInfoLbl.ZIndex = 11

        updateDashboardSummary = function()
            local activeKeys = {}
            for _, d in ipairs(AllSkillDefs) do
                if State[d.Var] then
                    table.insert(activeKeys, d.Key)
                end
            end

            local masterOn = (State.AutoSkillMaster ~= false)
            if masterOn then
                masterBtn.BackgroundColor3 = Color3.fromRGB(20, 52, 44)
                masterBtn.TextColor3 = Color3.fromRGB(115, 245, 185)
                masterBtn.Text = "⚡ AUTO SKILL: BẬT"
                masterStroke.Color = Color3.fromRGB(58, 195, 138)
            else
                masterBtn.BackgroundColor3 = Color3.fromRGB(44, 22, 28)
                masterBtn.TextColor3 = Color3.fromRGB(240, 125, 140)
                masterBtn.Text = "⏸ AUTO SKILL: TẠM DỪNG"
                masterStroke.Color = Color3.fromRGB(185, 72, 88)
            end

            if #activeKeys > 0 then
                local joined = table.concat(activeKeys, " • ")
                statusSummaryLbl.Text = string.format(
                    "<font color='#9AA8C2'>Đang chọn (%d):</font> <font color='#68E8FF'>[ %s ]</font>",
                    #activeKeys, joined
                )
            else
                statusSummaryLbl.Text = "<font color='#8E9AB2'>Chưa chọn phím nào (Chạm phím bên dưới để bật)</font>"
            end

            local modeObj = SkillSpamModes[State.AutoSkillModeIdx] or SkillSpamModes[1]
            local holdObj = SkillHoldPresets[State.AutoSkillHoldIdx] or SkillHoldPresets[1]
            local delaySec = string.format("%.1fs", (tonumber(State.AutoSkillDelay) or 5) * 0.1)
            subInfoLbl.Text = string.format(
                "<font color='#7E8CA8'>Chế độ:</font> <font color='#C8D6F0'>%s</font>  •  <font color='#7E8CA8'>Giữ phím:</font> <font color='#C8D6F0'>%s</font>  •  <font color='#7E8CA8'>Chu kỳ:</font> <font color='#72E5B2'>%s</font>",
                modeObj.Name, holdObj.Name, delaySec
            )
        end

        masterBtn.MouseButton1Click:Connect(function()
            clickAnimate(masterBtn)
            State.AutoSkillMaster = not (State.AutoSkillMaster ~= false)
            updateDashboardSummary()
            MakeToast(
                State.AutoSkillMaster and "⚡ Đã Bật Auto Skill" or "⏸ Đã Tạm Dừng Auto Skill",
                State.AutoSkillMaster and "Đang tiếp tục tung chuỗi phím đã chọn!" or "Đã tạm dừng (vẫn giữ nguyên các phím đã chọn)",
                State.AutoSkillMaster and Theme.AccentOn or Theme.AccentOff
            )
            if State.AutoSave then saveConfig() end
        end)

        -- Hàng 3 nút thao tác nhanh dịu mắt, viền mảnh sang trọng
        local quickRow = Instance.new("Frame", dashCard)
        quickRow.Size = UDim2.new(1, -16, 0, 24)
        quickRow.Position = UDim2.new(0, 8, 0, 51)
        quickRow.BackgroundTransparency = 1
        quickRow.ZIndex = 11

        local function makeQuickActionBtn(idx, total, txt, bgCol, txtCol, borderCol, onClick)
            local b = Instance.new("TextButton", quickRow)
            b.Size = UDim2.new((1 / total) - 0.014, 0, 1, 0)
            b.Position = UDim2.new((idx - 1) / total + (idx > 1 and 0.007 or 0), 0, 0, 0)
            b.BackgroundColor3 = bgCol
            b.Text = txt
            b.TextColor3 = txtCol
            b.Font = Enum.Font.GothamSemibold
            b.TextSize = 8.2
            b.AutoButtonColor = false
            b.ZIndex = 12
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            local st = Instance.new("UIStroke", b)
            st.Color = borderCol; st.Thickness = 0.9; st.Transparency = 0.25
            b.MouseButton1Click:Connect(function()
                clickAnimate(b)
                onClick()
            end)
            return b
        end

        makeQuickActionBtn(
            1, 3, "⚡ Bật Phím Chữ",
            Color3.fromRGB(18, 36, 56), Color3.fromRGB(115, 215, 255), Color3.fromRGB(58, 145, 215),
            function()
                State.AutoSkillMaster = true
                for _, d in ipairs(SkillLetterDefs) do
                    State[d.Var] = true
                    fireSync(d.Var, true, false)
                end
                updateDashboardSummary()
                MakeToast("⚡ Đã Bật Phím Chữ", "Đã kích hoạt toàn bộ 12 phím kỹ năng chữ!", Theme.Brand)
                if State.AutoSave then saveConfig() end
            end
        )

        makeQuickActionBtn(
            2, 3, "🔢 Bật Phím Số",
            Color3.fromRGB(28, 24, 54), Color3.fromRGB(195, 155, 255), Color3.fromRGB(132, 88, 215),
            function()
                State.AutoSkillMaster = true
                for _, d in ipairs(SkillNumberDefs) do
                    State[d.Var] = true
                    fireSync(d.Var, true, false)
                end
                updateDashboardSummary()
                MakeToast("🔢 Đã Bật Phím Số", "Đã kích hoạt toàn bộ 8 phím ô số (1 - 8)!", Theme.Brand)
                if State.AutoSave then saveConfig() end
            end
        )

        makeQuickActionBtn(
            3, 3, "🛑 Tắt Hết Phím",
            Color3.fromRGB(42, 20, 28), Color3.fromRGB(235, 130, 145), Color3.fromRGB(175, 68, 86),
            function()
                for _, d in ipairs(AllSkillDefs) do
                    State[d.Var] = false
                    fireSync(d.Var, false, false)
                end
                updateDashboardSummary()
                MakeToast("🛑 Đã Tắt Tất Cả", "Đã tắt toàn bộ phím kỹ năng và phím số!", Theme.AccentOff)
                if State.AutoSave then saveConfig() end
            end
        )
    end

    -- 2. HÀM DỰNG LƯỚI BÀN PHÍM CƠ 3D CYBER-NEON (4 CỘT GỌN ĐẸP + ĐÈN LED XUNG NHỊP)
    local function create3DKeycapGrid(parent, keysList, accentMode)
        local cols = 4
        local rows = math.ceil(#keysList / cols)
        local gridContainer = Instance.new("Frame", parent)
        gridContainer.Size = UDim2.new(0.94, 0, 0, rows * 34 + (rows - 1) * 5)
        gridContainer.BackgroundTransparency = 1
        gridContainer.ZIndex = 10

        local grid = Instance.new("UIGridLayout", gridContainer)
        grid.CellSize = UDim2.new(0.236, 0, 0, 34)
        grid.CellPadding = UDim2.new(0.018, 0, 0, 5)
        grid.SortOrder = Enum.SortOrder.LayoutOrder

        for idx, item in ipairs(keysList) do
            -- Đế Keycap 3D (Outer Bevel)
            local cell = Instance.new("TextButton", gridContainer)
            cell.LayoutOrder = idx
            cell.Text = ""
            cell.AutoButtonColor = false
            cell.BackgroundColor3 = Color3.fromRGB(14, 17, 26)
            cell.ZIndex = 10
            Instance.new("UICorner", cell).CornerRadius = UDim.new(0, 8)
            local cStroke = Instance.new("UIStroke", cell)
            cStroke.Thickness = 1.1

            -- Mặt trên Keycap 3D (Inner Keycap Cap)
            local capTop = Instance.new("Frame", cell)
            capTop.Size = UDim2.new(1, -4, 1, -6)
            capTop.Position = UDim2.new(0, 2, 0, 2)
            capTop.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
            capTop.BorderSizePixel = 0
            capTop.ZIndex = 11
            Instance.new("UICorner", capTop).CornerRadius = UDim.new(0, 6)

            -- Hộp huy hiệu ký tự phím bên trái
            local keyBadge = Instance.new("Frame", capTop)
            keyBadge.Size = UDim2.new(0, 22, 0, 20)
            keyBadge.Position = UDim2.new(0, 4, 0.5, -10)
            keyBadge.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
            keyBadge.BorderSizePixel = 0
            keyBadge.ZIndex = 12
            Instance.new("UICorner", keyBadge).CornerRadius = UDim.new(0, 5)
            local kbStroke = Instance.new("UIStroke", keyBadge)
            kbStroke.Thickness = 0.9

            local keyChar = Instance.new("TextLabel", keyBadge)
            keyChar.Size = UDim2.new(1, 0, 1, 0)
            keyChar.BackgroundTransparency = 1
            keyChar.Text = item.Key
            keyChar.Font = Enum.Font.GothamBlack
            keyChar.TextSize = 10.5
            keyChar.ZIndex = 13

            -- Nhãn trạng thái ON / OFF bên phải
            local stateTxt = Instance.new("TextLabel", capTop)
            stateTxt.Size = UDim2.new(1, -30, 0, 14)
            stateTxt.Position = UDim2.new(0, 28, 0, 3)
            stateTxt.BackgroundTransparency = 1
            stateTxt.Font = Enum.Font.GothamBold
            stateTxt.TextSize = 8.0
            stateTxt.TextXAlignment = Enum.TextXAlignment.Center
            stateTxt.ZIndex = 12

            -- Thanh đèn LED Neon dưới chân Keycap
            local ledBar = Instance.new("Frame", capTop)
            ledBar.Size = UDim2.new(1, -34, 0, 3)
            ledBar.Position = UDim2.new(0, 30, 1, -6)
            ledBar.BorderSizePixel = 0
            ledBar.ZIndex = 12
            Instance.new("UICorner", ledBar).CornerRadius = UDim.new(1, 0)

            local activeMainCol = (accentMode == "number")
                and Color3.fromRGB(175, 118, 255)
                or Color3.fromRGB(68, 228, 255)
            local activeBgCol = (accentMode == "number")
                and Color3.fromRGB(28, 22, 48)
                or Color3.fromRGB(18, 36, 52)

            local function syncKeyVisual(isOn, instant)
                local tInfo = TweenInfo.new(instant and 0 or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                TweenService:Create(capTop, tInfo, {
                    BackgroundColor3 = isOn and activeBgCol or Color3.fromRGB(21, 25, 38)
                }):Play()
                TweenService:Create(keyBadge, tInfo, {
                    BackgroundColor3 = isOn and Color3.fromRGB(12, 22, 36) or Color3.fromRGB(14, 17, 26)
                }):Play()
                TweenService:Create(keyChar, tInfo, {
                    TextColor3 = isOn and activeMainCol or Color3.fromRGB(165, 178, 204)
                }):Play()
                TweenService:Create(kbStroke, tInfo, {
                    Color = isOn and activeMainCol or Color3.fromRGB(45, 54, 76)
                }):Play()
                stateTxt.Text = isOn and "BẬT" or "TẮT"
                TweenService:Create(stateTxt, tInfo, {
                    TextColor3 = isOn and Color3.fromRGB(105, 245, 185) or Color3.fromRGB(108, 118, 142)
                }):Play()
                TweenService:Create(ledBar, tInfo, {
                    BackgroundColor3 = isOn and Color3.fromRGB(72, 242, 178) or Color3.fromRGB(36, 42, 58)
                }):Play()
                if not State.RGB then
                    TweenService:Create(cStroke, tInfo, {
                        Color = isOn and activeMainCol or Theme.Stroke
                    }):Play()
                end
                if updateDashboardSummary then updateDashboardSummary() end
            end

            -- Hiệu ứng nháy đèn LED trên Keycap mỗi khi phím vừa được kích hoạt
            KeyPulseCallbacks[item.Var] = function()
                if not page8.Visible or not State[item.Var] then return end
                ledBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                keyChar.TextColor3 = Color3.fromRGB(255, 255, 255)
                TweenService:Create(ledBar, TweenInfo.new(0.22), {
                    BackgroundColor3 = Color3.fromRGB(72, 242, 178)
                }):Play()
                TweenService:Create(keyChar, TweenInfo.new(0.22), {
                    TextColor3 = activeMainCol
                }):Play()
            end

            syncKeyVisual(State[item.Var] and true or false, true)
            registerSync(item.Var, syncKeyVisual)
            table.insert(RGBElements, {Type = "Toggle", Stroke = cStroke, State = function() return State[item.Var] end})

            cell.MouseButton1Click:Connect(function()
                clickAnimate(cell)
                State[item.Var] = not State[item.Var]
                local nowOn = State[item.Var]
                fireSync(item.Var, nowOn, false)
                MakeToast(
                    nowOn and ("⚡ Bật Phím [" .. item.Key .. "]") or ("🛑 Tắt Phím [" .. item.Key .. "]"),
                    nowOn and ("Đã thêm phím [" .. item.Key .. "] vào chuỗi Auto Skill") or ("Đã ngắt phím [" .. item.Key .. "]"),
                    nowOn and Theme.AccentOn or Theme.AccentOff
                )
                if State.AutoSave then saveConfig() end
            end)
        end
    end

    createDivider(page8, "BÀN PHÍM KỸ NĂNG CHỮ (12 PHÍM • 4 CỘT)")
    create3DKeycapGrid(page8, SkillLetterDefs, "letter")

    createDivider(page8, "BÀN PHÍM Ô TRANG BỊ SỐ (1 - 8 • 4 CỘT)")
    create3DKeycapGrid(page8, SkillNumberDefs, "number")

    createDivider(page8, "CẤU HÌNH ĐÁNH THƯỜNG & NHỊP TUNG CHIÊU")
    createToggle(page8, "🖱️ Auto Click Vũ Khí (Đánh thường Mobile/PC)", "AutoClick")
    createToggle(page8, "🗡️ Tự Cầm Vũ Khí Trong Balo Theo Phím Số (Mobile)", "AutoEquipNumberTools")
    createToggle(page8, "💬 Tự Tạm Dừng Khi Đang Mở Khung Chat", "AutoSkillPauseOnChat")

    createCycleBtn(page8, "🔄 Kiểu tung chiêu:", SkillSpamModes, "AutoSkillModeIdx", function()
        if updateDashboardSummary then updateDashboardSummary() end
    end)
    createCycleBtn(page8, "⏳ Thời gian giữ phím (Hold):", SkillHoldPresets, "AutoSkillHoldIdx", function()
        if updateDashboardSummary then updateDashboardSummary() end
    end)
    createSlider(page8, "⏱️ Chu kỳ lặp chiêu (x0.1 giây)", 1, 50, "AutoSkillDelay", function()
        if updateDashboardSummary then updateDashboardSummary() end
    end)

    updateDashboardSummary()

    -- Hàm hỗ trợ tự cầm vũ khí theo vị trí ô số từ Backpack/Character trên Mobile
    local function tryEquipToolSlot(slotIdx)
        if not State.AutoEquipNumberTools then return end
        pcall(function()
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local bp = player:FindFirstChildOfClass("Backpack")
            if not char or not hum or not bp then return end

            local allTools = {}
            for _, item in ipairs(char:GetChildren()) do
                if item:IsA("Tool") then table.insert(allTools, item) end
            end
            for _, item in ipairs(bp:GetChildren()) do
                if item:IsA("Tool") then table.insert(allTools, item) end
            end
            local chosenTool = allTools[slotIdx]
            if chosenTool and chosenTool.Parent == bp then
                hum:EquipTool(chosenTool)
            end
        end)
    end

    local function triggerSingleSkillDef(def, holdTime)
        if KeyPulseCallbacks[def.Var] then
            pcall(KeyPulseCallbacks[def.Var])
        end
        if def.Slot and State.AutoEquipNumberTools then
            tryEquipToolSlot(def.Slot)
        end
        pcall(function()
            Vim:SendKeyEvent(true, def.Code, false, game)
            task.wait(holdTime)
            Vim:SendKeyEvent(false, def.Code, false, game)
        end)
        if State.AutoClick then
            pcall(function()
                local char = player.Character
                local tool = char and char:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end)
        end
    end

    task.spawn(function()
        while ScriptActive do
            local waitTime = math.clamp((tonumber(State.AutoSkillDelay) or 5) * 0.1, 0.1, 5)
            task.wait(waitTime)

            local isChatting = (State.AutoSkillPauseOnChat ~= false) and (UIS:GetFocusedTextBox() ~= nil)
            if (State.AutoSkillMaster ~= false) and not isChatting then
                local activeDefs = {}
                for _, def in ipairs(AllSkillDefs) do
                    if State[def.Var] then
                        table.insert(activeDefs, def)
                    end
                end

                if #activeDefs > 0 then
                    local holdPreset = SkillHoldPresets[State.AutoSkillHoldIdx] or SkillHoldPresets[1]
                    local holdSec = holdPreset.Hold or 0.03
                    local isBurst = (State.AutoSkillModeIdx == 2)

                    if isBurst then
                        -- Chế độ Đồng loạt (Xả tất cả phím đang bật cùng lúc)
                        for _, def in ipairs(activeDefs) do
                            task.spawn(triggerSingleSkillDef, def, holdSec)
                        end
                    else
                        -- Chế độ Tuần tự (Nhấn lần lượt từng phím mượt mà)
                        for _, def in ipairs(activeDefs) do
                            if State.AutoSkillMaster == false then break end
                            task.spawn(triggerSingleSkillDef, def, holdSec)
                            task.wait(math.max(0.04, holdSec + 0.02))
                        end
                    end
                end
            end
        end
    end)
end

-- ============================================================================
-- [PHẦN 13] TAB 9: CẤU HÌNH & GIẢM LAG (3 PRESET, FPS CAP, ĐỒ HỌA & CULLING)
-- ============================================================================
do
    local Cache = {
        Particles = {}, PostEffects = {}, Shadows = {}, Players = {}, Pets = {},
        Popups = {}, Sounds = {}, Anims = {}, DarkParts = {}, Lights = {}, Highlights = {}, CulledParts = {},
        LightingOrig = nil, FogOrig = nil, AtmoOrig = nil, TerrainOrig = nil,
        Toggles = {}, PartCount = 0,
        Tickets = {LowGfx = 0, Particle = 0, Pet = 0, Player = 0, Shadow = 0, Popup = 0, Sound = 0, Anim = 0, Dark = 0, Light = 0, Highlight = 0}
    }

    local function createTab9Toggle(parent, text, varName, callback)
        local frameItem = createToggle(parent, text, varName, callback)
        Cache.Toggles[varName] = function(targetState)
            if State[varName] ~= targetState then
                State[varName] = targetState
                fireSync(varName, targetState, false)
                if callback then task.spawn(callback, targetState) end
            end
        end
        return frameItem
    end

    -- 1. BẢNG GIÁM SÁT HIỆU NĂNG THỜI GIAN THỰC (LIVE MONITOR - MÀU DỊU RÕ NÉT)
    local liveMonitorCard = Instance.new("Frame", page9)
    liveMonitorCard.Size = UDim2.new(0.94, 0, 0, 54); liveMonitorCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255); liveMonitorCard.ZIndex = 10
    Instance.new("UICorner", liveMonitorCard).CornerRadius = UDim.new(0, 9)
    addSoftGradient(liveMonitorCard, Color3.fromRGB(24, 30, 44), Color3.fromRGB(16, 19, 30), 90)
    local monitorStroke = Instance.new("UIStroke", liveMonitorCard); monitorStroke.Color = Color3.fromRGB(58, 125, 175); monitorStroke.Thickness = 1.05; monitorStroke.Transparency = 0.25
    table.insert(RGBElements, {Type = "Button", Stroke = monitorStroke, DefaultColor = Color3.fromRGB(58, 125, 175), UseBrand = false})

    local monitorTitle = Instance.new("TextLabel", liveMonitorCard)
    monitorTitle.Size = UDim2.new(1, -16, 0, 15); monitorTitle.Position = UDim2.new(0, 10, 0, 4)
    monitorTitle.BackgroundTransparency = 1; monitorTitle.Text = "📊 THÔNG SỐ HIỆU NĂNG THỜI GIAN THỰC"
    monitorTitle.TextColor3 = Color3.fromRGB(132, 188, 218); monitorTitle.Font = Enum.Font.GothamSemibold; monitorTitle.TextSize = 8.8; monitorTitle.TextXAlignment = Enum.TextXAlignment.Left; monitorTitle.ZIndex = 10

    local monitorStatsLabel = Instance.new("TextLabel", liveMonitorCard)
    monitorStatsLabel.Size = UDim2.new(1, -20, 0, 30); monitorStatsLabel.Position = UDim2.new(0, 10, 0, 20)
    monitorStatsLabel.BackgroundTransparency = 1; monitorStatsLabel.RichText = true; monitorStatsLabel.TextColor3 = Color3.fromRGB(192, 202, 218)
    monitorStatsLabel.Font = Enum.Font.GothamMedium; monitorStatsLabel.TextSize = 9.5; monitorStatsLabel.LineHeight = 1.18
    monitorStatsLabel.TextXAlignment = Enum.TextXAlignment.Left; monitorStatsLabel.TextYAlignment = Enum.TextYAlignment.Top; monitorStatsLabel.ZIndex = 10

    local function countActiveBoosts()
        local activeN = 0
        for _, k in ipairs({"LowGfx", "DisableParticles", "DisablePostEffects", "NoFog", "NoShadows", "OptimizeTerrain", "HidePetsAccessories", "HidePlayers", "HidePopups", "MuteSFX", "DisableAnims", "DarkMap", "DisableLights", "DisableHighlights", "DistanceCulling"}) do
            if State[k] then activeN = activeN + 1 end
        end
        return activeN
    end

    local function refreshLiveMonitor()
        local pingStr, ramMB = "0 ms", 0
        pcall(function()
            if Stats and Stats:FindFirstChild("Network") and Stats.Network:FindFirstChild("ServerStatsItem") then
                local rawPing = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
                local numPing = rawPing and rawPing:match("%d+")
                pingStr = (numPing or tostring(math.floor(player:GetNetworkPing() * 1000))) .. " ms"
            else
                pingStr = tostring(math.floor(player:GetNetworkPing() * 1000)) .. " ms"
            end
        end)
        pcall(function() ramMB = math.floor(Stats:GetTotalMemoryUsageMb()) end)
        if ramMB == 0 then pcall(function() ramMB = math.floor(collectgarbage("count") / 1024) end) end
        local fpsColor = fps >= 45 and "#68C496" or (fps >= 25 and "#CCA862" or "#CC6E7A")
        local activeBoosts = countActiveBoosts()
        monitorStatsLabel.Text = string.format(
            "⚡ FPS: <font color='%s'>%d</font>  |  🌐 Ping: <font color='#7EB4DC'>%s</font>  |  🚀 Tối ưu: <font color='#8CC8B2'>%d bật</font>\n🧠 RAM: <font color='#CFA26E'>%d MB</font>  |  🧱 Vật thể (Parts): <font color='#A69ED8'>%d</font>",
            fpsColor, fps, pingStr, activeBoosts, ramMB, Cache.PartCount
        )
    end

    onTab9Shown = refreshLiveMonitor
    refreshLiveMonitor()

    local function recountWorkspaceParts()
        task.spawn(function()
            local total = 0
            for i, v in ipairs(workspace:GetDescendants()) do
                if not ScriptActive then return end
                if v:IsA("BasePart") then total = total + 1 end
                if i % 600 == 0 then task.wait() end
            end
            Cache.PartCount = total
            if page9.Visible then refreshLiveMonitor() end
        end)
    end
    recountWorkspaceParts()

    trackConn(workspace.DescendantAdded:Connect(function(v)
        if v:IsA("BasePart") then Cache.PartCount = Cache.PartCount + 1 end
    end))
    trackConn(workspace.DescendantRemoving:Connect(function(v)
        if v:IsA("BasePart") then Cache.PartCount = math.max(0, Cache.PartCount - 1) end
    end))

    task.spawn(function()
        while ScriptActive and task.wait(0.8) do
            if opened and page9.Visible then refreshLiveMonitor() end
        end
    end)

    local function isPlayerCharDescendant(obj)
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and obj:IsDescendantOf(p.Character) then return true, p end
        end
        return false, nil
    end

    local function isPetOrAccessory(obj)
        if obj:FindFirstAncestorWhichIsA("Tool") then return false end
        if obj:IsA("Accessory") or obj:IsA("Hat") or obj:FindFirstAncestorWhichIsA("Accessory") or obj:FindFirstAncestorWhichIsA("Hat") then return true end
        local isChar, _ = isPlayerCharDescendant(obj)
        if isChar then return false end

        local parent = obj.Parent
        while parent and parent ~= workspace and parent ~= game do
            local pName = string.lower(parent.Name)
            if pName ~= string.lower(player.Name .. "_clone") then
                if pName:find("pet") or pName:find("summon") or pName:find("minion") or pName:find("companion") or pName:find("stand") or pName:find("aura") or pName:find("wing") then
                    return true
                end
            end
            parent = parent.Parent
        end
        return false
    end

    local function applyObjectOptimizations(obj)
        if not obj or not obj.Parent then return end
        if obj.Name == "VipAirWalk" or obj.Name == "VipSpectateProxy" or string.find(obj.Name, "^ESPAnchor_") or string.find(obj.Name, "^TpSaveAnchor_") then return end

        if State.LowGfx then
            if obj:IsA("BasePart") and obj.Material ~= Enum.Material.SmoothPlastic then
                if not OriginalGFX[obj] then OriginalGFX[obj] = {} end
                if OriginalGFX[obj].Material == nil then OriginalGFX[obj].Material = obj.Material end
                obj.Material = Enum.Material.SmoothPlastic
            elseif (obj:IsA("Decal") or obj:IsA("Texture")) and obj.Transparency < 1 then
                local isChar, _ = isPlayerCharDescendant(obj)
                if not isChar then
                    if not OriginalGFX[obj] then OriginalGFX[obj] = {} end
                    if OriginalGFX[obj].Transparency == nil then OriginalGFX[obj].Transparency = obj.Transparency end
                    obj.Transparency = 1
                end
            end
        end

        if State.LowGfx or State.DisableParticles then
            if obj:IsA("Explosion") then
                obj.Visible = false
            elseif (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")) and obj.Enabled then
                if Cache.Particles[obj] == nil then Cache.Particles[obj] = obj.Enabled end
                obj.Enabled = false
            end
        end

        if State.DisableLights then
            if (obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight")) and obj.Enabled then
                local isChar, owner = isPlayerCharDescendant(obj)
                if not (isChar and owner == player and obj.Name == "PlayerPointLight") then
                    if Cache.Lights[obj] == nil then Cache.Lights[obj] = obj.Enabled end
                    obj.Enabled = false
                end
            end
        end

        if State.DisableHighlights then
            if obj:IsA("Highlight") and not string.find(obj.Name, "^MobileESP_") and not string.find(obj.Name, "^TpSaveESP_") and not string.find(obj.Name, "^ESPHighlight_") and obj.Enabled then
                if Cache.Highlights[obj] == nil then Cache.Highlights[obj] = obj.Enabled end
                obj.Enabled = false
            elseif obj:IsA("SelectionBox") and not string.find(obj.Name, "^MobileESP_") and obj.Visible then
                if Cache.Highlights[obj] == nil then Cache.Highlights[obj] = obj.Visible end
                obj.Visible = false
            end
        end

        if State.NoShadows and obj:IsA("BasePart") and obj.CastShadow then
            if Cache.Shadows[obj] == nil then Cache.Shadows[obj] = obj.CastShadow end
            obj.CastShadow = false
        end

        if State.HidePlayers and (obj:IsA("BasePart") or obj:IsA("Decal")) then
            local isChar, ownerPlayer = isPlayerCharDescendant(obj)
            if isChar and ownerPlayer ~= player and obj.Transparency < 1 then
                if Cache.Players[obj] == nil then Cache.Players[obj] = obj.Transparency end
                obj.Transparency = 1
            end
        end

        if State.HidePetsAccessories then
            if (obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("MeshPart")) and isPetOrAccessory(obj) then
                if obj.Transparency < 1 then
                    if Cache.Pets[obj] == nil then Cache.Pets[obj] = obj.Transparency end
                    obj.Transparency = 1
                end
            elseif (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")) and isPetOrAccessory(obj) then
                if obj.Enabled then
                    if Cache.Pets[obj] == nil then Cache.Pets[obj] = obj.Enabled end
                    obj.Enabled = false
                end
            end
        end
    end

    local function restoreParticlesIfBothOff(ticketCheckFn)
        if State.LowGfx or State.DisableParticles then return end
        task.spawn(function()
            local count = 0
            for obj, enabledVal in pairs(Cache.Particles) do
                if ticketCheckFn and not ticketCheckFn() then return end
                pcall(function() if obj and obj.Parent then obj.Enabled = enabledVal end end)
                count = count + 1
                if count % 350 == 0 then task.wait() end
            end
            if not State.LowGfx and not State.DisableParticles then Cache.Particles = {} end
        end)
    end

    local function cleanDebrisAndRAM(silent)
        local count = 0
        task.spawn(function()
            local descendants = workspace:GetDescendants()
            for i, obj in ipairs(descendants) do
                if not ScriptActive then return end
                if i % 450 == 0 then task.wait() end
                pcall(function()
                    if obj and obj.Parent and obj.Name ~= "VipAirWalk" and obj.Name ~= "VipSpectateProxy" and not string.find(obj.Name, "^ESPAnchor_") and not string.find(obj.Name, "^TpSaveAnchor_") then
                        if (not player.Character or not obj:IsDescendantOf(player.Character)) and (not obj.Parent:FindFirstChild("Humanoid")) then
                            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or (obj:IsA("Decal") and obj.Name == "Blood") then
                                obj:Destroy(); count = count + 1
                            elseif obj:IsA("BasePart") and not obj.Anchored and obj.CanCollide == false and obj.Size.Magnitude < 5 and not isPetOrAccessory(obj) then
                                obj:Destroy(); count = count + 1
                            end
                        end
                    end
                end)
            end
            pcall(function() collectgarbage("collect") end)
            recountWorkspaceParts()
            if not silent then MakeToast("Dọn Rác & RAM", "Đã dọn " .. count .. " rác & giải phóng bộ nhớ đệm!", Theme.Brand) end
        end)
    end

    createDivider(page9, "CHẾ ĐỘ TỐI ƯU NHANH (3 CẤP ĐỘ)")
    local allBoostKeys = {"LowGfx", "DisableParticles", "DisablePostEffects", "NoFog", "NoShadows", "OptimizeTerrain", "HidePetsAccessories", "HidePopups", "DisableLights", "DisableHighlights"}
    local balancedBoostKeys = {"DisableParticles", "DisablePostEffects", "NoFog", "NoShadows", "OptimizeTerrain", "HidePopups"}

    -- Hàng 3 nút Preset gọn đẹp: Siêu Khoai Tây | Cân Bằng | Khôi Phục Gốc
    do
        local presetRow = Instance.new("Frame", page9)
        presetRow.Size = UDim2.new(0.94, 0, 0, 32); presetRow.BackgroundTransparency = 1; presetRow.ZIndex = 10

        local function makePresetBtn(idx, titleTxt, bgCol, txtCol, borderCol, onClick)
            local b = Instance.new("TextButton", presetRow)
            b.Size = UDim2.new(0.322, 0, 1, 0)
            b.Position = UDim2.new((idx - 1) * 0.339, 0, 0, 0)
            b.BackgroundColor3 = bgCol; b.Text = titleTxt; b.TextColor3 = txtCol
            b.Font = Enum.Font.GothamSemibold; b.TextSize = 8.8; b.AutoButtonColor = false; b.ZIndex = 11
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", b); st.Color = borderCol; st.Thickness = 1.0; st.Transparency = 0.25
            b.MouseButton1Click:Connect(function()
                clickAnimate(b)
                onClick()
                refreshLiveMonitor()
            end)
        end

        makePresetBtn(1, "🥔 Siêu Nhẹ", Color3.fromRGB(36, 30, 20), Color3.fromRGB(205, 178, 114), Color3.fromRGB(165, 136, 72), function()
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
            for _, key in ipairs(allBoostKeys) do
                if Cache.Toggles[key] then Cache.Toggles[key](true) end
            end
            if State.AutoSave then saveConfig() end
            cleanDebrisAndRAM(true)
            MakeToast("🥔 Siêu Khoai Tây", "Đã bật toàn bộ cấu hình giảm lag tối đa!", Theme.AccentOn)
        end)

        makePresetBtn(2, "⚖️ Cân Bằng", Color3.fromRGB(20, 34, 46), Color3.fromRGB(132, 192, 218), Color3.fromRGB(64, 142, 185), function()
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level03 end)
            for _, key in ipairs(allBoostKeys) do
                local shouldOn = table.find(balancedBoostKeys, key) ~= nil
                if Cache.Toggles[key] then Cache.Toggles[key](shouldOn) end
            end
            if State.AutoSave then saveConfig() end
            MakeToast("⚖️ Cân Bằng", "Giảm lag mượt mà mà vẫn giữ vật liệu bản đồ đẹp!", Theme.Brand)
        end)

        makePresetBtn(3, "🔄 Mặc Định", Color3.fromRGB(24, 28, 42), Color3.fromRGB(186, 198, 218), Color3.fromRGB(72, 86, 116), function()
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
            for _, key in ipairs(allBoostKeys) do
                if Cache.Toggles[key] then Cache.Toggles[key](false) end
            end
            for _, extraKey in ipairs({"DarkMap", "DisableAnims", "HidePlayers", "MuteSFX"}) do
                if Cache.Toggles[extraKey] then Cache.Toggles[extraKey](false) end
            end
            if State.AutoSave then saveConfig() end
            MakeToast("🔄 Khôi Phục Đồ Họa", "Đã trả lại đồ họa mặc định của game!", Theme.Brand)
        end)
    end

    createSlider(page9, "🌡️ Giới hạn FPS (Chống nóng máy)", 10, 120, "FpsCapValue", function(val) pcall(function() setfpscap(val) end) end)
    createSlider(page9, "🎨 Mức chất lượng đồ họa (1 - 10)", 1, 10, "GfxQualityLevel", function(val)
        pcall(function()
            local lvl = Enum.QualityLevel["Level" .. string.format("%02d", math.clamp(val, 1, 10))]
            if lvl then settings().Rendering.QualityLevel = lvl end
        end)
    end)

    createTab9Toggle(page9, "⚡ Tắt Render 3D (Màn trắng + Giảm CPU)", "Disable3D", function(v)
        pcall(function() RunService:Set3dRenderingEnabled(not v) end)
        if v then screenOverlay.BackgroundColor3 = Color3.new(1, 1, 1); screenOverlay.Visible = true
        elseif not State.AfkModeScreen then screenOverlay.Visible = false end
    end)

    createTab9Toggle(page9, "🌙 Chế độ AFK Ngủ (Màn đen + 10 FPS)", "AfkModeScreen", function(v)
        if v then
            pcall(function() setfpscap(10) end)
            screenOverlay.BackgroundColor3 = Color3.new(0, 0, 0); screenOverlay.Visible = true
            pcall(function() RunService:Set3dRenderingEnabled(false) end)
        else
            pcall(function() setfpscap(State.FpsCapValue) end)
            if not State.Disable3D then
                screenOverlay.Visible = false
                pcall(function() RunService:Set3dRenderingEnabled(true) end)
            else
                screenOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
            end
        end
    end)

    createDivider(page9, "CÁC CHỨC NĂNG GIẢM LAG ĐỒ HỌA")
    createTab9Toggle(page9, "📉 Giảm Lag (Xóa toàn bộ hiệu ứng)", "LowGfx", function(v)
        Cache.Tickets.LowGfx = Cache.Tickets.LowGfx + 1
        local myTicket = Cache.Tickets.LowGfx
        if v then
            Lighting.GlobalShadows = false
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.LowGfx then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            Lighting.GlobalShadows = true
            task.spawn(function()
                local count = 0
                for obj, props in pairs(OriginalGFX) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.LowGfx then return end
                    pcall(function() if obj and obj.Parent then for k, val in pairs(props) do obj[k] = val end end end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.LowGfx then OriginalGFX = {} end
            end)
            restoreParticlesIfBothOff(function() return ScriptActive and myTicket == Cache.Tickets.LowGfx end)
        end
    end)

    createTab9Toggle(page9, "💥 Tắt hiệu ứng chiêu thức & Hạt", "DisableParticles", function(v)
        Cache.Tickets.Particle = Cache.Tickets.Particle + 1
        local myTicket = Cache.Tickets.Particle
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Particle then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            restoreParticlesIfBothOff(function() return ScriptActive and myTicket == Cache.Tickets.Particle end)
        end
    end)

    createTab9Toggle(page9, "💠 Tắt viền phát sáng (Highlight / SelectionBox)", "DisableHighlights", function(v)
        Cache.Tickets.Highlight = Cache.Tickets.Highlight + 1
        local myTicket = Cache.Tickets.Highlight
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Highlight then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            task.spawn(function()
                local count = 0
                for obj, origVal in pairs(Cache.Highlights) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Highlight then return end
                    pcall(function()
                        if obj and obj.Parent then
                            if obj:IsA("Highlight") then obj.Enabled = origVal
                            elseif obj:IsA("SelectionBox") then obj.Visible = origVal end
                        end
                    end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Highlight then Cache.Highlights = {} end
            end)
        end
    end)

    createCombinedToggleSlider(page9, "🔭 Ẩn vật thể ở xa (Distance Culling)", "DistanceCulling", "Bán kính hiển thị (Studs)", 50, 600, "DistanceCullRange", function(v)
        if not v then
            task.spawn(function()
                local count = 0
                for part, _ in pairs(Cache.CulledParts) do
                    pcall(function()
                        if part and part.Parent and part:IsA("BasePart") then
                            part.LocalTransparencyModifier = 0
                        end
                    end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                Cache.CulledParts = {}
            end)
        end
    end)

    task.spawn(function()
        while ScriptActive and task.wait(0.6) do
            if State.DistanceCulling and player.Character then
                local root = getUniversalRoot(player.Character)
                if root then
                    local origin = root.Position
                    local maxDist = math.clamp(tonumber(State.DistanceCullRange) or 200, 50, 600)
                    local list = workspace:GetDescendants()
                    for i, obj in ipairs(list) do
                        if not ScriptActive or not State.DistanceCulling then break end
                        if obj:IsA("BasePart") and obj.Name ~= "Terrain" and obj.Name ~= "VipAirWalk" and obj.Name ~= "VipSpectateProxy" and not string.find(obj.Name, "^ESPAnchor_") and not string.find(obj.Name, "^TpSaveAnchor_") then
                            if not obj:IsDescendantOf(player.Character) then
                                local d = (obj.Position - origin).Magnitude
                                if d > maxDist then
                                    if obj.LocalTransparencyModifier < 1 then
                                        obj.LocalTransparencyModifier = 1
                                        Cache.CulledParts[obj] = true
                                    end
                                elseif Cache.CulledParts[obj] then
                                    obj.LocalTransparencyModifier = 0
                                    Cache.CulledParts[obj] = nil
                                end
                            end
                        end
                        if i % 400 == 0 then task.wait() end
                    end
                end
            end
        end
    end)

    createTab9Toggle(page9, "💡 Tắt nguồn sáng đèn (Point / SpotLight)", "DisableLights", function(v)
        Cache.Tickets.Light = Cache.Tickets.Light + 1
        local myTicket = Cache.Tickets.Light
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Light then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            task.spawn(function()
                local count = 0
                for obj, origEnabled in pairs(Cache.Lights) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Light then return end
                    pcall(function() if obj and obj.Parent then obj.Enabled = origEnabled end end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Light then Cache.Lights = {} end
            end)
        end
    end)

    local function handlePostEffect(eff, disable)
        if eff:IsA("PostEffect") or eff:IsA("BloomEffect") or eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect") or eff:IsA("DepthOfFieldEffect") or eff:IsA("SunRaysEffect") then
            if disable then
                if Cache.PostEffects[eff] == nil then Cache.PostEffects[eff] = eff.Enabled end
                eff.Enabled = false
            elseif Cache.PostEffects[eff] ~= nil then
                eff.Enabled = Cache.PostEffects[eff]
            end
        end
    end
    trackConn(Lighting.DescendantAdded:Connect(function(eff)
        if State.DisablePostEffects then task.defer(function() pcall(handlePostEffect, eff, true) end) end
    end))

    createTab9Toggle(page9, "✨ Xóa hiệu ứng hậu kỳ (Post-Effects)", "DisablePostEffects", function(v)
        pcall(function()
            for _, eff in ipairs(Lighting:GetDescendants()) do handlePostEffect(eff, v) end
            if workspace.CurrentCamera then
                for _, eff in ipairs(workspace.CurrentCamera:GetDescendants()) do handlePostEffect(eff, v) end
            end
            if not v then Cache.PostEffects = {} end
        end)
    end)

    createTab9Toggle(page9, "☀️ Xóa sương mù (Khôi phục chuẩn)", "NoFog", function(v)
        pcall(function()
            if v then
                if not Cache.FogOrig then
                    Cache.FogOrig = {FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart}
                end
                local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
                if atmo and not Cache.AtmoOrig then
                    Cache.AtmoOrig = {Inst = atmo, Density = atmo.Density, Offset = atmo.Offset}
                end
                Lighting.FogEnd = 100000; Lighting.FogStart = 0
                if atmo then atmo.Density = 0; atmo.Offset = 0 end
            else
                if Cache.FogOrig then
                    Lighting.FogEnd = Cache.FogOrig.FogEnd
                    Lighting.FogStart = Cache.FogOrig.FogStart
                    Cache.FogOrig = nil
                end
                if Cache.AtmoOrig and Cache.AtmoOrig.Inst and Cache.AtmoOrig.Inst.Parent then
                    Cache.AtmoOrig.Inst.Density = Cache.AtmoOrig.Density
                    Cache.AtmoOrig.Inst.Offset = Cache.AtmoOrig.Offset
                    Cache.AtmoOrig = nil
                end
            end
        end)
    end)
    task.spawn(function()
        while ScriptActive and task.wait(0.35) do
            if State.NoFog then
                Lighting.FogEnd = 100000; Lighting.FogStart = 0
                local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
                if atmo then atmo.Density = 0; atmo.Offset = 0 end
            end
        end
    end)

    createTab9Toggle(page9, "🐾 Ẩn Pet, Quái phụ & Phụ kiện", "HidePetsAccessories", function(v)
        Cache.Tickets.Pet = Cache.Tickets.Pet + 1
        local myTicket = Cache.Tickets.Pet
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Pet then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            task.spawn(function()
                local count = 0
                for obj, origVal in pairs(Cache.Pets) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Pet then return end
                    pcall(function()
                        if obj and obj.Parent then
                            if typeof(origVal) == "boolean" then obj.Enabled = origVal else obj.Transparency = origVal end
                        end
                    end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Pet then Cache.Pets = {} end
            end)
        end
    end)

    createTab9Toggle(page9, "👻 Ẩn tất cả người chơi khác", "HidePlayers", function(v)
        Cache.Tickets.Player = Cache.Tickets.Player + 1
        local myTicket = Cache.Tickets.Player
        if v then
            task.spawn(function()
                for _, p in ipairs(Players:GetPlayers()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Player then return end
                    if p ~= player and p.Character then
                        for _, obj in ipairs(p.Character:GetDescendants()) do pcall(applyObjectOptimizations, obj) end
                    end
                    task.wait()
                end
            end)
        else
            task.spawn(function()
                local count = 0
                for obj, trans in pairs(Cache.Players) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Player then return end
                    pcall(function() if obj and obj.Parent then obj.Transparency = trans end end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Player then Cache.Players = {} end
            end)
        end
    end)

    createTab9Toggle(page9, "🌊 Tối ưu Địa hình, Cỏ & Nước", "OptimizeTerrain", function(v)
        pcall(function()
            local ter = workspace.Terrain
            if not ter then return end
            if v then
                if not Cache.TerrainOrig then
                    Cache.TerrainOrig = {
                        WaterWaveSize = ter.WaterWaveSize,
                        WaterWaveSpeed = ter.WaterWaveSpeed,
                        WaterReflectance = ter.WaterReflectance,
                        WaterTransparency = ter.WaterTransparency
                    }
                    pcall(function() Cache.TerrainOrig.Decoration = ter.Decoration end)
                end
                ter.WaterWaveSize = 0; ter.WaterWaveSpeed = 0
                ter.WaterReflectance = 0; ter.WaterTransparency = 1
                pcall(function() ter.Decoration = false end)
            elseif Cache.TerrainOrig then
                ter.WaterWaveSize = Cache.TerrainOrig.WaterWaveSize
                ter.WaterWaveSpeed = Cache.TerrainOrig.WaterWaveSpeed
                ter.WaterReflectance = Cache.TerrainOrig.WaterReflectance
                ter.WaterTransparency = Cache.TerrainOrig.WaterTransparency
                if Cache.TerrainOrig.Decoration ~= nil then
                    pcall(function() ter.Decoration = Cache.TerrainOrig.Decoration end)
                end
                Cache.TerrainOrig = nil
            end
        end)
    end)

    createTab9Toggle(page9, "🌑 Tắt đổ bóng vật thể (No Shadows)", "NoShadows", function(v)
        Cache.Tickets.Shadow = Cache.Tickets.Shadow + 1
        local myTicket = Cache.Tickets.Shadow
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Shadow then return end
                    pcall(applyObjectOptimizations, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            task.spawn(function()
                local count = 0
                for obj, origShadow in pairs(Cache.Shadows) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Shadow then return end
                    pcall(function() if obj and obj.Parent then obj.CastShadow = origShadow end end)
                    count = count + 1; if count % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Shadow then Cache.Shadows = {} end
            end)
        end
    end)

    createDivider(page9, "TỐI ƯU CHUYÊN SÂU SIMULATOR & TREO MÁY")

    local function processPopupObj(obj)
        if not State.HidePopups or not obj or not obj.Parent then return end
        if obj:IsA("BillboardGui") and not string.find(obj.Name, "^MobileESP_") and not string.find(obj.Name, "^TpSaveESP_") then
            if obj.Enabled then
                if Cache.Popups[obj] == nil then Cache.Popups[obj] = obj.Enabled end
                obj.Enabled = false
            end
        elseif obj:IsA("TextLabel") and obj:IsDescendantOf(player:FindFirstChild("PlayerGui")) and not obj:IsDescendantOf(gui) then
            local txt = obj.Text or ""
            if string.find(txt, "^%+[%d%.]+") or string.find(string.lower(obj.Name), "popup") or string.find(string.lower(obj.Name), "damage") then
                if obj.Visible then
                    if Cache.Popups[obj] == nil then Cache.Popups[obj] = obj.Visible end
                    obj.Visible = false
                end
            end
        end
    end

    createTab9Toggle(page9, "🚫 Ẩn chữ bay & Popup (+Chỉ số/Damage)", "HidePopups", function(v)
        Cache.Tickets.Popup = Cache.Tickets.Popup + 1
        local myTicket = Cache.Tickets.Popup
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Popup then return end
                    pcall(processPopupObj, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            task.spawn(function()
                local c = 0
                for obj, orig in pairs(Cache.Popups) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Popup then return end
                    pcall(function()
                        if obj and obj.Parent then
                            if obj:IsA("BillboardGui") then obj.Enabled = orig else obj.Visible = orig end
                        end
                    end)
                    c = c + 1; if c % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Popup then Cache.Popups = {} end
            end)
        end
    end)

    local function processSoundObj(obj)
        if not State.MuteSFX or not obj or not obj.Parent then return end
        if obj:IsA("Sound") and not string.find(obj.Name, "^MenuVip") and obj.Volume > 0 then
            if Cache.Sounds[obj] == nil then Cache.Sounds[obj] = obj.Volume end
            obj.Volume = 0
        end
    end

    createTab9Toggle(page9, "🔇 Tắt tiếng động Game (Giữ nhạc Menu)", "MuteSFX", function(v)
        Cache.Tickets.Sound = Cache.Tickets.Sound + 1
        local myTicket = Cache.Tickets.Sound
        if v then
            task.spawn(function()
                for _, container in ipairs({workspace, SoundService, player:FindFirstChild("PlayerGui")}) do
                    if container then
                        for i, obj in ipairs(container:GetDescendants()) do
                            if not ScriptActive or myTicket ~= Cache.Tickets.Sound then return end
                            pcall(processSoundObj, obj)
                            if i % 350 == 0 then task.wait() end
                        end
                    end
                end
            end)
        else
            task.spawn(function()
                local c = 0
                for s, vol in pairs(Cache.Sounds) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Sound then return end
                    pcall(function() if s and s.Parent then s.Volume = vol end end)
                    c = c + 1; if c % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Sound then Cache.Sounds = {} end
            end)
        end
    end)

    local function stopAnimator(obj)
        if not State.DisableAnims or not obj or not obj.Parent then return end
        if obj:IsA("Animator") then
            for _, track in ipairs(obj:GetPlayingAnimationTracks()) do pcall(function() track:Stop(0) end) end
        elseif obj:IsA("BaseScript") and obj.Name == "Animate" and obj.Disabled == false then
            Cache.Anims[obj] = false; obj.Disabled = true
        end
    end

    createTab9Toggle(page9, "🎭 Tắt hoạt ảnh Nhân vật & Quái (Giảm CPU)", "DisableAnims", function(v)
        Cache.Tickets.Anim = Cache.Tickets.Anim + 1
        local myTicket = Cache.Tickets.Anim
        if v then
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Anim then return end
                    pcall(stopAnimator, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            for scr, state in pairs(Cache.Anims) do
                pcall(function() if scr and scr.Parent then scr.Disabled = state end end)
            end
            Cache.Anims = {}
        end
    end)

    local darkColor = Color3.fromRGB(38, 40, 48)
    local function processDarkPart(obj)
        if not State.DarkMap or not obj or not obj.Parent then return end
        if obj:IsA("BasePart") and obj.Name ~= "VipAirWalk" and obj.Name ~= "VipSpectateProxy" and not string.find(obj.Name, "^TpSaveAnchor_") then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character and obj:IsDescendantOf(p.Character) then return end
            end
            if obj.Color ~= darkColor then
                if Cache.DarkParts[obj] == nil then Cache.DarkParts[obj] = obj.Color end
                obj.Color = darkColor
            end
        end
    end

    createTab9Toggle(page9, "🌑 Bản đồ Tối Dịu Mắt (Chống chói & Nhẹ máy)", "DarkMap", function(v)
        Cache.Tickets.Dark = Cache.Tickets.Dark + 1
        local myTicket = Cache.Tickets.Dark
        if v then
            pcall(function()
                if not Cache.LightingOrig then
                    Cache.LightingOrig = {Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient, Ambient = Lighting.Ambient}
                end
                Lighting.Brightness = 0.8
                Lighting.OutdoorAmbient = Color3.fromRGB(65, 70, 85)
                Lighting.Ambient = Color3.fromRGB(50, 55, 68)
            end)
            task.spawn(function()
                for i, obj in ipairs(workspace:GetDescendants()) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Dark then return end
                    pcall(processDarkPart, obj)
                    if i % 350 == 0 then task.wait() end
                end
            end)
        else
            pcall(function()
                if Cache.LightingOrig then
                    Lighting.Brightness = Cache.LightingOrig.Brightness
                    Lighting.OutdoorAmbient = Cache.LightingOrig.OutdoorAmbient
                    Lighting.Ambient = Cache.LightingOrig.Ambient
                    Cache.LightingOrig = nil
                end
            end)
            task.spawn(function()
                local c = 0
                for part, col in pairs(Cache.DarkParts) do
                    if not ScriptActive or myTicket ~= Cache.Tickets.Dark then return end
                    pcall(function() if part and part.Parent then part.Color = col end end)
                    c = c + 1; if c % 350 == 0 then task.wait() end
                end
                if myTicket == Cache.Tickets.Dark then Cache.DarkParts = {} end
            end)
        end
    end)

    trackConn(workspace.DescendantAdded:Connect(function(obj)
        if State.LowGfx or State.DisableParticles or State.NoShadows or State.HidePlayers or State.HidePetsAccessories or State.HidePopups or State.MuteSFX or State.DisableAnims or State.DarkMap or State.DisableLights or State.DisableHighlights then
            task.defer(function()
                pcall(applyObjectOptimizations, obj)
                pcall(processPopupObj, obj); pcall(processSoundObj, obj)
                pcall(stopAnimator, obj); pcall(processDarkPart, obj)
            end)
        end
    end))
    pcall(function()
        trackConn(player:WaitForChild("PlayerGui").DescendantAdded:Connect(function(obj)
            if State.HidePopups or State.MuteSFX then
                task.defer(function() pcall(processPopupObj, obj); pcall(processSoundObj, obj) end)
            end
        end))
    end)

    createTab9Toggle(page9, "🔄 Tự động dọn rác & Giải phóng RAM (30s)", "AutoClearRAM")
    task.spawn(function()
        while ScriptActive and task.wait(30) do
            if State.AutoClearRAM then cleanDebrisAndRAM(true) end
        end
    end)

    createButton(page9, "🧹 Dọn rác bản đồ & Giải phóng RAM ngay", Theme.AccentOff, function() cleanDebrisAndRAM(false) end)
end

-- ============================================================================
-- [PHẦN 14] TAB 1: DASHBOARD BENTO & QUẢN LÝ SERVER
-- ============================================================================
do
    local savedServersFile = "MenuVipProMax_SavedServers.json"
    local savedServers = {}
    pcall(function()
        if isfile and isfile(savedServersFile) then
            local dec = HttpService:JSONDecode(readfile(savedServersFile))
            if type(dec) == "table" then savedServers = dec end
        end
    end)
    local function saveServerList()
        pcall(function() if writefile then writefile(savedServersFile, HttpService:JSONEncode(savedServers)) end end)
    end

    local gameName = "Đang tải..."
    task.spawn(function()
        pcall(function()
            local info = MarketplaceService:GetProductInfo(game.PlaceId)
            if info and info.Name then gameName = info.Name end
        end)
    end)

    local execName = "Roblox Client"
    pcall(function()
        if identifyexecutor then execName = tostring(identifyexecutor())
        elseif getexecutorname then execName = tostring(getexecutorname()) end
    end)

    local bentoRow = Instance.new("Frame", page1)
    bentoRow.Size = UDim2.new(0.94, 0, 0, 38); bentoRow.BackgroundTransparency = 1; bentoRow.LayoutOrder = 0; bentoRow.ZIndex = 10

    local bentoGrid = Instance.new("UIGridLayout", bentoRow)
    bentoGrid.CellSize = UDim2.new(0.235, 0, 1, 0); bentoGrid.CellPadding = UDim2.new(0.02, 0, 0, 0); bentoGrid.SortOrder = Enum.SortOrder.LayoutOrder

    local function makeBentoStat(order, labelText, defaultVal, valColor)
        local box = Instance.new("Frame", bentoRow)
        box.LayoutOrder = order; box.BackgroundColor3 = Color3.fromRGB(255, 255, 255); box.ZIndex = 10
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
        addSoftGradient(box, Color3.fromRGB(28, 33, 48), Color3.fromRGB(20, 23, 35), 90)
        local st = Instance.new("UIStroke", box); st.Color = valColor; st.Thickness = 1; st.Transparency = 0.55
        table.insert(RGBElements, {Type = "Info", Stroke = st})

        local topBar = Instance.new("Frame", box)
        topBar.Size = UDim2.new(0.55, 0, 0, 2.5); topBar.AnchorPoint = Vector2.new(0.5, 0); topBar.Position = UDim2.new(0.5, 0, 0, 0)
        topBar.BackgroundColor3 = valColor; topBar.BorderSizePixel = 0; topBar.ZIndex = 11
        Instance.new("UICorner", topBar).CornerRadius = UDim.new(1, 0)

        local t = Instance.new("TextLabel", box)
        t.Size = UDim2.new(1, 0, 0, 12); t.Position = UDim2.new(0, 0, 0, 5)
        t.BackgroundTransparency = 1; t.Text = labelText; t.TextColor3 = Theme.TextDim
        t.Font = Enum.Font.GothamBold; t.TextSize = 8; t.ZIndex = 11

        local v = Instance.new("TextLabel", box)
        v.Size = UDim2.new(1, 0, 0, 18); v.Position = UDim2.new(0, 0, 0, 17)
        v.BackgroundTransparency = 1; v.Text = defaultVal; v.TextColor3 = valColor
        v.Font = Enum.Font.GothamBlack; v.TextSize = 11; v.ZIndex = 11
        return v
    end

    local bFpsVal = makeBentoStat(1, "⚡ FPS", "60", Theme.AccentOn)
    local bPingVal = makeBentoStat(2, "🌐 PING", "0 ms", Theme.Brand)
    local bPlrVal = makeBentoStat(3, "👥 SERVER", "1/1", Color3.fromRGB(235, 195, 95))
    local bActVal = makeBentoStat(4, "🔥 ĐANG BẬT", "0", Color3.fromRGB(185, 140, 245))

    local function makeSoftMiniBtn(parent, text, posUDim, sizeUDim, textCol, bgCol, borderCol)
        local btn = Instance.new("TextButton", parent)
        btn.Size = sizeUDim; btn.Position = posUDim; btn.BackgroundColor3 = bgCol; btn.Text = text
        btn.TextColor3 = textCol; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 8.5
        btn.AutoButtonColor = false; btn.ZIndex = 11
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        local st = Instance.new("UIStroke", btn)
        st.Color = borderCol; st.Thickness = 1; st.Transparency = 0.35; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        return btn, st
    end

    local function makeCard(titleIcon, titleText, height, order)
        local card = Instance.new("Frame", page1)
        card.Size = UDim2.new(0.94, 0, 0, height); card.BackgroundColor3 = Theme.ItemBg
        card.LayoutOrder = order; card.ZIndex = 10
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke", card); stroke.Color = Theme.Stroke; stroke.Thickness = 1
        table.insert(RGBElements, {Type = "Info", Stroke = stroke})

        local headerTitle = Instance.new("TextLabel", card)
        headerTitle.Size = UDim2.new(1, -16, 0, 19); headerTitle.Position = UDim2.new(0, 10, 0, 3)
        headerTitle.BackgroundTransparency = 1; headerTitle.Text = titleIcon .. " " .. titleText
        headerTitle.TextColor3 = Theme.Brand; headerTitle.Font = Enum.Font.GothamBold; headerTitle.TextSize = 9.5
        headerTitle.TextXAlignment = Enum.TextXAlignment.Left; headerTitle.ZIndex = 10
        registerBrandUpdater(function(newBrand)
            if headerTitle and headerTitle.Parent then headerTitle.TextColor3 = newBrand end
        end)

        local line = Instance.new("Frame", card)
        line.Size = UDim2.new(1, -20, 0, 1); line.Position = UDim2.new(0, 10, 0, 22)
        line.BackgroundColor3 = Theme.Stroke; line.BorderSizePixel = 0; line.ZIndex = 10

        local body = Instance.new("TextLabel", card)
        body.Size = UDim2.new(1, -20, 1, -28); body.Position = UDim2.new(0, 10, 0, 24)
        body.BackgroundTransparency = 1; body.RichText = true; body.Text = "Đang tải..."
        body.TextColor3 = Color3.fromRGB(205, 214, 228); body.Font = Enum.Font.Gotham; body.TextSize = 9.5
        body.LineHeight = 1.15; body.TextXAlignment = Enum.TextXAlignment.Left; body.TextYAlignment = Enum.TextYAlignment.Top; body.ZIndex = 10

        return card, body
    end

    local charCard, charBody = makeCard("👤", "THÔNG TIN NHÂN VẬT", 94, 1)
    local copyCoordBtn = makeSoftMiniBtn(
        charCard, "📍 Copy Tọa Độ",
        UDim2.new(1, -84, 0, 3), UDim2.new(0, 76, 0, 16),
        Color3.fromRGB(175, 215, 240), Color3.fromRGB(28, 38, 48), Color3.fromRGB(80, 130, 165)
    )
    copyCoordBtn.MouseButton1Click:Connect(function()
        clickAnimate(copyCoordBtn)
        pcall(function()
            local root = getUniversalRoot(player.Character)
            if root and setclipboard then
                local p = root.Position
                local str = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
                if setclipboard then pcall(setclipboard, str) end
                MakeToast("Đã Copy Tọa Độ", str, Theme.AccentOn)
            end
        end)
    end)

    local hpBarBg = Instance.new("Frame", charCard)
    hpBarBg.Size = UDim2.new(1, -20, 0, 4); hpBarBg.Position = UDim2.new(0, 10, 1, -7)
    hpBarBg.BackgroundColor3 = Color3.fromRGB(18, 20, 28); hpBarBg.BorderSizePixel = 0; hpBarBg.ZIndex = 11
    Instance.new("UICorner", hpBarBg).CornerRadius = UDim.new(1, 0)

    local hpBarFill = Instance.new("Frame", hpBarBg)
    hpBarFill.Size = UDim2.new(1, 0, 1, 0); hpBarFill.BackgroundColor3 = Theme.AccentOn; hpBarFill.BorderSizePixel = 0; hpBarFill.ZIndex = 11
    Instance.new("UICorner", hpBarFill).CornerRadius = UDim.new(1, 0)

    local svCard, svBody = makeCard("🌐", "THÔNG TIN MÁY CHỦ", 84, 2)
    local copyPlaceBtn = makeSoftMiniBtn(
        svCard, "📋 PlaceId",
        UDim2.new(1, -138, 0, 3), UDim2.new(0, 56, 0, 16),
        Color3.fromRGB(175, 215, 240), Color3.fromRGB(28, 38, 48), Color3.fromRGB(80, 130, 165)
    )
    copyPlaceBtn.MouseButton1Click:Connect(function()
        clickAnimate(copyPlaceBtn)
        pcall(function()
            if setclipboard then
                if setclipboard then pcall(setclipboard, tostring(game.PlaceId)) end
                MakeToast("Đã Copy PlaceId", tostring(game.PlaceId), Theme.Brand)
            end
        end)
    end)

    local resetCharBtn = makeSoftMiniBtn(
        svCard, "🔄 Reset NV",
        UDim2.new(1, -78, 0, 3), UDim2.new(0, 70, 0, 16),
        Color3.fromRGB(230, 165, 170), Color3.fromRGB(45, 28, 34), Color3.fromRGB(155, 75, 85)
    )
    resetCharBtn.MouseButton1Click:Connect(function()
        clickAnimate(resetCharBtn)
        pcall(function()
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.Health = 0; MakeToast("Đã Reset", "Đang hồi sinh lại nhân vật...", Theme.AccentOff) end
        end)
    end)

    local _, sysBody = makeCard("⚙️", "TRẠNG THÁI & HỆ THỐNG", 72, 3)

    local idToolCard = Instance.new("Frame", page1)
    idToolCard.Size = UDim2.new(0.94, 0, 0, 86); idToolCard.BackgroundColor3 = Theme.ItemBg
    idToolCard.LayoutOrder = 4; idToolCard.ZIndex = 10
    Instance.new("UICorner", idToolCard).CornerRadius = UDim.new(0, 8)
    local itStroke = Instance.new("UIStroke", idToolCard); itStroke.Color = Theme.Stroke; itStroke.Thickness = 1
    table.insert(RGBElements, {Type = "Info", Stroke = itStroke})

    local idHeader = Instance.new("TextLabel", idToolCard)
    idHeader.Size = UDim2.new(1, -16, 0, 17); idHeader.Position = UDim2.new(0, 10, 0, 3)
    idHeader.BackgroundTransparency = 1; idHeader.Text = "🔑 QUẢN LÝ & KẾT NỐI ID SERVER"
    idHeader.TextColor3 = Theme.Brand; idHeader.Font = Enum.Font.GothamBold; idHeader.TextSize = 9.5
    idHeader.TextXAlignment = Enum.TextXAlignment.Left; idHeader.ZIndex = 10
    registerBrandUpdater(function(newBrand)
        if idHeader and idHeader.Parent then idHeader.TextColor3 = newBrand end
    end)

    local inputBg = Instance.new("Frame", idToolCard)
    inputBg.Size = UDim2.new(1, -16, 0, 25); inputBg.Position = UDim2.new(0, 8, 0, 22)
    inputBg.BackgroundColor3 = Color3.fromRGB(18, 20, 28); inputBg.ZIndex = 10
    Instance.new("UICorner", inputBg).CornerRadius = UDim.new(0, 6)
    local ibStroke = Instance.new("UIStroke", inputBg); ibStroke.Color = Theme.Stroke; ibStroke.Thickness = 1

    local jobInput = Instance.new("TextBox", inputBg)
    jobInput.Size = UDim2.new(0.55, 0, 1, 0); jobInput.Position = UDim2.new(0.03, 0, 0, 0)
    jobInput.BackgroundTransparency = 1; jobInput.PlaceholderText = "🔍 Dán ID Server cần vào..."
    jobInput.PlaceholderColor3 = Theme.TextDim; jobInput.Text = ""; jobInput.TextColor3 = Color3.fromRGB(195, 215, 235)
    jobInput.Font = Enum.Font.Gotham; jobInput.TextSize = 9.5; jobInput.TextXAlignment = Enum.TextXAlignment.Left
    jobInput.ClearTextOnFocus = false; jobInput.ZIndex = 10

    local clearBtn = makeSoftMiniBtn(
        inputBg, "XÓA",
        UDim2.new(0.59, 0, 0.14, 0), UDim2.new(0.17, 0, 0.72, 0),
        Color3.fromRGB(200, 205, 215), Color3.fromRGB(38, 40, 52), Color3.fromRGB(75, 80, 100)
    )
    clearBtn.MouseButton1Click:Connect(function() clickAnimate(clearBtn); jobInput.Text = "" end)

    local joinBtnNew = makeSoftMiniBtn(
        inputBg, "VÀO",
        UDim2.new(0.78, 0, 0.14, 0), UDim2.new(0.19, 0, 0.72, 0),
        Color3.fromRGB(210, 245, 225), Color3.fromRGB(35, 110, 72), Color3.fromRGB(65, 175, 115)
    )
    joinBtnNew.MouseButton1Click:Connect(function()
        clickAnimate(joinBtnNew)
        local targetId = jobInput.Text:gsub("%s+", "")
        if targetId ~= "" then
            MakeToast("Đang Vào Server", "Đang kết nối tới ID Server...", Theme.AccentOn)
            pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, targetId, player) end)
        else
            MakeToast("⚠️ Trống ID", "Bạn chưa dán ID Server vào ô!", Theme.AccentOff)
        end
    end)

    local btnCopyIdDown = makeSoftMiniBtn(
        idToolCard, "📜 Copy ID SV",
        UDim2.new(0, 8, 0, 53), UDim2.new(0.31, -4, 0, 24),
        Color3.fromRGB(165, 220, 185), Color3.fromRGB(28, 42, 35), Color3.fromRGB(75, 145, 105)
    )
    local btnSaveSv = makeSoftMiniBtn(
        idToolCard, "📌 Lưu ID SV Này",
        UDim2.new(0.345, 2, 0, 53), UDim2.new(0.31, -4, 0, 24),
        Color3.fromRGB(175, 215, 240), Color3.fromRGB(28, 38, 48), Color3.fromRGB(75, 125, 160)
    )
    local btnCopyScript = makeSoftMiniBtn(
        idToolCard, "📤 Copy Lệnh Join",
        UDim2.new(0.69, 0, 0, 53), UDim2.new(0.31, -8, 0, 24),
        Color3.fromRGB(225, 205, 155), Color3.fromRGB(42, 38, 28), Color3.fromRGB(145, 125, 70)
    )

    btnCopyIdDown.MouseButton1Click:Connect(function()
        clickAnimate(btnCopyIdDown)
        pcall(function()
            if setclipboard then
                if setclipboard then pcall(setclipboard, tostring(game.JobId)) end
                MakeToast("Đã Copy ID SV", "Đã lưu JobId hiện tại vào bộ nhớ tạm!", Theme.AccentOn)
            end
        end)
    end)

    btnCopyScript.MouseButton1Click:Connect(function()
        clickAnimate(btnCopyScript)
        pcall(function()
            if setclipboard and game.JobId ~= "" then
                local joinScript = string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)', game.PlaceId, game.JobId)
                if setclipboard then pcall(setclipboard, joinScript) end
                MakeToast("Đã Copy Lệnh Join", "Gửi lệnh này cho bạn bè để vào chung SV!", Theme.AccentOn)
            end
        end)
    end)

    local svListCard = Instance.new("Frame", page1)
    svListCard.Size = UDim2.new(0.94, 0, 0, 144); svListCard.BackgroundColor3 = Theme.ItemBg
    svListCard.LayoutOrder = 5; svListCard.ZIndex = 10
    Instance.new("UICorner", svListCard).CornerRadius = UDim.new(0, 8)
    local slStroke = Instance.new("UIStroke", svListCard); slStroke.Color = Theme.Stroke; slStroke.Thickness = 1
    table.insert(RGBElements, {Type = "Info", Stroke = slStroke})

    local tabFilterRow = Instance.new("Frame", svListCard)
    tabFilterRow.Size = UDim2.new(1, -12, 0, 22); tabFilterRow.Position = UDim2.new(0, 6, 0, 5)
    tabFilterRow.BackgroundTransparency = 1; tabFilterRow.ZIndex = 11

    local tabBtnSaved, stSaved = makeSoftMiniBtn(tabFilterRow, "💾 Đã Lưu", UDim2.new(0, 0, 0, 0), UDim2.new(0.24, -2, 1, 0), Color3.fromRGB(210, 235, 255), Color3.fromRGB(35, 65, 90), Color3.fromRGB(90, 165, 220))
    local tabBtnLow, stLow = makeSoftMiniBtn(tabFilterRow, "📉 Ít Người", UDim2.new(0.25, 1, 0, 0), UDim2.new(0.25, -2, 1, 0), Color3.fromRGB(175, 215, 240), Color3.fromRGB(22, 24, 34), Color3.fromRGB(65, 75, 95))
    local tabBtnHigh, stHigh = makeSoftMiniBtn(tabFilterRow, "📈 Đông Người", UDim2.new(0.50, 1, 0, 0), UDim2.new(0.25, -2, 1, 0), Color3.fromRGB(175, 215, 240), Color3.fromRGB(22, 24, 34), Color3.fromRGB(65, 75, 95))
    local tabBtnPing, stPing = makeSoftMiniBtn(tabFilterRow, "⚡ Ping Thấp", UDim2.new(0.75, 1, 0, 0), UDim2.new(0.25, -1, 1, 0), Color3.fromRGB(175, 215, 240), Color3.fromRGB(22, 24, 34), Color3.fromRGB(65, 75, 95))

    local filterButtons = {{btn = tabBtnSaved, st = stSaved}, {btn = tabBtnLow, st = stLow}, {btn = tabBtnHigh, st = stHigh}, {btn = tabBtnPing, st = stPing}}
    local function highlightFilterTab(activeBtn)
        for _, item in ipairs(filterButtons) do
            local isAct = (item.btn == activeBtn)
            item.btn.BackgroundColor3 = isAct and Color3.fromRGB(35, 65, 90) or Color3.fromRGB(22, 24, 34)
            item.btn.TextColor3 = isAct and Color3.fromRGB(220, 240, 255) or Color3.fromRGB(150, 165, 185)
            item.st.Color = isAct and Color3.fromRGB(90, 165, 220) or Color3.fromRGB(65, 75, 95)
        end
    end

    local svListTitle = Instance.new("TextLabel", svListCard)
    svListTitle.Size = UDim2.new(1, -16, 0, 15); svListTitle.Position = UDim2.new(0, 10, 0, 30)
    svListTitle.BackgroundTransparency = 1; svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU"
    svListTitle.TextColor3 = Theme.Brand; svListTitle.Font = Enum.Font.GothamBold; svListTitle.TextSize = 9; svListTitle.TextXAlignment = Enum.TextXAlignment.Left; svListTitle.ZIndex = 10

    local svScroll = Instance.new("ScrollingFrame", svListCard)
    svScroll.Size = UDim2.new(1, -12, 1, -50); svScroll.Position = UDim2.new(0, 6, 0, 46)
    svScroll.BackgroundTransparency = 1; svScroll.BorderSizePixel = 0; svScroll.ScrollBarThickness = 3
    svScroll.ScrollBarImageColor3 = Theme.Brand; svScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; svScroll.CanvasSize = UDim2.new(0, 0, 0, 0); svScroll.ZIndex = 10

    registerBrandUpdater(function(newBrand)
        if svListTitle and svListTitle.Parent then svListTitle.TextColor3 = newBrand end
        if svScroll and svScroll.Parent then svScroll.ScrollBarImageColor3 = newBrand end
    end)

    local svLayout = Instance.new("UIListLayout", svScroll)
    svLayout.SortOrder = Enum.SortOrder.LayoutOrder; svLayout.Padding = UDim.new(0, 4)

    local function renderServerList(customList, isScanned)
        for _, ch in ipairs(svScroll:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
        cleanRGBElements()
        local listToRender = customList or savedServers
        if #listToRender == 0 then
            local empty = Instance.new("Frame", svScroll); empty.Size = UDim2.new(1, 0, 0, 28); empty.BackgroundTransparency = 1
            local lbl = Instance.new("TextLabel", empty); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
            lbl.Text = isScanned and "Không tìm thấy server phù hợp!" or "Chưa có ID nào. Bấm 'Lưu ID SV Này' hoặc chọn ô bên trên!"
            lbl.TextColor3 = Theme.TextDim; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 9; lbl.ZIndex = 10
            return
        end

        for idx, item in ipairs(listToRender) do
            local row = Instance.new("Frame", svScroll)
            row.Size = UDim2.new(1, -6, 0, 25); row.BackgroundColor3 = Color3.fromRGB(20, 22, 31); row.ZIndex = 10
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

            local infoTxt = Instance.new("TextLabel", row)
            infoTxt.Size = UDim2.new(0.56, 0, 1, 0); infoTxt.Position = UDim2.new(0, 8, 0, 0)
            infoTxt.BackgroundTransparency = 1; infoTxt.Text = string.format("%s (%s)", item.label or ("SV #" .. idx), string.sub(item.id, 1, 10) .. "..")
            infoTxt.TextColor3 = Color3.fromRGB(195, 205, 220); infoTxt.Font = Enum.Font.Gotham; infoTxt.TextSize = 9; infoTxt.TextXAlignment = Enum.TextXAlignment.Left; infoTxt.ZIndex = 10

            local pickBtn = makeSoftMiniBtn(row, "Lấy ID", UDim2.new(0.57, 0, 0.15, 0), UDim2.new(0.19, 0, 0.7, 0), Color3.fromRGB(175, 215, 240), Color3.fromRGB(30, 42, 54), Color3.fromRGB(75, 125, 160))
            pickBtn.MouseButton1Click:Connect(function()
                clickAnimate(pickBtn); jobInput.Text = item.id
                if setclipboard then pcall(setclipboard, item.id) end
                MakeToast("Đã Điền ID", "Đã điền vào ô & copy ID Server!", Theme.Brand)
            end)

            local goBtn = makeSoftMiniBtn(
                row, isScanned and "Vào" or "Xóa",
                UDim2.new(0.78, 0, 0.15, 0), UDim2.new(0.19, 0, 0.7, 0),
                isScanned and Color3.fromRGB(170, 225, 190) or Color3.fromRGB(230, 165, 170),
                isScanned and Color3.fromRGB(28, 48, 36) or Color3.fromRGB(48, 28, 34),
                isScanned and Color3.fromRGB(70, 150, 100) or Color3.fromRGB(150, 75, 85)
            )
            goBtn.MouseButton1Click:Connect(function()
                clickAnimate(goBtn)
                if isScanned then
                    MakeToast("Đang Vào", "Đang chuyển sang Server đã chọn...", Theme.AccentOn)
                    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, item.id, player) end)
                else
                    table.remove(savedServers, idx); saveServerList()
                    svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU (" .. #savedServers .. ")"
                    renderServerList(savedServers, false)
                end
            end)
        end
    end

    local function fetchAndShowServers(sortOrder, sortByPing, titlePrefix)
        svListTitle.Text = "⏳ Đang tải " .. titlePrefix .. "..."
        task.spawn(function()
            local scanned = {}
            pcall(function()
                local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. sortOrder .. "&limit=50"
                local res = game:HttpGet(url)
                local data = HttpService:JSONDecode(res)
                if data and data.data then
                    for _, s in ipairs(data.data) do
                        if s.id and s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then
                            table.insert(scanned, {
                                id = s.id,
                                playing = tonumber(s.playing) or 0,
                                ping = tonumber(s.ping) or 999,
                                label = string.format("🌐 %d/%d người (%dms)", s.playing, s.maxPlayers, tonumber(s.ping) or 0)
                            })
                        end
                    end
                end
            end)
            if sortByPing and #scanned > 1 then
                table.sort(scanned, function(a, b) return a.ping < b.ping end)
            end
            svListTitle.Text = titlePrefix .. " (" .. #scanned .. " SV)"
            renderServerList(scanned, true)
        end)
    end

    tabBtnSaved.MouseButton1Click:Connect(function()
        clickAnimate(tabBtnSaved); highlightFilterTab(tabBtnSaved)
        svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU (" .. #savedServers .. ")"
        renderServerList(savedServers, false)
    end)
    tabBtnLow.MouseButton1Click:Connect(function() clickAnimate(tabBtnLow); highlightFilterTab(tabBtnLow); fetchAndShowServers("Asc", false, "📉 DANH SÁCH SV ÍT NGƯỜI") end)
    tabBtnHigh.MouseButton1Click:Connect(function() clickAnimate(tabBtnHigh); highlightFilterTab(tabBtnHigh); fetchAndShowServers("Desc", false, "📈 DANH SÁCH SV ĐÔNG NGƯỜI") end)
    tabBtnPing.MouseButton1Click:Connect(function() clickAnimate(tabBtnPing); highlightFilterTab(tabBtnPing); fetchAndShowServers("Asc", true, "⚡ DANH SÁCH SV PING THẤP") end)

    btnSaveSv.MouseButton1Click:Connect(function()
        clickAnimate(btnSaveSv)
        if game.JobId == "" then MakeToast("Lỗi", "Không lấy được JobId của server này!", Theme.AccentOff); return end
        highlightFilterTab(tabBtnSaved)
        for _, v in ipairs(savedServers) do
            if v.id == game.JobId then
                MakeToast("Thông báo", "ID Server này đã có trong danh sách lưu!", Theme.Brand)
                svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU (" .. #savedServers .. ")"
                renderServerList(savedServers, false)
                return
            end
        end
        table.insert(savedServers, 1, {
            id = game.JobId,
            label = string.format("📌 Lưu %s [%d/%d]", os.date("%H:%M"), #Players:GetPlayers(), Players.MaxPlayers)
        })
        saveServerList()
        svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU (" .. #savedServers .. ")"
        renderServerList(savedServers, false)
        MakeToast("Đã Lưu Server", "Đã thêm ID Server hiện tại vào mục Đã Lưu!", Theme.AccentOn)
    end)

    svListTitle.Text = "📋 DANH SÁCH ID SERVER ĐÃ LƯU (" .. #savedServers .. ")"
    renderServerList(savedServers, false)

    local function updateTab1Stats()
        local hp, maxHp, ws, jp = 0, 100, 0, 0
        local coords = "0.0, 0.0, 0.0"
        if player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hp = math.floor(hum.Health); maxHp = math.max(1, math.floor(hum.MaxHealth))
                ws = math.floor(hum.WalkSpeed); jp = math.floor(hum.JumpPower)
            end
            local root = getUniversalRoot(player.Character)
            if root then
                local pos = root.Position
                coords = string.format("%.1f, %.1f, %.1f", pos.X, pos.Y, pos.Z)
            end
        end

        local hpRatio = math.clamp(hp / maxHp, 0, 1)
        local hpHex = hpRatio > 0.5 and "#38CC88" or (hpRatio > 0.25 and "#DFB868" or "#E05666")
        TweenService:Create(hpBarFill, TweenInfo.new(0.25), {
            Size = UDim2.new(hpRatio, 0, 1, 0),
            BackgroundColor3 = Color3.fromHex(hpHex)
        }):Play()

        charBody.Text = string.format(
            "<font color='#78B4DC'>• Tên:</font> %s <font color='#909AA8'>(@%s)</font>\n" ..
            "<font color='#78B4DC'>• ID / Tuổi:</font> %d <font color='#D8B870'>(%d ngày)</font>\n" ..
            "<font color='#78B4DC'>• Máu (HP):</font> <font color='%s'>%d / %d (%d%%)</font>\n" ..
            "<font color='#78B4DC'>• Tốc chạy:</font> <font color='#38CC88'>%d</font>   |   <font color='#78B4DC'>Nhảy:</font> <font color='#38CC88'>%d</font>\n" ..
            "<font color='#78B4DC'>• Tọa độ:</font> <font color='#D8B870'>%s</font>",
            player.DisplayName, player.Name, player.UserId, player.AccountAge,
            hpHex, hp, maxHp, math.floor(hpRatio * 100), ws, jp, coords
        )

        local pingNum = 0
        pcall(function()
            if Stats and Stats:FindFirstChild("Network") and Stats.Network:FindFirstChild("ServerStatsItem") then
                local raw = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
                pingNum = tonumber(raw and raw:match("%d+")) or math.floor(player:GetNetworkPing() * 1000)
            else
                pingNum = math.floor(player:GetNetworkPing() * 1000)
            end
        end)
        local fpsHex = fps >= 45 and "#38CC88" or (fps >= 25 and "#DFB868" or "#E05666")
        local pingHex = pingNum <= 120 and "#38CC88" or (pingNum <= 220 and "#DFB868" or "#E05666")
        local shortJob = game.JobId ~= "" and (string.sub(game.JobId, 1, 18) .. "...") or "Private/Studio"

        local activeCount = 0
        for _, v in pairs(State) do if v == true then activeCount = activeCount + 1 end end

        bFpsVal.Text = tostring(fps); bFpsVal.TextColor3 = Color3.fromHex(fpsHex)
        bPingVal.Text = pingNum .. " ms"; bPingVal.TextColor3 = Color3.fromHex(pingHex)
        bPlrVal.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
        bActVal.Text = tostring(activeCount)

        svBody.Text = string.format(
            "<font color='#78B4DC'>• Tựa game:</font> <font color='#D8B870'>%s</font>\n" ..
            "<font color='#78B4DC'>• PlaceId:</font> %d   |   <font color='#78B4DC'>Người chơi:</font> %d / %d\n" ..
            "<font color='#78B4DC'>• ID Server:</font> <font color='#909AA8'>%s</font>",
            utf8SafeTruncate(gameName, 26), game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers, shortJob
        )

        local execTime = math.floor(workspace.DistributedGameTime)
        local h = math.floor(execTime / 3600)
        local m = math.floor((execTime % 3600) / 60)
        local s = execTime % 60

        sysBody.Text = string.format(
            "<font color='#78B4DC'>• Executor:</font> <font color='#38CC88'>%s</font>   |   <font color='#78B4DC'>Phiên bản:</font> <font color='#E09F67'>V1.52.0</font>\n" ..
            "<font color='#78B4DC'>• Treo máy:</font> %02d:%02d:%02d   |   <font color='#78B4DC'>Giờ hệ thống:</font> %s",
            execName, h, m, s, os.date("%H:%M:%S")
        )
    end

    updateTab1Stats()
    task.spawn(function()
        while ScriptActive and task.wait(0.5) do
            if page1.Visible then updateTab1Stats() end
        end
    end)
end

-- ============================================================================
-- [PHẦN 14B] TAB 10: TAB MỚI 1 (TRỐNG - CHỜ THÊM TÍNH NĂNG SAU)
-- ============================================================================
do
    -- Thêm các nút/tính năng của Tab Mới 1 vào `page10` tại đây
end

-- ============================================================================
-- [PHẦN 14C] TAB 11: MINI GAME (CHẾ ĐỘ KHÓA GAME CHÍNH & KHO MINI GAME)
-- ============================================================================
do
    local ContextActionService = game:GetService("ContextActionService")
    local miniGameLockGui = nil
    local savedTouchGuiEnabled = nil
    local lockActionName = "MenuVipProMax_MiniGameInputLock"

    local function applyMiniGameLock(enabled)
        if enabled then
            -- 1. Tạo lớp khiên trong suốt chặn toàn bộ thao tác chạm vào game chính bên dưới
            if not miniGameLockGui or not miniGameLockGui.Parent then
                miniGameLockGui = Instance.new("ScreenGui")
                miniGameLockGui.Name = "MenuVipMiniGameBlocker"
                miniGameLockGui.ResetOnSpawn = false
                miniGameLockGui.IgnoreGuiInset = true
                miniGameLockGui.DisplayOrder = 5
                miniGameLockGui.Parent = guiParent

                local shield = Instance.new("TextButton", miniGameLockGui)
                shield.Name = "TouchShield"
                shield.Size = UDim2.new(1, 0, 1, 0)
                shield.Position = UDim2.new(0, 0, 0, 0)
                shield.BackgroundColor3 = Color3.fromRGB(6, 8, 14)
                shield.BackgroundTransparency = 0.62
                shield.BorderSizePixel = 0
                shield.Text = ""
                shield.AutoButtonColor = false
                shield.Active = true
                shield.Modal = true
                shield.ZIndex = 1
            end
            miniGameLockGui.Enabled = true

            -- 2. Ẩn nút di chuyển cảm ứng (TouchGui) của game chính trên Mobile để tránh bấm nhầm
            pcall(function()
                local pg = player:FindFirstChildOfClass("PlayerGui")
                local tg = pg and pg:FindFirstChild("TouchGui")
                if tg then
                    if savedTouchGuiEnabled == nil then savedTouchGuiEnabled = tg.Enabled end
                    tg.Enabled = false
                end
            end)

            -- 3. Chặn phím di chuyển WASD / Space của game chính trên PC
            pcall(function()
                ContextActionService:BindActionAtPriority(
                    lockActionName,
                    function() return Enum.ContextActionResult.Sink end,
                    false,
                    Enum.ContextActionPriority.High.Value + 500,
                    Enum.PlayerActions.CharacterForward,
                    Enum.PlayerActions.CharacterBackward,
                    Enum.PlayerActions.CharacterLeft,
                    Enum.PlayerActions.CharacterRight,
                    Enum.PlayerActions.CharacterJump
                )
            end)
            MakeToast("🔒 Đã Khóa Game Chính", "Đã chặn chạm & di chuyển game chính để chơi Mini Game!", Theme.AccentOn)
        else
            if miniGameLockGui then
                miniGameLockGui.Enabled = false
            end
            pcall(function()
                local pg = player:FindFirstChildOfClass("PlayerGui")
                local tg = pg and pg:FindFirstChild("TouchGui")
                if tg then
                    tg.Enabled = (savedTouchGuiEnabled ~= nil) and savedTouchGuiEnabled or true
                end
                savedTouchGuiEnabled = nil
            end)
            pcall(function() ContextActionService:UnbindAction(lockActionName) end)
            MakeToast("🔓 Đã Mở Khóa Game", "Bạn có thể điều khiển lại game chính bình thường!", Theme.Brand)
        end
    end

    -- Tự động mở khóa & hủy lớp khiên khi reload/dọn script
    gui.Destroying:Connect(function()
        pcall(function() ContextActionService:UnbindAction(lockActionName) end)
        pcall(function()
            local pg = player:FindFirstChildOfClass("PlayerGui")
            local tg = pg and pg:FindFirstChild("TouchGui")
            if tg and savedTouchGuiEnabled ~= nil then tg.Enabled = savedTouchGuiEnabled end
        end)
        if miniGameLockGui then pcall(function() miniGameLockGui:Destroy() end) end
    end)

    createDivider(page11, "CHẾ ĐỘ CHƠI MINI GAME")
    createToggle(page11, "🔒 Chế độ chơi game (Khóa game chính)", "MiniGameLock", function(v)
        applyMiniGameLock(v)
    end)

    if State.MiniGameLock then
        task.defer(function() applyMiniGameLock(true) end)
    end

    -- Bộ giải mã Base64 nhẹ để hiển thị đúng ảnh logo Mini Game trên mọi Executor (Delta/Arceus/Fluxus)
    local function decodeBase64Bytes(data)
        local okCrypt, dec = pcall(function()
            if crypt and crypt.base64decode then return crypt.base64decode(data) end
            if base64_decode then return base64_decode(data) end
            if syn and syn.crypt and syn.crypt.base64 and syn.crypt.base64.decode then return syn.crypt.base64.decode(data) end
            return nil
        end)
        if okCrypt and type(dec) == "string" and #dec > 64 then return dec end
        local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local cleaned = data:gsub("[^" .. b .. "=]", "")
        return (cleaned:gsub(".", function(x)
            if x == "=" then return "" end
            local r, f = "", (b:find(x, 1, true) - 1)
            for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i - 1) > 0 and "1" or "0") end
            return r
        end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
            if #x ~= 8 then return "" end
            local c = 0
            for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2^(8 - i) or 0) end
            return string.char(c)
        end))
    end

    local function loadCustomMiniGameAsset(fileName, b64Data)
        local getAssetFn = getcustomasset or getsynasset
        if not getAssetFn or not writefile then return nil end
        local ok, uri = pcall(function()
            if not (isfile and isfile(fileName)) then
                writefile(fileName, decodeBase64Bytes(b64Data))
            end
            return getAssetFn(fileName)
        end)
        if ok and uri and tostring(uri) ~= "" then return uri end
        return nil
    end

    createDivider(page11, "KHO MINI GAME")

    local gameGridHolder = Instance.new("Frame", page11)
    gameGridHolder.Size = UDim2.new(0.94, 0, 0, 114)
    gameGridHolder.BackgroundTransparency = 1
    gameGridHolder.ZIndex = 10

    local gameGrid = Instance.new("UIGridLayout", gameGridHolder)
    gameGrid.CellSize = UDim2.new(0, 92, 0, 108)
    gameGrid.CellPadding = UDim2.new(0, 8, 0, 8)
    gameGrid.SortOrder = Enum.SortOrder.LayoutOrder
    gameGrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        gameGridHolder.Size = UDim2.new(0.94, 0, 0, math.max(114, gameGrid.AbsoluteContentSize.Y + 6))
    end)

    local function createMiniGameCard(order, titleTxt, assetUri, onLaunch, imgBgCol, fallbackTxt)
        local card = Instance.new("TextButton", gameGridHolder)
        card.LayoutOrder = order
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.Text = ""
        card.AutoButtonColor = false
        card.ZIndex = 11
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
        addSoftGradient(card, Color3.fromRGB(26, 32, 52), Color3.fromRGB(16, 20, 34), 135)
        local cStroke = Instance.new("UIStroke", card)
        cStroke.Color = Theme.Brand; cStroke.Thickness = 1.25; cStroke.Transparency = 0.2
        table.insert(RGBElements, {Type = "Button", Stroke = cStroke, DefaultColor = Theme.Brand, UseBrand = true})

        local imgBox = Instance.new("Frame", card)
        imgBox.Size = UDim2.new(0, 80, 0, 80)
        imgBox.Position = UDim2.new(0.5, -40, 0, 5)
        imgBox.BackgroundColor3 = imgBgCol or Color3.fromRGB(245, 248, 255)
        imgBox.BorderSizePixel = 0
        imgBox.ClipsDescendants = true
        imgBox.ZIndex = 12
        Instance.new("UICorner", imgBox).CornerRadius = UDim.new(0, 8)

        if assetUri then
            local img = Instance.new("ImageLabel", imgBox)
            img.Size = UDim2.new(1, 0, 1, 0)
            img.BackgroundTransparency = 1
            img.Image = assetUri
            img.ScaleType = Enum.ScaleType.Fit
            img.ZIndex = 13
        else
            imgBox.BackgroundColor3 = Color3.fromRGB(24, 52, 42)
            local fb = Instance.new("TextLabel", imgBox)
            fb.Size = UDim2.new(1, -6, 1, -6); fb.Position = UDim2.new(0, 3, 0, 3)
            fb.BackgroundTransparency = 1; fb.Text = fallbackTxt or titleTxt
            fb.TextColor3 = Color3.fromRGB(235, 205, 105); fb.Font = Enum.Font.GothamBold; fb.TextSize = 10
            fb.TextWrapped = true; fb.ZIndex = 13
        end

        local lbl = Instance.new("TextLabel", card)
        lbl.Size = UDim2.new(1, -6, 0, 16)
        lbl.Position = UDim2.new(0, 3, 1, -19)
        lbl.BackgroundTransparency = 1
        lbl.Text = titleTxt
        lbl.TextColor3 = Color3.fromRGB(202, 212, 228)
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 8.4
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 13

        card.MouseButton1Click:Connect(function()
            clickAnimate(card)
            onLaunch()
        end)
        return card
    end

    -- Ảnh logo Rắn Săn Mồi Pro nhúng trực tiếp
    local ranSanMoiLogoB64 = table.concat({
        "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",
        "f//Z"
    })
    local ranSanMoiImgUri = loadCustomMiniGameAsset("MenuVipProMax_RanSanMoiPro.jpg", ranSanMoiLogoB64)

    createMiniGameCard(1, "Rắn Săn Mồi Pro", ranSanMoiImgUri, function()
        task.spawn(function()
            MakeToast("🐍 Đang Mở Mini Game", "Đang tải Rắn Săn Mồi Pro...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/r-n-s-n-m-i-/refs/heads/main/ransanmoi.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Rắn Săn Mồi Pro (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end)

    -- Ảnh logo Cờ Caro X/O (Bản vuông mới sắc nét) nhúng trực tiếp
    local coCaroLogoB64 = table.concat({
        "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLCgkKyEkJST/",
        "2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCACMAIwDASIAAhEBAxEB/8QA",
        "HAAAAwADAQEBAAAAAAAAAAAABQYHAwQIAgEA/8QAQhAAAQMDAgQDBAgCCQMFAAAAAQIDBAUGEQAhBxIxQRNRYSIycYEIFBVCUmKRoSNyFjNTgpKiscHRQ3Pw",
        "NGN04fH/xAAcAQACAwADAQAAAAAAAAAAAAAEBQMGBwABAgj/xAA3EQABAgQEAwcDAwMFAQAAAAABAgMABBEhBTFBURJhcQYTgZGhsfAUIsEy0eEjQvEVJFJi",
        "crL/2gAMAwEAAhEDEQA/AOVsa9BJJAAyTrKy224QCrlP5ummqn2VU1UWVXDGUYMcAeMndBWrZIyPmflpxK4ct79MCvzSGR95pWAFJo0qu1WPS4CA5JkLDTaS",
        "oJBPxOw+Ot2vWlULeqCIMkMvOuJC0GOvxErz5EdTnRixKBHqFQelyqsmnIhBLmUkeKvJ+7kgDHcnpkbHOqPMuBtNIk1yiNNTHI4UhLhGFpSD7WFYB9dsZ0+k",
        "MDDzRcXbbaFU3ia2XghAqNepyvlEQegPxpCo8hh1l1J5VIcSUqSfIg7jXtmEt0+yknRuoV+dclYXUp6+Z4oAKh3CRgZ+Gw+WqHw1hsuxJzU+mNTGJDJQ0+lh",
        "Kiy7kcpJ6pHnoV5iXZQXFrsNd4PQp9whKU1O1YnlMtmRUkLbZaUpxKStIA646j/zy19/onMbfQ2phYKjsCNdL8NLdp9v3BDhOxo5qD7f1lbj2OSMzzFI5Un3",
        "3FKBAHQAEnsCQrUSDJ4mKtohmoqRDXUUuraS07HCCn2FkYStJCtjgEY3z2oj/apoPrbZHEBWm9tabe+lbRYm8LHCO9NDr50hO4R8KYLchkV5lT70lHOzAaGX",
        "lJ/GfwI/MrA7DOtvjFw7p0qUuJCp4ptTZbLojc/OiQyPvtKIHNj7yeoO/Q50+8FJj6oVdmqZZXDXUH1N1rODUUBRIVk9UISeQH3fY9nbQzjpU33mqZTokNx6",
        "pzpiW6ZKCwgRZPZXN22zkHZQyMHO1Qcx18vpFT3leXCBmf5remlYZNJbKi2Ejgpv8v8ABtHL4syYWJkgsrCIyfaOO5OAP30FVQJPtKLaglCSpRx0A12HGpMK",
        "S4/awhLmypvhzH2mG0ISy3uErW4ogJClBRCRk7dNKnEa1qbTbZqVLpkVpMhl5Imc+C8ztzIAI95tQyoHHUdiDrT+zOMSk84lqa+1RpQaXpmd75a6RWsYk3pY",
        "ccsOIVvuBvTaOU3WiCdtffqq1O8oSfjotKihp1QDfMRndQ/21ieyipcyweRKhgHtp/M4f3aVLIy/mBpVwOOJScjFGtXg5TxbKbkuqrJp8Z7eNFRjxn05xz77",
        "JTnueuND6zw9oU6G7Ityc6440knwXVJX4mOwUAMK9CN/PTNfqHLupcU0t5CWlMx/CSV4SAhoILeexBGfn66D2za0606bLqNXfaaSeUpaS6lZSkHJUrBIHYAd",
        "STqlJn3DVYIsco1dOCyyFJlnGftUK8f/ABt8rXwoIkTqChZSR01j1u1JQdlOOJAwpROB21pkaYutnOM0cASspGkZ2GluLASCTpojz67RohprLsmO2pXiOIBK",
        "Qo4wOYdOnn561LZSuPUWZCGW3fDVzkOJCk4HmD1GrJVqPN4q1MVacmBRIi0JCVKbDYVgAZSlIKldOuPnqzYdJTKVBSRRFLqrS+w3hRPzMohol9QqDYGI54Qf",
        "US46w04eqkKxn44GNNFuW7WnozsGmz0qYk7uNNOjK9sdDg9NOs3g5R4CwhFeQ8rzVGcQg/3sHXmHakmjSmkIjJcbURyrSedKvgRq1SbKP18V9Mx70irzmNNK",
        "QUsqHiARHukcCKw9T5D64DjIASOZ4cgA6kknoAB103cPrLctioJlQq/R3sbLbZloXzDuCM4OjVdlO1xMGw3pTyKbDaE+urbWQUtDBDIP4lEpQPVaj9zSZcN6",
        "8PaTU/s160KZhpIBRAiqSpkdgpxK0qKsepOkk4PqmFMvIHCdANNLk5nOmg1vBeGPPIKJgrVxm9KDx8NOtYp/FWlRZtDpN1NwxDl02eww6tlWErjPOpbWlWOq",
        "eZSFYPdOiFzUm3bvpVJqFaptNnvNoGPrCApSFYwoeeMg5B29NQ6uVjhzUKM5Io0upwpzS23kwZst8xn+RaVFtYUFHBAI97bQ5z6SV5x4qY0VuntxEkpSGgjB",
        "PXqU79fPWPY52OnFLBka2BuKA52FidzenhGgYZi8u8gh48JByPFqL/2nlF2vidPh0CCumQIdSpbZLUuDzFtOOXDeQkHLYO3JjGSnORkaCtUGdUOH0Ok3awtD",
        "4QOUIe/jxwk5ZJcHR1AxuPIZ76QKD9K25IDRE6jJlDGApCUn/QjWR76RdGrbw+06UISid1NhTah/t/m0knsKxSXwxqS+mIUhZWV0+7levM1tU22hrJJllTRd",
        "70FJFKcVvIgRR6PDboTsu8axWKnWKuqOiI09IDbKSkZCEBtsBJOVH2jk7nppVphrd7yJN1SYqWobsN2BHS2eZU7+J/WY7NpUlXITuSonYaEXvfdNrFBadpFS",
        "dcgo5GjlA8VlTquQrAHvlKeYjHfBzqj03jlwyYorFDpFfRRPqrCIzAlxHGyltKcAc3KQPjqHB8OmnlmccBKwdjpelLcvxekFTi2pbhaQM8+Q035k9Yhs+wPq",
        "VSIrbjdNbdOwd3XjPXlG+PiNBeKFq0qiXFLbp1Qbmsc2UFpJSBsNiT/tqgXNaarolOzqLWYdZU6clUaUh0/oDn9tC6dwnqlTqKGKqsxA4vBW+lQxnz219DJx",
        "+WRJhyccBVS6QKCttDU2iktdnphyc42DRA519v8AMSmDcNRpyCww4UtgEhPljfXn7Ur12To1KbcXIcecCWmCoIRzeZ6AYHc9Bqg8QeGjNs159iHLYfYQpSUq",
        "QSdsY8uukSm+LblajVBPIvwVe0kK6pIwR+hOq6w1hkyUvtihUb+l6ZRZ5xWMNy/d8ZKALX8vCNS5bJrFsEPS22nGSrk8ZhwOICvIkf8A4e2gDzQSoEbBQCse",
        "WqrCFFpVMrMt6rMzqXMbUpuCteHA6dwPkcdPLUqkOF11Sz30disi0wAUnPT89DFRk5lbnElYuNcvhGsWzhda5qMZKYUNDkg4ckTHkc6IyPuoQnopZwTv0GPj",
        "queBBtmbEpaIL9buSakKj05Kx4hT/aPL6Mtjrnrjpr7ZgZti2bXp8NCUGpsolyH8bhKjjb1PTPYD10hwOLUnh1xDueoTYoebqlSdS3JUkbttLW2W+YgkBJCS",
        "B0z103dcedBbZA4QLCtK0tc6Cx28M4oSZZudnFuTIJCafaNa770ArTbc1il3LSL2pfLmbbleUEBTtEah/VVIBG6WX+Ykq8ufr5dtJVJmxac5U7kpkx9bNLaW",
        "7Lo0tHJKYdGyUOtn7vMR7Y2wD0O2nGkXFCuVlU+HMEoLPM4Ve+kn8Q7fHp5HXuvWzAuVbMxx5+nVeMMRqvD2kNflX2cR5pV2zg6gafcl6tvDPOgA9PznrU5Q",
        "MvEZJUx3cy13exA00Ctxz8qCFOlUyp0izZUyepH2rUlfadUfkK5ENKOfCbWo+6lAUVH8yyOuBoJRuEaq1QzW4NJhVBh9fN9oVua7DcqCzuVsNpHsN/hLhyeu",
        "ANUCn2VW6+8KlxIn02TRqe4DFp9OTytVN4bh95J6n8nQHOwGyjFZq71Sf5l4SlPsttJ91A8gNRmcW4eBumdSdOgy/jK9oZzOItSAK1qC3F3AGQTp4e8c81nh",
        "6FplKpDEyPPhf+uoszBkxh0C0kbOtkkYWnzGQMjIK7aRSafXIlFmB0RaalDM1yMAVlw+08U52JBPLv8Ah1VazfDdU4i2hSqQUS6hBqjaFSUAEpaUeVbPP1KM",
        "ZyOmenTSZOfj2hetXnVy1Zc9hbrioypDKuVKuYkHChyqz5nIHXRKm6/YsAG1R86fCKk5mZWopcobgkC1a2Fq9bVj5W+BZmfUplnTWlRZCQT40jACSMhwKPUd",
        "iAMg9B5LN4WhMssx2W7li1KQsEPR0pyWiPRWSU/HB9NOtA40vTq2pmuRo0SlvI8Not+19XI6c+OqSNjjp20u0Gi0Sr8Q0mlqeeorLqpry3UnIZaSXHE5O5Hs",
        "lIJ65Gu0sJQFLbt/5JH7e1845JvTqVlubySKi1a10KsqjkLwFl0aowK+zTI0Fp+a0lvxWmGyVKeKQVJAT0xnG3kdUtN3XxT4YFbtp+XEbTgofQl9KUjtyuJV",
        "gDWjZNZdkxa1UIUhtm4Zkhx3xFKwpIUOYAHsOYnPwGdtfrVpF+IrIqFXkvIhBRLq3nAQvY7IwdznHTbvqqz/AGjeRMLYShJSk3qK1OtI1DDux0tMSrLs0pXE",
        "sWKbAfPggjQq/wAOrsqMaBNsiCzMkOBttUdlUY85O27SgB8eXTFDm2fHfLVAv24KItBKfAM9MlnIP4HQnI+elqhUuPKuu4LipjSVNUyG440Wx7KpLiQ0nl/v",
        "rUr+7pdb4V1ZamxOWzB8QZbRIV/EcHmlsArV8k6aOz0oqWC3LAgWrbyNRtChjs3iLM4tthZISaVNPzypasVhdMqtSSFGsWncSCckzIjkJ1Q/na5k5+J0NqfD",
        "O35MN+ZcFIqdAjNDK50J1uoxUDzUUe2geqhj10nMcJanT8OxplUZUNwpumTEj9QjP7ae7ZqFVo1n11MiqR6rLjxJI+rBRL5bLRAC21gLI5j3T01Vy1JLUVSy",
        "yk56UPtF2YXPttFDqgfL2y8wYjd/cJ5duxPtaAtupUV4/wAKfFV4jZ7gKxgoVj7qgNTFxspWQRro/gu/LM+DbchpT8OWylicyrdDrSs5J9U5yD2xqS31aYo1",
        "01CAwoOIYeW3zDbPKsp/2z89e8PnFTFW15iA8dwQpo42mhoCQOddNwRQ6ajYdRcNGIt58HaEtJCahT0rjBZ7hKyQD6YI+GplxGsg1ic+h9H2fU31lanHQfqk",
        "9QHvLI/qncYBWnY4GRvnQThDfM2gQFssl11phRVIjIVhS2lEHxEfmQrf1CiNWZ696J/RuRcFXcbk09vCEOMD25Dh91nwz0WfLGOp1dUsOMAuEcSFGo3BOn8a",
        "jxpg04p9uf4pdNFmx2NMq7GlL9bgiOV48+5eGta5AZMJ9k5LDhwQk9wdwpJ8xkHXTVnVurVW249VrdKVSlPY8JLp5VSE498I6pHTrtuMa1qPZKVvI4icQ4jT",
        "TrQ5KLb5T7EQdUlST1X3Ofd6nJwEj61c0uqzXJUhwlajsAdkjyGuSqVzNW03QNeeyeXpsI67U9y60htaR3xFSRp85w2OVFCxgK2+OkHi3Urkg20t6hRFuRlA",
        "iZJZPM5HR/KNwkjqsfDbS5VeKcOiVxmmuAup3D7iVbtnsB5kd/066f6NcLchhqbCkpWhQ9lxB2PmP+QdHGUXL/eihI8aHnsdRXrFVYlHsNdamn2+JBvfX5mK",
        "xJ7AbVZMT+lU5hb0pbBcgJ6oC1goDiyPeUElWEg4T33OATpDL8Smqr1au2o0aO6OdiPHcWougnuCcJB3xsdNdbh0yJDqEymtxmGuVUmbRHyUxJnKMlbBG7D+",
        "M4x7KumO2lC5qjbzSo1IrIfMLwGZEKSnYrZWgFB7gKCTykYIyO2q92imJhqWCmAQSfuOZpuPP5em09imsPxKZcdmVBRI+wKsK7EH+ajpG25ObrMB6ZSpVNrg",
        "YBK2KnTmVrIAycLSlKs439dFrYuO24tkVesTrWiQy+tNLxT3nGy+FjnWBzlQTgJTnH4saSZV0W3QYC4FrMvuyJA/iyHTnBwRnOB0BOBjv31kuKNLao1sWtGa",
        "cclOsmc40gZUp6QcpGPPw0t/rqLsw9MPoWHySmoocidTl4Dxhh2ykZBhbSZUBKzXiCchTIx9qdDttptips/0roTcgnwH3o6Hm1fBQKCf015YpL9b5YjN/wAJ",
        "9pRALMkuxVK+PMkp/fVNotPdNqxqJersGU88Qy014/trSkewCf7ROMDlJ229NDKvVW4VbYt1i2oMGjQ0GoqeCAfGQ0krPIeuTy8pKiTuQdMsQk5NQXMOoFQC",
        "a9PU7fmEPZrtDOOTScOZWqhOQUOHh1IJ9QIofDOix7UpjlIUqM3yONrnzEkOBKuXmQy2eil8qipSuiQodzsUuafT4TD5oikQWCOZ+SV8i3fVxw+0fmdT9+sO",
        "QafToi3CXRFbkvn8ch9IedUfmsD4JA7amfFi85jqoVJaUrwi34xSDgLUSRk+gA/189Za665MOcIzPykbOZANpE68aJtbfa2+VNuZzZqpd1GVKUgViO45nGQV",
        "dfiRrei1lx8NCUoz46DzN+I4eZv8zbgPM2r1SR6g9NQNlt2U5ymQvJ/C0Cn9Ouqjwzp1SXSqm3KQrw4chtttW/KStBUeXPbAScdsjUruHPS9CrWGEhjDE7/S",
        "W39uQNs9rZHYxZ6BddNtuHU32okZ+rLiePGnFsIU+wCErC0jbxWyRzcuAsFKtsnXL92VpxddkrS54q1qK3Vq7rJJP6Zx8tUyvVM0ldOdC8KjzElX/bWPDdT8",
        "0K/YajlxQ1w63MjK3LTqkfoSNPsBbDhWoaadYQ9pKyDRCM1kHirelCAPQ/igir8JuHciqoRcS31sRWF+HhBwpxzGeX+XHX441vXlVW5ttUKdR47cF2JWXny0",
        "F4Qp1tCVNpJ7KUEqx5kHGqrwI+y5lkQ6Y64lCnGVSFHIHKorUnm/bHyGtC6eGsem1KpLjNMuRqkjkciSE88ZxXMDznuD1I8icgjV9+sbLy5Zy3D+nYjI161r",
        "yj5xcmCiZVOvXRdI5EEg1HOtQfCoiaw+MCbuW3Hrb7rEmOktNlxRUEJz0V3P8w+Y0Ovm6029ESxFdbdnyUczam1hQbQfvZG2T28uvlolenAyBRQ1VpNfh0aA",
        "8coRUH8yEf8Aa5QVPJ8hgK9TrHSeF0Ce7HkN0O/7lbaTjxhTExo7vcBJdVkozvjAz6aPZnZdtrjqBnTavt60OwFoas4TLvupmWwopzofTO/zaJE3bsmoIS6X",
        "21THx4jcVRIcdR+IE7Ansk7kb9xkjal2VW1JWylrjc3I62sHGR2UOoI/UeuqPVuGkKA+7OrtMvukJWeZyXKpSZDKR3yppXsj5dNBa3QwqEaqiYxVITn8IVan",
        "ALOMbNvNrAJOOnMAoY2J14l0MhRdlnOIn9XPzsehNdQQaktZtZ4e6mUVSfTp8r1yHy6LqVdsiFSLeWoGbyJdUVDIWTjkyOwxknbYZOANeLou+Cam1T2KVS6n",
        "Taay3CjuSWSFrQ2kJ5uZKgdyCfnratm0YsWgvVQT2qVCVmMqq1M+H73vNstoCiSR7xGTjbIB3wi3uH4Tg8QIanP/AIUjl/Xk12+FOUCrUtS5pvlW/rTyAEu0",
        "y0kNtJPCnkak7/iN+y0WZdVbg0p22ZcKRJdS2lcSeVNjPUlLiScAZJ9roNb17vWZc1wSanCumXTZCljkD0FRbQEgJSErbUSAAkY9nprfsuw/s+Y9UoFQhSWn",
        "oLyIc5pz+CkrBQpwk7p5Ec5IIyNalP4d06oNJfpNsXtcUVRIROjRUR474BxzNlZJKfI7aHUptg/evh0z888shtkY9MLEy6oM1PDny84VplqVGtTvr7F10qrS",
        "woKbcFQ8J1JHTlS5y401NC+qqp6NWKatLaqfJZbW01zJccUyU85WnI326HGtmXw3ZjNFTvDXiE2kdVMhl8j+6kaF06nUGJUPBpVzT6HVUDmbp9bjLguLX2Tz",
        "55OvmRoOacZm2VstOglQpufz+IsmCFqXm23ZpFAnI0yrbSPzVxfbUCLLC+ZxLDTTo7gpQEpPzAHzB1oVKkwbhDP1pamX2Mhp9KOf2T1SpORlPfYgg+ecaA3H",
        "EqdrVV6QllyJlWXWVJ2YUrcpUO7ZO6VdN8aY7cj1ir0/7Rdo7kWCNvrrzqGY5+C3CAfgCdZmxhk4l+jaDxCN1GNYW/LfTzpCRa+h2IPtB+y+HlGRLaXLqsAp",
        "yCQ3GdWv4AL5Ug/HmHodWqsW5TKdazLFvxg3GypxTit1qWd1rWr8RwN+gAGMAajlPlMQlpMWdSJ7/ZlqrRkkn5r3+WtO9OI14rjGiVGG/Rqc90ZCDmR5YV1c",
        "+CdtNptmbYQXJpsk8vloSlEo682mTmAUpNbkU8kgetBzhYuaUis3GzToS/EjtuhtTqeillQyR6BIUflpUuJH2lV5E1sey+tSxnv7R/41SLGsmbUnpAQy2y+W",
        "Fl1b6sN09gj21uq6BxQ2x2GR1JxNLwmQ26yqPTFr+ox0BplZ2U4kZ9sjzUST89SdmSGlLUvMwP2qKVMgu3BI68ulRXrnSG/h/ddRjQmWae/4U+CpSmM7pdbV",
        "77ah3GRnGrXCve4Kg5DtmgwGlXRLZEh8SVeJFo7H9s5kZyQQUoPmOuQNRzhnSY9Kjz7mqDYVFpMdUopV0Wse6n5qxroXgxaL9ItFup1HK63cRFUqLyvePPu0",
        "18EpOceajq54vMttsIQtIK/me+9NztURgktJMPzq3AmoR7nMdNepg7aFg29arxqsxT1fuBzd2rzwHHlK/wDbB2aT5BPbqTo3LC56+daCoeuTjWhetfh2Pa0+",
        "vSwFIiN8yUZxzrOyU/M64iu/itc91VVyXNq8sAqyhhlRShodgEjYaQS0t9QFTLzlBlU38AKj5kIsqgpX9MCO6mmhEytKyxyglSgrlAHcn01yzdnES26ZxcnS",
        "qfGaXbdQbTCqaYzQSh9YGS6lPTmzuDtnHrpKVxluh6zX7ecqzrkZxQ5nFK/iJRg5RvvgnGwONaHDCy5nFG9KdQGuduEVl2S4OrbI3cWT+IjYepGmHA3h6S6V",
        "hSlZU2rcmnSnI5VNeEdUsX0FpwUTkfnt8r0vwYov2/zX9VICG4KUqhW3TFpyhhgHC3yD95Rz7XU+12IxUixLc3WWyk/c8JPL8MY0m8ZU3ZbXD9MqwPBgppXL",
        "4qEISVsw0JxhsKBG2BnvjpqQn6RfEC/00S2bQp7EKvPkJkSGglX1hYz7oWMNowOZWc98EDqsUl2bJfNDvXQfP3ghLISAhNgMqQM4nVB7hPKvC0W2Vpg1pKZ1",
        "JUOjCXVAPJHpgKT8hq9cFoyapwlthaiVBEPwsZ29lahpH+lTZMmscOKfcLqWnKrROT62pgHlU24Alzl78ocwR6E6dPoxSRL4NUXJyW1vt/o4f+dcmJ5TsrfM",
        "FPsoftHTUo2hZIH6jfyH7R4u/iHZ9iXAxQ63JkQ5T7KX0LSzlHKSQNwc9Unto9VKDSrxoyWKnGi1ulyEBSEyU+IMHopCveQfVJBGg3EzgLSOKF2QK3V6pLYj",
        "RIwjqiRkJCnsLUrJcOcDfGAM+unluJS7ZorMZrwYNNgMJaRzrwhptIwMqPoOp3OhHJhpaEpQCVa7eGse/p+A8QNI5juilzOHN0w7Sh0pVzOTwldrmYeZUQqU",
        "UrZeP/UbQdwD7OME7cwNXpXBqi02GzNu58XdXykBS5oK4sf8jTOyEoHQZHboOmg1m3RSuJnHKVUaeA9CtqlOMxXiPfddcCVLHltkD01Uq7KZpNLmVF8EtRGF",
        "vrA6kJSTj9tGvzMylSWFKOQ630J9/W9Y8inASP8AHTasJsuzrflN+E/adtONfg+zGk4+BSAR8jpWn8M3aQhcixnjCcBKl0Ge6p6BLz1S2pR5mVnJwrPpzJ1D",
        "al9Ii+JdbVOYq31djnyiE2AG0p7Jxjf55OumeHF0tcQ7Mi1sNpQ8rLT6ANg4nrto1zjlhVKwd6ZeIyPvECVPsrCgTy/zmDEaum7Axa7ppsByJT1KXEm0p3KV",
        "wpY6pexgrIwSknYjO2QdQaa+5JkuOrOVKOTrpXjXCjQK5FlkIQxcSPsuok7Avt4VHfP5h7pPkPXUJrloT6PUnYcpgocRg47EHcEHuCNwdcaw1sp79hNCcxt0",
        "5fDDqe7TOTrbbTysvU5VO53/AJivcQqdAoHBctRJHPIkTo7U1KPdSnKlYz36b66Ui1OO2htLRSGw2gIx05eUY/bGucKtTV1fh09b2E+NOipmNKPVcgLBaRn1",
        "AKR6r0R4S8U2K7Q4dJqMkM1aG0lgBxWPrCEjCSCfvADlI9PjozEpBb7qr1p7Vz6Cw6UihYPN91JlxN6KPF6X1ikcaqNMvywKlRaSUrqBLb8dkqA8dSFZLYJ2",
        "yRnGepAHfXI9E4Q39W55gxrRrKXgohxcmMphtvfqpawEj9ddcCpJJws7+R1lVWBgJLq1AdAVE40pXJO8IQg2HKGrONtpBJFa84mdE+itbcO3H2Lmqr0muyW8",
        "JkwVHwKertypP9bv1zjI6YO+iXAW2HeFsq4KTVCx9tuONltxsZS9D+662r7yVK2PdJTggHGjl039SrYiLkVSYlogZSyCC4v4J7fE4Gp7Yl9pvK7ZNw1Sox4E",
        "WIyqHT4jjuDhagpat/5R8SfTUrOEEDiNyfXn4b5aZxxeKKdQpdPtGv45/DFM4yWtUuJluwqXAuFmkMtyfEkokFQakJxtzcu5KSCQDsc9sDSJXvo40RLVIXZd",
        "0iDVohT48iQ8VF5QOfFQG8lCx2SNsAbggkpf0g71VJnQKNBlFTEZPjuLZX7y1bDBHXb/AH0l8Mbtk0W+qXJeffLZc8NYcXkYV7Py3I+WdTiVS0A33hCs6U3g",
        "luYeMv34AIoTzNI7NrT8arUN+hVF0ymZcUw33VgAucyOUrI7HPtfHSL9GmrLoFhT6HLOH6XVpEZY9fZP/Oh1c4sWfSwsOVpD6h9yOgrPwzsP31P7f4z0Kj1q",
        "45KIc52NUpLUltKAAUrCClZPxwDr0MGUUcJTSuhtz1ptAbc7MKqpKT5eH5jpCtcSoFEn0liWpKGak+uMl0nAQ4E8yQfQ7j9NDeItKpHEG3H6JUnHmOb2mpDJ",
        "IWw52VjPtDsUnqPI4OuZuK/FWmXjQIsSBEnxZEeYmQlx3p7pG2B13/bTxZvGelO2gh64pS2ahFwypKUFSpG3sqHrgbkny751GnDkNrCUWWnY71v+/Lxghb03",
        "3QWUm5yp5QO4Ex5/CfjBKtyvhCPtWKpmM+j+qkAHmbUg9wcEeYOx310xVVRKvTZVPkkmPLZWw4E9eVSSk49cHXH3EjjCbpiR4dPpAYTEkJkRZrhy+ysHcoI6",
        "AjqNwcDuNUSx+PUSqw2otwuJp9RSAkvL2Zf/ADc33T5529e2oVSYdXwpWCsbGpNz5neld96EuKmkNd8toga2y/iI3dHBG9rbrDlMbt+pVVpSymNMgRlvNSE5",
        "2UCkHlPmlWCNdNcI7dkcMuHEal1dSEVR91yXKZCgrwFKwEtkjbICRnHckdtel3g2pkuR5TakKHvNugpI+IONI9z8TabBSpBlJlSOiY8dQUonyJGyf/NtSy2D",
        "O34z9oz0y3gBWMKmiGZdFVna8Lv0hbiRNFGp7asvKmfWAB1AA5QfmSf01lsptmsW+yutJQ69HUuO0p07+Ek+yN+wJIHw0HoFi1q+Kq/d9wYp9Ii+0ZLow2nH",
        "uttg+8R5Dv10JuevsM1QsxuePGbQEstg7pRvjPqep9ToVWNq+pMvIXA16fzGh4R2OYTIceKG4N+RN6deWdBU5iK5bFEb4hcNqZIiu5eRHMF9KVYUlaPdIPY4",
        "5VD1z5aj162vUKdUHF1WN9m1QqKnVuILcear+1QvGGnD95J9knfbpo79HfiF/Rasvx5zwFJdaUuUhXTCRlJH5skAfHXRFZm02+ISZdMkw6g24nKWXQA4geWO",
        "uPhkaeCadbcSsj7DcKH9pOY28DmKRj8xXC1uLZqamvD7kfmx8KAxyNHvq8reQGUVKoNtD3Q6kPIx6K9oY+Gvknizdc1Hhu3C80k9Qw1yH/KBq0Vq1kwlrULd",
        "ideoaTv+2grECV4mI9Ap6T5/VEk/6afIUt1PGCjqRfzCh7RC1j8o4OPuBXqkfgxDp8p+qu5bRKkvK3Lr55lE+iRn99EaPZ11y0pTDtmbMSTkKMVwH/EMDVtc",
        "l3BT0+y7Gp6QN1lKGcfrjGhUq8ITWftW823MdW2HlPH9EAj99LnZL+p3y3vu6/gD3g1HaFxxPCyyD0JPsmEhfBy9Ksplb9IjUtCBhSptRbTny2UrIA8saKU/",
        "gK+HUOTrrobZQcluOl6SSO4PKkD/ADaIr4oWpBJMSnVOqu9lLCWkn9eY/trA7xuuBORSKFS6ePuuOoL60/4zy/5dDlgLXxpUVKtelLjLKvtBDc5iyxwpbShP",
        "/avtUmGij/Ryp09PiqqddmJPVceC1Fb/AMbiln9tEFcLOD9rE/btcYS71U29W1OOH4pZSn/XU+FTvC/Heat1Sp1Bk9W/EWllI/lThAHy0yUih8LaK0DcMqmp",
        "dA9ptDhccB/lbydRYnh0y6jjeeoehUrwFQPSJ2MSLDnA6pTitkAAexPrBhFZ+j3TFcqadBllP3nBIcz/AIlnRSDxG4LsYTCo9utY2BXARkfNaTqb3DXOGKHF",
        "IpNFlS09lfVw2k/Nas/tpdDVEqZP1e01FPmmS2kj9tUmc7HIcq6qfWk8xT/5i64fi008QlmRWrxJPvHSFMvPh/VlJRHhW+6DthuDGX+wGdY7ws2yLmjhMSiU",
        "J10I28DmhOD4FG2fig65rctikuHKaXVoix0LEhp3HyyNbcSXXaKpIpl0OFKekaqtKbHwClZT+hGq2/2MxOvFIToWduI/mkPE4olggzss60NapNPG35jPeXDy",
        "Pa0tL76axGgLOORQQs5/K6n2F/AhKvTRS1K1aNvlEiBQGajJ6pdqbxeSD/20BKfkc6O0rizOp0Qxb1t1btMkDkccSnxozo+Izj0IJI7Y1OaxOpVKuGpptOau",
        "RSFJD7C1AhbWcewSR1GcZ74B1Ow5jC/9jiPGlQyrdJHKHGGTmFoc+oZCVpOoJqPUH5mYer6v+tVh1t6uSFIYbTmPFSAhAGNuRA2A9dSKo1NydMckK6rP6a+T",
        "KhJqaipalKUT7RJyT8TrSXhCuXy1asMw0SaSsmpOsJ+0PaMTnDLy44W05AR+hzFsDlSojmIzjTXSL8mU0BjIejDYtLO2fMHsdJCSQc6yIUc6YyOKvMDhSbRT",
        "ZmSafFHBWKY7eMmW3mDcFWg5/wCkqUspHwOToRJmV2aopcuKa8D2VMO/+bSk08tPQ62Q8vHXT/8A1Jt8DvEX5GkLk4cls1TTxAPrnB+PbSJDmZkpJz1Ut4f/",
        "AGdFWaBbcUBT89Jx2Q0pw/vgaUEVGU0MJdOPI69iY697xHy0cw/JAVDZrzoYjdln1m7hA5fDDi/VrTpyMMwJ81Q7OOIYR+iQo/uNC379dZOKbTKZA8lJY8Zz",
        "/E4VfsBpYeJUvc6xg4OwGhn8UWVcKBQfPCJWsNZSKrqo8zX0y9IJVGu1asJJlzpMgZ91xwlI+Ceg/TWghDhPtuco8s6133VlQGdteOdXnpQ7OJC7pqRDNtBQ",
        "nhRYcoKNymIeChpLznXLm4Hy1mNfmv4S4+oIHRCfZSPkNtBgonfXrmOhn3ETBqpIhhLYjMy6eBtZA5Wr13iy8H6hZZmyVXWHylEd1TZChy5CD2IyT5b9caRL",
        "gqbUSqvqoc2SmNzHkDmxx6gEjSwh5xGeVRG2vqFFR3OdKWcKbD6nCTQ6Q5me0jy2AgVBtrtttXXeGen3/U6ey6yqNHdaeGHEpSUBz+bkIz89CplZamJLbcRu",
        "I0o5UlpPU+pO51qoODtr48hKk82Bn003MuaA8RIGhJIhGrFniCmwKsyAKnxpX1gtT0U4xX+R0JcDZICx1I0tvrHiqwde3HFIQrlOO2tNRJOhZ+dK0pRSlNoB",
        "l2OFSlVrWP/Z"
    })
    local coCaroImgUri = loadCustomMiniGameAsset("MenuVipProMax_CoCaroXO_v2.jpg", coCaroLogoB64)

    createMiniGameCard(2, "Cờ Caro X/O", coCaroImgUri, function()
        task.spawn(function()
            MakeToast("❌⭕ Đang Mở Mini Game", "Đang tải Cờ Caro X/O...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/caroX0.lua/refs/heads/main/c%E1%BB%9D%20caro.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Cờ Caro X/O (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end, Color3.fromRGB(10, 14, 28), "❌⭕\nCỜ CARO\nX / O")

    -- Ảnh logo Dò Mìn nhúng trực tiếp
    local doMinLogoB64 = table.concat({
        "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"
    })
    local doMinImgUri = loadCustomMiniGameAsset("MenuVipProMax_DoMinPro.jpg", doMinLogoB64)

    createMiniGameCard(3, "Dò Mìn", doMinImgUri, function()
        task.spawn(function()
            MakeToast("💣 Đang Mở Mini Game", "Đang tải Dò Mìn...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/domin.lua/refs/heads/main/do-min.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Dò Mìn (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end, Color3.fromRGB(12, 18, 36), "💣\nDÒ MÌN")

    -- Ảnh logo Thủ Thành 2D nhúng trực tiếp
    local thuThanhLogoB64 = table.concat({
        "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"
    })
    local thuThanhImgUri = loadCustomMiniGameAsset("MenuVipProMax_ThuThanh2D.jpg", thuThanhLogoB64)

    createMiniGameCard(4, "Thủ Thành 2D", thuThanhImgUri, function()
        task.spawn(function()
            MakeToast("🏰 Đang Mở Mini Game", "Đang tải Thủ Thành 2D...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/thuthanh2d/refs/heads/main/thuthanh2d.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Thủ Thành 2D (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end, Color3.fromRGB(16, 28, 44), "🏰\nTHỦ THÀNH\n2D")

    -- Ảnh logo Cờ Vua nhúng trực tiếp
    local coVuaLogoB64 = table.concat({
        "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"
    })
    local coVuaImgUri = loadCustomMiniGameAsset("MenuVipProMax_CoVuaPro.jpg", coVuaLogoB64)

    createMiniGameCard(5, "Cờ Vua", coVuaImgUri, function()
        task.spawn(function()
            MakeToast("♟️ Đang Mở Mini Game", "Đang tải Cờ Vua...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/covua/refs/heads/main/co-vua.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Cờ Vua (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end, Color3.fromRGB(12, 18, 36), "♟️\nCỜ VUA")

    -- Ảnh logo Cờ Tướng nhúng trực tiếp
    local coTuongLogoB64 = table.concat({
        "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",
        "OGtnoSMTQK9orP2iK//Z"
    })
    local coTuongImgUri = loadCustomMiniGameAsset("MenuVipProMax_CoTuongPro.jpg", coTuongLogoB64)

    createMiniGameCard(6, "Cờ Tướng", coTuongImgUri, function()
        task.spawn(function()
            MakeToast("🀄 Đang Mở Mini Game", "Đang tải Cờ Tướng...", Theme.Brand)
            local okGet, srcCode = pcall(function()
                return game:HttpGet("https://raw.githubusercontent.com/haudeptrai2k6/co-tuong/refs/heads/main/co-tuong.lua")
            end)
            if not okGet or type(srcCode) ~= "string" or #srcCode < 10 then
                MakeToast("⚠️ Lỗi Tải Game", "Không thể tải Cờ Tướng (kiểm tra mạng)!", Theme.AccentOff)
                return
            end
            local fn, err = loadstring(srcCode)
            if not fn then
                MakeToast("⚠️ Lỗi Script Game", tostring(err or "Lỗi cú pháp"), Theme.AccentOff)
                return
            end
            local okRun, runErr = pcall(fn)
            if not okRun then
                MakeToast("⚠️ Lỗi Chạy Game", tostring(runErr or "Không thể khởi chạy"), Theme.AccentOff)
            end
        end)
    end, Color3.fromRGB(28, 22, 16), "🀄\nCỜ TƯỚNG")
end

-- ============================================================================
-- [PHẦN 15] VÒNG LẶP NỀN: AUTO CLICK, INSTANT PROMPT & AUTO COLLECT
-- ============================================================================
do
task.spawn(function()
    while ScriptActive and task.wait(0.1) do
        if State.AutoClick and player.Character then
            pcall(function()
                local tool = player.Character:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end)
        end
    end
end)

task.spawn(function()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then table.insert(cachedPrompts, obj) end
    end
end)
trackConn(workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("ProximityPrompt") then table.insert(cachedPrompts, obj) end
end))

local originalPrompts = {}
task.spawn(function()
    while ScriptActive and task.wait(1) do
        if State.Instant then
            for i = #cachedPrompts, 1, -1 do
                local prompt = cachedPrompts[i]
                if prompt.Parent then
                    if not originalPrompts[prompt] then
                        originalPrompts[prompt] = {HoldDuration = prompt.HoldDuration, MaxActivationDistance = prompt.MaxActivationDistance}
                    end
                    prompt.HoldDuration = 0; prompt.MaxActivationDistance = 25
                else
                    table.remove(cachedPrompts, i)
                end
            end
        elseif next(originalPrompts) then
            for prompt, data in pairs(originalPrompts) do
                if prompt and prompt.Parent then
                    prompt.HoldDuration = data.HoldDuration
                    prompt.MaxActivationDistance = data.MaxActivationDistance
                end
            end
            originalPrompts = {}
        end
    end
end)

task.spawn(function()
    while ScriptActive and task.wait(0.5) do
        pcall(function()
            if State.AutoCollect and player.Character then
                local root = getUniversalRoot(player.Character)
                if root then
                    local rootPos = root.Position
                    for _, prompt in ipairs(cachedPrompts) do
                        if prompt.Parent and prompt.Parent:IsA("BasePart") and prompt.Enabled and (prompt.Parent.Position - rootPos).Magnitude <= 50 then
                            if fireproximityprompt then fireproximityprompt(prompt) end
                        end
                    end
                    local overlapParams = OverlapParams.new()
                    overlapParams.FilterDescendantsInstances = {player.Character}
                    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
                    local partsNearby = workspace:GetPartBoundsInRadius(rootPos, 50, overlapParams)
                    for _, part in ipairs(partsNearby) do
                        if part.Name == "Handle" and part.Parent and part.Parent:IsA("Tool") then
                            part.CanCollide = false
                            if firetouchinterest then
                                firetouchinterest(root, part, 0); task.wait(0.01); firetouchinterest(root, part, 1)
                            else
                                part.CFrame = root.CFrame
                            end
                        end
                    end
                end
            end
        end)
    end
end)

-- ============================================================================
-- [PHẦN 16A] VÒNG LẶP ESP NGƯỜI CHƠI, ESP ĐIỂM LƯU & HITBOX
-- ============================================================================
local function clearSingleESP(p)
    if ActiveESPs[p] then
        if ActiveESPs[p].Billboard then ActiveESPs[p].Billboard:Destroy() end
        if ActiveESPs[p].Highlight then ActiveESPs[p].Highlight:Destroy() end
        if ActiveESPs[p].Anchor then ActiveESPs[p].Anchor:Destroy() end
        ActiveESPs[p] = nil
    end
end

local function updateESP_Hitbox()
    if State.Hitbox then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local hrp = getUniversalRoot(p.Character)
                if hrp then
                    if not originalHitboxSizes[p] then originalHitboxSizes[p] = hrp.Size end
                    hrp.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                    hrp.Transparency = 0.5; hrp.CanCollide = false; hrp.Massless = true
                end
            end
        end
    elseif next(originalHitboxSizes) then
        for p, size in pairs(originalHitboxSizes) do
            if p and p.Character then
                local hrp = getUniversalRoot(p.Character)
                if hrp then hrp.Size = size; hrp.Transparency = 1; hrp.Massless = false end
            end
        end
        originalHitboxSizes = {}
    end

    local myRoot = getUniversalRoot(player.Character)
    local myPos = myRoot and myRoot.Position or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position)

    -- Cập nhật ESP Điểm Lưu (TP Save Waypoints)
    if #savedTpList > 0 then
        for idx, item in ipairs(savedTpList) do
            if item.cframe then
                local cf = CFrame.new(unpack(item.cframe))
                local pos = cf.Position
                if not SavedTpESPs[idx] then
                    local anchor = Instance.new("Part")
                    anchor.Name = "TpSaveAnchor_" .. idx; anchor.Size = Vector3.new(1.2, 1.2, 1.2)
                    anchor.Shape = Enum.PartType.Ball; anchor.Material = Enum.Material.Neon
                    anchor.Color = Color3.fromRGB(64, 235, 150); anchor.Transparency = 0.25
                    anchor.Anchored = true; anchor.CanCollide = false; anchor.CanQuery = false; anchor.CanTouch = false
                    anchor.Parent = workspace

                    local bgui = Instance.new("BillboardGui")
                    bgui.Name = "TpSaveESP_" .. idx; bgui.Size = UDim2.new(0, 180, 0, 40)
                    bgui.StudsOffset = Vector3.new(0, 2.5, 0); bgui.AlwaysOnTop = true
                    bgui.MaxDistance = math.huge; bgui.LightInfluence = 0; bgui.Adornee = anchor; bgui.Parent = guiParent

                    local lbl = Instance.new("TextLabel", bgui)
                    lbl.Name = "WaypointLabel"; lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1; lbl.TextColor3 = Color3.fromRGB(72, 245, 160)
                    lbl.TextStrokeTransparency = 0.15; lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
                    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.RichText = true

                    SavedTpESPs[idx] = {Anchor = anchor, Billboard = bgui, Label = lbl}
                end
                local espObj = SavedTpESPs[idx]
                if espObj and espObj.Anchor and espObj.Label then
                    espObj.Anchor.Position = pos
                    local dist = myPos and math.floor((myPos - pos).Magnitude) or 0
                    espObj.Label.Text = "📍 " .. item.name .. '\n<font color="#FFE066">[' .. dist .. 'm]</font>'
                end
            end
        end
        for idx, obj in pairs(SavedTpESPs) do
            if idx > #savedTpList then
                if obj.Anchor then obj.Anchor:Destroy() end
                if obj.Billboard then obj.Billboard:Destroy() end
                SavedTpESPs[idx] = nil
            end
        end
    elseif next(SavedTpESPs) then
        if clearSavedTpESPs then clearSavedTpESPs() end
    end

    if not State.ESP then
        for keyObj, _ in pairs(ActiveESPs) do clearSingleESP(keyObj) end
        return
    end

    local activeKeySet = {}
    local matchTargets = getAllMatchTargets(State.IncludeMatchBots ~= false)

    for _, t in ipairs(matchTargets) do
        local keyObj = t.Key
        activeKeySet[keyObj] = true
        pcall(function()
            local tChar = resolveTargetCharacter(keyObj)
            if not tChar then clearSingleESP(keyObj); return end

            local espPart = getUniversalRoot(tChar)
            local targetCF = getCharacterCFrame(tChar)
            if not targetCF then clearSingleESP(keyObj); return end
            local targetPos = targetCF.Position

            if not ActiveESPs[keyObj] then ActiveESPs[keyObj] = {} end
            local data = ActiveESPs[keyObj]
            local safeTag = tostring(t.DisplayName):gsub("[^%w_]", "")

            if not espPart then
                if not data.Anchor or not data.Anchor.Parent then
                    local anchor = Instance.new("Part")
                    anchor.Name = "ESPAnchor_" .. safeTag; anchor.Size = Vector3.new(1, 1, 1)
                    anchor.Transparency = 1; anchor.Anchored = true; anchor.CanCollide = false
                    anchor.CanQuery = false; anchor.CanTouch = false; anchor.Parent = workspace
                    data.Anchor = anchor
                end
                data.Anchor.Position = targetPos
                espPart = data.Anchor
            elseif data.Anchor then
                data.Anchor:Destroy(); data.Anchor = nil
            end

            if not data.Billboard or not data.Billboard.Parent then
                local bgui = Instance.new("BillboardGui")
                bgui.Name = "MobileESP_" .. safeTag; bgui.Size = UDim2.new(0, 200, 0, 50)
                bgui.StudsOffset = Vector3.new(0, 3.5, 0); bgui.AlwaysOnTop = true
                bgui.MaxDistance = math.huge; bgui.LightInfluence = 0; bgui.Parent = guiParent

                local tLabel = Instance.new("TextLabel", bgui)
                tLabel.Name = "NameLabel"; tLabel.Size = UDim2.new(1, 0, 1, 0)
                tLabel.BackgroundTransparency = 1
                tLabel.TextColor3 = t.IsPlayer and Color3.fromRGB(235, 92, 102) or Color3.fromRGB(228, 184, 96)
                tLabel.TextStrokeTransparency = 0.15; tLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
                tLabel.Font = Enum.Font.GothamSemibold; tLabel.TextSize = 11.5; tLabel.RichText = true
                data.Billboard = bgui
            end
            data.Billboard.Adornee = espPart

            if not data.Highlight or not data.Highlight.Parent then
                local hl = Instance.new("Highlight")
                hl.Name = "ESPHighlight_" .. safeTag; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.FillColor = t.IsPlayer and Color3.fromRGB(235, 78, 88) or Color3.fromRGB(228, 178, 72)
                hl.FillTransparency = 0.68
                hl.OutlineColor = Color3.fromRGB(220, 228, 240); hl.OutlineTransparency = 0.18; hl.Parent = guiParent
                data.Highlight = hl
            end
            data.Highlight.Adornee = tChar

            local titlePrefix = t.IsPlayer and t.DisplayName or ("[BOT] " .. t.DisplayName)
            if myPos then
                local dist = math.floor((myPos - targetPos).Magnitude)
                data.Billboard.NameLabel.Text = titlePrefix .. '\n<font color="#92C8E8">[' .. dist .. 'm]</font>'
            else
                data.Billboard.NameLabel.Text = titlePrefix
            end
        end)
    end

    for keyObj, _ in pairs(ActiveESPs) do
        if not activeKeySet[keyObj] or not isTargetStillValid(keyObj) then
            clearSingleESP(keyObj)
        end
    end
end

task.spawn(function()
    while ScriptActive and task.wait(0.1) do updateESP_Hitbox() end
end)

-- ============================================================================
-- [PHẦN 16B] VÒNG LẶP VẬT LÝ & CHUYỂN ĐỘNG (STEPPED / HEARTBEAT)
-- ============================================================================
trackConn(RunService.Stepped:Connect(function()
    if not ScriptActive then return end
    local char = player.Character
    if char and (State.Noclip or (autoTpPlayerEnabled and wasHorizontalTp)) then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                if State.Noclip and noclipOrigCollide[p] == nil then
                    noclipOrigCollide[p] = true
                end
                p.CanCollide = false
            end
        end
    end
end))

trackConn(RunService.Heartbeat:Connect(function()
    if not ScriptActive then return end
    if autoTpPlayerEnabled and targetTpPlayer then
        teleportToSelectedPlayer(false)
    end

    local specChar = resolveTargetCharacter(targetTpPlayer)
    if spectatePlayerEnabled and specChar then
        local cam = workspace.CurrentCamera
        local tChar = specChar
        local targetHum = tChar:FindFirstChildOfClass("Humanoid")
        local targetRoot = getUniversalRoot(tChar)
        local targetCF = getCharacterCFrame(tChar)

        if cam and targetCF then
            if targetRoot and targetHum then
                pcall(function() player.ReplicationFocus = targetRoot end)
                if cam.CameraSubject ~= targetHum then cam.CameraSubject = targetHum end
            else
                if not spectateProxyPart or not spectateProxyPart.Parent then
                    spectateProxyPart = Instance.new("Part")
                    spectateProxyPart.Name = "VipSpectateProxy"; spectateProxyPart.Size = Vector3.new(1, 1, 1)
                    spectateProxyPart.Transparency = 1; spectateProxyPart.Anchored = true
                    spectateProxyPart.CanCollide = false; spectateProxyPart.CanQuery = false
                    spectateProxyPart.CanTouch = false; spectateProxyPart.Parent = workspace
                end
                spectateProxyPart.CFrame = targetCF
                pcall(function() player.ReplicationFocus = spectateProxyPart end)
                if cam.CameraSubject ~= spectateProxyPart then cam.CameraSubject = spectateProxyPart end
                if tick() - lastSpectateStreamTick > 0.5 then
                    lastSpectateStreamTick = tick()
                    local streamPos = targetCF.Position
                    task.spawn(function() pcall(function() player:RequestStreamAroundAsync(streamPos, 3) end) end)
                end
            end
        end
    end

    local char = player.Character
    if not char then return end
    local root = getUniversalRoot(char)
    local hum = char:FindFirstChildOfClass("Humanoid")

    if hum and root then
        if State.LockPosition then root.Anchored = true end
        if State.AntiSit and hum.Sit then hum.Sit = false end
        local lookAtApplied = false
        if State.LookAtTarget and targetTpPlayer and not State.Fly and not State.SpinBot then
            local tCharL = resolveTargetCharacter(targetTpPlayer)
            local tHumL = tCharL and tCharL:FindFirstChildOfClass("Humanoid")
            local tCF = tCharL and getCharacterCFrame(tCharL)
            if tCF and (not tHumL or tHumL.Health > 0) then
                local flatTarget = Vector3.new(tCF.Position.X, root.Position.Y, tCF.Position.Z)
                if (flatTarget - root.Position).Magnitude > 0.5 then
                    lookAtApplied = true
                    hum.AutoRotate = false
                    local lAtt = root:FindFirstChild("LookAtAttachment")
                    if not lAtt then
                        lAtt = Instance.new("Attachment")
                        lAtt.Name = "LookAtAttachment"; lAtt.Parent = root
                    end
                    local lAo = root:FindFirstChild("LookAtAlignOri")
                    if not lAo then
                        lAo = Instance.new("AlignOrientation")
                        lAo.Name = "LookAtAlignOri"; lAo.Attachment0 = lAtt
                        lAo.Mode = Enum.OrientationAlignmentMode.OneAttachment
                        lAo.MaxTorque = 45000; lAo.Responsiveness = 32; lAo.Parent = root
                    end
                    lAo.CFrame = CFrame.lookAt(root.Position, flatTarget)
                end
            end
        end
        if not lookAtApplied then
            if root:FindFirstChild("LookAtAlignOri") then root.LookAtAlignOri:Destroy() end
            if root:FindFirstChild("LookAtAttachment") then root.LookAtAttachment:Destroy() end
            if not State.Fly and not hum.AutoRotate then hum.AutoRotate = true end
        end
        if State.Jump then hum.UseJumpPower = true; hum.JumpPower = State.JumpValue end

        if not State.Fly and (not autoTpPlayerEnabled or State.TpMoveMethodIdx == 3) then
            if State.Speed then
                hum.WalkSpeed = State.SpeedValue
                if hum.MoveDirection.Magnitude > 0 then
                    local curVel = root.AssemblyLinearVelocity
                    local targetVel = hum.MoveDirection * State.SpeedValue
                    root.AssemblyLinearVelocity = Vector3.new(targetVel.X, curVel.Y, targetVel.Z)
                end
            end

            if State.AutoDash and hum.MoveDirection.Magnitude > 0 then
                local dashSpeedStuds = State.DashSpeed * 8
                local curVel = root.AssemblyLinearVelocity
                local dashVel = hum.MoveDirection * dashSpeedStuds
                root.AssemblyLinearVelocity = Vector3.new(dashVel.X, curVel.Y, dashVel.Z)
            end
        end

        if State.SpinBot then
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed), 0)
        end

        if State.Noclip and hum.MoveDirection.Magnitude == 0 then
            root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
        end

        if State.Fly then
            hum.PlatformStand = true
            local att = root:FindFirstChild("FlyAttachment")
            if not att then
                att = Instance.new("Attachment")
                att.Name = "FlyAttachment"; att.Parent = root
            end

            local lv = root:FindFirstChild("FlyLinearVel")
            if not lv then
                lv = Instance.new("LinearVelocity")
                lv.Name = "FlyLinearVel"; lv.Attachment0 = att
                lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                lv.MaxForce = math.huge; lv.VectorVelocity = Vector3.zero; lv.Parent = root
            end

            local ao = root:FindFirstChild("FlyAlignOri")
            if not ao then
                ao = Instance.new("AlignOrientation")
                ao.Name = "FlyAlignOri"; ao.Attachment0 = att
                ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
                ao.RigidityEnabled = true; ao.MaxTorque = math.huge; ao.Parent = root
            end

            local cam = workspace.CurrentCamera
            ao.CFrame = cam.CFrame

            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                local camLook = cam.CFrame.LookVector
                local camRight = cam.CFrame.RightVector
                local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
                local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
                local forwardUnit = flatLook.Magnitude > 0.001 and flatLook.Unit or Vector3.zero
                local rightUnit = flatRight.Magnitude > 0.001 and flatRight.Unit or Vector3.zero
                local dotForward = moveDir:Dot(forwardUnit)
                local dotRight = moveDir:Dot(rightUnit)
                local flyDir = (camLook * dotForward) + (rightUnit * dotRight)
                lv.VectorVelocity = flyDir.Magnitude > 0.001 and (flyDir.Unit * State.FlySpeed) or Vector3.zero
            else
                lv.VectorVelocity = Vector3.zero
            end
        else
            if root:FindFirstChild("FlyLinearVel") then root.FlyLinearVel:Destroy() end
            if root:FindFirstChild("FlyAlignOri") then root.FlyAlignOri:Destroy() end
            if root:FindFirstChild("FlyAttachment") then root.FlyAttachment:Destroy() end
            if not (autoTpPlayerEnabled and wasHorizontalTp) then
                if hum.PlatformStand then hum.PlatformStand = false end
            end
        end

        if State.AntiStun then
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            local currentState = hum:GetState()
            if currentState == Enum.HumanoidStateType.FallingDown or currentState == Enum.HumanoidStateType.Ragdoll then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            if not State.Speed and not State.AutoDash then
                local currentVel = root.AssemblyLinearVelocity
                local horizontalVel = Vector3.new(currentVel.X, 0, currentVel.Z)
                if horizontalVel.Magnitude > 75 then
                    root.AssemblyLinearVelocity = Vector3.new(0, currentVel.Y, 0)
                end
            end
        end

        local light = root:FindFirstChild("PlayerPointLight")
        if State.PlayerLight then
            if not light then light = Instance.new("PointLight", root); light.Name = "PlayerPointLight"; light.Shadows = false end
            light.Brightness = State.LightBrightness; light.Range = State.LightRange
            light.Color = PlayerLightColors[State.LightColorIdx].Value
        elseif light then
            light:Destroy()
        end
    end

    if State.Reach then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then
                if not originalToolSizes[tool] then originalToolSizes[tool] = handle.Size end
                handle.Size = Vector3.new(State.ReachSize, State.ReachSize, State.ReachSize)
                handle.Massless = true; handle.CanCollide = false; handle.Transparency = 0.8
            end
        end
    elseif next(originalToolSizes) then
        for t, origSize in pairs(originalToolSizes) do
            if t and t.Parent and t:FindFirstChild("Handle") then
                t.Handle.Size = origSize; t.Handle.Massless = false; t.Handle.Transparency = 0
            end
        end
        originalToolSizes = {}
    end
end))

pcall(function()
    if getgenv and type(getgenv) == "function" then
        local env = getgenv()
        if env then
            env.MenuVipProMaxCleanup = function()
                ScriptActive = false
                for _, conn in ipairs(ActiveConnections) do
                    pcall(function() conn:Disconnect() end)
                end
                ActiveConnections = {}
                pcall(function()
                    local char = player.Character
                    local root = char and getUniversalRoot(char)
                    if root then
                        for _, n in ipairs({"FlyLinearVel", "FlyAlignOri", "FlyAttachment", "FlyBodyVelocity", "FlyBodyGyro", "LookAtAlignOri", "LookAtAttachment"}) do
                            local f = root:FindFirstChild(n); if f then f:Destroy() end
                        end
                    end
                    for part, orig in pairs(noclipOrigCollide) do
                        if part and part.Parent and part:IsA("BasePart") then part.CanCollide = orig end
                    end
                    noclipOrigCollide = {}
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum then hum.PlatformStand = false; hum.AutoRotate = true end
                end)
                pcall(function()
                    for _, s in ipairs(SoundService:GetChildren()) do
                        if s:IsA("Sound") and (s.Name == "MenuVipMusic" or string.sub(s.Name, 1, 7) == "MenuVip") then
                            s:Stop(); s:Destroy()
                        end
                    end
                end)
                pcall(function()
                    local aw = workspace:FindFirstChild("VipAirWalk")
                    if aw then aw:Destroy() end
                end)
                pcall(function()
                    for k, data in pairs(ActiveESPs) do
                        if data.Billboard then data.Billboard:Destroy() end
                        if data.Highlight then data.Highlight:Destroy() end
                        if data.Anchor then data.Anchor:Destroy() end
                        ActiveESPs[k] = nil
                    end
                    if clearSavedTpESPs then clearSavedTpESPs() end
                end)
                pcall(function() if gui and gui.Parent then gui:Destroy() end end)
                pcall(function() if notifGui and notifGui.Parent then notifGui:Destroy() end end)
            end
        end
    end
end)
end
