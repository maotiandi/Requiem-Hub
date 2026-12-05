local RequiemUI = {}
RequiemUI.__index = RequiemUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local InputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local C = {
    void = Color3.fromRGB(3, 2, 6),
    bg = Color3.fromRGB(11, 8, 16),
    surface = Color3.fromRGB(18, 13, 26),
    surface2 = Color3.fromRGB(27, 20, 38),
    hover = Color3.fromRGB(41, 30, 56),
    active = Color3.fromRGB(53, 38, 72),
    purple = Color3.fromRGB(133, 76, 222),
    purpleLight = Color3.fromRGB(198, 160, 255),
    blood = Color3.fromRGB(198, 42, 76),
    bloodLight = Color3.fromRGB(255, 102, 130),
    text = Color3.fromRGB(236, 228, 248),
    muted = Color3.fromRGB(158, 140, 186),
    dim = Color3.fromRGB(112, 94, 140),
    border = Color3.fromRGB(58, 43, 80),
}
local FONT = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold
local FONT_BLACK = Enum.Font.GothamBlack

local function create(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    o.Parent = parent
    return o
end

local function corner(o, r)
    return create("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function stroke(o, c, t, th)
    return create("UIStroke", { Color = c or C.border, Transparency = t or 0, Thickness = th or 1 }, o)
end

local function tween(o, d, props, style, dir)
    local a = TweenService:Create(o, TweenInfo.new(d or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
    a:Play()
    return a
end

local function gradient(parent, colors, rot, trans)
    local keys = {}
    local n = #colors
    for i, c in ipairs(colors) do
        keys[i] = ColorSequenceKeypoint.new(n > 1 and (i - 1) / (n - 1) or 0, c)
    end
    local props = { Color = ColorSequence.new(keys), Rotation = rot or 0 }
    if trans then
        props.Transparency = trans
    end
    return create("UIGradient", props, parent)
end

local function label(parent, text, size, color, bold)
    return create("TextLabel", {
        BackgroundTransparency = 1, Text = text or "", TextColor3 = color or C.text,
        TextSize = size or 13, Font = bold and FONT_BOLD or FONT,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
    }, parent)
end

local function shine(target)
    target.ClipsDescendants = true
    local s = create("Frame", {
        Size = UDim2.new(0.4, 0, 1.8, 0), Position = UDim2.fromScale(-0.9, -0.4),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9,
        BorderSizePixel = 0, Rotation = 18, ZIndex = 4,
    }, target)
    gradient(s, { Color3.new(1, 1, 1), Color3.new(1, 1, 1) }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 1),
    }))
    local busy = false
    return function()
        if busy then return end
        busy = true
        s.Position = UDim2.fromScale(-0.9, -0.4)
        tween(s, 0.5, { Position = UDim2.fromScale(1.5, -0.4) }, Enum.EasingStyle.Linear)
        task.delay(0.55, function() busy = false end)
    end
end

local function button(parent, text, size, primary)
    local b = create("TextButton", {
        AutoButtonColor = false, Text = text or "", TextColor3 = primary and Color3.fromRGB(255, 248, 255) or C.text,
        TextSize = 14, Font = FONT_BOLD, BackgroundColor3 = primary and Color3.fromRGB(58, 30, 92) or Color3.fromRGB(27, 20, 39),
        Size = size or UDim2.new(1, 0, 0, 40), BorderSizePixel = 0,
    }, parent)
    corner(b, 10)
    local s = stroke(b, primary and C.purple or C.border, primary and 0.25 or 0.45, primary and 1.2 or 1)
    if primary then
        create("UIGradient", {
            Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.purpleLight), ColorSequenceKeypoint.new(0.5, C.blood), ColorSequenceKeypoint.new(1, C.purple) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.5) }),
        }, s)
    end
    local sweep = shine(b)
    b.MouseEnter:Connect(function()
        tween(b, 0.16, { BackgroundColor3 = primary and Color3.fromRGB(76, 39, 118) or C.hover, TextColor3 = Color3.fromRGB(255, 250, 255) })
        tween(s, 0.16, { Transparency = 0 })
        sweep()
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.18, { BackgroundColor3 = primary and Color3.fromRGB(58, 30, 92) or Color3.fromRGB(27, 20, 39), TextColor3 = primary and Color3.fromRGB(255, 248, 255) or C.text })
        tween(s, 0.18, { Transparency = primary and 0.25 or 0.45 })
    end)
    return b
end

local function iconButton(parent, glyph, size, accent)
    local b = create("TextButton", {
        AutoButtonColor = false, Text = glyph or "", TextColor3 = C.muted, TextSize = 17, Font = FONT_BOLD,
        BackgroundColor3 = Color3.fromRGB(31, 23, 43), Size = size or UDim2.fromOffset(32, 28), BorderSizePixel = 0,
    }, parent)
    corner(b, 8)
    local s = stroke(b, C.border, 0.3, 1)
    b.MouseEnter:Connect(function()
        tween(b, 0.15, { BackgroundColor3 = C.hover, TextColor3 = Color3.fromRGB(255, 246, 255) })
        tween(s, 0.15, { Transparency = 0.7, Color = accent or C.purple })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.18, { BackgroundColor3 = Color3.fromRGB(31, 23, 43), TextColor3 = C.muted })
        tween(s, 0.18, { Transparency = 0.3, Color = C.border })
    end)
    return b
end

local function row(parent, h)
    local r = create("Frame", { BackgroundColor3 = C.surface, Size = UDim2.new(1, 0, 0, h or 46), BorderSizePixel = 0 }, parent)
    corner(r, 10)
    gradient(r, { Color3.fromRGB(24, 18, 34), Color3.fromRGB(16, 12, 23) }, 12)
    stroke(r, C.border, 0.55, 1)
    return r
end

local function padding(o, l, r, t, b)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, l or 12), PaddingRight = UDim.new(0, r or 12),
        PaddingTop = UDim.new(0, t or 6), PaddingBottom = UDim.new(0, b or 6),
    }, o)
end

local function list(o, gap)
    create("UIListLayout", { Padding = UDim.new(0, gap or 8), SortOrder = Enum.SortOrder.LayoutOrder }, o)
end

local function draggable(handle, target)
    local dragging, startPos, startAbs, startSize
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            startAbs = target.AbsolutePosition
            startSize = target.AbsoluteSize
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    InputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
            local d = input.Position - startPos
            local x = math.clamp(startAbs.X + d.X, 8, math.max(vp.X - startSize.X - 8, 8))
            local y = math.clamp(startAbs.Y + d.Y, 8, math.max(vp.Y - startSize.Y - 8, 8))
            target.Position = UDim2.new(0, x + startSize.X * 0.5, 0, y)
        end
    end)
end

function RequiemUI.new(config)
    config = config or {}
    local self = setmetatable({}, RequiemUI)
    self.Title = config.Title or "Requiem Hub"
    self.Subtitle = config.Subtitle or "IN THE SILENCE, WE REMAIN."
    self.Loading = config.Loading ~= false
    self.LoadingDuration = math.max(config.LoadingDuration or 2.8, 1)
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    self.Destroyed = false
    self.Hidden = false
    self.Minimized = false
    self.Tabs = {}
    self.BaseSize = UDim2.fromOffset(660, 450)
    self.TopbarHeight = 72
    self.SidebarWidth = 172
    self.CurrentScale = 1
    self.TopOffset = 48

    local gui = create("ScreenGui", {
        Name = "RequiemUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)
    self.Gui = gui

    local root = create("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, self.TopOffset),
        Size = self.BaseSize, BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10,
    }, gui)
    corner(root, 18)
    local rootStroke = stroke(root, C.purple, 0.25, 1.5)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.purpleLight), ColorSequenceKeypoint.new(0.5, C.purple),
            ColorSequenceKeypoint.new(0.75, C.blood), ColorSequenceKeypoint.new(1, C.purple),
        }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.15) }),
    }, rootStroke)
    gradient(root, { Color3.fromRGB(18, 13, 26), Color3.fromRGB(8, 6, 12), Color3.fromRGB(20, 9, 20) }, 42)
    self.Root = root

    task.spawn(function()
        while root.Parent and not self.Destroyed do
            tween(rootStroke, 2.6, { Transparency = 0.62 })
            task.wait(2.6)
            tween(rootStroke, 2.6, { Transparency = 0.18 })
            task.wait(2.6)
        end
    end)

    local uiScale = create("UIScale", { Scale = 1 }, root)
    self.UIScale = uiScale

    local top = create("Frame", {
        Name = "Topbar", Size = UDim2.new(1, 0, 0, 72), BackgroundColor3 = C.surface,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 5,
    }, root)
    self.Topbar = top
    gradient(top, { Color3.fromRGB(30, 21, 44), Color3.fromRGB(19, 13, 29), Color3.fromRGB(24, 12, 24) }, 0)
    create("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.87, BorderSizePixel = 0, ZIndex = 6 }, top)

    local logo = create("Frame", {
        Position = UDim2.fromOffset(22, 22), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = C.surface2,
        BorderSizePixel = 0, Rotation = 45, ZIndex = 6,
    }, top)
    corner(logo, 7)
    gradient(logo, { Color3.fromRGB(52, 31, 80), Color3.fromRGB(21, 13, 32) }, 135)
    local logoStroke = stroke(logo, C.purple, 0.1, 1.5)
    create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.purpleLight), ColorSequenceKeypoint.new(1, C.blood) }) }, logoStroke)
    local logoCore = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(9, 9),
        BackgroundColor3 = C.purpleLight, BorderSizePixel = 0, ZIndex = 7,
    }, logo)
    corner(logoCore, 2)
    gradient(logoCore, { C.purpleLight, C.bloodLight })
    task.spawn(function()
        while logo.Parent and not self.Destroyed do
            tween(logoStroke, 1.8, { Transparency = 0.6 })
            task.wait(1.8)
            tween(logoStroke, 1.8, { Transparency = 0.1 })
            task.wait(1.8)
        end
    end)

    local title = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 11), Size = UDim2.new(1, -270, 0, 28),
        Text = self.Title, TextColor3 = C.text, TextSize = 22, Font = FONT_BOLD,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0, ZIndex = 6,
    }, top)
    gradient(title, { C.purpleLight, Color3.fromRGB(247, 240, 255), C.bloodLight }, 0)
    stroke(title, C.purple, 0.82, 2)
    self.TitleLabel = title

    local subtitle = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(63, 40), Size = UDim2.new(1, -270, 0, 16),
        Text = string.upper(self.Subtitle), TextColor3 = C.dim, TextSize = 10, Font = FONT_BOLD,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0, ZIndex = 6,
    }, top)

    local chip = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -120, 0.5, 0), Size = UDim2.fromOffset(74, 22),
        BackgroundColor3 = Color3.fromRGB(22, 14, 26), BorderSizePixel = 0, ZIndex = 6,
    }, top)
    corner(chip, 11)
    stroke(chip, C.blood, 0.62, 1)
    local dot = create("Frame", {
        Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = C.blood, BorderSizePixel = 0, ZIndex = 7,
    }, chip)
    corner(dot, 6)
    local dotStroke = stroke(dot, C.bloodLight, 0.3, 2)
    create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(23, 0), Size = UDim2.new(1, -28, 1, 0),
        Text = "ONLINE", TextColor3 = C.bloodLight, TextSize = 9, Font = FONT_BOLD,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, ZIndex = 7,
    }, chip)
    task.spawn(function()
        while dot.Parent and not self.Destroyed do
            tween(dotStroke, 1.1, { Transparency = 0.85 })
            task.wait(1.1)
            tween(dotStroke, 1.1, { Transparency = 0.2 })
            task.wait(1.1)
        end
    end)

    local controls = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(71, 30), BackgroundTransparency = 1, ZIndex = 6,
    }, top)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7),
    }, controls)
    local minBtn = iconButton(controls, "—", UDim2.fromOffset(32, 30), C.purple)
    minBtn.MouseButton1Click:Connect(function() self:Minimize() end)
    local closeBtn = iconButton(controls, "✕", UDim2.fromOffset(32, 30), C.blood)
    closeBtn.TextSize = 14
    closeBtn.MouseButton1Click:Connect(function() self:Hide() end)

    local accent = create("Frame", {
        Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 6,
    }, top)
    gradient(accent, { C.purple, C.blood, C.purple }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    }))

    local sideWrap = create("Frame", {
        Position = UDim2.fromOffset(0, 72), Size = UDim2.new(0, 172, 1, -72),
        BackgroundColor3 = Color3.fromRGB(13, 9, 19), BorderSizePixel = 0, ZIndex = 4,
    }, root)
    gradient(sideWrap, { Color3.fromRGB(20, 14, 28), Color3.fromRGB(9, 7, 14) }, 90)
    local sideLine = create("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 5,
    }, sideWrap)
    gradient(sideLine, { C.purple, C.blood, C.purple }, 90, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 0.7),
    }))
    local caption = label(sideWrap, "N A V I G A T I O N", 9, C.dim, true)
    caption.Position = UDim2.fromOffset(16, 11)
    caption.Size = UDim2.new(1, -24, 0, 14)
    caption.ZIndex = 5

    local sidebar = create("ScrollingFrame", {
        Name = "Sidebar", Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 1, -82),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.purple, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 5,
    }, sideWrap)
    padding(sidebar, 12, 10, 4, 8)
    list(sidebar, 7)
    self.Sidebar = sidebar

    local footer = create("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 5,
    }, sideWrap)
    local fl = create("Frame", {
        Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0),
        BackgroundColor3 = C.purple, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 6,
    }, footer)
    gradient(fl, { C.purple, C.blood }, 0, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }))
    local nd = create("Frame", {
        Position = UDim2.fromOffset(16, 13), Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = C.blood, BorderSizePixel = 0, ZIndex = 6,
    }, footer)
    corner(nd, 5)
    stroke(nd, C.bloodLight, 0.35, 2)
    local nl = label(footer, "NODE 01  ·  SECURE", 8, C.dim, true)
    nl.Position = UDim2.fromOffset(28, 6)
    nl.Size = UDim2.new(1, -36, 0, 20)
    nl.ZIndex = 6
    local keyChip = create("Frame", {
        Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -24, 0, 18),
        BackgroundColor3 = Color3.fromRGB(24, 16, 32), BorderSizePixel = 0, ZIndex = 6,
    }, footer)
    corner(keyChip, 6)
    stroke(keyChip, C.purple, 0.68, 1)
    local kt = label(keyChip, string.upper(self.ToggleKey.Name) .. "  ·  呼出 / 隐藏", 8, C.muted, true)
    kt.Size = UDim2.fromScale(1, 1)
    kt.TextXAlignment = Enum.TextXAlignment.Center
    kt.ZIndex = 7

    local content = create("Frame", {
        Name = "Content", Position = UDim2.fromOffset(172, 72), Size = UDim2.new(1, -172, 1, -72),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, ZIndex = 3,
    }, root)
    self.Content = content
    gradient(content, { Color3.fromRGB(15, 11, 22), C.bg, Color3.fromRGB(9, 6, 13) }, 90)
    local wm = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, 4), Size = UDim2.new(1, -20, 0, 64),
        BackgroundTransparency = 1, Text = "REQUIEM", TextColor3 = C.purple, TextTransparency = 0.94,
        TextSize = 50, Font = FONT_BLACK, TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Bottom, BorderSizePixel = 0, ZIndex = 0,
    }, content)
    local orb = create("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 60, 0, -110), Size = UDim2.fromOffset(300, 300),
        BackgroundColor3 = C.purple, BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 0,
    }, content)
    corner(orb, 999)
    create("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
        Rotation = 210,
    }, orb)

    local function updateScale()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local inset = GuiService:GetGuiInset()
        self.TopOffset = inset.Y + 8
        local scale = math.min((vp.X - 28) / 660, (vp.Y - inset.Y - 48) / 450, 1.12)
        scale = math.clamp(scale, 0.52, 1.12)
        self.CurrentScale = scale
        uiScale.Scale = scale
        if self.MinibarScale then
            self.MinibarScale.Scale = scale
        end
        if not self.UserMoved and not self.Minimized and not self.Hidden then
            root.Position = UDim2.new(0.5, 0, 0, self.TopOffset)
        end
        if self.MinibarRoot and self.Minimized then
            self.MinibarRoot.Position = UDim2.new(0.5, 0, 0, self.TopOffset)
        end
    end
    self.UpdateScale = updateScale
    updateScale()
    if workspace.CurrentCamera then
        self.ViewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end

    draggable(top, root)
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            self.UserMoved = true
        end
    end)
    self.InputConnection = InputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == self.ToggleKey and not self.Destroyed then
            self:Toggle()
        end
    end)

    local nr = create("Frame", {
        Name = "Notifies", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(300, 0), BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 80,
    }, gui)
    create("UIListLayout", {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, nr)
    self.NotifyRoot = nr
    self.NotifyOrder = 0

    self:_createMinibar()
    updateScale()
    if self.Loading then
        self:_showLoading()
    else
        self:_playIntro()
    end
    return self
end

function RequiemUI:_playIntro()
    self.Root.Position = UDim2.new(0.5, 0, 0, self.TopOffset - 26)
    self.UIScale.Scale = self.CurrentScale * 0.9
    self.Root.Rotation = -0.6
    tween(self.UIScale, 0.62, { Scale = self.CurrentScale }, Enum.EasingStyle.Back)
    tween(self.Root, 0.62, { Position = UDim2.new(0.5, 0, 0, self.TopOffset), Rotation = 0 }, Enum.EasingStyle.Back)
end

-- 最小化悬浮条
function RequiemUI:_createMinibar()
    local root = create("Frame", {
        Name = "MinibarRoot", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, self.TopOffset),
        Size = UDim2.fromOffset(430, 84), BackgroundTransparency = 1, Visible = false, ZIndex = 40,
    }, self.Gui)
    self.MinibarRoot = root
    self.MinibarScale = create("UIScale", { Scale = self.CurrentScale }, root)

    local aura = create("Frame", {
        Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(1, 4, 1, 4),
        BackgroundTransparency = 1, ZIndex = 40,
    }, root)
    corner(aura, 25)
    local auraStroke = stroke(aura, C.blood, 0.55, 2)
    create("UIGradient", {
        Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.bloodLight), ColorSequenceKeypoint.new(0.5, C.purple), ColorSequenceKeypoint.new(1, C.blood) }),
    }, auraStroke)

    local mini = create("Frame", {
        Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(414, 70),
        BackgroundColor3 = Color3.fromRGB(15, 10, 21), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 41,
    }, root)
    corner(mini, 19)
    gradient(mini, { Color3.fromRGB(28, 19, 40), Color3.fromRGB(12, 9, 18), Color3.fromRGB(31, 12, 24) }, 40)
    local miniStroke = stroke(mini, C.purple, 0.2, 1.4)
    local hair = create("Frame", {
        Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -44, 0, 1),
        BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 42,
    }, mini)
    gradient(hair, { C.purple, C.bloodLight, C.purple }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1),
    }))
    local sweep = create("Frame", {
        Position = UDim2.new(-0.3, 0, 1, -2), Size = UDim2.new(0, 110, 0, 2),
        BackgroundColor3 = C.bloodLight, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 42,
    }, mini)
    gradient(sweep, { C.purple, C.bloodLight }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    }))

    local sigil = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(40, 35), Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Color3.fromRGB(30, 18, 42), BorderSizePixel = 0, Rotation = 45, ZIndex = 42,
    }, mini)
    corner(sigil, 7)
    gradient(sigil, { Color3.fromRGB(50, 29, 76), Color3.fromRGB(20, 11, 28) }, 135)
    local sigilStroke = stroke(sigil, C.purpleLight, 0.15, 1.3)
    local core = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = C.bloodLight, BorderSizePixel = 0, ZIndex = 43,
    }, sigil)
    corner(core, 3)
    gradient(core, { C.purpleLight, C.blood })
    stroke(core, C.bloodLight, 0.25, 2)

    local mt = label(mini, self.Title, 17, C.text, true)
    mt.Position = UDim2.fromOffset(66, 11)
    mt.Size = UDim2.new(1, -220, 0, 24)
    mt.ZIndex = 43
    gradient(mt, { C.purpleLight, C.text, C.bloodLight }, 0)
    local ms = label(mini, string.upper(self.ToggleKey.Name) .. "  ·  协议后台运行中", 10, C.muted, true)
    ms.Position = UDim2.fromOffset(67, 36)
    ms.Size = UDim2.new(1, -221, 0, 16)
    ms.ZIndex = 43
    local live = create("Frame", {
        Position = UDim2.fromOffset(269, 39), Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = C.blood, BorderSizePixel = 0, ZIndex = 43,
    }, mini)
    corner(live, 5)
    stroke(live, C.bloodLight, 0.2, 2)

    local restore = button(mini, "展 开", UDim2.fromOffset(88, 34), true)
    restore.AnchorPoint = Vector2.new(1, 0.5)
    restore.Position = UDim2.new(1, -48, 0.5, 0)
    restore.TextSize = 13
    restore.ZIndex = 43
    restore.MouseButton1Click:Connect(function() self:Restore() end)

    local closeMini = iconButton(mini, "✕", UDim2.fromOffset(26, 26), C.blood)
    closeMini.AnchorPoint = Vector2.new(1, 0.5)
    closeMini.Position = UDim2.new(1, -14, 0.5, 0)
    closeMini.TextSize = 12
    closeMini.ZIndex = 43
    closeMini.MouseButton1Click:Connect(function() self:Hide() end)

    task.spawn(function()
        while aura.Parent and not self.Destroyed do
            tween(auraStroke, 1.5, { Transparency = 0.15 })
            task.wait(1.5)
            tween(auraStroke, 1.5, { Transparency = 0.6 })
            task.wait(1.5)
        end
    end)
    task.spawn(function()
        while sigil.Parent and not self.Destroyed do
            sigil.Rotation = 45
            tween(sigil, 6, { Rotation = -315 }, Enum.EasingStyle.Linear)
            task.wait(6)
        end
    end)
    task.spawn(function()
        while mini.Parent and not self.Destroyed do
            tween(miniStroke, 1.6, { Transparency = 0.6 })
            task.wait(1.6)
            tween(miniStroke, 1.6, { Transparency = 0.14 })
            task.wait(1.6)
        end
    end)
    task.spawn(function()
        while sweep.Parent and not self.Destroyed do
            sweep.Position = UDim2.new(-0.3, 0, 1, -2)
            tween(sweep, 2.2, { Position = UDim2.new(1, 0, 1, -2) }, Enum.EasingStyle.Linear)
            task.wait(3.1)
        end
    end)
    task.spawn(function()
        while live.Parent and not self.Destroyed do
            tween(live, 0.9, { BackgroundTransparency = 0.7 })
            task.wait(0.9)
            tween(live, 0.9, { BackgroundTransparency = 0 })
            task.wait(0.9)
        end
    end)
end

function RequiemUI:_burst(accent)
    local y = self.TopOffset + 32
    local ring = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(80, 80),
        BackgroundTransparency = 1, ZIndex = 90,
    }, self.Gui)
    corner(ring, 999)
    local rs = stroke(ring, accent or C.blood, 0.25, 2)
    create("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.purpleLight), ColorSequenceKeypoint.new(1, C.blood) }) }, rs)
    tween(ring, 0.7, { Size = UDim2.fromOffset(560, 560) }, Enum.EasingStyle.Quint)
    tween(rs, 0.7, { Transparency = 1 })
    task.delay(0.75, function() if ring.Parent then ring:Destroy() end end)
    for i = 1, 14 do
        local s = math.random(2, 4)
        local a = math.rad(math.random(-24, 24) + (i % 2 == 0 and 180 or 0))
        local d = math.random(110, 330)
        local p = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(s, s),
            BackgroundColor3 = i % 3 == 0 and C.bloodLight or C.purpleLight, BorderSizePixel = 0, ZIndex = 92,
        }, self.Gui)
        corner(p, s)
        task.delay(i * 0.008, function()
            if p.Parent then
                tween(p, 0.55, {
                    Position = UDim2.new(0.5, math.cos(a) * d, 0, y + math.sin(a) * d * 0.45),
                    BackgroundTransparency = 1, Size = UDim2.fromOffset(s * 0.2, s * 0.2),
                }, Enum.EasingStyle.Quint)
                task.delay(0.6, function() if p.Parent then p:Destroy() end end)
            end
        end)
    end
end

function RequiemUI:Minimize()
    if self.Destroyed or self.Minimized or self.Hidden then return end
    if self.LoadingOverlay and self.LoadingOverlay.Parent then return end
    self.Minimized = true
    self.SavedPosition = self.UserMoved and self.Root.Position or UDim2.new(0.5, 0, 0, self.TopOffset)
    self:_burst(C.blood)
    tween(self.Root, 0.36, { Position = UDim2.new(0.5, 0, 0, self.TopOffset + 10), Rotation = 1.4 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tween(self.UIScale, 0.36, { Scale = self.CurrentScale * 0.045 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    task.delay(0.38, function()
        if self.Minimized then
            self.Root.Visible = false
            self.Root.Rotation = 0
            self.Root.Position = self.SavedPosition
            self.UIScale.Scale = self.CurrentScale
        end
    end)
    local mini = self.MinibarRoot
    mini.Visible = true
    mini.Position = UDim2.new(0.5, 0, 0, self.TopOffset - 76)
    self.MinibarScale.Scale = self.CurrentScale * 0.8
    task.delay(0.1, function()
        if self.Minimized then
            tween(mini, 0.5, { Position = UDim2.new(0.5, 0, 0, self.TopOffset) }, Enum.EasingStyle.Back)
            tween(self.MinibarScale, 0.5, { Scale = self.CurrentScale }, Enum.EasingStyle.Back)
        end
    end)
end

function RequiemUI:Restore()
    if self.Destroyed or self.Hidden then return end
    self.Minimized = false
    local mini, base = self.MinibarRoot, self.CurrentScale
    tween(mini, 0.28, { Position = UDim2.new(0.5, 0, 0, self.TopOffset - 84) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tween(self.MinibarScale, 0.28, { Scale = base * 0.7 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    task.delay(0.3, function()
        if not self.Minimized and self.MinibarRoot then
            mini.Visible = false
            mini.Position = UDim2.new(0.5, 0, 0, self.TopOffset)
            self.MinibarScale.Scale = base
        end
    end)
    self:_burst(C.purple)
    self.Root.Visible = true
    self.Root.Position = UDim2.new(0.5, 0, 0, self.TopOffset - 12)
    self.Root.Rotation = -1.6
    self.UIScale.Scale = base * 0.05
    task.delay(0.05, function()
        if not self.Minimized and not self.Hidden then
            tween(self.Root, 0.56, { Position = self.SavedPosition or UDim2.new(0.5, 0, 0, self.TopOffset), Rotation = 0 }, Enum.EasingStyle.Back)
            tween(self.UIScale, 0.56, { Scale = base }, Enum.EasingStyle.Back)
        end
    end)
end

function RequiemUI:Hide()
    if self.Destroyed or self.Hidden then return end
    if self.LoadingOverlay and self.LoadingOverlay.Parent then return end
    if self.Minimized then
        self.Hidden = true
        self.Minimized = false
        local mini = self.MinibarRoot
        tween(mini, 0.26, { Position = UDim2.new(0.5, 0, 0, self.TopOffset - 84) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        tween(self.MinibarScale, 0.26, { Scale = self.CurrentScale * 0.65 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        task.delay(0.28, function()
            if self.Hidden then
                mini.Visible = false
                mini.Position = UDim2.new(0.5, 0, 0, self.TopOffset)
                self.MinibarScale.Scale = self.CurrentScale
                self.Root.Visible = false
                self.Root.Rotation = 0
                self.Root.Position = self.SavedPosition or UDim2.new(0.5, 0, 0, self.TopOffset)
                self.UIScale.Scale = self.CurrentScale
            end
        end)
        return
    end
    self.SavedPosition = self.UserMoved and self.Root.Position or UDim2.new(0.5, 0, 0, self.TopOffset)
    self.Hidden = true
    self:_burst(C.blood)
    local flash = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.blood,
        BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 89,
    }, self.Gui)
    tween(flash, 0.34, { BackgroundTransparency = 1 })
    task.delay(0.36, function() if flash.Parent then flash:Destroy() end end)
    tween(self.Root, 0.3, { Position = UDim2.new(0.5, 0, 0, self.TopOffset + 8), Rotation = 2 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tween(self.UIScale, 0.3, { Scale = self.CurrentScale * 0.02 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    task.delay(0.32, function()
        if self.Hidden then
            self.Root.Visible = false
            self.Root.Rotation = 0
            self.Root.Position = self.SavedPosition
            self.UIScale.Scale = self.CurrentScale
        end
    end)
end

function RequiemUI:Show()
    if self.Destroyed or not self.Hidden then return end
    self.Hidden = false
    self:_burst(C.purple)
    if self.MinibarRoot then
        self.MinibarRoot.Visible = false
        self.MinibarRoot.Position = UDim2.new(0.5, 0, 0, self.TopOffset)
        self.MinibarScale.Scale = self.CurrentScale
    end
    local base = self.CurrentScale
    self.Root.Visible = true
    self.Root.Position = UDim2.new(0.5, 0, 0, self.TopOffset - 14)
    self.Root.Rotation = -1.4
    self.UIScale.Scale = base * 0.04
    tween(self.Root, 0.52, { Position = self.SavedPosition or UDim2.new(0.5, 0, 0, self.TopOffset), Rotation = 0 }, Enum.EasingStyle.Back)
    tween(self.UIScale, 0.52, { Scale = base }, Enum.EasingStyle.Back)
end

function RequiemUI:Toggle()
    if self.Destroyed then return end
    if self.Minimized then
        self:Restore()
    elseif self.Hidden then
        self:Show()
    else
        self:Minimize()
    end
end

-- 加载器
function RequiemUI:_showLoading()
    local root = self.Root
    local ov = create("TextButton", {
        Name = "LoadingOverlay", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.void,
        AutoButtonColor = false, Text = "", BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 60,
    }, root)
    corner(ov, 18)
    self.LoadingOverlay = ov
    gradient(ov, { Color3.fromRGB(30, 16, 44), Color3.fromRGB(6, 4, 10), Color3.fromRGB(36, 8, 22) }, 55)

    local vig = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 61 }, ov)
    create("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0.25) }),
        Rotation = 90,
    }, vig)

    for i = 1, 18 do
        local s = math.random(2, 4)
        local x = math.random() * 0.94 + 0.03
        local p = create("Frame", {
            Size = UDim2.fromOffset(s, s), Position = UDim2.fromScale(x, 1.05),
            BackgroundColor3 = i % 4 == 0 and C.blood or C.purpleLight, BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 62,
        }, ov)
        corner(p, s)
        task.spawn(function()
            task.wait(math.random() * 2.2)
            while p.Parent and not self.Destroyed do
                local d = 2.8 + math.random() * 2.6
                local drift = (math.random() - 0.5) * 0.1
                p.Position = UDim2.fromScale(x, 1.05)
                p.BackgroundTransparency = 1
                tween(p, 0.4, { BackgroundTransparency = 0.15 })
                tween(p, d, { Position = UDim2.fromScale(x + drift, -0.08) }, Enum.EasingStyle.Linear)
                task.delay(d * 0.55, function() if p.Parent then tween(p, d * 0.45, { BackgroundTransparency = 1 }) end end)
                task.wait(d + 0.15)
            end
        end)
    end

    local scan = create("Frame", {
        Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromScale(0, -0.05),
        BackgroundColor3 = C.purpleLight, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 63,
    }, ov)
    create("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1) }),
    }, scan)
    task.spawn(function()
        while scan.Parent and not self.Destroyed do
            scan.Position = UDim2.fromScale(0, -0.05)
            tween(scan, 2.4, { Position = UDim2.fromScale(0, 1.02) }, Enum.EasingStyle.Linear)
            task.wait(3.4)
        end
    end)

    local sigil = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.325),
        Size = UDim2.fromOffset(150, 150), BackgroundTransparency = 1, ZIndex = 64,
    }, ov)
    local shock = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(90, 90),
        BackgroundTransparency = 1, ZIndex = 64,
    }, sigil)
    corner(shock, 999)
    local shockStroke = stroke(shock, C.purple, 0.4, 1)
    task.spawn(function()
        while shock.Parent and not self.Destroyed do
            shock.Size = UDim2.fromOffset(86, 86)
            shockStroke.Transparency = 0.2
            tween(shock, 1.8, { Size = UDim2.fromOffset(240, 240) }, Enum.EasingStyle.Quad)
            tween(shockStroke, 1.8, { Transparency = 1 })
            task.wait(1.8)
        end
    end)
    local ring = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(126, 126),
        BackgroundTransparency = 1, ZIndex = 65,
    }, sigil)
    corner(ring, 999)
    stroke(ring, C.purple, 0.45, 1)
    local outer = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(78, 78),
        BackgroundColor3 = Color3.fromRGB(18, 11, 27), BackgroundTransparency = 0.15, Rotation = 45, ZIndex = 65,
    }, sigil)
    corner(outer, 12)
    gradient(outer, { Color3.fromRGB(38, 21, 58), Color3.fromRGB(12, 8, 18) }, 135)
    local outerStroke = stroke(outer, C.purple, 0.1, 1.5)
    create("UIGradient", {
        Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C.purpleLight), ColorSequenceKeypoint.new(0.5, C.blood), ColorSequenceKeypoint.new(1, C.purple) }),
    }, outerStroke)
    local inner = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(42, 42),
        BackgroundTransparency = 1, Rotation = 20, ZIndex = 66,
    }, sigil)
    corner(inner, 7)
    stroke(inner, C.blood, 0.5, 1)
    local core = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = C.purpleLight, BorderSizePixel = 0, Rotation = 45, ZIndex = 67,
    }, sigil)
    corner(core, 3)
    gradient(core, { C.purpleLight, C.bloodLight })
    stroke(core, C.bloodLight, 0.2, 3)
    task.spawn(function()
        while sigil.Parent and not self.Destroyed do
            outer.Rotation = 45
            inner.Rotation = 20
            tween(outer, 6.4, { Rotation = 225 }, Enum.EasingStyle.Linear)
            tween(inner, 6.4, { Rotation = -340 }, Enum.EasingStyle.Linear)
            task.wait(6.4)
        end
    end)
    task.spawn(function()
        while core.Parent and not self.Destroyed do
            tween(core, 0.9, { BackgroundColor3 = C.blood, Size = UDim2.fromOffset(9, 9) })
            task.wait(0.9)
            tween(core, 0.9, { BackgroundColor3 = C.purpleLight, Size = UDim2.fromOffset(13, 13) })
            task.wait(0.9)
        end
    end)

    local txt = string.upper(self.Title)
    local widths, total = {}, 0
    for i = 1, #txt do
        local ch = string.sub(txt, i, i)
        local w = ch == " " and 11 or (string.byte(ch) >= 128 and 31 or (ch == "I" and 10 or 22))
        widths[i] = w
        total = total + w
    end
    local holder = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.555),
        Size = UDim2.fromOffset(total, 46), BackgroundTransparency = 1, ZIndex = 65,
    }, ov)
    local cursor = 0
    for i = 1, #txt do
        local ch, w = string.sub(txt, i, i), widths[i]
        local x = cursor
        cursor = cursor + w
        local letter = create("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 14), Size = UDim2.fromOffset(w, 44),
            Text = ch, TextColor3 = C.text, TextSize = 30, Font = FONT_BOLD, TextTransparency = 1,
            BorderSizePixel = 0, ZIndex = 66,
        }, holder)
        gradient(letter, { C.purpleLight, C.bloodLight }, 90)
        task.spawn(function()
            task.wait(0.14 + i * 0.045)
            if letter.Parent then
                tween(letter, 0.4, { TextTransparency = 0, Position = UDim2.fromOffset(x, 0) }, Enum.EasingStyle.Back)
            end
        end)
    end
    local under = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.625), Size = UDim2.fromOffset(0, 1),
        BackgroundColor3 = C.purple, BorderSizePixel = 0, ZIndex = 65,
    }, ov)
    gradient(under, { C.purple, C.bloodLight, C.purple }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
    }))
    task.delay(0.5, function()
        if under.Parent then tween(under, 0.8, { Size = UDim2.fromOffset(250, 1) }, Enum.EasingStyle.Quint) end
    end)
    local sub = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.665), Size = UDim2.fromOffset(420, 16),
        BackgroundTransparency = 1, Text = string.gsub(string.upper(self.Subtitle), ".", "%0 "), TextColor3 = C.muted,
        TextSize = 10, Font = FONT_BOLD, TextTransparency = 1, BorderSizePixel = 0, ZIndex = 65,
    }, ov)
    task.delay(0.7, function() if sub.Parent then tween(sub, 0.7, { TextTransparency = 0.05 }) end end)

    local status = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.73), Size = UDim2.fromOffset(420, 18),
        BackgroundTransparency = 1, Text = "", TextColor3 = C.purpleLight, TextSize = 11, Font = FONT_BOLD,
        TextTransparency = 1, BorderSizePixel = 0, ZIndex = 65,
    }, ov)
    local msgs = { "正在唤醒 · AWAKENING THE SILENCE", "正在绑定 · BINDING THE VEIL", "正在同步 · SUMMONING THE PROTOCOL" }
    task.spawn(function()
        for i, m in ipairs(msgs) do
            if not ov.Parent then break end
            status.Text = m
            tween(status, 0.25, { TextTransparency = 0 })
            task.wait(math.max(self.LoadingDuration / 4 - 0.3, 0.3))
            if i < #msgs then
                tween(status, 0.18, { TextTransparency = 1 })
                task.wait(0.18)
            end
        end
    end)

    local track = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.795), Size = UDim2.fromOffset(300, 4),
        BackgroundColor3 = Color3.fromRGB(24, 17, 34), BorderSizePixel = 0, ZIndex = 65,
    }, ov)
    corner(track, 4)
    stroke(track, C.border, 0.4, 1)
    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.purple, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 66,
    }, track)
    corner(fill, 4)
    gradient(fill, { C.purple, C.purpleLight, C.bloodLight }, 0)
    local shimmer = create("Frame", {
        Position = UDim2.fromScale(-0.5, 0), Size = UDim2.new(0, 60, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 235, 245), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 67,
    }, fill)
    gradient(shimmer, { C.purpleLight, C.bloodLight }, 0, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(1, 1),
    }))
    task.spawn(function()
        while fill.Parent and not self.Destroyed do
            shimmer.Position = UDim2.fromScale(-0.5, 0)
            tween(shimmer, 1.1, { Position = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Linear)
            task.wait(1.4)
        end
    end)
    local pct = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.845), Size = UDim2.fromOffset(120, 14),
        BackgroundTransparency = 1, Text = "00%", TextColor3 = C.bloodLight, TextSize = 9, Font = FONT_BOLD,
        BorderSizePixel = 0, ZIndex = 65,
    }, ov)
    gradient(pct, { C.purpleLight, C.bloodLight }, 0)

    local dur = self.LoadingDuration * 0.9
    tween(fill, dur, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad)
    task.spawn(function()
        local e = 0
        while e < dur and ov.Parent do
            e = e + task.wait()
            pct.Text = string.format("%02d%%", math.clamp(math.floor(e / dur * 100), 0, 100))
        end
        if ov.Parent then pct.Text = "100%" end
    end)

    task.spawn(function()
        task.wait(self.LoadingDuration)
        if not ov.Parent or self.Destroyed then return end
        status.Text = "协议已上线 · PROTOCOL ONLINE"
        status.TextColor3 = C.bloodLight
        status.TextTransparency = 0
        pct.Text = "100%"
        local veil = create("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.void, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 100,
        }, ov)
        tween(veil, 0.22, { BackgroundTransparency = 0 })
        task.wait(0.24)
        if ov.Parent then ov:Destroy() end
        local flash = create("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(206, 172, 255),
            BackgroundTransparency = 0.98, BorderSizePixel = 0, ZIndex = 100,
        }, self.Gui)
        tween(flash, 0.1, { BackgroundTransparency = 0.55 })
        task.wait(0.12)
        local base = self.CurrentScale
        self.Root.Rotation = -0.6
        self.UIScale.Scale = base * 0.92
        tween(self.UIScale, 0.62, { Scale = base }, Enum.EasingStyle.Back)
        tween(self.Root, 0.62, { Rotation = 0 }, Enum.EasingStyle.Back)
        tween(flash, 0.7, { BackgroundTransparency = 1 })
        task.wait(0.72)
        if flash.Parent then flash:Destroy() end
    end)
end

-- Tab 与组件
local GLYPHS = { "◈", "✦", "➜", "⚙", "☾", "✧" }

function RequiemUI:CreateWindow()
    return self
end

function RequiemUI:CreateTab(name)
    local tab = { UI = self, Name = name or "Tab", IsSelected = false }
    local idx = #self.Tabs + 1
    local btn = create("TextButton", {
        AutoButtonColor = false, Text = "", BackgroundColor3 = Color3.fromRGB(23, 17, 32),
        Size = UDim2.new(1, 0, 0, 42), BorderSizePixel = 0,
    }, self.Sidebar)
    corner(btn, 9)
    local bs = stroke(btn, C.border, 0.62, 1)
    local glow = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.purple, BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 1,
    }, btn)
    corner(glow, 9)
    gradient(glow, { Color3.fromRGB(70, 38, 104), Color3.fromRGB(30, 14, 30) }, 20, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.65),
    }))
    local ind = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 3, 0, 16), BackgroundColor3 = C.blood, BorderSizePixel = 0, ZIndex = 3,
    }, btn)
    corner(ind, 2)
    gradient(ind, { C.purpleLight, C.blood }, 90)
    ind.BackgroundTransparency = 1
    local icon = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(11, 0), Size = UDim2.fromOffset(18, 42),
        Text = GLYPHS[idx] or "◇", TextColor3 = C.dim, TextSize = 13, Font = FONT_BOLD, BorderSizePixel = 0, ZIndex = 2,
    }, btn)
    local tl = create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(33, 0), Size = UDim2.new(1, -42, 1, 0),
        Text = tab.Name, TextColor3 = C.muted, TextSize = 14, Font = FONT_BOLD,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, ZIndex = 2,
    }, btn)
    local page = create("ScrollingFrame", {
        Name = tab.Name .. "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.purple, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 2,
    }, self.Content)
    padding(page, 18, 18, 14, 20)
    list(page, 9)
    tab.Page, tab.Button = page, btn

    local function paint(sel, hov)
        tab.IsSelected = sel
        if sel then
            btn.BackgroundColor3 = C.active
            bs.Transparency = 0.35
            tl.TextColor3 = C.purpleLight
            icon.TextColor3 = C.bloodLight
            ind.Size = UDim2.new(0, 3, 0, 20)
        elseif hov then
            btn.BackgroundColor3 = C.hover
            bs.Transparency = 0.55
            tl.TextColor3 = C.text
            icon.TextColor3 = C.purpleLight
            ind.Size = UDim2.new(0, 3, 0, 8)
        else
            btn.BackgroundColor3 = Color3.fromRGB(23, 17, 32)
            bs.Transparency = 0.62
            tl.TextColor3 = C.muted
            icon.TextColor3 = C.dim
            ind.Size = UDim2.new(0, 3, 0, 8)
        end
        tween(glow, 0.2, { BackgroundTransparency = sel and 0.78 or 1 })
        tween(ind, 0.2, { BackgroundTransparency = sel and 0 or 1 })
    end
    tab._paint = paint
    btn.MouseEnter:Connect(function() if not tab.IsSelected then paint(false, true) end end)
    btn.MouseLeave:Connect(function() if not tab.IsSelected then paint(false, false) end end)

    local function select()
        for _, item in ipairs(self.Tabs) do
            if item ~= tab then
                item.Page.Visible = false
                if item._paint then item._paint(false, false) end
            end
        end
        page.Visible = true
        page.Position = UDim2.fromOffset(0, 8)
        tween(page, 0.22, { Position = UDim2.fromOffset(0, 0) })
        paint(true)
    end
    btn.MouseButton1Click:Connect(select)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then select() end

    function tab:CreateSection(text)
        local s = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26) }, self.Page)
        local d = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(5, 5),
            BackgroundColor3 = C.blood, BorderSizePixel = 0, Rotation = 45,
        }, s)
        corner(d, 1)
        stroke(d, C.bloodLight, 0.45, 1)
        local t = label(s, string.upper(text or "SECTION"), 11, C.purpleLight, true)
        t.Position = UDim2.fromOffset(14, 0)
        t.Size = UDim2.new(1, -80, 1, 0)
        local line = create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0.4, -10, 0, 1), BackgroundColor3 = C.purple,
            BackgroundTransparency = 0.75, BorderSizePixel = 0,
        }, s)
        gradient(line, { C.purple, C.blood }, 0, NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }))
        return s
    end

    function tab:CreateParagraph(o)
        o = o or {}
        local r = row(self.Page, o.Height or 74)
        padding(r, 14, 14, 9, 9)
        local t = label(r, o.Title or "Information", 14, C.purpleLight, true)
        t.Size = UDim2.new(1, 0, 0, 20)
        local b = create("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 1, -24),
            Text = o.Content or "", TextColor3 = C.muted, TextSize = 12, Font = FONT, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BorderSizePixel = 0,
        }, r)
        return { SetContent = function(_, v) b.Text = tostring(v) end }
    end

    function tab:CreateButton(o)
        o = o or {}
        local b = button(self.Page, o.Name or "Button", UDim2.new(1, 0, 0, 42), true)
        b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
        return b
    end

    function tab:CreateToggle(o)
        o = o or {}
        local state = o.Default == true
        local r = row(self.Page, 46)
        padding(r, 14, 12, 4, 4)
        local n = label(r, o.Name or "Toggle", 14, C.text, true)
        n.Size = UDim2.new(1, -72, 1, 0)
        local track = create("TextButton", {
            AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(46, 24), BackgroundColor3 = C.surface2, BorderSizePixel = 0,
        }, r)
        corner(track, 24)
        stroke(track, C.border, 0.35, 1)
        local fill = create("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.purple, BackgroundTransparency = state and 0 or 1,
            BorderSizePixel = 0, ZIndex = 2,
        }, track)
        corner(fill, 24)
        gradient(fill, { C.purple, C.blood }, 0)
        local knob = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.fromOffset(18, 18), BackgroundColor3 = state and Color3.fromRGB(255, 245, 255) or C.muted,
            BorderSizePixel = 0, ZIndex = 3,
        }, track)
        corner(knob, 18)
        local ks = stroke(knob, C.bloodLight, state and 0.2 or 0.8, 1.5)
        local function set(v, silent)
            state = v == true
            tween(fill, 0.2, { BackgroundTransparency = state and 0 or 1 })
            tween(knob, 0.22, {
                Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                BackgroundColor3 = state and Color3.fromRGB(255, 245, 255) or C.muted,
            }, Enum.EasingStyle.Back)
            tween(ks, 0.2, { Transparency = state and 0.15 or 0.8 })
            if not silent and o.Callback then task.spawn(o.Callback, state) end
        end
        track.MouseButton1Click:Connect(function() set(not state) end)
        return { Set = function(_, v) set(v, true) end, Get = function() return state end }
    end

    function tab:CreateSlider(o)
        o = o or {}
        local min, max = o.Min or 0, o.Max or 100
        local val = math.clamp(o.Default or min, min, max)
        local r = row(self.Page, 66)
        padding(r, 14, 14, 8, 8)
        local n = label(r, o.Name or "Slider", 14, C.text, true)
        n.Size = UDim2.new(1, -64, 0, 22)
        local vt = create("TextLabel", {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.fromOffset(60, 22), Text = tostring(val), TextColor3 = C.bloodLight,
            TextSize = 13, Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Right, BorderSizePixel = 0,
        }, r)
        gradient(vt, { C.purpleLight, C.bloodLight }, 0)
        local bar = create("TextButton", {
            AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 6),
            BackgroundColor3 = Color3.fromRGB(34, 24, 46), BorderSizePixel = 0,
        }, r)
        corner(bar, 6)
        local f = create("Frame", {
            Size = UDim2.new((val - min) / math.max(max - min, 1), 0, 1, 0), BackgroundColor3 = C.purple, BorderSizePixel = 0,
        }, bar)
        corner(f, 6)
        gradient(f, { C.purple, C.purpleLight, C.bloodLight }, 0)
        local knob = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((val - min) / math.max(max - min, 1), 0.5),
            Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 3,
        }, bar)
        corner(knob, 14)
        stroke(knob, C.bloodLight, 0.15, 2)
        local function set(v, silent)
            val = math.clamp(v, min, max)
            local a = (val - min) / math.max(max - min, 1)
            tween(f, 0.08, { Size = UDim2.new(a, 0, 1, 0) })
            tween(knob, 0.08, { Position = UDim2.fromScale(a, 0.5) })
            vt.Text = tostring(val)
            if not silent and o.Callback then task.spawn(o.Callback, val) end
        end
        local dragging = false
        local function upd(input)
            local a = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            set(math.floor(min + (max - min) * a + 0.5))
        end
        bar.MouseButton1Down:Connect(function(x, y)
            dragging = true
            upd({ Position = Vector3.new(x, y, 0) })
        end)
        local ic = InputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                upd(input)
            end
        end)
        local ie = InputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        return {
            Set = function(_, v) set(v, true) end, Get = function() return val end,
            Destroy = function() ic:Disconnect(); ie:Disconnect() end,
        }
    end

    function tab:CreateDropdown(o)
        o = o or {}
        local sel = o.Default
        local expanded, listFrame = false, nil
        local r = row(self.Page, 40)
        r.ClipsDescendants = false
        local main = button(r, "", UDim2.new(1, 0, 0, 40), false)
        main.TextSize = 13
        main.TextXAlignment = Enum.TextXAlignment.Left
        main.Text = (o.Name or "Dropdown") .. "   ·   " .. tostring(sel or "Select")
        padding(main, 14, 14, 0, 0)
        local chev = label(main, "▾", 12, C.purpleLight, true)
        chev.AnchorPoint = Vector2.new(1, 0.5)
        chev.Position = UDim2.new(1, 0, 0.5, 0)
        chev.Size = UDim2.fromOffset(18, 20)
        chev.TextXAlignment = Enum.TextXAlignment.Right
        chev.ZIndex = 6
        local function collapse()
            if listFrame then listFrame:Destroy(); listFrame = nil end
            r.Size = UDim2.new(1, 0, 0, 40)
            tween(chev, 0.15, { Rotation = 0 })
        end
        main.MouseButton1Click:Connect(function()
            expanded = not expanded
            if expanded then
                local count = math.min(#(o.Options or {}), 6)
                r.Size = UDim2.new(1, 0, 0, 46 + count * 31)
                tween(chev, 0.2, { Rotation = 180 })
                listFrame = create("Frame", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -50), ZIndex = 8,
                }, r)
                list(listFrame, 4)
                for _, opt in ipairs(o.Options or {}) do
                    local ch = button(listFrame, tostring(opt), UDim2.new(1, 0, 0, 27), false)
                    ch.TextSize = 12
                    ch.ZIndex = 9
                    ch.MouseButton1Click:Connect(function()
                        sel = opt
                        main.Text = (o.Name or "Dropdown") .. "   ·   " .. tostring(opt)
                        collapse()
                        if o.Callback then task.spawn(o.Callback, opt) end
                    end)
                end
            else
                collapse()
            end
        end)
        return { Get = function() return sel end, Set = function(_, v) sel = v; main.Text = (o.Name or "Dropdown") .. "   ·   " .. tostring(v) end }
    end

    function tab:CreateInput(o)
        o = o or {}
        local r = row(self.Page, 44)
        padding(r, 12, 12, 5, 5)
        local input = create("TextBox", {
            BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = tostring(o.Default or ""),
            PlaceholderText = o.Placeholder or o.Name or "Enter text...", PlaceholderColor3 = C.dim,
            TextColor3 = C.text, TextSize = 13, Font = FONT, ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        }, r)
        input.FocusLost:Connect(function(enter)
            if o.Callback then task.spawn(o.Callback, input.Text, enter) end
        end)
        return { Set = function(_, v) input.Text = tostring(v) end, Get = function() return input.Text end }
    end

    function tab:CreateKeybind(o)
        o = o or {}
        local key = o.Default or Enum.KeyCode.Unknown
        local waiting = false
        local r = row(self.Page, 46)
        padding(r, 14, 10, 4, 4)
        local n = label(r, o.Name or "Keybind", 14, C.text, true)
        n.Size = UDim2.new(1, -110, 1, 0)
        local bind = button(r, key.Name, UDim2.fromOffset(96, 30), false)
        bind.AnchorPoint = Vector2.new(1, 0.5)
        bind.Position = UDim2.new(1, 0, 0.5, 0)
        bind.TextSize = 12
        bind.MouseButton1Click:Connect(function()
            waiting = true
            bind.Text = "按下按键..."
            tween(bind, 0.15, { TextColor3 = C.bloodLight })
        end)
        local conn = InputService.InputBegan:Connect(function(input, processed)
            if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
                key = input.KeyCode
                bind.Text = key.Name
                waiting = false
                bind.TextColor3 = C.text
                if o.Changed then task.spawn(o.Changed, key) elseif o.Callback then task.spawn(o.Callback, key) end
            elseif not waiting and not processed and input.KeyCode == key and o.Callback then
                task.spawn(o.Callback)
            end
        end)
        return {
            Get = function() return key end,
            Set = function(_, v) key = v; bind.Text = v.Name end,
            Disconnect = function() conn:Disconnect() end,
        }
    end

    local colors = { C.purple, C.blood, C.purpleLight, C.bloodLight }
    function tab:CreateColorpicker(o)
        o = o or {}
        local col, ci = o.Default or C.purple, 1
        local r = row(self.Page, 46)
        padding(r, 14, 12, 4, 4)
        local n = label(r, o.Name or "Color", 14, C.text, true)
        n.Size = UDim2.new(1, -110, 1, 0)
        local sw = create("TextButton", {
            AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(88, 28), BackgroundColor3 = col, BorderSizePixel = 0,
        }, r)
        corner(sw, 8)
        stroke(sw, Color3.new(1, 1, 1), 0.6, 1)
        sw.MouseButton1Click:Connect(function()
            ci = ci % #colors + 1
            col = colors[ci]
            tween(sw, 0.2, { BackgroundColor3 = col })
            if o.Callback then task.spawn(o.Callback, col) end
        end)
        return { Get = function() return col end, Set = function(_, v) col = v; sw.BackgroundColor3 = v end }
    end
    return tab
end

function RequiemUI:Notify(o)
    o = o or {}
    if self.Destroyed then return end
    self.NotifyOrder = (self.NotifyOrder or 0) + 1
    local toast = create("CanvasGroup", {
        Size = UDim2.new(1, 0, 0, 78), BackgroundTransparency = 1, BorderSizePixel = 0,
        ClipsDescendants = true, GroupTransparency = 1, LayoutOrder = self.NotifyOrder, ZIndex = 81,
    }, self.NotifyRoot)
    corner(toast, 12)
    local bg = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.surface, BorderSizePixel = 0, ZIndex = 0,
    }, toast)
    corner(bg, 12)
    gradient(bg, { Color3.fromRGB(28, 20, 40), Color3.fromRGB(13, 9, 19), Color3.fromRGB(28, 12, 22) }, 25)
    stroke(bg, C.blood, 0.55, 1)
    local accent = create("Frame", {
        Position = UDim2.fromOffset(0, 12), Size = UDim2.new(0, 3, 1, -24),
        BackgroundColor3 = C.blood, BorderSizePixel = 0, ZIndex = 82,
    }, toast)
    corner(accent, 2)
    gradient(accent, { C.purpleLight, C.blood }, 90)
    local icon = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(26, 34), Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = C.purple, BorderSizePixel = 0, Rotation = 45, ZIndex = 82,
    }, toast)
    corner(icon, 6)
    gradient(icon, { Color3.fromRGB(72, 38, 106), Color3.fromRGB(32, 13, 34) }, 135)
    local ic = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = C.bloodLight, BorderSizePixel = 0, ZIndex = 83,
    }, icon)
    corner(ic, 2)
    local t = label(toast, o.Title or self.Title, 13, C.text, true)
    t.Position = UDim2.fromOffset(46, 10)
    t.Size = UDim2.new(1, -66, 0, 20)
    t.ZIndex = 82
    gradient(t, { C.purpleLight, C.bloodLight }, 0)
    local b = label(toast, o.Content or "", 11, C.muted, false)
    b.Position = UDim2.fromOffset(46, 30)
    b.Size = UDim2.new(1, -66, 0, 40)
    b.TextWrapped = true
    b.ZIndex = 82
    tween(toast, 0.32, { GroupTransparency = 0 })
    task.delay(o.Duration or 3.6, function()
        if toast.Parent then
            tween(toast, 0.25, { GroupTransparency = 1 })
            task.delay(0.28, function() if toast.Parent then toast:Destroy() end end)
        end
    end)
    return toast
end

function RequiemUI:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.ViewportConnection then self.ViewportConnection:Disconnect() end
    if self.InputConnection then self.InputConnection:Disconnect() end
    if self.Gui then self.Gui:Destroy(); self.Gui = nil end
end

return RequiemUI
