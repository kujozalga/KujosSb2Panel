if KujosPanel then return end
getgenv().KujosPanel = true

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if game.GameId ~= 212154879 then return end -- Swordburst 2

local Function = game:GetService('ReplicatedStorage'):WaitForChild('Function')

if game.PlaceId == 659222129 then -- Main menu
    Function:InvokeServer('Login')
    return
end

local AUTOEXEC_FOLDER = 'KujosPanel/Swordburst 2'
local AUTOEXEC_PATH = AUTOEXEC_FOLDER .. '/KujosPanel.lua'
local AUTOEXEC_SETTING = AUTOEXEC_FOLDER .. '/autoexec'
local queue_on_teleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
if makefolder then
    pcall(makefolder, 'KujosPanel')
    pcall(makefolder, AUTOEXEC_FOLDER)
end
if writefile and isfile then
    if not isfile(AUTOEXEC_SETTING) then pcall(writefile, AUTOEXEC_SETTING, 'true') end
    if not isfile(AUTOEXEC_PATH) then
        pcall(function()
            local source = game:HttpGet('https://raw.githubusercontent.com/kujozalga/KujosSb2Panel/main/KujosPanel.lua')
            if #source > 1000 then writefile(AUTOEXEC_PATH, source) end
        end)
    end
end
if queue_on_teleport then
    queue_on_teleport([[
        if isfile('KujosPanel/Swordburst 2/autoexec') and readfile('KujosPanel/Swordburst 2/autoexec') == 'true' then
            if makefolder then
                pcall(makefolder, 'KujosPanel')
                pcall(makefolder, 'KujosPanel/Swordburst 2')
            end
            if not isfile('KujosPanel/Swordburst 2/KujosPanel.lua') then
                pcall(function()
                    writefile('KujosPanel/Swordburst 2/KujosPanel.lua', game:HttpGet('https://raw.githubusercontent.com/kujozalga/KujosSb2Panel/main/KujosPanel.lua'))
                end)
            end
            if isfile('KujosPanel/Swordburst 2/KujosPanel.lua') then
                loadstring(readfile('KujosPanel/Swordburst 2/KujosPanel.lua'))()
            end
        end
    ]])
end

local sendWebhook = (function()
    local http_request = (syn and syn.request) or (fluxus and fluxus.request) or http_request or request
    local HttpService = game:GetService('HttpService')

    return function(url, body, ping)
        assert(type(url) == 'string')
        assert(type(body) == 'table')
        if not string.match(url, '^https://discord') then return end

        body.content = ping and '@everyone' or nil
        body.username = "Kujo's Panel"
        body.avatar_url = nil

        local embed = type(body.embeds) == 'table' and body.embeds[1]
        if embed then
            embed.timestamp = DateTime:now():ToIsoDate()
            embed.footer = {
                text = "Kujo's Panel",
                icon_url = body.avatar_url
            }
        end

        if not http_request then return end
        return http_request({
            Url = url,
            Body = HttpService:JSONEncode(body),
            Method = 'POST',
            Headers = { ['content-type'] = 'application/json' }
        })
    end
end)()

local Players = game:GetService('Players')
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal('LocalPlayer'):Wait()
    LocalPlayer = Players.LocalPlayer
end
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild('Humanoid')
local HumanoidRootPart = Character:WaitForChild('HumanoidRootPart')

local Animate = Character:WaitForChild('Animate')

local Entity = Character:WaitForChild('Entity')
local Health = Entity:WaitForChild('Health')
local Stamina = Entity:WaitForChild('Stamina')

local Camera = workspace.CurrentCamera
if not Camera then
    workspace:GetPropertyChangedSignal('CurrentCamera'):Wait()
    Camera = workspace.CurrentCamera
end

local Profiles = game:GetService('ReplicatedStorage'):WaitForChild('Profiles')
local Profile = Profiles:WaitForChild(LocalPlayer.Name)

local MySkills = Profile:WaitForChild('Skills')
local Inventory = Profile:WaitForChild('Inventory')
local Gamepasses = Profile:WaitForChild('Gamepasses')
local Equip = Profile:WaitForChild('Equip')

local Exp = Profile:WaitForChild('Stats'):WaitForChild('Exp')
local getLevel = function(value)
    return math.floor((value or Exp.Value) ^ (1/3))
end
local Vel = Exp.Parent:WaitForChild('Vel')

local Database = game:GetService('ReplicatedStorage'):WaitForChild('Database')
local Items = Database:WaitForChild('Items')
local Skills = Database:WaitForChild('Skills')

local Event = game:GetService('ReplicatedStorage'):WaitForChild('Event')
local InvokeFunction = function(...)
    local success, result
    while not success do
        success, result = pcall(Function.InvokeServer, Function, ...)
    end
    return result
end

local PlayerUI = LocalPlayer:WaitForChild('PlayerGui'):WaitForChild('CardinalUI'):WaitForChild('PlayerUI')
local Level = PlayerUI:WaitForChild('HUD'):WaitForChild('LevelBar'):WaitForChild('Level')
local Chat = PlayerUI:WaitForChild('Chat')

local Mobs = workspace:WaitForChild('Mobs')

local RunService = game:GetService('RunService')
local RenderStepped = RunService.RenderStepped
local Stepped = RunService.Stepped

local UserInputService = game:GetService('UserInputService')
local MarketplaceService = game:GetService('MarketplaceService')
local StarterGui = game:GetService('StarterGui')

local halloweenPlayerCount
Players.PlayerAdded:Connect(function(player)
    if player == LocalPlayer then return end
    if not Toggles.HalloweenAutofarm or not Toggles.HalloweenAutofarm.Value then return end
    if halloweenPlayerCount and #Players:GetPlayers() > halloweenPlayerCount then
        LocalPlayer:Kick(`\n\n{player.Name} joined the server. Leaving instantly.\n`)
    end
end)



pcall(function()
    for _, connection in next, getconnections(LocalPlayer.Idled) do
        connection:Disable()
    end
end)
LocalPlayer.Idled:Connect(function()
    game:GetService('VirtualUser'):ClickButton2(Vector2.new())
end)


local identifyexecutor = identifyexecutor or getexecutorname or function() return 'Unknown' end

local RequiredServices = (function()
    local methods = {}
    methods[1] = function()
        local RequiredServices
        for _, func in next, { getgc, getreg } do
            if type(func) ~= 'function' then
                continue
            end
            for _, object in next, select(2, pcall(func, true)) do
                if type(object) ~= 'table' then
                    continue
                end
                local Services = rawget(object, 'Services')
                if Services and rawget(Services, 'Combat') then
                    RequiredServices = Services
                    break
                end
            end
            if RequiredServices then
                break
            end
        end
        if not RequiredServices then return end
        local UISafeInit = RequiredServices.UI.SafeInit
        RequiredServices.InventoryUI = debug.getupvalue(UISafeInit, 18)
        RequiredServices.StatsUI = debug.getupvalue(UISafeInit, 40)
        RequiredServices.TradeUI = debug.getupvalue(UISafeInit, 31)
        return RequiredServices
    end
    methods[2] = function()
        local MainModule
        for _, func in next, { getloadedmodules, getnilinstances } do
            if type(func) ~= 'function' then
                continue
            end
            for _, instance in next, select(2, pcall(func)) do
                if instance.Name == 'MainModule' and instance:FindFirstChild('Services') then
                    MainModule = instance
                    break
                end
            end
            if MainModule then
                break
            end
        end
        if not MainModule then return end
        local require = require or getrenv().require
        local RequiredServices = require(MainModule).Services
        local UI = MainModule.Services.UI
        RequiredServices.InventoryUI = require(UI.Inventory)
        RequiredServices.StatsUI = require(UI.Stats)
        RequiredServices.TradeUI = require(UI.Trade)
        return RequiredServices
    end
    for _, method in next, methods do
        local success, RequiredServices = pcall(method)
        if success and type(RequiredServices) == 'table' then
            return RequiredServices
        end
    end
end)()

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Library = (function()
-- Kujo's Panel UI: standalone, dependency-free Roblox GUI library.
-- Implements the small Obsidian-compatible API surface used by KujosPanel.lua.

local Players = game:GetService('Players')
local UserInputService = game:GetService('UserInputService')

local Library = {
    Options = {},
    Toggles = {},
    ToggleKeybind = nil,
    _connections = {},
    _themeBindings = {},
    _themeRefreshers = {},
    _openDropdown = nil,
    _activeKeyPicker = nil,
}

local Themes = {
    Midnight = {
        Background = Color3.fromRGB(15, 5, 9),
        Sidebar = Color3.fromRGB(27, 7, 13),
        Surface = Color3.fromRGB(37, 11, 19),
        SurfaceAlt = Color3.fromRGB(57, 16, 27),
        Stroke = Color3.fromRGB(119, 27, 46),
        Text = Color3.fromRGB(255, 232, 237),
        Subtext = Color3.fromRGB(196, 126, 142),
        Accent = Color3.fromRGB(255, 48, 79),
        AccentSoft = Color3.fromRGB(86, 17, 34),
        AccentText = Color3.fromRGB(24, 4, 9),
        Orange = Color3.fromRGB(255, 96, 133),
    },
    Halloween = {
        Background = Color3.fromRGB(19, 13, 20),
        Sidebar = Color3.fromRGB(28, 17, 28),
        Surface = Color3.fromRGB(35, 23, 34),
        SurfaceAlt = Color3.fromRGB(52, 33, 45),
        Stroke = Color3.fromRGB(91, 52, 65),
        Text = Color3.fromRGB(255, 244, 231),
        Subtext = Color3.fromRGB(193, 158, 172),
        Accent = Color3.fromRGB(255, 126, 34),
        AccentSoft = Color3.fromRGB(87, 45, 28),
        AccentText = Color3.fromRGB(27, 15, 19),
        Orange = Color3.fromRGB(178, 92, 255),
    },
    Slate = {
        Background = Color3.fromRGB(15, 22, 29),
        Sidebar = Color3.fromRGB(20, 29, 38),
        Surface = Color3.fromRGB(26, 37, 47),
        SurfaceAlt = Color3.fromRGB(36, 50, 62),
        Stroke = Color3.fromRGB(48, 69, 82),
        Text = Color3.fromRGB(234, 243, 248),
        Subtext = Color3.fromRGB(151, 174, 187),
        Accent = Color3.fromRGB(71, 173, 203),
        AccentSoft = Color3.fromRGB(31, 65, 78),
        AccentText = Color3.fromRGB(255, 255, 255),
        Orange = Color3.fromRGB(239, 174, 80),
    },
}

local Theme = Themes.Midnight

local function connect(connection)
    table.insert(Library._connections, connection)
    return connection
end

local function bind(instance, property, themeKey)
    table.insert(Library._themeBindings, {
        Instance = instance,
        Property = property,
        Key = themeKey,
    })
    instance[property] = Theme[themeKey]
end

local function onTheme(callback)
    table.insert(Library._themeRefreshers, callback)
    callback()
end

local function create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do
        instance[property] = value
    end
    if parent then instance.Parent = parent end
    return instance
end

local function corner(parent, radius)
    return create('UICorner', {
        CornerRadius = UDim.new(0, radius or 7),
    }, parent)
end

local function padding(parent, amount)
    return create('UIPadding', {
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount),
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount),
    }, parent)
end

local function stroke(parent)
    local outline = create('UIStroke', {
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
    bind(outline, 'Color', 'Stroke')
    return outline
end

local function label(parent, text, size, bold)
    local textLabel = create('TextLabel', {
        BackgroundTransparency = 1,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        Text = text or '',
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
    bind(textLabel, 'TextColor3', bold and 'Text' or 'Subtext')
    return textLabel
end

local function listLayout(parent, direction, spacing)
    return create('UIListLayout', {
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, spacing or 0),
    }, parent)
end

local function fireCallbacks(control)
    for _, callback in ipairs(control._callbacks) do
        task.spawn(callback, control.Value)
    end
end

local function makeControlMethods(control)
    function control:OnChanged(callback)
        table.insert(self._callbacks, callback)
        return self
    end
    return control
end

local function displayPlayer(value)
    if typeof(value) == 'Instance' and value:IsA('Player') then
        return value.DisplayName .. ' (@' .. value.Name .. ')'
    end
    return tostring(value)
end

local Container = {}
Container.__index = Container

function Container:_add(instance)
    instance.Parent = self._container
    self._layoutOrder += 1
    instance.LayoutOrder = self._layoutOrder
    return instance
end

function Container:AddToggle(id, config)
    config = config or {}
    local row = self:_add(create('Frame', {
        Name = id .. 'Toggle',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
    }))

    local text = label(row, config.Text or id, 13, false)
    text.Position = UDim2.fromOffset(0, 0)
    text.Size = UDim2.new(1, -52, 1, 0)
    text.TextColor3 = Theme.Text

    local button = create('TextButton', {
        AutoButtonColor = false,
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -42, 0.5, -11),
        Text = '',
    }, row)
    corner(button, 11)

    local knob = create('Frame', {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(3, 3),
    }, button)
    corner(knob, 8)
    bind(knob, 'BackgroundColor3', 'AccentText')

    local toggle = makeControlMethods({
        Value = config.Default == true,
        _callbacks = {},
    })

    local function refresh()
        button.BackgroundColor3 = toggle.Value and Theme.Accent or Theme.SurfaceAlt
        knob.Position = toggle.Value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        text.TextColor3 = toggle.Value and Theme.Text or Theme.Subtext
    end

    function toggle:SetValue(value)
        value = value == true
        local changed = self.Value ~= value
        self.Value = value
        refresh()
        if changed then fireCallbacks(self) end
    end

    button.Activated:Connect(function()
        toggle:SetValue(not toggle.Value)
    end)

    onTheme(refresh)
    Library.Toggles[id] = toggle
    refresh()
    return toggle
end

function Container:AddSlider(id, config)
    config = config or {}
    local minimum = config.Min or 0
    local maximum = config.Max or 100
    local rounding = config.Rounding or 0
    local suffix = config.Suffix or ''
    local height = config.Compact and 43 or 51

    local row = self:_add(create('Frame', {
        Name = id .. 'Slider',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height),
    }))

    local text = label(row, config.Text or id, 12, false)
    text.Size = UDim2.new(1, -95, 0, 20)
    text.TextColor3 = Theme.Text

    local valueLabel = label(row, '', 12, true)
    valueLabel.Position = UDim2.new(1, -100, 0, 0)
    valueLabel.Size = UDim2.fromOffset(100, 20)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local bar = create('TextButton', {
        AutoButtonColor = false,
        Position = UDim2.fromOffset(0, height - 13),
        Size = UDim2.new(1, 0, 0, 7),
        Text = '',
    }, row)
    corner(bar, 4)
    bind(bar, 'BackgroundColor3', 'SurfaceAlt')

    local fill = create('Frame', {
        Size = UDim2.fromScale(0, 1),
    }, bar)
    corner(fill, 4)
    bind(fill, 'BackgroundColor3', 'Accent')

    local knob = create('Frame', {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(13, 13),
        ZIndex = 2,
    }, bar)
    corner(knob, 7)
    bind(knob, 'BackgroundColor3', 'Text')

    local slider = makeControlMethods({
        Value = config.Default,
        Min = minimum,
        Max = maximum,
        _callbacks = {},
    })

    local function round(value)
        local step = 10 ^ -rounding
        return math.floor(value / step + 0.5) * step
    end

    local function formatted(value)
        if config.FormatDisplayValue then
            local success, result = pcall(config.FormatDisplayValue, slider, value)
            if success and result ~= nil then return tostring(result) end
        end
        local number = rounding > 0 and string.format('%.' .. rounding .. 'f', value) or tostring(math.floor(value + 0.5))
        return suffix ~= '' and number .. ' ' .. suffix or number
    end

    local function refresh()
        local alpha = maximum == minimum and 0 or (slider.Value - minimum) / (maximum - minimum)
        alpha = math.clamp(alpha, 0, 1)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        valueLabel.Text = formatted(slider.Value)
    end

    function slider:SetValue(value)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        value = math.clamp(round(value), minimum, maximum)
        self.Value = value
        refresh()
        fireCallbacks(self)
    end

    slider.Value = math.clamp(round(config.Default or minimum), minimum, maximum)
    refresh()

    local dragging = false
    local function update(input)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / width, 0, 1)
        slider:SetValue(minimum + (maximum - minimum) * alpha)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    connect(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            update(input)
        end
    end))
    connect(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    Library.Options[id] = slider
    return slider
end

function Container:AddDropdown(id, config)
    config = config or {}
    local multi = config.Multi == true
    local playerDropdown = config.SpecialType == 'Player'
    local row = self:_add(create('Frame', {
        Name = id .. 'Dropdown',
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }))
    listLayout(row, Enum.FillDirection.Vertical, 4)

    local main = create('TextButton', {
        AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, config.Compact and 29 or 34),
        Text = '',
    }, row)
    corner(main, 6)
    bind(main, 'BackgroundColor3', 'SurfaceAlt')

    local title = label(main, config.Text or id, 12, false)
    title.Position = UDim2.fromOffset(9, 0)
    title.Size = UDim2.new(1, -36, 1, 0)
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.TextColor3 = Theme.Text

    local arrow = label(main, 'v', 12, true)
    arrow.AnchorPoint = Vector2.new(1, 0)
    arrow.Position = UDim2.new(1, -9, 0, 0)
    arrow.Size = UDim2.fromOffset(16, config.Compact and 29 or 34)
    arrow.TextXAlignment = Enum.TextXAlignment.Center

    local list = create('ScrollingFrame', {
        Visible = false,
        Size = UDim2.new(1, 0, 0, 0),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.25,
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
    }, row)
    corner(list, 6)
    bind(list, 'BackgroundColor3', 'Surface')
    bind(list, 'ScrollBarImageColor3', 'Accent')
    listLayout(list, Enum.FillDirection.Vertical, 2)
    padding(list, 4)

    local dropdown = makeControlMethods({
        Value = multi and {} or nil,
        Values = config.Values or {},
        _callbacks = {},
        _optionButtons = {},
    })

    local function selectedText()
        if multi then
            local selected = {}
            for _, value in ipairs(dropdown.Values) do
                local key = playerDropdown and value or value
                if dropdown.Value[key] then table.insert(selected, displayPlayer(value)) end
            end
            for value, enabled in pairs(dropdown.Value) do
                if enabled and playerDropdown and typeof(value) == 'Instance' and not table.find(dropdown.Values, value) then
                    table.insert(selected, displayPlayer(value))
                elseif enabled and not playerDropdown and type(value) == 'string' and not table.find(dropdown.Values, value) then
                    table.insert(selected, value)
                end
            end
            return #selected > 0 and table.concat(selected, ', ') or (config.Text or id) .. '...'
        end
        if dropdown.Value == nil then return (config.Text or id) .. '...' end
        return displayPlayer(dropdown.Value)
    end

    local function refresh()
        title.Text = selectedText()
        title.TextColor3 = (multi and next(dropdown.Value) or dropdown.Value ~= nil) and Theme.Text or Theme.Subtext
        for value, button in pairs(dropdown._optionButtons) do
            local selected = multi and dropdown.Value[value] == true or dropdown.Value == value
            button.BackgroundColor3 = selected and Theme.AccentSoft or Theme.Surface
            button.TextColor3 = selected and Theme.Accent or Theme.Subtext
        end
    end

    local function close()
        list.Visible = false
        list.Size = UDim2.new(1, 0, 0, 0)
        arrow.Text = 'v'
        if Library._openDropdown == close then Library._openDropdown = nil end
    end

    local function rebuild()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA('TextButton') then child:Destroy() end
        end
        table.clear(dropdown._optionButtons)
        for index, value in ipairs(dropdown.Values) do
            local option = create('TextButton', {
                AutoButtonColor = false,
                Size = UDim2.new(1, 0, 0, 27),
                Font = Enum.Font.Gotham,
                Text = displayPlayer(value),
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = index,
            }, list)
            create('UIPadding', { PaddingLeft = UDim.new(0, 7) }, option)
            corner(option, 4)
            dropdown._optionButtons[value] = option
            option.Activated:Connect(function()
                if multi then
                    local newValue = table.clone(dropdown.Value)
                    newValue[value] = not newValue[value] or nil
                    dropdown:SetValue(newValue)
                else
                    local newValue = value
                    if config.AllowNull and dropdown.Value == value then newValue = nil end
                    dropdown:SetValue(newValue)
                    close()
                end
            end)
        end
        list.Size = list.Visible and UDim2.new(1, 0, 0, math.min(#dropdown.Values * 29 + 8, 174)) or UDim2.new(1, 0, 0, 0)
        refresh()
    end

    function dropdown:SetValue(value)
        if multi then
            local result = {}
            if type(value) == 'table' then
                for key, selected in pairs(value) do
                    if type(key) == 'number' and selected ~= true then
                        result[selected] = true
                    elseif selected == true then
                        result[key] = true
                    end
                end
            end
            self.Value = result
        else
            if type(value) == 'number' and not playerDropdown then value = self.Values[value] end
            self.Value = value
        end
        refresh()
        fireCallbacks(self)
    end

    function dropdown:SetValues(values)
        if not playerDropdown then self.Values = values or {} end
        if multi then
            local newValue = {}
            for key, selected in pairs(self.Value) do
                if selected and (table.find(self.Values, key) or (playerDropdown and typeof(key) == 'Instance')) then
                    newValue[key] = true
                end
            end
            self.Value = newValue
        elseif self.Value ~= nil and not playerDropdown and not table.find(self.Values, self.Value) then
            self.Value = nil
        elseif playerDropdown and self.Value ~= nil and not table.find(self.Values, self.Value) then
            self.Value = nil
        end
        rebuild()
    end

    main.Activated:Connect(function()
        if list.Visible then return close() end
        if Library._openDropdown then Library._openDropdown() end
        Library._openDropdown = close
        list.Visible = true
        list.Size = UDim2.new(1, 0, 0, math.max(34, math.min(#dropdown.Values * 29 + 8, 174)))
        arrow.Text = '^'
    end)

    local function refreshPlayers()
        dropdown.Values = Players:GetPlayers()
        rebuild()
    end

    if playerDropdown then
        refreshPlayers()
        connect(Players.PlayerAdded:Connect(refreshPlayers))
        connect(Players.PlayerRemoving:Connect(refreshPlayers))
    else
        rebuild()
    end

    if config.Default ~= nil then
        if multi then
            local default = {}
            for key, value in pairs(config.Default) do
                if type(key) == 'number' then default[value] = true else default[key] = value == true or nil end
            end
            dropdown.Value = default
        elseif type(config.Default) == 'number' then
            dropdown.Value = dropdown.Values[config.Default]
        else
            dropdown.Value = config.Default
        end
        refresh()
    end

    onTheme(refresh)
    Library.Options[id] = dropdown
    return dropdown
end

function Container:AddInput(id, config)
    config = config or {}
    local row = self:_add(create('Frame', {
        Name = id .. 'Input',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 53),
    }))
    local title = label(row, config.Text or id, 12, false)
    title.Size = UDim2.new(1, 0, 0, 20)
    title.TextColor3 = Theme.Text

    local box = create('TextBox', {
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 30),
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        Text = config.Default ~= nil and tostring(config.Default) or '',
        PlaceholderText = tostring(config.Placeholder or ''),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    create('UIPadding', { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
    corner(box, 6)
    bind(box, 'BackgroundColor3', 'SurfaceAlt')
    bind(box, 'TextColor3', 'Text')
    bind(box, 'PlaceholderColor3', 'Subtext')

    local input = makeControlMethods({
        Value = config.Default ~= nil and tostring(config.Default) or '',
        _callbacks = {},
        _suppress = false,
    })

    function input:SetValue(value)
        self.Value = tostring(value == nil and '' or value)
        self._suppress = true
        box.Text = self.Value
        self._suppress = false
        fireCallbacks(self)
    end

    local function changed()
        if input._suppress then return end
        if config.Numeric and box.Text ~= '' and not tonumber(box.Text) then return end
        input.Value = box.Text
        fireCallbacks(input)
    end

    if config.Finished then
        box.FocusLost:Connect(changed)
    else
        box:GetPropertyChangedSignal('Text'):Connect(changed)
    end

    Library.Options[id] = input
    return input
end

function Container:AddButton(config, callback)
    if type(config) == 'string' then config = { Text = config, Func = callback } end
    config = config or {}
    local button = self:_add(create('TextButton', {
        AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 32),
        Font = Enum.Font.GothamMedium,
        Text = config.Text or 'Button',
        TextSize = 12,
    }))
    corner(button, 6)
    bind(button, 'BackgroundColor3', 'AccentSoft')
    bind(button, 'TextColor3', 'Accent')
    button.Activated:Connect(function()
        if config.Func then task.spawn(config.Func) end
    end)
    return button
end

function Container:AddLabel(text)
    local textLabel = self:_add(label(nil, text or '', 12, false))
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    textLabel.Size = UDim2.new(1, 0, 0, 0)
    textLabel.TextWrapped = true
    textLabel.TextYAlignment = Enum.TextYAlignment.Top

    local control = { _label = textLabel }

    function control:SetText(value)
        textLabel.Text = tostring(value)
    end

    function control:AddKeyPicker(id, config)
        config = config or {}
        textLabel.Size = UDim2.new(1, 0, 0, 25)
        textLabel.AutomaticSize = Enum.AutomaticSize.None
        textLabel.TextYAlignment = Enum.TextYAlignment.Center

        local button = create('TextButton', {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -2, 0, 0),
            Size = UDim2.fromOffset(66, 25),
            Font = Enum.Font.GothamMedium,
            Text = config.Default or 'Tab',
            TextSize = 11,
        }, textLabel)
        corner(button, 5)
        bind(button, 'BackgroundColor3', 'SurfaceAlt')
        bind(button, 'TextColor3', 'Accent')

        local picker = makeControlMethods({
            Value = config.Default or 'Tab',
            _callbacks = {},
        })
        function picker:SetValue(value)
            self.Value = typeof(value) == 'EnumItem' and value.Name or tostring(value)
            button.Text = self.Value
            Library._activeKeyPicker = nil
            fireCallbacks(self)
        end
        button.Activated:Connect(function()
            Library._activeKeyPicker = picker
            button.Text = '...'
        end)
        Library.Options[id] = picker
        return picker
    end

    return control
end

function Container:AddScrollingList(id, config)
    config = config or {}
    local height = config.Height or 220
    local row = self:_add(create('Frame', {
        Name = id .. 'ScrollingList',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height + 26),
    }))

    local rankHeader = label(row, config.RankTitle or 'RANK', 10, true)
    rankHeader.Size = UDim2.fromOffset(43, 22)
    local playerHeader = label(row, config.PlayerTitle or 'PLAYER', 10, true)
    playerHeader.Position = UDim2.fromOffset(47, 0)
    playerHeader.Size = UDim2.new(1, -112, 0, 22)
    local runsHeader = label(row, config.RunsTitle or 'RUNS', 10, true)
    runsHeader.AnchorPoint = Vector2.new(1, 0)
    runsHeader.Position = UDim2.new(1, -4, 0, 0)
    runsHeader.Size = UDim2.fromOffset(58, 22)
    runsHeader.TextXAlignment = Enum.TextXAlignment.Right

    local list = create('ScrollingFrame', {
        Name = 'List',
        Position = UDim2.fromOffset(0, 25),
        Size = UDim2.new(1, 0, 0, height),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageTransparency = 0.15,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, row)
    corner(list, 6)
    bind(list, 'BackgroundColor3', 'Surface')
    bind(list, 'ScrollBarImageColor3', 'Accent')
    listLayout(list, Enum.FillDirection.Vertical, 3)
    padding(list, 4)

    local status = label(list, 'Waiting for leaderboard data...', 11, false)
    status.Name = 'Status'
    status.Size = UDim2.new(1, -8, 0, 42)
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top

    local control = { _list = list, _status = status }

    function control:SetStatus(value)
        status.Text = tostring(value or '')
    end

    function control:SetEntries(entries)
        local previousCanvasPosition = list.CanvasPosition
        for _, child in ipairs(list:GetChildren()) do
            if child.Name == 'Entry' then child:Destroy() end
        end
        entries = entries or {}
        status.Visible = #entries == 0
        for index, entry in ipairs(entries) do
            local item = create('Frame', {
                Name = 'Entry',
                Size = UDim2.new(1, -7, 0, 29),
                BorderSizePixel = 0,
                LayoutOrder = index,
            }, list)
            corner(item, 5)
            item.BackgroundColor3 = entry.Local and Theme.AccentSoft or Theme.SurfaceAlt

            local rank = label(item, tostring(entry.Rank or index), 11, entry.Local == true)
            rank.Position = UDim2.fromOffset(7, 0)
            rank.Size = UDim2.fromOffset(36, 29)
            if entry.Local then rank.TextColor3 = Theme.Accent end

            local name = label(item, tostring(entry.Name or 'Unknown'), 11, entry.Local == true)
            name.Position = UDim2.fromOffset(47, 0)
            name.Size = UDim2.new(1, -116, 0, 29)
            name.TextTruncate = Enum.TextTruncate.AtEnd

            local runs = label(item, tostring(entry.Runs or 0), 11, entry.Local == true)
            runs.AnchorPoint = Vector2.new(1, 0)
            runs.Position = UDim2.new(1, -7, 0, 0)
            runs.Size = UDim2.fromOffset(58, 29)
            runs.TextXAlignment = Enum.TextXAlignment.Right
            if entry.Local then runs.TextColor3 = Theme.Accent end
        end
        task.defer(function()
            if list.Parent then list.CanvasPosition = previousCanvasPosition end
        end)
    end

    return control
end

function Container:AddDivider()
    local row = self:_add(create('Frame', {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 8),
    }))
    local line = create('Frame', {
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
    }, row)
    bind(line, 'BackgroundColor3', 'Stroke')
    return row
end

local function makeContainer(frame)
    return setmetatable({
        _container = frame,
        _layoutOrder = 0,
    }, Container)
end

local function createGroup(parent, title)
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, parent)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 9)
    listLayout(frame, Enum.FillDirection.Vertical, 6)
    bind(frame, 'BackgroundColor3', 'Surface')

    local heading = label(frame, title, 13, true)
    heading.Size = UDim2.new(1, 0, 0, 23)
    heading.TextTruncate = Enum.TextTruncate.AtEnd
    return makeContainer(frame)
end

local function createTabbox(parent)
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, parent)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 8)
    listLayout(frame, Enum.FillDirection.Vertical, 7)
    bind(frame, 'BackgroundColor3', 'Surface')

    local tabs = create('Frame', {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 27),
    }, frame)
    listLayout(tabs, Enum.FillDirection.Horizontal, 5)

    local pages = create('Frame', {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, frame)
    listLayout(pages, Enum.FillDirection.Vertical, 0)

    local box = { _tabs = {}, _selected = nil }

    function box:AddTab(title)
        local button = create('TextButton', {
            AutoButtonColor = false,
            Size = UDim2.new(1 / math.max(#self._tabs + 1, 1), -5, 1, 0),
            Font = Enum.Font.GothamMedium,
            Text = title,
            TextSize = 11,
        }, tabs)
        corner(button, 5)

        local page = create('Frame', {
            Visible = false,
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, 0, 0, 0),
        }, pages)
        listLayout(page, Enum.FillDirection.Vertical, 6)
        local container = makeContainer(page)

        local entry = { Button = button, Page = page, Container = container }
        table.insert(self._tabs, entry)
        for _, tab in ipairs(self._tabs) do
            tab.Button.Size = UDim2.new(1 / #self._tabs, -5, 1, 0)
        end

        local function select()
            self._selected = entry
            for _, tab in ipairs(self._tabs) do
                local active = tab == entry
                tab.Page.Visible = active
                tab.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.SurfaceAlt
                tab.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
            end
        end
        button.Activated:Connect(select)
        entry.Select = select
        onTheme(function()
            if self._selected then
                for _, tab in ipairs(self._tabs) do
                    local active = tab == self._selected
                    tab.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.SurfaceAlt
                    tab.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
                end
            else
                button.BackgroundColor3 = Theme.SurfaceAlt
                button.TextColor3 = Theme.Subtext
            end
        end)
        if #self._tabs == 1 then select() end
        return container
    end

    return box
end

local Tab = {}
Tab.__index = Tab

function Tab:AddLeftGroupbox(title)
    return createGroup(self._left, title)
end

function Tab:AddRightGroupbox(title)
    return createGroup(self._right, title)
end

function Tab:AddLeftTabbox()
    return createTabbox(self._left)
end

function Tab:AddRightTabbox()
    return createTabbox(self._right)
end

function Library:CreateWindow(config)
    config = config or {}
    if self._screen then self._screen:Destroy() end

    local player = Players.LocalPlayer or Players:GetPropertyChangedSignal('LocalPlayer'):Wait()
    local screen = create('ScreenGui', {
        Name = 'KujosPanelUI',
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    })
    local parentSuccess = false
    if gethui then
        parentSuccess = pcall(function() screen.Parent = gethui() end)
    end
    if not parentSuccess then screen.Parent = player:WaitForChild('PlayerGui') end
    self._screen = screen

    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local width = math.min((config.Size and config.Size.X.Offset) or 780, math.max(viewport.X - 30, 420))
    local height = math.min((config.Size and config.Size.Y.Offset) or 560, math.max(viewport.Y - 30, 360))

    local root = create('Frame', {
        Name = 'Window',
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        ClipsDescendants = true,
        Visible = config.AutoShow ~= false,
    }, screen)
    corner(root, 11)
    stroke(root)
    bind(root, 'BackgroundColor3', 'Background')

    local topbar = create('Frame', {
        Name = 'Header',
        Size = UDim2.new(1, 0, 0, 62),
        BorderSizePixel = 0,
    }, root)
    bind(topbar, 'BackgroundColor3', 'Sidebar')

    local headerGradient = create('UIGradient', {
        Rotation = 0,
    }, topbar)
    onTheme(function()
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Sidebar),
            ColorSequenceKeypoint.new(0.65, Theme.Background),
            ColorSequenceKeypoint.new(1, Theme.AccentSoft),
        })
    end)

    local logoFrame = create('Frame', {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.fromOffset(46, 46),
        ClipsDescendants = true,
    }, topbar)
    corner(logoFrame, 13)
    stroke(logoFrame)
    bind(logoFrame, 'BackgroundColor3', 'AccentSoft')

    local logoImage = create('ImageLabel', {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(42, 42),
        BackgroundTransparency = 1,
        Image = config.Logo or '',
        Visible = config.Logo ~= nil,
        ScaleType = Enum.ScaleType.Crop,
    }, logoFrame)
    corner(logoImage, 11)

    local logoFallback = label(logoFrame, 'K', 23, true)
    logoFallback.Size = UDim2.fromScale(1, 1)
    logoFallback.TextXAlignment = Enum.TextXAlignment.Center
    logoFallback.Visible = config.Logo == nil
    bind(logoFallback, 'TextColor3', 'Accent')

    local title = label(topbar, config.Title or "Kujo's Panel", 19, true)
    title.Position = UDim2.fromOffset(72, 8)
    title.Size = UDim2.new(1, -190, 0, 25)

    local footer = label(topbar, config.Footer or '', 11, false)
    footer.Position = UDim2.fromOffset(72, 34)
    footer.Size = UDim2.new(1, -190, 0, 18)
    footer.TextTruncate = Enum.TextTruncate.AtEnd

    local status = label(topbar, 'K-OS // ONLINE', 10, true)
    status.AnchorPoint = Vector2.new(1, 0)
    status.Position = UDim2.new(1, -58, 0, 22)
    status.Size = UDim2.fromOffset(125, 20)
    status.TextXAlignment = Enum.TextXAlignment.Right
    bind(status, 'TextColor3', 'Accent')

    local accentLine = create('Frame', {
        Position = UDim2.new(0, 0, 1, -2),
        Size = UDim2.new(1, 0, 0, 2),
        BorderSizePixel = 0,
    }, topbar)
    bind(accentLine, 'BackgroundColor3', 'Accent')

    local close = create('TextButton', {
        Name = 'Close',
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 15),
        Size = UDim2.fromOffset(32, 32),
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = 'x',
        TextSize = 15,
    }, topbar)
    corner(close, 7)
    bind(close, 'BackgroundColor3', 'SurfaceAlt')
    bind(close, 'TextColor3', 'Subtext')

    local sidebar = create('Frame', {
        Name = 'Navigation',
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(0, 140, 1, -62),
        BorderSizePixel = 0,
    }, root)
    bind(sidebar, 'BackgroundColor3', 'Sidebar')
    padding(sidebar, 10)
    listLayout(sidebar, Enum.FillDirection.Vertical, 7)

    local content = create('Frame', {
        Name = 'Pages',
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(140, 62),
        Size = UDim2.new(1, -140, 1, -62),
    }, root)

    local window = {
        _tabs = {},
        _selected = nil,
        _root = root,
        _content = content,
    }
    self._window = window

    local mobile
    local function setVisible(value)
        root.Visible = value
        if mobile then mobile.Visible = not value end
        if not value and Library._openDropdown then Library._openDropdown() end
    end
    window.SetVisible = function(_, value)
        setVisible(value)
    end
    close.Activated:Connect(function() setVisible(false) end)

    mobile = create('TextButton', {
        Name = 'MobileToggle',
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 80),
        Size = UDim2.fromOffset(190, 48),
        AutoButtonColor = false,
        Text = '',
        Visible = not root.Visible,
    }, screen)
    corner(mobile, 9)
    stroke(mobile)
    bind(mobile, 'BackgroundColor3', 'Sidebar')

    local mobileLogo = create('ImageLabel', {
        Name = 'Logo',
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(40, 40),
        BackgroundTransparency = 1,
        Image = config.ReopenLogo or config.Logo or '',
        ScaleType = Enum.ScaleType.Crop,
    }, mobile)
    corner(mobileLogo, 7)

    local mobileLogoFallback = label(mobile, 'K', 19, true)
    mobileLogoFallback.Position = UDim2.fromOffset(4, 4)
    mobileLogoFallback.Size = UDim2.fromOffset(40, 40)
    mobileLogoFallback.TextXAlignment = Enum.TextXAlignment.Center
    mobileLogoFallback.Visible = (config.ReopenLogo or config.Logo) == nil
    bind(mobileLogoFallback, 'TextColor3', 'Accent')

    local mobileTimer = label(mobile, 'Timer:00:00', 13, true)
    mobileTimer.Position = UDim2.fromOffset(52, 0)
    mobileTimer.Size = UDim2.new(1, -58, 1, 0)
    bind(mobileTimer, 'TextColor3', 'Accent')

    window.SetTimer = function(_, value)
        mobileTimer.Text = 'Timer:' .. tostring(value)
    end
    mobile.Activated:Connect(function() setVisible(not root.Visible) end)

    local notifications = create('Frame', {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(310, 0),
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, screen)
    listLayout(notifications, Enum.FillDirection.Vertical, 8)
    self._notifications = notifications

    local dragging = false
    local dragInput, dragStart, startPosition
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end)
    connect(UserInputService.InputChanged:Connect(function(input)
        if not dragging or input ~= dragInput and input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end))

    function window:AddTab(name)
        local index = #self._tabs + 1
        local button = create('TextButton', {
            Name = name .. 'TabButton',
            AutoButtonColor = false,
            Size = UDim2.new(1, 0, 0, 40),
            Font = Enum.Font.GothamMedium,
            Text = name,
            TextSize = 12,
            LayoutOrder = index,
        }, sidebar)
        corner(button, 7)

        local page = create('Frame', {
            Name = name .. 'Tab',
            Visible = false,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
        }, content)

        local left = create('ScrollingFrame', {
            Position = UDim2.fromOffset(11, 11),
            Size = UDim2.new(0.5, -17, 1, -22),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, page)
        bind(left, 'ScrollBarImageColor3', 'Accent')
        listLayout(left, Enum.FillDirection.Vertical, 10)

        local right = create('ScrollingFrame', {
            Position = UDim2.new(0.5, 6, 0, 11),
            Size = UDim2.new(0.5, -17, 1, -22),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, page)
        bind(right, 'ScrollBarImageColor3', 'Accent')
        listLayout(right, Enum.FillDirection.Vertical, 10)

        local tab = setmetatable({ _left = left, _right = right, _page = page }, Tab)
        local entry = { Button = button, Page = page, Tab = tab }
        table.insert(self._tabs, entry)

        local function select()
            self._selected = tab
            if Library._openDropdown then Library._openDropdown() end
            for _, item in ipairs(self._tabs) do
                local active = item == entry
                item.Page.Visible = active
                item.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.Sidebar
                item.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
            end
        end
        button.Activated:Connect(select)
        entry.Select = select
        onTheme(function()
            local active = self._selected == tab
            button.BackgroundColor3 = active and Theme.AccentSoft or Theme.Sidebar
            button.TextColor3 = active and Theme.Accent or Theme.Subtext
        end)
        if index == 1 then select() end
        return tab
    end

    if config.ToggleKeybind then
        self._defaultToggleKey = config.ToggleKeybind.Name
    end
    return window
end

function Library:Notify(text, duration)
    if not self._notifications then return end
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, self._notifications)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 10)
    bind(frame, 'BackgroundColor3', 'Surface')

    local stripe = create('Frame', {
        Size = UDim2.new(0, 3, 1, 0),
        BorderSizePixel = 0,
    }, frame)
    bind(stripe, 'BackgroundColor3', 'Accent')

    local textLabel = label(frame, tostring(text), 12, false)
    textLabel.Position = UDim2.fromOffset(10, 0)
    textLabel.Size = UDim2.new(1, -10, 0, 0)
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    textLabel.TextWrapped = true
    textLabel.TextYAlignment = Enum.TextYAlignment.Top
    textLabel.TextColor3 = Theme.Text

    task.delay(duration or 4, function()
        if frame.Parent then frame:Destroy() end
    end)
end

function Library:SetTheme(name)
    Theme = Themes[name] or Themes.Midnight
    for _, binding in ipairs(self._themeBindings) do
        local instance = binding.Instance
        if instance then instance[binding.Property] = Theme[binding.Key] end
    end
    for _, callback in ipairs(self._themeRefreshers) do
        task.spawn(callback)
    end
end

function Library:Unload()
    if self._openDropdown then self._openDropdown() end
    for _, connection in ipairs(self._connections) do
        pcall(connection.Disconnect, connection)
    end
    table.clear(self._connections)
    if self._screen then self._screen:Destroy() end
    self._screen = nil
    self._window = nil
    self._notifications = nil
end

connect(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Library._activeKeyPicker then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local picker = Library._activeKeyPicker
            picker:SetValue(input.KeyCode)
        end
        return
    end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local picker = Library.ToggleKeybind
    local selected = picker and picker.Value or Library._defaultToggleKey
    if selected and input.KeyCode.Name == selected and Library._window then
        Library._window:SetVisible(not Library._window._root.Visible)
    end
end))

return Library

end)()

local Options = Library.Options
local Toggles = Library.Toggles

local sendTestMessage = function(url)
    if type(url) ~= 'string' or not url:match('^https://discord') then return end
    sendWebhook(
        url, {
            embeds = {{
                title = 'This is a test message',
                description = `You'll be notified to this webhook`,
                color = 0xff7a18
            }}
        }, (Toggles.PingInMessage and Toggles.PingInMessage.Value)
    )
end

local logoAsset
local reopenLogoAsset
local customAsset = getcustomasset or getsynasset
if customAsset and isfile and writefile then
    local logoPath = AUTOEXEC_FOLDER .. '/KujosLogo.png'
    local reopenLogoPath = AUTOEXEC_FOLDER .. '/KujosReopenLogo.png'
    pcall(function()
        if makefolder then
            pcall(makefolder, 'KujosPanel')
            pcall(makefolder, AUTOEXEC_FOLDER)
        end
        if not isfile(logoPath) then
            local data = game:HttpGet('https://raw.githubusercontent.com/kujozalga/KujosSb2Panel/main/KujosLogo.png')
            if #data > 100 and data:sub(2, 4) == 'PNG' then writefile(logoPath, data) end
        end
        if not isfile(reopenLogoPath) then
            local data = game:HttpGet('https://raw.githubusercontent.com/kujozalga/KujosSb2Panel/main/KujosReopenLogo.png')
            if #data > 100 and data:sub(2, 4) == 'PNG' then writefile(reopenLogoPath, data) end
        end
        if isfile(logoPath) then logoAsset = customAsset(logoPath) end
        if isfile(reopenLogoPath) then reopenLogoAsset = customAsset(reopenLogoPath) end
    end)
end

local Window = Library:CreateWindow({
    Title = "Kujo's Panel",
    Logo = logoAsset,
    ReopenLogo = reopenLogoAsset,
    Footer = 'Swordburst 2  |  Custom control panel',
    Center = true,
    AutoShow = true,
    ToggleKeybind = Enum.KeyCode.Tab,
    NotifySide = 'Right',
    ShowCustomCursor = false,
    Resizable = false,
    MobileButtonsSide = 'Right',
    Size = UDim2.fromOffset(780, 560)
})

local Main = Window:AddTab('Main', 'user')

local Farming = Main:AddLeftTabbox()

local Autofarm = Farming:AddTab('Autofarm')

local linearVelocity = Instance.new('LinearVelocity')
linearVelocity.MaxForce = math.huge

local KillauraSkill = {}

local awaitEventTimeout = function(event, callback, timeout, yield)
    local signal = Instance.new('BoolValue')
    local connection
    connection = event:Connect(function(...)
        if callback and not callback(...) then return end
        signal.Value = true
    end)
    if type(timeout) == 'number' then
        task.delay(timeout, function()
            signal.Value = true
        end)
    end
    local await = function()
        signal:GetPropertyChangedSignal('Value'):Wait()
        connection:Disconnect()
        signal:Destroy()
    end
    if yield == false then task.spawn(await) else await() end
end

local lastDeathCFrame

local CharacterItems = workspace:WaitForChild("CharacterItems")
local myCharacterItems = CharacterItems:WaitForChild(LocalPlayer.UserId)

local swingDamageEnabled = true
local toggleSwingDamage = function(value)
    swingDamageEnabled = value

    local RightWeapon = myCharacterItems:FindFirstChild('RightWeapon')
    if RightWeapon and RightWeapon:FindFirstChild('Tool') and RightWeapon.Tool:FindFirstChild('Blade') then
        RightWeapon.Tool.Blade.CanTouch = value
    else
        return
    end

    local LeftWeapon = myCharacterItems:FindFirstChild('LeftWeapon')
    if LeftWeapon and LeftWeapon:FindFirstChild('Tool') and LeftWeapon.Tool:FindFirstChild('Blade') then
        LeftWeapon.Tool.Blade.CanTouch = value
    end
end

myCharacterItems.ChildAdded:Connect(function(child)
    if child.Name == 'RightWeapon' or child.Name == 'LeftWeapon' then
        child:WaitForChild('Tool', 1e6):WaitForChild('Blade', 1e6).CanTouch = swingDamageEnabled
    end
end)
toggleSwingDamage(swingDamageEnabled)

local noviceArmor

local desyncChanged = false

local ReviveFrame = PlayerUI:WaitForChild('Popups'):WaitForChild('ReviveFrame')
local lastInstantSpawn = 0

local cancelResurrectionPrompt = function()
    if not ReviveFrame.Visible then return end
    local noRevive = ReviveFrame:FindFirstChild('NoRevive')
    if noRevive and firesignal then
        firesignal(noRevive.Activated)
    else
        ReviveFrame.Visible = false
        Event:FireServer('Mobs', { 'AttemptedToRevive', false })
    end
end

local requestInstantSpawn = function()
    cancelResurrectionPrompt()
    if os.clock() - lastInstantSpawn < 1 then return end
    lastInstantSpawn = os.clock()
    task.delay(0.1, function()
        Event:FireServer('Profile', { 'Spawn' })
    end)
end

ReviveFrame:GetPropertyChangedSignal('Visible'):Connect(function()
    if ReviveFrame.Visible then requestInstantSpawn() end
end)

local onHumanoidAdded = function()
    Humanoid.Died:Connect(function()
        lastDeathCFrame = HumanoidRootPart.CFrame
        requestInstantSpawn()

        if Toggles.DisableOnDeath.Value then
            if Toggles.Autofarm.Value then
                Toggles.Autofarm:SetValue(false)
                if Toggles.Killaura.Value then
                    Toggles.Killaura:SetValue(false)
                end
            end
        end
    end)

    Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)

    HumanoidRootPart:GetPropertyChangedSignal('Anchored'):Connect(function()
        if HumanoidRootPart.Anchored then
            HumanoidRootPart.Anchored = false
        end
    end)

    linearVelocity.Attachment0 = HumanoidRootPart:WaitForChild('RootAttachment')

    Stamina.Changed:Connect(function(value)
        if not Toggles.ResetOnLowStamina.Value then return end
        if not KillauraSkill.Active and value < KillauraSkill.Cost then
            Humanoid.Health = 0
        end
    end)

    if lastDeathCFrame and (Toggles.ReturnOnDeath.Value or desyncChanged) then
        desyncChanged = false
        HumanoidRootPart.CFrame = lastDeathCFrame
    end
    lastDeathCFrame = nil

    if Toggles.Desync and Toggles.Desync.Value then
        Animate.Parent = nil
    end

    if Toggles.FreeCommonCrystals and Toggles.FreeCommonCrystals.Value then
        Event:FireServer(
            "Equipment", {
                "Dismantle",
                { noviceArmor }
            }
        )
        Humanoid.Health = 0
    end
end

onHumanoidAdded()

LocalPlayer.CharacterAdded:Connect(function(newCharacter)
    lastDeathCFrame = lastDeathCFrame or HumanoidRootPart.CFrame
    Character = newCharacter
    Humanoid = Character:WaitForChild('Humanoid')
    HumanoidRootPart = Character:WaitForChild('HumanoidRootPart')
    Animate = Character:WaitForChild('Animate')
    Entity = Character:WaitForChild('Entity', 2)
    if not Entity then
        Humanoid.Health = 0
        return
    end
    Health = Entity:WaitForChild('Health')
    Stamina = Entity:WaitForChild('Stamina')
    onHumanoidAdded()
end)

local isDead = function(entity)
    if entity and entity.Name == 'Primordial Tentacle' then
        return not (
            entity.Parent
            and entity:FindFirstChild('HumanoidRootPart')
            and entity:FindFirstChild('Entity')
            and entity.Entity:FindFirstChild('Health')
            and entity.Entity.Health.Value > 0
            and not entity.Entity:FindFirstChild('Immortal')
        )
    end
    return not (
        entity
        and entity.Parent
        and entity:FindFirstChild('HumanoidRootPart')
        and entity:FindFirstChild('Entity')
        and entity.Entity:FindFirstChild('Health')
        and entity.Entity.Health.Value > 0
        and (
            not entity.Entity:FindFirstChild('HitLives')
            or entity.Entity.HitLives.Value > 0
        )
    )
end

local toggleLerp = (function()
    local lerpToggles = {}
    return function(changedToggle)
        if changedToggle then
            if not lerpToggles[changedToggle] then
                lerpToggles[changedToggle] = changedToggle
            end
            if not changedToggle.Value then return end
        end

        local disabledToggle

        for _, toggle in next, lerpToggles do
            if toggle == changedToggle then continue end
            if not toggle.Value then continue end
            disabledToggle = toggle
            toggle:SetValue(false)
        end

        return disabledToggle
    end
end)()

local enableLinearVelocity = function(enable)
    linearVelocity.Parent = enable and workspace or nil
end

local toggleNoclip = (function()
    local noclipConnection
    local noclipToggles = {}
    return function(changedToggle)
        if changedToggle and not noclipToggles[changedToggle] then
            noclipToggles[changedToggle] = changedToggle
        end

        for _, toggle in next, noclipToggles do
            if not toggle.Value then continue end
            if noclipConnection then return end
            noclipConnection = Stepped:Connect(function()
                for _, child in next, Character:GetChildren() do
                    if not child:IsA('BasePart') then continue end
                    child.CanCollide = false
                end
            end)
            return
        end

        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
    end
end)()

local waypoint = Instance.new('Part')
waypoint.Anchored = true
waypoint.CanCollide = false
waypoint.Transparency = 1
waypoint.Parent = workspace
local waypointBillboard = Instance.new('BillboardGui')
waypointBillboard.Size = UDim2.new(0, 200, 0, 200)
waypointBillboard.AlwaysOnTop = true
waypointBillboard.Parent = waypoint
local waypointLabel = Instance.new('TextLabel')
waypointLabel.BackgroundTransparency = 1
waypointLabel.Size = waypointBillboard.Size
waypointLabel.Font = Enum.Font.Arial
waypointLabel.TextSize = 16
waypointLabel.TextColor3 = Color3.new(1, 1, 1)
waypointLabel.TextStrokeTransparency = 0
waypointLabel.Text = 'Waypoint position'
waypointLabel.TextWrapped = false
waypointLabel.Visible = false
waypointLabel.Parent = waypointBillboard

local controls = { W = 0, S = 0, D = 0, A = 0 }

UserInputService.InputBegan:Connect(function(key, gameProcessed)
    if gameProcessed or not controls[key.KeyCode.Name] then return end
    controls[key.KeyCode.Name] = 1
end)

UserInputService.InputEnded:Connect(function(key, gameProcessed)
    if gameProcessed or not controls[key.KeyCode.Name] then return end
    controls[key.KeyCode.Name] = 0
end)

local isTerrorBoss = function(mob)
    return mob.Name:lower():find('terror incarn', 1, true) ~= nil
end

local isTerrorAdd = function(mob)
    local entity = mob:FindFirstChild('Entity')
    if entity and entity:FindFirstChild('Immortal') then return false end
    local name = mob.Name:lower()
    return name:find('tentacle', 1, true) ~= nil
        or name:find('mask', 1, true) ~= nil
        or name:find('eye', 1, true) ~= nil
end

local terrorAddsActive = false
local getTerrorPhaseTarget = function()
    local boss
    local closestAdd
    local closestAddDistance = math.huge

    for _, mob in next, Mobs:GetChildren() do
        if isDead(mob) then continue end
        if isTerrorBoss(mob) then
            boss = mob
        elseif isTerrorAdd(mob) then
            local rootPart = mob:FindFirstChild('HumanoidRootPart')
            if rootPart then
                local distance = (rootPart.Position - HumanoidRootPart.Position).Magnitude
                if mob.Name ~= 'Primordial Tentacle' then distance += 100000 end
                if distance < closestAddDistance then
                    closestAdd = mob
                    closestAddDistance = distance
                end
            end
        end
    end

    terrorAddsActive = closestAdd ~= nil
    if closestAdd then return closestAdd, true end
    if boss then return boss, false end
    return nil, false
end

local terrorNukes = {}
local nukeNameMatches = function(name)
    name = name:lower()
    return name:find('strike', 1, true)
        or name:find('nuke', 1, true)
        or name:find('nightmare', 1, true)
        or name:find('meteor', 1, true)
        or name:find('smite', 1, true)
        or name:find('explosion', 1, true)
        or name:find('blast', 1, true)
        or name:find('impact', 1, true)
        or name:find('eruption', 1, true)
        or name:find('telegraph', 1, true)
        or name:find('warning', 1, true)
end

local trackTerrorNuke = function(part, allowGeneric)
    if not part:IsA('BasePart') then return end
    local namedAttack = nukeNameMatches(part.Name) ~= nil
    local genericAttack = allowGeneric and terrorAddsActive
        and not part.CanCollide
        and math.max(part.Size.X, part.Size.Z) >= 20
        and (part.CanTouch or part.Transparency < 1)
    if not namedAttack and not genericAttack then return end

    terrorNukes[part] = {
        Born = os.clock(),
        Windup = tonumber(part:GetAttribute('Windup')
            or part:GetAttribute('WindupTime')
            or part:GetAttribute('Delay')
            or part:GetAttribute('Duration')) or 1.25,
    }
end

for _, part in next, workspace:GetDescendants() do trackTerrorNuke(part, false) end
workspace.DescendantAdded:Connect(function(part)
    trackTerrorNuke(part, terrorAddsActive)
end)

local getTerrorDodgePosition = function()
    if not terrorAddsActive then return nil end
    local myPosition = HumanoidRootPart.Position
    local now = os.clock()

    for nuke, data in next, terrorNukes do
        if not nuke.Parent then
            terrorNukes[nuke] = nil
            continue
        end

        local relative = myPosition - nuke.Position
        local horizontalRelative = Vector3.new(relative.X, 0, relative.Z)
        local name = nuke.Name:lower()

        if name:find('strike', 1, true) then
            local look = nuke.CFrame.LookVector
            local right = nuke.CFrame.RightVector
            local length = math.max(nuke.Size.Z, 1)
            local width = math.max(nuke.Size.X, 4)
            local ahead = relative:Dot(look)
            local lateral = relative - look * ahead
            lateral = Vector3.new(lateral.X, 0, lateral.Z).Magnitude
            local inPath = ahead > -length * 0.5 - 8 and ahead < length * 0.5 + 22

            if inPath and lateral < width * 0.5 + 8 and math.abs(relative.Y) < 70 then
                local side = relative:Dot(right) >= 0 and 1 or -1
                local forwardOffset = math.clamp(ahead, -length * 0.5, length * 0.5)
                local safePosition = nuke.Position
                    + look * forwardOffset
                    + right * side * (width * 0.5 + 32)
                return Vector3.new(safePosition.X, myPosition.Y, safePosition.Z)
            end
        else
            local radius = math.max(nuke.Size.X, nuke.Size.Z) * 0.5 + 12
            local distance = horizontalRelative.Magnitude
            local timeLeft = data.Windup - (now - data.Born)
            local activeExplosion = name:find('nuke', 1, true) and nuke.CanTouch and timeLeft <= 0.2

            if distance < radius + 22 and (timeLeft <= 0.35 or activeExplosion) then
                local away = distance > 0.1 and horizontalRelative.Unit or -nuke.CFrame.LookVector
                local safeDistance = math.max(radius + 38 - distance, 24)
                return myPosition + away * safeDistance
            end
        end
    end
    return nil
end

local getAutofarmTarget = function()
    local terrorTarget = getTerrorPhaseTarget()
    if terrorTarget then return terrorTarget end
    local radius = Options.AutofarmRadius.Value
    radius = (radius == Options.AutofarmRadius.Max) and math.huge or radius

    local closestTarget, closestPrioTarget
    local minDistance, minPrioDistance = radius, radius

    local ignoreList = Options.IgnoreMobs.Value
    local prioritizeList = Options.PrioritizeMobs.Value
    local useWaypoint = Toggles.UseWaypoint.Value
    local waypointPos = waypoint.Position
    local myPos = HumanoidRootPart.Position

    for _, mob in next, Mobs:GetChildren() do
        local mobName = mob.Name
        if ignoreList[mobName] or isDead(mob) then continue end

        local mobPos = mob:FindFirstChild('HumanoidRootPart') and mob.HumanoidRootPart.Position
        if not mobPos then continue end

        if useWaypoint and (mobPos - waypointPos).Magnitude > radius then continue end

        local dist = (mobPos - myPos).Magnitude

        if prioritizeList[mobName] then
            if dist < minPrioDistance then
                minPrioDistance = dist
                closestPrioTarget = mob
            end
        elseif not closestPrioTarget and dist < minDistance then
            minDistance = dist
            closestTarget = mob
        end
    end

    return closestPrioTarget or closestTarget
end

local calculateAutofarmOffset = (function()
    local ratioDirection = Vector2.new(1, 4).Unit
    local verticalRatio = ratioDirection.Y
    local horizontalRatio = ratioDirection.X

    return function(target)
        local rootPart = target:FindFirstChild('HumanoidRootPart')
        if not rootPart then return nil end

        local size = rootPart.Size
        local radius = math.max(size.X, size.Z) * 0.5 + 19

        local vertical = Options.AutofarmVerticalOffset.Value
        local horizontal = Options.AutofarmHorizontalOffset.Value
        if isTerrorAdd(target) then
            vertical = 0
            horizontal = 0
        end

        if vertical == Options.AutofarmVerticalOffset.Max then
            if horizontal == Options.AutofarmHorizontalOffset.Max then
                vertical = radius * verticalRatio
                horizontal = radius * horizontalRatio
            else
                local root = math.sqrt(radius ^ 2 - horizontal ^ 2)
                vertical = root == root and root or 0
            end
        elseif vertical == Options.AutofarmVerticalOffset.Min then
            if horizontal == Options.AutofarmHorizontalOffset.Max then
                vertical = radius * -verticalRatio
                horizontal = radius * horizontalRatio
            else
                local root = -math.sqrt(radius ^ 2 - horizontal ^ 2)
                vertical = root == root and root or 0
            end
        elseif horizontal == Options.AutofarmHorizontalOffset.Max then
            horizontal = math.sqrt(radius ^ 2 - vertical ^ 2)
        end

        return rootPart, radius, vertical, horizontal
    end
end)()

local flipUpsideDown = function(part)
    HumanoidRootPart.CFrame = CFrame.Angles(0, 0, math.pi) + HumanoidRootPart.CFrame.Position
    local look = Vector3.new(
        part.CFrame.LookVector.X,
        0,
        part.CFrame.LookVector.Z
    ).Unit
    local yaw = math.atan2(-look.X, -look.Z)
    local baseRotation = CFrame.Angles(0, yaw, 0)
    local rollFlip = CFrame.fromAxisAngle(Vector3.new(0, 0, 1), math.pi)
    local finalRotation = baseRotation * rollFlip
    part.CFrame = CFrame.new(part.Position) * finalRotation
end

local nextCursedEnhancement = 0
local useCursedEnhancement = function()
    if not Toggles.Autofarm or not Toggles.Autofarm.Value then return end
    local skill = Skills:FindFirstChild('Cursed Enhancement')
    if not skill or not MySkills:FindFirstChild('Cursed Enhancement') then return end
    if Character:GetAttribute('CursedEnhancement') then return end

    local now = os.clock()
    if now < nextCursedEnhancement then return end
    local cost = skill:FindFirstChild('Cost') and skill.Cost.Value or 0
    if Stamina.Value < cost then return end

    local cooldown = skill:FindFirstChild('Cooldown') and skill.Cooldown.Value or 30
    nextCursedEnhancement = now + cooldown
    Event:FireServer('Skills', {
        'UseSkill',
        'Cursed Enhancement',
        { Direction = HumanoidRootPart.CFrame.LookVector }
    })
end

local bindCursedEnhancement = function(character)
    character:GetAttributeChangedSignal('CursedEnhancement'):Connect(function()
        if Character == character and not character:GetAttribute('CursedEnhancement') then
            useCursedEnhancement()
        end
    end)
    task.spawn(function()
        local entity = character:WaitForChild('Entity', 5)
        local stamina = entity and entity:WaitForChild('Stamina', 5)
        if not stamina then return end
        stamina.Changed:Connect(function()
            if Character == character then useCursedEnhancement() end
        end)
    end)
end
bindCursedEnhancement(Character)
LocalPlayer.CharacterAdded:Connect(bindCursedEnhancement)

Autofarm:AddToggle('Autofarm', { Text = 'Enabled' }):OnChanged(function()
    if Toggles.Killaura then Toggles.Killaura:SetValue(Toggles.Autofarm.Value) end
    if Toggles.Autofarm.Value then useCursedEnhancement() end
    toggleLerp(Toggles.Autofarm)
    enableLinearVelocity(Toggles.Autofarm.Value)
    toggleNoclip(Toggles.Autofarm)

    local target
    local shouldUpdateTarget = true

    while Toggles.Autofarm.Value do
        local deltaTime = task.wait()

        if Humanoid.Health == 0 then continue end
        useCursedEnhancement()

        local inputVec = Vector3.new(controls.D - controls.A, 0, controls.S - controls.W)
        if inputVec.Magnitude ~= 0 then
            local flySpeed = 100
            local direction = Camera.CFrame.Rotation * inputVec.Unit
            local moveDelta = direction * flySpeed * deltaTime
            HumanoidRootPart.CFrame += moveDelta * math.clamp(deltaTime * flySpeed / moveDelta.Magnitude, 0, 1)
            continue
        end

        if shouldUpdateTarget then
            shouldUpdateTarget = false
            target = getAutofarmTarget()
            task.delay(0.15, function()
                shouldUpdateTarget = true
            end)
        end

        if not target then
            if Toggles.UseWaypoint.Value and waypoint then
                HumanoidRootPart.CFrame = HumanoidRootPart.CFrame.Rotation + waypoint.Position
            end
            continue
        end

        if isDead(target) or (Options.IgnoreMobs.Value[target.Name]
            and not isTerrorBoss(target) and not isTerrorAdd(target)) then
            shouldUpdateTarget = true
            continue
        end

        local rootPart, radius, vertical, horizontal = calculateAutofarmOffset(target)
        if not rootPart then continue end

		-- if Options.AutofarmVerticalOffset.Value < 0 then
		--     flipUpsideDown(HumanoidRootPart)
		-- end

		local targetPos = rootPart.Position
			+ Vector3.new(0, (HumanoidRootPart.Size.Y - rootPart.Size.Y) * 0.5 + vertical, 0)

        if isTerrorAdd(target) then
            local look = rootPart.CFrame.LookVector
            local backward = Vector3.new(-look.X, 0, -look.Z)
            backward = backward.Magnitude > 0.01 and backward.Unit or Vector3.new(0, 0, 1)
            targetPos = rootPart.Position + backward * 32 - Vector3.new(0, 18, 0)
        end

        if rootPart:FindFirstChild('BodyVelocity') and rootPart.BodyVelocity.VectorVelocity.Magnitude > 0 then
            targetPos += rootPart.BodyVelocity.VectorVelocity.Unit
        end

        local diff = HumanoidRootPart.Position - rootPart.Position
        local horizOffset = Vector3.new(diff.X, 0, diff.Z)

        if horizontal > 0 and horizOffset.Magnitude ~= 0 then
            targetPos += horizOffset.Unit * horizontal
        end

        local toTarget = targetPos - HumanoidRootPart.Position
        local horizToTarget = Vector3.new(toTarget.X, 0, toTarget.Z)

        -- if Options.AutofarmSpeed.Value == Options.AutofarmSpeed.Max then
        --     HumanoidRootPart.CFrame *= CFrame.Angles(0, math.pi / 8, 0)
        -- end

        local totalDist = toTarget.Magnitude
        if totalDist == 0 then continue end

        HumanoidRootPart.CFrame += Vector3.new(0, toTarget.Y, 0)

        local horizDist = horizToTarget.Magnitude
        if horizDist == 0 then continue end

        local moveDir = horizToTarget.Unit
        local speed = Options.AutofarmSpeed.Value
        if speed == Options.AutofarmSpeed.Max then
            speed = math.huge
        end

        local alpha = math.clamp(deltaTime * speed / horizDist, 0, 1)
        HumanoidRootPart.CFrame += moveDir * totalDist * alpha
    end
end)

Autofarm:AddSlider('AutofarmSpeed', {
    Text = 'Speed',
    Default = 300,
    Min = 0,
    Max = 300,
    Rounding = 0,
    Suffix = 'mps',
	FormatDisplayValue = function(slider, value)
		if value == slider.Max then return 'Infinite' end
	end
})
Autofarm:AddSlider('AutofarmVerticalOffset', {
    Text = 'Vertical offset',
    Default = -60,
    Min = -60,
    Max = 60,
    Rounding = 1,
    Suffix = 'm',
    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return 'Auto high' end
        if value == slider.Min then return 'Auto low' end
	end
})
Autofarm:AddSlider('AutofarmHorizontalOffset', {
    Text = 'Horizontal offset',
    Default = 0,
    Min = 0,
    Max = 60,
    Rounding = 1,
    Suffix = 'm',
    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return 'Auto' end
	end
})
Autofarm:AddSlider('AutofarmRadius', {
    Text = 'Radius',
    Default = 20000,
    Min = 0,
    Max = 20000,
    Rounding = 0,
    Suffix = 'm',
    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return 'Infinite' end
	end
})
Autofarm:AddToggle('UseWaypoint', { Text = 'Use waypoint' }):OnChanged(function(value)
    waypoint.CFrame = HumanoidRootPart.CFrame
    waypointLabel.Visible = value
end)

local mobList = (function()
    if RequiredServices then
        local MobDataCache = RequiredServices.StatsUI.MobDataCache
        if type(MobDataCache) ~= 'table' then
            return {}
        end
        local mobList = {}
        for mobName, _ in next, MobDataCache do
            table.insert(mobList, mobName)
        end
        table.sort(mobList, function(mobName1, mobName2)
            return MobDataCache[mobName1].HealthValue > MobDataCache[mobName2].HealthValue
        end)
        return mobList
    end

    return ({
        [540240728] = { -- Arcadia
            'Tremor',
            'Iris Dominus Dummy',
            'Dywane',
            'Nightmare Kobold Lord',
            'Platemail',
            'Statue',
            'Dummy'
        },
        [542351431] = { -- Floor 1 / Virhst Woodlands
            'Tremor',
            'Rahjin the Thief King',
            'Ruined Kobold Lord',
            'Dire Wolf',
            'Dementor',
            'Ruined Kobold Knight',
            'Ruin Kobold Knight',
            'Ruin Knight',
            'Draconite',
            'Bear',
            'Earthen Crab',
            'Earthen Boar',
            'Wolf',
            'Hermit Crab',
            'Frenzy Boar',
            'Item Crystal',
            'Iron Chest',
            'Wood Chest'
        },
        [737272595] = { -- Battle Arena
            'Tremor'
        },
        [548231754] = { -- Floor 2 / Redveil Grove
            'Tremor',
            'Gorrock the Grove Protector',
            'Borik the BeeKeeper',
            'Pearl Guardian',
            'Redthorn Tortoise',
            'Bushback Tortoise',
            'Giant Ruins Hornet',
            'Wasp',
            'Pearl Keeper',
            'Leafray',
            'Leaf Ogre',
            'Leaf Beetle',
            'Dementor',
            'Iron Chest',
            'Wood Chest'
        },
        [555980327] = { -- Floor 3 / Avalanche Expanse
            'Tremor',
            `Ra'thae the Ice King`,
            'Qerach the Forgotten Golem',
            'Alpha Icewhal',
            'Ice Elemental',
            'Ice Walker',
            'Icewhal',
            'Angry Snowman',
            'Snowhorse',
            'Snowgre',
            'Dementor',
            'Iron Chest',
            'Wood Chest'
        },
        [572487908] = { -- Floor 4 / Hidden Wilds
            'Tremor',
            'Irath the Lion',
            'Rotling',
            'Lion Protector',
            'Dungeon Dweller',
            'Bamboo Spider',
            'Boneling',
            'Birchman',
            'Treeray Old',
            'Treeray',
            'Bamboo Spiderling',
            'Treehorse',
            'Wattlechin Crocodile',
            'Dementor',
            'Ancient Chest',
            'Gold Chest',
            'Iron Chest',
            'Wood Chest'
        },
        [580239979] = { -- Floor 5 / Desolate Dunes
            'Tremor',
            `Sa'jun the Centurian Chieftain`,
            'Fire Scorpion',
            'Centaurian Defender',
            'Patrolman Elite',
            'Sand Scorpion',
            'Giant Centipede',
            'Green Patrolman',
            'Desert Vulture',
            'Angry Cactus',
            'Girdled Lizard',
            'Dementor',
            'Gold Chest',
            'Iron Chest',
            'Wood Chest'
        },
        [566212942] = { -- Floor 6 / Helmfirth
            'Tremor',
            'Rekindled Unborn'
        },
        [582198062] = { -- Floor 7 / Entoloma Gloomlands
            'Tremor',
            'Smashroom the Mushroom Behemoth',
            'Frogazoid',
            'Snapper',
            'Blightmouth',
            'Horned Sailfin Iguana',
            'Gloom Shroom',
            'Shroom Back Clam',
            'Firefly',
            'Jelly Wisp',
            'Dementor',
            'Gold Chest',
            'Iron Chest'
        },
        [548878321] = { -- Floor 8 / Blooming Plateau
            'Tremor',
            'Formaug the Jungle Giant',
            'Hippogriff',
            'Dungeon Crusader',
            'Wingless Hippogriff',
            'Forest Wanderer',
            'Sky Raven',
            'Leaf Rhino',
            'Petal Knight',
            'Giant Praying Mantis',
            'Dementor',
            'Gold Chest',
            'Iron Chest'
        },
        [573267292] = { -- Floor 9 / Va' Rok
            'Tremor',
            'Mortis the Flaming Sear',
            'Polyserpant',
            'Gargoyle Reaper',
            'Ent',
            'Undead Berserker',
            'Reptasaurus',
            'Undead Warrior',
            'Enraged Lingerer',
            'Fishrock Spider',
            'Lingerer',
            'Batting Eye',
            'Dementor',
            'Gold Chest',
            'Iron Chest'
        },
        [2659143505] = { -- Floor 10 / Transylvania
            'Tremor',
            'Grim, The Overseer',
            'Baal, The Tormentor',
            'Undead Servant',
            'Wendigo',
            'Clay Giant',
            'Guard Hound',
            'Grunt',
            'Winged Minion',
            'Shady Villager',
            'Minion',
            'Dementor',
            'Gold Chest',
            'Iron Chest'
        },
        [5287433115] = { -- Floor 11 / Hypersiddia
            'Tremor',
            'Saurus, the All-Seeing',
            'Za, the Eldest',
            'Da, the Demeanor',
            'Duality Reaper',
            'Duality Reaper (Old)',
            'Ka, the Mischief',
            'Ra, the Enlightener',
            'Neon Chest',
            'Wa, the Curious',
            'Meta Figure',
            'Rogue Android',
            '???????',
            'Shadow Figure',
            'DJ Reaper',
            'Armageddon Eagle',
            'Elite Reaper',
            'Watcher',
            'Command Falcon',
            'Soul Eater',
            'Reaper',
            'Sentry',
            'Dementor',
            'OG Duality Reaper',
            'OG Za, the Eldest',
            'Cybold',
            'Diamond Chest'
        },
        [6144637080] = { -- Floor 12 / Sector-235
            'Tremor',
            'Suspended Unborn',
            'Limor The Devourer',
            'Warlord',
            'Radioactive Experiment',
            'Ancient Wood Chest',
            'C-618 Uriotol, The Forgotten Hunter',
            'Bat',
            'Elite Scav',
            'Newborn Abomination',
            'Scav',
            'Radio Slug',
            'Crystal Lizard',
            'Orange Failed Experiment',
            'Failed Experiment',
            'Blue Failed Experiment',
            'Dementor',
            'Ancient Chest'
        },
        [13965775911] = { -- Atheon
            'Tremor',
            'Atheon',
            'Dementor'
        },
        [16810524216] = { -- Floor 12.5 / Eternal Garden
            'Azeis, Spirit of the Eternal Blossom',
            'Tworz, The Ancient',
            'Tremor',
            'Eternal Blossom Knight',
            'Ancient Blossom Knight',
            'Dementor'
        },
        [18729767954] = { -- Floor 12.5 / Glutton's Lair
            'Tremor',
            'Ramseis, Chef of Souls',
            'Meatball Abomination',
            'The Waiter',
            'Jelly Slime',
            'Rapapouillie',
            'Burger Mimic',
            'Cheese-Dip Slime',
            'Dementor'
        },
        [11331145451] = { -- Event Floor / Spooky Hollow
            'Tremor',
            'Tremor (Old)',
            'Terror Incarnate',
            'Enraged Wendigo',
            'Count Dracula, Vlad Tepes',
            'Watcher',
            'Cursed Giant',
            'Crumbling Gargoyle',
            'Rotten Brute',
            'Decayed Warrior',
            'Dark Spirit',
            'Abyssal Spider',
            'Vampiric Bat',
            'Dementor'
        },
        [15716179871] = { -- Event Floor / Frosty Fields
            'Tremor',
            'Vyroth, The Frostflame',
            'Ghost of the Future',
            'Krampus',
            'Kloff, Marauder of the Frost',
            'Ghost of the Present',
            'Ghost of the Past',
            'Rat',
            'Frostgre',
            'Icy Imp',
            'Dark Frost Goblin',
            'Crystalite',
            'Gemulite',
            'Glacius Howler',
            'Icy Snowman',
            'Dementor'
        }
    })[game.PlaceId] or {}
end)()

-- Autofarm:AddButton({ Text = 'Copy moblist', Func = function()
--     if #mobList == 0 then
--         return setclipboard(`[{game.PlaceId}] = \{\}`)
--     end
--     setclipboard(`[{game.PlaceId}] = \{\n'{table.concat(mobList, `',\n'`)}'\n\}`)
-- end })

Autofarm:AddDropdown('PrioritizeMobs', { Text = 'Prioritize mobs', Values = mobList, Multi = true, AllowNull = true })
Autofarm:AddDropdown('IgnoreMobs', { Text = 'Ignore mobs', Values = mobList, Multi = true, AllowNull = true })

Autofarm:AddToggle('DisableOnDeath', { Text = 'Disable on death' })

local Autowalk = Farming:AddTab('Autowalk')

local path = game:GetService('PathfindingService'):CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 10 })

local UpdateAutowalkTarget = function()
    local target
    local radius = Options.AutofarmRadius.Value
    radius = (radius == Options.AutofarmRadius.Max) and math.huge or radius
    local distance = radius
    local prioritizedDistance = distance
    for _, mob in next, Mobs:GetChildren() do
        if Options.IgnoreMobs.Value[mob.Name] then continue end
        if isDead(mob) then continue end
        if Toggles.UseWaypoint.Value and (mob.HumanoidRootPart.Position - waypoint.Position).Magnitude > radius then continue end

        local newDistance = (mob.HumanoidRootPart.Position - HumanoidRootPart.Position).Magnitude
        if Options.PrioritizeMobs.Value[mob.Name] then
            if newDistance < prioritizedDistance then
                prioritizedDistance = newDistance
                target = mob
            end
        elseif not (target and Options.PrioritizeMobs.Value[target.Name]) then
            if newDistance < distance then
                distance = newDistance
                target = mob
            end
        end
    end

    local waypoints = {}

    if target then
        local rootPart = target.HumanoidRootPart
        local targetPos = rootPart.CFrame.Position
        if rootPart:FindFirstChild('BodyVelocity') and rootPart.BodyVelocity.VectorVelocity.Magnitude > 0 then
            targetPos += rootPart.BodyVelocity.VectorVelocity.Unit
        end

        local horizontalOffset = Options.AutowalkHorizontalOffset.Value

        local myPosition = HumanoidRootPart.CFrame.Position

        if horizontalOffset == Options.AutowalkHorizontalOffset.Max then
            local targetSize = rootPart.Size
            local boundingRadius = math.max(targetSize.X, targetSize.Z) * 0.5 + 19
            local targetY, myY = targetPos.Y, myPosition.Y
            local verticalOffset = targetY > myY and targetY - myY or myY - targetY
            horizontalOffset = math.sqrt(boundingRadius ^ 2 - verticalOffset ^ 2)
        end

        if horizontalOffset > 0 then
            local difference = myPosition - targetPos
            difference -= Vector3.new(0, difference.Y, 0)
            if difference.Magnitude ~= 0 then
                targetPos += difference.Unit * horizontalOffset
            end
        end

        waypoints = { HumanoidRootPart.CFrame, { Position = targetPos, Action = Enum.PathWaypointAction.Jump } }

        if Toggles.Pathfind.Value then
            path:ComputeAsync(myPosition, targetPos)
            if path.Status == Enum.PathStatus.Success then
                waypoints = path:GetWaypoints()
            end
        end
    end

    return waypoints, target
end

Autowalk:AddToggle('Autowalk', { Text = 'Enabled' }):OnChanged(function()
    toggleLerp(Toggles.Autowalk)
    enableLinearVelocity(false)
    local waypoints = {}
    local nextWaypointIdx = 2
    local shouldRefreshTarget = true
    local target
    while Toggles.Autowalk.Value do
        RenderStepped:Wait()

        if Humanoid.Health == 0 then continue end

        if not (controls.D - controls.A == 0 and controls.S - controls.W == 0) then
            continue
        end

        if shouldRefreshTarget then
            shouldRefreshTarget = false
            task.spawn(function()
                waypoints, target = UpdateAutowalkTarget()
                nextWaypointIdx = 2
            end)
            task.delay(0.15, function()
                shouldRefreshTarget = true
            end)
        end

        if not target then
            if not Toggles.UseWaypoint.Value then continue end
        elseif target ~= waypoint and isDead(target) or Options.IgnoreMobs.Value[target.Name] then
            shouldRefreshTarget = true
            continue
        end

        local nextWaypoint = waypoints[nextWaypointIdx]
        if nextWaypoint then
            local waypointPositon = nextWaypoint.Position
            local myPosition = HumanoidRootPart.Position
            local difference = waypointPositon - myPosition
            local horizontalDifference = Vector3.new(difference.X, 0, difference.Z)
            if horizontalDifference.Magnitude > 0.1 then
                if nextWaypoint.Action == Enum.PathWaypointAction.Jump then
                    Humanoid.Jump = true
                end
                LocalPlayer:Move(horizontalDifference)
            else
                nextWaypointIdx += 1
            end
        end
    end
end)

Autowalk:AddToggle('Pathfind', { Text = 'Pathfind', Default = true })
Autowalk:AddSlider('AutowalkHorizontalOffset', {
    Text = 'Horizontal offset',
    Default = 30,
    Min = 0,
    Max = 30,
    Rounding = 1,
    Suffix = 'm',
    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return 'Auto' end
	end
})
Autowalk:AddLabel('Remaining settings in Autofarm')

local Killaura = Main:AddRightGroupbox('Killaura')

local getItemById = function(id)
    if not id or id == 0 then return end
    for _, item in next, Inventory:GetChildren() do
        if item.Value == id then
            return item
        end
    end
end

local getItemDamageOrDefense = (function()
    local maxUpgrades = {
        Common = 10,
        Uncommon = 10,
        Rare = 15,
        Legendary = 20,
        Tribute = 20,
        Burst = 25
    }

    local maxUpgradeMultipliers = {
        [10] = 0.4,
        [15] = 0.6,
        [20] = 1,
        [25] = 1.5
    }

    return function(item)
        local inDatabase = Items[item.Name]

        local Stats = inDatabase:FindFirstChild('Stats')
        if not Stats then return end

        local Stat = Stats:FindFirstChild('Damage') or Stats:FindFirstChild('Defense')
        if not Stat then return end

        local baseStat = Stat.Value

        local ScaleByLevel = inDatabase:FindFirstChild('ScaleByLevel')
        if ScaleByLevel then
            baseStat = baseStat * ScaleByLevel.Value * getLevel()
        end

        local Upgrade = item:FindFirstChild('Upgrade') and item.Upgrade.Value or 0
        if Upgrade == 0 then
            return baseStat
        end

        local Rarity = inDatabase.Rarity.Value

        local maxUpgrade = maxUpgrades[Rarity]

        local maxUpgradeAmount = 0.4

        if Stat.Name == 'Damage' then
            maxUpgradeAmount = maxUpgradeMultipliers[maxUpgrade]

            if Stats:FindFirstChild('DamageUpgrade') then
                maxUpgradeAmount = Stats.DamageUpgrade.Value or maxUpgradeAmount
            end
        end

        return math.floor(baseStat + (maxUpgrade and Upgrade / maxUpgrade * maxUpgradeAmount * baseStat or 0))
    end
end)()

KillauraSkill.Init = function(name, cost, cooldown, class, sword)
    local self = KillauraSkill
    self.Name = name
    self.Cost = cost or 0
    self.Cooldown = cooldown or 0
    self.Class = class
    self.Sword = sword
    self.OnCooldown = false
    self.Active = false
    -- self.LastHit = false
end

KillauraSkill.Init()

local rightSword = getItemById(Equip.Right.Value)
local leftSword = getItemById(Equip.Left.Value)

KillauraSkill.GetSword = function(class)
    local self = KillauraSkill
    if not class and (self.Sword and self.Sword.Parent) then
        return self.Sword
    end
    class = class or self.Class
    if rightSword and Items[rightSword.Name].Class.Value == class then
        self.Sword = rightSword
        return rightSword
    end
    for _, item in next, Inventory:GetChildren() do
        local inDatabase = Items[item.Name]
        if inDatabase.Type.Value == 'Weapon'
            and inDatabase.Class.Value == class
            and inDatabase.Level.Value <= getLevel()
        then
            self.Sword = item
            return item
        end
    end
end

-- local swordDamage = 0
-- local updateSwordDamage = function()
--     if leftSword then
--         swordDamage = math.floor(getItemDamageOrDefense(rightSword) * 0.6 + getItemDamageOrDefense(leftSword) * 0.4)
--     elseif rightSword then
--         swordDamage = getItemDamageOrDefense(rightSword)
--     else
--         swordDamage = 0
--     end
-- end

-- updateSwordDamage()

Equip.Right.Changed:Connect(function(id)
    rightSword = getItemById(id)
    -- updateSwordDamage()
end)

Equip.Left.Changed:Connect(function(id)
    leftSword = getItemById(id)
    -- updateSwordDamage()
end)

-- local getKillauraThreads = (function()
--     local skillMultipliers = {
--         ['Sweeping Strike'] = 3,
--         ['Leaping Slash'] = 3.3,
--         ['Summon Pistol'] = 4.35,
--         ['Meteor Shot'] = 3.1
--     }

--     local skillBaseDamages = {
--         ['Summon Pistol'] = 35000,
--         ['Meteor Shot'] = 55000
--     }

--     return function(entity)
--         if not entity.Health:FindFirstChild(LocalPlayer.Name) then
--             return 1
--         end

--         if Options.KillauraThreads.Value < Options.KillauraThreads.Max then
--             return Options.KillauraThreads.Value
--         end

--         -- if KillauraSkill.LastHit then
--         --     return 3
--         -- end

--         if entity:FindFirstChild('HitLives') then -- and (entity.HitLives.Value <= 3)
--             return entity.HitLives.Value
--         end

--         local damage = swordDamage

--         if KillauraSkill.Name and KillauraSkill.Active then
--             damage = swordDamage * skillMultipliers[KillauraSkill.Name]
--             damage = math.max(damage, skillBaseDamages[KillauraSkill.Name] or 0)
--         end

--         if damage == 0 then
--             return 0
--         end

--         if entity:FindFirstChild('MaxDamagePercent') then
--             local maxDamage = entity.Health.MaxValue * entity.MaxDamagePercent.Value / 100
--             damage = math.min(damage, maxDamage)
--         end

--         local hitsLeft = math.ceil(entity.Health.Value / damage)
--         -- if hitsLeft <= 3 then
--             return hitsLeft
--         -- end
--     end
-- end)()

local MiscSkill = {}

local skillDurations = {
    ["Sweeping Strike"] = 1.4,
    ["Downward Smash"] = 1,
    ["Leaping Slash"] = 1.8,
    ["Piercing Dash"] = 1,
    ["Beam Rush"] = 2.8,
    -- ["Reaper Frenzy"] = 4.2,
    -- ["Whirlwind Spin"] = 1,

    -- ["Infinity Slash"] = 1,
    ["Summon Pistol"] = 0.2,
    ["Meteor Shot"] = 1,

    ["Everfrost Strike"] = 1.5,

    ["Cursed Three Fold Slash"] = 3.3,
    ["Water Blast"] = 1.2,

    -- idk these durations + cant test bc dont have skills :(
    ["Spearitual Strike"] = 1,
}

KillauraSkill._use = function()
    if MiscSkill._onKillauraSkill then
        MiscSkill._onKillauraSkill()
    end
    local self = KillauraSkill
    Event:FireServer('Skills', { 'UseSkill', self.Name, { Direction = HumanoidRootPart.CFrame.lookVector } })
    self.OnCooldown = true
    self.Active = true
    local skillDuration = skillDurations[self.Name] or 0
    task.delay(skillDuration, function()
        -- self.LastHit = true
        -- task.wait(0.5)
        -- self.LastHit = false
        self.Active = false
        if Toggles.ResetOnLowStamina.Value and Stamina.Value < KillauraSkill.Cost then
            Humanoid.Health = 0
        end
        task.wait(self.Cooldown - skillDuration)
        self.OnCooldown = false
    end)
end

KillauraSkill.Use = function()
    if Humanoid.Health == 0 then return end

    local self = KillauraSkill
    if not self.Name then return end
    if self.OnCooldown then return end
    if self.Cost > Stamina.Value then return end

    if not self.Class then
        return self._use()
    end

    if not self.GetSword() then
        Library:Notify("Get a " .. self.Class:lower() .. " you can equip first")
        return Options.MainSkill:SetValue()
    end

    if self.Sword ~= rightSword then
        local rightSwordOld = rightSword
        local leftSwordOld = leftSword

        InvokeFunction('Equipment', { 'EquipWeapon', self.Sword, 'Right' })

        self._use()
        if rightSwordOld then
            local staminaOld = Stamina.Value
            awaitEventTimeout(Stamina.Changed, function(value)
                if staminaOld - value == self.Cost then
                    return true
                end
                staminaOld = value
            end, 0.1)
            task.wait(0.05)
            InvokeFunction('Equipment', { 'EquipWeapon', rightSwordOld, 'Right' })
            if leftSwordOld then
                InvokeFunction('Equipment', { 'EquipWeapon', leftSwordOld, 'Left' })
            end
        end
        return
    end

    if not leftSword then
        return self._use()
    end

    local leftSwordOld = leftSword
    InvokeFunction('Equipment', { 'Unequip', leftSwordOld })
    self._use()
    local staminaOld = Stamina.Value
    awaitEventTimeout(Stamina.Changed, function(value)
        if staminaOld - value == self.Cost then
            return true
        end
        staminaOld = value
    end, 0.1)
    InvokeFunction('Equipment', { 'EquipWeapon', leftSwordOld, 'Left' })
end

local dealDamage = (function()
    if RequiredServices then
        return RequiredServices.Combat.DealDamage
    end

    local RPCKey = Function:InvokeServer('RPCKey', {})
    return function(target, attackName)
        Event:FireServer('Combat', RPCKey, { 'Attack', target, attackName, '2' })
    end
end)()

local onCooldown = {}

local attack = function(target)
    if isDead(target) then return end

    if target.Entity.Health:FindFirstChild(LocalPlayer.Name) then -- Toggles.UseSkillPreemptively.Value or
        KillauraSkill.Use()
    end

    if isDead(target) then return end

    -- local threads = getKillauraThreads(target.Entity)

    -- for _ = 1, threads do
        dealDamage(target, KillauraSkill.Active and KillauraSkill.Name or nil)
    -- end

    onCooldown[target] = true
    task.delay(Options.KillauraDelay.Value, function()
        onCooldown[target] = nil
    end)

    return true
end

local stopSwingFunction
local swingFunction = (function()
    if not getgc then return end
    for _, func in next, getgc() do
        if type(func) == 'function'
            and debug.info(func, 'n') == 'Swing'
            and string.match(debug.info(func, 's'), 'Actions$')
        then
            stopSwingFunction = function() end
            return func
        end
    end
end)()

if RequiredServices and not swingFunction then
    swingFunction = RequiredServices.Actions.StartSwing
    stopSwingFunction = RequiredServices.Actions.StopSwing
end

Killaura:AddToggle('Killaura', { Text = 'Enabled' }):OnChanged(function()
    toggleSwingDamage(false)
    while Toggles.Killaura.Value do
        task.wait(0.01)

        if Humanoid.Health == 0 then continue end

        local attacked = 0

        for _, target in next, Mobs:GetChildren() do
            -- if attacked >= Options.KillauraMaxTargets.Value then
            --     break
            -- end
            if onCooldown[target] then continue end
            if isDead(target) then continue end
            local rootPart = target.HumanoidRootPart
            local targetPos = rootPart.Position + Vector3.new(
                0,
                (HumanoidRootPart.Size.Y - rootPart.Size.Y) * 0.5,
                0
            )
            if rootPart:FindFirstChild('BodyVelocity') and rootPart.BodyVelocity.VectorVelocity.Magnitude > 0 then
                targetPos += rootPart.BodyVelocity.VectorVelocity.Unit
            end
            local range = Options.KillauraRange.Value
            if range == Options.KillauraRange.Max then
                range = math.max(rootPart.Size.X, rootPart.Size.Z) * 0.5 + 20
            end
            if (targetPos - HumanoidRootPart.Position).Magnitude > range then
                continue
            end
            attack(target)
            attacked += 1
        end

        if Toggles.AttackPlayers.Value then
            for _, player in next, Players:GetPlayers() do
                -- if attacked >= Options.KillauraMaxTargets.Value then
                --     break
                -- end
                if player == LocalPlayer then continue end
                if Options.IgnorePlayers.Value[player] then continue end
                local target = player.Character
                if not target then continue end
                if onCooldown[target] then continue end
                if isDead(target) then continue end
                local rootPart = target.HumanoidRootPart
                local range = Options.KillauraRange.Value
                if range == Options.KillauraRange.Max then
                    range = math.max(rootPart.Size.X, rootPart.Size.Z) * 0.5 + 20
                end
                if (rootPart.Position - HumanoidRootPart.Position).Magnitude > range then
                    continue
                end
                attack(target)
                attacked += 1
            end
        end

        if Toggles.KillauraSwing and Toggles.KillauraSwing.Value and swingFunction then
            task.spawn(attacked > 0 and swingFunction or stopSwingFunction)
        end
    end
    toggleSwingDamage(true)
end)

if swingFunction then
    Killaura:AddToggle('KillauraSwing', { Text = 'Swing', Default = true })
end

Killaura:AddSlider('KillauraDelay', {
    Text = 'Delay',
    Default = 0.3,
    Min = 0,
    Max = 2,
    Rounding = 2,
    Suffix = 's',
    -- FormatDisplayValue = function(slider, value)
    --     if value < 0.3 then return `{value}s/{slider.Max}s (debounce!)` end
	-- end
})
-- Killaura:AddSlider('KillauraThreads', {
--     Text = 'Threads',
--     Default = 11,
--     Min = 1,
--     Max = 11,
--     Rounding = 0,
--     Suffix = ' attack(s)',
--     FormatDisplayValue = function(slider, value)
--         if value == slider.Max then return 'Auto' end
--         return `{value} attack(s)/10 attack(s)`
-- 	end
-- })
Killaura:AddSlider('KillauraRange', {
    Text = 'Range',
    Default = 120,
    Min = 0,
    Max = 200,
    Rounding = 0,
    Suffix = 'm',
    FormatDisplayValue = function(slider, value)
        if value == slider.Max then return 'Auto' end
	end
})
-- Killaura:AddSlider('KillauraMaxTargets', {
--     Text = 'Max targets',
--     Default = 1,
--     Min = 1,
--     Max = 100,
--     Rounding = 0,
--     Suffix = ''
-- })
Killaura:AddToggle('AttackPlayers', {Text = 'Attack players' })
Killaura:AddDropdown('IgnorePlayers', { Text = 'Ignore players', Values = {}, Multi = true, SpecialType = 'Player' })

Killaura:AddDropdown('MainSkill', { Text = 'Main skill', Default = 1, Values = {}, AllowNull = true })
:OnChanged(function(value)
    if not value then
        return KillauraSkill.Init()
    end

    local name = value:gsub(' [(].+$', '')
    local inDatabase = Skills[name]
    local class = inDatabase:FindFirstChild('Class') and inDatabase.Class.Value
    if class then
        class = class == 'SingleSword' and '1HSword' or class

        if not KillauraSkill.GetSword(class) then
            Library:Notify("Get a " .. class .. " you can equip first")
            return Options.MainSkill:SetValue()
        end
    end

    KillauraSkill.Init(
        name,
        inDatabase.Cost.Value,
        inDatabase.Cooldown.Value,
        class,
        KillauraSkill.Sword
    )
end)

do
    local mainSkillNames = {
        ["Sweeping Strike"] = "Sweeping Strike (x3, 1.4s)",
        ["Downward Smash"] = "Downward Smash (x2.75, 1s)",
        ["Leaping Slash"] = "Leaping Slash (x3.3, 1.8s)",
        ["Piercing Dash"] = "Piercing Dash (x3.2, 1s)",
        ["Beam Rush"] = "Beam Rush (x2.8, 2.8s)",
        -- ["Reaper Frenzy"] = "Reaper Frenzy (x1)",
        -- ["Whirlwind Spin"] = "Whirlwind Spin (x4)",

        -- ["Infinity Slash"] = "Infinity Slash (x5)",
        ["Summon Pistol"] = "Summon Pistol (x4.35, 0.2s)",
        ["Meteor Shot"] = "Meteor Shot (x3.1, 1s)",

        -- ["Eggsellent Shield"] = "Eggsellent Shield (x4) (15k base)",
        ["Everfrost Strike"] = "Everfrost Strike (x3.5) (10k base)",
        -- ["Realm Judgement"] = "Realm Judgement (x1.25) (10k base)",
        -- ["Realm Banishment"] = "Realm Banishment (x0) (25k base)",

        ["Spearitual Strike"] = "Spearitual Strike (x7) (40k base)",
        ["Cursed Three Fold Slash"] = "Cursed Three Fold Slash (x5.1)",
        ["Water Blast"] = "Water Blast (x4) (75k base)",
    }

    MySkills.ChildAdded:Connect(function(skill)
        local displayName = mainSkillNames[skill.Name]
        if not displayName then return end
        table.insert(Options.MainSkill.Values, displayName)
        Options.MainSkill:SetValues(Options.MainSkill.Values)
    end)

    for skillName, displayName in next, mainSkillNames do
        local SkillInDatabase = Skills:FindFirstChild(skillName)
        if SkillInDatabase:FindFirstChild("Unlock") and not MySkills:FindFirstChild(skillName) then
            continue
        end
        if SkillInDatabase:FindFirstChild("Level") and getLevel() < SkillInDatabase.Level.Value then
            continue
        end
        table.insert(Options.MainSkill.Values, displayName)
    end
    Options.MainSkill:SetValues(Options.MainSkill.Values)
end

-- Killaura:AddToggle('UseSkillPreemptively', { Text = 'Use skill preemptively' })

MiscSkill.Init = function(name, cost, cooldown)
    local self = MiscSkill
    self.Name = name
    self.Cost = cost or 0
    self.Cooldown = cooldown or 0
    self.OnCooldown = false
    for _, connection in next, self._connections or {} do
        connection:Disconnect()
    end
    self._connections = {}
    self._onKillauraSkill = nil
end

MiscSkill.Init()

MiscSkill._use = function()
    local self = MiscSkill
    Event:FireServer('Skills', { 'UseSkill', self.Name, { Direction = HumanoidRootPart.CFrame.lookVector } })
    self.OnCooldown = true
    task.delay(self.Cooldown, function()
        self.OnCooldown = false
    end)
end

Killaura:AddDropdown('MiscSkill', { Text = 'Misc skill', Values = {}, AllowNull = true })
:OnChanged(function(value)
    local self = MiscSkill

    if not value then
        return self.Init()
    end

    local name = value:gsub(' [(].+$', '')
    local inDatabase = Skills[name]

    self.Init(
        name,
        inDatabase.Cost.Value,
        inDatabase.Cooldown.Value
    )

    local func
    if name == 'Heal' or name == 'Mending Spirit' then
        func = function()
            if not Toggles.Killaura.Value then return end
            if Stamina.Value < self.Cost then return end
            if self.OnCooldown then return end
            if (Health.Value / Health.MaxValue) > 0.66 then return end
            self._use()
        end
    elseif name == 'Summon Tree' then
        func = function()
            if not Toggles.Killaura.Value then return end
            if Stamina.Value < self.Cost then return end
            if self.OnCooldown then return end
            if Stamina.Value > 66 then return end
            self._use()
        end
    elseif name == 'Cursed Enhancement' then
        func = function()
            if not Toggles.Killaura.Value then return end
            if Stamina.Value < self.Cost then return end
            if self.OnCooldown then return end
            self._use()
            awaitEventTimeout(
                Character:GetAttributeChangedSignal('CursedEnhancement'),
                function()
                    return Character:GetAttribute('CursedEnhancement')
                end,
                0.1
            )
        end
    end
    self._connections.health = Health.Changed:Connect(func)
    self._connections.stamina = Stamina.Changed:Connect(func)
end)

do
    local miscSkillNames = {
        ["Cursed Enhancement"] = "Cursed Enhancement (x2.5)",
        ["Heal"] = "Heal (30%)",
        ["Mending Spirit"] = "Mending Spirit (4%/s)",
        ["Summon Tree"] = "Summon Tree (6%/s)",
    }

    MySkills.ChildAdded:Connect(function(skill)
        local displayName = miscSkillNames[skill.Name]
        if not displayName then return end
        table.insert(Options.MiscSkill.Values, displayName)
        Options.MiscSkill:SetValues(Options.MiscSkill.Values)
    end)

    for skillName, displayName in next, miscSkillNames do
        local SkillInDatabase = Skills:FindFirstChild(skillName)
        if SkillInDatabase:FindFirstChild("Unlock") and not MySkills:FindFirstChild(skillName) then
            continue
        end
        if SkillInDatabase:FindFirstChild("Level") and getLevel() < SkillInDatabase.Level.Value then
            continue
        end
        table.insert(Options.MiscSkill.Values, displayName)
    end
    Options.MiscSkill:SetValues(Options.MiscSkill.Values)
end

local AdditionalCheats = Main:AddRightGroupbox('Additional cheats')

if RequiredServices then
    local SetSprintingOld = RequiredServices.Actions.SetSprinting
    RequiredServices.Actions.SetSprinting = function(enabled)
        if not Toggles.NoSprintAndRollCost.Value then
            SetSprintingOld(enabled)
            enabled = Humanoid.WalkSpeed ~= Character:GetAttribute('Walkspeed')
        end

        Humanoid.WalkSpeed = enabled and Options.SprintSpeed.Value or 20

        if Toggles.NoSprintAndRollCost.Value then
            RequiredServices.Graphics.DoEffect('Sprint Trail', { Enabled = enabled, Character = Character })
            Event:FireServer('Actions', { 'Sprint', enabled and 'Enabled' or 'Disabled' })
        end
    end

    local rollSkillHandler = RequiredServices.Skills.skillHandlers.Roll
    local rollCost = Skills.Roll.Cost.Value

    AdditionalCheats:AddToggle('NoSprintAndRollCost', { Text = 'No sprint & roll cost' })
    :OnChanged(function(value)
        debug.setconstant(rollSkillHandler, 6, value and '' or 'UseSkill')
        Skills.Roll.Cost.Value = value and 0 or rollCost
    end)

    AdditionalCheats:AddSlider('SprintSpeed', {
        Text = 'Sprint speed',
        Default = 27,
        Min = 27,
        Max = 100,
        Rounding = 0,
        Suffix = 'mps',
        FormatDisplayValue = function(slider, value)
            if value == slider.Min then return 'Default' end
        end
    })
else
    UserInputService.InputEnded:Connect(function(key, gameProcessed)
        if gameProcessed or key.KeyCode.Name ~= Profile.Settings.SprintKey.Value then return end
        Humanoid.WalkSpeed = Options.WalkSpeed.Value
    end)

    AdditionalCheats:AddSlider('WalkSpeed', { Text = 'Walk speed', Default = 20, Min = 20, Max = 100, Rounding = 0, Suffix = 'mps' })
    :OnChanged(function(value)
        Humanoid.WalkSpeed = value
    end)
end

local godmodeActive = false
local godmodeForceField
getgenv().KujosGodmodeVersion = (getgenv().KujosGodmodeVersion or 0) + 1
local godmodeVersion = getgenv().KujosGodmodeVersion

local setGodmodeDamageBlock = function(enabled)
    if not RequiredServices then return end
    local enemySkills = RequiredServices.EnemySkills
    local base = enemySkills and enemySkills.Base
    if not base then return end

    local shared = getgenv()
    if shared.KujosOriginalDamageLocalPlayer then
        base.DamageLocalPlayer = shared.KujosOriginalDamageLocalPlayer
    else
        shared.KujosOriginalDamageLocalPlayer = base.DamageLocalPlayer
    end
    if not enabled then return end

    base.DamageLocalPlayer = function(...)
        if godmodeActive then return end
        return shared.KujosOriginalDamageLocalPlayer(...)
    end
end
setGodmodeDamageBlock(false)

AdditionalCheats:AddToggle('Godmode', { Text = 'Godmode (health lock)' }):OnChanged(function(value)
    godmodeActive = value
    setGodmodeDamageBlock(value)
    if not value then
        if godmodeForceField then godmodeForceField:Destroy() end
        godmodeForceField = nil
        pcall(function()
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            Humanoid.BreakJointsOnDeath = true
            Humanoid.RequiresNeck = true
        end)
        return
    end

    task.spawn(function()
        while godmodeActive and godmodeVersion == getgenv().KujosGodmodeVersion do
            pcall(function()
                if Health.Value < Health.MaxValue then Health.Value = Health.MaxValue end
                if Humanoid.Health < Humanoid.MaxHealth then Humanoid.Health = Humanoid.MaxHealth end
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                Humanoid.BreakJointsOnDeath = false
                Humanoid.RequiresNeck = false
            end)
            pcall(function()
                godmodeForceField = Character:FindFirstChildWhichIsA('ForceField')
                if not godmodeForceField then
                    godmodeForceField = Instance.new('ForceField')
                    godmodeForceField.Name = 'KujosGodmode'
                end
                godmodeForceField.Visible = false
                godmodeForceField.Parent = Character
            end)
            RunService.Heartbeat:Wait()
        end
    end)
end)

AdditionalCheats:AddToggle('Fly', { Text = 'Fly' }):OnChanged(function()
    toggleLerp(Toggles.Fly)
    enableLinearVelocity(Toggles.Fly.Value)
    while Toggles.Fly.Value do
        local deltaTime = task.wait()
        if not (controls.D - controls.A == 0 and controls.S - controls.W == 0) then
            local flySpeed = 80 -- math.max(Humanoid.WalkSpeed, 60)
            local targetPos = Camera.CFrame.Rotation
                * Vector3.new(controls.D - controls.A, 0, controls.S - controls.W)
                * flySpeed * deltaTime
            HumanoidRootPart.CFrame += targetPos
                * math.clamp(deltaTime * flySpeed / targetPos.Magnitude, 0, 1)
            continue
        end
    end
end)

AdditionalCheats:AddToggle('Noclip', { Text = 'Noclip' }):OnChanged(function()
    toggleNoclip(Toggles.Noclip)
end)

AdditionalCheats:AddToggle('ClickTeleport', { Text = 'Click teleport' }):OnChanged((function()
    local mouse = LocalPlayer:GetMouse()
    local Button1DownConnection
    local teleporting = false
    local onButton1Down = function()
        if not Toggles.ClickTeleport.Value then return end
        if teleporting then return end
        teleporting = true
        HumanoidRootPart.CFrame = HumanoidRootPart.CFrame.Rotation + mouse.Hit.Position + Vector3.new(0, 3, 0)
        teleporting = false
    end
    return function(value)
        toggleLerp(Toggles.ClickTeleport)
        enableLinearVelocity(false)
        if value then
            if Button1DownConnection then return end
            Button1DownConnection = mouse.Button1Down:Connect(onButton1Down)
        elseif Button1DownConnection then
            Button1DownConnection:Disconnect()
            Button1DownConnection = nil
        end
    end
end)())

local mapTeleports = {}

AdditionalCheats:AddDropdown('MapTeleports', { Text = 'Map teleports', Values = { 'Spawn' }, AllowNull = true })
:OnChanged(function(value)
    if not value then return end
    Options.MapTeleports:SetValue()

    local disabledToggle = toggleLerp()

    if value == 'Spawn' then
        Event:FireServer('Checkpoints', { 'TeleportToSpawn' })
    elseif firetouchinterest then
        firetouchinterest(HumanoidRootPart, mapTeleports[value], 0)
        firetouchinterest(HumanoidRootPart, mapTeleports[value], 1)
    end

    if disabledToggle then
        task.wait()
        awaitEventTimeout(HumanoidRootPart:GetPropertyChangedSignal('CFrame'), function()
            return true
        end, 0.5)
        disabledToggle:SetValue(true)
    end
end)

local mobSpawns = {}
local mobSpawnLabels = {}
do
    local index = 1
    for _, instance in next, workspace:GetChildren() do
        if not instance.Name:find("ASpawn") then
            continue
        end
        mobSpawns[instance.Name] = instance.WorldPivot
        mobSpawnLabels[index] = instance.Name
        index += 1
    end
end


AdditionalCheats:AddDropdown('MapMobSpawns', { Text = 'Map mob spawns', Values = mobSpawnLabels, AllowNull = true })
:OnChanged(function(value)
    if not value then return end
    Options.MapMobSpawns:SetValue()

    local disabledToggle = toggleLerp()

    HumanoidRootPart.CFrame = mobSpawns[value]

    if disabledToggle then
        disabledToggle:SetValue(true)
    end
end)

task.spawn(function()
    local mapTeleportLabels = ({
        [542351431] = { -- floor 1
            Boss = Vector3.new(-2942.51099, -125.638321, 336.995087),
            Portal = Vector3.new(-2940.8562, -207.597794, 982.687012),
            Miniboss = Vector3.new(139.343933, 225.040985, -132.926147)
        },
        [548231754] = { -- floor 2
            Boss = Vector3.new(-2452.30371, 411.394135, -8925.62598),
            Portal = Vector3.new(-2181.09204, 466.482727, -8955.31055)
        },
        [555980327] = { -- floor 3
            Boss = Vector3.new(448.331146, 4279.3374, -385.050385),
            Portal = Vector3.new(-381.196564, 4184.99902, -327.238312)
        },
        [572487908] = { -- floor 4
            Boss = Vector3.new(-2318.12964, 2280.41992, -514.067749),
            Portal = Vector3.new(-2319.54028, 2091.30078, -106.37648),
            Miniboss = Vector3.new(-1361.35596, 5173.21387, -390.738007)
        },
        [580239979] = { -- floor 5
            Boss = Vector3.new(2189.17822, 1308.125, -121.071182),
            Portal = Vector3.new(2188.29614, 1255.37036, -407.864594)
        },
        [582198062] = { -- floor 7
            Boss = Vector3.new(3347.78955, 800.043884, -804.310425),
            Portal = Vector3.new(3336.35645, 747.824036, -614.307983)
        },
        [548878321] = { -- floor 8
            Boss = Vector3.new(1848.35413, 4110.43945, 7723.38623),
            Portal = Vector3.new(1665.46252, 4094.20312, 7722.29443),
            Miniboss = Vector3.new(-811.7854, 3179.59814, -949.255676)
        },
        [573267292] = { -- floor 9
            Boss = Vector3.new(12241.4648, 461.776215, -3655.09009),
            Portal = Vector3.new(12357.0059, 439.948914, -3470.23218),
            Miniboss = Vector3.new(-255.197311, 3077.04272, -4604.19238),
            ['Second miniboss'] = Vector3.new(1973.94238, 2986.00952, -4486.8125)
        },
        [2659143505] = { -- floor 10
            Boss = Vector3.new(45.494194, 1003.77246, 25432.9902),
            Portal = Vector3.new(110.383698, 940.75531, 24890.9922),
            Miniboss = Vector3.new(-894.185791, 467.646698, 6505.85254)
        },
        [5287433115] = { -- floor 11
            Boss = Vector3.new(4916.49414, 2312.97021, 7762.28955),
            Portal = Vector3.new(5224.18994, 2602.94019, 6438.44678),
            Miniboss = Vector3.new(4801.12695, 1646.30347, 2083.19116),
            ['Za, the Eldest'] = Vector3.new(4001.55908, 421.515015, -3794.19727),
            ['Wa, the Curious'] = Vector3.new(4821.5874, 3226.32788, 5868.81787),
            ['Duality Reaper  '] = Vector3.new(4763.06934, 501.713593, -4344.83838),
            ['Neon chest       '] = Vector3.new(5204.35449, 2294.14502, 5778.00195)
        },
        [6144637080] = { -- floor 12
            ['Suspended Unborn'] = Vector3.new(-5324.62305, 427.934784, 3754.23682),
            ['Limor the Devourer'] = Vector3.new(-1093.02625, -169.141785, 7769.1875),
            ['Radioactive Experiment'] = Vector3.new(-4643.86816, 425.090515, 3782.8252)
        }
    })[game.PlaceId] or {}

    local unstreamedMapTeleports = ({
        [555980327] = { -- floor 3
            Vector3.new(-381, 4185, -327), Vector3.new(448, 4279, -385), Vector3.new(-375, 3938, 502), Vector3.new(1180, 6738, 1675)
        },
        [582198062] = { -- floor 7
            Vector3.new(3336, 748, -614), Vector3.new(3348, 800, -804), Vector3.new(1219, 1084, -274), Vector3.new(1905, 729, -327)
        },
        [5287433115] = { -- floor 11
            Vector3.new(5087, 217, 298), Vector3.new(5144, 1035, 298), Vector3.new(4510, 419, -2418), Vector3.new(3457, 465, -3474), Vector3.new(4632, 155, 950),
            Vector3.new(4629, 138, 1008), Vector3.new(5445, 2587, 6324), Vector3.new(5226, 2356, 6451), Vector3.new(5134, 1630, 2501), Vector3.new(5151, 1953, 4508),
            Vector3.new(5505, 1000, -5552), Vector3.new(4247, 507, -4774), Vector3.new(4977, 118, 1495), Vector3.new(5138, 416, 1676), Vector3.new(10827, 1565, -2375),
            Vector3.new(3633, 1767, 2662), Vector3.new(4208, 369, 939), Vector3.new(1029, 13, 686), Vector3.new(4835, 2543, 5275), Vector3.new(5204, 2294, 5778),
            Vector3.new(6054, 182, 965), Vector3.new(5354, 1001, -5465), Vector3.new(4626, 119, 960), Vector3.new(4617, 138, 1008), Vector3.new(521, 123, 346),
            Vector3.new(1034, 9, -345), Vector3.new(4801, 1646, 2083), Vector3.new(4846, 1640, 2091), Vector3.new(5182, 200, 1227), Vector3.new(5075, 127, 1287),
            Vector3.new(5174, 2035, 5702), Vector3.new(5205, 2259, 5684), Vector3.new(4684, 220, 215), Vector3.new(4476, 1245, -26), Vector3.new(3469, 405, -3555),
            Vector3.new(11911, 1572, -2100), Vector3.new(720, 139, 109), Vector3.new(3194, 1764, 647), Vector3.new(4642, 2337, 5969), Vector3.new(5161, 3230, 6034),
            Vector3.new(5208, 2290, 6370), Vector3.new(4916, 2400, 7751), Vector3.new(4655, 405, -3199), Vector3.new(4690, 462, -3423), Vector3.new(5209, 2350, 5915),
            Vector3.new(5334, 3231, 5589), Vector3.new(5225, 2602, 6434), Vector3.new(4916, 2310, 7764), Vector3.new(5224, 2603, 6438), Vector3.new(4916, 2313, 7762),
            Vector3.new(5542, 1001, -5465), Vector3.new(4565, 405, -2917), Vector3.new(4563, 405, -2621), Vector3.new(4528, 405, -2396), Vector3.new(4982, 2587, 6321),
            Vector3.new(5215, 2356, 6451), Vector3.new(4763, 502, -4345), Vector3.new(5900, 853, -4256), Vector3.new(4822, 3226, 5869), Vector3.new(5292, 3224, 6044),
            Vector3.new(5055, 3224, 5706), Vector3.new(5389, 3224, 5774), Vector3.new(4002, 422, -3794), Vector3.new(2094, 939, -6307)
        },
        [6144637080] = { -- floor 12
            Vector3.new(-182, 178, 6148), Vector3.new(-939, -171, 6885), Vector3.new(-714, 143, 4961), Vector3.new(-418, 183, 5650), Vector3.new(-1093, -169, 7769),
            Vector3.new(-301, -319, 7953), Vector3.new(-2290, 242, 3090), Vector3.new(-3163, 221, 3284), Vector3.new(-4268, 217, 3785), Vector3.new(-4644, 425, 3783),
            Vector3.new(-2446, 49, 4145), Vector3.new(-5325, 428, 3754), Vector3.new(-404, 198, 5562), Vector3.new(-419, 177, 5648)
        }
    })[game.PlaceId] or {}

    for _, position in next, unstreamedMapTeleports do
        LocalPlayer:RequestStreamAroundAsync(position)
    end

    local teleportSystems = {}
    for _, instance in next, workspace:GetChildren() do
        if instance.Name ~= 'TeleportSystem' then continue end
        table.insert(teleportSystems, {})
        for _, part in next, instance:GetChildren() do
            if part.Name ~= 'Part' then continue end
            table.insert(teleportSystems[#teleportSystems], part)
            local locationName = #mapTeleports + 1
            for name, position in next, mapTeleportLabels do
                if part.CFrame.Position ~= position then continue end
                locationName = name
                break
            end
            mapTeleports[locationName] = part
            table.insert(Options.MapTeleports.Values, locationName)
        end
    end

    if game.PlaceId == 566212942 then -- floor 6
        mapTeleports['Undershroud'] = workspace:WaitForChild('Portal'):WaitForChild('TouchPart')
        table.insert(Options.MapTeleports.Values, 'Undershroud')
    elseif game.PlaceId == 6144637080 then -- floor 12
        LocalPlayer:RequestStreamAroundAsync(Vector3.new(-2415.14258, 128.760483, 6343.8584))
        mapTeleports['Atheon'] = workspace:WaitForChild('AtheonPortal')
        table.insert(Options.MapTeleports.Values, 'Atheon')
    end

    table.sort(Options.MapTeleports.Values, function(a, b)
        if type(a) == 'string' then
            if type(b) == 'string' then
                return #a < #b
            else
                return true
            end
        elseif type(b) == 'number' then
            return a < b
        end
    end)

    Options.MapTeleports:SetValues(Options.MapTeleports.Values)
end)

-- local proximityPromptIndex = 0
-- local proximityPrompts = {}
-- local proximityPromptNames = {}
-- for _, proximityPrompt in next, game:GetDescendants() do
--     if proximityPrompt.ClassName ~= 'ProximityPrompt' then continue end
--     proximityPromptIndex += 1
--     local name = `{proximityPrompt.Parent.Parent.Name} {proximityPromptIndex}`
--     proximityPrompts[name] = proximityPrompt
--     table.insert(proximityPromptNames, name)
-- end

-- AdditionalCheats:AddDropdown('FireProximityPrompts', {
--     Text = 'Fire proximityprompts',
--     Values = proximityPromptNames,
--     AllowNull = true
-- }):OnChanged(function(proximityPromptName)
--     if not proximityPromptName then return end
--     Options.FireProximityPrompts:SetValue()

--     local proximityPrompt = proximityPrompts[proximityPromptName]
--     if proximityPrompt.Parent and proximityPrompt.Parent.Parent then
--         HumanoidRootPart.CFrame = proximityPrompt.Parent.Parent.CFrame
--         fireproximityprompt(proximityPrompt)
--     end
-- end)

local Miscs = Main:AddLeftTabbox()

local Misc1 = Miscs:AddTab('Misc')

local AnimPackNames = {}
for _, AnimPack in next, game:GetService('StarterPlayer').StarterCharacterScripts.Animate.Packs:GetChildren() do
    table.insert(AnimPackNames, AnimPack.Name)
end

local getCurrentAnimSetting = function()
    if leftSword then return 'DualWield' end
    if not rightSword then return 'Unarmed' end
    local SwordClass = Items[rightSword.Name].Class.Value
    return SwordClass == '1HSword' and 'SingleSword' or SwordClass
end

local animPackAnimSettings = {
    Berserker = '2HSword',
    Ninja = 'Katana',
    Noble = 'SingleSword',
    Vigilante = 'DualWield',
    SwissSabre = 'Rapier',
    Swiftstrike = 'Spear',
    Reaper = 'Scythe'
}

local unownedAnimPacks = {}
for animPackName, swordClass in next, animPackAnimSettings do
    if Gamepasses:FindFirstChild(animPackName) then continue end
    local animPack = Instance.new('StringValue')
    animPack.Name = animPackName
    animPack.Value = swordClass
    unownedAnimPacks[animPackName] = animPack
end

Misc1:AddDropdown('ChangeAnimationPack', {
    Text = 'Change animation pack',
    Values = AnimPackNames,
    AllowNull = true
}):OnChanged(function(animPackName)
    if not animPackName then return end
    Options.ChangeAnimationPack:SetValue()
    local swordClass = getCurrentAnimSetting()
    local animSetting = Profile.AnimSettings[swordClass]
    animSetting.Value = animSetting.Value == animPackName and '' or animPackName
end)

Misc1:AddToggle('UnlockAllAnimations', { Text = 'Unlock all animations' }):OnChanged(function(value)
    for _, animPack in next, unownedAnimPacks do
        animPack.Parent = value and Gamepasses or nil
    end
end)

PlayerUI.MainFrame.TabFrames.Settings.Attachments.AnimPacks.ChildAdded:Connect(function(entry)
    entry.Activated:Connect(function()
        local animPackName = (function()
            for _, item in next, Database.CashShop:GetChildren() do
                if item.Icon.Texture ~= entry.Frame.Icon.Image then continue end
                return item.Name:gsub(' Animation Pack', ''):gsub(' ', '')
            end
        end)()
        if not unownedAnimPacks[animPackName] then return end
        local swordClass = animPackAnimSettings[animPackName]
        local animSetting = Profile.AnimSettings[swordClass]
        animSetting.Value = animSetting.Value == animPackName and '' or animPackName
    end)
end)

local chatSize = Chat.Size
local chatSizeStretched = UDim2.fromScale(Chat.Size.X.Scale, Chat.Size.Y.Scale * 2)
Misc1:AddToggle('StretchChat', { Text = 'Stretch chat' }):OnChanged(function(value)
    Chat.Size = value and chatSizeStretched or chatSize
end)

Camera:GetPropertyChangedSignal('ViewportSize'):Connect(function()
    if not Toggles.StretchChat.Value then return end
    Chat.Size = UDim2.new(0, 600, 0, Camera.ViewportSize.Y - 177)
end)

local defaultCameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance

Misc1:AddToggle('InfiniteZoomDistance', { Text = 'Infinite zoom distance' })
:OnChanged(function(value)
    LocalPlayer.CameraMaxZoomDistance = value and math.huge or defaultCameraMaxZoomDistance
    LocalPlayer.DevCameraOcclusionMode = value and 1 or 0
end)

Misc1:AddDropdown('PerformanceBoosters', {
    Text = 'Performance boosters',
    Values = {
        'No damage text',
        'No damage particles',
        'Delete dead mobs',
        'No vel obtained in chat',
        'Disable rendering',
        'Limit FPS'
    },
    Multi = true,
    AllowNull = true
}):OnChanged(function(values)
    RunService:Set3dRenderingEnabled(not values['Disable rendering'])
    if setfpscap then
        local fpsCap = UserSettings():GetService('UserGameSettings').FramerateCap
        if fpsCap <= 0 then fpsCap = 240 end
        setfpscap(values['Limit FPS'] and 15 or fpsCap)
    end
end)

workspace:WaitForChild('HitEffects').ChildAdded:Connect(function(hitPart)
    if not Options.PerformanceBoosters.Value['No damage particles'] then return end
    task.wait()
    hitPart:Destroy()
end)

if RequiredServices then
    local GraphicsServerEventOld = RequiredServices.Graphics.ServerEvent
    RequiredServices.Graphics.ServerEvent = function(...)
        local args = {...}
        if args[1][1] == 'Damage Text' then
            if Options.PerformanceBoosters.Value['No damage text'] then return end
        elseif args[1][1] == 'KillFade' then
            if Options.PerformanceBoosters.Value['Delete dead mobs'] then
                return args[1][2]:Destroy()
            end
        end
        return GraphicsServerEventOld(...)
    end

    local UIServerEventOld = RequiredServices.UI.ServerEvent
    RequiredServices.UI.ServerEvent = function(...)
        local args = {...}
        if args[1][2] == 'VelObtained' then
            if Options.PerformanceBoosters.Value['No vel obtained in chat'] then return end
        end
        return UIServerEventOld(...)
    end
else
    workspace.ChildAdded:Connect(function(part)
        if not Options.PerformanceBoosters.Value['Damage Text'] then return end
        if part:IsA('Part') then return end
        if not part:WaitForChild('DamageText', 1) then return end
        part:Destroy()
    end)

    Chat.ScrollContent.ChildAdded:Connect(function(frame)
        if not Options.PerformanceBoosters.Value['No vel obtained in chat'] then return end
        if frame.Name ~= 'ChatVelTemplate' then return end
        frame.Visible = false
        frame.Size = UDim2.fromOffset(0, -5)
        frame:GetPropertyChangedSignal('Position'):Wait()
        frame:Destroy()
    end)
end

local Misc2 = Miscs:AddTab('More misc')

local equipBestWeapon = function()
    if not Toggles.EquipBestWeapon.Value then return end
    if rightSword and Items[rightSword.Name].Level.Value > getLevel() then return end

    local highestDamage = 0
    local bestKatana = false
    local highestStamina = 0
    local bestWeapon

    for _, item in next, Inventory:GetChildren() do
        local inDatabase = Items[item.Name]
        local level = inDatabase:FindFirstChild('Level') and inDatabase.Level.Value or 0
        if level > getLevel() then continue end
        local itemType = inDatabase.Type.Value
        if itemType ~= 'Weapon' then continue end
        local damage = getItemDamageOrDefense(item)
        local isKatana = inDatabase.Class.Value == 'Katana'
        local stamina = inDatabase:FindFirstChild('Buffs')
            and inDatabase.Buffs:FindFirstChild('StaminaRegeneration')
            and inDatabase.Buffs.StaminaRegeneration.Value
            or 0
        if (
			damage > highestDamage or (
                damage == highestDamage and isKatana and (
                    not bestKatana or stamina > highestStamina
                )
            )
        ) then
            highestDamage = damage
            bestKatana = isKatana
            highestStamina = stamina
            bestWeapon = item
        end
    end

    if bestWeapon and Equip.Right.Value ~= bestWeapon.Value then
        InvokeFunction('Equipment', { 'EquipWeapon', bestWeapon, 'Right' })
    end
end

local equipBestArmor = function()
    if not Toggles.EquipBestArmor.Value then return end
    local armor = getItemById(Equip.Clothing.Value)
    if armor and Items[armor.Name].Level.Value > getLevel() then return end

    local highestDefense = 0
    local highestStamina = 0
    local bestArmor

    for _, item in next, Inventory:GetChildren() do
        local inDatabase = Items[item.Name]
        local level = inDatabase:FindFirstChild('Level') and inDatabase.Level.Value or 0
        if level > getLevel() then continue end
        local itemType = inDatabase.Type.Value
        if itemType ~= 'Clothing' then continue end
        local defense = getItemDamageOrDefense(item)
        local stamina = inDatabase:FindFirstChild('Buffs')
            and inDatabase.Buffs:FindFirstChild('StaminaRegeneration')
            and inDatabase.Buffs.StaminaRegeneration.Value
            or 0
        if defense > highestDefense or (
            defense == highestDefense and stamina > highestStamina
        ) then
            highestDefense = defense
            highestStamina = stamina
            bestArmor = item
        end
    end

    if bestArmor and Equip.Clothing.Value ~= bestArmor.Value then
        InvokeFunction('Equipment', { 'Wear', bestArmor })
    end
end

local equipBestAccessory = function()
    if not Toggles.EquipBestAccessory.Value then return end

    local highestStamina = 0
    local highestDefense = 0
    local highestHealth = 0
    local bestAccessory

    for _, item in next, Inventory:GetChildren() do
        local inDatabase = Items[item.Name]
        local level = inDatabase:FindFirstChild('Level') and inDatabase.Level.Value or 0
        if level > getLevel() then continue end
        local itemType = inDatabase.Type.Value
        if itemType ~= 'Accessory' then continue end
        local Buffs = inDatabase:FindFirstChild('Buffs')
        if not Buffs then continue end
        local stamina = Buffs:FindFirstChild('StaminaRegeneration')
            and Buffs.StaminaRegeneration.Value
            or 0
        local health = Buffs:FindFirstChild('HealthRegeneration')
            and Buffs.HealthRegeneration.Value
            or 0
        local defense = inDatabase:FindFirstChild('Stats')
            and inDatabase.Stats:FindFirstChild('Defense')
            and inDatabase.Stats.Defense.Value
            or 0
        if stamina > highestStamina or (
            stamina == highestStamina and (
                defense > highestDefense or (
                    defense == highestDefense and health > highestHealth
                )
            )
        ) then
            highestStamina = stamina
            highestDefense = defense
            highestHealth = health
            bestAccessory = item
        end
    end

    if not bestAccessory then return end

    local accessory1 = Equip:FindFirstChild('Accessory1') and Equip.Accessory1.Value or 0
    local accessory2 = Equip:FindFirstChild('Accessory2') and Equip.Accessory2.Value or 0
    if accessory1 ~= bestAccessory.Value or accessory2 ~= bestAccessory.Value then
        InvokeFunction('Equipment', { 'Wear', bestAccessory })
        if accessory2 ~= 0 then
            InvokeFunction('Equipment', { 'Unequip', accessory2 })
        end
        InvokeFunction('Equipment', { 'Wear', bestAccessory })
    end
end

Misc2:AddToggle('EquipBestWeapon', { Text = 'Equip best weapon' }):OnChanged(equipBestWeapon)
Misc2:AddToggle('EquipBestArmor', { Text = 'Equip best armor' }):OnChanged(equipBestArmor)
Misc2:AddToggle('EquipBestAccessory', { Text = 'Equip best accessory' }):OnChanged(equipBestAccessory)
Inventory.ChildAdded:Connect(equipBestWeapon)
Level.Changed:Connect(equipBestWeapon)

Misc2:AddToggle('ReturnOnDeath', { Text = 'Return on death' })
Misc2:AddToggle('ResetOnLowStamina', { Text = 'Reset on low stamina' })

Misc2:AddToggle('AutoJoinNewFloor', { Text = 'Auto join new floor' })
Profile.Locations.ChildAdded:Connect(function(location)
    if not Toggles.AutoJoinNewFloor.Value then
        return
    end

    while true do
        local success, response = pcall(Function.InvokeServer, Function, 'Teleport', {
            'Teleport',
            tonumber(location.Name)
        })
        -- print(response)
        if not success then
        elseif not response or response == 'Already teleporting...' then
            local teleporting = Profile:WaitForChild('TELEPORTING', 1)
            teleporting = teleporting and teleporting.Destroying:Wait()
            break
        elseif response == 'You must be on a teleport pad to teleport!' then
            if Profile:FindFirstChild('Checkpoint') then
                Event:FireServer('Checkpoints', { 'TeleportToSpawn' })
            else
                Humanoid.Health = 0
            end
        else
            break
        end
        task.wait(0.3)
    end
end)

-- if setfflag
--     and pcall(setfflag, "NextGenReplicatorEnabledWrite4", "True")
--     and pcall(setfflag, "NextGenReplicatorEnabledWrite4", "False")
-- then
--     Misc2:AddToggle('Desync', { Text = 'Desync' }):OnChanged(function(value)
--         desyncChanged = true
--         setfflag("NextGenReplicatorEnabledWrite4", value and "True" or "False")
--         task.wait(0.1)
--         Humanoid.Health = 0
--     end)
-- end

local Misc = Window:AddTab('Misc', 'shuffle')

local ItemsBox = Misc:AddLeftGroupbox('Items')

if RequiredServices then
    local UIModule = RequiredServices.UI
    ItemsBox:AddButton({ Text = 'Open upgrade', Func = UIModule.openUpgrade })
    ItemsBox:AddButton({ Text = 'Open dismantle', Func = UIModule.openDismantle })
    ItemsBox:AddButton({ Text = 'Open forge', Func = UIModule.openCrystalForge })
end

local unboxableItems = {}
local unboxableItemNames = {}

local function addUnboxable(item, dontRefreshDropdown)
    if not unboxableItems[item.Name] and Items[item.Name]:FindFirstChild('Unboxable') then
        unboxableItems[item.Name] = item
        table.insert(unboxableItemNames, item.Name)
        if not dontRefreshDropdown then
            Options.UseItem:SetValues(Options.UseItem.Values)
        end
    end
end

for _, item in next, Inventory:GetChildren() do
    addUnboxable(item, true)
end

Inventory.ChildAdded:Connect(addUnboxable)
Inventory.ChildRemoved:Connect(function(item)
    if unboxableItems[item.Name] then
        unboxableItems[item.Name] = nil
        table.remove(unboxableItemNames, table.find(unboxableItemNames, item.Name))
        Options.UseItem:SetValues(Options.UseItem.Values)
    end
end)

ItemsBox:AddDropdown('UseItem', { Text = 'Use item(s)', Values = unboxableItemNames, AllowNull = true })
:OnChanged(function(itemName)
    if not itemName then return end
    Options.UseItem:SetValue()

    local item = unboxableItems[itemName]
    if not item then return end

    Function:InvokeServer('Equipment', { 'UseItem', item, 1 })
end)

do
    local connection
    ItemsBox:AddToggle("FreeCommonCrystals", { Text = "Free common crystals" })
    :OnChanged(function(value)
        if not value then
            if connection then
                connection:Disconnect()
            end
            return
        end

        for _, item in next, Inventory:GetChildren() do
            if item.Name == "Blue Novice Armor" then
                noviceArmor = item
                break
            elseif item.Name:find(" Novice Armor") then
                noviceArmor = item
            end
        end

        if not noviceArmor then
            Library:Notify("Get a novice armor first")
            return
        end

        InvokeFunction("Equipment", { "Wear", noviceArmor })
        Event:FireServer(
            "Equipment", {
                "Dismantle",
                { noviceArmor }
            }
        )
        Humanoid.Health = 0

        connection = Inventory.ChildAdded:Connect(function(item)
            if item.Name == "Blue Novice Armor" then
                noviceArmor = item
            end
        end)
    end)
end

local PlayersBox = Misc:AddRightGroupbox('Players')

local selectedPlayer

PlayersBox:AddDropdown('PlayerList', { Text = 'Player list', Values = {}, SpecialType = 'Player' })
:OnChanged(function(player)
    selectedPlayer = player

    if RequiredServices and Toggles.ViewPlayersInventory and Toggles.ViewPlayersInventory.Value then
        debug.setupvalue(RequiredServices.InventoryUI.GetInventoryData, 2, Profiles[player.Name])
    end
end)

PlayersBox:AddButton({ Text = "View player's stats", Func = function()
    if not Options.PlayerList.Value then return end

    pcall(function()
        local profile = Profiles:FindFirstChild(selectedPlayer.Name)

        if profile.Locations:FindFirstChild('1') then
            profile.Locations['1']:Destroy()
        end

        local stats = {
            -- AnimPacks = 'no',
            Gamepasses = 'no',
            Skills = 'no'
        }

        for statName, _ in next, stats do
            local statChildrenNames = {}
            for _, stat in next, profile[statName]:GetChildren() do
                table.insert(statChildrenNames, stat.Name)
            end
            if #statChildrenNames > 0 then
                stats[statName] = 'the ' .. table.concat(statChildrenNames, ', '):lower()
            end
        end

		Library:Notify(
			`{selectedPlayer.Name}'s account is {selectedPlayer.AccountAge} days old,\n`
				.. `level {getLevel(profile.Stats.Exp.Value)},\n`
				.. `has {profile.Stats.Vel.Value} vel,\n`
				.. `floor {#profile.Locations:GetChildren() - 2},\n`
				-- .. `{stats.AnimPacks} animation packs bought,\n`
				.. `{stats.Gamepasses} gamepasses bought,\n`
				.. `and {stats.Skills} special skills unlocked`,
			10
		)
    end)
end })

if RequiredServices then
    PlayersBox:AddToggle('ViewPlayersInventory', { Text = `View player's inventory` }):OnChanged(function(value)
        if not value then
            debug.setupvalue(RequiredServices.InventoryUI.GetInventoryData, 2, Profile)
            return
        end

        local player = Options.PlayerList.Value
        if not player then return end
        debug.setupvalue(RequiredServices.InventoryUI.GetInventoryData, 2, Profiles[player.Name])
    end)
end

PlayersBox:AddToggle('ViewPlayer', { Text = 'View player' }):OnChanged(function(value)
    if not value then return end
    while Toggles.ViewPlayer.Value do
        if selectedPlayer and not isDead(selectedPlayer.Character) then
            Camera.CameraSubject = selectedPlayer.Character
        end
        task.wait(0.1)
    end
    Camera.CameraSubject = Character
end)

PlayersBox:AddToggle('GoToPlayer', { Text = 'Go to player' }):OnChanged(function(value)
    toggleLerp(Toggles.GoToPlayer)
    enableLinearVelocity(Toggles.GoToPlayer.Value)
    toggleNoclip(Toggles.GoToPlayer)
    if not value then return end
    while Toggles.GoToPlayer.Value do
        task.wait()

        if not selectedPlayer or isDead(selectedPlayer.Character) then continue end

        local rootPart = selectedPlayer.Character.HumanoidRootPart

        HumanoidRootPart.CFrame = rootPart.CFrame +
            Vector3.new(Options.XOffset.Value, Options.YOffset.Value, Options.ZOffset.Value)
    end
end)

PlayersBox:AddSlider('XOffset', { Text = 'X offset', Default = 0, Min = -20, Max = 20, Rounding = 0 })
PlayersBox:AddSlider('YOffset', { Text = 'Y offset', Default = 5, Min = -20, Max = 20, Rounding = 0 })
PlayersBox:AddSlider('ZOffset', { Text = 'Z offset', Default = 0, Min = -20, Max = 20, Rounding = 0 })

local Drops = Misc:AddLeftGroupbox('Drops')

local Rarities = { 'Common', 'Uncommon', 'Rare', 'Legendary', 'Tribute' }

Drops:AddDropdown('AutoDismantle', { Text = 'Auto dismantle', Values = Rarities, Multi = true, AllowNull = true })

Drops:AddInput('DropWebhook', { Text = 'Drop webhook', Finished = true, Placeholder = 'https://discord.com/api/webhooks/' })
:OnChanged(sendTestMessage)

Drops:AddToggle('PingInMessage', { Text = 'Ping in message' })

Drops:AddDropdown('RaritiesForWebhook', { Text = 'Rarities for webhook', Values = Rarities, Default = Rarities, Multi = true, AllowNull = true })

local dropList = {}

Drops:AddDropdown('DropList', { Text = 'Drop list (select to dismantle)', Values = {}, AllowNull = true })
:OnChanged(function(dropName)
    if not dropName then return end
    Options.DropList:SetValue()
    Event:FireServer('Equipment', { 'Dismantle', { dropList[dropName] } })
    dropList[dropName] = nil
    table.remove(Options.DropList.Values, table.find(Options.DropList.Values, dropName))
end)

local rarityColors = {
    Empty = Color3.fromRGB(127, 127, 127),
    Common = Color3.fromRGB(255, 255, 255),
    Uncommon = Color3.fromRGB(64, 255, 102),
    Rare = Color3.fromRGB(25, 182, 255),
    Legendary = Color3.fromRGB(240, 69, 255),
    Tribute = Color3.fromRGB(255, 208, 98),
    Burst = Color3.fromRGB(81, 0, 1),
    Error = Color3.fromRGB(255, 255, 255)
}

Inventory.ChildAdded:Connect(function(item)
    local inDatabase = Items[item.Name]

    if item.Name:find('Novice') or item.Name:find('Aura') then return end

    local rarity = inDatabase.Rarity.Value

    if Options.AutoDismantle.Value[rarity] then
        return Event:FireServer('Equipment', { 'Dismantle', { item } })
    end

    if not Options.RaritiesForWebhook.Value[rarity] then return end

    local FormattedItem = os.date('[%I:%M:%S] ') .. item.Name
    dropList[FormattedItem] = item
    table.insert(Options.DropList.Values, 1, FormattedItem)
    Options.DropList:SetValues(Options.DropList.Values)
    sendWebhook(Options.DropWebhook.Value, {
        embeds = {{
            title = `You received {item.Name}!`,
            color = tonumber('0x' .. rarityColors[rarity]:ToHex()),
            fields = {
                {
                    name = 'User',
                    value = `||[{LocalPlayer.Name}](https://www.roblox.com/users/{LocalPlayer.UserId})||`,
                    inline = true
                }, {
                    name = 'Game',
                    value = `[{MarketplaceService:GetProductInfo(game.PlaceId).Name}](https://www.roblox.com/games/{game.PlaceId})`,
                    inline = true
                }, {
                    name = 'Item Stats',
                    value = `[Level {(inDatabase:FindFirstChild('Level') and inDatabase.Level.Value or 0)} {rarity}]`
                        .. `(https://swordburst2.fandom.com/wiki/{string.gsub(item.Name, ' ', '_')})`,
                    inline = true
                }
            }
        }}
    }, Toggles.PingInMessage.Value)
end)

local ownedSkillNames = {}

for _, skill in next, MySkills:GetChildren() do
    table.insert(ownedSkillNames, skill.Name)
end

MySkills.ChildAdded:Connect(function(skill)
    if table.find(ownedSkillNames, skill.Name) then return end
    table.insert(ownedSkillNames, skill.Name)

    local inDatabase = Skills[skill.Name]
    sendWebhook(Options.DropWebhook.Value, {
        embeds = {{
            title = `You received {skill.Name}!`,
            color = tonumber('0x' .. rarityColors.Burst:ToHex()),
            fields = {
                {
                    name = 'User',
                    value = `||[{LocalPlayer.Name}](https://www.roblox.com/users/{LocalPlayer.UserId})||`,
                    inline = true
                }, {
                    name = 'Game',
                    value = `[{MarketplaceService:GetProductInfo(game.PlaceId).Name}](https://www.roblox.com/games/{game.PlaceId})`,
                    inline = true
                }, {
                    name = 'Skill Stats',
                    value = `[Level {(inDatabase:FindFirstChild('Level') and inDatabase.Level.Value or 0)}]`
                        .. `(https://swordburst2.fandom.com/wiki/{string.gsub(skill.Name, ' ', '_')})`,
                    inline = true
                }
            }
        }}
    }, Toggles.PingInMessage.Value)
end)

local LevelsAndVelGained = Drops:AddLabel()

local levelsGained, velGained = 0, 0
local levelOld, velOld = getLevel(), Vel.Value

local UpdateLevelAndVel = function()
    local levelNew, velNew = getLevel(), Vel.Value
    levelsGained += levelNew > levelOld and levelNew - levelOld or 0
    velGained += velNew > velOld and velNew - velOld or 0
    LevelsAndVelGained:SetText(`{levelsGained} levels | {velGained} vel gained`)
    levelOld, velOld = levelNew, velNew
end

UpdateLevelAndVel()
Vel.Changed:Connect(UpdateLevelAndVel)
Level.Changed:Connect(UpdateLevelAndVel)

local KickBox = Misc:AddLeftTabbox()

local ModDetector = KickBox:AddTab('Mods')

local mods = {
    12671,
    4402987,
    7858636,
    13444058,
    24156180,
    35311411,
    38559058,
    45035796,
    48662268,
    50879012,
    51696441,
    55715138,
    57436909,
    59341698,
    60673083,
    62240513,
    66489540,
    68210875,
    72480719,
    75043989,
    76999375,
    81113783,
    90258662,
    93988508,
    101291900,
    102706901,
    104541778,
    109105759,
    111051084,
    121104177,
    129806297,
    151751026,
    154847513,
    154876159,
    161577703,
    161949719,
    163733925,
    167655046,
    167856414,
    173116569,
    184366742,
    194755784,
    220726786,
    225179429,
    269112100,
    271388254,
    309775741,
    349854657,
    354326302,
    357870914,
    358748060,
    367879806,
    371108489,
    373676463,
    429690599,
    434696913,
    440458342,
    448343431,
    454205259,
    455293249,
    461121215,
    478848349,
    500009807,
    533787513,
    542470517,
    571218846,
    575623917,
    630696850,
    810458354,
    852819491,
    874771971,
    918971121,
    1033291447,
    1033291716,
    1058240421,
    1099119770,
    1114937945,
    1190978597,
    1266604023,
    1379309318,
    1390415574,
    1416070243,
    1584345084,
    1607227678,
    1648776562,
    1650372835,
    1666720713,
    1728535349,
    1785469599,
    1794965093,
    1801714748,
    1868318363,
    1998442044,
    2034822362,
    2216826820,
    2324028828,
    2462374233,
    2787915712,
    360470140,
    2475151189,
    3522932153,
    3772282131,
    7557087747,
    5536587740,
    3931735673,
    33903799,
    22026533,
    417576199,
    80692318,
    102583875,
    492574273,
    468344010,
    1560324163
}

ModDetector:AddToggle('Autokick', { Text = 'Autokick' })
ModDetector:AddSlider('KickDelay', { Text = 'Kick delay', Default = 30, Min = 0, Max = 60, Rounding = 0, Suffix = 's', Compact = true })
ModDetector:AddToggle('Autopanic', { Text = 'Autopanic' })
ModDetector:AddSlider('PanicDelay', { Text = 'Panic delay', Default = 15, Min = 0, Max = 60, Rounding = 0, Suffix = 's', Compact = true })

local modCheck = function(player, leaving)
    if player == LocalPlayer or not table.find(mods, player.UserId) then return end
    Library:Notify(`Mod {player.Name} {leaving and 'left' or 'joined'} your game at {os.date('%I:%M:%S %p')}`, 60)

    if leaving then return end

    StarterGui:SetCore('PromptBlockPlayer', player)

    task.delay(Options.KickDelay.Value, function()
        if Toggles.Autokick.Value then
            LocalPlayer:Kick(`\n\n{player.Name} joined at {os.date('%I:%M:%S %p')}\n`)
        end
    end)

    task.delay(Options.PanicDelay.Value, function()
        if Toggles.Autopanic.Value then
            toggleLerp()
            enableLinearVelocity(false)
            Toggles.Killaura:SetValue(false)
            Event:FireServer('Checkpoints', { 'TeleportToSpawn' })
        end
    end)
end

for _, player in next, Players:GetPlayers() do
    task.spawn(modCheck, player)
end

Players.PlayerAdded:Connect(modCheck)

Players.PlayerRemoving:Connect(function(player)
    modCheck(player, true)
end)

local checkingModsIngame
ModDetector:AddButton({ Text = `Mods in game (don't use at spawn)`, Func = function()
    if checkingModsIngame then return end
    checkingModsIngame = {}
    Library:Notify('Checking profiles...')
    local counter = 0
    for _, userId in next, mods do
        task.spawn(function()
            local response = InvokeFunction('Teleport', { 'FriendTeleport', userId })
            if not response then return end

            if response:find('!$') and not response:find('error') then
                table.insert(checkingModsIngame, Players:GetNameFromUserIdAsync(userId))
            end

            counter += 1
            if counter ~= #mods then return end

            if #checkingModsIngame > 0 then
                Library:Notify('The mods that are currently in-game are: \n' .. table.concat(checkingModsIngame, ', \n'), 10)
            else
                Library:Notify('There are no mods in game')
            end

            checkingModsIngame = nil
        end)
    end
end })

local FarmingKicks = KickBox:AddTab('Kicks')

Level.Changed:Connect(function()
    local currentLevel = getLevel()
    if not (Toggles.LevelKick.Value and currentLevel == Options.KickLevel.Value) then return end
    LocalPlayer:Kick(`\n\nYou got to level {currentLevel} at {os.date('%I:%M:%S %p')}\n`)
end)

FarmingKicks:AddToggle('LevelKick', { Text = 'Level kick' })
FarmingKicks:AddSlider('KickLevel', { Text = 'Kick level', Default = 130, Min = 0, Max = 400, Rounding = 0, Compact = true })

MySkills.ChildAdded:Connect(function(skill)
    if not Toggles.SkillKick.Value then return end
    LocalPlayer:Kick(`\n\n{skill.Name} acquired at {os.date('%I:%M:%S %p')}\n`)
end)

FarmingKicks:AddToggle('SkillKick', { Text = 'Skill kick' })

FarmingKicks:AddInput('KickWebhook', { Text = 'Kick webhook', Finished = true, Placeholder = 'https://discord.com/api/webhooks/' })
:OnChanged(function()
    sendTestMessage(Options.KickWebhook.Value)
end)

game:GetService('GuiService').ErrorMessageChanged:Connect(function(message)
    local Body = {
        embeds = {{
            title = 'You were kicked!',
            color = tonumber('0x' .. rarityColors.Error:ToHex()),
            fields = {
                {
                    name = 'User',
                    value = `||[{LocalPlayer.Name}](https://www.roblox.com/users/{LocalPlayer.UserId})||`,
                    inline = true
                }, {
                    name = 'Game',
                    value = `[{MarketplaceService:GetProductInfo(game.PlaceId).Name}](https://www.roblox.com/games/{game.PlaceId})`,
                    inline = true
                }, {
                    name = 'Message',
                    value = message,
                    inline = true
                },
            }
        }}
    }

    sendWebhook(Options.KickWebhook.Value, Body, Toggles.PingInMessage.Value)
end)

local SwingCheats = Misc:AddRightGroupbox('Swing cheats (can debounce)')

if RequiredServices then
    local Actions = RequiredServices.Actions
    local StopSwingOld = Actions.StopSwing

    SwingCheats:AddToggle('Autoswing', { Text = 'Autoswing' }):OnChanged(function(value)
        if value then
            Actions.StopSwing = function() end
            Actions.StartSwing()
        else
            Actions.StopSwing = StopSwingOld
            StopSwingOld()
        end
    end)

    local AttackRequestOld = RequiredServices.Combat.AttackRequest
    RequiredServices.Combat.AttackRequest = function(...)
        local args = {...}
        if Toggles.OverrideBurstState.Value then
            debug.setupvalue(args[3], 2, Options.BurstState.Value)
        end
        return AttackRequestOld(...)
    end

    SwingCheats:AddToggle('OverrideBurstState', { Text = 'Override burst state' })
    SwingCheats:AddSlider('BurstState', { Text = 'Burst state', Default = 0, Min = 0, Max = 10, Rounding = 0, Suffix = ' hits', Compact = true })

    SwingCheats:AddDivider()
end

local setSwingConstant = function(func, index, expectedValue, value)
    local ok, constants = pcall(debug.getconstants, func)
    if not ok or type(constants) ~= 'table' then return false end
    if type(constants[index]) == 'number' then
        return pcall(debug.setconstant, func, index, value)
    end
    for constantIndex, constant in pairs(constants) do
        if type(constant) == 'number' and math.abs(constant - expectedValue) < 0.0001 then
            return pcall(debug.setconstant, func, constantIndex, value)
        end
    end
    return false
end

if swingFunction then
    SwingCheats:AddSlider('SwingDelay', { Text = 'Swing delay', Default = 0.55, Min = 0.25, Max = 0.85, Rounding = 2, Suffix = 's' })
    :OnChanged(function()
        setSwingConstant(swingFunction, 13, 0.55, Options.SwingDelay.Value)
    end)

    SwingCheats:AddSlider('BurstDelayReduction', { Text = 'Burst delay reduction', Default = 0.2, Min = 0, Max = 0.4, Rounding = 2, Suffix = 's' })
    :OnChanged(function()
        setSwingConstant(swingFunction, 14, 0.2, Options.BurstDelayReduction.Value)
    end)

    SwingCheats:AddDivider()
end

-- if RequiredServices then
--     SwingCheats:AddSlider('SwingThreads', { Text = 'Threads', Default = 1, Min = 1, Max = 10, Rounding = 0, Suffix = ' attack(s)' })

--     RequiredServices.Combat.DealDamage = function(target, attackName)
--         if Toggles.Killaura.Value or onCooldown[target] then return end

--         for _ = 1, Options.SwingThreads.Value do
--             dealDamage(target, attackName)
--         end

--         onCooldown[target] = true
--         task.delay(Options.SwingThreads.Value * 0.25, function()
--             onCooldown[target] = nil
--         end)
--     end
-- end

local inTrade = Instance.new('BoolValue')
local tradeLastSent = 0

local Halloween = Window:AddTab('Halloween', 'pumpkin')

local HalloweenAutomation = Halloween:AddLeftGroupbox('Halloween automation')
local HalloweenStatus = HalloweenAutomation:AddLabel()
local HalloweenDungeonPlace = 90146846345660
local SpookyHollowPlace = 11331145451

local updateHalloweenStatus = function()
    local placeName = game.PlaceId == HalloweenDungeonPlace and 'Spooky Dungeon'
        or game.PlaceId == SpookyHollowPlace and 'Spooky Hollow'
        or 'Halloween automation'
    HalloweenStatus:SetText(placeName .. '\nAuto start + auto retry included')
end
updateHalloweenStatus()

local DungeonUI = PlayerUI:WaitForChild('Popups'):WaitForChild('Dungeon')
local DungeonStart = DungeonUI:WaitForChild('Start')
local DungeonRewards = DungeonUI:WaitForChild('Rewards')
local DungeonRetry = DungeonRewards:WaitForChild('Retry')
local lastDungeonRetry = 0
local lastDungeonStart = 0

local retryDungeon = function()
    if os.clock() - lastDungeonRetry < 2 then return false end
    lastDungeonRetry = os.clock()
    if firesignal then
        firesignal(DungeonRetry.MouseButton1Click)
    else
        DungeonRewards.Visible = false
        DungeonStart.Visible = true
    end
    return true
end

local startDungeon = function()
    if os.clock() - lastDungeonStart < 2 then return false end
    lastDungeonStart = os.clock()
    Event:FireServer('UniqueFloorTypes', { 'Dungeons', 'Start' })
    return true
end

local dungeonIsRunning = function()
    local countdown = workspace:GetAttribute('DungeonCountdown')
    local timer = workspace:GetAttribute('DungeonTimeLimitFormatted')
    return (countdown ~= nil and countdown ~= false) or (timer ~= nil and timer ~= false)
end

local syncDungeonAutomation = function()
    if not Toggles.HalloweenAutofarm or not Toggles.HalloweenAutofarm.Value then return end
    if DungeonRewards.Visible and DungeonRetry.Visible then
        if retryDungeon() then
            task.delay(0.65, function()
                if Toggles.HalloweenAutofarm.Value then
                    lastDungeonStart = 0
                    startDungeon()
                end
            end)
        end
    elseif DungeonStart.Visible and not dungeonIsRunning() then
        startDungeon()
    end
end

HalloweenAutomation:AddToggle('HalloweenAutofarm', { Text = 'Autofarm' }):OnChanged(function(value)
    if value and game.PlaceId ~= HalloweenDungeonPlace then
        Toggles.HalloweenAutofarm:SetValue(false)
        HalloweenStatus:SetText('Spooky Dungeon only\nAutofarm was not enabled')
        Library:Notify('Halloween Autofarm only works in the Spooky Dungeon')
        return
    end
    updateHalloweenStatus()
    halloweenPlayerCount = value and #Players:GetPlayers() or nil
    Toggles.Autowalk:SetValue(false)
    if value then
        Options.KillauraRange:SetValue(140)
        Options.KillauraDelay:SetValue(0)
        task.defer(function()
            if not Toggles.HalloweenAutofarm.Value then return end
            Options.KillauraDelay:SetValue(0)
            if Toggles.KillauraSwing then Toggles.KillauraSwing:SetValue(true) end
        end)
    end
    if Toggles.Godmode then Toggles.Godmode:SetValue(value) end
    Toggles.Killaura:SetValue(value)
    Toggles.Autofarm:SetValue(value)
    if not value then return end
    task.spawn(function()
        while Toggles.HalloweenAutofarm.Value do
            syncDungeonAutomation()
            task.wait(0.5)
        end
    end)
end)

HalloweenAutomation:AddLabel('Terror: phase-aware targeting\nTentacles: 32 behind / 18 underground')

local HalloweenDoors = Halloween:AddRightGroupbox('Trick or treat')
local HalloweenDoorStatus = HalloweenDoors:AddLabel('Doors completed: 0\nStopped')
local halloweenDoorGeneration = 0
local halloweenDoorsCompleted = 0
local halloweenDoorOpenAttribute = LocalPlayer.Name .. '_Open'

local updateHalloweenDoorStatus = function(status)
    HalloweenDoorStatus:SetText(`Doors completed: {halloweenDoorsCompleted}\n{status}`)
end

local halloweenDoorValid = function(generation)
    return Toggles.HalloweenAutoDoors
        and Toggles.HalloweenAutoDoors.Value
        and halloweenDoorGeneration == generation
end

local getHalloweenDoorProfile = function()
    local profiles = ReplicatedStorage:FindFirstChild('Profiles')
    return profiles and profiles:FindFirstChild(LocalPlayer.Name)
end

local getHalloweenDoorCharacter = function()
    local character = LocalPlayer.Character
    if not character then return nil end
    local root = character:FindFirstChild('HumanoidRootPart')
    local humanoid = character:FindFirstChildWhichIsA('Humanoid')
    if not root or not humanoid or humanoid.Health <= 0 then return nil end
    return character, root
end

local getHalloweenDoorInterior = function(area, spawnPad)
    local door = area:FindFirstChild('Door', true)
    local doorPart = door and door.PrimaryPart
    if not doorPart then
        return spawnPad.CFrame + Vector3.new(0, 3, 0), nil
    end

    -- SpawnPad is inside, so its horizontal direction toward the door is outward.
    local outward = Vector3.new(
        doorPart.Position.X - spawnPad.Position.X,
        0,
        doorPart.Position.Z - spawnPad.Position.Z
    )
    if outward.Magnitude < 0.05 then
        local look = spawnPad.CFrame.LookVector
        outward = Vector3.new(look.X, 0, look.Z)
    end
    if outward.Magnitude < 0.05 then
        outward = Vector3.new(0, 0, 1)
    else
        outward = outward.Unit
    end

    -- Stay inside and away from the NPC that appears at SpawnPad after knocking.
    local interior = doorPart.Position - outward * 5
    local destination = Vector3.new(interior.X, spawnPad.Position.Y + 3, interior.Z)
    return CFrame.lookAt(destination, destination + outward), doorPart
end

local findActiveHalloweenDoor = function()
    local doors = workspace:FindFirstChild('Doors')
    if not doors then return nil end
    for index, area in ipairs(doors:GetChildren()) do
        local prompt = area:FindFirstChildWhichIsA('ProximityPrompt', true)
        local spawnPad = area:FindFirstChild('SpawnPad', true)
        if prompt and prompt.Enabled and spawnPad and spawnPad:IsA('BasePart') then
            return area, prompt, spawnPad, index
        end
    end
    return nil
end

local fireHalloweenDoorPrompt = function(prompt)
    if type(fireproximityprompt) == 'function' then
        fireproximityprompt(prompt)
    else
        ReplicatedStorage:WaitForChild('TrickOrTreat'):FireServer('Knock')
    end
end

local waitForHalloweenDoorReset = function(oldPrompt, generation, timeout)
    local started = os.clock()
    while halloweenDoorValid(generation) and os.clock() - started < timeout do
        local area, prompt = findActiveHalloweenDoor()
        if area and prompt and prompt ~= oldPrompt then return true end
        task.wait(0.25)
    end
    return false
end

local runHalloweenDoors = function(generation)
    while halloweenDoorValid(generation) do
        local ok, message = xpcall(function()
            local profile = getHalloweenDoorProfile()
            if not profile or profile:GetAttribute('TrickOrTreat') ~= true then
                updateHalloweenDoorStatus('Waiting for the Halloween event...')
                task.wait(0.6)
                return
            end

            local character, root = getHalloweenDoorCharacter()
            if not character or not root then
                updateHalloweenDoorStatus('Waiting for your character...')
                task.wait(0.5)
                return
            end

            local area, prompt, spawnPad, index = findActiveHalloweenDoor()
            if not area then
                updateHalloweenDoorStatus('Waiting for the next door...')
                task.wait(0.35)
                return
            end

            if area:GetAttribute(halloweenDoorOpenAttribute) == true then
                updateHalloweenDoorStatus('Door complete - waiting for reset...')
                waitForHalloweenDoorReset(prompt, generation, 30)
                return
            end

            updateHalloweenDoorStatus('Moving inside door ' .. tostring(index) .. '...')
            local destination = getHalloweenDoorInterior(area, spawnPad)
            root.CFrame = destination
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            task.wait(0.35)
            if not halloweenDoorValid(generation) then return end

            local currentArea, currentPrompt = findActiveHalloweenDoor()
            if currentArea ~= area or currentPrompt ~= prompt or not prompt.Parent then return end

            updateHalloweenDoorStatus('Knocking on door ' .. tostring(index) .. '...')
            fireHalloweenDoorPrompt(prompt)

            local confirmed = false
            local started = os.clock()
            while halloweenDoorValid(generation) and os.clock() - started < 10 do
                if area:GetAttribute(halloweenDoorOpenAttribute) == true then
                    confirmed = true
                    break
                end
                local newArea, newPrompt = findActiveHalloweenDoor()
                if newArea and newPrompt and newPrompt ~= prompt then
                    confirmed = true
                    break
                end
                task.wait(0.15)
            end

            if confirmed then
                halloweenDoorsCompleted += 1
                updateHalloweenDoorStatus('Door complete - waiting for reset...')
                waitForHalloweenDoorReset(prompt, generation, 30)
            elseif halloweenDoorValid(generation) then
                updateHalloweenDoorStatus('No confirmation - checking again...')
                task.wait(1)
            end
        end, debug.traceback)

        if not ok and halloweenDoorValid(generation) then
            updateHalloweenDoorStatus('Error - retrying shortly')
            warn('[KujosPanel] Auto doors: ' .. tostring(message))
            task.wait(1)
        end
    end
end

HalloweenDoors:AddToggle('HalloweenAutoDoors', { Text = 'Auto doors' }):OnChanged(function(value)
    halloweenDoorGeneration += 1
    if not value then
        updateHalloweenDoorStatus('Stopped')
        return
    end
    if game.PlaceId ~= 540240728 then
        Toggles.HalloweenAutoDoors:SetValue(false)
        updateHalloweenDoorStatus('Only available in the main Swordburst 2 place')
        Library:Notify('Auto doors requires the main Swordburst 2 place')
        return
    end
    updateHalloweenDoorStatus('Starting...')
    task.spawn(runHalloweenDoors, halloweenDoorGeneration)
end)

local HalloweenParty = Halloween:AddLeftGroupbox('Dungeon party + recovery')
local halloweenAutoPartyToggle = HalloweenParty:AddToggle('HalloweenAutoParty', {
    Text = 'Auto party + stuck rejoin'
})
HalloweenParty:AddSlider('HalloweenPartyStartPlayers', {
    Text = 'Start at players',
    Default = 1,
    Min = 1,
    Max = 8,
    Rounding = 0
})
HalloweenParty:AddDropdown('HalloweenAutoJoinHost', {
    Text = 'Auto join host (optional)',
    Values = {},
    AllowNull = true
})
local HalloweenPartyStatus = HalloweenParty:AddLabel('Stopped')
local HalloweenMainPlace = 540240728
local HalloweenPartyLocationIndex = 26
local halloweenPartyGeneration = 0
local halloweenPartyActionAt = 0
local halloweenPartyHostUserIds = {}
local halloweenRecoveryInProgress = false
local halloweenForcePartyRecovery = false
local halloweenRecoveryPending = false
local halloweenNoLivingMobsSince
local halloweenRecoveryPath = AUTOEXEC_FOLDER .. '/halloween-recovery'
pcall(function()
    halloweenRecoveryPending = isfile(halloweenRecoveryPath) and readfile(halloweenRecoveryPath) == 'true'
end)

local setHalloweenRecoveryPending = function(value)
    value = value == true
    if halloweenRecoveryPending == value then return end
    halloweenRecoveryPending = value
    pcall(writefile, halloweenRecoveryPath, tostring(value))
end

local refreshHalloweenPartyHosts = function()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do table.insert(names, player.Name) end
    table.sort(names)
    local selected = Options.HalloweenAutoJoinHost.Value
    if selected and selected ~= '' and not table.find(names, selected) then
        table.insert(names, selected)
        table.sort(names)
    end
    Options.HalloweenAutoJoinHost:SetValues(names)
    if selected and Options.HalloweenAutoJoinHost.Value ~= selected then
        Options.HalloweenAutoJoinHost:SetValue(selected)
    end
end
refreshHalloweenPartyHosts()
Players.PlayerAdded:Connect(refreshHalloweenPartyHosts)
Players.PlayerRemoving:Connect(refreshHalloweenPartyHosts)

local halloweenPartyActionReady = function(interval)
    local now = os.clock()
    if now - halloweenPartyActionAt < (interval or 2) then return false end
    halloweenPartyActionAt = now
    return true
end

local getLocalHalloweenParty = function()
    local partyId = LocalPlayer:GetAttribute('PartyID')
    if partyId == nil then return nil, false end
    local party = ReplicatedStorage.LobbyParties:FindFirstChild(tostring(partyId))
    return party, true
end

local getHalloweenPartyMemberCount = function(party)
    local count = 0
    for key in pairs(party:GetAttributes()) do
        if tonumber(key) then count += 1 end
    end
    return count
end

local findSelectedHalloweenParty = function(userId)
    for _, party in ipairs(ReplicatedStorage.LobbyParties:GetChildren()) do
        if party:GetAttribute('PlaceId') == HalloweenDungeonPlace
            and party:GetAttribute('Host') == userId then
            return party
        end
    end
    return nil
end

local getSelectedHalloweenHostId = function(username)
    if not username or username == '' then return nil end
    local cached = halloweenPartyHostUserIds[username]
    if cached then return cached end
    local ok, userId = pcall(Players.GetUserIdFromNameAsync, Players, username)
    if not ok then return nil end
    halloweenPartyHostUserIds[username] = userId
    return userId
end

local hasLivingHalloweenMobs = function()
    for _, mob in ipairs(Mobs:GetChildren()) do
        if mob:IsA('Model') and mob:FindFirstChild('HumanoidRootPart') then
            local entity = mob:FindFirstChild('Entity')
            local health = entity and entity:FindFirstChild('Health')
            if health and health.Value > 0 then return true end
        end
    end
    return false
end

local recoverBrokenHalloweenDungeon = function(generation)
    if halloweenRecoveryInProgress then return end
    halloweenRecoveryInProgress = true
    halloweenForcePartyRecovery = true
    halloweenNoLivingMobsSince = nil
    setHalloweenRecoveryPending(true)
    if Toggles.HalloweenAutofarm.Value then Toggles.HalloweenAutofarm:SetValue(false) end
    HalloweenPartyStatus:SetText('Wave appears stuck - restarting through a dungeon party...')
end

local monitorBrokenHalloweenDungeon = function(generation)
    if game.PlaceId ~= HalloweenDungeonPlace
        or not Toggles.HalloweenAutofarm.Value
        or DungeonRewards.Visible
        or halloweenRecoveryInProgress then
        halloweenNoLivingMobsSince = nil
        return
    end
    if hasLivingHalloweenMobs() then
        halloweenNoLivingMobsSince = nil
        return
    end

    local now = os.clock()
    if not halloweenNoLivingMobsSince then
        halloweenNoLivingMobsSince = now
        return
    end
    local elapsed = now - halloweenNoLivingMobsSince
    if elapsed >= 10 then
        HalloweenPartyStatus:SetText(`No living mobs for {math.floor(elapsed)}s - monitoring for a stuck wave`)
    end
    if elapsed >= 60 then recoverBrokenHalloweenDungeon(generation) end
end

local syncHalloweenParty = function(generation)
    local dungeonPartyRecovery = game.PlaceId == HalloweenDungeonPlace and halloweenForcePartyRecovery
    if game.PlaceId == HalloweenDungeonPlace and not dungeonPartyRecovery then
        halloweenRecoveryInProgress = false
        if halloweenRecoveryPending then setHalloweenRecoveryPending(false) end
        if not Toggles.HalloweenAutofarm.Value then
            Toggles.HalloweenAutofarm:SetValue(true)
            HalloweenPartyStatus:SetText('Dungeon active - Autofarm and stuck-wave monitoring enabled')
        end
        monitorBrokenHalloweenDungeon(generation)
    end
    if game.PlaceId == HalloweenMainPlace then
        halloweenForcePartyRecovery = false
        dungeonPartyRecovery = false
        halloweenRecoveryInProgress = false
    end
    if not dungeonPartyRecovery then halloweenRecoveryInProgress = false end
    halloweenNoLivingMobsSince = nil
    if game.PlaceId ~= HalloweenMainPlace and game.PlaceId ~= HalloweenDungeonPlace then
        HalloweenPartyStatus:SetText('Waiting for the main lobby...')
        return
    end

    local localParty, hasPartyId = getLocalHalloweenParty()
    if hasPartyId and not localParty then
        HalloweenPartyStatus:SetText('Waiting for party data...')
        return
    end
    if localParty and localParty:GetAttribute('Host') == LocalPlayer.UserId
        and localParty:GetAttribute('Status') ~= 'Public' and halloweenPartyActionReady() then
        Event:FireServer('UniqueFloorTypes', { 'Parties', 'ToggleStatus' })
        HalloweenPartyStatus:SetText('Setting your party to public...')
        return
    end

    local selectedHost = Options.HalloweenAutoJoinHost.Value
    if selectedHost == LocalPlayer.Name then selectedHost = nil end
    if selectedHost and selectedHost ~= '' then
        local hostId = getSelectedHalloweenHostId(selectedHost)
        if not hostId then
            HalloweenPartyStatus:SetText('Finding ' .. selectedHost .. '...')
            return
        end
        local targetParty = findSelectedHalloweenParty(hostId)
        if localParty and localParty ~= targetParty then
            if halloweenPartyActionReady() then
                Event:FireServer('UniqueFloorTypes', { 'Parties', 'LeaveParty' })
                HalloweenPartyStatus:SetText('Leaving the current party...')
            end
            return
        end
        if not targetParty then
            HalloweenPartyStatus:SetText('Waiting for ' .. selectedHost .. "'s Spooky Dungeon party...")
            return
        end
        if not localParty then
            if halloweenPartyActionReady() then
                Event:FireServer('UniqueFloorTypes', { 'Parties', 'JoinParty', targetParty.Name })
                HalloweenPartyStatus:SetText('Joining ' .. selectedHost .. '...')
            end
            return
        end
        setHalloweenRecoveryPending(true)
        HalloweenPartyStatus:SetText('Joined ' .. selectedHost .. ' - waiting for the host to start')
        return
    end

    if localParty and (localParty:GetAttribute('PlaceId') ~= HalloweenDungeonPlace
        or localParty:GetAttribute('Host') ~= LocalPlayer.UserId) then
        if halloweenPartyActionReady() then
            Event:FireServer('UniqueFloorTypes', { 'Parties', 'LeaveParty' })
            HalloweenPartyStatus:SetText('Leaving the unrelated party...')
        end
        return
    end
    if not localParty then
        if halloweenPartyActionReady() then
            Event:FireServer('UniqueFloorTypes', { 'Parties', 'CreateParty', HalloweenPartyLocationIndex })
            HalloweenPartyStatus:SetText('Creating a Spooky Dungeon party...')
        end
        return
    end

    setHalloweenRecoveryPending(true)
    if localParty:GetAttribute('Status') ~= 'Public' then
        if halloweenPartyActionReady() then
            Event:FireServer('UniqueFloorTypes', { 'Parties', 'ToggleStatus' })
            HalloweenPartyStatus:SetText('Setting the party to public...')
        end
        return
    end

    local members = getHalloweenPartyMemberCount(localParty)
    local required = Options.HalloweenPartyStartPlayers.Value
    HalloweenPartyStatus:SetText(`Public party: {members}/{required} players`)
    if (game.PlaceId == HalloweenMainPlace or dungeonPartyRecovery)
        and members >= required and halloweenPartyActionReady(4) then
        HalloweenPartyStatus:SetText('Starting the Spooky Dungeon...')
        ReplicatedStorage.Function:InvokeServer('UniqueFloorTypes', { 'Parties', 'Start' })
    end
end

halloweenAutoPartyToggle:OnChanged(function(value)
    halloweenPartyGeneration += 1
    if not value then
        halloweenRecoveryInProgress = false
        halloweenForcePartyRecovery = false
        halloweenNoLivingMobsSince = nil
        setHalloweenRecoveryPending(false)
        HalloweenPartyStatus:SetText('Stopped')
        return
    end
    local generation = halloweenPartyGeneration
    HalloweenPartyStatus:SetText('Auto party and stuck-wave monitoring enabled')
    task.spawn(function()
        while Toggles.HalloweenAutoParty.Value and generation == halloweenPartyGeneration do
            local ok, message = xpcall(syncHalloweenParty, debug.traceback, generation)
            if not ok then
                HalloweenPartyStatus:SetText('Party error - retrying...')
                warn('[KujosPanel] Auto party: ' .. tostring(message))
            end
            task.wait(1)
        end
    end)
end)


do
local HalloweenRunTimerLimit = require(ReplicatedStorage:WaitForChild('DungeonConfig')).TimeLimit or 1200
local halloweenTimerShared = getgenv()
local halloweenRunTimer = rawget(halloweenTimerShared, 'KujosHalloweenRunTimer')
if not halloweenRunTimer then
    halloweenRunTimer = { JobId = game.JobId, Final = nil, LastRemaining = nil, SawTerror = false }
    rawset(halloweenTimerShared, 'KujosHalloweenRunTimer', halloweenRunTimer)
end
if halloweenRunTimer.JobId ~= game.JobId then
    halloweenRunTimer.JobId = game.JobId
    halloweenRunTimer.Final = nil
    halloweenRunTimer.LastRemaining = nil
    halloweenRunTimer.SawTerror = false
end
getgenv().KujosHalloweenTimerVersion = (getgenv().KujosHalloweenTimerVersion or 0) + 1
local halloweenTimerVersion = getgenv().KujosHalloweenTimerVersion

local formatHalloweenRunTime = function(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))
    return string.format('%02d:%02d', math.floor(seconds / 60), seconds % 60)
end

local getHalloweenRunElapsed = function()
    local remaining = workspace:GetAttribute('DungeonTimeLimit') or halloweenRunTimer.LastRemaining
    if type(remaining) ~= 'number' then return halloweenRunTimer.Final or 0 end
    return math.clamp(HalloweenRunTimerLimit - remaining, 0, HalloweenRunTimerLimit)
end

local updateHalloweenRunTimer = function()
    if game.PlaceId ~= HalloweenDungeonPlace then
        Window:SetTimer(formatHalloweenRunTime(halloweenRunTimer.Final or 0))
        return
    end

    local remaining = workspace:GetAttribute('DungeonTimeLimit')
    if type(remaining) == 'number' then
        local previous = halloweenRunTimer.LastRemaining
        if previous and remaining > previous + 5 then
            halloweenRunTimer.Final = nil
            halloweenRunTimer.SawTerror = false
        end
        halloweenRunTimer.LastRemaining = remaining
    end

    local terrorPresent = false
    local terrorDead = false
    for _, mob in ipairs(Mobs:GetChildren()) do
        if isTerrorBoss(mob) then
            terrorPresent = true
            local entity = mob:FindFirstChild('Entity')
            local lives = entity and entity:FindFirstChild('HitLives')
            if lives then
                if lives.Value > 0 then halloweenRunTimer.SawTerror = true end
                if lives.Value <= 0 then terrorDead = true end
            end
        end
    end
    if halloweenRunTimer.SawTerror and (terrorDead or not terrorPresent) and not halloweenRunTimer.Final then
        halloweenRunTimer.Final = getHalloweenRunElapsed()
    end
    Window:SetTimer(formatHalloweenRunTime(halloweenRunTimer.Final or getHalloweenRunElapsed()))
end

task.spawn(function()
    while getgenv().KujosPanel and halloweenTimerVersion == getgenv().KujosHalloweenTimerVersion do
        pcall(updateHalloweenRunTimer)
        task.wait(0.25)
    end
end)
end


local HalloweenLeaderboardGroup = Halloween:AddRightGroupbox('Spooky Dungeon leaderboard')
local HalloweenLeaderboardSummary = HalloweenLeaderboardGroup:AddLabel('Your rank: loading...\nTop player: loading...')
local HalloweenLeaderboardList = HalloweenLeaderboardGroup:AddScrollingList('HalloweenLeaderboard', {
    Height = 240,
    RankTitle = 'RANK',
    PlayerTitle = 'PLAYER',
    RunsTitle = 'RUNS'
})
local HalloweenLeaderboardStat = 'WeeklyHallow26Dungeons'
local HalloweenHttpService = game:GetService('HttpService')
local halloweenLeaderboardEntries = {}
local halloweenLeaderboardOwnRank
local halloweenLeaderboardOwnRuns = 0
local halloweenLeaderboardRenderSignature
local halloweenLeaderboardCachePath = AUTOEXEC_FOLDER .. '/halloween-leaderboard.json'
getgenv().KujosHalloweenLeaderboardVersion = (getgenv().KujosHalloweenLeaderboardVersion or 0) + 1
local halloweenLeaderboardVersion = getgenv().KujosHalloweenLeaderboardVersion

local halloweenLeaderboardNumber = function(value)
    if type(value) == 'number' then return value end
    if type(value) ~= 'string' then return nil end
    local cleaned = value:gsub(',', '')
    return tonumber(cleaned:match('%-?%d+%.?%d*') or '')
end

local halloweenLeaderboardTrim = function(value)
    return tostring(value or ''):match('^%s*(.-)%s*$')
end

local getHalloweenLeaderboardOwnRuns = function()
    local profile = ReplicatedStorage.Profiles:FindFirstChild(LocalPlayer.Name)
    local leaderboards = profile and profile:FindFirstChild('Leaderboards')
    local value = leaderboards and leaderboards:GetAttribute(HalloweenLeaderboardStat .. '_LS')
    return halloweenLeaderboardNumber(value) or halloweenLeaderboardOwnRuns or 0
end

local sortHalloweenLeaderboard = function(entries)
    table.sort(entries, function(a, b)
        if a.Rank and b.Rank and a.Rank ~= b.Rank then return a.Rank < b.Rank end
        if a.Rank and not b.Rank then return true end
        if b.Rank and not a.Rank then return false end
        if (a.Runs or 0) ~= (b.Runs or 0) then return (a.Runs or 0) > (b.Runs or 0) end
        return tostring(a.Name) < tostring(b.Name)
    end)
    for index, entry in ipairs(entries) do entry.Rank = entry.Rank or index end
    return entries
end

local normalizeHalloweenLeaderboard = function(source)
    if type(source) ~= 'table' then return {} end
    local listSource = source.Rankings or source.Entries or source.List or source.Data or source
    if type(listSource) ~= 'table' then return {} end
    local entries = {}
    for key, value in pairs(listSource) do
        if type(value) == 'table' then
            local name = value.Name or value.Username or value.UserName or value.PlayerName or value.DisplayName
            local userId = value.UserId or value.UserID or value.Userid
            local runs = halloweenLeaderboardNumber(value.Runs or value.Score or value.Value or value.Amount or value.Count)
            local rank = halloweenLeaderboardNumber(value.Rank or value.Position or value.Place)
            if not name and type(key) == 'string' then name = key end
            if not name and userId and runs then
                local ok, resolved = pcall(Players.GetNameFromUserIdAsync, Players, userId)
                if ok then name = resolved end
            end
            if name and runs then
                table.insert(entries, { Name = tostring(name), UserId = userId, Runs = runs, Rank = rank })
            end
        elseif type(value) == 'number' and type(key) == 'string' then
            table.insert(entries, { Name = key, Runs = value })
        end
    end
    return sortHalloweenLeaderboard(entries)
end

local renderHalloweenLeaderboard = function()
    halloweenLeaderboardOwnRuns = getHalloweenLeaderboardOwnRuns()
    local signature = tostring(halloweenLeaderboardOwnRank) .. '|' .. tostring(halloweenLeaderboardOwnRuns)
    for _, entry in ipairs(halloweenLeaderboardEntries) do
        signature ..= `|{entry.Rank}:{entry.Name}:{entry.Runs}`
    end
    if signature == halloweenLeaderboardRenderSignature then return end
    halloweenLeaderboardRenderSignature = signature

    local top = halloweenLeaderboardEntries[1]
    HalloweenLeaderboardSummary:SetText(
        `Your rank: {halloweenLeaderboardOwnRank and ('#' .. tostring(halloweenLeaderboardOwnRank)) or 'Unranked'} | Runs: {halloweenLeaderboardOwnRuns}\n`
        .. (top and `Top: {top.Name} - {top.Runs} runs` or 'Top player: unavailable')
    )
    HalloweenLeaderboardList:SetEntries(halloweenLeaderboardEntries)
end

local saveHalloweenLeaderboard = function()
    pcall(function()
        writefile(halloweenLeaderboardCachePath, HalloweenHttpService:JSONEncode({
            Entries = halloweenLeaderboardEntries,
            OwnRank = halloweenLeaderboardOwnRank,
            OwnRuns = halloweenLeaderboardOwnRuns,
        }))
    end)
end

local setHalloweenLeaderboardData = function(entries, ownRank)
    local unique = {}
    local cleaned = {}
    for _, entry in ipairs(entries or {}) do
        local key = entry.UserId and ('id:' .. tostring(entry.UserId)) or string.lower(tostring(entry.Name))
        if not unique[key] then
            unique[key] = true
            entry.Local = entry.UserId == LocalPlayer.UserId or entry.Name == LocalPlayer.Name
            if entry.Local then halloweenLeaderboardOwnRank = entry.Rank end
            table.insert(cleaned, entry)
        end
    end
    halloweenLeaderboardEntries = sortHalloweenLeaderboard(cleaned)
    halloweenLeaderboardOwnRank = halloweenLeaderboardNumber(ownRank) or halloweenLeaderboardOwnRank
    halloweenLeaderboardOwnRuns = getHalloweenLeaderboardOwnRuns()
    for _, entry in ipairs(halloweenLeaderboardEntries) do
        if entry.Local then
            halloweenLeaderboardOwnRank = entry.Rank
            halloweenLeaderboardOwnRuns = entry.Runs
        end
    end
    renderHalloweenLeaderboard()
    saveHalloweenLeaderboard()
end

pcall(function()
    if not isfile(halloweenLeaderboardCachePath) then return end
    local data = HalloweenHttpService:JSONDecode(readfile(halloweenLeaderboardCachePath))
    halloweenLeaderboardEntries = type(data.Entries) == 'table' and data.Entries or {}
    halloweenLeaderboardOwnRank = halloweenLeaderboardNumber(data.OwnRank)
    halloweenLeaderboardOwnRuns = halloweenLeaderboardNumber(data.OwnRuns) or 0
    renderHalloweenLeaderboard()
end)
renderHalloweenLeaderboard()

ReplicatedStorage.RankedCacheUpdated.OnClientEvent:Connect(function(...)
    if halloweenLeaderboardVersion ~= getgenv().KujosHalloweenLeaderboardVersion then return end
    local args = { ... }
    local statFound = false
    local source
    local ownRank
    for _, argument in ipairs(args) do
        if type(argument) == 'string' and argument == HalloweenLeaderboardStat then
            statFound = true
        elseif type(argument) == 'number' then
            ownRank = argument
        elseif type(argument) == 'table' then
            ownRank = argument.OwnRank or argument.LocalRank or ownRank
            if argument[HalloweenLeaderboardStat] then
                statFound = true
                source = argument[HalloweenLeaderboardStat]
            elseif argument.Stat == HalloweenLeaderboardStat
                or argument.Leaderboard == HalloweenLeaderboardStat
                or argument.Key == HalloweenLeaderboardStat then
                statFound = true
                source = argument.Rankings or argument.Entries or argument.List or argument.Data
            elseif statFound and not source then
                source = argument
            end
        end
    end
    if statFound and type(source) == 'table' then
        ownRank = source.OwnRank or source.LocalRank or ownRank
        setHalloweenLeaderboardData(normalizeHalloweenLeaderboard(source), ownRank)
    end
end)

local readHalloweenLeaderboardBoard = function(board)
    local identity = string.lower(board:GetFullName())
    local halloween = string.find(identity, 'hallow', 1, true) ~= nil
        or string.find(identity, 'spooky', 1, true) ~= nil
    local labels = {}
    local entries = {}
    local seen = {}
    local ownRank

    local addEntry = function(rank, name, runs)
        name = halloweenLeaderboardTrim(name)
        runs = halloweenLeaderboardNumber(runs)
        rank = halloweenLeaderboardNumber(rank)
        if name == '' or not runs then return end
        local key = string.lower(name)
        if seen[key] then return end
        seen[key] = true
        table.insert(entries, { Name = name, Runs = runs, Rank = rank })
    end

    for _, object in ipairs(board:GetDescendants()) do
        if object:IsA('TextLabel') or object:IsA('TextButton') then
            local text = halloweenLeaderboardTrim(object.Text)
            if text ~= '' then
                table.insert(labels, { Object = object, Text = text })
                local lower = string.lower(text)
                if string.find(lower, 'hallow', 1, true) or string.find(lower, 'spooky', 1, true) then
                    halloween = true
                end
                if string.find(lower, 'your rank', 1, true) then ownRank = halloweenLeaderboardNumber(text) end
                local rank, name, runs = text:match('^#?(%d+)%s+(.-)%s+([%d,]+)$')
                if rank and name and runs then addEntry(rank, name, runs) end
            end
        end
    end

    for _, item in ipairs(labels) do
        local object = item.Object
        local labelName = string.lower(object.Name)
        if labelName == 'name' or string.find(labelName, 'username', 1, true)
            or string.find(labelName, 'playername', 1, true) then
            local ancestor = object.Parent
            for _ = 1, 3 do
                if not ancestor or ancestor == board then break end
                local rank, runs
                for _, sibling in ipairs(ancestor:GetDescendants()) do
                    if (sibling:IsA('TextLabel') or sibling:IsA('TextButton')) and sibling ~= object then
                        local text = halloweenLeaderboardTrim(sibling.Text)
                        local siblingName = string.lower(sibling.Name)
                        if not rank and (string.find(siblingName, 'rank', 1, true) or text:match('^#%d+$')) then
                            rank = text
                        elseif not runs and (string.find(siblingName, 'run', 1, true)
                            or string.find(siblingName, 'score', 1, true)
                            or string.find(siblingName, 'value', 1, true)
                            or text:match('^[%d,]+$')) then
                            runs = text
                        end
                    end
                end
                if runs then
                    addEntry(rank, item.Text, runs)
                    break
                end
                ancestor = ancestor.Parent
            end
        end
    end

    for _, object in ipairs(board:GetDescendants()) do
        if object:IsA('Frame') then
            local direct = {}
            for _, child in ipairs(object:GetChildren()) do
                if child:IsA('TextLabel') or child:IsA('TextButton') then table.insert(direct, child) end
            end
            if #direct >= 3 then
                local name, rank, runs
                for _, child in ipairs(direct) do
                    local text = halloweenLeaderboardTrim(child.Text)
                    local lowerName = string.lower(child.Name)
                    local numeric = text:match('^#?[%d,]+$')
                    if numeric and (string.find(lowerName, 'rank', 1, true) or text:sub(1, 1) == '#') then
                        rank = text
                    elseif numeric and not runs then
                        runs = text
                    elseif not name and text ~= '' and not string.find(lowerName, 'player', 1, true)
                        and not string.find(lowerName, 'rank', 1, true) and not string.find(lowerName, 'run', 1, true) then
                        name = text
                    end
                end
                if name and runs then addEntry(rank, name, runs) end
            end
        end
    end
    return halloween, entries, ownRank
end

local scanHalloweenLeaderboards = function()
    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA('SurfaceGui') and object.Name == 'Rankings' then
            local halloween, entries, ownRank = readHalloweenLeaderboardBoard(object)
            if halloween and #entries > 0 then
                setHalloweenLeaderboardData(entries, ownRank)
                return true
            end
        end
    end
    return false
end

task.spawn(function()
    while getgenv().KujosPanel and halloweenLeaderboardVersion == getgenv().KujosHalloweenLeaderboardVersion do
        local ok, found = pcall(scanHalloweenLeaderboards)
        if not ok then found = false end
        if #halloweenLeaderboardEntries == 0 then
            HalloweenLeaderboardList:SetStatus(found and 'No ranked players yet'
                or 'Waiting for Halloween leaderboard data. The main lobby replicates the live board.')
        else
            HalloweenLeaderboardList:SetStatus('No ranked players yet')
        end
        renderHalloweenLeaderboard()
        task.wait(5)
    end
end)

local Settings = Window:AddTab('Settings', 'settings')

local Menu = Settings:AddLeftGroupbox('Menu', 'menu')

Menu:AddLabel('Menu keybind'):AddKeyPicker('MenuKeybind', { Default = 'Tab', NoUI = true })

Library.ToggleKeybind = Options.MenuKeybind

local autoexecute = true
if isfile(AUTOEXEC_SETTING) and readfile(AUTOEXEC_SETTING) == 'false' then
    autoexecute = false
end

Menu:AddToggle('Autoexecute', { Text = 'Autoexecute', Default = autoexecute }):OnChanged(function(value)
    if makefolder then pcall(makefolder, AUTOEXEC_FOLDER) end
    pcall(writefile, AUTOEXEC_SETTING, tostring(value))
end)

Menu:AddButton("Unload Script", function()
    for name, toggle in next, Toggles do
        if name ~= 'Autoexecute' and name ~= 'AutoloadConfig' and toggle.Value then
            toggle:SetValue(false)
        end
    end

    pcall(function()
        linearVelocity.Parent = nil
        waypoint:Destroy()
        Humanoid.WalkSpeed = 20
        Camera.CameraSubject = Character
        LocalPlayer.CameraMaxZoomDistance = defaultCameraMaxZoomDistance
        LocalPlayer.DevCameraOcclusionMode = 0
        Chat.Size = chatSize
        Library:Unload()
    end)

    getgenv().KujosPanel = false
end)

local Interface = Settings:AddRightGroupbox('Interface')
Interface:AddDropdown('InterfaceTheme', {
    Text = 'Theme',
    Values = { 'Midnight', 'Halloween', 'Slate' },
    Default = 1
}):OnChanged(function(value)
    if value then Library:SetTheme(value) end
end)

local Configuration = Settings:AddRightGroupbox('Configuration')
Configuration:AddInput('ConfigName', {
    Text = 'Config name',
    Default = 'default',
    Placeholder = 'default'
})

local HttpService = game:GetService('HttpService')
local configPath = function()
    local name = tostring(Options.ConfigName.Value or 'default'):gsub('[^%w_%-]', '_')
    return AUTOEXEC_FOLDER .. '/configs/' .. name .. '.json'
end

local encodeValue = function(value)
    local valueType = typeof(value)
    if valueType == 'string' or valueType == 'number' or valueType == 'boolean' then
        return value
    end
    if valueType == 'table' then
        local result = {}
        for key, selected in next, value do
            if type(key) == 'string' and selected == true then result[key] = true end
        end
        return result
    end
end

local configurationLoading = true
local saveConfiguration = function(silent)
    local data = { Toggles = {}, Options = {} }
    for name, toggle in next, Toggles do
        data.Toggles[name] = toggle.Value == true
    end
    for name, option in next, Options do
        local encoded = encodeValue(option.Value)
        if encoded ~= nil then data.Options[name] = encoded end
    end
    if makefolder then
        pcall(makefolder, AUTOEXEC_FOLDER)
        pcall(makefolder, AUTOEXEC_FOLDER .. '/configs')
    end
    local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
    if not success then
        if not silent then Library:Notify('Could not encode this configuration') end
        return
    end
    local ok, err = pcall(writefile, configPath(), encoded)
    if not silent then Library:Notify(ok and 'Configuration saved' or `Save failed: {err}`) end
end

local loadConfiguration = function(silent)
    configurationLoading = true
    if not isfile(configPath()) then
        configurationLoading = false
        if not silent then Library:Notify('Configuration not found') end
        return
    end
    local success, data = pcall(function()
        return HttpService:JSONDecode(readfile(configPath()))
    end)
    if not success or type(data) ~= 'table' then
        configurationLoading = false
        if not silent then Library:Notify('Configuration is invalid') end
        return
    end
    for name, value in next, data.Options or {} do
        if name == 'MenuKeybind' and (value == 'End' or value == 'RightShift') then value = 'Tab' end
        local option = Options[name]
        if option and name ~= 'PlayerList' and name ~= 'TargetAccount' and name ~= 'IgnorePlayers' then
            pcall(option.SetValue, option, value)
        end
    end
    for name, value in next, data.Toggles or {} do
        local toggle = Toggles[name]
        if toggle then pcall(toggle.SetValue, toggle, value == true) end
    end
    configurationLoading = false
    if not silent then Library:Notify('Configuration loaded') end
end

Configuration:AddButton({ Text = 'Save configuration', Func = saveConfiguration })
Configuration:AddButton({ Text = 'Load configuration', Func = loadConfiguration })
Configuration:AddToggle('AutoloadConfig', { Text = 'Autoload this config', Default = true }):OnChanged(function(value)
    if makefolder then
        pcall(makefolder, AUTOEXEC_FOLDER)
        pcall(makefolder, AUTOEXEC_FOLDER .. '/configs')
    end
    pcall(writefile, AUTOEXEC_FOLDER .. '/autoload', value and tostring(Options.ConfigName.Value) or '')
end)

if makefolder then
    pcall(makefolder, AUTOEXEC_FOLDER)
    pcall(makefolder, AUTOEXEC_FOLDER .. '/configs')
end
if not isfile(AUTOEXEC_FOLDER .. '/autoload') then
    pcall(writefile, AUTOEXEC_FOLDER .. '/autoload', tostring(Options.ConfigName.Value))
end
local shouldAutoload = isfile(AUTOEXEC_FOLDER .. '/autoload')
    and readfile(AUTOEXEC_FOLDER .. '/autoload') == tostring(Options.ConfigName.Value)
    and isfile(configPath())
task.defer(function()
    if shouldAutoload then loadConfiguration(true) end
    configurationLoading = false
    saveConfiguration(true)
    task.delay(1, function()
        if getgenv().KujosPanel then saveConfiguration(true) end
    end)
end)

local autoSaveQueued = false
local queueAutoSave = function()
    if configurationLoading or autoSaveQueued then return end
    autoSaveQueued = true
    task.delay(0.75, function()
        autoSaveQueued = false
        if configurationLoading or not getgenv().KujosPanel then return end
        if Toggles.AutoloadConfig.Value then
            pcall(writefile, AUTOEXEC_FOLDER .. '/autoload', tostring(Options.ConfigName.Value))
        end
        saveConfiguration(true)
    end)
end
for _, toggle in next, Toggles do toggle:OnChanged(queueAutoSave) end
for _, option in next, Options do option:OnChanged(queueAutoSave) end
task.spawn(function()
    while getgenv().KujosPanel do
        task.wait(30)
        if getgenv().KujosPanel then queueAutoSave() end
    end
end)

local Credits = Settings:AddRightGroupbox('Credits')
Credits:AddLabel('de_Neuublue - Original features')
Credits:AddLabel("Kujo's Panel - Custom interface")
