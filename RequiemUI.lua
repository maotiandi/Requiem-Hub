--[[
    REQUIEM UI
    Standalone Roblox Luau UI library
    Place this ModuleScript in ReplicatedStorage as "RequiemUI".
    Use from a LocalScript. No external UI libraries or executor APIs required.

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

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Theme = {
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

local function tween(object, duration, properties, style)
    local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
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

function RequiemUI.new(config)
    config = config or {}
    local self = setmetatable({}, RequiemUI)
    self.Title = config.Title or "Requiem Hub"
    self.Subtitle = config.Subtitle or "IN THE SILENCE, WE REMAIN."
    self.Loading = config.Loading ~= false
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    self.Destroyed = false
    self.Tabs = {}

    local gui = create("ScreenGui", {
        Name = "RequiemUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)
    self.Gui = gui

    local root = create("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(650, 430),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, 12)
    stroke(root, Theme.Purple, 0.25, 1.3)
    self.Root = root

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

    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(20, 8),
        Size = UDim2.new(1, -100, 0, 28),
        Text = self.Title,
        TextColor3 = Theme.Text,
        TextSize = 21,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.PurpleLight),
            ColorSequenceKeypoint.new(0.55, Theme.GoldLight),
            ColorSequenceKeypoint.new(1, Theme.PurpleLight),
        }),
    }, title)
    self.TitleLabel = title

    local subtitle = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(21, 36),
        Size = UDim2.new(1, -110, 0, 16),
        Text = self.Subtitle,
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    local close = button(top, "×", UDim2.fromOffset(34, 30))
    close.Position = UDim2.new(1, -46, 0, 18)
    close.TextSize = 20
    close.TextColor3 = Theme.Gold
    close.MouseButton1Click:Connect(function()
        self:Destroy()
    end)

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

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(158, 66),
        Size = UDim2.new(1, -158, 1, -66),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
    }, root)
    self.Content = content

    local dragActive, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragActive = true
            dragStart = input.Position
            startPos = root.Position
        end
    end)
    top.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragActive = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragActive and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == self.ToggleKey and not self.Destroyed then
            root.Visible = not root.Visible
        end
    end)

    if self.Loading then
        self:_showLoading()
    end
    return self
end

function RequiemUI:_showLoading()
    local overlay = create("Frame", {
        Name = "LoadingOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Background,
        ZIndex = 20,
    }, self.Root)
    corner(overlay, 12)
    local heading = create("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.42),
        Size = UDim2.new(1, -40, 0, 38),
        Text = self.Title,
        TextColor3 = Theme.PurpleLight,
        TextSize = 27,
        Font = Enum.Font.GothamBold,
        ZIndex = 21,
    }, overlay)
    create("UIGradient", {
        Color = ColorSequence.new(Theme.PurpleLight, Theme.Gold),
    }, heading)
    local sub = create("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.51),
        Size = UDim2.new(1, -40, 0, 20),
        Text = "AWAKENING THE SILENCE",
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = FONT,
        ZIndex = 21,
    }, overlay)
    local track = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.62),
        Size = UDim2.fromOffset(230, 3),
        BackgroundColor3 = Theme.Surface2,
        BorderSizePixel = 0,
        ZIndex = 21,
    }, overlay)
    corner(track, 4)
    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Theme.Gold,
        BorderSizePixel = 0,
        ZIndex = 22,
    }, track)
    corner(fill, 4)
    tween(fill, 1.25, { Size = UDim2.fromScale(1, 1) })
    task.wait(1.35)
    tween(overlay, 0.45, { BackgroundTransparency = 1 })
    tween(heading, 0.3, { TextTransparency = 1 })
    tween(sub, 0.3, { TextTransparency = 1 })
    tween(track, 0.3, { BackgroundTransparency = 1 })
    tween(fill, 0.3, { BackgroundTransparency = 1 })
    task.wait(0.5)
    overlay:Destroy()
end

function RequiemUI:CreateWindow()
    return self
end

function RequiemUI:CreateTab(name)
    local tab = { UI = self, Name = name or "Tab" }
    local tabButton = button(self.Sidebar, tab.Name, UDim2.new(1, 0, 0, 36))
    tabButton.TextXAlignment = Enum.TextXAlignment.Left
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

    local function select()
        for _, item in ipairs(self.Tabs) do
            item.Page.Visible = false
            tween(item.Button, 0.15, { BackgroundColor3 = Theme.Surface2 })
        end
        page.Visible = true
        tween(tabButton, 0.15, { BackgroundColor3 = Color3.fromRGB(55, 38, 66) })
    end
    tabButton.MouseButton1Click:Connect(select)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then select() end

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
            if options.Callback then task.spawn(options.Callback) end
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
            tween(knob, 0.18, { Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3), BackgroundColor3 = state and Theme.GoldLight or Theme.Muted })
            if options.Callback then task.spawn(options.Callback, state) end
        end
        track.MouseButton1Click:Connect(function() set(not state) end)
        return { Set = set, Get = function() return state end }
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
            if options.Callback then task.spawn(options.Callback, value) end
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
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
        return { Set = set, Get = function() return value end }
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
            row.Size = expanded and UDim2.new(1, 0, 0, 40 + math.min(#(options.Options or {}) * 30, 150)) or UDim2.new(1, 0, 0, 40)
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
                        if options.Callback then task.spawn(options.Callback, option) end
                    end)
                end
            else
                local list = row:FindFirstChildOfClass("Frame")
                if list then list:Destroy() end
            end
        end)
        return { Get = function() return selected end, Set = function(_, value) selected = value; main.Text = (options.Name or "Dropdown") .. "  ·  " .. tostring(value) end }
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
            if options.Callback then task.spawn(options.Callback, input.Text, enterPressed) end
        end)
        return { Set = function(_, value) input.Text = tostring(value) end, Get = function() return input.Text end }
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
                if options.Changed then task.spawn(options.Changed, key) end
            elseif not waiting and not processed and input.KeyCode == key and options.Callback then
                task.spawn(options.Callback)
            end
        end)
        return { Get = function() return key end, Set = function(_, value) key = value; bind.Text = value.Name end, Disconnect = function() connection:Disconnect() end }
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
            if options.Callback then task.spawn(options.Callback, color) end
        end)
        return { Get = function() return color end, Set = function(_, value) color = value; swatch.BackgroundColor3 = value end }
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
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Gui then self.Gui:Destroy() end
end

return RequiemUI
