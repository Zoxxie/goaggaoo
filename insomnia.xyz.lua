-- insomnia.xyz - Premium Private UI Framework
-- Elite Hacker-Style Dark Theme UI System
-- Fully Compatible with Potassium Executor

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local mouse = Players.LocalPlayer:GetMouse()
local inset = GuiService:GetGuiInset()

-- insomnia.xyz Core Framework
local insomnia = {}

-- Premium Dark Theme Configuration
local theme = {
    -- Core Colors
    Background = Color3.fromRGB(15, 15, 20),
    BackgroundSecondary = Color3.fromRGB(20, 20, 28),
    BackgroundTertiary = Color3.fromRGB(25, 25, 35),
    
    -- Accent Colors (Neon Purple/Cyan)
    Primary = Color3.fromRGB(138, 43, 226),
    Secondary = Color3.fromRGB(0, 255, 255),
    Accent = Color3.fromRGB(147, 51, 234),
    AccentBright = Color3.fromRGB(167, 71, 254),
    
    -- UI Elements
    Surface = Color3.fromRGB(30, 30, 40),
    SurfaceHover = Color3.fromRGB(40, 40, 55),
    Border = Color3.fromRGB(60, 60, 80),
    BorderActive = Color3.fromRGB(138, 43, 226),
    
    -- Text Colors
    TextPrimary = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(180, 180, 200),
    TextMuted = Color3.fromRGB(120, 120, 140),
    TextAccent = Color3.fromRGB(0, 255, 255),
    
    -- Status Colors
    Success = Color3.fromRGB(34, 197, 94),
    Warning = Color3.fromRGB(251, 191, 36),
    Error = Color3.fromRGB(239, 68, 68),
    Info = Color3.fromRGB(59, 130, 246),
    
    -- Glass Effect
    GlassBackground = Color3.fromRGB(255, 255, 255),
    GlassOpacity = 0.05,
    GlassBorder = Color3.fromRGB(255, 255, 255),
    GlassBorderOpacity = 0.1
}

-- Utility Functions
local util = {}

function util.createInstance(classType, properties, children)
    local instance = Instance.new(classType)
    
    -- Default properties for GUI objects
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
    end
    
    if instance:IsA("TextLabel") then
        instance.TextXAlignment = Enum.TextXAlignment.Left
        instance.TextYAlignment = Enum.TextYAlignment.Top
        instance.Font = Enum.Font.Gotham
    end
    
    if instance:IsA("TextButton") or instance:IsA("ImageButton") then
        instance.AutoButtonColor = false
        if instance:IsA("TextButton") then
            instance.Text = ""
            instance.Font = Enum.Font.Gotham
        end
    end
    
    if instance:IsA("TextBox") then
        instance.Font = Enum.Font.Gotham
    end
    
    -- Apply custom properties
    for prop, value in pairs(properties or {}) do
        instance[prop] = value
    end
    
    -- Add children
    if children then
        for _, child in pairs(children) do
            child.Parent = instance
        end
    end
    
    return instance
end

function util.tween(instance, properties, duration, easingStyle, easingDirection)
    local tweenInfo = TweenInfo.new(
        duration or 0.3,
        easingStyle or Enum.EasingStyle.Quad,
        easingDirection or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

function util.createRippleEffect(parent, position)
    local ripple = util.createInstance("Frame", {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0, position.X - parent.AbsolutePosition.X, 0, position.Y - parent.AbsolutePosition.Y),
        BackgroundColor3 = theme.AccentBright,
        BackgroundTransparency = 0.7,
        AnchorPoint = Vector2.new(0.5, 0.5),
        ZIndex = parent.ZIndex + 10
    })
    
    local corner = util.createInstance("UICorner", {
        CornerRadius = UDim.new(1, 0)
    })
    corner.Parent = ripple
    
    ripple.Parent = parent
    
    util.tween(ripple, {
        Size = UDim2.new(0, math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2, 0, math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2),
        BackgroundTransparency = 1
    }, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    game:GetService("Debris"):AddItem(ripple, 0.6)
end

function util.createGlowEffect(instance, color, intensity)
    local glow = util.createInstance("Frame", {
        Size = UDim2.new(1, 10, 1, 10),
        Position = UDim2.new(0, -5, 0, -5),
        BackgroundColor3 = color,
        BackgroundTransparency = 1 - (intensity or 0.3),
        ZIndex = instance.ZIndex - 1,
        Parent = instance.Parent
    })
    
    local corner = util.createInstance("UICorner", {
        CornerRadius = UDim.new(0, 12)
    })
    corner.Parent = glow
    
    local gradient = util.createInstance("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.8),
            NumberSequenceKeypoint.new(0.5, 0.3),
            NumberSequenceKeypoint.new(1, 0.8)
        }),
        Rotation = 45
    })
    gradient.Parent = glow
    
    return glow
end

-- Animation System
local animation = {}

function animation.hoverIn(element)
    util.tween(element, {
        BackgroundColor3 = theme.SurfaceHover
    }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

function animation.hoverOut(element)
    util.tween(element, {
        BackgroundColor3 = theme.Surface
    }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

function animation.pulse(element)
    util.tween(element, {
        BackgroundTransparency = 0.3
    }, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut):Play()
    
    task.wait(0.8)
    
    util.tween(element, {
        BackgroundTransparency = 0
    }, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut):Play()
end

function animation.slideIn(element, direction)
    local startPos
    local endPos = element.Position
    
    if direction == "left" then
        startPos = UDim2.new(-1, endPos.X.Offset, 0, endPos.Y.Offset)
    elseif direction == "right" then
        startPos = UDim2.new(1, endPos.X.Offset, 0, endPos.Y.Offset)
    elseif direction == "top" then
        startPos = UDim2.new(0, endPos.X.Offset, -1, endPos.Y.Offset)
    else -- bottom
        startPos = UDim2.new(0, endPos.X.Offset, 1, endPos.Y.Offset)
    end
    
    element.Position = startPos
    util.tween(element, {
        Position = endPos
    }, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

function animation.fadeIn(element)
    element.BackgroundTransparency = 1
    if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox") then
        element.TextTransparency = 1
    end
    
    util.tween(element, {
        BackgroundTransparency = 0
    }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox") then
        util.tween(element, {
            TextTransparency = 0
        }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    end
end

-- Notification System
local notification = {}

local notificationQueue = {}
local notificationContainer = nil

function notification.init()
    notificationContainer = util.createInstance("ScreenGui", {
        Name = "insomnia_notifications",
        Parent = CoreGui,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    local listLayout = util.createInstance("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Parent = notificationContainer
    })
    
    local padding = util.createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 20),
        PaddingRight = UDim.new(0, 20),
        Parent = notificationContainer
    })
end

function notification.create(title, message, type, duration)
    if not notificationContainer then
        notification.init()
    end
    
    local type = type or "info"
    local duration = duration or 5
    
    local colors = {
        info = theme.Info,
        success = theme.Success,
        warning = theme.Warning,
        error = theme.Error
    }
    
    local notificationId = #notificationQueue + 1
    local notificationFrame = util.createInstance("Frame", {
        Name = "Notification_" .. notificationId,
        Size = UDim2.new(0, 300, 0, 80),
        BackgroundColor3 = theme.BackgroundSecondary,
        BackgroundTransparency = 0.2,
        LayoutOrder = notificationId,
        Parent = notificationContainer
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }),
        util.createInstance("UIStroke", {
            Color = colors[type] or theme.Info,
            Thickness = 1,
            Transparency = 0.5
        }),
        util.createInstance("Frame", {
            Size = UDim2.new(0, 4, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = colors[type] or theme.Info,
            BorderSizePixel = 0
        }),
        util.createInstance("TextLabel", {
            Name = "Title",
            Size = UDim2.new(1, -20, 0, 25),
            Position = UDim2.new(0, 15, 0, 8),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = theme.TextPrimary,
            TextSize = 14,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left
        }),
        util.createInstance("TextLabel", {
            Name = "Message",
            Size = UDim2.new(1, -20, 0, 40),
            Position = UDim2.new(0, 15, 0, 30),
            BackgroundTransparency = 1,
            Text = message,
            TextColor3 = theme.TextSecondary,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true
        })
    })
    
    -- Add glow effect
    local glow = util.createGlowEffect(notificationFrame, colors[type] or theme.Info, 0.2)
    
    -- Animate in
    animation.slideIn(notificationFrame, "right")
    animation.fadeIn(notificationFrame)
    
    -- Auto remove after duration
    task.spawn(function()
        task.wait(duration)
        
        -- Animate out
        util.tween(notificationFrame, {
            Position = UDim2.new(1, notificationFrame.Position.X.Offset, 0, notificationFrame.Position.Y.Offset),
            BackgroundTransparency = 1
        }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        
        if glow then
            glow:Destroy()
        end
        
        task.wait(0.3)
        notificationFrame:Destroy()
    end)
    
    table.insert(notificationQueue, {
        id = notificationId,
        frame = notificationFrame,
        glow = glow
    })
    
    return notificationId
end

-- Window Manager System
local windowManager = {}

windowManager.windows = {}
windowManager.activeWindow = nil
windowManager.zIndexCounter = 100

function windowManager.createWindow(options)
    local windowId = #windowManager.windows + 1
    local options = options or {}
    
    local window = {
        id = windowId,
        title = options.title or "Window",
        size = options.size or UDim2.new(0, 600, 0, 400),
        position = options.position or UDim2.new(0.3, 0, 0.2, 0),
        minSize = options.minSize or UDim2.new(0, 300, 0, 200),
        resizable = options.resizable ~= false,
        draggable = options.draggable ~= false,
        closable = options.closable ~= false,
        minimizable = options.minimizable ~= false,
        content = options.content or nil,
        zIndex = windowManager.zIndexCounter
    }
    
    -- Create window container
    window.container = util.createInstance("ScreenGui", {
        Name = "insomnia_window_" .. windowId,
        Parent = CoreGui,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    -- Main frame
    window.frame = util.createInstance("Frame", {
        Name = "MainFrame",
        Size = window.size,
        Position = window.position,
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Parent = window.container
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 12)
        }),
        util.createInstance("UIStroke", {
            Color = theme.BorderActive,
            Thickness = 1,
            Transparency = 0.3
        })
    })
    
    -- Title bar
    window.titleBar = util.createInstance("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = theme.BackgroundSecondary,
        BorderSizePixel = 0,
        Parent = window.frame
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 12)
        }),
        util.createInstance("TextLabel", {
            Name = "Title",
            Size = UDim2.new(1, -120, 1, 0),
            Position = UDim2.new(0, 15, 0, 0),
            BackgroundTransparency = 1,
            Text = window.title,
            TextColor3 = theme.TextPrimary,
            TextSize = 16,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left
        })
    })
    
    -- Window controls
    if window.closable or window.minimizable then
        local controlsFrame = util.createInstance("Frame", {
            Name = "Controls",
            Size = UDim2.new(0, 100, 1, 0),
            Position = UDim2.new(1, -100, 0, 0),
            BackgroundTransparency = 1,
            Parent = window.titleBar
        })
        
        if window.minimizable then
            window.minimizeButton = util.createInstance("TextButton", {
                Name = "Minimize",
                Size = UDim2.new(0, 30, 0, 30),
                Position = UDim2.new(0, 0, 0, 5),
                BackgroundColor3 = theme.Warning,
                BackgroundTransparency = 0.8,
                Text = "─",
                TextColor3 = theme.TextPrimary,
                TextSize = 16,
                Font = Enum.Font.GothamBold,
                Parent = controlsFrame
            }, {
                util.createInstance("UICorner", {
                    CornerRadius = UDim.new(0, 6)
                })
            })
        end
        
        if window.closable then
            window.closeButton = util.createInstance("TextButton", {
                Name = "Close",
                Size = UDim2.new(0, 30, 0, 30),
                Position = UDim2.new(1, -30, 0, 5),
                BackgroundColor3 = theme.Error,
                BackgroundTransparency = 0.8,
                Text = "×",
                TextColor3 = theme.TextPrimary,
                TextSize = 18,
                Font = Enum.Font.GothamBold,
                Parent = controlsFrame
            }, {
                util.createInstance("UICorner", {
                    CornerRadius = UDim.new(0, 6)
                })
            })
        end
    end
    
    -- Content area
    window.content = util.createInstance("Frame", {
        Name = "Content",
        Size = UDim2.new(1, 0, 1, -40),
        Position = UDim2.new(0, 0, 0, 40),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Parent = window.frame
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 0, 0, 12)
        })
    })
    
    -- Add window glow
    window.glow = util.createGlowEffect(window.frame, theme.Accent, 0.15)
    
    -- Setup dragging
    if window.draggable then
        windowManager.setupDragging(window)
    end
    
    -- Setup controls
    if window.closable then
        windowManager.setupCloseButton(window)
    end
    
    if window.minimizable then
        windowManager.setupMinimizeButton(window)
    end
    
    -- Add to windows list
    windowManager.windows[windowId] = window
    windowManager.zIndexCounter = windowManager.zIndexCounter + 1
    
    -- Animate window appearance
    window.frame.Size = UDim2.new(0, 0, 0, 0)
    util.tween(window.frame, {
        Size = window.size
    }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    
    return window
end

function windowManager.setupDragging(window)
    local isDragging = false
    local dragStart = nil
    local startPos = nil
    
    window.titleBar.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
            isDragging = true
            dragStart = input.Position
            startPos = window.frame.Position
            windowManager.bringToFront(window)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            window.frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)
end

function windowManager.setupCloseButton(window)
    window.closeButton.MouseButton1Click:Connect(function()
        windowManager.closeWindow(window.id)
    end)
    
    window.closeButton.MouseEnter:Connect(function()
        util.tween(window.closeButton, {
            BackgroundTransparency = 0
        }, 0.2)
    end)
    
    window.closeButton.MouseLeave:Connect(function()
        util.tween(window.closeButton, {
            BackgroundTransparency = 0.8
        }, 0.2)
    end)
end

function windowManager.setupMinimizeButton(window)
    window.minimizeButton.MouseButton1Click:Connect(function()
        windowManager.minimizeWindow(window.id)
    end)
    
    window.minimizeButton.MouseEnter:Connect(function()
        util.tween(window.minimizeButton, {
            BackgroundTransparency = 0
        }, 0.2)
    end)
    
    window.minimizeButton.MouseLeave:Connect(function()
        util.tween(window.minimizeButton, {
            BackgroundTransparency = 0.8
        }, 0.2)
    end)
end

function windowManager.bringToFront(window)
    windowManager.zIndexCounter = windowManager.zIndexCounter + 1
    window.frame.ZIndex = windowManager.zIndexCounter
    windowManager.activeWindow = window
end

function windowManager.closeWindow(windowId)
    local window = windowManager.windows[windowId]
    if window then
        util.tween(window.frame, {
            Size = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1
        }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        
        if window.glow then
            window.glow:Destroy()
        end
        
        task.wait(0.2)
        window.container:Destroy()
        windowManager.windows[windowId] = nil
    end
end

function windowManager.minimizeWindow(windowId)
    local window = windowManager.windows[windowId]
    if window then
        window.isMinimized = not window.isMinimized
        
        if window.isMinimized then
            window.content.Visible = false
            util.tween(window.frame, {
                Size = UDim2.new(window.size.X.Scale, window.size.X.Offset, 0, 40)
            }, 0.3)
        else
            window.content.Visible = true
            util.tween(window.frame, {
                Size = window.size
            }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
    end
end

-- Component Registry System
local componentRegistry = {}

function componentRegistry.register(name, component)
    componentRegistry[name] = component
end

function componentRegistry.get(name)
    return componentRegistry[name]
end

-- Advanced UI Components
local components = {}

-- Button Component
function components.createButton(options)
    local options = options or {}
    local button = util.createInstance("TextButton", {
        Size = options.size or UDim2.new(0, 120, 0, 35),
        Position = options.position or UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = theme.Surface,
        Text = options.text or "Button",
        TextColor3 = theme.TextPrimary,
        TextSize = options.textSize or 14,
        Font = options.font or Enum.Font.Gotham,
        Parent = options.parent
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }),
        util.createInstance("UIStroke", {
            Color = theme.Border,
            Thickness = 1,
            Transparency = 0.5
        })
    })
    
    -- Hover effects
    button.MouseEnter:Connect(function()
        animation.hoverIn(button)
        if options.onHover then
            options.onHover()
        end
    end)
    
    button.MouseLeave:Connect(function()
        animation.hoverOut(button)
        if options.onLeave then
            options.onLeave()
        end
    end)
    
    -- Click effects
    button.MouseButton1Down:Connect(function()
        util.tween(button, {
            BackgroundColor3 = theme.Accent
        }, 0.1)
        
        if options.onClick then
            options.onClick()
        end
        
        -- Ripple effect
        local mousePos = UserInputService:GetMouseLocation()
        util.createRippleEffect(button, Vector2.new(mousePos.X, mousePos.Y))
    end)
    
    button.MouseButton1Up:Connect(function()
        util.tween(button, {
            BackgroundColor3 = theme.SurfaceHover
        }, 0.1)
    end)
    
    return button
end

-- Toggle Component
function components.createToggle(options)
    local options = options or {}
    local isToggled = options.default or false
    
    local container = util.createInstance("Frame", {
        Size = options.size or UDim2.new(1, 0, 0, 25),
        Position = options.position or UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Parent = options.parent
    })
    
    local toggle = util.createInstance("Frame", {
        Size = UDim2.new(0, 45, 0, 20),
        Position = UDim2.new(1, -45, 0, 2.5),
        BackgroundColor3 = isToggled and theme.Accent or theme.Surface,
        Parent = container
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        util.createInstance("UIStroke", {
            Color = theme.Border,
            Thickness = 1,
            Transparency = 0.5
        })
    })
    
    local toggleKnob = util.createInstance("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, isToggled and 27 or 2, 0, 2),
        BackgroundColor3 = theme.TextPrimary,
        Parent = toggle
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(1, 0)
        })
    })
    
    local label = util.createInstance("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = options.text or "Toggle",
        TextColor3 = theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = container
    })
    
    local function updateToggle(checked, noCallback)
        isToggled = checked
        
        util.tween(toggle, {
            BackgroundColor3 = isToggled and theme.Accent or theme.Surface
        }, 0.2)
        
        util.tween(toggleKnob, {
            Position = UDim2.new(0, isToggled and 27 or 2, 0, 2)
        }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        if options.onToggle and not noCallback then
            options.onToggle(isToggled)
        end
    end
    
    container.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
            updateToggle(not isToggled)
        end
    end)
    
    return {
        container = container,
        toggle = toggle,
        knob = toggleKnob,
        label = label,
        setState = updateToggle,
        getState = function() return isToggled end
    }
end

-- Slider Component
function components.createSlider(options)
    local options = options or {}
    local value = options.default or options.min or 0
    local min = options.min or 0
    local max = options.max or 100
    local round = options.round or 1
    
    local container = util.createInstance("Frame", {
        Size = options.size or UDim2.new(1, 0, 0, 40),
        Position = options.position or UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Parent = options.parent
    })
    
    local label = util.createInstance("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = options.text or "Slider",
        TextColor3 = theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = container
    })
    
    local valueLabel = util.createInstance("TextLabel", {
        Size = UDim2.new(0, 50, 0, 20),
        Position = UDim2.new(1, -50, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = theme.TextAccent,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = container
    })
    
    local sliderTrack = util.createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 25),
        BackgroundColor3 = theme.Surface,
        Parent = container
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        util.createInstance("UIStroke", {
            Color = theme.Border,
            Thickness = 1,
            Transparency = 0.5
        })
    })
    
    local sliderFill = util.createInstance("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = theme.Accent,
        Parent = sliderTrack
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(1, 0)
        })
    })
    
    local sliderKnob = util.createInstance("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 0, 0, -5),
        BackgroundColor3 = theme.TextPrimary,
        Parent = sliderTrack
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(1, 0)
        })
    })
    
    local function roundNumber(num)
        return math.floor(num * round + 0.5) / round
    end
    
    local function updateSlider(newValue, noCallback)
        value = math.clamp(newValue, min, max)
        local percentage = (value - min) / (max - min)
        
        valueLabel.Text = tostring(roundNumber(value))
        
        util.tween(sliderFill, {
            Size = UDim2.new(percentage, 0, 1, 0)
        }, 0.1)
        
        util.tween(sliderKnob, {
            Position = UDim2.new(percentage, -8, 0, -5)
        }, 0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        if options.onChanged and not noCallback then
            options.onChanged(value)
        end
    end
    
    local isDragging = false
    
    sliderTrack.InputBegan:Connect(function(input, gameProcessed)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
            isDragging = true
            updateSlider(min + (input.Position.X - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X * (max - min))
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(min + (input.Position.X - sliderTrack.AbsolutePosition.X) / sliderTrack.AbsoluteSize.X * (max - min))
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)
    
    updateSlider(value, true)
    
    return {
        container = container,
        track = sliderTrack,
        fill = sliderFill,
        knob = sliderKnob,
        setValue = updateSlider,
        getValue = function() return value end
    }
end

-- Dropdown Component
function components.createDropdown(options)
    local options = options or {}
    local items = options.items or {}
    local selectedIndex = options.default or 1
    local isExpanded = false
    
    local container = util.createInstance("Frame", {
        Size = options.size or UDim2.new(1, 0, 0, 35),
        Position = options.position or UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Parent = options.parent
    })
    
    local label = util.createInstance("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = options.text or "Dropdown",
        TextColor3 = theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = container
    })
    
    local dropdownButton = util.createInstance("TextButton", {
        Size = UDim2.new(1, 0, 0, 25),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundColor3 = theme.Surface,
        Text = items[selectedIndex] or "Select...",
        TextColor3 = theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = container
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }),
        util.createInstance("UIStroke", {
            Color = theme.Border,
            Thickness = 1,
            Transparency = 0.5
        }),
        util.createInstance("TextLabel", {
            Size = UDim2.new(0, 20, 1, 0),
            Position = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            Text = "▼",
            TextColor3 = theme.TextSecondary,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = dropdownButton
        })
    })
    
    local dropdownList = util.createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = theme.BackgroundSecondary,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1000,
        Parent = dropdownButton
    }, {
        util.createInstance("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }),
        util.createInstance("UIStroke", {
            Color = theme.BorderActive,
            Thickness = 1,
            Transparency = 0.3
        }),
        util.createInstance("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2)
        })
    })
    
    local function updateDropdown()
        if isExpanded then
            local listHeight = math.min(#items * 25, 200)
            util.tween(dropdownList, {
                Size = UDim2.new(1, 0, 0, listHeight)
            }, 0.2)
        else
            util.tween(dropdownList, {
                Size = UDim2.new(1, 0, 0, 0)
            }, 0.2)
        end
    end
    
    local function selectItem(index)
        selectedIndex = index
        dropdownButton.Text = items[index] or "Select..."
        isExpanded = false
        updateDropdown()
        
        if options.onSelected then
            options.onSelected(index, items[index])
        end
    end
    
    local function refreshItems()
        -- Clear existing items
        for _, child in pairs(dropdownList:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        
        -- Create new items
        for i, item in pairs(items) do
            local itemButton = util.createInstance("TextButton", {
                Size = UDim2.new(1, -10, 0, 25),
                Position = UDim2.new(0, 5, 0, 0),
                BackgroundColor3 = theme.Surface,
                BackgroundTransparency = 0.5,
                Text = item,
                TextColor3 = theme.TextSecondary,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                LayoutOrder = i,
                Parent = dropdownList
            }, {
                util.createInstance("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                })
            })
            
            itemButton.MouseButton1Click:Connect(function()
                selectItem(i)
            end)
            
            itemButton.MouseEnter:Connect(function()
                util.tween(itemButton, {
                    BackgroundColor3 = theme.SurfaceHover,
                    TextColor3 = theme.TextPrimary
                }, 0.1)
            end)
            
            itemButton.MouseLeave:Connect(function()
                util.tween(itemButton, {
                    BackgroundColor3 = theme.Surface,
                    TextColor3 = theme.TextSecondary
                }, 0.1)
            end)
        end
    end
    
    dropdownButton.MouseButton1Click:Connect(function()
        isExpanded = not isExpanded
        updateDropdown()
    end)
    
    dropdownButton.MouseEnter:Connect(function()
        util.tween(dropdownButton, {
            BackgroundColor3 = theme.SurfaceHover
        }, 0.1)
    end)
    
    dropdownButton.MouseLeave:Connect(function()
        util.tween(dropdownButton, {
            BackgroundColor3 = theme.Surface
        }, 0.1)
    end)
    
    refreshItems()
    
    return {
        container = container,
        button = dropdownButton,
        list = dropdownList,
        setItems = function(newItems)
            items = newItems
            refreshItems()
        end,
        setSelected = selectItem,
        getSelected = function() return selectedIndex, items[selectedIndex] end
    }
end

-- Main insomnia.xyz API
function insomnia.createWindow(options)
    return windowManager.createWindow(options)
end

function insomnia.createNotification(title, message, type, duration)
    return notification.create(title, message, type, duration)
end

function insomnia.createComponent(componentType, options)
    if components[componentType] then
        return components[componentType](options)
    else
        error("Unknown component type: " .. tostring(componentType))
    end
end

function insomnia.registerComponent(name, component)
    componentRegistry.register(name, component)
end

function insomnia.getComponent(name)
    return componentRegistry.get(name)
end

function insomnia.setTheme(newTheme)
    for key, value in pairs(newTheme) do
        theme[key] = value
    end
end

function insomnia.getTheme()
    return theme
end

-- Export the framework
return insomnia
