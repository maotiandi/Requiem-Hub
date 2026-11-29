--[[
    REQUIEM UI  ·  v2
    Standalone Roblox Luau UI library.
    Place this ModuleScript in ReplicatedStorage as "RequiemUI", use it from a LocalScript.

    New in v2:
      · Cinematic dark loading sequence (embers, scanline, rotating sigil, shockwave,
        letter-by-letter title, shimmering progress bar, flash reveal).
      · Real window controls: minimize to a compact floating bar, and close (fade out).
      · RightShift toggles the window. Close keeps the UI reusable via the hotkey.
      · Public window API: UI:Minimize(), UI:Restore(), UI:Hide(), UI:Show(), UI:Toggle().

    Example:
        local RequiemUI = require(game:GetService("ReplicatedStorage"):WaitForChild("RequiemUI"))
        local UI = RequiemUI.new({ Title = "Requiem Hub", Loading = true })
        local Window = UI:CreateWindow()
        local Tab = Window:CreateTab("General")
        Tab:CreateButton({ Name = "Test", Callback = function() print("Clicked") end })
]]

local RequiemUI = {}
RequiemUI.__index = RequiemUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Theme = {
    Void = Color3.fromRGB(4, 3, 8),
    Background = Color3.fromRGB(11, 10, 15),
    Surface = Color3.fromRGB(20, 17, 26),
    Surface2 = Color3.fromRGB(29, 23, 37),
    SurfaceHover = Color3.fromRGB(39, 29, 49),
    Purple = Color3.fromRGB(139, 101, 168),
    PurpleLight = Color3.fromRGB(183, 151, 211),
    Gold = Color3.fromRGB(197, 164, 93),
    GoldLight = Color3.fromRGB(224, 196, 132),
    Text = Color3.fromRGB(232, 225, 237),
    Muted = Color3.fromRGB(145, 135, 154),
    Border = Color3.fromRGB(65, 49, 73),
    Danger = Color3.fromRGB(176, 91, 103),
}

local FONT = Enum.Font.Gotham
local FONT_BOLD = Enum.Font.GothamSemibold

local function create(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props or {}) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or Theme.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    }, parent)
end

local function tween(object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local function gradient(parent, colors, rotation)
    local keypoints = {}
    local count = #colors
    for index, color in ipairs(colors) do
        local position = 0
        if count > 1 then
            position = (index - 1) / (count - 1)
        end
        keypoints[index] = ColorSequenceKeypoint.new(position, color)
    end
    return create("UIGradient", {
        Color = ColorSequence.new(keypoints),
        Rotation = rotation or 0,
    }, parent)
end

local function label(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or Theme.Text,
        TextSize = size or 13,
        Font = bold and FONT_BOLD or FONT,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end

local function button(parent, text, size)
    local b = create("TextButton", {
        AutoButtonColor = false,
        Text = text or "",
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = FONT_BOLD,
        BackgroundColor3 = Theme.Surface2,
        Size = size or UDim2.new(1, 0, 0, 36),
    }, parent)
    corner(b, 7)
    stroke(b, Theme.Border, 0.2)
    b.MouseEnter:Connect(function()
        tween(b, 0.16, { BackgroundColor3 = Theme.SurfaceHover })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.16, { BackgroundColor3 = Theme.Surface2 })
    end)
    return b
end

local function iconButton(parent, glyph, size, accent)
    local b = create("TextButton", {
        AutoButtonColor = false,
        Text = glyph or "",
        TextColor3 = Theme.Muted,
        TextSize = 16,
        Font = FONT_BOLD,
        BackgroundColor3 = Theme.Surface2,
        Size = size or UDim2.fromOffset(30, 26),
    }, parent)
    corner(b, 7)
    local s = stroke(b, Theme.Border, 0.35)
    b.MouseEnter:Connect(function()
        tween(b, 0.15, {
            BackgroundColor3 = accent or Theme.SurfaceHover,
            TextColor3 = Color3.fromRGB(245, 240, 250),
        })
        tween(s, 0.15, { Transparency = 0.75 })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.15, {
            BackgroundColor3 = Theme.Surface2,
            TextColor3 = Theme.Muted,
        })
        tween(s, 0.15, { Transparency = 0.35 })
    end)
    return b
end

local function makeRow(parent, height)
    return create("Frame", {
        BackgroundColor3 = Theme.Surface,
        Size = UDim2.new(1, 0, 0, height or 48),
        BorderSizePixel = 0,
    }, parent)
end

local function addPadding(parent, left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 12),
        PaddingRight = UDim.new(0, right or 12),
        PaddingTop = UDim.new(0, top or 6),
        PaddingBottom = UDim.new(0, bottom or 6),
    }, parent)
end

local function makeList(parent, padding)
    create("UIListLayout", {
        Padding = UDim.new(0, padding or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

function RequiemUI.new(config)
    config = config or {}
    local self = setmetatable({}, RequiemUI)
    self.Title = config.Title or "Requiem Hub"
    self.Subtitle = config.Subtitle or "IN THE SILENCE, WE REMAIN."
    self.Loading = config.Loading ~= false
    self.LoadingDuration = math.max(config.LoadingDuration or 2.6, 0.8)
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    self.Destroyed = false
    self.Hidden = false
    self.Minimized = false
    self.Tabs = {}
    self.BaseSize = UDim2.fromOffset(650, 430)

    local gui = create("ScreenGui", {
        Name = "RequiemUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)
    self.Gui = gui

    local root = create("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = self.BaseSize,
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10,
    }, gui)
    corner(root, 20)
    local rootStroke = stroke(root, Theme.Purple, 0.3, 1.4)
    self.Root = root

    -- slow breathing edge glow
    task.spawn(function()
        while root.Parent and not self.Destroyed do
            tween(rootStroke, 2.4, { Transparency = 0.62 })
            task.wait(2.4)
            tween(rootStroke, 2.4, { Transparency = 0.2 })
            task.wait(2.4)
        end
    end)

    -- scales the whole window down on small / mobile screens
    local uiScale = create("UIScale", { Scale = 1 }, root)
    self.UIScale = uiScale

    ---------------------------------------------------------------- top bar
    local top = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, root)
    self.Topbar = top
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Surface),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(31, 22, 38)),
        }),
        Rotation = 0,
    }, top)

    -- faint gold hairline under the top bar
    local accentLine = create("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
    }, top)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Purple),
            ColorSequenceKeypoint.new(0.5, Theme.Gold),
            ColorSequenceKeypoint.new(1, Theme.Purple),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 0.55),
        }),
    }, accentLine)

    local mark = create("Frame", {
        Position = UDim2.fromOffset(20, 15),
        Size = UDim2.fromOffset(9, 9),
        BackgroundColor3 = Theme.Gold,
        BorderSizePixel = 0,
        Rotation = 45,
    }, top)
    corner(mark, 2)
    stroke(mark, Theme.GoldLight, 0.25, 1)

    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(36, 8),
        Size = UDim2.new(1, -120, 0, 28),
        Text = self.Title,
        TextColor3 = Theme.Text,
        TextSize = 21,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)
    gradient(title, {
        Theme.PurpleLight,
        Theme.GoldLight,
        Theme.PurpleLight,
    })
    self.TitleLabel = title

    local subtitle = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(37, 36),
        Size = UDim2.new(1, -130, 0, 16),
        Text = self.Subtitle,
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    -- window control cluster (minimize / close)
    local controls = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(70, 26),
        BackgroundTransparency = 1,
    }, top)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
    }, controls)

    local minimizeButton = iconButton(controls, "", UDim2.fromOffset(30, 26), Color3.fromRGB(59, 43, 73))
    minimizeButton.Name = "MinimizeButton"
    local dash = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 2),
        BackgroundColor3 = Theme.Muted,
        BorderSizePixel = 0,
    }, minimizeButton)
    corner(dash, 2)
    minimizeButton.MouseEnter:Connect(function()
        tween(dash, 0.15, { BackgroundColor3 = Theme.GoldLight })
    end)
    minimizeButton.MouseLeave:Connect(function()
        tween(dash, 0.15, { BackgroundColor3 = Theme.Muted })
    end)
    minimizeButton.MouseButton1Click:Connect(function()
        self:Minimize()
    end)

    local closeButton = iconButton(controls, "×", UDim2.fromOffset(30, 26), Color3.fromRGB(104, 43, 53))
    closeButton.Name = "CloseButton"
    closeButton.TextSize = 19
    closeButton.MouseButton1Click:Connect(function()
        self:Hide()
    end)

    ---------------------------------------------------------------- sidebar / content
    local sidebar = create("ScrollingFrame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(0, 158, 1, -66),
        BackgroundColor3 = Color3.fromRGB(15, 13, 19),
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Purple,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, root)
    addPadding(sidebar, 10, 10, 14, 12)
    makeList(sidebar, 7)
    self.Sidebar = sidebar
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 14, 24)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 9, 15)),
        }),
        Rotation = 90,
    }, sidebar)

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(158, 66),
        Size = UDim2.new(1, -158, 1, -66),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
    }, root)
    self.Content = content
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 13, 21)),
            ColorSequenceKeypoint.new(0.4, Theme.Background),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 7, 11)),
        }),
        Rotation = 90,
    }, content)

    makeDraggable(top, root)

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == self.ToggleKey and not self.Destroyed then
            self:Toggle()
        end
    end)

    self:_createMinibar()

    local function updateScale()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local inset = GuiService:GetGuiInset()
        local usableWidth = viewport.X - inset.X
        local usableHeight = viewport.Y - inset.Y
        local scale = math.min(
            1,
            (usableWidth - 48) / self.BaseSize.X.Offset,
            (usableHeight - 48) / self.BaseSize.Y.Offset
        )
        scale = math.max(scale, 0.5)
        uiScale.Scale = scale
        if self.MinibarScale then
            self.MinibarScale.Scale = scale
            self.MinibarBaseScale = scale
        end
    end
    updateScale()
    if workspace.CurrentCamera then
        self.ViewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end

    if self.Loading then
        self:_showLoading()
    end
    return self
end

----------------------------------------------------------------- minimized bar
function RequiemUI:_createMinibar()
    local mini = create("Frame", {
        Name = "Minibar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 16),
        Size = UDim2.fromOffset(300, 56),
        BackgroundColor3 = Color3.fromRGB(16, 12, 22),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 30,
    }, self.Gui)
    corner(mini, 16)
    local miniStroke = stroke(mini, Theme.Purple, 0.2, 1.3)
    self.Minibar = mini
    self.MinibarScale = create("UIScale", { Scale = 1 }, mini)

    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 18, 33)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 9, 17)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(21, 15, 10)),
        }),
        Rotation = 90,
    }, mini)

    -- top hairline
    local hairline = create("Frame", {
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -28, 0, 1),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
        ZIndex = 31,
    }, mini)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Purple),
            ColorSequenceKeypoint.new(0.5, Theme.Gold),
            ColorSequenceKeypoint.new(1, Theme.Purple),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, hairline)

    -- bottom sweeping light
    local sweep = create("Frame", {
        Position = UDim2.new(-0.3, 0, 1, -2),
        Size = UDim2.new(0, 70, 0, 1),
        BackgroundColor3 = Theme.GoldLight,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 31,
    }, mini)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, sweep)

    task.spawn(function()
        while sweep.Parent and not self.Destroyed do
            sweep.Position = UDim2.new(-0.3, 0, 1, -2)
            tween(sweep, 2.4, { Position = UDim2.new(1, 0, 1, -2) }, Enum.EasingStyle.Linear)
            task.wait(3.2)
        end
    end)

    -- rotating diamond sigil
    local miniSigil = create("Frame", {
        Position = UDim2.fromOffset(20, 21),
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = Color3.fromRGB(30, 21, 39),
        BorderSizePixel = 0,
        Rotation = 45,
        ZIndex = 31,
    }, mini)
    corner(miniSigil, 3)
    stroke(miniSigil, Theme.Gold, 0.1, 1.2)

    local sigilDot = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.GoldLight,
        BorderSizePixel = 0,
        ZIndex = 32,
    }, miniSigil)
    corner(sigilDot, 2)

    task.spawn(function()
        while miniSigil.Parent and not self.Destroyed do
            tween(miniSigil, 4, { Rotation = miniSigil.Rotation + 180 }, Enum.EasingStyle.Linear)
            task.wait(4)
        end
    end)

    -- breathing border
    task.spawn(function()
        while mini.Parent and not self.Destroyed do
            tween(miniStroke, 1.4, { Transparency = 0.65 })
            task.wait(1.4)
            tween(miniStroke, 1.4, { Transparency = 0.18 })
            task.wait(1.4)
        end
    end)

    local miniTitle = label(mini, self.Title, 13, Theme.Text, true)
    miniTitle.Position = UDim2.fromOffset(44, 8)
    miniTitle.Size = UDim2.new(1, -118, 0, 20)
    create("UIGradient", {
        Color = ColorSequence.new({ Theme.PurpleLight, Theme.GoldLight }),
        Rotation = 0,
    }, miniTitle)

    local miniSub = label(mini, "REQUIEM PROTOCOL  ·  " .. string.upper(self.ToggleKey.Name), 8, Theme.Muted, false)
    miniSub.Position = UDim2.fromOffset(45, 29)
    miniSub.Size = UDim2.new(1, -119, 0, 14)

    local restore = create("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = Color3.fromRGB(27, 21, 35),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -46, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
    }, mini)
    corner(restore, 9)
    local restoreStroke = stroke(restore, Theme.Border, 0.3)
    local windowIcon = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 9),
        BackgroundTransparency = 1,
    }, restore)
    local windowIconStroke = stroke(windowIcon, Theme.Muted, 0.1, 1.3)
    corner(windowIcon, 3)
    local windowIconBar = create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Theme.Muted,
        BorderSizePixel = 0,
    }, windowIcon)
    restore.MouseEnter:Connect(function()
        tween(restore, 0.15, { BackgroundColor3 = Color3.fromRGB(59, 43, 73) })
        tween(restoreStroke, 0.15, { Transparency = 0.8 })
        tween(windowIconStroke, 0.15, { Color = Theme.GoldLight, Transparency = 0 })
        tween(windowIconBar, 0.15, { BackgroundColor3 = Theme.GoldLight })
    end)
    restore.MouseLeave:Connect(function()
        tween(restore, 0.15, { BackgroundColor3 = Color3.fromRGB(27, 21, 35) })
        tween(restoreStroke, 0.15, { Transparency = 0.3 })
        tween(windowIconStroke, 0.15, { Color = Theme.Muted, Transparency = 0.1 })
        tween(windowIconBar, 0.15, { BackgroundColor3 = Theme.Muted })
    end)
    restore.MouseButton1Click:Connect(function()
        self:Restore()
    end)

    local miniClose = create("TextButton", {
        AutoButtonColor = false,
        Text = "×",
        TextColor3 = Theme.Muted,
        TextSize = 17,
        Font = FONT_BOLD,
        BackgroundColor3 = Color3.fromRGB(27, 21, 35),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
    }, mini)
    corner(miniClose, 9)
    local closeStroke = stroke(miniClose, Theme.Border, 0.3)
    miniClose.MouseEnter:Connect(function()
        tween(miniClose, 0.15, { BackgroundColor3 = Color3.fromRGB(104, 43, 53), TextColor3 = Color3.fromRGB(245, 230, 232) })
        tween(closeStroke, 0.15, { Transparency = 0.8 })
    end)
    miniClose.MouseLeave:Connect(function()
        tween(miniClose, 0.15, { BackgroundColor3 = Color3.fromRGB(27, 21, 35), TextColor3 = Theme.Muted })
        tween(closeStroke, 0.15, { Transparency = 0.3 })
    end)
    miniClose.MouseButton1Click:Connect(function()
        self:Hide()
    end)
end

----------------------------------------------------------------- loading
function RequiemUI:_showLoading()
    local root = self.Root
    local overlay = create("TextButton", {
        Name = "LoadingOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Void,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 60,
    }, root)
    corner(overlay, 20)
    self.LoadingOverlay = overlay

    -- deep ambient wash
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 17, 43)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(6, 4, 10)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 10, 5)),
        }),
        Rotation = 58,
    }, overlay)

    -- dark vignette
    local vignette = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 61,
    }, overlay)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 1),
            NumberSequenceKeypoint.new(1, 0.3),
        }),
        Rotation = 90,
    }, vignette)

    -- slow scanline sweep
    local scan = create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.fromScale(0, -0.05),
        BackgroundColor3 = Theme.PurpleLight,
        BackgroundTransparency = 0.8,
        BorderSizePixel = 0,
        ZIndex = 62,
    }, overlay)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.25),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, scan)

    -- rising embers
    for i = 1, 24 do
        local dotSize = math.random(2, 4)
        local x = math.random() * 0.96 + 0.02
        local dot = create("Frame", {
            Size = UDim2.fromOffset(dotSize, dotSize),
            Position = UDim2.fromScale(x, 1.05),
            BackgroundColor3 = (i % 4 == 0) and Theme.Gold or Theme.PurpleLight,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 62,
        }, overlay)
        corner(dot, dotSize)
        task.spawn(function()
            task.wait(math.random() * 2.5)
            while dot.Parent and not self.Destroyed do
                local duration = 3 + math.random() * 2.5
                local drift = (math.random() - 0.5) * 0.08
                dot.Position = UDim2.fromScale(x, 1.05)
                dot.BackgroundTransparency = 1
                tween(dot, math.min(0.5, duration * 0.3), { BackgroundTransparency = 0.15 })
                tween(dot, duration, {
                    Position = UDim2.fromScale(x + drift, -0.08),
                }, Enum.EasingStyle.Linear)
                task.delay(duration * 0.6, function()
                    if dot.Parent then
                        tween(dot, duration * 0.4, { BackgroundTransparency = 1 })
                    end
                end)
                task.wait(duration + 0.2)
            end
        end)
    end

    task.spawn(function()
        while scan.Parent and not self.Destroyed do
            scan.Position = UDim2.fromScale(0, -0.05)
            tween(scan, 2.2, { Position = UDim2.fromScale(0, 1.02) }, Enum.EasingStyle.Linear)
            task.wait(2.9)
        end
    end)

    -- shockwave halo
    local halo = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.32),
        Size = UDim2.fromOffset(120, 120),
        BackgroundTransparency = 1,
        ZIndex = 63,
    }, overlay)
    corner(halo, 999)
    local haloStroke = stroke(halo, Theme.Purple, 0.8, 1)

    task.spawn(function()
        while halo.Parent and not self.Destroyed do
            halo.Size = UDim2.fromOffset(120, 120)
            haloStroke.Transparency = 0.35
            tween(halo, 1.7, { Size = UDim2.fromOffset(210, 210) }, Enum.EasingStyle.Quad)
            tween(haloStroke, 1.7, { Transparency = 1 }, Enum.EasingStyle.Quad)
            task.wait(1.7)
        end
    end)

    -- rotating sigil
    local sigil = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.32),
        Size = UDim2.fromOffset(96, 96),
        BackgroundTransparency = 1,
        ZIndex = 64,
    }, overlay)

    local outer = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(72, 72),
        BackgroundColor3 = Color3.fromRGB(17, 12, 24),
        BackgroundTransparency = 0.35,
        Rotation = 45,
        ZIndex = 65,
    }, sigil)
    corner(outer, 10)
    local outerStroke = stroke(outer, Theme.Purple, 0.15, 1.6)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.PurpleLight),
            ColorSequenceKeypoint.new(0.5, Theme.Gold),
            ColorSequenceKeypoint.new(1, Theme.Purple),
        }),
    }, outerStroke)

    local inner = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(38, 38),
        BackgroundTransparency = 1,
        Rotation = -20,
        ZIndex = 66,
    }, sigil)
    corner(inner, 6)
    stroke(inner, Theme.Gold, 0.55, 1)

    local rift = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(2, 30),
        BackgroundColor3 = Theme.GoldLight,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 67,
    }, sigil)
    corner(rift, 2)

    task.spawn(function()
        while sigil.Parent and not self.Destroyed do
            tween(outer, 3.2, { Rotation = outer.Rotation + 180 }, Enum.EasingStyle.Linear)
            tween(inner, 3.2, { Rotation = inner.Rotation - 360 }, Enum.EasingStyle.Linear)
            task.wait(3.2)
        end
    end)

    task.spawn(function()
        while sigil.Parent and not self.Destroyed do
            tween(outerStroke, 1.15, { Transparency = 0.8 })
            tween(sigil, 1.15, { Size = UDim2.fromOffset(90, 90) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            task.wait(1.15)
            tween(outerStroke, 1.15, { Transparency = 0.1 })
            tween(sigil, 1.15, { Size = UDim2.fromOffset(96, 96) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
            task.wait(1.15)
        end
    end)

    -- letter-by-letter title
    local titleText = string.upper(self.Title)
    local totalWidth = 0
    for i = 1, #titleText do
        local ch = string.sub(titleText, i, i)
        local w = 19
        if ch == " " then
            w = 11
        elseif #ch >= 3 then
            w = 28
        end
        totalWidth = totalWidth + w
    end

    local titleHolder = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.56),
        Size = UDim2.fromOffset(totalWidth, 40),
        BackgroundTransparency = 1,
        ZIndex = 64,
    }, overlay)

    local cursor = 0
    for i = 1, #titleText do
        local ch = string.sub(titleText, i, i)
        local w = 19
        if ch == " " then
            w = 11
        elseif #ch >= 3 then
            w = 28
        end
        local x = cursor
        cursor = cursor + w
        local letter = create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(x, 14),
            Size = UDim2.fromOffset(w, 40),
            Text = ch,
            TextColor3 = Theme.Text,
            TextSize = 28,
            Font = Enum.Font.GothamBold,
            TextTransparency = 1,
            ZIndex = 65,
        }, titleHolder)
        gradient(letter, { Theme.PurpleLight, Theme.GoldLight }, 90)
        task.spawn(function()
            task.wait(0.12 + i * 0.05)
            if letter.Parent then
                tween(letter, 0.35, {
                    TextTransparency = 0,
                    Position = UDim2.fromOffset(x, 0),
                }, Enum.EasingStyle.Back)
            end
        end)
    end

    -- gold underline
    local underline = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.635),
        Size = UDim2.fromOffset(0, 1),
        BackgroundColor3 = Theme.Gold,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 64,
    }, overlay)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Purple),
            ColorSequenceKeypoint.new(0.5, Theme.GoldLight),
            ColorSequenceKeypoint.new(1, Theme.Purple),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, underline)

    task.spawn(function()
        task.wait(0.55)
        if underline.Parent then
            tween(underline, 0.7, { Size = UDim2.fromOffset(200, 1) }, Enum.EasingStyle.Quint)
        end
    end)

    local spacedSubtitle = string.gsub(string.upper(self.Subtitle), ".", "%0 ")
    local sub = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.675),
        Size = UDim2.fromOffset(360, 16),
        BackgroundTransparency = 1,
        Text = spacedSubtitle,
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = FONT,
        TextTransparency = 1,
        ZIndex = 64,
    }, overlay)
    task.spawn(function()
        task.wait(0.8)
        if sub.Parent then
            tween(sub, 0.6, { TextTransparency = 0.1 })
        end
    end)

    -- status line
    local status = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.735),
        Size = UDim2.fromOffset(360, 16),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.PurpleLight,
        TextSize = 10,
        Font = FONT_BOLD,
        TextTransparency = 1,
        ZIndex = 64,
    }, overlay)

    local messages = { "AWAKENING THE SILENCE", "BINDING THE VEIL", "SUMMONING THE PROTOCOL" }
    task.spawn(function()
        for i, message in ipairs(messages) do
            if not overlay.Parent then
                break
            end
            status.Text = message
            tween(status, 0.28, { TextTransparency = 0 })
            task.wait(math.max(self.LoadingDuration / #messages - 0.35, 0.3))
            if i < #messages then
                tween(status, 0.2, { TextTransparency = 1 })
                task.wait(0.2)
            end
        end
    end)

    -- progress track
    local track = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.79),
        Size = UDim2.fromOffset(260, 3),
        BackgroundColor3 = Theme.Surface2,
        BorderSizePixel = 0,
        ZIndex = 64,
    }, overlay)
    corner(track, 4)

    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Theme.Purple,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 65,
    }, track)
    corner(fill, 4)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Purple),
            ColorSequenceKeypoint.new(0.6, Theme.PurpleLight),
            ColorSequenceKeypoint.new(1, Theme.Gold),
        }),
    }, fill)

    local shimmer = create("Frame", {
        Position = UDim2.fromScale(-0.5, 0),
        Size = UDim2.new(0, 60, 1, 0),
        BackgroundColor3 = Theme.GoldLight,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        ZIndex = 66,
    }, fill)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, shimmer)

    task.spawn(function()
        while fill.Parent and not self.Destroyed do
            shimmer.Position = UDim2.fromScale(-0.5, 0)
            tween(shimmer, 1.3, { Position = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Linear)
            task.wait(1.5)
        end
    end)

    local pct = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.835),
        Size = UDim2.fromOffset(80, 14),
        BackgroundTransparency = 1,
        Text = "0%",
        TextColor3 = Theme.Gold,
        TextSize = 10,
        Font = FONT_BOLD,
        ZIndex = 64,
    }, overlay)

    local duration = self.LoadingDuration * 0.92
    tween(fill, duration, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad)

    task.spawn(function()
        local elapsed = 0
        while elapsed < duration and overlay.Parent do
            elapsed = elapsed + task.wait()
            pct.Text = string.format("%d%%", math.clamp(math.floor((elapsed / duration) * 100), 0, 100))
        end
        if overlay.Parent then
            pct.Text = "100%"
        end
    end)

    -- finale: flash + window reveal
    task.spawn(function()
        task.wait(self.LoadingDuration)
        if not overlay.Parent or self.Destroyed then
            return
        end

        status.Text = "REQUIEM PROTOCOL ONLINE"
        status.TextColor3 = Theme.GoldLight
        tween(status, 0.18, { TextTransparency = 0 })

        local flash = create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(196, 172, 240),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 100,
        }, self.Gui)
        tween(flash, 0.1, { BackgroundTransparency = 0.45 })
        task.wait(0.13)

        root.Size = UDim2.fromOffset(610, 404)
        tween(root, 0.6, { Size = self.BaseSize }, Enum.EasingStyle.Quint)

        if overlay.Parent then
            overlay:Destroy()
        end

        tween(flash, 0.55, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        task.wait(0.6)
        flash:Destroy()
    end)
end

----------------------------------------------------------------- window state
function RequiemUI:Minimize()
    if self.Destroyed or self.Minimized or self.Hidden then
        return
    end
    self.Minimized = true
    self.RootPosition = self.Root.Position
    local size = self.Root.Size

    -- 窗口收缩并飞向屏幕顶部中央
    tween(self.Root, 0.32, {
        Position = UDim2.fromScale(0.5, 0.08),
        Size = UDim2.fromOffset(150, 54),
    }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.34, function()
        if self.Minimized then
            self.Root.Visible = false
            self.Root.Position = self.RootPosition
            self.Root.Size = size
        end
    end)

    -- 顶部悬浮条弹出（带缩放回弹）
    local mini = self.Minibar
    local baseScale = self.MinibarBaseScale or self.MinibarScale.Scale
    mini.Visible = true
    mini.Position = UDim2.new(0.5, 0, 0, -40)
    self.MinibarScale.Scale = baseScale * 0.7
    task.delay(0.1, function()
        if self.Minimized then
            tween(mini, 0.42, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
            tween(self.MinibarScale, 0.42, { Scale = baseScale }, Enum.EasingStyle.Back)
        end
    end)
end

function RequiemUI:Restore()
    if self.Destroyed or self.Hidden then
        return
    end
    self.Minimized = false

    -- 悬浮条缩回并上移
    local mini = self.Minibar
    local baseScale = self.MinibarBaseScale or self.MinibarScale.Scale
    tween(mini, 0.24, { Position = UDim2.new(0.5, 0, 0, -46) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tween(self.MinibarScale, 0.24, { Scale = baseScale * 0.65 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    task.delay(0.26, function()
        if not self.Minimized then
            mini.Visible = false
            mini.Position = UDim2.new(0.5, 0, 0, 16)
            self.MinibarScale.Scale = baseScale
        end
    end)

    -- 窗口从顶部展开回原位置
    self.Root.Visible = true
    self.Root.Position = UDim2.fromScale(0.5, 0.1)
    self.Root.Size = UDim2.fromOffset(190, 74)
    tween(self.Root, 0.46, {
        Position = self.RootPosition or UDim2.fromScale(0.5, 0.5),
        Size = self.BaseSize,
    }, Enum.EasingStyle.Back)
end

function RequiemUI:Hide()
    if self.Destroyed or self.Hidden then
        return
    end
    if not self.Minimized then
        self.RootPosition = self.Root.Position
    end
    local position = self.RootPosition or self.Root.Position
    self.Hidden = true
    self.Minimized = false
    if self.Minibar then
        self.Minibar.Visible = false
    end

    -- 关闭时同样收缩飞向顶部
    local size = self.Root.Size
    tween(self.Root, 0.26, {
        Position = UDim2.fromScale(0.5, 0.07),
        Size = UDim2.fromOffset(140, 50),
    }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    task.delay(0.28, function()
        if self.Hidden then
            self.Root.Visible = false
            self.Root.Position = position
            self.Root.Size = size
        end
    end)
end

function RequiemUI:Show()
    if self.Destroyed or not self.Hidden then
        return
    end
    self.Hidden = false
    self.Root.Visible = true
    self.Root.Position = UDim2.fromScale(0.5, 0.09)
    self.Root.Size = UDim2.fromOffset(180, 68)
    tween(self.Root, 0.44, {
        Position = self.RootPosition or UDim2.fromScale(0.5, 0.5),
        Size = self.BaseSize,
    }, Enum.EasingStyle.Back)
end

function RequiemUI:Toggle()
    if self.Destroyed then
        return
    end
    if self.Minimized then
        self:Restore()
    elseif self.Hidden then
        self:Show()
    else
        self:Hide()
    end
end

----------------------------------------------------------------- tabs
function RequiemUI:CreateWindow()
    return self
end

function RequiemUI:CreateTab(name)
    local tab = { UI = self, Name = name or "Tab", IsSelected = false }
    local tabButton = create("TextButton", {
        AutoButtonColor = false,
        Text = tab.Name,
        TextColor3 = Theme.Muted,
        TextSize = 12,
        Font = FONT_BOLD,
        BackgroundColor3 = Color3.fromRGB(23, 19, 29),
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 36),
    }, self.Sidebar)
    corner(tabButton, 7)
    stroke(tabButton, Theme.Border, 0.55)
    addPadding(tabButton, 10, 8, 0, 0)

    local page = create("ScrollingFrame", {
        Name = tab.Name .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Purple,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.Content)
    addPadding(page, 16, 16, 16, 16)
    makeList(page, 9)
    tab.Page = page
    tab.Button = tabButton

    local function paint(selected)
        tab.IsSelected = selected
        tween(tabButton, 0.16, {
            BackgroundColor3 = selected and Color3.fromRGB(46, 33, 57) or Color3.fromRGB(23, 19, 29),
            TextColor3 = selected and Theme.GoldLight or Theme.Muted,
        })
    end

    tabButton.MouseEnter:Connect(function()
        if not tab.IsSelected then
            tween(tabButton, 0.15, {
                BackgroundColor3 = Theme.SurfaceHover,
                TextColor3 = Theme.Text,
            })
        end
    end)
    tabButton.MouseLeave:Connect(function()
        if not tab.IsSelected then
            tween(tabButton, 0.15, {
                BackgroundColor3 = Color3.fromRGB(23, 19, 29),
                TextColor3 = Theme.Muted,
            })
        end
    end)

    local function select()
        for _, item in ipairs(self.Tabs) do
            if item ~= tab then
                item.Page.Visible = false
                item.Button.BackgroundColor3 = Color3.fromRGB(23, 19, 29)
                item.Button.TextColor3 = Theme.Muted
                item.IsSelected = false
            end
        end
        page.Visible = true
        paint(true)
    end
    tabButton.MouseButton1Click:Connect(select)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then
        select()
    end

    function tab:CreateSection(text)
        local section = create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 24),
            Text = string.upper(text or "SECTION"),
            TextColor3 = Theme.Gold,
            TextSize = 11,
            Font = FONT_BOLD,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, self.Page)
        return section
    end

    function tab:CreateParagraph(options)
        options = options or {}
        local row = makeRow(self.Page, options.Height or 66)
        corner(row, 8)
        stroke(row, Theme.Border, 0.45)
        addPadding(row, 12, 12, 8, 8)
        local titleLabel = label(row, options.Title or "Information", 13, Theme.PurpleLight, true)
        titleLabel.Size = UDim2.new(1, 0, 0, 20)
        local body = create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 1, -22),
            Text = options.Content or "",
            TextColor3 = Theme.Muted,
            TextSize = 11,
            Font = FONT,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, row)
        return { SetContent = function(_, value) body.Text = tostring(value) end }
    end

    function tab:CreateButton(options)
        options = options or {}
        local b = button(self.Page, options.Name or "Button", UDim2.new(1, 0, 0, 38))
        b.MouseButton1Click:Connect(function()
            if options.Callback then
                task.spawn(options.Callback)
            end
        end)
        return b
    end

    function tab:CreateToggle(options)
        options = options or {}
        local state = options.Default == true
        local row = makeRow(self.Page, 42)
        corner(row, 8)
        addPadding(row, 12, 10, 3, 3)
        local name = label(row, options.Name or "Toggle", 12, Theme.Text, true)
        name.Size = UDim2.new(1, -65, 1, 0)
        local track = create("TextButton", {
            AutoButtonColor = false,
            Text = "",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(42, 22),
            BackgroundColor3 = state and Theme.Purple or Theme.Surface2,
        }, row)
        corner(track, 20)
        local knob = create("Frame", {
            Size = UDim2.fromOffset(16, 16),
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = state and Theme.GoldLight or Theme.Muted,
        }, track)
        corner(knob, 20)
        local function set(value)
            state = value == true
            tween(track, 0.18, { BackgroundColor3 = state and Theme.Purple or Theme.Surface2 })
            tween(knob, 0.18, {
                Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = state and Theme.GoldLight or Theme.Muted,
            })
            if options.Callback then
                task.spawn(options.Callback, state)
            end
        end
        track.MouseButton1Click:Connect(function()
            set(not state)
        end)
        return { Set = function(_, value) set(value) end, Get = function() return state end }
    end

    function tab:CreateSlider(options)
        options = options or {}
        local min = options.Min or 0
        local max = options.Max or 100
        local value = math.clamp(options.Default or min, min, max)
        local row = makeRow(self.Page, 62)
        corner(row, 8)
        addPadding(row, 12, 12, 7, 7)
        local name = label(row, options.Name or "Slider", 12, Theme.Text, true)
        name.Size = UDim2.new(1, -55, 0, 20)
        local valueText = create("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.fromOffset(55, 20),
            Text = tostring(value),
            TextColor3 = Theme.Gold,
            TextSize = 11,
            Font = FONT_BOLD,
            TextXAlignment = Enum.TextXAlignment.Right,
        }, row)
        local bar = create("TextButton", {
            AutoButtonColor = false,
            Text = "",
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(1, 0, 0, 5),
            BackgroundColor3 = Theme.Surface2,
        }, row)
        corner(bar, 5)
        local fill = create("Frame", {
            Size = UDim2.new((value - min) / math.max(max - min, 1), 0, 1, 0),
            BackgroundColor3 = Theme.Purple,
        }, bar)
        corner(fill, 5)
        local function set(v)
            value = math.clamp(v, min, max)
            local alpha = (value - min) / math.max(max - min, 1)
            tween(fill, 0.08, { Size = UDim2.new(alpha, 0, 1, 0) })
            valueText.Text = tostring(value)
            if options.Callback then
                task.spawn(options.Callback, value)
            end
        end
        local dragging = false
        local function update(input)
            local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            set(math.floor((min + (max - min) * alpha) + 0.5))
        end
        bar.MouseButton1Down:Connect(function(x, y)
            dragging = true
            update({ Position = Vector3.new(x, y, 0) })
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                update(input)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        return { Set = function(_, value) set(value) end, Get = function() return value end }
    end

    function tab:CreateDropdown(options)
        options = options or {}
        local selected = options.Default
        local expanded = false
        local row = makeRow(self.Page, 40)
        corner(row, 8)
        local main = button(row, (options.Name or "Dropdown") .. "  ·  " .. tostring(selected or "Select"), UDim2.new(1, 0, 1, 0))
        main.MouseButton1Click:Connect(function()
            expanded = not expanded
            row.Size = expanded and UDim2.new(1, 0, 0, 40 + math.min(#(options.Options or {}) * 30, 150))
                or UDim2.new(1, 0, 0, 40)
            if expanded then
                local list = create("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(8, 42),
                    Size = UDim2.new(1, -16, 1, -46),
                }, row)
                makeList(list, 3)
                for _, option in ipairs(options.Options or {}) do
                    local choice = button(list, tostring(option), UDim2.new(1, 0, 0, 27))
                    choice.MouseButton1Click:Connect(function()
                        selected = option
                        main.Text = (options.Name or "Dropdown") .. "  ·  " .. tostring(option)
                        expanded = false
                        row.Size = UDim2.new(1, 0, 0, 40)
                        list:Destroy()
                        if options.Callback then
                            task.spawn(options.Callback, option)
                        end
                    end)
                end
            else
                local list = row:FindFirstChildOfClass("Frame")
                if list then
                    list:Destroy()
                end
            end
        end)
        return {
            Get = function() return selected end,
            Set = function(_, value)
                selected = value
                main.Text = (options.Name or "Dropdown") .. "  ·  " .. tostring(value)
            end,
        }
    end

    function tab:CreateInput(options)
        options = options or {}
        local row = makeRow(self.Page, 42)
        corner(row, 8)
        addPadding(row, 10, 10, 5, 5)
        local input = create("TextBox", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = options.Default or "",
            PlaceholderText = options.Placeholder or options.Name or "Enter text...",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = FONT,
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
        input.FocusLost:Connect(function(enterPressed)
            if options.Callback then
                task.spawn(options.Callback, input.Text, enterPressed)
            end
        end)
        return {
            Set = function(_, value) input.Text = tostring(value) end,
            Get = function() return input.Text end,
        }
    end

    function tab:CreateKeybind(options)
        options = options or {}
        local key = options.Default or Enum.KeyCode.Unknown
        local waiting = false
        local row = makeRow(self.Page, 42)
        corner(row, 8)
        addPadding(row, 12, 10, 4, 4)
        local name = label(row, options.Name or "Keybind", 12, Theme.Text, true)
        name.Size = UDim2.new(1, -100, 1, 0)
        local bind = button(row, key.Name, UDim2.fromOffset(85, 28))
        bind.AnchorPoint = Vector2.new(1, 0.5)
        bind.Position = UDim2.new(1, 0, 0.5, 0)
        bind.MouseButton1Click:Connect(function()
            waiting = true
            bind.Text = "..."
        end)
        local connection
        connection = UserInputService.InputBegan:Connect(function(input, processed)
            if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
                key = input.KeyCode
                bind.Text = key.Name
                waiting = false
                if options.Changed then
                    task.spawn(options.Changed, key)
                end
            elseif not waiting and not processed and input.KeyCode == key and options.Callback then
                task.spawn(options.Callback)
            end
        end)
        return {
            Get = function() return key end,
            Set = function(_, value)
                key = value
                bind.Text = value.Name
            end,
            Disconnect = function() connection:Disconnect() end,
        }
    end

    function tab:CreateColorpicker(options)
        options = options or {}
        local color = options.Default or Theme.Purple
        local row = makeRow(self.Page, 42)
        corner(row, 8)
        addPadding(row, 12, 10, 4, 4)
        local name = label(row, options.Name or "Color", 12, Theme.Text, true)
        name.Size = UDim2.new(1, -60, 1, 0)
        local swatch = button(row, "", UDim2.fromOffset(36, 26))
        swatch.AnchorPoint = Vector2.new(1, 0.5)
        swatch.Position = UDim2.new(1, 0, 0.5, 0)
        swatch.BackgroundColor3 = color
        swatch.MouseButton1Click:Connect(function()
            -- Simple built-in cycle; replace with a custom palette if desired.
            color = color == Theme.Purple and Theme.Gold or Theme.Purple
            tween(swatch, 0.2, { BackgroundColor3 = color })
            if options.Callback then
                task.spawn(options.Callback, color)
            end
        end)
        return {
            Get = function() return color end,
            Set = function(_, value)
                color = value
                swatch.BackgroundColor3 = value
            end,
        }
    end

    return tab
end

function RequiemUI:Notify(options)
    options = options or {}
    local toast = create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, 80),
        Size = UDim2.fromOffset(260, 72),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, self.Gui)
    corner(toast, 9)
    stroke(toast, Theme.Gold, 0.35)
    local title = label(toast, options.Title or "Requiem Hub", 13, Theme.Gold, true)
    title.Position = UDim2.fromOffset(12, 8)
    title.Size = UDim2.new(1, -24, 0, 20)
    local body = label(toast, options.Content or "", 11, Theme.Muted, false)
    body.Position = UDim2.fromOffset(12, 32)
    body.Size = UDim2.new(1, -24, 0, 28)
    body.TextWrapped = true
    tween(toast, 0.35, { Position = UDim2.new(1, -20, 1, -20) })
    task.delay(options.Duration or 3, function()
        if toast.Parent then
            tween(toast, 0.25, { Position = UDim2.new(1, -20, 1, 80), BackgroundTransparency = 1 })
            task.wait(0.3)
            toast:Destroy()
        end
    end)
    return toast
end

function RequiemUI:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    if self.ViewportConnection then
        self.ViewportConnection:Disconnect()
        self.ViewportConnection = nil
    end
    if self.Gui then
        self.Gui:Destroy()
    end
end

return RequiemUI
