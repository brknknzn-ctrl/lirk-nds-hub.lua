--=============================================================
-- NDS Hub — Natural Disaster Survival
-- Hub moderno com Fly, Ring, Tornado, ESP, Noclip e mais.
-- Teclas: F=Fly  R=Ring  T=Tornado  N=Noclip  E=ESP
--=============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

--=============================================================
-- TEMA
--=============================================================

local THEME = {
    BG                = Color3.fromRGB(15, 15, 20),
    BG_PANEL          = Color3.fromRGB(22, 22, 28),
    BG_ELEMENT        = Color3.fromRGB(30, 30, 38),
    BG_ELEMENT_HOVER  = Color3.fromRGB(42, 42, 52),
    ACCENT            = Color3.fromRGB(0, 200, 255),
    ACCENT_DIM        = Color3.fromRGB(0, 120, 155),
    DANGER            = Color3.fromRGB(255, 80, 80),
    SUCCESS           = Color3.fromRGB(80, 255, 130),
    TEXT              = Color3.fromRGB(240, 240, 245),
    TEXT_DIM          = Color3.fromRGB(140, 140, 155),
    BORDER            = Color3.fromRGB(42, 42, 54),
}

local FONT_BOLD = Enum.Font.GothamBold
local FONT_REG  = Enum.Font.Gotham

--=============================================================
-- ESTADO
--=============================================================

local State = {
    -- Movimento
    fly = false,
    flySpeed = 80,
    walkSpeed = 16,
    jumpPower = 50,
    noclip = false,
    infiniteJump = false,
    -- Caos
    ring = false,
    ringRadius = 60,
    ringOrbit = 6,
    tornado = false,
    tornadoRadius = 120,
    grabRadius = 150,
    -- Jogadores
    esp = false,
    -- Utilidades
    antiAFK = false,
    autoRespawn = false,
    -- Referências internas
    flyBV = nil,
    flyBG = nil,
    ringAngle = 0,
    tornadoAngle = 0,
}

--=============================================================
-- HELPERS
--=============================================================

local function getChar()  return LocalPlayer.Character end
local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function notify(text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "NDS Hub",
            Text = text,
            Duration = duration or 2,
        })
    end)
end

local toggleFly  -- forward declaration

--=============================================================
-- FRAMEWORK DE UI
--=============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NDSHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.BORDER
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

-- ---------------- Janela principal ----------------
local Window = Instance.new("Frame")
Window.Name = "Window"
Window.Size = UDim2.new(0, 600, 0, 450)
Window.Position = UDim2.new(0.5, -300, 0.5, -225)
Window.BackgroundColor3 = THEME.BG
Window.BorderSizePixel = 0
Window.Parent = ScreenGui
addCorner(Window, 12)
addStroke(Window, THEME.BORDER, 1)

local WGGradient = Instance.new("UIGradient")
WGGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 27)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 13, 18)),
})
WGGradient.Rotation = 90
WGGradient.Parent = Window

-- ---------------- Barra de título ----------------
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = Window

local TitleDot = Instance.new("Frame")
TitleDot.Size = UDim2.new(0, 6, 0, 6)
TitleDot.Position = UDim2.new(0, 8, 0.5, -3)
TitleDot.BackgroundColor3 = THEME.ACCENT
TitleDot.BorderSizePixel = 0
TitleDot.Parent = TitleBar
addCorner(TitleDot, 3)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -100, 1, 0)
TitleLabel.Position = UDim2.new(0, 22, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "NDS Hub"
TitleLabel.TextColor3 = THEME.TEXT
TitleLabel.TextSize = 16
TitleLabel.Font = FONT_BOLD
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = THEME.BG_ELEMENT
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"
CloseBtn.TextColor3 = THEME.TEXT_DIM
CloseBtn.TextSize = 20
CloseBtn.Font = FONT_BOLD
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TitleBar
addCorner(CloseBtn, 6)

CloseBtn.MouseEnter:Connect(function()
    CloseBtn.BackgroundColor3 = THEME.DANGER
    CloseBtn.TextColor3 = THEME.TEXT
end)
CloseBtn.MouseLeave:Connect(function()
    CloseBtn.BackgroundColor3 = THEME.BG_ELEMENT
    CloseBtn.TextColor3 = THEME.TEXT_DIM
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -70, 0.5, -14)
MinBtn.BackgroundColor3 = THEME.BG_ELEMENT
MinBtn.BorderSizePixel = 0
MinBtn.Text = "−"
MinBtn.TextColor3 = THEME.TEXT_DIM
MinBtn.TextSize = 20
MinBtn.Font = FONT_BOLD
MinBtn.AutoButtonColor = false
MinBtn.Parent = TitleBar
addCorner(MinBtn, 6)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Window.Size = minimized and UDim2.new(0, 600, 0, 38) or UDim2.new(0, 600, 0, 450)
end)

-- Arrastar janela
local dragging = false
local dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Window.Position
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ---------------- Corpo ----------------
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Size = UDim2.new(1, 0, 1, -38)
Body.Position = UDim2.new(0, 0, 0, 38)
Body.BackgroundTransparency = 1
Body.Parent = Window

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 130, 1, 0)
Sidebar.BackgroundColor3 = THEME.BG_PANEL
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Body

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 10)
SidebarPadding.PaddingLeft = UDim.new(0, 8)
SidebarPadding.PaddingRight = UDim.new(0, 8)
SidebarPadding.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -130, 1, 0)
Content.Position = UDim2.new(0, 130, 0, 0)
Content.BackgroundTransparency = 1
Content.Parent = Body

-- ---------------- Sistema de abas ----------------
local Tabs = {}
local ActiveTab = nil

local function createTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = THEME.BG_ELEMENT
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.LayoutOrder = order or 0
    btn.Parent = Sidebar
    addCorner(btn, 6)

    local btnLabel = Instance.new("TextLabel")
    btnLabel.Size = UDim2.new(1, -16, 1, 0)
    btnLabel.Position = UDim2.new(0, 12, 0, 0)
    btnLabel.BackgroundTransparency = 1
    btnLabel.Text = name
    btnLabel.TextColor3 = THEME.TEXT_DIM
    btnLabel.TextSize = 13
    btnLabel.Font = FONT_BOLD
    btnLabel.TextXAlignment = Enum.TextXAlignment.Left
    btnLabel.Parent = btn

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 16)
    indicator.Position = UDim2.new(0, 0, 0.5, -8)
    indicator.BackgroundColor3 = THEME.ACCENT
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    addCorner(indicator, 1)

    local page = Instance.new("ScrollingFrame")
    page.Name = "Page_" .. name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = THEME.ACCENT
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Content

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingTop = UDim.new(0, 14)
    pagePadding.PaddingLeft = UDim.new(0, 14)
    pagePadding.PaddingRight = UDim.new(0, 14)
    pagePadding.PaddingBottom = UDim.new(0, 14)
    pagePadding.Parent = page

    Tabs[name] = { Button = btn, Label = btnLabel, Indicator = indicator, Page = page }
    return Tabs[name]
end

local function setActiveTab(name)
    for tabName, tab in pairs(Tabs) do
        local active = (tabName == name)
        tab.Page.Visible = active
        tab.Label.TextColor3 = active and THEME.TEXT or THEME.TEXT_DIM
        tab.Indicator.Visible = active
    end
    ActiveTab = name
end

local function wireTabs()
    for tabName, tab in pairs(Tabs) do
        tab.Button.MouseButton1Click:Connect(function() setActiveTab(tabName) end)
        tab.Button.MouseEnter:Connect(function()
            if ActiveTab ~= tabName then tab.Label.TextColor3 = THEME.TEXT end
        end)
        tab.Button.MouseLeave:Connect(function()
            if ActiveTab ~= tabName then tab.Label.TextColor3 = THEME.TEXT_DIM end
        end)
    end
end

-- ---------------- Cabeçalho de seção ----------------
local function createSection(parent, title, order)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 24)
    frame.BackgroundTransparency = 1
    frame.LayoutOrder = order or 0
    frame.Parent = parent

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0, 14)
    bar.Position = UDim2.new(0, 0, 0.5, -7)
    bar.BackgroundColor3 = THEME.ACCENT
    bar.BorderSizePixel = 0
    bar.Parent = frame
    addCorner(bar, 1)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -12, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = string.upper(title)
    label.TextColor3 = THEME.ACCENT
    label.TextSize = 11
    label.Font = FONT_BOLD
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    return frame
end

-- ---------------- Toggle ----------------
local function createToggle(parent, labelText, keybind, initial, callback, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = THEME.BG_PANEL
    row.BorderSizePixel = 0
    row.LayoutOrder = order or 0
    row.Parent = parent
    addCorner(row, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -140, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = THEME.TEXT
    lbl.TextSize = 13
    lbl.Font = FONT_REG
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    if keybind then
        local kb = Instance.new("TextLabel")
        kb.Size = UDim2.new(0, 28, 0, 18)
        kb.Position = UDim2.new(1, -88, 0.5, -9)
        kb.BackgroundColor3 = THEME.BG_ELEMENT
        kb.BorderSizePixel = 0
        kb.Text = keybind
        kb.TextColor3 = THEME.TEXT_DIM
        kb.TextSize = 11
        kb.Font = FONT_BOLD
        kb.Parent = row
        addCorner(kb, 4)
    end

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 44, 0, 22)
    track.Position = UDim2.new(1, -56, 0.5, -11)
    track.BackgroundColor3 = THEME.BG_ELEMENT
    track.BorderSizePixel = 0
    track.Parent = row
    addCorner(track, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = THEME.TEXT_DIM
    knob.BorderSizePixel = 0
    knob.Parent = track
    addCorner(knob, 8)

    local clickBtn = Instance.new("TextButton")
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.Parent = row

    local function applyState(on)
        local trackColor = on and THEME.ACCENT or THEME.BG_ELEMENT
        local knobPos    = on and UDim2.new(0, 25, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        local knobColor  = on and THEME.TEXT or THEME.TEXT_DIM
        TweenService:Create(track, TweenInfo.new(0.15), {BackgroundColor3 = trackColor}):Play()
        TweenService:Create(knob,  TweenInfo.new(0.15), {Position = knobPos, BackgroundColor3 = knobColor}):Play()
    end

    local state = initial or false
    applyState(state)

    clickBtn.MouseButton1Click:Connect(function()
        state = not state
        applyState(state)
        if callback then callback(state) end
    end)

    return {
        Get = function() return state end,
        Set = function(v)
            state = v
            applyState(v)
            if callback then callback(v) end
        end,
    }
end

-- ---------------- Slider ----------------
local function createSlider(parent, labelText, min, max, initial, callback, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 48)
    row.BackgroundColor3 = THEME.BG_PANEL
    row.BorderSizePixel = 0
    row.LayoutOrder = order or 0
    row.Parent = parent
    addCorner(row, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = THEME.TEXT
    lbl.TextSize = 13
    lbl.Font = FONT_REG
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 60, 0, 20)
    valLbl.Position = UDim2.new(1, -72, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(initial)
    valLbl.TextColor3 = THEME.ACCENT
    valLbl.TextSize = 13
    valLbl.Font = FONT_BOLD
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = row

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -24, 0, 24)
    container.Position = UDim2.new(0, 12, 0, 22)
    container.BackgroundTransparency = 1
    container.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0.5, -3)
    track.BackgroundColor3 = THEME.BG_ELEMENT
    track.BorderSizePixel = 0
    track.Parent = container
    addCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = THEME.ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = track
    addCorner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 0, 0.5, -7)
    knob.BackgroundColor3 = THEME.TEXT
    knob.BorderSizePixel = 0
    knob.Parent = container
    addCorner(knob, 7)

    local value = initial

    local function updateUI(rel)
        local w = container.AbsoluteSize.X
        if w <= 0 then return end
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(0, math.clamp(rel * w - 7, 0, w - 14), 0.5, -7)
        valLbl.Text = tostring(math.floor(value + 0.5))
    end

    local function setValue(v)
        value = math.clamp(v, min, max)
        local rel = (value - min) / (max - min)
        updateUI(rel)
        if callback then callback(value) end
    end

    local function positionFromMouse(mouseX)
        local w = container.AbsoluteSize.X
        if w <= 0 then return end
        local rel = math.clamp((mouseX - container.AbsolutePosition.X) / w, 0, 1)
        setValue(min + rel * (max - min))
    end

    local draggingSlider = false
    for _, clickable in ipairs({track, container}) do
        clickable.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                draggingSlider = true
                positionFromMouse(input.Position.X)
            end
        end)
    end
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            positionFromMouse(input.Position.X)
        end
    end)

    container:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if container.AbsoluteSize.X > 0 then
            local rel = (value - min) / (max - min)
            updateUI(rel)
        end
    end)

    task.spawn(function()
        task.wait(0.1)
        setValue(initial)
    end)

    return {
        Set = function(v) setValue(v) end,
        Get = function() return value end,
    }
end

-- ---------------- Botão ----------------
local function createButton(parent, labelText, callback, order, danger)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = danger and Color3.fromRGB(50, 25, 30) or THEME.BG_ELEMENT
    btn.BorderSizePixel = 0
    btn.Text = labelText
    btn.TextColor3 = danger and THEME.DANGER or THEME.TEXT
    btn.TextSize = 13
    btn.Font = FONT_BOLD
    btn.AutoButtonColor = false
    btn.LayoutOrder = order or 0
    btn.Parent = parent
    addCorner(btn, 6)

    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = danger and Color3.fromRGB(70, 35, 40) or THEME.BG_ELEMENT_HOVER
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = danger and Color3.fromRGB(50, 25, 30) or THEME.BG_ELEMENT
    end)
    btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)

    return btn
end

--=============================================================
-- ABAS
--=============================================================

local tabMovement = createTab("Movimento", 1)
local tabChaos    = createTab("Caos", 2)
local tabPlayers  = createTab("Jogadores", 3)
local tabUtility  = createTab("Utilidades", 4)

wireTabs()
setActiveTab("Movimento")

-- Guardamos os toggles para sincronizar com keybinds
local toggles = {}

-- ---- Movimento ----
createSection(tabMovement.Page, "Voo", 1)
toggles.fly = createToggle(tabMovement.Page, "Fly", "F", State.fly, function(v)
    State.fly = v
    toggleFly(v)
end, 2)
createSlider(tabMovement.Page, "Velocidade do Voo", 20, 300, State.flySpeed, function(v)
    State.flySpeed = v
end, 3)

createSection(tabMovement.Page, "Movimento", 10)
createSlider(tabMovement.Page, "Walk Speed", 16, 300, State.walkSpeed, function(v)
    State.walkSpeed = v
    local h = getHum()
    if h then h.WalkSpeed = v end
end, 11)
createSlider(tabMovement.Page, "Jump Power", 50, 500, State.jumpPower, function(v)
    State.jumpPower = v
    local h = getHum()
    if h then h.JumpPower = v end
end, 12)
toggles.infiniteJump = createToggle(tabMovement.Page, "Infinite Jump", nil, State.infiniteJump, function(v)
    State.infiniteJump = v
end, 13)
toggles.noclip = createToggle(tabMovement.Page, "Noclip", "N", State.noclip, function(v)
    State.noclip = v
end, 14)
createButton(tabMovement.Page, "Teleport para o Spawn", function()
    local hrp = getHRP()
    if not hrp then return end
    local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
    if spawn then
        hrp.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        notify("Teleportado para o spawn")
    else
        notify("Spawn não encontrado")
    end
end, 15)

-- ---- Caos ----
createSection(tabChaos.Page, "Ring", 1)
toggles.ring = createToggle(tabChaos.Page, "Super Ring", "R", State.ring, function(v)
    State.ring = v
end, 2)
createSlider(tabChaos.Page, "Raio do Ring", 20, 200, State.ringRadius, function(v)
    State.ringRadius = v
end, 3)
createSlider(tabChaos.Page, "Órbita do Ring", 2, 20, State.ringOrbit, function(v)
    State.ringOrbit = v
end, 4)

createSection(tabChaos.Page, "Tornado", 10)
toggles.tornado = createToggle(tabChaos.Page, "Tornado", "T", State.tornado, function(v)
    State.tornado = v
end, 11)
createSlider(tabChaos.Page, "Raio do Tornado", 40, 300, State.tornadoRadius, function(v)
    State.tornadoRadius = v
end, 12)

createSection(tabChaos.Page, "Extras", 20)
createSlider(tabChaos.Page, "Raio de Coleta", 50, 500, State.grabRadius, function(v)
    State.grabRadius = v
end, 21)
createButton(tabChaos.Page, "Part Grabber (puxar partes)", function()
    local hrp = getHRP()
    if not hrp then return end
    local parts = Workspace:GetPartBoundsInRadius(hrp.Position, State.grabRadius or 150)
    local count = 0
    for _, p in ipairs(parts) do
        if p:IsA("BasePart") and not p.Anchored and not p:IsDescendantOf(getChar()) then
            pcall(function() p:SetNetworkOwner(LocalPlayer) end)
            p.CFrame = hrp.CFrame + Vector3.new(math.random(-5, 5), math.random(1, 5), math.random(-5, 5))
            count = count + 1
            if count >= 100 then break end
        end
    end
    notify("Puxadas " .. count .. " partes")
end, 22)
createButton(tabChaos.Page, "Bring All Parts (trazer tudo)", function()
    local hrp = getHRP()
    if not hrp then return end
    local count = 0
    for _, p in ipairs(Workspace:GetDescendants()) do
        if p:IsA("BasePart") and not p.Anchored and not p:IsDescendantOf(getChar()) then
            pcall(function() p:SetNetworkOwner(LocalPlayer) end)
            p.CFrame = hrp.CFrame
            count = count + 1
            if count >= 300 then break end
        end
    end
    notify("Trazidas " .. count .. " partes")
end, 23, true)

-- ---- Jogadores ----
createSection(tabPlayers.Page, "Visual", 1)
toggles.esp = createToggle(tabPlayers.Page, "ESP (Jogadores)", "E", State.esp, function(v)
    State.esp = v
end, 2)

createSection(tabPlayers.Page, "Ações", 10)
createButton(tabPlayers.Page, "Fling All (jogar todos)", function()
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                pcall(function() hrp:SetNetworkOwner(LocalPlayer) end)
                hrp.AssemblyLinearVelocity = Vector3.new(
                    math.random(-500, 500),
                    math.random(200, 800),
                    math.random(-500, 500)
                )
                count = count + 1
            end
        end
    end
    notify("Flings: " .. count)
end, 11, true)

createSection(tabPlayers.Page, "Lista de Jogadores", 20)

local playerListFrame = Instance.new("Frame")
playerListFrame.Size = UDim2.new(1, 0, 0, 0)
playerListFrame.AutomaticSize = Enum.AutomaticSize.Y
playerListFrame.BackgroundTransparency = 1
playerListFrame.LayoutOrder = 21
playerListFrame.Parent = tabPlayers.Page

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding = UDim.new(0, 4)
playerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
playerListLayout.Parent = playerListFrame

local function refreshPlayerList()
    for _, child in ipairs(playerListFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local idx = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            idx = idx + 1
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 30)
            btn.BackgroundColor3 = THEME.BG_ELEMENT
            btn.BorderSizePixel = 0
            btn.Text = "→  " .. player.DisplayName .. "  (@" .. player.Name .. ")"
            btn.TextColor3 = THEME.TEXT
            btn.TextSize = 12
            btn.Font = FONT_REG
            btn.AutoButtonColor = false
            btn.LayoutOrder = idx
            btn.Parent = playerListFrame
            addCorner(btn, 6)

            btn.MouseEnter:Connect(function()
                btn.BackgroundColor3 = THEME.BG_ELEMENT_HOVER
            end)
            btn.MouseLeave:Connect(function()
                btn.BackgroundColor3 = THEME.BG_ELEMENT
            end)
            btn.MouseButton1Click:Connect(function()
                local char = player.Character
                local targetHRP = char and char:FindFirstChild("HumanoidRootPart")
                local myHRP = getHRP()
                if targetHRP and myHRP then
                    myHRP.CFrame = targetHRP.CFrame + Vector3.new(3, 0, 3)
                    notify("Teleportado para " .. player.DisplayName)
                end
            end)
        end
    end
end

refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(function()
    task.wait(0.1)
    refreshPlayerList()
end)

-- ---- Utilidades ----
createSection(tabUtility.Page, "Comportamento", 1)
toggles.antiAFK = createToggle(tabUtility.Page, "Anti-AFK", nil, State.antiAFK, function(v)
    State.antiAFK = v
end, 2)
toggles.autoRespawn = createToggle(tabUtility.Page, "Auto Respawn", nil, State.autoRespawn, function(v)
    State.autoRespawn = v
end, 3)

createSection(tabUtility.Page, "Personagem", 10)
createButton(tabUtility.Page, "Resetar Personagem", function()
    local char = getChar()
    if char then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h.Health = 0 end
    end
end, 11, true)
createButton(tabUtility.Page, "Remover Forcefield", function()
    local char = getChar()
    if not char then return end
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("ForceField") then c:Destroy() end
    end
    notify("Forcefield removido")
end, 12)
createButton(tabUtility.Page, "Fechar Hub", function()
    ScreenGui.Enabled = false
end, 13)

--=============================================================
-- LÓGICA DAS FUNÇÕES
--=============================================================

-- ---- Fly ----
toggleFly = function(on)
    if State.flyBV then State.flyBV:Destroy(); State.flyBV = nil end
    if State.flyBG then State.flyBG:Destroy(); State.flyBG = nil end

    if not on then
        notify("Fly desativado")
        return
    end

    local hrp = getHRP()
    if not hrp then return end

    State.flyBV = Instance.new("BodyVelocity")
    State.flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    State.flyBV.Velocity = Vector3.zero
    State.flyBV.Parent = hrp

    State.flyBG = Instance.new("BodyGyro")
    State.flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    State.flyBG.P = 1000
    State.flyBG.Parent = hrp

    notify("Fly ativado")
end

RunService.RenderStepped:Connect(function()
    if not State.fly then return end
    local hrp = getHRP()
    local cam = Workspace.CurrentCamera
    if not hrp or not cam then return end

    local look = cam.CFrame.LookVector
    local right = cam.CFrame.RightVector
    local up = Vector3.new(0, 1, 0)
    local move = Vector3.zero

    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + look end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - look end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + up end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - up end

    if move.Magnitude > 0 then
        move = move.Unit * State.flySpeed
    end

    if State.flyBV then State.flyBV.Velocity = move end
    if State.flyBG then State.flyBG.CFrame = CFrame.new(Vector3.zero, look) end
end)

-- ---- Noclip ----
RunService.Stepped:Connect(function()
    if not State.noclip then return end
    local char = getChar()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- ---- Infinite Jump ----
UserInputService.JumpRequest:Connect(function()
    if not State.infiniteJump then return end
    local h = getHum()
    if h then h.Jump = true end
end)

-- ---- Utilitário: pegar partes próximas ----
local function getNearbyParts(radius, maxParts)
    local hrp = getHRP()
    if not hrp then return {} end
    local parts = Workspace:GetPartBoundsInRadius(hrp.Position, radius)
    local result = {}
    for _, p in ipairs(parts) do
        if p:IsA("BasePart") and not p.Anchored and not p:IsDescendantOf(getChar()) then
            table.insert(result, p)
            if #result >= (maxParts or 80) then break end
        end
    end
    return result
end

-- ---- Ring ----
RunService.Heartbeat:Connect(function(dt)
    if not State.ring then return end
    local hrp = getHRP()
    if not hrp then return end
    State.ringAngle = State.ringAngle + dt * 2.5
    local parts = getNearbyParts(State.ringRadius, 80)
    local n = #parts
    if n == 0 then return end

    for i, part in ipairs(parts) do
        pcall(function() part:SetNetworkOwner(LocalPlayer) end)
        local a = State.ringAngle + (i / n) * math.pi * 2
        local offset = Vector3.new(
            math.cos(a) * State.ringOrbit,
            0,
            math.sin(a) * State.ringOrbit
        )
        part.CFrame = CFrame.new(hrp.Position + offset)
    end
end)

-- ---- Tornado ----
RunService.Heartbeat:Connect(function(dt)
    if not State.tornado then return end
    local hrp = getHRP()
    if not hrp then return end
    State.tornadoAngle = State.tornadoAngle + dt * 6
    local parts = getNearbyParts(State.tornadoRadius, 120)
    for _, part in ipairs(parts) do
        pcall(function() part:SetNetworkOwner(LocalPlayer) end)
        local dist = (part.Position - hrp.Position).Magnitude
        local angle = State.tornadoAngle + dist * 0.12
        local radius = math.clamp(dist * 0.5, 4, 45)
        local offset = Vector3.new(
            math.cos(angle) * radius,
            math.sin(angle) * radius * 0.6,
            math.sin(angle) * radius
        )
        part.CFrame = CFrame.new(hrp.Position + offset)
    end
end)

-- ---- ESP ----
RunService.Heartbeat:Connect(function()
    if not State.esp then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local char = p.Character
                if char then
                    local h = char:FindFirstChild("NDSHub_ESP")
                    if h then h:Destroy() end
                end
            end
        end
        return
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            if char and not char:FindFirstChild("NDSHub_ESP") then
                local h = Instance.new("Highlight")
                h.Name = "NDSHub_ESP"
                h.Adornee = char
                h.FillColor = THEME.ACCENT
                h.FillTransparency = 0.75
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.OutlineTransparency = 0
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = char
            end
        end
    end
end)

-- ---- Anti-AFK ----
task.spawn(function()
    while true do
        task.wait(60)
        if State.antiAFK then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton1(Vector2.new(0, 0))
            end)
        end
    end
end)

-- ---- Auto Respawn ----
local respawnPending = false
RunService.Heartbeat:Connect(function()
    if not State.autoRespawn or respawnPending then return end
    local h = getHum()
    if h and h.Health <= 0 then
        respawnPending = true
        task.delay(0.2, function()
            if State.autoRespawn then
                pcall(function() LocalPlayer:LoadCharacter() end)
            end
            respawnPending = false
        end)
    end
end)

-- ---- Reattach após respawn ----
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if State.fly then
        local hrp = char:WaitForChild("HumanoidRootPart", 2)
        if hrp then toggleFly(true) end
    end
    local h = char:FindFirstChildOfClass("Humanoid")
    if h then
        if State.walkSpeed ~= 16 then h.WalkSpeed = State.walkSpeed end
        if State.jumpPower ~= 50 then h.JumpPower = State.jumpPower end
    end
end)

--=============================================================
-- KEYBINDS
--=============================================================

local keyHandlers = {
    [Enum.KeyCode.F] = function() if toggles.fly then toggles.fly.Set(not State.fly) end end,
    [Enum.KeyCode.N] = function() if toggles.noclip then toggles.noclip.Set(not State.noclip) end end,
    [Enum.KeyCode.R] = function() if toggles.ring then toggles.ring.Set(not State.ring) end end,
    [Enum.KeyCode.T] = function() if toggles.tornado then toggles.tornado.Set(not State.tornado) end end,
    [Enum.KeyCode.E] = function() if toggles.esp then toggles.esp.Set(not State.esp) end end,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local handler = keyHandlers[input.KeyCode]
    if handler then handler() end
end)

notify("NDS Hub carregado — F=Fly, R=Ring, T=Tornado, N=Noclip, E=ESP")
