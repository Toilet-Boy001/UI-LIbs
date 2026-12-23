--!nonstrict

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

export type VertexStorage = {
	Read: (name: string) -> string?,
	Write: (name: string, text: string) -> (),
	Delete: (name: string) -> (),
	List: () -> { string },
}

export type LoaderStep = {
	Name: string,
	Weight: number?,
	Optional: boolean?,
	Run: ((report: (fraction: number, text: string?) -> ()) -> ())?,
}

export type LoaderOptions = {
	Title: string?,
	Subtitle: string?,
	Version: string?,
	Logo: any?,
	Theme: string?,
	Colors: { [string]: Color3 }?,
	Opacity: number?,
	Width: number?,
	Blur: number?,
	Dim: number?,
	Steps: { LoaderStep }?,
	Manual: boolean?,
	Tips: { string }?,
	TipInterval: number?,
	FinishText: string?,
	ShowPercent: boolean?,
	ShowSteps: boolean?,
	Speed: number?,
	MinimumTime: number?,
	HoldTime: number?,
	Timeout: number?,
	Skip: { Text: string?, After: number?, Key: Enum.KeyCode? }?,
	Sounds: { Loop: string?, Finish: string?, Volume: number? }?,
	ReplaceDefault: boolean?,
	ReducedMotion: boolean?,
	OnBuild: ((parts: { [string]: Instance }) -> ())?,
	OnError: ((step: string, reason: string) -> string?)?,
	OnSkip: (() -> ())?,
	DisplayOrder: number?,
	Parent: Instance?,
}

export type VertexOptions = {
	Title: string?,
	Logo: string?,
	Theme: string?,
	Opacity: number?,
	Size: Vector2?,
	ToggleKey: Enum.KeyCode?,
	Blur: boolean?,
	ReducedMotion: boolean?,
	CanvasFades: boolean?,
	ConfigFolder: string?,
	Storage: VertexStorage?,
	Loading: any?,
	Loader: any?,
	DisplayOrder: number?,
	Parent: Instance?,
}

local DEFAULT_WINDOW = Vector2.new(820, 520)
local MIN_WINDOW = Vector2.new(560, 360)
local WINDOW_RADIUS = 14
local RADIUS = 10
local PILL_HEIGHT = 40
local HEADER_HEIGHT = 68
local RAIL_WIDE = 204
local RAIL_NARROW = 68
local RAIL_INSET = 10
local RAIL_TOP = 60
local RAIL_ITEM = 38
local RAIL_STEP = 42
local PAGE_MARGIN = 14
local PANEL_GAP = 12
local PANEL_HEADER = 42
local PANEL_PADDING = 7
local ROW_GAP = 0
local STACK_WIDTH = 480
local REFERENCE_VIEWPORT = Vector2.new(1280, 720)
local MIN_SCALE = 0.62
local MAX_SCALE = 1.35
local MAX_PULSES = 12
local MAX_TOASTS = 5
local ACTIVITY_LIMIT = 6
local SHADOW_LAYERS = 9
local SCREEN_MARGIN = 24

local DISPLAY_FONT = Enum.Font.BuilderSansBold
local STRONG_FONT = Enum.Font.BuilderSansMedium
local BODY_FONT = Enum.Font.BuilderSans
local MONO_FONT = Enum.Font.RobotoMono

local ceil = math.ceil
local clamp = math.clamp
local floor = math.floor
local insert = table.insert
local keypoint = NumberSequenceKeypoint.new
local max = math.max
local min = math.min
local px = UDim2.fromOffset
local rel = UDim2.fromScale
local CENTER = Vector2.new(0.5, 0.5)
local ELLIPSIS = Enum.TextTruncate.AtEnd
local ALIGN_LEFT = Enum.TextXAlignment.Left
local ALIGN_CENTER = Enum.TextXAlignment.Center
local ALIGN_RIGHT = Enum.TextXAlignment.Right
local ALIGN_TOP = Enum.TextYAlignment.Top

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local function palette(colors)
	local built = {}
	for role, code in colors do
		built[role] = Color3.fromHex(code)
	end
	built.AccentText = built.AccentText or built.Accent
	return built
end

local THEMES = {
	Graphite = palette({
		Base = "0D0E10", Surface = "15171A", Raised = "22252A", Line = "2D3137", Text = "ECEEF1",
		Muted = "8D949E", Accent = "E4E8ED", Glow = "B9C1CC", OnAccent = "0D0E10", Good = "5FBF8A",
		Warn = "D9A441", Bad = "E0565B",
	}),
	Signal = palette({
		Base = "0F0E0D", Surface = "181614", Raised = "26221F", Line = "342F2B", Text = "F0ECE7",
		Muted = "9A928A", Accent = "F2643D", Glow = "D94F2A", OnAccent = "170703", Good = "6DBB82",
		Warn = "E0A63F", Bad = "E5484D",
	}),
	Cobalt = palette({
		Base = "0B0E14", Surface = "121721", Raised = "1D2532", Line = "2A3445", Text = "E8ECF3",
		Muted = "8A95A8", Accent = "5B8DEF", Glow = "3F70D4", OnAccent = "050B18", Good = "58BD8E",
		Warn = "D9A648", Bad = "E2585F",
	}),
	Jade = palette({
		Base = "0B0F0D", Surface = "121815", Raised = "1D2622", Line = "2B3731", Text = "E7EFEA",
		Muted = "88978F", Accent = "43BF8C", Glow = "2F9E70", OnAccent = "03140D", Good = "43BF8C",
		Warn = "D6A84B", Bad = "E05C5C",
	}),
	Brass = palette({
		Base = "100E0A", Surface = "191610", Raised = "272218", Line = "383125", Text = "F1ECE0",
		Muted = "9E9584", Accent = "D2A857", Glow = "B08A3E", OnAccent = "171005", Good = "7DB97B",
		Warn = "D2A857", Bad = "DB5F55",
	}),
	Crimson = palette({
		Base = "100C0D", Surface = "191314", Raised = "271D1F", Line = "392B2E", Text = "F2EAEB",
		Muted = "A08E91", Accent = "E0526A", Glow = "BD3A51", OnAccent = "17040A", Good = "66BA89",
		Warn = "D9A441", Bad = "F0564F",
	}),
	Paper = palette({
		Base = "F1F0ED", Surface = "FBFAF8", Raised = "E6E4DF", Line = "D2CFC8", Text = "1B1C1E",
		Muted = "62656A", Accent = "22262B", Glow = "454B53", OnAccent = "F7F6F3", Good = "2B7A54",
		Warn = "96660F", Bad = "BE3238",
	}),
}

local PRESETS = {
	Quick = { Frequency = 6, Damping = 1 }, Snappy = { Frequency = 4.2, Damping = 0.9 },
	Fade = { Frequency = 2.8, Damping = 1 }, Bouncy = { Frequency = 3.4, Damping = 0.68 },
	Morph = { Frequency = 2.5, Damping = 0.86 }, Lazy = { Frequency = 1.1, Damping = 1 },
	Jolt = { Frequency = 5.4, Damping = 0.36 },
}

-- Pure helpers ---------------------------------------------------------------

local function stepSpring(position, velocity, target, frequency, damping, dt)
	local omega = frequency * 2 * math.pi
	local offset = position - target
	local decay = math.exp(-damping * omega * dt)

	if damping >= 1 then
		local blend = velocity + omega * offset
		return target + (offset + blend * dt) * decay, (velocity - omega * blend * dt) * decay
	end

	local damped = omega * math.sqrt(1 - damping * damping)
	local cosine = math.cos(damped * dt)
	local sine = math.sin(damped * dt)
	local nextOffset = offset * cosine + (velocity + damping * omega * offset) / damped * sine
	local nextVelocity = velocity * cosine - (omega * omega * offset + damping * omega * velocity) / damped * sine
	return target + nextOffset * decay, nextVelocity * decay
end

local function snapToStep(value, minimum, maximum, step)
	local snapped = minimum + floor((value - minimum) / step + 0.5) * step
	return clamp(snapped, minimum, maximum)
end

local function formatNumber(value)
	return tostring(floor(value * 1000 + 0.5) / 1000)
end

local function computeScale(viewport)
	if viewport.X <= 0 or viewport.Y <= 0 then
		return 1
	end
	local fit = min(viewport.X / REFERENCE_VIEWPORT.X, viewport.Y / REFERENCE_VIEWPORT.Y)
	return clamp(fit, MIN_SCALE, MAX_SCALE)
end

local function pack(value)
	local kind = typeof(value)
	if kind == "number" then
		return { value }, kind
	elseif kind == "UDim2" then
		return { value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset }, kind
	elseif kind == "Color3" then
		return { value.R, value.G, value.B }, kind
	elseif kind == "Vector2" then
		return { value.X, value.Y }, kind
	elseif kind == "UDim" then
		return { value.Scale, value.Offset }, kind
	end
	error("Vertex cannot animate a value of type " .. kind, 3)
end

local function unpackValue(parts, kind)
	if kind == "number" then
		return parts[1]
	elseif kind == "UDim2" then
		return UDim2.new(parts[1], parts[2], parts[3], parts[4])
	elseif kind == "Color3" then
		return Color3.new(clamp(parts[1], 0, 1), clamp(parts[2], 0, 1), clamp(parts[3], 0, 1))
	elseif kind == "Vector2" then
		return Vector2.new(parts[1], parts[2])
	end
	return UDim.new(parts[1], parts[2])
end

local function measure(text, size, font, maxWidth)
	return TextService:GetTextSize(text, size, font, Vector2.new(maxWidth or 4096, 4096))
end

local function fire(callback, ...)
	if callback then
		task.spawn(callback, ...)
	end
end

local function hover(object, onEnter, onLeave)
	object.MouseEnter:Connect(onEnter)
	object.MouseLeave:Connect(onLeave)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function create(className, properties, children)
	local instance = Instance.new(className)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end
	for property, value in properties do
		if property ~= "Parent" then
			instance[property] = value
		end
	end
	if children then
		for _, child in children do
			child.Parent = instance
		end
	end
	if properties.Parent then
		instance.Parent = properties.Parent
	end
	return instance
end

local function blank(properties, children)
	properties.BackgroundTransparency = 1
	return create("Frame", properties, children)
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function round()
	return create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

-- Motion: interruptible springs ----------------------------------------------

local REST_DISTANCE = 0.0004
local REST_VELOCITY = 0.004

local Motion = {}
Motion.__index = Motion

function Motion.new(reduced)
	return setmetatable({ States = {}, Index = {}, Reduced = reduced }, Motion)
end

function Motion.Driver(initial, apply)
	return { Value = initial, Apply = apply }
end

function Motion:Acquire(object, property)
	local properties = self.Index[object]
	if not properties then
		properties = {}
		self.Index[object] = properties
	end

	local state = properties[property]
	if not state then
		local parts, kind = pack(object[property])
		state = {
			Object = object, Property = property, Kind = kind, IsDriver = type(object) == "table",
			Position = parts, Velocity = table.create(#parts, 0), Target = table.clone(parts),
			Preset = PRESETS.Fade,
		}
		properties[property] = state
		insert(self.States, state)
	end
	return state
end

function Motion:To(object, goals, presetName, delay, onRest)
	local preset = PRESETS[presetName or "Fade"]
	for property, goal in goals do
		local state = self:Acquire(object, property)
		local target = pack(goal)
		state.OnRest = onRest
		onRest = nil

		if delay and delay > 0 and not self.Reduced then
			state.Wait = delay
			state.Pending = { Target = target, Preset = preset }
		else
			state.Wait = nil
			state.Pending = nil
			state.Target = target
			state.Preset = preset
		end
	end
end

function Motion:Kick(object, property, impulse, presetName)
	if self.Reduced then
		return
	end
	local state = self:Acquire(object, property)
	state.Preset = PRESETS[presetName or "Jolt"]
	for index, amount in pack(impulse) do
		state.Velocity[index] += amount
	end
end

function Motion:Forget(object, property)
	local properties = self.Index[object]
	if properties and properties[property] then
		properties[property].Dead = true
		properties[property] = nil
		if next(properties) == nil then
			self.Index[object] = nil
		end
	end
end

function Motion:Set(object, goals)
	for property, value in goals do
		self:Forget(object, property)
		object[property] = value
		if type(object) == "table" then
			object.Apply(value, 0)
		end
	end
end

function Motion:Step(dt)
	local states = self.States
	for index = #states, 1, -1 do
		local state = states[index]
		if not state.Dead then
			if state.Pending then
				state.Wait -= dt
				if state.Wait <= 0 then
					state.Target = state.Pending.Target
					state.Preset = state.Pending.Preset
					state.Pending = nil
				end
			end

			local resting = state.Pending == nil
			local damping = if self.Reduced then 1 else state.Preset.Damping
			local frequency = if self.Reduced then max(state.Preset.Frequency, 6) else state.Preset.Frequency
			for part, target in state.Target do
				local position, velocity =
					stepSpring(state.Position[part], state.Velocity[part], target, frequency, damping, dt)
				state.Position[part] = position
				state.Velocity[part] = velocity
				if math.abs(position - target) > REST_DISTANCE or math.abs(velocity) > REST_VELOCITY then
					resting = false
				end
			end

			local value = unpackValue(if resting then state.Target else state.Position, state.Kind)
			state.Object[state.Property] = value
			if state.IsDriver then
				state.Object.Apply(value, if resting then 0 else state.Velocity[1])
			end

			if resting and not state.Dead then
				self:Forget(state.Object, state.Property)
				if state.OnRest then
					state.OnRest()
				end
			end
		end

		if state.Dead then
			states[index] = states[#states]
			states[#states] = nil
		end
	end
end

-- Skin: every colour is bound to a role, so a theme change can sweep the UI ---

local Skin = {}
Skin.__index = Skin

function Skin.new(motion, colors, clear)
	local self = setmetatable({
		Motion = motion, Palette = colors, Clear = clear, Bound = {}, Gradients = {}, Edges = {}, Panes = {},
	}, Skin)
	local function refresh()
		self:RefreshGradients()
	end
	self.AccentDriver = Motion.Driver(colors.Accent, refresh)
	self.GlowDriver = Motion.Driver(colors.Glow, refresh)
	self.LineDriver = Motion.Driver(colors.Line, refresh)
	return self
end

function Skin:FillSequence()
	return ColorSequence.new(self.AccentDriver.Value, self.GlowDriver.Value)
end

function Skin:EdgeSequence()
	local line = self.LineDriver.Value
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, line),
		ColorSequenceKeypoint.new(0.36, line),
		ColorSequenceKeypoint.new(0.5, line:Lerp(self.AccentDriver.Value, 0.75)),
		ColorSequenceKeypoint.new(0.64, line),
		ColorSequenceKeypoint.new(1, line),
	})
end

function Skin:RefreshGradients()
	local fill = self:FillSequence()
	for gradient in self.Gradients do
		gradient.Color = fill
	end
	local edge = self:EdgeSequence()
	for gradient in self.Edges do
		gradient.Color = edge
	end
end

function Skin:Paint(instance, property, role, presetName)
	local roles = self.Bound[instance]
	if not roles then
		roles = {}
		self.Bound[instance] = roles
		instance.Destroying:Once(function()
			self.Bound[instance] = nil
		end)
	end
	roles[property] = role

	if presetName then
		self.Motion:To(instance, { [property] = self.Palette[role] }, presetName)
	else
		self.Motion:Set(instance, { [property] = self.Palette[role] })
	end
	return instance
end

local function track(registry, gradient, sequence)
	gradient.Color = sequence
	registry[gradient] = true
	gradient.Destroying:Once(function()
		registry[gradient] = nil
	end)
	return gradient
end

function Skin:AccentFill(instance, rotation)
	local roles = self.Bound[instance]
	if roles then
		roles.BackgroundColor3 = nil
	end
	instance.BackgroundColor3 = WHITE
	local gradient = create("UIGradient", { Rotation = rotation or 0, Parent = instance })
	return track(self.Gradients, gradient, self:FillSequence())
end

function Skin:TrackEdge(gradient)
	return track(self.Edges, gradient, self:EdgeSequence())
end

-- Panes follow the opacity setting: transparency = base + share * (1 - opacity).
function Skin:Glass(instance, base, share)
	self.Panes[instance] = { Base = base, Share = share }
	instance.BackgroundTransparency = self:PaneTransparency(instance)
	instance.Destroying:Once(function()
		self.Panes[instance] = nil
	end)
end

function Skin:PaneTransparency(instance)
	local pane = self.Panes[instance]
	return pane.Base + pane.Share * self.Clear
end

function Skin:SetClear(clear)
	self.Clear = clear
	for instance in self.Panes do
		self.Motion:To(instance, { BackgroundTransparency = self:PaneTransparency(instance) }, "Fade")
	end
end

function Skin:Apply(colors, viewportWidth)
	self.Palette = colors
	self.Motion:To(self.AccentDriver, { Value = colors.Accent }, "Fade", 0.1)
	self.Motion:To(self.GlowDriver, { Value = colors.Glow }, "Fade", 0.1)
	self.Motion:To(self.LineDriver, { Value = colors.Line }, "Fade", 0.1)

	for instance, roles in self.Bound do
		local surface = if instance:IsA("GuiObject") then instance else instance.Parent
		local across = 0
		if surface and surface:IsA("GuiObject") and viewportWidth > 0 then
			across = clamp(surface.AbsolutePosition.X / viewportWidth, 0, 1)
		end
		for property, role in roles do
			self.Motion:To(instance, { [property] = colors[role] }, "Fade", across * 0.35)
		end
	end
end

-- Root object ----------------------------------------------------------------

local Vertex = {}
Vertex.__index = Vertex
Vertex.Themes = { "Graphite", "Signal", "Cobalt", "Jade", "Brass", "Crimson", "Paper" }

local Page = {}
Page.__index = Page

local Panel = {}
Panel.__index = Panel

local Control = {}
Control.__index = Control

local Widget = {}
Widget.__index = Widget

local Config = {}
Config.__index = Config

function Vertex.AddTheme(name, palette)
	local complete = table.clone(THEMES.Graphite)
	for role, color in palette do
		complete[role] = color
	end
	complete.AccentText = palette.AccentText or complete.Accent
	if not THEMES[name] then
		insert(Vertex.Themes, name)
	end
	THEMES[name] = complete
end

function Vertex:Connect(signal, handler)
	local connection = signal:Connect(handler)
	insert(self.Connections, connection)
	return connection
end

function Vertex:Paint(...)
	return self.Skin:Paint(...)
end

function Vertex:Put(...)
	self.Motion:Set(...)
end

function Vertex:Kick(...)
	self.Motion:Kick(...)
end

function Vertex:Move(...)
	self.Motion:To(...)
end

function Vertex:Tick(handler)
	self.Tickers[handler] = true
	return function()
		self.Tickers[handler] = nil
	end
end

function Vertex:Every(interval, handler)
	local elapsed = interval
	return self:Tick(function(dt, now)
		elapsed += dt
		if elapsed >= interval then
			elapsed = 0
			handler(now)
		end
	end)
end

function Vertex:Layer(name, order)
	return blank({ Name = name, Size = rel(1, 1), ZIndex = order, Parent = self.Gui })
end

function Vertex:Scaled(instance)
	local scale = create("UIScale", { Scale = self.ScaleFactor, Parent = instance })
	self.Scales[scale] = true
	scale.Destroying:Once(function()
		self.Scales[scale] = nil
	end)
	return scale
end

function Vertex:Text(properties, role)
	local label = create("TextLabel", {
		BackgroundTransparency = 1, Font = BODY_FONT, TextSize = 14, TextXAlignment = ALIGN_LEFT,
		TextYAlignment = Enum.TextYAlignment.Center, Text = "",
	})
	for property, value in properties do
		if property ~= "Parent" then
			label[property] = value
		end
	end
	self:Paint(label, "TextColor3", role or "Text")
	label.Parent = properties.Parent
	return label
end

function Vertex:Hit(properties)
	properties.BackgroundTransparency = properties.BackgroundTransparency or 1
	properties.AutoButtonColor = false
	properties.Text = ""
	return create("TextButton", properties)
end

-- A painted, rounded frame. Glass is { base, share } for surfaces that follow the opacity setting.
function Vertex:Plate(properties, role, radius, glass)
	local plate = create("Frame", properties)
	corner(radius or RADIUS).Parent = plate
	self:Paint(plate, "BackgroundColor3", role)
	if glass then
		self.Skin:Glass(plate, glass[1], glass[2])
	end
	return plate
end

-- A CanvasGroup fades as one image. With CanvasFades = false plain frames are used and fades become slides.
function Vertex:Canvas(properties, children)
	if self.CanvasFades then
		return create("CanvasGroup", properties, children)
	end
	properties.GroupTransparency = nil
	properties.ClipsDescendants = true
	return create("Frame", properties, children)
end

function Vertex:FadeTo(canvas, transparency, presetName, delay, onRest)
	if self.CanvasFades then
		self:Move(canvas, { GroupTransparency = transparency }, presetName, delay, onRest)
	elseif onRest then
		onRest()
	end
end

function Vertex:FadeSet(canvas, transparency)
	if self.CanvasFades then
		self:Put(canvas, { GroupTransparency = transparency })
	end
end

function Vertex:Stroke(parent, role, transparency, thickness)
	local stroke = create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
	})
	self:Paint(stroke, "Color", role)
	stroke.Parent = parent
	return stroke
end

-- A hairline border with a glint of accent light that travels around it.
function Vertex:Edge(parent, thickness)
	local stroke = create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Color = WHITE,
	})
	local gradient = create("UIGradient", { Parent = stroke })
	self.Skin:TrackEdge(gradient)
	self.Edges[gradient] = math.random() * 360
	gradient.Destroying:Once(function()
		self.Edges[gradient] = nil
	end)
	stroke.Parent = parent
	return stroke
end

function Vertex:Hairline(parent, position, size)
	local line = create("Frame", { Name = "Hairline", Position = position, Size = size, ZIndex = 3 })
	self:Paint(line, "BackgroundColor3", "Line")
	line.Parent = parent
	return line
end

function Vertex:Shadow(parent, radius, reach)
	local corners = {}
	for layer = 1, SHADOW_LAYERS do
		local spread = floor(reach * (layer / SHADOW_LAYERS) ^ 1.5 + 0.5)
		local shape = corner(radius + spread)
		insert(corners, { Corner = shape, Spread = spread })
		create("Frame", {
			Name = "Shadow", AnchorPoint = CENTER, Position = UDim2.new(0.5, 0, 0.5, floor(reach * 0.35)),
			Size = UDim2.new(1, spread * 2, 1, spread * 2), BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.955, ZIndex = 0, Parent = parent,
		}, { shape })
	end
	return corners
end

-- The brand mark: an outlined diamond around a solid one.
function Vertex:Mark(parent, size, role)
	local mark = blank({ Name = "Mark", AnchorPoint = CENTER, Size = px(size, size) })
	local outer = blank({
		Name = "Outer", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = rel(0.64, 0.64), Rotation = 45,
		Parent = mark,
	}, { corner(2) })
	self:Stroke(outer, role or "Accent", 0, 1.5)
	self:Plate({
		Name = "Inner", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = rel(0.28, 0.28), Rotation = 45,
		Parent = mark,
	}, role or "Accent", 1)
	mark.Parent = parent
	return mark
end

-- The mark, or an image of your own. False leaves the spot empty.
function Vertex:Brand(parent, logo, size)
	if logo == nil then
		return self:Mark(parent, size)
	end
	local brand = blank({ Name = "Mark", AnchorPoint = CENTER, Size = px(size, size), Parent = parent })
	if logo then
		create("ImageLabel", {
			Size = rel(1, 1), BackgroundTransparency = 1, Image = logo, ScaleType = Enum.ScaleType.Fit,
			Parent = brand,
		})
	end
	return brand
end

-- Icons are drawn from strokes on a 16 x 16 grid, so the library needs no image assets.
local ICONS = {
	Home = { { "Line", 2, 8, 8, 2.6 }, { "Line", 8, 2.6, 14, 8 }, { "Line", 4, 7, 4, 13.4 }, { "Line", 12, 7, 12, 13.4 }, { "Line", 4, 13.4, 12, 13.4 } },
	Sliders = { { "Line", 2, 4, 14, 4 }, { "Line", 2, 8, 14, 8 }, { "Line", 2, 12, 14, 12 }, { "Dot", 5, 4, 2 }, { "Dot", 11, 8, 2 }, { "Dot", 7, 12, 2 } },
	Grid = { { "Box", 2.5, 2.5, 4.5, 4.5, 1 }, { "Box", 9, 2.5, 4.5, 4.5, 1 }, { "Box", 2.5, 9, 4.5, 4.5, 1 }, { "Box", 9, 9, 4.5, 4.5, 1 } },
	World = { { "Ring", 8, 8, 5.8 }, { "Line", 2.4, 8, 13.6, 8 }, { "Box", 5.4, 2.2, 5.2, 11.6, 2.6 } },
	Settings = {
		{ "Ring", 8, 8, 3 },
		{ "Line", 8, 1.6, 8, 3.4 },
		{ "Line", 8, 12.6, 8, 14.4 },
		{ "Line", 1.6, 8, 3.4, 8 },
		{ "Line", 12.6, 8, 14.4, 8 },
		{ "Line", 3.5, 3.5, 4.8, 4.8 },
		{ "Line", 11.2, 11.2, 12.5, 12.5 },
		{ "Line", 12.5, 3.5, 11.2, 4.8 },
		{ "Line", 4.8, 11.2, 3.5, 12.5 },
	},
	Chart = { { "Line", 2.4, 13.4, 13.6, 13.4 }, { "Line", 4.6, 10.8, 4.6, 8 }, { "Line", 8, 10.8, 8, 3.2 }, { "Line", 11.4, 10.8, 11.4, 5.8 } },
	User = { { "Ring", 8, 5, 2.6 }, { "Box", 3, 10, 10, 3.6, 1.8 } },
	Terminal = { { "Line", 2.8, 4, 6.8, 8 }, { "Line", 6.8, 8, 2.8, 12 }, { "Line", 8.4, 12, 13.2, 12 } },
	Layers = {
		{ "Line", 8, 2.2, 14, 5.6 },
		{ "Line", 14, 5.6, 8, 9 },
		{ "Line", 8, 9, 2, 5.6 },
		{ "Line", 2, 5.6, 8, 2.2 },
		{ "Line", 2, 9.6, 8, 13 },
		{ "Line", 8, 13, 14, 9.6 },
	},
	Target = { { "Ring", 8, 8, 5 }, { "Dot", 8, 8, 1.4 }, { "Line", 8, 1.2, 8, 4 }, { "Line", 8, 12, 8, 14.8 }, { "Line", 1.2, 8, 4, 8 }, { "Line", 12, 8, 14.8, 8 } },
	Lock = { { "Box", 3.4, 7.2, 9.2, 6.4, 1.6 }, { "Line", 5.4, 7, 5.4, 4.4 }, { "Line", 10.6, 7, 10.6, 4.4 }, { "Line", 5.4, 3.6, 10.6, 3.6 } },
	Eye = {
		{ "Line", 1.8, 8, 5, 4.8 },
		{ "Line", 5, 4.8, 11, 4.8 },
		{ "Line", 11, 4.8, 14.2, 8 },
		{ "Line", 14.2, 8, 11, 11.2 },
		{ "Line", 11, 11.2, 5, 11.2 },
		{ "Line", 5, 11.2, 1.8, 8 },
		{ "Dot", 8, 8, 1.8 },
	},
	Search = { { "Ring", 7, 7, 4.2 }, { "Line", 10.2, 10.2, 13.6, 13.6 } },
	Close = { { "Line", 4, 4, 12, 12 }, { "Line", 12, 4, 4, 12 } },
	Expand = { { "Line", 9.6, 3, 13, 3 }, { "Line", 13, 3, 13, 6.4 }, { "Line", 6.4, 13, 3, 13 }, { "Line", 3, 13, 3, 9.6 } },
	Sidebar = { { "Box", 2.4, 3, 11.2, 10, 1.6 }, { "Line", 6.4, 3.4, 6.4, 12.6 } },
	Check = { { "Line", 3.2, 8.4, 6.6, 11.8 }, { "Line", 6.6, 11.8, 12.8, 4.6 } },
	ChevronDown = { { "Line", 4.4, 6.4, 8, 10 }, { "Line", 8, 10, 11.6, 6.4 } },
	ChevronRight = { { "Line", 6.4, 4.4, 10, 8 }, { "Line", 10, 8, 6.4, 11.6 } },
	Plus = { { "Line", 8, 3.6, 8, 12.4 }, { "Line", 3.6, 8, 12.4, 8 } },
	Minus = { { "Line", 3.6, 8, 12.4, 8 } },
}
Vertex.Icons = ICONS

local Icon = {}
Icon.__index = Icon

function Icon:Tint(role, presetName)
	for _, part in self.Parts do
		self.Skin:Paint(part.Instance, part.Property, role, presetName)
	end
end

function Vertex:Icon(parent, name, size, position, role)
	local frame = blank({
		Name = "Icon", AnchorPoint = CENTER, Position = position, Size = px(size, size), ZIndex = 3,
	})
	local icon = setmetatable({ Frame = frame, Parts = {}, Skin = self.Skin }, Icon)
	local shapes = ICONS[name]
	if not shapes then
		local image = create("ImageLabel", {
			Size = rel(1, 1), BackgroundTransparency = 1, Image = name, Parent = frame,
		})
		insert(icon.Parts, { Instance = image, Property = "ImageColor3" })
	else
		local unit = size / 16
		for _, shape in shapes do
			local kind = shape[1]
			if kind == "Line" then
				local deltaX = shape[4] - shape[2]
				local deltaY = shape[5] - shape[3]
				local line = create("Frame", {
					AnchorPoint = CENTER,
					Position = rel((shape[2] + shape[4]) / 32, (shape[3] + shape[5]) / 32),
					Size = px(math.sqrt(deltaX * deltaX + deltaY * deltaY) * unit + 1, 1.5),
					Rotation = math.deg(math.atan2(deltaY, deltaX)), Parent = frame,
				})
				insert(icon.Parts, { Instance = line, Property = "BackgroundColor3" })
			elseif kind == "Dot" then
				local dot = create("Frame", {
					AnchorPoint = CENTER, Position = rel(shape[2] / 16, shape[3] / 16),
					Size = px(shape[4] * 2 * unit, shape[4] * 2 * unit), ZIndex = 2, Parent = frame,
				}, { round() })
				insert(icon.Parts, { Instance = dot, Property = "BackgroundColor3" })
			else
				local isRing = kind == "Ring"
				local box = blank({
					AnchorPoint = if isRing then CENTER else Vector2.zero,
					Position = rel(shape[2] / 16, shape[3] / 16),
					Size = if isRing
						then px(shape[4] * 2 * unit, shape[4] * 2 * unit)
						else px(shape[4] * unit, shape[5] * unit),
					Parent = frame,
				}, { if isRing then round() else corner(shape[6] * unit) })
				local stroke = create("UIStroke", { Thickness = 1.5, Parent = box })
				insert(icon.Parts, { Instance = stroke, Property = "Color" })
			end
		end
	end
	icon:Tint(role or "Muted")
	frame.Parent = parent
	return icon
end

-- Effects --------------------------------------------------------------------

function Vertex:Sheen(parent, radius)
	local gradient = create("UIGradient", {
		Rotation = 14, Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			keypoint(0, 1),
			keypoint(0.42, 1),
			keypoint(0.5, 0.72),
			keypoint(0.58, 1),
			keypoint(1, 1),
		}),
	})
	local overlay = create("Frame", {
		Name = "Sheen", Size = rel(1, 1), BackgroundColor3 = WHITE, Visible = false, ZIndex = 4,
		Parent = parent,
	}, { corner(radius), gradient })

	return function()
		if self.Motion.Reduced then
			return
		end
		overlay.Visible = true
		self:Put(gradient, { Offset = Vector2.new(-1, 0) })
		self:Move(gradient, { Offset = Vector2.new(1, 0) }, "Lazy", nil, function()
			overlay.Visible = false
		end)
	end
end

-- A soft band of light that follows the cursor across a surface.
function Vertex:Spotlight(parent, radius)
	local gradient = create("UIGradient", {
		Transparency = NumberSequence.new({
			keypoint(0, 1),
			keypoint(0.2, 1),
			keypoint(0.5, 0.92),
			keypoint(0.8, 1),
			keypoint(1, 1),
		}),
	})
	local light = blank({ Name = "Spotlight", Size = rel(1, 1), Parent = parent }, { corner(radius), gradient })
	self:Paint(light, "BackgroundColor3", "Text")

	hover(parent, function()
		self:Move(light, { BackgroundTransparency = 0 }, "Fade")
	end, function()
		self:Move(light, { BackgroundTransparency = 1 }, "Fade")
	end)
	parent.MouseMoved:Connect(function(x)
		local width = parent.AbsoluteSize.X
		if width > 0 then
			local ratio = clamp((x - parent.AbsolutePosition.X) / width, 0, 1)
			self:Move(gradient, { Offset = Vector2.new(ratio - 0.5, 0) }, "Snappy")
		end
	end)
end

-- A disc of light that spreads from the click and stays inside the surface it was made on.
function Vertex:Ripple(surface, input)
	if self.Motion.Reduced then
		return
	end
	local origin = surface.AbsolutePosition
	local size = surface.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local disc = create("Frame", {
		Name = "Ripple", AnchorPoint = CENTER,
		Position = rel((input.Position.X - origin.X) / size.X, (input.Position.Y - origin.Y) / size.Y),
		Size = px(0, 0), BackgroundTransparency = 0.82, ZIndex = 1,
	}, { round() })
	self:Paint(disc, "BackgroundColor3", "Text")
	disc.Parent = surface
	local reach = size.X * 2.1 / self.ScaleFactor
	self:Move(disc, { Size = px(reach, reach) }, "Lazy")
	self:Move(disc, { BackgroundTransparency = 1 }, "Lazy", nil, function()
		disc:Destroy()
	end)
end

-- A ring that expands from a point on the screen.
function Vertex:Pulse(position, radius)
	if self.Motion.Reduced or self.PulseCount >= MAX_PULSES then
		return
	end
	self.PulseCount += 1
	local origin = self.EffectLayer.AbsolutePosition
	local ring = blank({
		Name = "Pulse", AnchorPoint = CENTER, Position = px(position.X - origin.X, position.Y - origin.Y),
		Size = px(4, 4), Parent = self.EffectLayer,
	}, { round() })
	local stroke = self:Stroke(ring, "Accent", 0.25, 1.5)
	self:Move(ring, { Size = px(radius * 2, radius * 2) }, "Fade")
	self:Move(stroke, { Transparency = 1 }, "Lazy", nil, function()
		self.PulseCount -= 1
		ring:Destroy()
	end)
end

function Vertex:PulseFrom(instance, radius)
	self:Pulse(instance.AbsolutePosition + instance.AbsoluteSize / 2, radius)
end

local DECODE_GLYPHS = "ABCDEFGHKLMNPRSTUVXYZ0123456789/<>#%"

-- Letters flicker through random glyphs and lock in from left to right.
function Vertex:Decode(label, text)
	local running = self.Decoding[label]
	if running then
		running()
		self.Decoding[label] = nil
	end
	if self.Motion.Reduced or utf8.len(text) ~= #text then
		label.Text = text
		return
	end
	local elapsed = 0
	local duration = 0.16 + #text * 0.018
	local stop
	stop = self:Tick(function(dt)
		elapsed += dt
		local locked = floor(elapsed / duration * #text)
		if locked >= #text then
			label.Text = text
			stop()
			self.Decoding[label] = nil
			return
		end
		local pieces = { string.sub(text, 1, locked) }
		for index = locked + 1, #text do
			local pick = math.random(1, #DECODE_GLYPHS)
			local original = string.sub(text, index, index)
			insert(pieces, if original == " " then " " else string.sub(DECODE_GLYPHS, pick, pick))
		end
		label.Text = table.concat(pieces)
	end)
	self.Decoding[label] = stop
end

-- Input ----------------------------------------------------------------------

local KEY_ALIASES = {
	MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3", LeftControl = "LCtrl",
	RightControl = "RCtrl", LeftShift = "LShift", RightShift = "RShift",
}

function Vertex:KeyName(key)
	if not key then
		return "None"
	end
	return KEY_ALIASES[key.Name] or key.Name
end

local function matchesKey(key, input)
	if not key then
		return false
	end
	return input.KeyCode == key or input.UserInputType == key
end

local function drives(binding, state)
	binding.State = state
	binding.OnState(state)
end

function Vertex:NewBinding(name, key, mode, onState)
	local binding = { Name = name, Key = key, Mode = mode or "Press", State = false, Listed = true, OnState = onState }
	insert(self.Bindings, binding)
	if binding.Mode == "Always" then
		drives(binding, true)
	end
	return binding
end

function Vertex:SetBinding(binding, key, mode)
	if binding.State and (binding.Mode == "Hold" or binding.Mode == "Always") then
		drives(binding, false)
	end
	binding.Key = key
	binding.Mode = mode
	if mode == "Always" then
		drives(binding, true)
	end
end

function Vertex:ReleaseHeldKeys()
	for _, binding in self.Bindings do
		if binding.Mode == "Hold" and binding.State then
			drives(binding, false)
		end
	end
end

function Vertex:BeginDrag(input, onMove, onEnd)
	self:EndDrag()
	self.Drag = { Input = input, Move = onMove, End = onEnd }
	onMove(input.Position)
end

function Vertex:EndDrag()
	local drag = self.Drag
	if drag then
		self.Drag = nil
		if drag.End then
			drag.End()
		end
	end
end

function Vertex:StopListening()
	local listener = self.Listening
	if listener then
		self.Listening = nil
		listener.Cancel()
	end
end

function Vertex:HandleListening(input)
	local listener = self.Listening
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Keyboard then
		self.Listening = nil
		if input.KeyCode == Enum.KeyCode.Escape then
			listener.Cancel()
		elseif input.KeyCode == Enum.KeyCode.Backspace then
			listener.Commit(nil)
		else
			listener.Commit(input.KeyCode)
		end
	elseif kind == Enum.UserInputType.MouseButton2 or kind == Enum.UserInputType.MouseButton3 then
		self.Listening = nil
		listener.Commit(kind)
	elseif isPress(input) then
		self:StopListening()
	end
end

function Vertex:BindInput()
	self:Connect(UserInputService.InputBegan, function(input, processed)
		if self.Waiting then
			return
		end
		if self.Listening then
			self:HandleListening(input)
			return
		end
		if self.Palette and self.Palette.HandleKey(input.KeyCode) then
			return
		end
		if self.ActiveMenu and input.KeyCode == Enum.KeyCode.Escape then
			self.ActiveMenu.Close()
			return
		end
		if processed or UserInputService:GetFocusedTextBox() then
			return
		end
		if
			input.KeyCode == Enum.KeyCode.K
			and (
				UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			)
		then
			self:OpenPalette()
			return
		end
		if matchesKey(self.ToggleKey, input) then
			self:SetOpen(not self.Open)
			return
		end
		for _, binding in table.clone(self.Bindings) do
			if matchesKey(binding.Key, input) then
				if binding.Mode == "Press" then
					binding.OnState(true)
				elseif binding.Mode == "Toggle" then
					drives(binding, not binding.State)
				elseif binding.Mode == "Hold" and not binding.State then
					drives(binding, true)
				end
			end
		end
	end)

	self:Connect(UserInputService.InputChanged, function(input)
		local drag = self.Drag
		if not drag then
			return
		end
		local followsMouse = input.UserInputType == Enum.UserInputType.MouseMovement
			and drag.Input.UserInputType == Enum.UserInputType.MouseButton1
		if followsMouse or input == drag.Input then
			drag.Move(input.Position)
		end
	end)

	self:Connect(UserInputService.InputEnded, function(input)
		for _, binding in table.clone(self.Bindings) do
			if binding.Mode == "Hold" and binding.State and matchesKey(binding.Key, input) then
				drives(binding, false)
			end
		end
		local drag = self.Drag
		if drag and isPress(input) and input.UserInputType == drag.Input.UserInputType then
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input == drag.Input then
				self:EndDrag()
			end
		end
	end)

	self:Connect(UserInputService.WindowFocusReleased, function()
		self:EndDrag()
		self:ReleaseHeldKeys()
	end)
end

-- Window ---------------------------------------------------------------------

function Vertex:Viewport()
	return self.Screen.AbsoluteSize
end

function Vertex:RefreshScale()
	self.ScaleFactor = computeScale(self:Viewport()) * self.UserScale
	for scale in self.Scales do
		self:Move(scale, { Scale = self.ScaleFactor }, "Fade")
	end
	self:FitWindow(if self.Maximized then self:LargestWindow() else self.PreferredSize)
	if self.Shell then
		self:Move(self.Shell, { Position = self:ShellPosition() }, "Morph")
	end
	for _, widget in self.Widgets do
		widget:Place(widget.Ratio, "Morph")
	end
end

function Vertex:ShellPosition()
	if not self.Open then
		return UDim2.new(0.5, 0, 0, self.TopInset + 8 + PILL_HEIGHT * self.ScaleFactor / 2)
	end
	local viewport = self:Viewport()
	local limitX = max((viewport.X - self.WindowSize.X * self.ScaleFactor) / 2, 0)
	local limitY = max((viewport.Y - self.WindowSize.Y * self.ScaleFactor) / 2, 0)
	self.WindowOffset = Vector2.new(
		clamp(self.WindowOffset.X, -limitX, limitX),
		clamp(self.WindowOffset.Y, -limitY, limitY)
	)
	return UDim2.new(0.5, self.WindowOffset.X, 0.5, self.WindowOffset.Y)
end

function Vertex:BuildShell(title)
	local keyName = self:KeyName(self.ToggleKey)
	self.TitleWidth = ceil(measure(title, 16, DISPLAY_FONT).X)
	local chipWidth = ceil(measure(keyName, 12, MONO_FONT).X) + 14
	self.PillSize = Vector2.new(42 + self.TitleWidth + 16 + chipWidth + 10, PILL_HEIGHT)

	local shell = blank({
		Name = "Shell", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = px(0, 0),
		Parent = self.MenuLayer,
	})
	self.Shell = shell
	self:Scaled(shell)
	self:Shadow(shell, WINDOW_RADIUS, 30)

	local surface = self:Plate({
		Name = "Surface", Size = rel(1, 1), Active = true, ClipsDescendants = true,
	}, "Base", WINDOW_RADIUS, { 0, 1 })
	self:Edge(surface, 1)
	surface.Parent = shell

	local aura = create("Frame", {
		Name = "Aura", Size = rel(1, 1), ZIndex = 0, Parent = surface,
	}, { corner(WINDOW_RADIUS) })
	self.Aura = self.Skin:AccentFill(aura, 60)
	self.Aura.Transparency = NumberSequence.new({
		keypoint(0, 0.86),
		keypoint(0.35, 0.97),
		keypoint(0.7, 1),
		keypoint(1, 0.95),
	})

	local content = blank({
		Name = "Content", Size = px(self.WindowSize.X, self.WindowSize.Y), Visible = false, Parent = surface,
	})
	self.Content = content

	-- ClipsDescendants clips to a rectangle, so the content shrinks with the shell to stay inside its round corners.
	local contentScale = create("UIScale", { Parent = content })
	shell:GetPropertyChangedSignal("Size"):Connect(function()
		local size = shell.Size
		local fit = min(size.X.Offset / self.WindowSize.X, size.Y.Offset / self.WindowSize.Y)
		contentScale.Scale = clamp(fit, 0.05, 1)
	end)

	self.Logo = self:Brand(surface, self.LogoImage, 22)
	self.Logo.Position = px(22, PILL_HEIGHT / 2)
	self.Logo.ZIndex = 60
	self.TitleLabel = self:Text({
		Name = "WindowTitle", AnchorPoint = Vector2.new(0, 0.5), Position = px(42, PILL_HEIGHT / 2),
		Size = px(self.TitleWidth + 4, 24), Font = DISPLAY_FONT, TextSize = 16, Text = title, ZIndex = 60,
		Parent = surface,
	})

	local chip = self:Plate({
		Name = "KeyChip", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, PILL_HEIGHT / 2),
		Size = px(chipWidth, 22), BackgroundTransparency = 1, ZIndex = 60,
	}, "Raised", 6)
	chip.Parent = surface
	self.KeyChip = chip
	self.KeyLabel = self:Text({
		Size = rel(1, 1), Font = MONO_FONT, TextSize = 12, TextTransparency = 1,
		TextXAlignment = ALIGN_CENTER, Text = keyName, Parent = chip,
	}, "Muted")

	self.PillHit = self:Hit({ Name = "PillHit", Size = rel(1, 1), ZIndex = 70, Parent = surface })
	self.PillHit.MouseEnter:Connect(function()
		self:Move(self.Logo, { Rotation = self.Logo.Rotation + 90 }, "Bouncy")
	end)
	self.PillHit.Activated:Connect(function()
		self:SetOpen(true)
	end)

	self:BuildHeader(content)
	self:BuildRail(content)
	self:BuildGrip(content)
	self:Tick(function(_, now)
		if self.Motion.Reduced then
			return
		end
		for gradient, phase in self.Edges do
			gradient.Rotation = (now * 26 + phase) % 360
		end
		if content.Visible then
			self.Aura.Rotation = 60 + math.sin(now * 0.3) * 30
		end
	end)
end

function Vertex:HeaderButton(header, name, offset, onPress, hoverRole)
	local button = self:Hit({
		Name = name, AnchorPoint = CENTER, Position = UDim2.new(1, -offset, 0.5, 0), Size = px(30, 30),
		ZIndex = 5,
	})
	corner(8).Parent = button
	self:Paint(button, "BackgroundColor3", hoverRole or "Raised")
	local icon = self:Icon(button, name, 14, rel(0.5, 0.5))
	button.Parent = header
	hover(button, function()
		self:Move(button, { BackgroundTransparency = 0 }, "Quick")
		self:Move(icon.Frame, { Size = px(16, 16) }, "Bouncy")
		icon:Tint(if hoverRole then "Base" else "Text", "Quick")
	end, function()
		self:Move(button, { BackgroundTransparency = 1 }, "Fade")
		self:Move(icon.Frame, { Size = px(14, 14) }, "Bouncy")
		icon:Tint("Muted", "Fade")
	end)
	button.Activated:Connect(onPress)
	return button, icon
end

-- The header belongs to the page: a large title, its description, and the window buttons.
function Vertex:BuildHeader(content)
	local header = self:Canvas({
		Name = "Header", Position = px(RAIL_WIDE, 0), Size = UDim2.new(1, -RAIL_WIDE, 0, HEADER_HEIGHT),
		BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 2, Parent = content,
	})
	self.HeaderCanvas = header
	self.PageTitle = self:Text({
		Name = "PageTitle", Position = px(PAGE_MARGIN + 2, 15), Size = UDim2.new(1, -350, 0, 26),
		Font = DISPLAY_FONT, TextSize = 22, TextTruncate = ELLIPSIS, Parent = header,
	})
	self.PageDescription = self:Text({
		Name = "PageDescription", Position = px(PAGE_MARGIN + 2, 41), Size = UDim2.new(1, -350, 0, 16),
		TextSize = 13, TextTruncate = ELLIPSIS, Parent = header,
	}, "Muted")

	local grab = self:Hit({ Name = "Grab", Size = rel(1, 1), Parent = header })
	self.Grab = grab
	self:DragsWindow(grab)

	self:HeaderButton(header, "Close", 28, function()
		self:SetOpen(false)
	end, "Bad")
	self:HeaderButton(header, "Expand", 60, function()
		self:SetMaximized(not self.Maximized)
	end)
	self:HeaderButton(header, "Sidebar", 92, function()
		self:SetRailCollapsed(not self.RailCollapsed)
	end)

	local field = self:Hit({
		Name = "PaletteButton", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -118, 0.5, 0),
		Size = px(190, 32), BackgroundTransparency = 0, ZIndex = 5,
	})
	corner(8).Parent = field
	self:Paint(field, "BackgroundColor3", "Surface")
	self.Skin:Glass(field, 0.1, 0.8)
	local ring = self:Stroke(field, "Line", 0.3)
	local lens = self:Icon(field, "Search", 14, px(17, 16))
	self:Text({
		Position = px(32, 0), Size = UDim2.new(1, -80, 1, 0), TextSize = 13, Text = "Search", Parent = field,
	}, "Muted")
	self:Text({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -11, 0, 0), Size = UDim2.new(0, 50, 1, 0),
		Font = MONO_FONT, TextSize = 11, TextXAlignment = ALIGN_RIGHT, Text = "Ctrl K", Parent = field,
	}, "Muted")
	field.Parent = header
	hover(field, function()
		self:Paint(ring, "Color", "Muted", "Quick")
		lens:Tint("Text", "Quick")
	end, function()
		self:Paint(ring, "Color", "Line", "Fade")
		lens:Tint("Muted", "Fade")
	end)
	field.Activated:Connect(function()
		self:OpenPalette()
	end)
end

-- Dragging moves the window, a double click maximizes it.
function Vertex:DragsWindow(area)
	local lastPress = 0
	area.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local now = os.clock()
		if now - lastPress < 0.32 then
			lastPress = 0
			self:SetMaximized(not self.Maximized)
			return
		end
		lastPress = now
		local grabbed = Vector2.new(input.Position.X, input.Position.Y)
		local startOffset = self.WindowOffset
		self:BeginDrag(input, function(position)
			if self.Open then
				self.WindowOffset = startOffset + Vector2.new(position.X, position.Y) - grabbed
				self:Move(self.Shell, { Position = self:ShellPosition() }, "Snappy")
			end
		end)
	end)
end

-- The sidebar is a card of its own inside the window: brand, pages, status and player.
function Vertex:BuildRail(content)
	local rail = self:Canvas({
		Name = "RailCanvas", Position = px(RAIL_INSET, RAIL_INSET),
		Size = UDim2.new(0, RAIL_WIDE - RAIL_INSET, 1, -RAIL_INSET * 2), GroupTransparency = 1, ZIndex = 2,
		Parent = content,
	}, { corner(RADIUS) })
	self:Paint(rail, "BackgroundColor3", "Surface")
	self.Skin:Glass(rail, 0.25, 0.7)
	self:Stroke(rail, "Line", 0.45)
	self.RailCanvas = rail
	self:DragsWindow(self:Hit({ Name = "RailGrab", Size = UDim2.new(1, 0, 0, RAIL_TOP), Parent = rail }))

	self.Rail = create("ScrollingFrame", {
		Name = "Rail", Position = px(0, RAIL_TOP), Size = UDim2.new(1, 0, 1, -RAIL_TOP - 96),
		BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = rail,
	})
	self.Highlight = self:Plate({
		Name = "Highlight", Size = UDim2.new(1, -12, 0, RAIL_ITEM), Visible = false,
	}, "Raised", 9, { 0.1, 0.6 })
	self.Highlight.Parent = self.Rail
	self.PlayHighlightSheen = self:Sheen(self.Highlight, 9)
	local function applyHighlight()
		local top = self.HighlightTop.Value
		self.Highlight.Position = px(6, top)
		self.Highlight.Size = UDim2.new(1, -12, 0, max(self.HighlightBottom.Value - top, 10))
	end
	self.HighlightTop = Motion.Driver(0, applyHighlight)
	self.HighlightBottom = Motion.Driver(RAIL_ITEM, applyHighlight)

	-- Status and player sit at the bottom of the card.
	local light = create("Frame", {
		Name = "Light", AnchorPoint = CENTER, Position = UDim2.new(0, 29, 1, -76), Size = px(6, 6),
	}, { round() })
	self:Paint(light, "BackgroundColor3", "Good")
	light.Parent = rail
	self.StatusLight = light
	self.StatusLabel = self:Text({
		Position = UDim2.new(0, 46, 1, -86), Size = UDim2.new(1, -54, 0, 20), TextSize = 12,
		TextTruncate = ELLIPSIS, Text = "Ready", Parent = rail,
	}, "Muted")
	self:Hairline(rail, UDim2.new(0, 12, 1, -58), UDim2.new(1, -24, 0, 1)).BackgroundTransparency = 0.4

	local player = Players.LocalPlayer
	local avatar = self:Avatar(rail, 32)
	avatar.AnchorPoint = CENTER
	avatar.Position = UDim2.new(0, 29, 1, -29)
	local name = self:Text({
		Position = UDim2.new(0, 54, 1, -46), Size = UDim2.new(1, -62, 0, 18), Font = STRONG_FONT,
		TextTruncate = ELLIPSIS, Text = player.DisplayName, Parent = rail,
	})
	local handle = self:Text({
		Position = UDim2.new(0, 54, 1, -28), Size = UDim2.new(1, -62, 0, 15), TextSize = 12,
		TextTruncate = ELLIPSIS, Text = "@" .. player.Name, Parent = rail,
	}, "Muted")

	self.RailFading = { name, handle, self.StatusLabel }
	self.RailWidth = Motion.Driver(RAIL_WIDE, function(width)
		rail.Size = UDim2.new(0, width - RAIL_INSET, 1, -RAIL_INSET * 2)
		self.HeaderCanvas.Position = px(width, 0)
		self.HeaderCanvas.Size = UDim2.new(1, -width, 0, HEADER_HEIGHT)
		local hidden = 1 - clamp((width - RAIL_NARROW) / (RAIL_WIDE - RAIL_NARROW), 0, 1)
		for _, label in self.RailFading do
			label.TextTransparency = hidden
		end
		if self.Open then
			self.Motion:Forget(self.TitleLabel, "TextTransparency")
			self.TitleLabel.TextTransparency = hidden
		end
		for _, page in self.Tabs do
			page:PlaceRoot(width)
		end
	end)
end

-- Keeps a settings control in step when the same thing is changed from somewhere else.
function Vertex:Sync(flag, value)
	local control = self.Flags[flag]
	if control then
		control:Set(value, true)
	end
end

function Vertex:SetRailCollapsed(collapsed)
	self.RailCollapsed = collapsed
	self:Sync("Vertex.Compact", collapsed)
	self:Move(self.RailWidth, { Value = if collapsed then RAIL_NARROW else RAIL_WIDE }, "Morph")
	for _, page in self.Tabs do
		page:Arrange("Morph")
	end
end

function Vertex:RailSpace()
	return if self.RailCollapsed then RAIL_NARROW else RAIL_WIDE
end

function Vertex:SetStatus(text, role)
	self:Decode(self.StatusLabel, text)
	self:Paint(self.StatusLight, "BackgroundColor3", role or "Good", "Quick")
	self:Put(self.StatusLight, { Size = px(12, 12) })
	self:Move(self.StatusLight, { Size = px(6, 6) }, "Bouncy")
end

function Vertex:Avatar(parent, size)
	local avatar = create("ImageLabel", {
		Name = "Avatar", Size = px(size, size),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", Players.LocalPlayer.UserId),
	}, { corner(9) })
	self:Paint(avatar, "BackgroundColor3", "Raised")
	avatar.Parent = parent
	return avatar
end

function Vertex:BuildGrip(content)
	local grip = self:Hit({
		Name = "Grip", AnchorPoint = Vector2.new(1, 1), Position = rel(1, 1), Size = px(22, 22), ZIndex = 5,
		Parent = content,
	})
	local lines = {}
	for index, length in { 11, 5 } do
		local line = create("Frame", {
			AnchorPoint = CENTER, Position = px(12 + index * 1.5, 12 + index * 1.5), Size = px(length, 1.5),
			Rotation = -45,
		})
		self:Paint(line, "BackgroundColor3", "Muted")
		line.Parent = grip
		insert(lines, line)
	end
	local function lit(active)
		for index, line in lines do
			self:Paint(line, "BackgroundColor3", if active then "Accent" else "Muted", "Quick")
			local length = (if index == 1 then 11 else 5) + (if active then 3 else 0)
			self:Move(line, { Size = px(length, 1.5) }, "Bouncy")
		end
	end
	hover(grip, function()
		lit(true)
	end, function()
		lit(false)
	end)
	grip.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local grabbed = Vector2.new(input.Position.X, input.Position.Y)
		local startSize = self.WindowSize
		local startOffset = self.WindowOffset
		self.Maximized = false
		self:BeginDrag(input, function(position)
			local moved = (Vector2.new(position.X, position.Y) - grabbed) / self.ScaleFactor
			self:SetWindowSize(startSize + moved)
			self.WindowOffset = startOffset + (self.WindowSize - startSize) * (self.ScaleFactor / 2)
			self:Move(self.Shell, { Position = self:ShellPosition() }, "Quick")
		end)
	end)
end

function Vertex:LargestWindow()
	local viewport = self:Viewport() / self.ScaleFactor
	return Vector2.new(viewport.X - 48, viewport.Y - 48)
end

function Vertex:SetWindowSize(size)
	self:FitWindow(size)
	self.PreferredSize = self.WindowSize
end

-- Fits a size to the screen without forgetting the size the user picked.
function Vertex:FitWindow(size)
	local viewport = self:Viewport() / self.ScaleFactor
	self.WindowSize = Vector2.new(
		clamp(size.X, MIN_WINDOW.X, max(viewport.X - 32, MIN_WINDOW.X)),
		clamp(size.Y, MIN_WINDOW.Y, max(viewport.Y - 32, MIN_WINDOW.Y))
	)
	self.Content.Size = px(self.WindowSize.X, self.WindowSize.Y)
	if self.Open then
		self:Move(self.Shell, { Size = self.Content.Size }, "Quick")
	end
	for _, page in self.Tabs do
		page:Arrange("Snappy")
	end
end

function Vertex:SetMaximized(maximized)
	self:EndDrag()
	self.Maximized = maximized
	self:FitWindow(if maximized then self:LargestWindow() else self.PreferredSize)
	self:Move(self.Shell, { Size = self.Content.Size, Position = self:ShellPosition() }, "Morph")
end

-- The closed bar without its intro, for when the loading card has just turned into it.
function Vertex:ShowBar()
	self:Put(self.Shell, { Size = px(self.PillSize.X, self.PillSize.Y), Position = self:ShellPosition() })
	self:Move(self.KeyChip, { BackgroundTransparency = 0 }, "Fade")
	self:Move(self.KeyLabel, { TextTransparency = 0 }, "Fade")
	self:PulseFrom(self.Shell, 150)
end

function Vertex:PlayIntro()
	local motion = self.Motion
	motion:To(self.Shell, { Size = px(PILL_HEIGHT, PILL_HEIGHT) }, "Morph", 0.1)
	motion:Set(self.Logo, { Position = px(PILL_HEIGHT / 2, PILL_HEIGHT / 2), Rotation = -270 })
	motion:To(self.Logo, { Rotation = 0 }, "Morph", 0.15)
	motion:To(self.Shell, { Size = px(self.PillSize.X, self.PillSize.Y) }, "Morph", 0.75)
	motion:To(self.Logo, { Position = px(22, PILL_HEIGHT / 2) }, "Morph", 0.75)
	motion:To(self.KeyChip, { BackgroundTransparency = 0 }, "Fade", 0.95)
	motion:To(self.KeyLabel, { TextTransparency = 0 }, "Fade", 0.95)
	motion:To(self.Shell, { Position = self:ShellPosition() }, "Morph", 1.45)
	local title = self.TitleLabel.Text
	task.delay(0.75, function()
		if not self.Destroyed then
			self:Decode(self.TitleLabel, title)
			self:PulseFrom(self.Shell, 150)
		end
	end)
end

function Vertex:SetOpen(open)
	if self.Open == open or self.Destroyed then
		return
	end
	self.Open = open
	local motion = self.Motion
	self.PillHit.Visible = not open
	self.Grab.Modal = open

	if open then
		self.Content.Visible = true
		motion:To(self.Shell, {
			Size = px(self.WindowSize.X, self.WindowSize.Y), Position = self:ShellPosition(),
		}, "Morph")
		local brandY = RAIL_INSET + RAIL_TOP / 2
		motion:To(self.Logo, {
			Position = px(RAIL_INSET + 29, brandY), Rotation = self.Logo.Rotation + 180,
		}, "Morph")
		motion:To(self.TitleLabel, {
			Position = px(RAIL_INSET + 50, brandY),
			TextTransparency = if self.RailCollapsed then 1 else 0,
		}, "Morph")
		motion:To(self.KeyChip, { BackgroundTransparency = 1 }, "Quick")
		motion:To(self.KeyLabel, { TextTransparency = 1 }, "Quick")
		self:FadeTo(self.HeaderCanvas, 0, "Fade", 0.1)
		self:FadeTo(self.RailCanvas, 0, "Fade", 0.14)
		for index, page in self.Tabs do
			local home = px(6, page.Y)
			motion:Set(page.Trigger, { Position = home - px(26, 0) })
			motion:To(page.Trigger, { Position = home }, "Bouncy", 0.1 + index * 0.035)
		end
		if self.CurrentTab then
			self:ShowHeading(self.CurrentTab, 1)
			self.CurrentTab:Reveal(1, 0.14)
		end
	else
		self:EndDrag()
		self:StopListening()
		self.TooltipTarget = nil
		if self.ActiveMenu then
			self.ActiveMenu.Close()
		end
		if self.Palette then
			self.Palette.Close()
		end
		if self.CurrentTab then
			self.CurrentTab:Conceal()
		end
		self:FadeTo(self.RailCanvas, 1, "Quick")
		self:FadeTo(self.HeaderCanvas, 1, "Quick", nil, function()
			self.Content.Visible = false
		end)
		motion:To(self.Shell, {
			Size = px(self.PillSize.X, self.PillSize.Y), Position = self:ShellPosition(),
		}, "Morph", 0.05)
		motion:To(self.Logo, {
			Position = px(22, PILL_HEIGHT / 2), Rotation = self.Logo.Rotation - 180,
		}, "Morph", 0.05)
		motion:To(self.TitleLabel, { Position = px(42, PILL_HEIGHT / 2), TextTransparency = 0 }, "Morph", 0.05)
		motion:To(self.KeyChip, { BackgroundTransparency = 0 }, "Fade", 0.24)
		motion:To(self.KeyLabel, { TextTransparency = 0 }, "Fade", 0.24)
	end
	self:RefreshBlur()
end

function Vertex:RefreshBlur()
	local effect = self.BlurEffect
	local active = (self.Open and self.BlurEnabled) or self.ActiveDialog ~= nil
	effect.Enabled = true
	self:Move(effect, { Size = if active then 16 else 0 }, "Fade", nil, function()
		effect.Enabled = active
	end)
end

function Vertex:SetBlur(enabled)
	self.BlurEnabled = enabled
	self:RefreshBlur()
end

function Vertex:SetTheme(name)
	local palette = THEMES[name]
	if not palette then
		error("Vertex has no theme named " .. tostring(name), 2)
	end
	self.Theme = name
	self:Sync("Vertex.Theme", name)
	self:Sync("Vertex.Accent", palette.Accent)
	self.Skin:Apply(palette, self:Viewport().X)
end

function Vertex:SetAccent(color)
	local hue, saturation, value = color:ToHSV()
	local palette = table.clone(self.Skin.Palette)
	palette.Accent = color
	palette.Glow = Color3.fromHSV(hue, saturation, value * 0.86)
	local luminance = color.R * 0.299 + color.G * 0.587 + color.B * 0.114
	local isLight = palette.Base.R + palette.Base.G + palette.Base.B > 1.5
	palette.AccentText = if isLight then Color3.fromHSV(hue, saturation, min(value, 0.6)) else color
	palette.OnAccent = if luminance > 0.5 then Color3.fromHSV(hue, min(saturation, 0.5), 0.09) else WHITE
	self.Skin:Apply(palette, self:Viewport().X)
end

function Vertex:SetOpacity(opacity)
	self.Skin:SetClear(1 - clamp(opacity, 0.2, 1))
end

function Vertex:SetScale(multiplier)
	self.UserScale = clamp(multiplier, 0.5, 1.5)
	self:RefreshScale()
end

function Vertex:SetReducedMotion(reduced)
	self.Motion.Reduced = reduced
end

function Vertex:SetToggleKey(key)
	self.ToggleKey = key
	local name = self:KeyName(key)
	local previousChip = self.KeyChip.Size.X.Offset
	local chipWidth = ceil(measure(name, 12, MONO_FONT).X) + 14
	self.KeyLabel.Text = name
	self.KeyChip.Size = px(chipWidth, 22)
	self.PillSize += Vector2.new(chipWidth - previousChip, 0)
	if not self.Open then
		self:Move(self.Shell, { Size = px(self.PillSize.X, self.PillSize.Y) }, "Morph")
	end
end

function Vertex:OnUnload(handler)
	insert(self.UnloadHandlers, handler)
end

function Vertex:Unload()
	if self.Destroyed or self.Unloading then
		return
	end
	self.Unloading = true
	self:SetOpen(false)
	for _, widget in self.Widgets do
		widget:SetVisible(false)
	end
	self:PulseFrom(self.Shell, 190)
	self:Move(self.Shell, { Size = px(0, 0) }, "Snappy", 0.35)
	task.delay(0.85, function()
		self:Destroy()
	end)
end

function Vertex:Destroy()
	if self.Destroyed then
		return
	end
	self:EndDrag()
	self:ReleaseHeldKeys()
	self.Destroyed = true
	self.Listening = nil
	for _, handler in self.UnloadHandlers do
		fire(handler)
	end
	if self.LoadingScreen then
		self.LoadingScreen:Destroy()
	end
	for _, connection in self.Connections do
		connection:Disconnect()
	end
	table.clear(self.Connections)
	table.clear(self.Tickers)
	table.clear(self.Bindings)
	table.clear(self.Flags)
	self.BlurEffect:Destroy()
	self.Gui:Destroy()
end

-- Pages ----------------------------------------------------------------------

function Vertex:Tab(options)
	if type(options) == "string" then
		options = { Name = options }
	end
	local order = #self.Tabs + 1
	local page = setmetatable({
		Ui = self, Name = options.Name,
		Description = options.Description or "",
		Order = order, Y = self.RailY,
	}, Page)
	self.RailY += RAIL_STEP

	page.Trigger = self:Hit({
		Name = options.Name, Position = px(6, page.Y), Size = UDim2.new(1, -12, 0, RAIL_ITEM), ZIndex = 2,
		Parent = self.Rail,
	})
	page.Tile = self:Plate({ Name = "Tile", Position = px(9, 5), Size = px(28, 28) }, "Raised", 8)
	page.Tile.Parent = page.Trigger
	page.Glyph = self:Icon(page.Tile, options.Icon or "Grid", 15, rel(0.5, 0.5))
	page.Caption = self:Text({
		Name = "Caption", Position = px(48, 0), Size = UDim2.new(1, -52, 1, 0), Font = STRONG_FONT,
		TextTruncate = ELLIPSIS, Text = options.Name, Parent = page.Trigger,
	}, "Muted")
	insert(self.RailFading, page.Caption)

	page.Root = create("ScrollingFrame", {
		Name = options.Name, BackgroundTransparency = 1, ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(), Visible = false, ZIndex = 2,
	})
	self:Paint(page.Root, "ScrollBarImageColor3", "Muted")
	page.Columns = { Full = page:NewColumn("Full"), Left = page:NewColumn("Left"), Right = page:NewColumn("Right") }
	page:PlaceRoot(self.RailWidth.Value)
	page.Root.Parent = self.Content

	hover(page.Trigger, function()
		if self.CurrentTab ~= page then
			page:Tint("Text")
		end
		self:Move(page.Glyph.Frame, { Size = px(17, 17) }, "Bouncy")
		if self.RailCollapsed then
			self.TooltipTarget = { Owner = page.Trigger, Text = page.Name, ShowAt = os.clock() }
		end
	end, function()
		if self.CurrentTab ~= page then
			page:Tint("Muted")
		end
		self:Move(page.Glyph.Frame, { Size = px(15, 15) }, "Bouncy")
		if self.TooltipTarget and self.TooltipTarget.Owner == page.Trigger then
			self.TooltipTarget = nil
		end
	end)
	page.Trigger.Activated:Connect(function()
		self:SelectTab(page)
	end)

	insert(self.Tabs, page)
	if order == 1 then
		self:SelectTab(page)
	end
	return page
end

function Page:Tint(role)
	local skin = self.Ui.Skin
	local isCurrent = self.Ui.CurrentTab == self
	skin:Paint(self.Caption, "TextColor3", role, "Quick")
	skin:Paint(self.Tile, "BackgroundColor3", if isCurrent then "Accent" else "Raised", "Quick")
	self.Glyph:Tint(if isCurrent then "OnAccent" else role, "Quick")
end

-- A small caption between groups of pages in the sidebar.
function Vertex:TabSection(name)
	local label = self:Text({
		Name = "Section",
		Position = px(17, self.RailY + (if self.RailY == 0 then 0 else 8)),
		Size = UDim2.new(1, -30, 0, 20), Font = STRONG_FONT, TextSize = 12, TextTruncate = ELLIPSIS,
		Text = name, Parent = self.Rail,
	}, "Muted")
	insert(self.RailFading, label)
	self.RailY += if self.RailY == 0 then 24 else 32
end

-- The new title slides in from the side the page change came from.
function Vertex:ShowHeading(page, direction)
	local left = PAGE_MARGIN + 2
	self:Decode(self.PageTitle, page.Name)
	self.PageDescription.Text = page.Description
	local titleY = if page.Description == "" then 21 else 15
	self:Put(self.PageTitle, { Position = px(left, titleY + 10 * direction) })
	self:Move(self.PageTitle, { Position = px(left, titleY) }, "Snappy")
	self:Put(self.PageDescription, { TextTransparency = 1 })
	self:Move(self.PageDescription, { TextTransparency = 0 }, "Fade", 0.08)
end

function Page:PlaceRoot(railWidth)
	self.Root.Position = px(railWidth + PAGE_MARGIN, HEADER_HEIGHT)
	self.Root.Size = UDim2.new(1, -railWidth - PAGE_MARGIN - 4, 1, -HEADER_HEIGHT - 6)
end

function Page:NewColumn(name)
	local host = blank({ Name = name, Parent = self.Root }, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, PANEL_GAP) }),
	})
	local column = setmetatable({
		Ui = self.Ui, Page = self, Name = name, Rows = {}, Reflows = {}, Gap = PANEL_GAP, Host = host,
		Root = self.Root,
	}, Panel)
	function column.Fit(presetName)
		self:Arrange(presetName)
	end
	return column
end

-- Full-width panels sit on top, then two columns that stack when the window is narrow.
function Page:Arrange(presetName)
	local ui = self.Ui
	if not self.Columns then
		return
	end
	local width = ui.WindowSize.X - ui:RailSpace() - PAGE_MARGIN * 2 - 4
	local full, left, right = self.Columns.Full, self.Columns.Left, self.Columns.Right
	local single = width < STACK_WIDTH or #left.Rows == 0 or #right.Rows == 0
	local columnWidth = if single then width else floor((width - PANEL_GAP) / 2)

	-- Wrapped text changes height with the width, so it reflows before the heights are read.
	for _, column in self.Columns do
		local nextWidth = if column == full then width else columnWidth
		if column.Width ~= nextWidth then
			column.Width = nextWidth
			for _, reflow in column.Reflows do
				reflow()
			end
		end
	end
	local fullHeight = full:ContentHeight()
	local leftHeight = left:ContentHeight()
	local rightHeight = right:ContentHeight()
	local top = 4 + (if fullHeight > 0 then fullHeight + PANEL_GAP else 0)
	local rightX = if single then 0 else columnWidth + PANEL_GAP
	local rightY = if single and leftHeight > 0 then top + leftHeight + PANEL_GAP else top

	local motion = ui.Motion
	motion:To(full.Host, { Position = px(0, 4), Size = px(width, fullHeight) }, presetName or "Morph")
	motion:To(left.Host, { Position = px(0, top), Size = px(columnWidth, leftHeight) }, presetName or "Morph")
	motion:To(right.Host, {
		Position = px(rightX, rightY), Size = px(columnWidth, rightHeight),
	}, presetName or "Morph")
	local bottom = if single
		then rightY + rightHeight
		else top + max(leftHeight, rightHeight)
	self.Root.CanvasSize = px(0, bottom + PAGE_MARGIN)
end

-- Side is "Left", "Right" or "Full". Without it the shorter column takes the panel.
function Page:Group(options)
	if type(options) == "string" then
		options = { Name = options }
	end
	return self:PickColumn(options.Side):AddPanel(options)
end

function Page:Tabbox(options)
	options = options or {}
	return self:PickColumn(options.Side):AddTabbox(options)
end

function Page:PickColumn(side)
	local columns = self.Columns
	if side then
		return columns[side] or error("Vertex panel side must be Left, Right or Full", 3)
	end
	return if columns.Left:ContentHeight() <= columns.Right:ContentHeight() then columns.Left else columns.Right
end

function Page:Reveal(direction, baseDelay)
	local counter = { Index = 0 }
	for _, name in { "Full", "Left", "Right" } do
		self.Columns[name]:Reveal(direction, baseDelay, counter)
	end
end

function Page:Conceal()
	for _, column in self.Columns do
		column:Conceal()
	end
end

function Vertex:SelectTab(page)
	local previous = self.CurrentTab
	if previous == page then
		return
	end
	self.CurrentTab = page

	local top = page.Y
	if previous then
		previous.Root.Visible = false
		previous:Tint("Muted")

		-- The leading edge outruns the trailing one, which stretches the highlight as it travels.
		local movingDown = page.Order > previous.Order
		self:Move(self.HighlightTop, { Value = top }, if movingDown then "Morph" else "Snappy")
		self:Move(self.HighlightBottom, { Value = top + RAIL_ITEM }, if movingDown then "Snappy" else "Morph")
		self.PlayHighlightSheen()
	else
		self.Highlight.Visible = true
		self:Put(self.HighlightTop, { Value = top })
		self:Put(self.HighlightBottom, { Value = top + RAIL_ITEM })
	end

	page.Root.Visible = true
	page:Tint("Text")
	local direction = if previous and previous.Order > page.Order then -1 else 1
	self:ShowHeading(page, direction)
	if self.Open then
		page:Reveal(direction, 0)
	end
end

-- Panels and rows ------------------------------------------------------------

function Panel:ContentHeight()
	local height = 0
	local count = 0
	for _, row in self.Rows do
		if row.Shown then
			height += row.Height
			count += 1
		end
	end
	return height + max(count - 1, 0) * self.Gap
end

function Panel:NewRow(height, body)
	local holder = blank({ Name = "Row", Size = UDim2.new(1, 0, 0, height), LayoutOrder = #self.Rows + 1 })
	local row = { Holder = holder, Body = body, Height = height, Shown = true }
	body.Parent = holder
	insert(self.Rows, row)
	holder.Parent = self.Host
	self.Fit("Morph")
	return row
end

function Panel:ResizeRow(row, height, presetName)
	row.Height = height
	if row.Shown then
		self.Ui.Motion:To(row.Holder, { Size = UDim2.new(1, 0, 0, height) }, presetName or "Morph")
	end
	self.Fit(presetName)
end

function Panel:ShowRow(row, shown)
	if shown == row.Shown then
		return
	end
	row.Shown = shown
	local ui = self.Ui
	local holder = row.Holder
	holder.ClipsDescendants = true
	if shown then
		holder.Visible = true
		ui:Move(holder, { Size = UDim2.new(1, 0, 0, row.Height) }, "Morph", nil, function()
			holder.ClipsDescendants = false
		end)
		ui:FadeTo(row.Body, 0, "Fade", 0.05)
	else
		ui:Move(holder, { Size = UDim2.new(1, 0, 0, 0) }, "Snappy", nil, function()
			holder.Visible = false
		end)
		ui:FadeTo(row.Body, 1, "Quick")
	end
	self.Fit(if shown then "Morph" else "Snappy")
end

function Panel:Reveal(direction, baseDelay, counter)
	local ui = self.Ui
	local motion = ui.Motion
	for _, row in self.Rows do
		if row.Shown then
			local delay = baseDelay + min(counter.Index, 18) * 0.022
			counter.Index += 1
			if row.Panes then
				motion:Set(row.Body, { BackgroundTransparency = 1 })
				motion:To(row.Body, { BackgroundTransparency = ui.Skin:PaneTransparency(row.Body) }, "Fade", delay)
				motion:Set(row.Outline, { Offset = Vector2.new(-1, 0) })
				motion:To(row.Outline, { Offset = Vector2.new(1, 0) }, "Lazy", delay)
				ui:FadeSet(row.Header, 1)
				ui:FadeTo(row.Header, 0, "Fade", delay)
				if row.IsOpen() then
					row.ActivePane():Reveal(direction, baseDelay, counter)
				end
			else
				ui:FadeSet(row.Body, 1)
				ui:FadeTo(row.Body, 0, "Fade", delay)
				motion:Set(row.Body, { Position = px(0, 16 * direction) })
				motion:To(row.Body, { Position = UDim2.new() }, "Snappy", delay)
			end
		end
	end
end

function Panel:Conceal()
	local ui = self.Ui
	for _, row in self.Rows do
		if row.Panes then
			ui:Move(row.Body, { BackgroundTransparency = 1 }, "Quick")
			ui:Move(row.Outline, { Offset = Vector2.new(-1, 0) }, "Quick")
			ui:FadeTo(row.Header, 1, "Quick")
			for _, pane in row.Panes do
				pane:Conceal()
			end
		else
			ui:FadeTo(row.Body, 1, "Quick")
		end
	end
end

-- The framed box shared by plain panels and tabboxes.
function Panel:AddFrame()
	local ui = self.Ui
	local body = ui:Plate({
		Name = "Panel", Size = rel(1, 1), ClipsDescendants = true,
	}, "Surface", RADIUS, { 0.05, 0.9 })
	local stroke = ui:Stroke(body, "Line", 0.25)
	local outline = create("UIGradient", {
		Offset = Vector2.new(1, 0),
		Transparency = NumberSequence.new({
			keypoint(0, 0),
			keypoint(0.45, 0),
			keypoint(0.55, 1),
			keypoint(1, 1),
		}),
		Parent = stroke,
	})
	local header = ui:Canvas({
		Name = "PanelHeader", Size = UDim2.new(1, 0, 0, PANEL_HEADER), BackgroundTransparency = 1,
		GroupTransparency = 0, ZIndex = 2, Parent = body,
	})
	local row = self:NewRow(PANEL_HEADER, body)
	row.Header = header
	row.Outline = outline
	row.Panes = {}
	return row
end

function Panel:NewPane(row, name)
	local host = blank({
		Name = "Host", Position = px(PANEL_PADDING, PANEL_HEADER),
		Size = UDim2.new(1, -PANEL_PADDING * 2, 1, -PANEL_HEADER - PANEL_PADDING), Parent = row.Body,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, ROW_GAP) }),
	})
	local pane = setmetatable({
		Ui = self.Ui, Page = self.Page, Column = self, Name = name, Rows = {}, Gap = ROW_GAP, Host = host,
		Root = self.Root,
	}, Panel)
	insert(row.Panes, pane)
	return pane
end

local function framedHeight(content)
	return PANEL_HEADER + (if content > 0 then content + PANEL_PADDING else 0)
end

function Panel:AddPanel(options)
	local ui = self.Ui
	local row = self:AddFrame()
	local pane = self:NewPane(row, options.Name)
	local isOpen = options.Open ~= false

	local left = 15
	if options.Icon then
		ui:Icon(row.Header, options.Icon, 15, UDim2.new(0, 22, 0.5, 0), "AccentText")
		left = 38
	end
	local caption = ui:Text({
		Position = px(left, 0), Size = UDim2.new(1, -left - 36, 1, 0), Font = DISPLAY_FONT, TextSize = 15,
		TextTruncate = ELLIPSIS, Text = options.Name, Parent = row.Header,
	})
	local chevron = ui:Icon(row.Header, "ChevronDown", 14, UDim2.new(1, -18, 0.5, 0))
	chevron.Frame.Rotation = if isOpen then 180 else 0

	function row.IsOpen()
		return isOpen
	end
	function row.ActivePane()
		return pane
	end
	function pane.Fit(presetName)
		self:ResizeRow(row, framedHeight(if isOpen then pane:ContentHeight() else 0), presetName)
	end
	function pane.SetOpen(nextOpen)
		if nextOpen == isOpen then
			return
		end
		isOpen = nextOpen
		ui:Move(chevron.Frame, { Rotation = if isOpen then 180 else 0 }, "Bouncy")
		if isOpen then
			pane:Reveal(-1, 0, { Index = 0 })
		end
		pane.Fit(if isOpen then "Morph" else "Snappy")
	end

	local hit = ui:Hit({ Name = options.Name, Size = rel(1, 1), ZIndex = 4, Parent = row.Header })
	hover(hit, function()
		chevron:Tint("Text", "Quick")
		ui:Move(caption, { Position = px(left + 3, 0) }, "Snappy")
	end, function()
		chevron:Tint("Muted", "Fade")
		ui:Move(caption, { Position = px(left, 0) }, "Snappy")
	end)
	hit.Activated:Connect(function()
		pane.SetOpen(not isOpen)
	end)
	return pane
end

-- One frame with several pages behind small tabs.
local Tabbox = {}
Tabbox.__index = Tabbox

function Panel:AddTabbox()
	local ui = self.Ui
	local row = self:AddFrame()
	local box = setmetatable({ Ui = ui, Column = self, Row = row, Labels = {}, Left = 15 }, Tabbox)
	ui:Hairline(row.Header, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1)).BackgroundTransparency = 0.4
	local underline = ui:Plate({ Name = "Underline", Size = px(0, 2), ZIndex = 4, Parent = row.Header }, "Accent", 1)
	box.Edges = {
		Left = Motion.Driver(14, function()
			box.DrawUnderline()
		end),
		Right = Motion.Driver(14, function()
			box.DrawUnderline()
		end),
	}
	function box.DrawUnderline()
		local left = box.Edges.Left.Value
		underline.Position = UDim2.new(0, left, 1, -2)
		underline.Size = px(max(box.Edges.Right.Value - left, 2), 2)
	end
	function row.IsOpen()
		return true
	end
	function row.ActivePane()
		return box.Active
	end
	return box
end

function Tabbox:Tab(name)
	local ui = self.Ui
	local pane = self.Column:NewPane(self.Row, name)
	local width = ceil(measure(name, 14, STRONG_FONT).X)
	local hit = ui:Hit({
		Name = name, Position = px(self.Left - 7, 0), Size = UDim2.new(0, width + 14, 1, 0), ZIndex = 4,
		Parent = self.Row.Header,
	})
	local label = ui:Text({
		Size = rel(1, 1), Font = STRONG_FONT, TextSize = 14, TextXAlignment = ALIGN_CENTER, Text = name,
		Parent = hit,
	}, "Muted")
	self.Labels[pane] = { Label = label, Left = self.Left, Right = self.Left + width }
	self.Left += width + 18
	pane.Host.Visible = false

	function pane.Fit(presetName)
		if self.Active == pane then
			self.Column:ResizeRow(self.Row, framedHeight(pane:ContentHeight()), presetName)
		end
	end
	function pane.SetOpen()
		self:Select(pane)
	end
	hover(hit, function()
		if self.Active ~= pane then
			ui:Paint(label, "TextColor3", "Text", "Quick")
		end
	end, function()
		if self.Active ~= pane then
			ui:Paint(label, "TextColor3", "Muted", "Fade")
		end
	end)
	hit.Activated:Connect(function()
		self:Select(pane)
	end)
	if not self.Active then
		self:Select(pane)
	end
	return pane
end

function Tabbox:Select(pane)
	local ui = self.Ui
	local previous = self.Active
	if previous == pane then
		return
	end
	self.Active = pane
	local spot = self.Labels[pane]
	local movingRight = true
	if previous then
		previous.Host.Visible = false
		movingRight = spot.Left > self.Labels[previous].Left
		ui:Paint(self.Labels[previous].Label, "TextColor3", "Muted", "Quick")
	end
	pane.Host.Visible = true
	ui:Paint(spot.Label, "TextColor3", "Text", "Quick")
	ui:Move(self.Edges.Left, { Value = spot.Left }, if movingRight then "Morph" else "Snappy")
	ui:Move(self.Edges.Right, { Value = spot.Right }, if movingRight then "Snappy" else "Morph")
	if previous then
		pane:Reveal(1, 0, { Index = 0 })
	end
	pane.Fit("Morph")
end

-- Control rows ---------------------------------------------------------------

function Panel:AddPlainRow(height)
	local ui = self.Ui
	return self:NewRow(
		height,
		ui:Canvas({
			Name = "Body", Size = rel(1, 1), BackgroundTransparency = 1, GroupTransparency = 0,
		}, { corner(8) })
	)
end

-- Reserve is the width on the right that the title leaves free.
function Panel:AddControlRow(options, extraHeight, reserve)
	local ui = self.Ui
	local hasDescription = options.Description ~= nil
	local headHeight = if hasDescription then 56 else 40
	local row = self:AddPlainRow(headHeight + (extraHeight or 0))
	row.HeadHeight = headHeight
	ui:Paint(row.Body, "BackgroundColor3", "Raised")
	ui:Spotlight(row.Body, 8)
	if #self.Rows > 1 then
		ui:Hairline(row.Body, px(8, 0), UDim2.new(1, -16, 0, 1)).BackgroundTransparency = 0.55
	end

	row.Hit = ui:Hit({ Name = "Hit", Size = rel(1, 1), Parent = row.Body })
	row.Title = ui:Text({
		Name = "Title",
		Position = px(8, if hasDescription then 10 else 0),
		Size = UDim2.new(1, -16 - (reserve or 60), 0, if hasDescription then 18 else headHeight),
		TextTruncate = ELLIPSIS, Text = options.Name, ZIndex = 2, Parent = row.Body,
	})
	if hasDescription then
		ui:Text({
			Name = "Description", Position = px(8, 29),
			Size = UDim2.new(1, -16 - (reserve or 60), 0, 15),
			TextSize = 12, TextTruncate = ELLIPSIS, Text = options.Description, ZIndex = 2, Parent = row.Body,
		}, "Muted")
	end
	if options.Tooltip then
		ui:Tooltip(row.Body, options.Tooltip)
	end

	hover(row.Body, function()
		ui:Move(row.Body, { BackgroundTransparency = 0.5 }, "Quick")
	end, function()
		ui:Move(row.Body, { BackgroundTransparency = 1 }, "Fade")
	end)
	local function openMenu()
		if row.Control then
			ui:OpenControlMenu(row.Control)
		end
	end
	row.Hit.MouseButton2Click:Connect(openMenu)
	row.Hit.TouchLongPress:Connect(function(_, state)
		if state == Enum.UserInputState.Begin then
			openMenu()
		end
	end)
	return row
end

-- Drags inside a scrolling page have to stop the page from scrolling along on touch screens.
function Panel:DragArea(area, onRatio, onStart, onEnd)
	local ui = self.Ui
	area.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		self.Root.ScrollingEnabled = false
		local function ratios(position)
			local size = area.AbsoluteSize
			local origin = area.AbsolutePosition
			return clamp((position.X - origin.X) / max(size.X, 1), 0, 1),
				clamp((position.Y - origin.Y) / max(size.Y, 1), 0, 1)
		end
		if onStart then
			onStart(ratios(input.Position))
		end
		ui:BeginDrag(input, function(position)
			onRatio(ratios(position))
		end, function()
			self.Root.ScrollingEnabled = true
			if onEnd then
				onEnd()
			end
		end)
	end)
end

-- Controls: shared behaviour -------------------------------------------------

function Panel:NewControl(kind, row, options, spec)
	local ui = self.Ui
	ui.ControlCount += 1
	local control = setmetatable({
		Kind = kind, Name = options.Name, Flag = options.Flag, Row = row, Container = self,
		Order = ui.ControlCount, Callback = options.Callback, NoSave = options.NoSave == true, Listeners = {},
		Watchers = {}, Value = spec.Value, Default = spec.Value, Coerce = spec.Coerce, Render = spec.Render,
		Same = spec.Same or rawequal,
		Save = spec.Save, Load = spec.Load,
	}, Control)
	if not row.Control then
		row.Control = control
	end
	insert(ui.Controls, control)

	local flag = options.Flag
	if flag then
		if ui.Flags[flag] then
			error("Vertex flag '" .. flag .. "' is already used by '" .. ui.Flags[flag].Name .. "'", 3)
		end
		ui.Flags[flag] = control
	end
	return control
end

function Control:Get()
	return self.Value
end

function Control:Set(value, silent)
	local coerced = self.Coerce(value, self.Value)
	if coerced == nil or self.Same(coerced, self.Value) then
		return self
	end
	self.Value = coerced
	self.Render(coerced)
	self:Notify(silent)
	return self
end

function Control:Reset()
	return self:Set(self.Default)
end

-- Watchers keep dependent UI in step, so they also run for silent changes.
function Control:Notify(silent)
	for _, watcher in self.Watchers do
		watcher(self.Value)
	end
	if silent then
		return
	end
	fire(self.Callback, self.Value)
	for _, listener in self.Listeners do
		fire(listener, self.Value)
	end
end

function Control:OnChanged(listener)
	insert(self.Listeners, listener)
	return self
end

function Control:SetVisible(visible)
	self.Container:ShowRow(self.Row, visible)
	return self
end

function Control:SetName(name)
	self.Name = name
	self.Row.Title.Text = name
	return self
end

function Control:DependsOn(other, expected)
	local function refresh(value)
		if type(expected) == "function" then
			self:SetVisible(expected(value) == true)
		elseif expected == nil then
			self:SetVisible(value == true)
		else
			self:SetVisible(value == expected)
		end
	end
	insert(other.Watchers, refresh)
	refresh(other.Value)
	return self
end

function Control:SetLocked(locked, reason)
	local ui = self.Container.Ui
	local cover = self.Cover
	if not cover then
		cover = ui:Hit({ Name = "Locked", Size = rel(1, 1), Visible = false, ZIndex = 15 })
		ui:Paint(cover, "BackgroundColor3", "Surface")
		ui:Icon(cover, "Lock", 14, UDim2.new(1, -16, 0.5, 0))
		cover.Parent = self.Row.Body
		self.Cover = cover
		cover.Activated:Connect(function()
			ui:Kick(self.Row.Body, "Position", px(260, 0), "Jolt")
			if self.LockReason then
				ui:Toast({ Title = self.Name, Text = self.LockReason, Role = "Warn", Duration = 3 })
			end
		end)
	end
	self.LockReason = reason
	self.Locked = locked
	if locked then
		cover.Visible = true
		ui:Move(cover, { BackgroundTransparency = 0.25 }, "Fade")
	else
		ui:Move(cover, { BackgroundTransparency = 1 }, "Fade", nil, function()
			cover.Visible = false
		end)
	end
	return self
end

-- Static rows ----------------------------------------------------------------

function Panel:Divider()
	local row = self:AddPlainRow(9)
	self.Ui:Hairline(row.Body, UDim2.new(0, 8, 0.5, 0), UDim2.new(1, -16, 0, 1))
end

function Panel:Paragraph(options)
	if type(options) == "string" then
		options = { Text = options }
	end
	local ui = self.Ui
	local titleHeight = if options.Title then 20 else 0
	local row = self:AddPlainRow(titleHeight + 24)
	if options.Title then
		ui:Text({
			Position = px(8, 5), Size = UDim2.new(1, -16, 0, 18), Font = STRONG_FONT, Text = options.Title,
			Parent = row.Body,
		})
	end
	local label = ui:Text({
		Position = px(8, titleHeight + 6), Size = UDim2.new(1, -16, 1, -titleHeight - 6), TextSize = 13,
		TextWrapped = true, TextYAlignment = ALIGN_TOP, Parent = row.Body,
	}, "Muted")

	local handle = {}
	local function fit()
		local width = (self.Column.Width or 280) - PANEL_PADDING * 2 - 18
		local height = titleHeight + ceil(measure(label.Text, 13, BODY_FONT, width).Y) + 12
		if height ~= row.Height then
			self:ResizeRow(row, height)
		end
	end
	function handle:Set(text)
		label.Text = text
		fit()
		return handle
	end
	handle:Set(options.Text or "")
	insert(self.Column.Reflows, fit)
	return handle
end

function Panel:Label(options)
	if type(options) == "string" then
		options = { Name = options }
	end
	local ui = self.Ui
	local row = self:AddControlRow(options, 0, 120)
	local value = ui:Text({
		Name = "Value", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 120, 1, 0), Font = MONO_FONT, TextSize = 13, TextXAlignment = ALIGN_RIGHT,
		TextTruncate = ELLIPSIS,
		Text = tostring(options.Value or ""),
		ZIndex = 2, Parent = row.Body,
	}, "Muted")
	local shown = value.Text
	local handle = {}
	function handle:Set(text)
		text = tostring(text)
		if text ~= shown then
			shown = text
			ui:Decode(value, text)
		end
		return handle
	end
	return handle
end

-- Buttons --------------------------------------------------------------------

function Panel:Button(options)
	self:Buttons({ options })
end

function Panel:Buttons(list)
	local ui = self.Ui
	local row = self:AddPlainRow(42)
	for index, options in list do
		local share = 1 / #list
		local leftGap = if index == 1 then 0 else 3
		local rightGap = if index == #list then 0 else 3
		local role = if options.Primary then "Accent" elseif options.Danger then "Bad" else "Raised"
		local textRole = if options.Primary then "OnAccent" elseif options.Danger then "Bad" else "Text"
		local button = ui:Hit({
			Name = options.Name, Position = UDim2.new((index - 1) * share, leftGap, 0, 3),
			Size = UDim2.new(share, -leftGap - rightGap, 1, -6),
			BackgroundTransparency = if options.Danger then 0.88 else 0,
			ClipsDescendants = true,
		})
		corner(8).Parent = button
		ui:Paint(button, "BackgroundColor3", role)
		if options.Primary then
			ui.Skin:AccentFill(button, 90)
		end
		local stroke = ui:Stroke(button, if options.Danger then "Bad" else "Line", if options.Danger then 0.5 else 0)
		button.Parent = row.Body
		local playSheen = ui:Sheen(button, 8)
		local label = ui:Text({
			AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = rel(1, 1), Font = STRONG_FONT,
			TextSize = 13, TextXAlignment = ALIGN_CENTER, TextTruncate = ELLIPSIS, Text = options.Name,
			ZIndex = 5, Parent = button,
		}, textRole)
		if options.Tooltip then
			ui:Tooltip(button, options.Tooltip)
		end

		local function run()
			if options.Confirm then
				ui:Dialog({
					Title = options.Name, Text = options.Confirm,
					Role = if options.Danger then "Bad" else nil,
					Buttons = {
						{ Name = "Cancel" },
						{ Name = options.ConfirmName or options.Name, Primary = true, Callback = options.Callback },
					},
				})
			else
				fire(options.Callback)
			end
		end
		hover(button, function()
			if not options.Danger then
				ui:Paint(stroke, "Color", "Muted", "Quick")
			end
			ui:Move(button, { BackgroundTransparency = if options.Danger then 0.75 else 0 }, "Quick")
			playSheen()
		end, function()
			if not options.Danger then
				ui:Paint(stroke, "Color", "Line", "Fade")
			end
			ui:Move(button, { BackgroundTransparency = if options.Danger then 0.88 else 0 }, "Fade")
		end)
		button.Activated:Connect(function(input)
			ui:Ripple(button, input)
			ui:Kick(label, "TextSize", -46, "Bouncy")
			run()
		end)
		insert(ui.Commands, { Name = options.Name, Kind = "Action", Container = self, Row = row, Run = run })
	end
end

-- Toggle, with optional key and colour attachments -----------------------------

function Panel:Toggle(options)
	local ui = self.Ui
	local reserve = 54 + (if options.Color then 34 else 0) + (if options.Key or options.KeyMode then 74 else 0)
	local row = self:AddControlRow(options, 0, reserve)
	local start = options.Default == true
	local middle = row.HeadHeight / 2
	local render

	if options.Style == "Check" then
		local box = ui:Plate({
			Name = "Box", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, middle),
			Size = px(20, 20), ZIndex = 2,
		}, if start then "Accent" else "Base", 6)
		local stroke = ui:Stroke(box, if start then "Accent" else "Line", 0)
		box.Parent = row.Body
		local check = ui:Icon(box, "Check", 14, rel(0.5, 0.5), "OnAccent")
		local scale = create("UIScale", { Scale = if start then 1 else 0, Parent = check.Frame })
		render = function(value)
			ui:Paint(box, "BackgroundColor3", if value then "Accent" else "Base", "Quick")
			ui:Paint(stroke, "Color", if value then "Accent" else "Line", "Quick")
			ui:Move(scale, { Scale = if value then 1 else 0 }, "Bouncy")
		end
	else
		local track = ui:Plate({
			Name = "Track", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, middle),
			Size = px(40, 22), ZIndex = 2,
		}, "Base", 11)
		local stroke = ui:Stroke(track, if start then "Accent" else "Line", 0)
		track.Parent = row.Body
		local fill = create("Frame", { Name = "Fill", Size = rel(1, 1), Parent = track }, { round() })
		ui.Skin:AccentFill(fill, 0)
		local knob = create("Frame", {
			Name = "Knob", AnchorPoint = CENTER, Size = px(14, 14), ZIndex = 2,
		}, { round() })
		ui:Paint(knob, "BackgroundColor3", if start then "OnAccent" else "Muted")
		knob.Parent = track
		local travel = Motion.Driver(if start then 1 else 0, function(position, velocity)
			local stretch = min(math.abs(velocity) * 0.9, 7)
			knob.Position = UDim2.new(0, 11 + position * 18, 0.5, 0)
			knob.Size = px(14 + stretch, 14 - stretch * 0.3)
			fill.BackgroundTransparency = 1 - clamp(position, 0, 1)
		end)
		travel.Apply(travel.Value, 0)
		render = function(value)
			ui:Move(travel, { Value = if value then 1 else 0 }, "Snappy")
			ui:Paint(knob, "BackgroundColor3", if value then "OnAccent" else "Muted", "Quick")
			ui:Paint(stroke, "Color", if value then "Accent" else "Line", "Quick")
		end
	end

	local control = self:NewControl("Toggle", row, options, {
		Value = start,
		Coerce = function(value)
			return if type(value) == "boolean" then value else nil
		end,
		Render = render,
	})
	row.Hit.Activated:Connect(function(input)
		ui:Ripple(row.Body, input)
		control:Set(not control.Value)
	end)

	local right = 58
	if options.Color then
		control.Color = self:AttachColor(row, right, {
			Name = options.Name .. " colour", Default = options.Color, Flag = options.ColorFlag,
			Callback = options.ColorChanged,
		})
		right += 36
	end
	function control:EnsureKey(key, mode)
		if not self.Key then
			local binding = ui:NewBinding(self.Name, key, mode or "Toggle", function(state)
				self:Set(state)
			end)
			binding.State = self.Value
			insert(self.Watchers, function(value)
				binding.State = value
			end)
			self.Key = self.Container:AttachKey(row, right, binding, {
				Name = self.Name .. " key",
				Flag = options.KeyFlag or (if options.Flag then options.Flag .. ".Key" else nil),
			})
		end
		return self.Key
	end
	if options.Key or options.KeyMode then
		control:EnsureKey(options.Key, options.KeyMode)
	end
	return control
end

-- Sliders --------------------------------------------------------------------

function Panel:SliderFrame(options)
	local ui = self.Ui
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local step = options.Step or 1
	if maximum <= minimum or step <= 0 then
		error("Vertex slider '" .. options.Name .. "' needs Max > Min and Step > 0", 3)
	end
	local row = self:AddControlRow(options, 14, 110)
	local readout = create("TextBox", {
		Name = "Readout", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, if options.Description then 9 else 10),
		Size = px(110, 20), BackgroundTransparency = 1, ClearTextOnFocus = false, Font = MONO_FONT,
		TextSize = 13, TextXAlignment = ALIGN_RIGHT, ZIndex = 3,
	})
	ui:Paint(readout, "TextColor3", "Text")
	readout.Parent = row.Body
	local hitbox = ui:Hit({
		Name = "Hitbox", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -1),
		Size = UDim2.new(1, -20, 0, 22), ZIndex = 3, Parent = row.Body,
	})
	local track = ui:Plate({
		Name = "Track", AnchorPoint = Vector2.new(0, 0.5), Position = rel(0, 0.5),
		Size = UDim2.new(1, 0, 0, 4),
	}, "Line", 2)
	track.Parent = hitbox
	local fill = create("Frame", { Name = "Fill", Size = rel(0, 1), Parent = track }, { corner(2) })
	ui.Skin:AccentFill(fill, 0)

	local frame = {
		Row = row, Readout = readout, Hitbox = hitbox, Track = track, Fill = fill, Min = minimum,
		Span = maximum - minimum,
	}
	function frame.Snap(value)
		return snapToStep(clamp(value, minimum, maximum), minimum, maximum, step)
	end
	function frame.Press(active)
		ui:Move(track, { Size = UDim2.new(1, 0, 0, if active then 6 else 4) }, "Bouncy")
	end
	-- The handle is a slim bar that widens while it moves and grows while it is held.
	function frame.Knob()
		local knob = create("Frame", {
			Name = "Knob", AnchorPoint = CENTER, Size = px(4, 14), ZIndex = 2,
		}, { corner(2) })
		ui:Paint(knob, "BackgroundColor3", "Text")
		ui:Stroke(knob, "Surface", 0, 2)
		knob.Parent = hitbox
		local stretch = 0
		local height
		height = Motion.Driver(14, function(size)
			knob.Size = px(4 + stretch, size)
		end)
		return knob,
			function(velocity)
				stretch = min(math.abs(velocity) * 2, 8)
				height.Apply(height.Value)
			end,
			function(active)
				ui:Move(height, { Value = if active then 20 else 14 }, "Bouncy")
			end
	end
	return frame
end

function Panel:Slider(options)
	local ui = self.Ui
	local suffix = options.Suffix or ""
	local frame = self:SliderFrame(options)
	local knob, stretchKnob, pressKnob = frame.Knob()
	local start = frame.Snap(options.Default or frame.Min)
	local fraction = Motion.Driver((start - frame.Min) / frame.Span, function(position, velocity)
		local shown = clamp(position, 0, 1)
		frame.Fill.Size = rel(shown, 1)
		knob.Position = rel(shown, 0.5)
		stretchKnob(velocity)
	end)
	fraction.Apply(fraction.Value, 0)
	local function show(value)
		frame.Readout.Text = formatNumber(value) .. suffix
	end
	show(start)

	local control = self:NewControl("Slider", frame.Row, options, {
		Value = start,
		Coerce = function(value)
			if type(value) ~= "number" or value ~= value then
				return nil
			end
			return frame.Snap(value)
		end,
		Render = function(value)
			show(value)
			ui:Move(fraction, { Value = (value - frame.Min) / frame.Span }, "Snappy")
		end,
	})
	frame.Readout.FocusLost:Connect(function()
		local typed = tonumber(string.match(frame.Readout.Text, "%-?[%d%.]+") or "")
		if typed then
			control:Set(typed)
		else
			ui:Kick(frame.Readout, "Position", px(260, 0), "Jolt")
		end
		show(control.Value)
	end)
	self:DragArea(frame.Hitbox, function(x)
		control:Set(frame.Min + x * frame.Span)
	end, function()
		frame.Press(true)
		pressKnob(true)
	end, function()
		frame.Press(false)
		pressKnob(false)
	end)
	return control
end

-- Value is { Min, Max }. The handle nearest to the press follows the drag.
function Panel:Range(options)
	local ui = self.Ui
	local suffix = options.Suffix or ""
	local frame = self:SliderFrame(options)
	local lowKnob, stretchLow, pressLow = frame.Knob()
	local highKnob, stretchHigh, pressHigh = frame.Knob()
	local default = options.Default or {}
	local start = {
		Min = frame.Snap(default.Min or frame.Min),
		Max = frame.Snap(default.Max or frame.Min + frame.Span),
	}
	local low, high
	local function draw()
		local left = clamp(low.Value, 0, 1)
		local right = clamp(high.Value, 0, 1)
		frame.Fill.Position = rel(left, 0)
		frame.Fill.Size = rel(max(right - left, 0), 1)
		lowKnob.Position = rel(left, 0.5)
		highKnob.Position = rel(right, 0.5)
	end
	low = Motion.Driver((start.Min - frame.Min) / frame.Span, function(_, velocity)
		stretchLow(velocity)
		draw()
	end)
	high = Motion.Driver((start.Max - frame.Min) / frame.Span, function(_, velocity)
		stretchHigh(velocity)
		draw()
	end)
	draw()
	local function show(value)
		frame.Readout.Text = formatNumber(value.Min) .. " to " .. formatNumber(value.Max) .. suffix
	end
	show(start)
	frame.Readout.TextEditable = false

	local control = self:NewControl("Range", frame.Row, options, {
		Value = start,
		Coerce = function(value)
			if type(value) ~= "table" or type(value.Min) ~= "number" or type(value.Max) ~= "number" then
				return nil
			end
			if value.Min ~= value.Min or value.Max ~= value.Max then
				return nil
			end
			local first = frame.Snap(min(value.Min, value.Max))
			local second = frame.Snap(max(value.Min, value.Max))
			return { Min = first, Max = second }
		end,
		Same = function(left, right)
			return left.Min == right.Min and left.Max == right.Max
		end,
		Render = function(value)
			show(value)
			ui:Move(low, { Value = (value.Min - frame.Min) / frame.Span }, "Snappy")
			ui:Move(high, { Value = (value.Max - frame.Min) / frame.Span }, "Snappy")
		end,
	})
	local holdsLow = true
	self:DragArea(frame.Hitbox, function(x)
		local value = frame.Min + x * frame.Span
		if holdsLow then
			control:Set({ Min = min(value, control.Value.Max), Max = control.Value.Max })
		else
			control:Set({ Min = control.Value.Min, Max = max(value, control.Value.Min) })
		end
	end, function(x)
		local value = frame.Min + x * frame.Span
		local toLow = math.abs(value - control.Value.Min)
		local toHigh = math.abs(value - control.Value.Max)
		holdsLow = if toLow == toHigh then value < control.Value.Min else toLow < toHigh
		frame.Press(true)
		if holdsLow then
			pressLow(true)
		else
			pressHigh(true)
		end
	end, function()
		frame.Press(false)
		pressLow(false)
		pressHigh(false)
	end)
	return control
end

function Panel:Stepper(options)
	local ui = self.Ui
	local minimum = options.Min or 0
	local maximum = options.Max or 10
	local step = options.Step or 1
	if maximum <= minimum or step <= 0 then
		error("Vertex stepper '" .. options.Name .. "' needs Max > Min and Step > 0", 2)
	end
	local row = self:AddControlRow(options, 0, 108)
	local start = snapToStep(options.Default or minimum, minimum, maximum, step)
	local box = ui:Plate({
		Name = "Stepper", AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0, row.HeadHeight / 2), Size = px(100, 24), ClipsDescendants = true,
		ZIndex = 3,
	}, "Base", 6)
	ui:Stroke(box, "Line", 0)
	box.Parent = row.Body
	local label = ui:Text({
		Position = px(24, 0), Size = UDim2.new(1, -48, 1, 0), Font = MONO_FONT, TextSize = 13,
		TextXAlignment = ALIGN_CENTER,
		Text = formatNumber(start) .. (options.Suffix or ""),
		Parent = box,
	})
	local previous = start
	local control = self:NewControl("Stepper", row, options, {
		Value = start,
		Coerce = function(value)
			if type(value) ~= "number" or value ~= value then
				return nil
			end
			return snapToStep(clamp(value, minimum, maximum), minimum, maximum, step)
		end,
		Render = function(value)
			label.Text = formatNumber(value) .. (options.Suffix or "")
			ui:Put(label, { Position = px(24, if value > previous then 18 else -18) })
			ui:Move(label, { Position = px(24, 0) }, "Snappy")
			previous = value
		end,
	})
	for name, sign in { Minus = -1, Plus = 1 } do
		local button = ui:Hit({
			Name = name,
			Position = if sign < 0 then UDim2.new() else UDim2.new(1, -24, 0, 0),
			Size = UDim2.new(0, 24, 1, 0), ZIndex = 2, Parent = box,
		})
		local icon = ui:Icon(button, name, 12, rel(0.5, 0.5))
		hover(button, function()
			icon:Tint("Text", "Quick")
		end, function()
			icon:Tint("Muted", "Fade")
		end)
		button.Activated:Connect(function()
			local before = control.Value
			control:Set(before + sign * step)
			if control.Value == before then
				ui:Kick(label, "Position", px(sign * 160, 0), "Jolt")
			end
		end)
	end
	return control
end

-- Segmented ------------------------------------------------------------------

function Panel:Segmented(options)
	local ui = self.Ui
	local choices = options.Options
	local start = table.find(choices, options.Default) or 1
	local row = self:AddControlRow(options, 38, 0)
	local count = #choices

	local track = ui:Plate({
		Name = "Track", Position = px(8, row.HeadHeight - 3), Size = UDim2.new(1, -16, 0, 32),
		ClipsDescendants = true, ZIndex = 3,
	}, "Base", 6)
	ui:Stroke(track, "Line", 0)
	track.Parent = row.Body
	local thumb = ui:Plate({ Name = "Thumb", AnchorPoint = CENTER }, "Raised", 5)
	thumb.Parent = track
	ui:Plate({
		AnchorPoint = Vector2.new(0.5, 1), Position = rel(0.5, 1), Size = UDim2.new(1, -20, 0, 2),
		Parent = thumb,
	}, "Accent", 1)
	local travel = Motion.Driver(start, function(position, velocity)
		local stretch = min(math.abs(velocity) * 1.4, 16)
		thumb.Position = rel((position - 0.5) / count, 0.5)
		thumb.Size = UDim2.new(1 / count, -4 + stretch, 1, -4)
	end)
	travel.Apply(start, 0)

	local labels = {}
	local control = self:NewControl("Segmented", row, options, {
		Value = choices[start],
		Coerce = function(value)
			return if table.find(choices, value) then value else nil
		end,
		Render = function(value)
			for choice, label in labels do
				ui:Paint(label, "TextColor3", if choice == value then "Text" else "Muted", "Quick")
			end
			ui:Move(travel, { Value = table.find(choices, value) }, "Morph")
		end,
	})
	for index, choice in choices do
		local button = ui:Hit({
			Name = choice, Position = rel((index - 1) / count, 0), Size = rel(1 / count, 1), ZIndex = 2,
			Parent = track,
		})
		labels[choice] = ui:Text({
			Size = rel(1, 1), Font = STRONG_FONT, TextSize = 13, TextXAlignment = ALIGN_CENTER,
			TextTruncate = ELLIPSIS, Text = choice, Parent = button,
		}, if index == start then "Text" else "Muted")
		button.Activated:Connect(function()
			control:Set(choice)
		end)
	end
	return control
end

-- Dropdown, single or multi --------------------------------------------------

local DROPDOWN_ROW = 28
local DROPDOWN_VISIBLE = 7

function Panel:Dropdown(options)
	local ui = self.Ui
	local multi = options.Multi == true
	local choices = table.clone(options.Options or {})
	local row = self:AddControlRow(options, 0, 130)
	local expanded = false
	local entries = {}

	local current = ui:Text({
		Name = "Current", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -28, 0, 0),
		Size = px(110, row.HeadHeight), TextSize = 13, TextXAlignment = ALIGN_RIGHT, TextTruncate = ELLIPSIS,
		ZIndex = 2, Parent = row.Body,
	}, "AccentText")
	local chevron = ui:Icon(row.Body, "ChevronDown", 14, UDim2.new(1, -15, 0, row.HeadHeight / 2))
	local list = create("ScrollingFrame", {
		Name = "List", Position = px(6, row.HeadHeight), Size = UDim2.new(1, -12, 0, 0),
		BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(), Visible = false,
		ZIndex = 3,
	})
	ui:Paint(list, "ScrollBarImageColor3", "Muted")
	list.Parent = row.Body

	local function isPicked(value, choice)
		if multi then
			return table.find(value, choice) ~= nil
		end
		return value == choice
	end
	local function coerce(value)
		if not multi then
			return if table.find(choices, value) then value else nil
		end
		if type(value) ~= "table" then
			return nil
		end
		local picked = {}
		for _, choice in choices do
			if table.find(value, choice) then
				insert(picked, choice)
			end
		end
		return picked
	end
	local function describe(value)
		if multi then
			return if #value == 0 then "None" elseif #value > 2 then #value .. " selected" else table.concat(value, ", ")
		end
		return value or "None"
	end
	local shown
	local function render(value)
		local text = describe(value)
		if text ~= shown then
			shown = text
			ui:Decode(current, text)
		end
		for _, entry in entries do
			local picked = isPicked(value, entry.Choice)
			ui:Paint(entry.Label, "TextColor3", if picked then "Text" else "Muted", "Quick")
			ui:Move(entry.Mark, { Scale = if picked then 1 else 0 }, "Bouncy")
		end
	end

	local start = options.Default
	if multi then
		start = coerce(options.Default or {})
	elseif start == nil and not options.AllowNone then
		start = choices[1]
	end
	local control = self:NewControl("Dropdown", row, options, {
		Value = start, Coerce = coerce, Render = render,
		Same = if multi
			then function(left, right)
				return table.concat(left, "\n") == table.concat(right, "\n")
			end
			else nil,
	})

	local function listHeight()
		return min(#choices, DROPDOWN_VISIBLE) * DROPDOWN_ROW
	end
	local function setExpanded(nextExpanded)
		expanded = nextExpanded
		list.Visible = true
		list.Size = UDim2.new(1, -12, 0, listHeight())
		list.CanvasSize = px(0, #choices * DROPDOWN_ROW)
		local extra = if expanded then listHeight() + 6 else 0
		self:ResizeRow(row, row.HeadHeight + extra, if expanded then "Morph" else "Snappy")
		ui:Move(chevron.Frame, { Rotation = if expanded then 180 else 0 }, "Bouncy")
		for index, entry in entries do
			local home = px(0, (index - 1) * DROPDOWN_ROW)
			local delay = min(index, DROPDOWN_VISIBLE) * 0.022
			if expanded then
				ui:Put(entry.Button, { Position = home + px(-14, 0) })
				ui:Put(entry.Label, { TextTransparency = 1 })
				ui:Move(entry.Button, { Position = home }, "Snappy", delay)
				ui:Move(entry.Label, { TextTransparency = 0 }, "Fade", delay)
			else
				ui:Move(entry.Label, { TextTransparency = 1 }, "Quick")
			end
		end
	end

	local function rebuild()
		for _, entry in entries do
			entry.Button:Destroy()
		end
		table.clear(entries)
		for index, choice in choices do
			local button = ui:Hit({
				Name = choice, Position = px(0, (index - 1) * DROPDOWN_ROW),
				Size = UDim2.new(1, -4, 0, DROPDOWN_ROW - 2),
			})
			corner(5).Parent = button
			ui:Paint(button, "BackgroundColor3", "Line")
			button.Parent = list
			local picked = isPicked(control.Value, choice)
			local label = ui:Text({
				Position = px(8, 0), Size = UDim2.new(1, -36, 1, 0), TextSize = 13,
				TextTransparency = if expanded then 0 else 1,
				TextTruncate = ELLIPSIS, Text = choice, Parent = button,
			}, if picked then "Text" else "Muted")
			local check = ui:Icon(button, "Check", 14, UDim2.new(1, -14, 0.5, 0), "Accent")
			local mark = create("UIScale", { Scale = if picked then 1 else 0, Parent = check.Frame })
			insert(entries, { Button = button, Label = label, Mark = mark, Choice = choice })

			hover(button, function()
				ui:Move(button, { BackgroundTransparency = 0.4 }, "Quick")
			end, function()
				ui:Move(button, { BackgroundTransparency = 1 }, "Fade")
			end)
			button.Activated:Connect(function()
				if not expanded then
					return
				end
				if multi then
					local picks = table.clone(control.Value)
					local at = table.find(picks, choice)
					if at then
						table.remove(picks, at)
					else
						insert(picks, choice)
					end
					control:Set(picks)
				else
					control:Set(choice)
					setExpanded(false)
				end
			end)
		end
	end

	function control:SetOptions(nextChoices)
		choices = table.clone(nextChoices)
		local kept = coerce(self.Value)
		local changed = if multi then #kept ~= #self.Value else kept ~= self.Value
		self.Value = kept
		rebuild()
		render(kept)
		if expanded then
			setExpanded(true)
		end
		if changed then
			self:Notify(false)
		end
		return self
	end

	rebuild()
	shown = describe(start)
	current.Text = shown
	row.Hit.Activated:Connect(function(input)
		ui:Ripple(row.Body, input)
		setExpanded(not expanded)
	end)
	return control
end

-- Keybinds -------------------------------------------------------------------

local KEY_MODES = { "Press", "Toggle", "Hold", "Always" }

local function serializeKey(key)
	if not key then
		return "None"
	end
	local family = if key.EnumType == Enum.UserInputType then "UserInputType" else "KeyCode"
	return family .. "." .. key.Name
end

local function parseKey(text)
	local family, name = string.match(text, "^(%a+)%.(%w+)$")
	local source = if family == "KeyCode"
		then Enum.KeyCode
		elseif family == "UserInputType" then Enum.UserInputType
		else nil
	if not source then
		return nil
	end
	local found, key = pcall(function()
		return source[name]
	end)
	return if found then key else nil
end

function Panel:AttachKey(row, right, binding, options)
	local ui = self.Ui
	local chip = ui:Hit({
		Name = "Chip", AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -right, 0, row.HeadHeight / 2), Size = px(30, 22), BackgroundTransparency = 0,
		ClipsDescendants = true, ZIndex = 3,
	})
	corner(5).Parent = chip
	ui:Paint(chip, "BackgroundColor3", "Base")
	ui:Stroke(chip, "Line", 0)
	chip.Parent = row.Body
	local glow = ui:Plate({
		Name = "Glow", Size = rel(1, 1), BackgroundTransparency = 1, Parent = chip,
	}, "Accent", 5)
	local label = ui:Text({
		Size = rel(1, 1), Font = MONO_FONT, TextSize = 12, TextXAlignment = ALIGN_CENTER, ZIndex = 2,
		Parent = chip,
	}, "Muted")

	local onWidth
	local function show(text)
		label.Text = text
		local width = max(ceil(measure(text, 12, MONO_FONT).X) + 16, 26)
		ui:Move(chip, { Size = px(width, 22) }, "Snappy")
		if onWidth then
			onWidth(width)
		end
	end
	local stopPulse
	local function settle()
		if stopPulse then
			stopPulse()
			stopPulse = nil
		end
		ui:Move(glow, { BackgroundTransparency = 1 }, "Fade")
		show(ui:KeyName(binding.Key))
	end

	local control = self:NewControl("Keybind", row, options, {
		Value = { Key = binding.Key, Mode = binding.Mode },
		Coerce = function(value, previous)
			if typeof(value) == "EnumItem" then
				return { Key = value, Mode = previous.Mode }
			end
			if type(value) ~= "table" or not table.find(KEY_MODES, value.Mode) then
				return nil
			end
			return { Key = value.Key, Mode = value.Mode }
		end,
		Same = function(left, other)
			return left.Key == other.Key and left.Mode == other.Mode
		end,
		Render = function(value)
			ui:SetBinding(binding, value.Key, value.Mode)
			settle()
		end,
		Save = function(value)
			return { Key = serializeKey(value.Key), Mode = value.Mode }
		end,
		Load = function(saved)
			return { Key = parseKey(saved.Key), Mode = saved.Mode }
		end,
	})
	control.Binding = binding

	function control:GetState()
		return binding.State
	end
	function control:TrackWidth(handler)
		onWidth = handler
		show(label.Text)
	end
	function control:Listen()
		show("...")
		ui.Motion:Forget(glow, "BackgroundTransparency")
		if stopPulse then
			stopPulse()
		end
		stopPulse = ui:Tick(function(_, now)
			glow.BackgroundTransparency = 0.7 + math.sin(now * 7) * 0.22
		end)
		ui.Listening = {
			Commit = function(key)
				settle()
				control:Set({ Key = key, Mode = control.Value.Mode })
				ui:PulseFrom(chip, 34)
			end,
			Cancel = settle,
		}
	end
	chip.Activated:Connect(function()
		control:Listen()
	end)
	settle()
	return control
end

function Panel:Keybind(options)
	local ui = self.Ui
	local row = self:AddControlRow(options, 0, 120)
	local binding = ui:NewBinding(options.Name, options.Default, options.Mode, function(state)
		fire(options.Callback, state)
	end)
	binding.Listed = options.Listed ~= false
	local control = self:AttachKey(row, 8, binding, {
		Name = options.Name, Flag = options.Flag, NoSave = options.NoSave, Callback = options.Changed,
	})

	if options.LockMode ~= true then
		local modeButton = ui:Hit({
			Name = "Mode", AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -44, 0, row.HeadHeight / 2), Size = px(52, 22), ZIndex = 3,
			Parent = row.Body,
		})
		local modeLabel = ui:Text({
			Size = rel(1, 1), TextSize = 12, TextXAlignment = ALIGN_RIGHT, Text = binding.Mode,
			Parent = modeButton,
		}, "Muted")
		control:TrackWidth(function(width)
			ui:Move(modeButton, { Position = UDim2.new(1, -width - 16, 0, row.HeadHeight / 2) }, "Snappy")
		end)
		hover(modeButton, function()
			ui:Paint(modeLabel, "TextColor3", "AccentText", "Quick")
		end, function()
			ui:Paint(modeLabel, "TextColor3", "Muted", "Fade")
		end)
		modeButton.Activated:Connect(function()
			local index = table.find(KEY_MODES, control.Value.Mode) or 1
			control:Set({ Key = control.Value.Key, Mode = KEY_MODES[index % #KEY_MODES + 1] })
		end)
		insert(control.Watchers, function(value)
			ui:Decode(modeLabel, value.Mode)
		end)
	end
	return control
end

-- Text input -----------------------------------------------------------------

function Panel:Input(options)
	local ui = self.Ui
	local row = self:AddControlRow(options, 0, 144)
	local limit = options.MaxLength or 200
	local field = ui:Plate({
		Name = "Field", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, row.HeadHeight / 2),
		Size = px(130, 24), ClipsDescendants = true, ZIndex = 3,
	}, "Base", 6)
	local ring = ui:Stroke(field, "Line", 0)
	field.Parent = row.Body
	local box = create("TextBox", {
		Position = px(8, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1,
		ClearTextOnFocus = false, ClipsDescendants = true, Font = BODY_FONT, TextSize = 13,
		TextXAlignment = ALIGN_LEFT,
		Text = options.Default or "",
		PlaceholderText = options.Placeholder or "",
	})
	ui:Paint(box, "TextColor3", "Text")
	ui:Paint(box, "PlaceholderColor3", "Muted")
	box.Parent = field
	local underline = create("Frame", {
		Name = "Underline", AnchorPoint = Vector2.new(0.5, 1), Position = rel(0.5, 1), Size = px(0, 2),
	})
	ui:Paint(underline, "BackgroundColor3", "Accent")
	underline.Parent = field

	local control = self:NewControl("Input", row, options, {
		Value = box.Text,
		Coerce = function(value)
			if type(value) ~= "string" or (options.Numeric and value ~= "" and not tonumber(value)) then
				return nil
			end
			return string.sub(value, 1, limit)
		end,
		Render = function(value)
			if box.Text ~= value then
				box.Text = value
			end
		end,
	})
	box.Focused:Connect(function()
		ui:Move(underline, { Size = UDim2.new(1, 0, 0, 2) }, "Snappy")
		ui:Paint(ring, "Color", "Muted", "Quick")
	end)
	box.FocusLost:Connect(function(enterPressed)
		ui:Move(underline, { Size = px(0, 2) }, "Snappy")
		ui:Paint(ring, "Color", "Line", "Fade")
		control:Set(box.Text)
		if box.Text ~= control.Value then
			box.Text = control.Value
			ui:Kick(field, "Position", px(260, 0), "Jolt")
		end
		fire(options.Submitted, control.Value, enterPressed)
	end)
	if options.Live then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			control:Set(box.Text)
		end)
	end
	return control
end

-- Colour picker --------------------------------------------------------------

local COLOR_PANEL = 134

local function rainbow()
	local points = {}
	for index = 0, 6 do
		insert(points, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6 % 1, 0.85, 1)))
	end
	return ColorSequence.new(points)
end

function Panel:AttachColor(row, right, options)
	local ui = self.Ui
	local hue, saturation, brightness = options.Default:ToHSV()
	local expanded = false
	local top = row.HeadHeight

	local swatch = ui:Hit({
		Name = "Swatch", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -right, 0, top / 2),
		Size = px(26, 18), BackgroundTransparency = 0, BackgroundColor3 = options.Default, ZIndex = 3,
		Parent = row.Body,
	})
	corner(4).Parent = swatch
	ui:Stroke(swatch, "Text", 0.75)

	local panel = blank({
		Name = "Panel", Position = px(8, top), Size = UDim2.new(1, -16, 0, COLOR_PANEL - 10), Visible = false,
		ZIndex = 3, Parent = row.Body,
	})
	local plane = ui:Hit({
		Name = "Plane", Size = UDim2.new(1, -92, 0, 98), BackgroundColor3 = WHITE, BackgroundTransparency = 0,
		Parent = panel,
	})
	corner(5).Parent = plane
	local tint = create("UIGradient", { Parent = plane })
	create("Frame", {
		Name = "Shade", Size = rel(1, 1), BackgroundColor3 = BLACK, Parent = plane,
	}, { corner(5), create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
	local cursor = create("Frame", {
		Name = "Cursor", AnchorPoint = CENTER, Size = px(10, 10), ZIndex = 3, Parent = plane,
	}, { round() })
	create("UIStroke", { Color = WHITE, Thickness = 1.5, Parent = cursor })

	local spectrum = ui:Hit({
		Name = "Spectrum", Position = px(0, 108), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = WHITE,
		BackgroundTransparency = 0, Parent = panel,
	})
	corner(3).Parent = spectrum
	create("UIGradient", { Color = rainbow(), Parent = spectrum })
	local marker = create("Frame", {
		Name = "Marker", AnchorPoint = CENTER, Size = px(5, 16), ZIndex = 3, Parent = spectrum,
	}, { corner(2) })
	create("UIStroke", { Color = WHITE, Thickness = 1.5, Parent = marker })

	local preview = create("Frame", {
		Name = "Preview", AnchorPoint = Vector2.new(1, 0), Position = rel(1, 0), Size = px(84, 34),
		BackgroundColor3 = options.Default, Parent = panel,
	}, { corner(5) })
	local hexBox = create("TextBox", {
		Name = "Hex", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 40), Size = px(84, 26),
		ClearTextOnFocus = false, Font = MONO_FONT, TextSize = 12, Text = "",
	}, { corner(5) })
	ui:Paint(hexBox, "BackgroundColor3", "Base")
	ui:Paint(hexBox, "TextColor3", "Text")
	hexBox.Parent = panel
	local cycle = ui:Hit({
		Name = "Cycle", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 72), Size = px(84, 26),
		BackgroundTransparency = 0,
	})
	corner(5).Parent = cycle
	ui:Paint(cycle, "BackgroundColor3", "Line")
	cycle.Parent = panel
	local cycleLabel = ui:Text({
		Size = rel(1, 1), TextSize = 12, TextXAlignment = ALIGN_CENTER, Text = "Cycle hue", Parent = cycle,
	})

	local function paint(color, presetName)
		swatch.BackgroundColor3 = color
		preview.BackgroundColor3 = color
		cursor.BackgroundColor3 = color
		marker.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		tint.Color = ColorSequence.new(WHITE, Color3.fromHSV(hue, 1, 1))
		if not hexBox:IsFocused() then
			hexBox.Text = "#" .. string.upper(color:ToHex())
		end
		ui:Move(cursor, { Position = rel(saturation, 1 - brightness) }, presetName)
		ui:Move(marker, { Position = rel(hue, 0.5) }, presetName)
	end

	local control = self:NewControl("Color", row, options, {
		Value = options.Default,
		Coerce = function(value)
			return if typeof(value) == "Color3" then value else nil
		end,
		Same = function(left, other)
			return left:ToHex() == other:ToHex()
		end,
		Render = function(color)
			hue, saturation, brightness = color:ToHSV()
			paint(color, "Morph")
		end,
		Save = function(color)
			return color:ToHex()
		end,
		Load = function(saved)
			return Color3.fromHex(saved)
		end,
	})

	-- Picking keeps hue and saturation even where the colour itself (black, grey) no longer carries them.
	local function pick()
		local color = Color3.fromHSV(hue, saturation, brightness)
		control.Value = color
		paint(color, "Quick")
		control:Notify(false)
	end
	local stopCycle
	local function setCycling(active)
		if stopCycle then
			stopCycle()
			stopCycle = nil
		end
		ui:Paint(cycle, "BackgroundColor3", if active then "Accent" else "Line", "Quick")
		ui:Paint(cycleLabel, "TextColor3", if active then "OnAccent" else "Text", "Quick")
		if active then
			saturation = max(saturation, 0.6)
			brightness = max(brightness, 0.8)
			stopCycle = ui:Tick(function(dt)
				hue = (hue + dt * 0.12) % 1
				pick()
			end)
		end
	end
	self:DragArea(plane, function(x, y)
		saturation = x
		brightness = 1 - y
		pick()
	end, function()
		setCycling(false)
		ui:Move(cursor, { Size = px(16, 16) }, "Bouncy")
	end, function()
		ui:Move(cursor, { Size = px(10, 10) }, "Bouncy")
	end)
	self:DragArea(spectrum, function(x)
		hue = min(x, 0.999)
		pick()
	end, function()
		setCycling(false)
		ui:Move(marker, { Size = px(7, 20) }, "Bouncy")
	end, function()
		ui:Move(marker, { Size = px(5, 16) }, "Bouncy")
	end)
	cycle.Activated:Connect(function()
		setCycling(stopCycle == nil)
	end)
	hexBox.FocusLost:Connect(function()
		local valid, color = pcall(Color3.fromHex, hexBox.Text)
		if valid then
			control:Set(color)
		else
			ui:Kick(hexBox, "Position", px(260, 0), "Jolt")
		end
		hexBox.Text = "#" .. string.upper(control.Value:ToHex())
	end)

	function control:Toggle()
		expanded = not expanded
		panel.Visible = true
		self.Container:ResizeRow(row, top + (if expanded then COLOR_PANEL else 0), if expanded then "Morph" else "Snappy")
		if expanded then
			ui:Put(panel, { Position = px(8, top - 16) })
		end
		ui:Move(panel, { Position = px(8, top) }, "Snappy")
	end
	swatch.Activated:Connect(function()
		control:Toggle()
	end)
	paint(options.Default, "Quick")
	return control
end

function Panel:Color(options)
	local row = self:AddControlRow(options, 0, 40)
	local control = self:AttachColor(row, 8, {
		Name = options.Name,
		Default = options.Default or WHITE,
		Flag = options.Flag, NoSave = options.NoSave, Callback = options.Callback,
	})
	row.Hit.Activated:Connect(function(input)
		self.Ui:Ripple(row.Body, input)
		control:Toggle()
	end)
	return control
end

-- Data displays --------------------------------------------------------------

-- A line chart with a faint filled area. Everything is laid out in pixels of the size given here.
function Vertex:LineChart(parent, size, samples, role)
	local frame = blank({ Name = "Chart", Size = px(size.X, size.Y), ZIndex = 2 })
	for index = 0, 2 do
		local guide = self:Hairline(frame, rel(0, index / 2), UDim2.new(1, 0, 0, 1))
		guide.BackgroundTransparency = 0.5
	end
	local segments = {}
	local columns = {}
	for index = 1, samples - 1 do
		local segment = create("Frame", { AnchorPoint = CENTER, ZIndex = 5 })
		self:Paint(segment, "BackgroundColor3", role or "Accent")
		segment.Parent = frame
		segments[index] = segment
		local column = create("Frame", { AnchorPoint = Vector2.new(0, 1), BackgroundTransparency = 0.88, ZIndex = 4 })
		self:Paint(column, "BackgroundColor3", role or "Accent")
		column.Parent = frame
		columns[index] = column
	end
	local tip = create("Frame", { Name = "Tip", AnchorPoint = CENTER, Size = px(6, 6), ZIndex = 6 }, { round() })
	self:Paint(tip, "BackgroundColor3", role or "Accent")
	tip.Parent = frame
	frame.Parent = parent

	local values = {}
	local chart = { Frame = frame, Width = size.X }
	local function draw()
		if #values < 2 then
			return
		end
		local lowest = math.huge
		local highest = -math.huge
		for _, value in values do
			lowest = min(lowest, value)
			highest = max(highest, value)
		end
		local margin = max((highest - lowest) * 0.2, math.abs(highest) * 0.05, 0.001)
		lowest = lowest - margin
		highest = highest + margin
		local stepX = chart.Width / (samples - 1)
		local function heightOf(value)
			return size.Y - (value - lowest) / (highest - lowest) * size.Y
		end
		for index = 1, samples - 1 do
			local fromY = heightOf(values[index])
			local toY = heightOf(values[index + 1])
			local rise = toY - fromY
			local segment = segments[index]
			segment.Position = px((index - 0.5) * stepX, (fromY + toY) / 2)
			segment.Size = px(math.sqrt(stepX * stepX + rise * rise) + 1, 1.5)
			segment.Rotation = math.deg(math.atan2(rise, stepX))
			local column = columns[index]
			local left = floor((index - 1) * stepX)
			column.Position = UDim2.new(0, left, 1, 0)
			column.Size = px(floor(index * stepX) - left, size.Y - (fromY + toY) / 2)
		end
		tip.Position = px(chart.Width, heightOf(values[samples]))
	end
	function chart:Push(value)
		if #values == 0 then
			values = table.create(samples, value)
		else
			table.remove(values, 1)
			insert(values, value)
		end
		draw()
	end
	function chart:SetWidth(width)
		self.Width = width
		frame.Size = px(width, size.Y)
		draw()
	end
	return chart
end

-- An instrument dial made of ticks that light up one after another.
function Vertex:Dial(parent, size, position, tickCount)
	local frame = blank({
		Name = "Dial", AnchorPoint = CENTER, Position = position, Size = px(size, size), ZIndex = 2,
	})
	local ticks = {}
	for index = 1, tickCount do
		local angle = -135 + (index - 1) / (tickCount - 1) * 270
		local radians = math.rad(angle)
		local radius = size / 2 - 5
		local tick = self:Plate({
			AnchorPoint = CENTER,
			Position = UDim2.new(0.5, math.sin(radians) * radius, 0.5, -math.cos(radians) * radius),
			Size = px(2, 9), Rotation = angle, Parent = frame,
		}, "Line", 1)
		ticks[index] = { Frame = tick, Lit = false }
	end
	frame.Parent = parent

	local dial = { Frame = frame }
	local driver = Motion.Driver(0, function(fraction)
		for index, tick in ticks do
			local lit = fraction > 0 and (index - 1) / (tickCount - 1) <= fraction + 0.001
			if lit ~= tick.Lit then
				tick.Lit = lit
				self:Paint(tick.Frame, "BackgroundColor3", if lit then "Accent" else "Line", "Quick")
				self:Move(tick.Frame, { Size = px(2, if lit then 11 else 9) }, "Bouncy")
			end
		end
	end)
	local motion = self.Motion
	function dial:Set(fraction)
		motion:To(driver, { Value = clamp(fraction, 0, 1) }, "Morph")
	end
	return dial
end

function Panel:Chart(options)
	local ui = self.Ui
	local height = options.Height or 64
	local row = self:AddControlRow(options, height + 8, 110)
	local readout = ui:Text({
		Name = "Readout", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 10),
		Size = px(110, 20), Font = MONO_FONT, TextSize = 13, TextXAlignment = ALIGN_RIGHT, ZIndex = 2,
		Parent = row.Body,
	})
	local function innerWidth()
		return (self.Column.Width or 300) - PANEL_PADDING * 2 - 20
	end
	local chart = ui:LineChart(row.Body, Vector2.new(innerWidth(), height), options.Samples or 48, options.Role)
	chart.Frame.Position = px(8, row.HeadHeight)
	insert(self.Column.Reflows, function()
		chart:SetWidth(innerWidth())
	end)
	local handle = {}
	function handle:Push(value)
		chart:Push(value)
		readout.Text = formatNumber(floor(value * 10 + 0.5) / 10) .. (options.Suffix or "")
	end
	return handle
end

function Panel:Gauges(list)
	local ui = self.Ui
	local row = self:AddPlainRow(118)
	local gauges = {}
	for index, options in list do
		local cell = blank({
			Name = options.Name, Position = rel((index - 1) / #list, 0), Size = rel(1 / #list, 1),
			Parent = row.Body,
		})
		local dial = ui:Dial(cell, 92, UDim2.new(0.5, 0, 0, 50), 28)
		local value = ui:Text({
			AnchorPoint = CENTER, Position = UDim2.new(0.5, 0, 0, 48), Size = px(64, 24), Font = MONO_FONT,
			TextSize = 18, TextXAlignment = ALIGN_CENTER, ZIndex = 3, Parent = cell,
		})
		ui:Text({
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.new(1, -8, 0, 16), TextSize = 12, TextXAlignment = ALIGN_CENTER,
			TextTruncate = ELLIPSIS, Text = options.Name, Parent = cell,
		}, "Muted")
		local minimum = options.Min or 0
		local maximum = max(options.Max or 100, minimum + 0.001)
		local number = Motion.Driver(minimum, function(shown)
			value.Text = tostring(floor(shown + 0.5)) .. (options.Suffix or "")
		end)
		local handle = {}
		function handle:Set(nextValue)
			ui:Move(number, { Value = nextValue }, "Snappy")
			dial:Set((nextValue - minimum) / (maximum - minimum))
			return handle
		end
		number.Apply(minimum)
		handle:Set(options.Value or minimum)
		gauges[options.Name] = handle
	end
	return gauges
end

function Panel:Progress(options)
	local ui = self.Ui
	local row = self:AddControlRow(options, 10, 70)
	local readout = ui:Text({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 10), Size = px(60, 20),
		Font = MONO_FONT, TextSize = 13, TextXAlignment = ALIGN_RIGHT, ZIndex = 2, Parent = row.Body,
	})
	local track = ui:Plate({
		Name = "Track", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -9),
		Size = UDim2.new(1, -16, 0, 4), ZIndex = 2,
	}, "Line", 2)
	track.Parent = row.Body
	local fill = create("Frame", { Name = "Fill", Size = rel(0, 1), Parent = track }, { corner(2) })
	ui.Skin:AccentFill(fill, 0)
	local playSheen = ui:Sheen(row.Body, 6)
	local driver = Motion.Driver(0, function(value)
		fill.Size = rel(clamp(value, 0, 1), 1)
		readout.Text = tostring(floor(clamp(value, 0, 1) * 100 + 0.5)) .. "%"
	end)
	driver.Apply(0)
	local handle = {}
	function handle:Set(value)
		value = clamp(value, 0, 1)
		ui:Move(driver, { Value = value }, "Morph")
		if value >= 1 then
			playSheen()
		end
		return handle
	end
	handle:Set(options.Value or 0)
	return handle
end

function Panel:Tiles(list)
	local ui = self.Ui
	local row = self:AddPlainRow(58)
	local tiles = {}
	for index, options in list do
		local cell = blank({
			Name = options.Name, Position = rel((index - 1) / #list, 0), Size = rel(1 / #list, 1),
			Parent = row.Body,
		})
		if index > 1 then
			ui:Hairline(cell, px(0, 8), UDim2.new(0, 1, 1, -16))
		end
		local value = ui:Text({
			Position = px(14, 7), Size = UDim2.new(1, -20, 0, 26), Font = MONO_FONT, TextSize = 22,
			TextTruncate = ELLIPSIS, Parent = cell,
		})
		ui:Text({
			Position = px(14, 34), Size = UDim2.new(1, -20, 0, 16), TextSize = 12, TextTruncate = ELLIPSIS,
			Text = options.Name, Parent = cell,
		}, "Muted")
		local suffix = options.Suffix or ""
		local driver = Motion.Driver(0, function(shown)
			value.Text = tostring(floor(shown + 0.5)) .. suffix
		end)
		local handle = {}
		function handle:Set(nextValue)
			if type(nextValue) == "number" then
				ui:Move(driver, { Value = nextValue }, "Morph")
			elseif value.Text ~= tostring(nextValue) then
				ui:Decode(value, tostring(nextValue))
			end
			return handle
		end
		driver.Apply(0)
		handle:Set(options.Value or 0)
		tiles[options.Name] = handle
	end
	return tiles
end

-- A sortable table. Rows glide to their new place when the order changes; the first column identifies a row.
local TABLE_ROW = 26
local TABLE_LIMIT = 100

function Panel:Table(options)
	local ui = self.Ui
	local columns = options.Columns
	local visibleRows = options.VisibleRows or 6
	local row = self:AddPlainRow(TABLE_ROW + 2 + visibleRows * TABLE_ROW)
	local share = 1 / #columns
	local sortColumn = options.SortBy or 1
	local descending = false
	local selected
	local data = {}
	local lines = {}
	local arrows = {}

	local head = blank({ Name = "Head", Size = UDim2.new(1, 0, 0, TABLE_ROW), ZIndex = 2, Parent = row.Body })
	ui:Hairline(head, UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1))
	local list = create("ScrollingFrame", {
		Name = "List", Position = px(0, TABLE_ROW + 2), Size = UDim2.new(1, 0, 1, -TABLE_ROW - 2),
		BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(), ZIndex = 2,
	})
	ui:Paint(list, "ScrollBarImageColor3", "Muted")
	list.Parent = row.Body

	local handle = {}
	local function text(value)
		return if type(value) == "number" then formatNumber(value) else tostring(value)
	end
	local function mark(line, active)
		ui:Move(line.Frame, { BackgroundTransparency = if active then 0.35 else 1 }, "Quick")
		ui:Move(line.Bar, { Size = px(2, if active then 14 else 0) }, "Bouncy")
	end
	local function build(id)
		local frame = ui:Hit({ Name = "Line", Size = UDim2.new(1, -4, 0, TABLE_ROW - 2) })
		corner(5).Parent = frame
		ui:Paint(frame, "BackgroundColor3", "Line")
		local bar = ui:Plate({
			AnchorPoint = Vector2.new(0, 0.5), Position = rel(0, 0.5), Size = px(2, 0), ZIndex = 2,
			Parent = frame,
		}, "Accent", 1)
		local cells = {}
		for index in columns do
			cells[index] = ui:Text({
				Position = UDim2.new((index - 1) * share, 8, 0, 0), Size = UDim2.new(share, -12, 1, 0),
				Font = if index == 1 then BODY_FONT else MONO_FONT,
				TextSize = if index == 1 then 13 else 12,
				TextTruncate = ELLIPSIS, Parent = frame,
			}, if index == 1 then "Text" else "Muted")
		end
		frame.Parent = list
		local line = { Frame = frame, Bar = bar, Cells = cells }
		hover(frame, function()
			if selected ~= id then
				ui:Move(frame, { BackgroundTransparency = 0.7 }, "Quick")
			end
		end, function()
			if selected ~= id then
				ui:Move(frame, { BackgroundTransparency = 1 }, "Fade")
			end
		end)
		frame.Activated:Connect(function()
			handle:Select(id)
		end)
		return line
	end
	local function arrange()
		table.sort(data, function(left, right)
			local first = left[sortColumn]
			local second = right[sortColumn]
			if type(first) ~= type(second) then
				first, second = tostring(first), tostring(second)
			end
			if first == second then
				return tostring(left[1]) < tostring(right[1])
			end
			if descending then
				return first > second
			end
			return first < second
		end)
		local present = {}
		for index, entry in data do
			local id = tostring(entry[1])
			present[id] = true
			local home = px(0, (index - 1) * TABLE_ROW)
			local line = lines[id]
			if not line then
				line = build(id)
				lines[id] = line
				line.Frame.Position = home + px(-18, 0)
			end
			for column, cell in line.Cells do
				cell.Text = text(entry[column])
			end
			ui:Move(line.Frame, { Position = home }, "Morph", min(index, 12) * 0.012)
		end
		for id, line in lines do
			if not present[id] then
				lines[id] = nil
				line.Frame:Destroy()
				if selected == id then
					selected = nil
				end
			end
		end
		list.CanvasSize = px(0, #data * TABLE_ROW)
	end

	for index, name in columns do
		local button = ui:Hit({
			Name = name, Position = rel((index - 1) * share, 0), Size = rel(share, 1), Parent = head,
		})
		local label = ui:Text({
			Position = px(8, 0), Size = UDim2.new(1, -24, 1, 0), Font = STRONG_FONT, TextSize = 12,
			TextTruncate = ELLIPSIS, Text = name, Parent = button,
		}, if index == sortColumn then "Text" else "Muted")
		local width = ceil(measure(name, 12, STRONG_FONT).X)
		local arrow = ui:Icon(button, "ChevronDown", 11, UDim2.new(0, width + 17, 0.5, 0), "Accent")
		local scale = create("UIScale", { Scale = if index == sortColumn then 1 else 0, Parent = arrow.Frame })
		arrow.Frame.Rotation = 180
		arrows[index] = { Label = label, Scale = scale, Frame = arrow.Frame }
		button.Activated:Connect(function()
			if sortColumn == index then
				descending = not descending
			else
				sortColumn = index
				descending = false
			end
			for other, entry in arrows do
				ui:Paint(entry.Label, "TextColor3", if other == sortColumn then "Text" else "Muted", "Quick")
				ui:Move(entry.Scale, { Scale = if other == sortColumn then 1 else 0 }, "Bouncy")
			end
			ui:Move(arrow.Frame, { Rotation = if descending then 0 else 180 }, "Bouncy")
			arrange()
		end)
	end

	function handle:SetRows(rows)
		data = {}
		local seen = {}
		for index = 1, min(#rows, TABLE_LIMIT) do
			local id = tostring(rows[index][1])
			if not seen[id] then
				seen[id] = true
				insert(data, rows[index])
			end
		end
		arrange()
		return handle
	end
	function handle:Select(id)
		id = if id == nil then nil else tostring(id)
		if selected and lines[selected] then
			mark(lines[selected], false)
		end
		selected = if id and lines[id] and id ~= selected then id else nil
		if selected then
			mark(lines[selected], true)
		end
		for _, entry in data do
			if tostring(entry[1]) == selected then
				fire(options.Selected, entry)
				return handle
			end
		end
		fire(options.Selected, nil)
		return handle
	end
	function handle:GetSelected()
		return selected
	end
	handle:SetRows(options.Rows or {})
	return handle
end

-- A log with timestamps that keeps the newest line in view unless the user scrolled up.
local CONSOLE_LINE = 17

function Panel:Console(options)
	options = options or {}
	local ui = self.Ui
	local limit = options.Limit or 120
	local row = self:AddPlainRow(options.Height or 150)
	local well = ui:Plate({
		Name = "Well", Size = UDim2.new(1, 0, 1, -4), Position = px(0, 2), ClipsDescendants = true,
	}, "Base", 6, { 0.1, 0.6 })
	ui:Stroke(well, "Line", 0)
	well.Parent = row.Body
	local list = create("ScrollingFrame", {
		Name = "List", Position = px(10, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(),
	})
	ui:Paint(list, "ScrollBarImageColor3", "Muted")
	list.Parent = well

	local lines = {}
	local gliding = false
	local handle = {}
	local function arrange()
		for index, line in lines do
			line.Position = px(0, (index - 1) * CONSOLE_LINE)
		end
		list.CanvasSize = px(0, #lines * CONSOLE_LINE)
	end
	function handle:Log(text, role)
		local view = list.AbsoluteSize.Y / ui.ScaleFactor
		local wasAtEnd = gliding or list.CanvasPosition.Y >= #lines * CONSOLE_LINE - view - CONSOLE_LINE * 1.5
		local line = blank({ Name = "Line", Size = UDim2.new(1, -6, 0, CONSOLE_LINE), Parent = list })
		ui:Text({
			Size = UDim2.new(0, 62, 1, 0), Font = MONO_FONT, TextSize = 11, Text = os.date("%H:%M:%S"),
			Parent = line,
		}, "Muted")
		local message = ui:Text({
			Position = px(66, 0), Size = UDim2.new(1, -66, 1, 0), Font = MONO_FONT, TextSize = 12,
			TextTruncate = ELLIPSIS, Parent = line,
		}, role or "Text")
		ui:Decode(message, tostring(text))
		insert(lines, line)
		if #lines > limit then
			table.remove(lines, 1):Destroy()
		end
		arrange()
		if wasAtEnd then
			local bottom = max(#lines * CONSOLE_LINE - view, 0)
			gliding = true
			ui:Move(list, { CanvasPosition = Vector2.new(0, bottom) }, "Snappy", nil, function()
				gliding = false
			end)
		end
		return handle
	end
	function handle:Clear()
		for _, line in lines do
			line:Destroy()
		end
		table.clear(lines)
		arrange()
		return handle
	end
	return handle
end

-- An empty row in the house style. Build receives the frame to fill and the ui object.
function Panel:Custom(options)
	local row = self:AddPlainRow(options.Height or 60)
	options.Build(row.Body, self.Ui)
	local handle = { Body = row.Body }
	function handle.SetHeight(_, height)
		self:ResizeRow(row, height)
		return handle
	end
	function handle.SetVisible(_, visible)
		self:ShowRow(row, visible)
		return handle
	end
	return handle
end

local CONTROL_NAMES = {
	"Divider", "Paragraph", "Label", "Button", "Buttons", "Toggle", "Slider", "Range", "Stepper", "Segmented",
	"Dropdown", "Keybind", "Input", "Color", "Chart", "Gauges", "Progress", "Tiles", "Table", "Console", "Custom",
}

-- Controls called directly on a page go into an untitled group at the top.
for _, name in CONTROL_NAMES do
	Page[name] = function(self, options)
		if not self.General then
			self.General = self:Group({ Name = "General", Side = "Full" })
		end
		return self.General[name](self.General, options)
	end
end

-- Tooltips -------------------------------------------------------------------

local TOOLTIP_DELAY = 0.45

function Vertex:Tooltip(target, text)
	hover(target, function()
		self.TooltipTarget = { Owner = target, Text = text, ShowAt = os.clock() + TOOLTIP_DELAY }
	end, function()
		if self.TooltipTarget and self.TooltipTarget.Owner == target then
			self.TooltipTarget = nil
		end
	end)
end

function Vertex:BuildTooltip()
	local bubble = self:Canvas({
		Name = "Tooltip", Size = px(100, 26), GroupTransparency = 1, Visible = false,
		Parent = self.ToastLayer,
	}, { corner(6) })
	self:Scaled(bubble)
	self:Paint(bubble, "BackgroundColor3", "Raised")
	self:Stroke(bubble, "Line", 0)
	local label = self:Text({
		Position = px(9, 5), Size = UDim2.new(1, -18, 1, -10), TextSize = 13, TextWrapped = true,
		Parent = bubble,
	})

	local shown
	self:Tick(function(_, now)
		local target = self.TooltipTarget
		if target and (not self.Open or self.ActiveMenu or now < target.ShowAt) then
			target = nil
		end
		if target then
			local mouse = UserInputService:GetMouseLocation()
			local bounds = measure(target.Text, 13, BODY_FONT, 230)
			local size = Vector2.new(ceil(bounds.X) + 20, ceil(bounds.Y) + 12)
			local viewport = self:Viewport()
			local reach = size * self.ScaleFactor
			local x = clamp(mouse.X + 14, 4, max(viewport.X - reach.X - 4, 4))
			local y = clamp(mouse.Y + 18, 4, max(viewport.Y - reach.Y - 4, 4))
			if shown ~= target then
				label.Text = target.Text
				bubble.Visible = true
				self:Put(bubble, { Position = px(x, y + 8), Size = px(size.X, size.Y) })
				self:FadeTo(bubble, 0, "Quick")
			end
			self:Move(bubble, { Position = px(x, y) }, "Snappy")
		elseif shown then
			self:FadeTo(bubble, 1, "Quick", nil, function()
				bubble.Visible = false
			end)
		end
		shown = target
	end)
end

-- Context menus --------------------------------------------------------------

local MENU_ROW = 28

function Vertex:OpenMenu(position, title, entries)
	if self.ActiveMenu then
		self.ActiveMenu.Close()
	end
	local width = ceil(measure(title, 12, BODY_FONT).X) + 40
	for _, entry in entries do
		width = max(width, ceil(measure(entry.Name, 13, BODY_FONT).X) + 60)
	end
	width = clamp(width, 150, 260)
	local height = 28 + #entries * MENU_ROW + 6

	local catcher = self:Hit({ Name = "Catcher", Size = rel(1, 1), Parent = self.DialogLayer })
	local origin = self.DialogLayer.AbsolutePosition
	local viewport = self:Viewport()
	local reach = Vector2.new(width, height) * self.ScaleFactor
	local x = clamp(position.X - origin.X, 4, max(viewport.X - reach.X - 4, 4))
	local y = clamp(position.Y - origin.Y, 4, max(viewport.Y - reach.Y - 4, 4))
	local holder = blank({
		Name = "Menu", Position = px(x, y), Size = px(width, 0), ZIndex = 2, Parent = self.DialogLayer,
	})
	self:Scaled(holder)
	self:Shadow(holder, RADIUS, 14)
	local card = self:Plate({
		Name = "Card", Size = rel(1, 1), Active = true, ClipsDescendants = true,
	}, "Surface", RADIUS, { 0, 0.2 })
	self:Edge(card, 1)
	card.Parent = holder
	self:Text({
		Position = px(12, 2), Size = UDim2.new(1, -24, 0, 26), TextSize = 12, TextTruncate = ELLIPSIS,
		Text = title, Parent = card,
	}, "Muted")

	local menu = {}
	local closed = false
	function menu.Close()
		if closed then
			return
		end
		closed = true
		if self.ActiveMenu == menu then
			self.ActiveMenu = nil
		end
		catcher:Destroy()
		self:Move(holder, { Size = px(width, 0) }, "Quick", nil, function()
			holder:Destroy()
		end)
	end
	catcher.InputBegan:Connect(function(input)
		if isPress(input) or input.UserInputType == Enum.UserInputType.MouseButton2 then
			menu.Close()
		end
	end)

	for index, entry in entries do
		local home = px(4, 28 + (index - 1) * MENU_ROW)
		local button = self:Hit({
			Name = entry.Name, Position = home - px(12, 0), Size = UDim2.new(1, -8, 0, MENU_ROW - 2),
		})
		corner(5).Parent = button
		self:Paint(button, "BackgroundColor3", "Line")
		button.Parent = card
		self:Text({
			Position = px(8, 0), Size = UDim2.new(1, -40, 1, 0), TextSize = 13, TextTruncate = ELLIPSIS,
			Text = entry.Name, Parent = button,
		})
		if entry.Checked then
			self:Icon(button, "Check", 13, UDim2.new(1, -14, 0.5, 0), "Accent")
		end
		self:Move(button, { Position = home }, "Snappy", index * 0.02)
		hover(button, function()
			self:Move(button, { BackgroundTransparency = 0.4 }, "Quick")
		end, function()
			self:Move(button, { BackgroundTransparency = 1 }, "Fade")
		end)
		button.Activated:Connect(function()
			menu.Close()
			fire(entry.Callback)
		end)
	end
	self.ActiveMenu = menu
	self:Move(holder, { Size = px(width, height) }, "Snappy")
	return menu
end

function Vertex:OpenControlMenu(control)
	if control.Locked then
		return
	end
	local entries = {}
	if control.Default ~= nil then
		insert(entries, {
			Name = "Reset to default",
			Callback = function()
				control:Reset()
			end,
		})
	end
	if control.Kind == "Toggle" then
		insert(entries, {
			Name = if control.Key then "Change key" else "Assign a key",
			Callback = function()
				control:EnsureKey():Listen()
			end,
		})
		insert(entries, {
			Name = "Pin to screen", Checked = self:IsPinned(control),
			Callback = function()
				self:SetPinned(control, not self:IsPinned(control))
			end,
		})
	end
	if #entries > 0 then
		local mouse = UserInputService:GetMouseLocation()
		self:OpenMenu(self.DialogLayer.AbsolutePosition + mouse, control.Name, entries)
	end
end

-- Command palette ------------------------------------------------------------

local PALETTE_ROW = 36
local PALETTE_VISIBLE = 8

-- Scores how well the letters of the query appear in order inside the text. Nil means no match.
local function matchScore(query, text)
	if query == "" then
		return 0
	end
	text = string.lower(text)
	local direct = string.find(text, query, 1, true)
	if direct then
		return 100 - direct - #text * 0.1
	end
	local score = 0
	local from = 1
	local last = 0
	for index = 1, #query do
		local found = string.find(text, string.sub(query, index, index), from, true)
		if not found then
			return nil
		end
		score += if found == last + 1 then 3 else 1
		last = found
		from = found + 1
	end
	return score - #text * 0.1
end

-- Commands added here show up in the palette next to every control, page and theme.
function Vertex:Command(options)
	insert(self.Commands, { Name = options.Name, Kind = options.Kind or "Command", Run = options.Callback })
end

function Vertex:JumpTo(container, row)
	if container.Widget then
		container.SetOpen(true)
		self:Flash(row)
		return
	end
	local page = container.Page
	self:SetOpen(true)
	self:SelectTab(page)
	container.SetOpen(true)
	task.delay(0.3, function()
		if self.Destroyed or self.CurrentTab ~= page then
			return
		end
		local root = page.Root
		local scale = max(self.ScaleFactor, 0.01)
		local offset = (row.Body.AbsolutePosition.Y - root.AbsolutePosition.Y) / scale
		local view = root.AbsoluteSize.Y / scale
		local limit = max(root.CanvasSize.Y.Offset - view, 0)
		local target = clamp(root.CanvasPosition.Y + offset - view * 0.4, 0, limit)
		self:Move(root, { CanvasPosition = Vector2.new(0, target) }, "Morph")
		self:Flash(row)
	end)
end

function Vertex:Flash(row)
	local flash = self:Plate({
		Name = "Flash", Size = rel(1, 1), BackgroundTransparency = 0.55, Parent = row.Body,
	}, "Accent", 6)
	self:Move(flash, { BackgroundTransparency = 1 }, "Lazy", 0.25, function()
		flash:Destroy()
	end)
end

function Vertex:PaletteEntries()
	local entries = {}
	for _, page in self.Tabs do
		insert(entries, {
			Name = page.Name, Kind = "Page", Path = "Go to page",
			Run = function()
				self:SetOpen(true)
				self:SelectTab(page)
			end,
		})
	end
	for _, command in self.Commands do
		insert(entries, {
			Name = command.Name, Kind = command.Kind,
			Path = if command.Container then command.Container.Page.Name .. " / " .. command.Container.Name else "Run",
			Run = function()
				fire(command.Run)
			end,
		})
	end
	for _, control in self.Controls do
		local container = control.Container
		if control.Row.Shown and not control.Locked then
			insert(entries, {
				Name = control.Name, Kind = control.Kind,
				Path = container.Page.Name .. " / " .. container.Name, Control = control,
				Run = function()
					if control.Kind == "Toggle" then
						control:Set(not control.Value)
						self:SetStatus(control.Name .. (if control.Value then " on" else " off"))
					else
						self:JumpTo(container, control.Row)
					end
				end,
			})
		end
	end
	for _, name in Vertex.Themes do
		insert(entries, {
			Name = "Theme: " .. name, Kind = "Theme", Path = "Appearance",
			Run = function()
				local control = self.Flags["Vertex.Theme"]
				if control then
					control:Set(name)
				else
					self:SetTheme(name)
				end
			end,
		})
	end
	return entries
end

function Vertex:OpenPalette()
	if self.Palette or self.Destroyed then
		return
	end
	if self.ActiveMenu then
		self.ActiveMenu.Close()
	end
	local width = 520
	local entries = self:PaletteEntries()
	local scrim = self:Hit({
		Name = "PaletteScrim", Size = rel(1, 1), BackgroundColor3 = BLACK, Modal = true,
		Parent = self.DialogLayer,
	})
	self:Move(scrim, { BackgroundTransparency = 0.6 }, "Quick")
	local holder = blank({
		Name = "Palette", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.18, -24),
		Size = px(width, 48), ZIndex = 2, Parent = self.DialogLayer,
	})
	self:Scaled(holder)
	self:Shadow(holder, WINDOW_RADIUS, 24)
	local card = self:Plate({
		Name = "Card", Size = rel(1, 1), Active = true, ClipsDescendants = true,
	}, "Surface", WINDOW_RADIUS, { 0, 0.15 })
	self:Edge(card, 1)
	card.Parent = holder
	self:Icon(card, "Search", 16, px(24, 24), "AccentText")
	local box = create("TextBox", {
		Name = "PaletteBox", Position = px(44, 0), Size = UDim2.new(1, -60, 0, 48),
		BackgroundTransparency = 1, ClearTextOnFocus = false, Font = BODY_FONT, TextSize = 16,
		TextXAlignment = ALIGN_LEFT, Text = "",
		PlaceholderText = "Search controls, pages, actions and themes",
	})
	self:Paint(box, "TextColor3", "Text")
	self:Paint(box, "PlaceholderColor3", "Muted")
	box.Parent = card
	self:Hairline(card, px(0, 48), UDim2.new(1, 0, 0, 1))
	local cursor = self:Plate({
		Name = "Cursor", Position = px(6, 54), Size = UDim2.new(1, -12, 0, PALETTE_ROW - 2), Visible = false,
	}, "Line", 6, { 0.35, 0.2 })
	cursor.Parent = card

	local results = {}
	local rows = {}
	local index = 1
	local closed = false
	local palette = {}

	local function moveCursor(nextIndex)
		if #results == 0 then
			cursor.Visible = false
			return
		end
		index = (nextIndex - 1) % #results + 1
		cursor.Visible = true
		self:Move(cursor, { Position = px(6, 54 + (index - 1) * PALETTE_ROW) }, "Snappy")
	end
	function palette.Close()
		if closed then
			return
		end
		closed = true
		self.Palette = nil
		box:ReleaseFocus()
		scrim.Active = false
		self:Move(scrim, { BackgroundTransparency = 1 }, "Quick", nil, function()
			scrim:Destroy()
		end)
		self:Move(holder, { Size = px(width, 0) }, "Quick", nil, function()
			holder:Destroy()
		end)
	end
	local function run(entry)
		palette.Close()
		fire(entry.Run)
	end
	local function refresh()
		local query = string.lower(box.Text)
		local scored = {}
		for order, entry in entries do
			local score = matchScore(query, entry.Name)
			if not score then
				local byPath = matchScore(query, entry.Path .. " " .. entry.Name)
				score = if byPath then byPath - 40 else nil
			end
			if score then
				insert(scored, { Entry = entry, Score = score, Order = order })
			end
		end
		table.sort(scored, function(left, right)
			if left.Score == right.Score then
				return left.Order < right.Order
			end
			return left.Score > right.Score
		end)
		results = {}
		for position = 1, min(#scored, PALETTE_VISIBLE) do
			insert(results, scored[position].Entry)
		end

		for position = 1, PALETTE_VISIBLE do
			local row = rows[position]
			local entry = results[position]
			if entry and not row then
				local button = self:Hit({
					Name = "Result", Position = px(6, 54 + (position - 1) * PALETTE_ROW),
					Size = UDim2.new(1, -12, 0, PALETTE_ROW - 2), ZIndex = 2, Parent = card,
				})
				row = {
					Button = button,
					Name = self:Text({
						Position = px(12, 0), Size = UDim2.new(0.5, -12, 1, 0), TextTruncate = ELLIPSIS,
						Parent = button,
					}),
					Path = self:Text({
						Position = rel(0.5, 0), Size = UDim2.new(0.5, -90, 1, 0), TextSize = 12,
						TextTruncate = ELLIPSIS, Parent = button,
					}, "Muted"),
					Kind = self:Text({
						AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0),
						Size = UDim2.new(0, 80, 1, 0), Font = MONO_FONT, TextSize = 11,
						TextXAlignment = ALIGN_RIGHT, Parent = button,
					}, "Muted"),
				}
				rows[position] = row
				button.MouseEnter:Connect(function()
					moveCursor(position)
				end)
				button.Activated:Connect(function()
					if results[position] then
						run(results[position])
					end
				end)
			end
			if row then
				row.Button.Visible = entry ~= nil
				if entry then
					local kind = entry.Kind
					if kind == "Toggle" then
						kind = if entry.Control.Value then "On" else "Off"
					end
					if row.Name.Text ~= entry.Name then
						row.Name.Text = entry.Name
						self:Put(row.Name, { Position = px(20, 0), TextTransparency = 0.7 })
						self:Move(row.Name, { Position = px(12, 0), TextTransparency = 0 }, "Snappy")
					end
					row.Path.Text = entry.Path
					row.Kind.Text = kind
				end
			end
		end
		local height = 49 + (if #results > 0 then #results * PALETTE_ROW + 10 else 0)
		self:Move(holder, { Size = px(width, height) }, "Snappy")
		moveCursor(1)
	end

	-- Returns true when the palette used the key.
	function palette.HandleKey(key)
		if key == Enum.KeyCode.Escape then
			palette.Close()
		elseif key == Enum.KeyCode.Down then
			moveCursor(index + 1)
		elseif key == Enum.KeyCode.Up then
			moveCursor(index - 1)
		else
			return false
		end
		return true
	end
	box:GetPropertyChangedSignal("Text"):Connect(refresh)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed and not closed then
			if results[index] then
				run(results[index])
			else
				self:Kick(holder, "Position", px(500, 0), "Jolt")
				box:CaptureFocus()
			end
		end
	end)
	scrim.Activated:Connect(palette.Close)

	self.Palette = palette
	self:Move(holder, { Position = rel(0.5, 0.18) }, "Snappy")
	refresh()
	-- The key that opened the palette would otherwise be typed into the box.
	task.defer(function()
		if not closed then
			box:CaptureFocus()
		end
	end)
end

-- Dialogs --------------------------------------------------------------------

function Vertex:Dialog(options)
	if self.ActiveDialog then
		self.ActiveDialog.Close()
	end
	local buttons = options.Buttons or { { Name = "OK", Primary = true } }
	local width = 380
	local message = options.Text or ""
	local textHeight = if message == "" then 0 else ceil(measure(message, 14, BODY_FONT, width - 44).Y) + 6
	local inputHeight = if options.Input then 44 else 0
	local height = 50 + textHeight + inputHeight + 58

	local scrim = self:Hit({
		Name = "Scrim", Size = rel(1, 1), BackgroundColor3 = BLACK, Modal = true, Parent = self.DialogLayer,
	})
	self:Move(scrim, { BackgroundTransparency = 0.45 }, "Fade")
	local holder = blank({
		Name = "Dialog", AnchorPoint = CENTER, Position = UDim2.new(0.5, 0, 0.5, 26),
		Size = px(width, height), ZIndex = 2, Parent = self.DialogLayer,
	})
	self:Scaled(holder)
	local stage = blank({
		Name = "Stage", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = rel(1, 1), Parent = holder,
	})
	local pop = create("UIScale", { Scale = 0.94, Parent = stage })
	local card = self:Canvas({
		Name = "Card", Size = rel(1, 1), GroupTransparency = 1, Parent = stage,
	}, { corner(WINDOW_RADIUS) })
	card.Active = true
	self:Paint(card, "BackgroundColor3", "Surface")
	self.Skin:Glass(card, 0, 0.15)
	local edge = self:Edge(
		blank({ Name = "Outline", Size = rel(1, 1), ZIndex = 2, Parent = stage }, { corner(WINDOW_RADIUS) }),
		1
	)
	edge.Transparency = 1

	local bar = create("Frame", { Name = "Bar", Size = px(0, 2) })
	self:Paint(bar, "BackgroundColor3", options.Role or "Accent")
	bar.Parent = card
	local title = self:Text({
		Position = px(22, 16), Size = UDim2.new(1, -44, 0, 24), Font = DISPLAY_FONT, TextSize = 17,
		TextTruncate = ELLIPSIS, Parent = card,
	})
	self:Decode(title, options.Title or "")
	if textHeight > 0 then
		self:Text({
			Position = px(22, 46), Size = UDim2.new(1, -44, 0, textHeight), TextWrapped = true,
			TextYAlignment = ALIGN_TOP, Text = message, Parent = card,
		}, "Muted")
	end

	local box
	if options.Input then
		local field = self:Plate({
			Name = "Field", Position = px(22, 50 + textHeight), Size = UDim2.new(1, -44, 0, 34),
		}, "Base", 6)
		self:Stroke(field, "Line", 0)
		field.Parent = card
		box = create("TextBox", {
			Position = px(12, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1,
			ClearTextOnFocus = false, ClipsDescendants = true, Font = BODY_FONT, TextSize = 14,
			TextXAlignment = ALIGN_LEFT,
			Text = options.Input.Default or "",
			PlaceholderText = options.Input.Placeholder or "",
		})
		self:Paint(box, "TextColor3", "Text")
		self:Paint(box, "PlaceholderColor3", "Muted")
		box.Parent = field
	end

	local dialog = {}
	local closed = false
	function dialog.Close()
		if closed then
			return
		end
		closed = true
		if self.ActiveDialog == dialog then
			self.ActiveDialog = nil
			self:RefreshBlur()
		end
		scrim.Active = false
		self:Move(scrim, { BackgroundTransparency = 1 }, "Quick", nil, function()
			scrim:Destroy()
		end)
		self:Move(pop, { Scale = 0.96 }, "Snappy")
		self:FadeTo(card, 1, "Quick")
		self:Move(edge, { Transparency = 1 }, "Quick")
		self:Move(holder, { Position = UDim2.new(0.5, 0, 0.5, 18) }, "Snappy", nil, function()
			holder:Destroy()
		end)
	end
	local function press(entry)
		local text = if box then box.Text else nil
		if entry.Primary and options.Input and options.Input.Validate then
			local accepted, reason = options.Input.Validate(text)
			if not accepted then
				self:Kick(holder, "Position", px(560, 0), "Jolt")
				self:Toast({ Title = options.Title or "", Text = reason or "That didn't work.", Role = "Bad", Duration = 3 })
				return
			end
		end
		dialog.Close()
		fire(entry.Callback, text)
	end

	local right = 22
	for index = #buttons, 1, -1 do
		local entry = buttons[index]
		local role = options.Role or "Accent"
		local buttonWidth = max(ceil(measure(entry.Name, 13, STRONG_FONT).X) + 30, 78)
		local button = self:Hit({
			Name = entry.Name, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -right, 1, -18),
			Size = px(buttonWidth, 32), BackgroundTransparency = 0, ClipsDescendants = true,
		})
		corner(6).Parent = button
		self:Paint(button, "BackgroundColor3", if entry.Primary then role else "Raised")
		if not entry.Primary then
			self:Stroke(button, "Line", 0)
		end
		button.Parent = card
		self:Text({
			Size = rel(1, 1), Font = STRONG_FONT, TextSize = 13, TextXAlignment = ALIGN_CENTER,
			Text = entry.Name, ZIndex = 5, Parent = button,
		}, if not entry.Primary then "Text" elseif role == "Accent" then "OnAccent" else "Base")
		local playSheen = self:Sheen(button, 6)
		button.MouseEnter:Connect(playSheen)
		button.Activated:Connect(function()
			press(entry)
		end)
		if entry.Primary and box then
			box.FocusLost:Connect(function(enterPressed)
				if enterPressed and not closed then
					press(entry)
				end
			end)
		end
		right += buttonWidth + 8
	end

	self.ActiveDialog = dialog
	self:RefreshBlur()
	self:FadeTo(card, 0, "Fade")
	self:Move(edge, { Transparency = 0 }, "Fade")
	self:Move(pop, { Scale = 1 }, "Snappy")
	self:Move(holder, { Position = rel(0.5, 0.5) }, "Snappy")
	self:Move(bar, { Size = UDim2.new(1, 0, 0, 2) }, "Fade", 0.12)
	return dialog
end

-- Toasts ---------------------------------------------------------------------

function Vertex:LayoutToasts()
	local offset = 0
	for index = #self.Toasts, 1, -1 do
		local toast = self.Toasts[index]
		self:Move(toast.Holder, { Position = UDim2.new(1, 0, 1, -offset) }, "Morph")
		offset += toast.Height + 8
	end
end

function Vertex:DismissToast(toast)
	local index = table.find(self.Toasts, toast)
	if not index then
		return
	end
	table.remove(self.Toasts, index)
	toast.StopTimer()
	local y = toast.Holder.Position.Y.Offset
	self:Move(toast.Holder, { Position = UDim2.new(1, 380, 1, y) }, "Snappy", nil, function()
		toast.Holder:Destroy()
	end)
	self:LayoutToasts()
end

function Vertex:Toast(options)
	local role = options.Role or "Accent"
	local duration = options.Duration or 4
	local title = options.Title or ""
	local message = options.Text or ""
	local actions = options.Actions or {}
	local textWidth = 300 - 36
	local textHeight = if message == "" then 0 else ceil(measure(message, 13, BODY_FONT, textWidth).Y)
	local bodyHeight = 38 + (if textHeight > 0 then textHeight + 6 else 0)
	local height = bodyHeight + (if #actions > 0 then 36 else 0)

	insert(self.Activity, { Title = title, Role = role, At = os.date("%H:%M") })
	if #self.Activity > ACTIVITY_LIMIT then
		table.remove(self.Activity, 1)
	end

	local holder = blank({
		Name = "Toast", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 380, 1, 0),
		Size = px(300, height),
	})
	self:Shadow(holder, RADIUS, 9)
	local card = self:Hit({ Name = "Card", Size = rel(1, 1), ClipsDescendants = true })
	corner(RADIUS).Parent = card
	self:Paint(card, "BackgroundColor3", "Surface")
	self.Skin:Glass(card, 0, 0.5)
	self:Edge(card, 1)
	card.Parent = holder
	local bar = self:Plate({ Name = "Bar", Position = px(14, 13), Size = px(3, 0), Parent = card }, role, 1)
	self:Move(bar, { Size = px(3, 13) }, "Bouncy", 0.15)
	local heading = self:Text({
		Position = px(25, 10), Size = UDim2.new(1, -40, 0, 18), Font = STRONG_FONT, TextTruncate = ELLIPSIS,
		Parent = card,
	})
	self:Decode(heading, title)
	if textHeight > 0 then
		self:Text({
			Position = px(25, 31), Size = px(textWidth, textHeight), TextSize = 13, TextWrapped = true,
			TextYAlignment = ALIGN_TOP, Text = message, Parent = card,
		}, "Muted")
	end
	local timer = create("Frame", {
		Name = "Timer", AnchorPoint = Vector2.new(0, 1), Position = rel(0, 1), Size = UDim2.new(1, 0, 0, 2),
	})
	self:Paint(timer, "BackgroundColor3", role)
	timer.Parent = card
	holder.Parent = self.ToastColumn

	local toast = { Holder = holder, Height = height }
	local remaining = duration
	local hovered = false
	toast.StopTimer = self:Tick(function(dt)
		if hovered then
			return
		end
		remaining -= dt
		timer.Size = UDim2.new(clamp(remaining / duration, 0, 1), 0, 0, 2)
		if remaining <= 0 then
			self:DismissToast(toast)
		end
	end)
	hover(card, function()
		hovered = true
	end, function()
		hovered = false
	end)
	card.Activated:Connect(function()
		if #actions == 0 then
			self:DismissToast(toast)
		end
	end)
	local left = 25
	for _, action in actions do
		local width = ceil(measure(action.Name, 13, STRONG_FONT).X) + 22
		local button = self:Hit({
			Name = action.Name, Position = px(left, bodyHeight - 2), Size = px(width, 26),
			BackgroundTransparency = 0, ZIndex = 2,
		})
		corner(5).Parent = button
		self:Paint(button, "BackgroundColor3", "Raised")
		self:Stroke(button, "Line", 0)
		button.Parent = card
		self:Text({
			Size = rel(1, 1), Font = STRONG_FONT, TextSize = 13, TextXAlignment = ALIGN_CENTER,
			Text = action.Name, Parent = button,
		})
		button.Activated:Connect(function()
			self:DismissToast(toast)
			fire(action.Callback)
		end)
		left += width + 6
	end

	insert(self.Toasts, toast)
	if #self.Toasts > MAX_TOASTS then
		self:DismissToast(self.Toasts[1])
	end
	self:LayoutToasts()
	return toast
end

-- Banner: letters rise into place while a line opens beneath them -----------------

function Vertex:Banner(title, subtitle, duration)
	if self.ActiveBanner then
		self.ActiveBanner:Destroy()
	end
	local textSize = 46
	local spacing = 5
	local natural = measure(title, textSize, DISPLAY_FONT).X + #title * spacing
	if natural > 1000 then
		textSize = max(floor(textSize * 1000 / natural), 18)
	end

	-- Measured between two letters because a lone space can report zero width.
	local bracket = measure("nn", textSize, DISPLAY_FONT).X
	local graphemes = {}
	local width = 0
	for first, last in utf8.graphemes(title) do
		local character = string.sub(title, first, last)
		local advance = measure("n" .. character .. "n", textSize, DISPLAY_FONT).X - bracket
		insert(graphemes, { Text = character, X = width + advance / 2, Width = advance })
		width += advance + spacing
	end
	width = max(width - spacing, 1)

	local holder = blank({
		Name = "Banner", AnchorPoint = CENTER,
		Position = rel(0.5, if self.Open then 0.09 else 0.24),
		Size = px(width, 96), Parent = self.ToastLayer,
	})
	self:Scaled(holder)
	self.ActiveBanner = holder
	local window = blank({
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0), Position = rel(0.5, 0),
		Size = UDim2.new(1, 40, 0, 60), ClipsDescendants = true, Parent = holder,
	})
	local letters = {}
	for index, grapheme in graphemes do
		local label = self:Text({
			AnchorPoint = CENTER, Position = px(grapheme.X + 20, 96),
			Size = px(grapheme.Width + 20, textSize + 12), Font = DISPLAY_FONT, TextSize = textSize,
			TextXAlignment = ALIGN_CENTER, Text = grapheme.Text, Parent = window,
		})
		local outline = create("UIStroke", { Thickness = 2, Transparency = 0.35 })
		self:Paint(outline, "Color", "Base")
		outline.Parent = label
		self:Move(label, { Position = px(grapheme.X + 20, 32) }, "Morph", index * 0.024)
		insert(letters, { Label = label, X = grapheme.X + 20 })
	end
	local line = create("Frame", {
		Name = "Line", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62),
		Size = px(0, 2),
	})
	self:Paint(line, "BackgroundColor3", "Accent")
	line.Parent = holder
	self:Move(line, { Size = px(width, 2) }, "Morph")
	local caption = self:Text({
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 70), Size = px(800, 22),
		TextSize = 16, TextXAlignment = ALIGN_CENTER, Parent = holder,
	})
	local captionOutline = create("UIStroke", { Thickness = 1.5, Transparency = 0.4 })
	self:Paint(captionOutline, "Color", "Base")
	captionOutline.Parent = caption
	local settle = #letters * 0.024 + 0.12
	task.delay(settle, function()
		if self.ActiveBanner == holder and not self.Destroyed then
			self:Decode(caption, subtitle or "")
		end
	end)

	task.delay((duration or 2.4) + settle, function()
		if self.Destroyed or self.ActiveBanner ~= holder then
			return
		end
		for index, letter in letters do
			self:Move(letter.Label, { Position = px(letter.X, -44) }, "Snappy", index * 0.014)
		end
		self:Move(caption, { TextTransparency = 1 }, "Quick")
		self:Move(captionOutline, { Transparency = 1 }, "Quick")
		self:Move(line, { Size = px(0, 2) }, "Snappy", 0.12)
		task.delay(#letters * 0.014 + 0.6, function()
			if self.ActiveBanner == holder then
				self.ActiveBanner = nil
				holder:Destroy()
			end
		end)
	end)
end

-- Floating widgets -------------------------------------------------------------

local SNAP_DISTANCE = 32
local SNAP_MARGIN = 16
local BUILT_IN = {}

function Vertex:Widget(options)
	local size = options.Size or Vector2.new(options.Width or 240, options.Height or 80)
	if self.Widgets[options.Name] or BUILT_IN[options.Name] and not options.IsBuiltIn then
		error("Vertex already has a widget named " .. tostring(options.Name), 2)
	end
	local radius = options.Radius or RADIUS
	local frame = blank({
		Name = options.Name, Size = px(size.X, size.Y), Visible = false, Parent = self.WidgetLayer,
	})
	self:Scaled(frame)
	self:Shadow(frame, radius, 12)
	local stage = blank({
		Name = "Stage", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = rel(1, 1), Parent = frame,
	})
	local canvas = self:Canvas({
		Name = "Canvas", Size = rel(1, 1), GroupTransparency = 1, Parent = stage,
	}, { corner(radius) })
	self:Paint(canvas, "BackgroundColor3", "Base")
	self.Skin:Glass(canvas, 0, 1)
	local outline = blank({ Name = "Outline", Size = rel(1, 1), ZIndex = 5, Parent = stage }, { corner(radius) })
	local edge = self:Edge(outline, 1)

	local widget = setmetatable({
		Ui = self, Name = options.Name, Options = options, Frame = frame, Stage = stage, Body = canvas,
		Edge = edge, Pop = create("UIScale", { Scale = 0.86, Parent = stage }), Size = size,
		Home = options.Position or Vector2.new(SNAP_MARGIN, self.TopInset + SNAP_MARGIN),
		Visible = false,
	}, Widget)

	local grab = self:Hit({ Name = "Grab", Size = rel(1, 1), Parent = canvas })
	grab.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local grabbed = Vector2.new(input.Position.X, input.Position.Y)
		local start = widget.Home
		local previousX = grabbed.X
		self:BeginDrag(input, function(position)
			widget:MoveTo(start + Vector2.new(position.X, position.Y) - grabbed, "Snappy")
			local tilt = clamp((position.X - previousX) * 0.35, -4, 4)
			previousX = position.X
			self:Move(frame, { Rotation = tilt }, "Snappy")
			self:Move(frame, { Rotation = 0 }, "Bouncy", 0.06)
		end, function()
			widget:Snap()
		end)
	end)

	self.Widgets[options.Name] = widget
	widget:MoveTo(widget.Home)
	if options.Visible ~= false then
		widget:SetVisible(true)
	end
	return widget
end

-- The space a widget can move in: the viewport minus its own size.
function Widget:Room()
	local viewport = self.Ui:Viewport()
	local reach = self.Size * self.Ui.ScaleFactor
	return Vector2.new(max(viewport.X - reach.X, 1), max(viewport.Y - reach.Y, 1))
end

-- Ratio is the position as a share of the screen, so a widget keeps its place on any screen size.
function Widget:Place(ratio, presetName)
	self:MoveTo(self.Ui:Viewport() * ratio, presetName)
end

function Widget:MoveTo(position, presetName)
	local ui = self.Ui
	local room = self:Room()
	self.Home = Vector2.new(clamp(position.X, 0, room.X), clamp(position.Y, 0, room.Y))
	self.Ratio = self.Home / ui:Viewport():Max(Vector2.one)
	local goal = { Position = px(self.Home.X, self.Home.Y) }
	if presetName then
		ui:Move(self.Frame, goal, presetName)
	else
		ui:Put(self.Frame, goal)
	end
end

function Widget:Snap()
	local room = self:Room()
	local x = self.Home.X
	local y = self.Home.Y
	if x < SNAP_DISTANCE then
		x = SNAP_MARGIN
	elseif room.X - x < SNAP_DISTANCE then
		x = room.X - SNAP_MARGIN
	end
	if y < SNAP_DISTANCE then
		y = SNAP_MARGIN
	elseif room.Y - y < SNAP_DISTANCE then
		y = room.Y - SNAP_MARGIN
	end
	self:MoveTo(Vector2.new(x, y), "Bouncy")
end

function Widget:Resize(size)
	if size == self.Size then
		return
	end
	self.Size = size
	self.Ui.Motion:To(self.Frame, { Size = px(size.X, size.Y) }, "Morph")
	self:MoveTo(self.Home, "Morph")
end

function Widget:SetVisible(visible)
	if visible == self.Visible then
		return
	end
	self.Visible = visible
	local ui = self.Ui
	if visible then
		self.Frame.Visible = true
		ui:Move(self.Pop, { Scale = 1 }, "Bouncy")
		ui:FadeTo(self.Body, 0, "Fade")
		ui:Move(self.Edge, { Transparency = 0 }, "Fade")
		if self.Pane then
			self.Pane:Reveal(1, 0.05, { Index = 0 })
		end
	else
		ui:Move(self.Edge, { Transparency = 1 }, "Quick")
		if self.Pane then
			self.Pane:Conceal()
		end
		ui:FadeTo(self.Body, 1, "Quick")
		ui:Move(self.Pop, { Scale = 0.86 }, "Snappy", nil, function()
			self.Frame.Visible = false
		end)
	end
end

function BUILT_IN.Status(ui)
	local widget = ui:Widget({
		Name = "Status", Size = Vector2.new(200, 30), Radius = 6,
		Position = Vector2.new(SNAP_MARGIN, ui.TopInset + 8), Visible = false, IsBuiltIn = true,
	})
	local mark = ui:Mark(widget.Body, 16)
	mark.Position = px(17, 15)
	local label = ui:Text({
		Position = px(32, 0), Size = UDim2.new(1, -40, 1, 0), Font = MONO_FONT, TextSize = 12,
		Parent = widget.Body,
	})
	ui:Every(0.5, function()
		if not widget.Visible then
			return
		end
		local text = ui.StatusText
		if type(text) == "function" then
			text = text()
		end
		text = text
			or string.format(
				"%s  %d fps  %d ms  %s",
				ui.Title,
				floor(ui.Fps + 0.5),
				floor(ui:Ping() + 0.5),
				os.date("%H:%M")
			)
		label.Text = text
		widget:Resize(Vector2.new(ceil(measure(text, 12, MONO_FONT).X) + 46, 30))
		ui:Move(mark, { Rotation = mark.Rotation + 45 }, "Fade")
	end)
	return widget
end

function BUILT_IN.Performance(ui)
	local viewport = ui:Viewport()
	local widget = ui:Widget({
		Name = "Performance", Size = Vector2.new(220, 104),
		Position = Vector2.new(viewport.X - 220 * ui.ScaleFactor - SNAP_MARGIN, ui.TopInset + 8),
		Visible = false, IsBuiltIn = true,
	})
	local fpsLabel = ui:Text({
		Position = px(14, 9), Size = px(110, 26), Font = MONO_FONT, TextSize = 20, Parent = widget.Body,
	})
	local pingLabel = ui:Text({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 13), Size = px(100, 18),
		Font = MONO_FONT, TextSize = 12, TextXAlignment = ALIGN_RIGHT, Parent = widget.Body,
	}, "Muted")
	local chart = ui:LineChart(widget.Body, Vector2.new(192, 46), 40)
	chart.Frame.Position = px(14, 44)
	ui:Every(0.2, function()
		if widget.Visible then
			fpsLabel.Text = tostring(floor(ui.Fps + 0.5)) .. " fps"
			pingLabel.Text = tostring(floor(ui:Ping() + 0.5)) .. " ms"
			chart:Push(ui.Fps)
		end
	end)
	return widget
end

function BUILT_IN.Clock(ui)
	local viewport = ui:Viewport()
	local widget = ui:Widget({
		Name = "Clock", Size = Vector2.new(136, 66),
		Position = Vector2.new(viewport.X - 136 * ui.ScaleFactor - SNAP_MARGIN, viewport.Y * 0.36),
		Visible = false, IsBuiltIn = true,
	})
	local clock = ui:Text({
		Position = px(14, 8), Size = UDim2.new(1, -28, 0, 30), Font = MONO_FONT, TextSize = 26,
		Parent = widget.Body,
	})
	local session = ui:Text({
		Position = px(14, 39), Size = UDim2.new(1, -28, 0, 16), TextSize = 12, Parent = widget.Body,
	}, "Muted")
	local lastMinute
	ui:Every(0.5, function(now)
		if not widget.Visible then
			return
		end
		local minute = os.date("%H:%M")
		if minute ~= lastMinute then
			lastMinute = minute
			ui:Decode(clock, minute)
		end
		local played = floor(now - ui.StartedAt)
		session.Text = string.format("Session %d:%02d", played // 60, played % 60)
	end)
	return widget
end

function BUILT_IN.Profile(ui)
	local viewport = ui:Viewport()
	local player = Players.LocalPlayer
	local widget = ui:Widget({
		Name = "Profile", Size = Vector2.new(220, 68), Position = Vector2.new(SNAP_MARGIN, viewport.Y * 0.22),
		Visible = false, IsBuiltIn = true,
	})
	ui:Avatar(widget.Body, 44).Position = px(12, 12)
	ui:Text({
		Position = px(68, 11), Size = UDim2.new(1, -80, 0, 18), Font = STRONG_FONT, TextTruncate = ELLIPSIS,
		Text = player.DisplayName, Parent = widget.Body,
	})
	local detail = ui:Text({
		Position = px(68, 28), Size = UDim2.new(1, -80, 0, 15), Font = MONO_FONT, TextSize = 11,
		TextTruncate = ELLIPSIS, Parent = widget.Body,
	}, "Muted")
	local track = ui:Plate({ Position = px(68, 50), Size = UDim2.new(1, -82, 0, 4) }, "Line", 2)
	track.Parent = widget.Body
	local fill = create("Frame", { Size = rel(1, 1), Parent = track }, { corner(2) })
	ui.Skin:AccentFill(fill, 0)
	ui:Every(0.15, function()
		if not widget.Visible then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local fraction = 0
		if humanoid and humanoid.MaxHealth > 0 then
			fraction = clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
			detail.Text = string.format("%d / %d health", ceil(humanoid.Health), ceil(humanoid.MaxHealth))
		else
			detail.Text = "No character"
		end
		ui:Move(fill, { Size = rel(fraction, 1) }, "Snappy")
	end)
	return widget
end

-- A panel of rows that is rebuilt in place: rows slide in, slide out and glide to their new order.
local function rowPanel(ui, name, width, position)
	local widget = ui:Widget({ Name = name, Size = Vector2.new(width, 34), Position = position, Visible = false, IsBuiltIn = true })
	ui:Text({
		Position = px(14, 0), Size = UDim2.new(1, -28, 0, 32), Font = STRONG_FONT, TextSize = 13, Text = name,
		Parent = widget.Body,
	})
	ui:Hairline(widget.Body, px(0, 32), UDim2.new(1, 0, 0, 1))
	local rows = {}
	local panel = { Widget = widget }

	function panel.Sync(entries, build, update)
		local present = {}
		for index, entry in entries do
			local row = rows[entry.Id]
			local home = px(0, 38 + (index - 1) * 26)
			if not row then
				row = blank({
					Name = "Entry", Position = home - px(30, 0), Size = UDim2.new(1, 0, 0, 26),
					Parent = widget.Body,
				})
				rows[entry.Id] = row
				build(row, entry)
			end
			present[entry.Id] = true
			ui:Move(row, { Position = home }, "Snappy")
			update(row, entry)
		end
		for id, row in rows do
			if not present[id] then
				rows[id] = nil
				local y = row.Position.Y.Offset
				ui:Move(row, { Position = px(-width - 20, y) }, "Snappy", nil, function()
					row:Destroy()
				end)
			end
		end
		widget:Resize(Vector2.new(width, if #entries == 0 then 33 else 44 + #entries * 26))
	end
	return panel
end

function BUILT_IN.Keybinds(ui)
	local viewport = ui:Viewport()
	local panel = rowPanel(ui, "Keybinds", 190, Vector2.new(SNAP_MARGIN, viewport.Y * 0.36))
	local parts = {}
	ui:Every(0.1, function()
		if not panel.Widget.Visible then
			return
		end
		local entries = {}
		for _, binding in ui.Bindings do
			if binding.Listed and (binding.Key or binding.Mode == "Always") then
				insert(entries, { Id = binding, Binding = binding })
			end
		end
		panel.Sync(entries, function(row, entry)
			local light = ui:Plate({
				AnchorPoint = Vector2.new(0, 0.5), Position = rel(0, 0.5), Size = px(2, 0), Parent = row,
			}, "Accent", 1)
			local name = ui:Text({
				Position = px(14, 0), Size = UDim2.new(1, -90, 1, 0), TextSize = 13, TextTruncate = ELLIPSIS,
				Text = entry.Binding.Name, Parent = row,
			}, "Muted")
			local key = ui:Text({
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0),
				Size = UDim2.new(0, 70, 1, 0), Font = MONO_FONT, TextSize = 12, TextXAlignment = ALIGN_RIGHT,
				Parent = row,
			}, "Muted")
			parts[row] = { Light = light, Name = name, Key = key, State = false }
			row.Destroying:Once(function()
				parts[row] = nil
			end)
		end, function(row, entry)
			local part = parts[row]
			local binding = entry.Binding
			part.Key.Text = if binding.Key then ui:KeyName(binding.Key) else "Always"
			if part.State ~= binding.State then
				part.State = binding.State
				ui:Paint(part.Name, "TextColor3", if binding.State then "Text" else "Muted", "Quick")
				ui:Paint(part.Key, "TextColor3", if binding.State then "AccentText" else "Muted", "Quick")
				ui:Move(part.Light, { Size = px(2, if binding.State then 16 else 0) }, "Bouncy")
			end
		end)
	end)
	return panel.Widget
end

function BUILT_IN.Activity(ui)
	local viewport = ui:Viewport()
	local panel = rowPanel(
		ui,
		"Activity",
		220,
		Vector2.new(viewport.X - 220 * ui.ScaleFactor - SNAP_MARGIN, viewport.Y * 0.32)
	)
	ui:Every(0.2, function()
		if not panel.Widget.Visible then
			return
		end
		local entries = {}
		for index = #ui.Activity, 1, -1 do
			insert(entries, { Id = ui.Activity[index], Item = ui.Activity[index] })
		end
		panel.Sync(entries, function(row, entry)
			ui:Plate({
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = px(3, 11),
				Parent = row,
			}, entry.Item.Role, 1)
			ui:Text({
				Position = px(25, 0), Size = UDim2.new(1, -78, 1, 0), TextSize = 13, TextTruncate = ELLIPSIS,
				Text = entry.Item.Title, Parent = row,
			})
			ui:Text({
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0),
				Size = UDim2.new(0, 44, 1, 0), Font = MONO_FONT, TextSize = 11, TextXAlignment = ALIGN_RIGHT,
				Text = entry.Item.At, Parent = row,
			}, "Muted")
		end, function() end)
	end)
	return panel.Widget
end

function BUILT_IN.Pinned(ui)
	local viewport = ui:Viewport()
	local panel = rowPanel(
		ui,
		"Pinned",
		190,
		Vector2.new(viewport.X - 190 * ui.ScaleFactor - SNAP_MARGIN, viewport.Y * 0.55)
	)
	local parts = {}
	function panel.Widget.Refresh()
		local entries = {}
		for _, control in ui.Pins do
			insert(entries, { Id = control, Control = control })
		end
		panel.Sync(entries, function(row, entry)
			local control = entry.Control
			local name = ui:Text({
				Position = px(14, 0), Size = UDim2.new(1, -60, 1, 0), TextSize = 13, TextTruncate = ELLIPSIS,
				Text = control.Name, Parent = row,
			}, "Muted")
			local state = ui:Text({
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0),
				Size = UDim2.new(0, 40, 1, 0), Font = MONO_FONT, TextSize = 12, TextXAlignment = ALIGN_RIGHT,
				Parent = row,
			}, "Muted")
			parts[row] = { Name = name, State = state }
			row.Destroying:Once(function()
				parts[row] = nil
			end)
			local hit = ui:Hit({ Name = "PinToggle", Size = rel(1, 1), ZIndex = 3, Parent = row })
			hit.Activated:Connect(function()
				control:Set(not control.Value)
			end)
		end, function(row, entry)
			local active = entry.Control.Value == true
			local part = parts[row]
			local text = if active then "ON" else "OFF"
			if part.Shown ~= text then
				part.Shown = text
				ui:Decode(part.State, text)
				ui:Paint(part.Name, "TextColor3", if active then "Text" else "Muted", "Quick")
				ui:Paint(part.State, "TextColor3", if active then "AccentText" else "Muted", "Quick")
			end
		end)
	end
	panel.Widget.Refresh()
	return panel.Widget
end

Vertex.BuiltInWidgets = { "Status", "Performance", "Clock", "Profile", "Keybinds", "Activity", "Pinned" }

function Vertex:ShowWidget(name, visible)
	local widget = self.Widgets[name]
	if not widget then
		if not BUILT_IN[name] then
			error("Vertex has no built-in widget named " .. tostring(name), 2)
		end
		if visible == false then
			return nil
		end
		widget = BUILT_IN[name](self)
		local saved = self.WidgetHomes[name]
		if saved then
			widget:Place(saved)
		end
	end
	widget:SetVisible(visible ~= false)
	self:Sync("Vertex.Widget." .. name, visible ~= false)
	return widget
end

function Vertex:IsPinned(control)
	return table.find(self.Pins, control) ~= nil
end

function Vertex:SetPinned(control, pinned)
	local index = table.find(self.Pins, control)
	if pinned and not index then
		insert(self.Pins, control)
		if not control.PinWatched then
			control.PinWatched = true
			insert(control.Watchers, function()
				if self:IsPinned(control) then
					self.Widgets.Pinned.Refresh()
				end
			end)
		end
	elseif not pinned and index then
		table.remove(self.Pins, index)
	else
		return
	end
	local widget = self:ShowWidget("Pinned", #self.Pins > 0)
	if widget then
		widget.Refresh()
	end
	self:SetStatus((if pinned then "Pinned " else "Unpinned ") .. control.Name)
end

function Vertex:SetStatusText(text)
	self.StatusText = text
end

function Vertex:Ping()
	return Players.LocalPlayer:GetNetworkPing() * 1000
end

-- Own widgets: every control and display works on a widget exactly as on a panel ------------

local WIDGET_HEADER = 38

-- Turns a widget into a small panel the first time something is added to it.
function Widget:Content()
	if self.Pane then
		return self.Pane
	end
	local ui = self.Ui
	local options = self.Options
	local width = self.Size.X
	local head = if options.Title == false then 8 else WIDGET_HEADER
	if head == WIDGET_HEADER then
		local left = 14
		if options.Icon then
			ui:Icon(self.Body, options.Icon, 15, px(20, WIDGET_HEADER / 2), "AccentText")
			left = 34
		end
		ui:Text({
			Position = px(left, 0), Size = UDim2.new(1, -left - 40, 0, WIDGET_HEADER), Font = DISPLAY_FONT,
			TextTruncate = ELLIPSIS,
			Text = options.Title or self.Name,
			Parent = self.Body,
		})
		if options.Closable then
			local bar = blank({
				Name = "WidgetHeader", Size = UDim2.new(1, 0, 0, WIDGET_HEADER), ZIndex = 4,
				Parent = self.Stage,
			})
			ui:HeaderButton(bar, "Close", 21, function()
				ui:ShowWidget(self.Name, false)
			end, "Bad")
		end
	end

	-- Rows are CanvasGroups, so they live beside the widget's own CanvasGroup instead of inside it.
	local host = blank({
		Name = "Host", Position = px(PANEL_PADDING, head),
		Size = UDim2.new(1, -PANEL_PADDING * 2, 1, -head - PANEL_PADDING), ClipsDescendants = true,
		ZIndex = 3, Parent = self.Stage,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, ROW_GAP) }),
	})
	local pane = setmetatable({
		Ui = ui, Widget = self, Page = { Name = "Widget" }, Column = { Width = width, Reflows = {} },
		Name = options.Title or self.Name,
		Rows = {}, Gap = ROW_GAP, Host = host, Root = { ScrollingEnabled = true },
	}, Panel)
	function pane.Fit()
		self:Resize(Vector2.new(self.Size.X, head + pane:ContentHeight() + PANEL_PADDING))
	end
	function pane.SetOpen()
		ui:ShowWidget(self.Name, true)
	end
	self.Pane = pane
	return pane
end

-- Runs the handler at an interval, but only while the widget is on screen.
function Widget:Every(interval, handler)
	return self.Ui:Every(interval, function(now)
		if self.Visible then
			handler(now)
		end
	end)
end

function Widget:Destroy()
	self.Ui.Widgets[self.Name] = nil
	self.Frame:Destroy()
end

for _, name in CONTROL_NAMES do
	Widget[name] = function(self, options)
		local pane = self:Content()
		return pane[name](pane, options)
	end
end

-- Configs --------------------------------------------------------------------

local CONFIG_VERSION = 1

local function cleanName(name)
	if type(name) ~= "string" then
		return nil
	end
	local cleaned = string.gsub(name, "[^%w%-_ ]", "")
	cleaned = string.sub(string.match(cleaned, "^%s*(.-)%s*$"), 1, 40)
	return if cleaned == "" then nil else cleaned
end

-- Uses the file functions of the environment when they exist, otherwise configs last for this session only.
local function openStorage(folder)
	if writefile and readfile and isfile and delfile and listfiles and isfolder and makefolder then
		if not isfolder(folder) then
			makefolder(folder)
		end
		return {
			Read = function(name)
				local path = folder .. "/" .. name
				return if isfile(path) then readfile(path) else nil
			end,
			Write = function(name, text)
				writefile(folder .. "/" .. name, text)
			end,
			Delete = function(name)
				local path = folder .. "/" .. name
				if isfile(path) then
					delfile(path)
				end
			end,
			List = function()
				local names = {}
				for _, path in listfiles(folder) do
					insert(names, string.match(path, "([^/\\]+)$"))
				end
				return names
			end,
		}, true
	end

	local memory = {}
	return {
		Read = function(name)
			return memory[name]
		end,
		Write = function(name, text)
			memory[name] = text
		end,
		Delete = function(name)
			memory[name] = nil
		end,
		List = function()
			local names = {}
			for name in memory do
				insert(names, name)
			end
			return names
		end,
	}, false
end

function Config.new(ui, folder, storage)
	local persistent = storage ~= nil
	if not storage then
		storage, persistent = openStorage(cleanName(folder) or "Vertex")
	end
	return setmetatable({ Ui = ui, Storage = storage, Persistent = persistent }, Config)
end

function Config:Export()
	local ui = self.Ui
	local values = {}
	for flag, control in ui.Flags do
		if not control.NoSave and control.Value ~= nil then
			values[flag] = if control.Save then control.Save(control.Value) else control.Value
		end
	end
	local widgets = {}
	for name, widget in ui.Widgets do
		widgets[name] = {
			X = floor(widget.Ratio.X * 10000 + 0.5) / 10000, Y = floor(widget.Ratio.Y * 10000 + 0.5) / 10000,
		}
	end
	return HttpService:JSONEncode({ Version = CONFIG_VERSION, Values = values, Widgets = widgets })
end

-- Everything is decoded and checked before the first control changes.
function Config:Import(text)
	local ui = self.Ui
	local decoded, data = pcall(function()
		return HttpService:JSONDecode(text)
	end)
	if not decoded or type(data) ~= "table" or type(data.Values) ~= "table" then
		return false, "This config is damaged."
	end
	if data.Version ~= CONFIG_VERSION then
		return false, "This config comes from another version."
	end

	local staged = {}
	local skipped = 0
	for flag in data.Values do
		local owner = ui.Flags[string.match(flag, "^(.+)%.Key$") or ""]
		if owner and owner.EnsureKey then
			owner:EnsureKey()
		end
	end
	for flag, saved in data.Values do
		local control = ui.Flags[flag]
		if control and not control.NoSave then
			local loaded, value = pcall(function()
				local raw = if control.Load then control.Load(saved) else saved
				return control.Coerce(raw, control.Value)
			end)
			if loaded and value ~= nil then
				insert(staged, { Control = control, Value = value })
			else
				skipped += 1
			end
		else
			skipped += 1
		end
	end
	table.sort(staged, function(left, right)
		local leftIsKey = left.Control.Kind == "Keybind"
		if leftIsKey ~= (right.Control.Kind == "Keybind") then
			return leftIsKey
		end
		return left.Control.Order < right.Control.Order
	end)

	if type(data.Widgets) == "table" then
		for name, ratio in data.Widgets do
			if type(ratio) == "table" and type(ratio.X) == "number" and type(ratio.Y) == "number" then
				ui.WidgetHomes[name] = Vector2.new(clamp(ratio.X, 0, 1), clamp(ratio.Y, 0, 1))
				if ui.Widgets[name] then
					ui.Widgets[name]:Place(ui.WidgetHomes[name], "Morph")
				end
			end
		end
	end
	for _, entry in staged do
		entry.Control:Set(entry.Value)
	end
	return true, skipped
end

function Config:Save(name)
	name = cleanName(name)
	if not name then
		return false, "Give the config a name first."
	end
	local saved, reason = pcall(self.Storage.Write, name .. ".json", self:Export())
	if not saved then
		return false, tostring(reason)
	end
	return true, name
end

function Config:Load(name)
	name = cleanName(name)
	if not name then
		return false, "Pick a config first."
	end
	local read, text = pcall(self.Storage.Read, name .. ".json")
	if not read or type(text) ~= "string" then
		return false, "There is no config named " .. name .. "."
	end
	return self:Import(text)
end

function Config:Delete(name)
	name = cleanName(name)
	if not name then
		return false, "Pick a config first."
	end
	if self:GetAutoload() == name then
		self:SetAutoload(nil)
	end
	local deleted, reason = pcall(self.Storage.Delete, name .. ".json")
	return deleted, if deleted then name else tostring(reason)
end

function Config:List()
	local listed, files = pcall(self.Storage.List)
	local names = {}
	if listed then
		for _, file in files do
			local name = string.match(file, "^(.+)%.json$")
			if name then
				insert(names, name)
			end
		end
	end
	table.sort(names)
	return names
end

function Config:GetAutoload()
	local read, name = pcall(self.Storage.Read, "autoload.txt")
	return if read then cleanName(name) else nil
end

function Config:SetAutoload(name)
	name = cleanName(name)
	if name then
		return (pcall(self.Storage.Write, "autoload.txt", name))
	end
	return (pcall(self.Storage.Delete, "autoload.txt"))
end

function Config:LoadAutoload()
	local name = self:GetAutoload()
	if not name then
		return false, "No config loads on start."
	end
	return self:Load(name)
end

-- Ready-made settings page -----------------------------------------------------

function Vertex:SettingsTab(options)
	options = options or {}
	local page = self:Tab({
		Name = options.Name or "Settings",
		Description = options.Description or "Look, widgets, configs and keys",
		Icon = options.Icon or "Settings",
	})

	local appearance = page:Group({ Name = "Appearance", Icon = "Eye", Side = "Left" })
	appearance:Dropdown({
		Name = "Theme", Options = Vertex.Themes, Default = self.Theme, Flag = "Vertex.Theme",
		Callback = function(name)
			self:SetTheme(name)
		end,
	})
	appearance:Color({
		Name = "Accent", Default = self.Skin.Palette.Accent, Flag = "Vertex.Accent",
		Callback = function(color)
			self:SetAccent(color)
		end,
	})
	appearance:Slider({
		Name = "Opacity", Min = 20, Max = 100, Default = floor((1 - self.Skin.Clear) * 100 + 0.5),
		Suffix = "%", Flag = "Vertex.Opacity",
		Callback = function(value)
			self:SetOpacity(value / 100)
		end,
	})
	appearance:Slider({
		Name = "Interface size", Min = 60, Max = 130, Step = 5, Default = 100, Suffix = "%",
		Flag = "Vertex.Scale",
		Callback = function(value)
			self:SetScale(value / 100)
		end,
	})
	appearance:Toggle({
		Name = "Blur the world", Default = self.BlurEnabled, Flag = "Vertex.Blur",
		Callback = function(enabled)
			self:SetBlur(enabled)
		end,
	})
	appearance:Toggle({
		Name = "Reduced motion", Default = self.Motion.Reduced, Flag = "Vertex.ReducedMotion",
		Callback = function(enabled)
			self:SetReducedMotion(enabled)
		end,
	})

	local widgets = page:Group({ Name = "Widgets", Icon = "Grid", Side = "Left" })
	local names = table.clone(Vertex.BuiltInWidgets)
	local own = {}
	for name in self.Widgets do
		if not table.find(names, name) then
			insert(own, name)
		end
	end
	table.sort(own)
	for _, name in own do
		insert(names, name)
	end
	for _, name in names do
		if name ~= "Pinned" then
			local existing = self.Widgets[name]
			widgets:Toggle({
				Name = name, Style = "Check",
				Default = existing ~= nil and existing.Visible,
				Flag = "Vertex.Widget." .. name,
				Callback = function(enabled)
					self:ShowWidget(name, enabled)
				end,
			})
		end
	end

	local configs = page:Group({ Name = "Configs", Icon = "Layers", Side = "Right" })
	local nameInput = configs:Input({ Name = "Name", Placeholder = "New config", MaxLength = 40 })
	local picked = configs:Dropdown({ Name = "Saved", Options = self.Config:List(), AllowNone = true })
	local function report(succeeded, title, detail)
		self:Toast({
			Title = if succeeded then title else "That didn't work",
			Text = if succeeded then nil else tostring(detail),
			Role = if succeeded then "Good" else "Bad",
			Duration = 3,
		})
	end
	configs:Buttons({
		{
			Name = "Save", Primary = true,
			Callback = function()
				local typed = nameInput:Get()
				local saved, detail = self.Config:Save(if typed ~= "" then typed else picked:Get())
				picked:SetOptions(self.Config:List())
				if saved then
					picked:Set(detail)
				end
				report(saved, "Saved " .. tostring(detail), detail)
			end,
		},
		{
			Name = "Load",
			Callback = function()
				local loaded, detail = self.Config:Load(picked:Get())
				report(loaded, "Loaded " .. tostring(picked:Get()), detail)
			end,
		},
		{
			Name = "Delete", Danger = true,
			Callback = function()
				local target = picked:Get()
				if not target then
					report(false, "", "Pick a config first.")
					return
				end
				self:Dialog({
					Title = "Delete " .. target .. "?", Text = "This config can't be restored afterwards.",
					Role = "Bad",
					Buttons = {
						{ Name = "Cancel" },
						{
							Name = "Delete", Primary = true,
							Callback = function()
								local deleted, detail = self.Config:Delete(target)
								picked:SetOptions(self.Config:List())
								report(deleted, "Deleted " .. target, detail)
							end,
						},
					},
				})
			end,
		},
	})
	local autoload = configs:Toggle({
		Name = "Load on start",
		Default = picked:Get() ~= nil and self.Config:GetAutoload() == picked:Get(),
		Callback = function(enabled)
			self.Config:SetAutoload(if enabled then picked:Get() else nil)
		end,
	})
	autoload:DependsOn(picked, function(name)
		return name ~= nil
	end)
	picked:OnChanged(function(name)
		autoload:Set(name ~= nil and self.Config:GetAutoload() == name, true)
	end)
	if not self.Config.Persistent then
		configs:Paragraph("Configs last until you leave, because no file storage is available here.")
	end

	local menu = page:Group({ Name = "Menu", Icon = "Sliders", Side = "Right" })
	menu:Keybind({
		Name = "Open and close",
		Description = "Backspace clears, Escape cancels", Default = self.ToggleKey, LockMode = true,
		Listed = false, Flag = "Vertex.MenuKey",
		Changed = function(value)
			self:SetToggleKey(value.Key)
		end,
	})
	menu:Toggle({
		Name = "Compact sidebar", Flag = "Vertex.Compact",
		Callback = function(enabled)
			self:SetRailCollapsed(enabled)
		end,
	})
	menu:Button({
		Name = "Unload", Danger = true,
		Confirm = "The menu and widgets close and every key is released.",
		Callback = function()
			self:Unload()
		end,
	})
	return page
end

-- Loading card ------------------------------------------------------------------
-- One floating card: it unfolds from the logo, shows live progress, and folds into the menu bar.

local TILE = 56
local CARD_WIDTH = 440
local CARD_PADDING = 22
local RING_SIZE = 104
local RING_TICKS = 48
local WAVE_BARS = 46
local WAVE_HEIGHT = 32
local MILESTONES = { 0.25, 0.5, 0.75 }

-- The card borrows the drawing methods of the library (Text, Plate, Mark, Edge, Decode and so on).
local Loader = setmetatable({}, { __index = Vertex })
Loader.__index = Loader
Vertex.Loader = Loader

function Loader.new(options: LoaderOptions?)
	local settings = options or {}
	local themeName = settings.Theme or "Graphite"
	if not THEMES[themeName] then
		error("Loader has no theme named " .. tostring(themeName), 2)
	end
	local colors = table.clone(THEMES[themeName])
	for role, color in settings.Colors or {} do
		if not colors[role] then
			error("Loader has no colour named " .. tostring(role), 2)
		end
		colors[role] = color
	end
	if settings.Colors and settings.Colors.Accent then
		colors.AccentText = settings.Colors.AccentText or settings.Colors.Accent
		colors.Glow = settings.Colors.Glow or settings.Colors.Accent
	end
	local reduced = settings.ReducedMotion
	if reduced == nil then
		reduced = GuiService.ReducedMotionEnabled
	end

	local motion = Motion.new(reduced)
	local skip = settings.Skip
	local self = setmetatable({
		Options = settings, Motion = motion,
		Skin = Skin.new(motion, colors, 1 - clamp(settings.Opacity or 0.94, 0.2, 1)),
		CanvasFades = true,
		Speed = max(settings.Speed or 1, 0.1),
		MinimumTime = max(settings.MinimumTime or 2.5, 0),
		HoldTime = max(settings.HoldTime or 0.6, 0),
		Timeout = settings.Timeout or 60,
		SkipAfter = if skip then skip.After or 0 else nil,
		ScaleFactor = 1, PulseCount = 0, Elapsed = 0, LastChange = 0, Held = 0, Target = 0, Shown = 0,
		Milestone = 1, Phase = "Loading", Finished = false, Skipped = false, Destroyed = false, Handlers = {},
		Tickers = {}, Edges = {}, Scales = {}, Decoding = {}, Connections = {}, Parts = {},
	}, Loader)

	if settings.ReplaceDefault then
		ReplicatedFirst:RemoveDefaultLoadingScreen()
	end
	self:Build()
	if settings.OnBuild then
		settings.OnBuild(self.Parts)
	end
	self:Unfold()

	self:Connect(RunService.RenderStepped, function(dt)
		self:Step(min(dt, 0.1))
	end)
	if skip and skip.Key then
		self:Connect(UserInputService.InputBegan, function(input)
			if input.KeyCode == skip.Key and self.Elapsed >= self.SkipAfter then
				self:SkipOptional()
			end
		end)
	end
	return self
end

function Loader:Build()
	local options = self.Options
	local parts = self.Parts
	self.Gui = create("ScreenGui", {
		Name = "VertexLoader", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = options.DisplayOrder or 1000,
		Parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	self.Screen = self:Layer("Screen", 1)
	self.EffectLayer = self:Layer("Effects", 2)
	local cardLayer = self:Layer("Card", 3)
	self.ScaleFactor = computeScale(self:Viewport())
	self:Connect(self.Screen:GetPropertyChangedSignal("AbsoluteSize"), function()
		self.ScaleFactor = computeScale(self:Viewport())
		for scale in self.Scales do
			scale.Scale = self.ScaleFactor
		end
	end)

	self.Dim = blank({ Name = "Dim", Size = rel(1, 1), BackgroundColor3 = BLACK, Parent = self.Screen })
	self.Blur = create("BlurEffect", { Name = "VertexLoaderBlur", Size = 0, Parent = Lighting })

	local hasTips = options.Tips ~= nil and #options.Tips > 0
	self.CardSize = Vector2.new(max(options.Width or CARD_WIDTH, 340), if hasTips then 252 else 212)

	local holder = blank({
		Name = "Holder", AnchorPoint = CENTER, Position = rel(0.5, 0.5), Size = px(TILE, TILE),
		Parent = cardLayer,
	})
	self:Scaled(holder)
	local stage = blank({ Name = "Stage", Size = rel(1, 1), Parent = holder })
	self:Shadow(stage, WINDOW_RADIUS, 30)
	local card = self:Plate({
		Name = "Card", Size = rel(1, 1), Active = true, ClipsDescendants = true,
	}, "Base", WINDOW_RADIUS, { 0, 1 })
	card.Parent = stage
	self:Edge(card, 1)
	local aura = create("Frame", { Name = "Aura", Size = rel(1, 1), ZIndex = 0, Parent = card }, {
		corner(WINDOW_RADIUS),
	})
	self.Aura = self.Skin:AccentFill(aura, 60)
	self.Aura.Transparency = NumberSequence.new({
		keypoint(0, 0.82),
		keypoint(0.45, 0.98),
		keypoint(1, 0.92),
	})
	self.PlaySheen = self:Sheen(card, WINDOW_RADIUS)
	self.Holder = holder
	self.Stage = stage
	self.Card = card

	-- Everything in the content fades as one. Logo and title stay outside, because they travel into the menu bar.
	self.Content = self:Canvas({
		Name = "Content", AnchorPoint = CENTER, Position = rel(0.5, 0.5),
		Size = px(self.CardSize.X, self.CardSize.Y), BackgroundTransparency = 1, GroupTransparency = 1,
		ZIndex = 2, Parent = card,
	})
	self:BuildBrand(card)
	self:BuildRing()
	self:BuildText()
	self:BuildWave()
	if hasTips then
		self:BuildTips()
	end
	if options.Skip then
		self:BuildSkip()
	end
	self:BuildSounds(options.Sounds)

	parts.Gui = self.Gui
	parts.Card = card
	parts.Content = self.Content
	parts.Logo = self.Logo
	parts.Title = self.TitleLabel
end

-- Card coordinates, measured from its top left corner but anchored to its middle while it unfolds.
function Loader:At(x, y)
	return UDim2.new(0.5, x - self.CardSize.X / 2, 0.5, y - self.CardSize.Y / 2)
end

function Loader:BuildBrand(card)
	local options = self.Options
	self.Logo = self:Brand(card, options.Logo, 30)
	self.Logo.Position = rel(0.5, 0.5)
	self.Logo.ZIndex = 5
	self.LogoScale = create("UIScale", { Scale = 0, Parent = self.Logo })
	self.TitleLabel = self:Text({
		Name = "Title", AnchorPoint = Vector2.new(0, 0.5),
		Position = self:At(CARD_PADDING * 2 + RING_SIZE, 42),
		Size = px(self.CardSize.X - CARD_PADDING * 3 - RING_SIZE, 30), Font = DISPLAY_FONT, TextSize = 24,
		TextTruncate = ELLIPSIS, TextTransparency = 1, ZIndex = 5, Parent = card,
	})
end

function Loader:BuildRing()
	local ring = blank({
		Name = "Ring", AnchorPoint = CENTER,
		Position = px(CARD_PADDING + RING_SIZE / 2, CARD_PADDING + RING_SIZE / 2),
		Size = px(RING_SIZE, RING_SIZE), Parent = self.Content,
	})
	self.RingScale = create("UIScale", { Scale = 0.6, Parent = ring })
	self.Ring = ring
	self.Ticks = {}
	for index = 1, RING_TICKS do
		local angle = (index - 1) / RING_TICKS * 360
		local radians = math.rad(angle)
		local radius = RING_SIZE / 2 - 6
		local tick = self:Plate({
			AnchorPoint = CENTER,
			Position = UDim2.new(0.5, math.sin(radians) * radius, 0.5, -math.cos(radians) * radius),
			Size = px(2, 7), Rotation = angle, Parent = ring,
		}, "Line", 1)
		self.Ticks[index] = { Frame = tick, Lit = false }
	end

	-- Two dots circle inside the ring in opposite directions.
	for index = 1, 2 do
		local dot = create("Frame", { Name = "Orbit", AnchorPoint = CENTER, Size = px(5, 5) }, { round() })
		self:Paint(dot, "BackgroundColor3", if index == 1 then "Accent" else "Muted")
		dot.Parent = ring
		local reach = RING_SIZE / 2 - 20
		self:Tick(function(_, now)
			local turn = now * (if index == 1 then 2.3 else -1.6) + index * 2
			dot.Position = UDim2.new(0.5, math.sin(turn) * reach, 0.5, -math.cos(turn) * reach)
		end)
	end
end

function Loader:BuildText()
	local options = self.Options
	local parts = self.Parts
	local left = CARD_PADDING * 2 + RING_SIZE
	local width = self.CardSize.X - left - CARD_PADDING
	parts.Subtitle = self:Text({
		Name = "Subtitle", Position = px(left, 58), Size = px(width, 18), TextSize = 14,
		TextTruncate = ELLIPSIS, Parent = self.Content,
	}, "Muted")
	parts.Percent = self:Text({
		Name = "Percent", Position = px(left, 84), Size = px(120, 40), Font = MONO_FONT, TextSize = 34,
		Text = "0%", Visible = options.ShowPercent ~= false, Parent = self.Content,
	})
	parts.Version = self:Text({
		Name = "Version", AnchorPoint = Vector2.new(1, 1), Position = px(self.CardSize.X - CARD_PADDING, 118),
		Size = px(120, 16), Font = MONO_FONT, TextSize = 11, TextXAlignment = ALIGN_RIGHT,
		TextTruncate = ELLIPSIS,
		Text = options.Version or "",
		Parent = self.Content,
	}, "Muted")

	-- Status lines slide through a small window, the old one out at the top while the next one enters below.
	self.StatusWindow = blank({
		Name = "StatusWindow", Position = px(CARD_PADDING, 180),
		Size = px(self.CardSize.X - CARD_PADDING * 2 - 60, 20), ClipsDescendants = true,
		Parent = self.Content,
	})
	parts.Steps = self:Text({
		Name = "Steps", AnchorPoint = Vector2.new(1, 0), Position = px(self.CardSize.X - CARD_PADDING, 180),
		Size = px(56, 20), Font = MONO_FONT, TextSize = 12, TextXAlignment = ALIGN_RIGHT,
		Visible = options.ShowSteps ~= false, Parent = self.Content,
	}, "Muted")
end

-- The progress bar is a row of slim bars. Finished ones ripple, the one being filled stands tallest.
function Loader:BuildWave()
	local row = blank({
		Name = "Wave", Position = px(CARD_PADDING, 140),
		Size = px(self.CardSize.X - CARD_PADDING * 2, WAVE_HEIGHT), Parent = self.Content,
	})
	self.Parts.Wave = row
	self.Bars = {}
	for index = 1, WAVE_BARS do
		local bar = self:Plate({
			AnchorPoint = CENTER, Position = rel((index - 0.5) / WAVE_BARS, 0.5), Size = px(4, 0),
			Parent = row,
		}, "Line", 2)
		self.Bars[index] = { Frame = bar, Height = 0, Lit = false }
	end
end

function Loader:BuildTips()
	local tips = self.Options.Tips
	self:Hairline(self.Content, px(CARD_PADDING, 210), px(self.CardSize.X - CARD_PADDING * 2, 1))
	local tip = self:Text({
		Name = "Tip", Position = px(CARD_PADDING, 211), Size = px(self.CardSize.X - CARD_PADDING * 2, 40),
		TextSize = 13, TextTruncate = ELLIPSIS, Parent = self.Content,
	}, "Muted")
	self.Parts.Tip = tip
	local index = 0
	self:Every(max(self.Options.TipInterval or 3.5, 0.5), function()
		index = index % #tips + 1
		self:Decode(tip, tips[index])
		self:Put(tip, { Position = px(CARD_PADDING + 10, 211) })
		self:Move(tip, { Position = px(CARD_PADDING, 211) }, "Snappy")
	end)
end

-- Buttons sit below the card, so they never cover the progress.
function Loader:CardButton(name, text, offset, role, onPress)
	local width = ceil(measure(text, 13, STRONG_FONT).X) + 30
	local button = self:Hit({
		Name = name, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, offset, 1, 4),
		Size = px(width, 32), ZIndex = 3,
	})
	corner(9).Parent = button
	self:Paint(button, "BackgroundColor3", role)
	local stroke = self:Stroke(button, "Line", 1)
	local label = self:Text({
		Size = rel(1, 1), Font = STRONG_FONT, TextSize = 13, TextXAlignment = ALIGN_CENTER,
		TextTransparency = 1, Text = text, Parent = button,
	}, if role == "Accent" then "OnAccent" else "Text")
	button.Parent = self.Stage
	self:Move(button, { BackgroundTransparency = 0.06, Position = UDim2.new(0.5, offset, 1, 14) }, "Snappy")
	self:Move(label, { TextTransparency = 0 }, "Fade")
	self:Move(stroke, { Transparency = 0.2 }, "Fade")
	button.Activated:Connect(onPress)
	return {
		Button = button,
		Remove = function()
			button.Active = false
			self:Move(label, { TextTransparency = 1 }, "Quick")
			self:Move(stroke, { Transparency = 1 }, "Quick")
			self:Move(button, { BackgroundTransparency = 1 }, "Quick", nil, function()
				button:Destroy()
			end)
		end,
	}
end

function Loader:BuildSkip()
	local skip = self.Options.Skip
	local text = (skip.Text or "Skip") .. (if skip.Key then "  " .. self:KeyName(skip.Key) else "")
	self:Tick(function(_, now)
		if not self.SkipButton and not self.Skipped and self.Phase == "Loading" and now >= max(self.SkipAfter, 1.4) then
			self.SkipButton = self:CardButton("Skip", text, 0, "Surface", function()
				self:SkipOptional()
			end)
			self.Parts.Skip = self.SkipButton.Button
		end
	end)
end

function Loader:RemoveSkip()
	if self.SkipButton then
		self.SkipButton.Remove()
		self.SkipButton = nil
	end
end

function Loader:BuildSounds(sounds)
	if not sounds then
		return
	end
	local volume = sounds.Volume or 0.5
	if sounds.Loop then
		self.LoopSound = create("Sound", {
			Name = "Loop", SoundId = sounds.Loop, Looped = true, Volume = volume, Parent = self.Gui,
		})
		self.LoopSound:Play()
	end
	if sounds.Finish then
		self.FinishSound = create("Sound", {
			Name = "Finish", SoundId = sounds.Finish, Volume = volume, Parent = self.Gui,
		})
	end
end

-- Choreography -----------------------------------------------------------------

-- Logo tile, then a strip, then the full card, then its parts one after another.
function Loader:Unfold()
	local motion = self.Motion
	local options = self.Options
	motion:To(self.Blur, { Size = options.Blur or 10 }, "Fade")
	motion:To(self.Dim, { BackgroundTransparency = 1 - clamp(options.Dim or 0, 0, 1) }, "Fade")
	motion:Set(self.Logo, { Rotation = -270 })
	motion:To(self.LogoScale, { Scale = 1 }, "Bouncy")
	motion:To(self.Logo, { Rotation = 0 }, "Morph")
	self:After(0.4, function()
		motion:To(self.Holder, { Size = px(self.CardSize.X, TILE) }, "Morph")
	end)
	self:After(0.68, function()
		local ringCenter = CARD_PADDING + RING_SIZE / 2
		motion:To(self.Holder, { Size = px(self.CardSize.X, self.CardSize.Y) }, "Morph")
		motion:To(self.Logo, { Position = self:At(ringCenter, ringCenter) }, "Morph")
	end)
	motion:To(self.RingScale, { Scale = 1 }, "Bouncy", 0.85)
	self:FadeTo(self.Content, 0, "Fade", 0.8)
	motion:To(self.TitleLabel, { TextTransparency = 0 }, "Fade", 0.85)
	self:After(0.85, function()
		self:Decode(self.TitleLabel, options.Title or "Loading")
		self:Pulse(self.Screen.AbsolutePosition + self:Viewport() / 2, 330)
	end)
	self:After(1, function()
		self:Decode(self.Parts.Subtitle, options.Subtitle or "")
		self.PlaySheen()
	end)
end

-- Like task.delay, but on the clock of the card, so Speed counts and nothing runs after Destroy.
function Loader:After(seconds, handler)
	local stop
	stop = self:Tick(function(dt)
		seconds -= dt
		if seconds <= 0 then
			stop()
			handler()
		end
	end)
end

function Loader:Step(realDt)
	local dt = realDt * self.Speed
	self.Elapsed += dt
	local now = self.Elapsed
	for ticker in table.clone(self.Tickers) do
		ticker(dt, now)
	end
	if self.Destroyed then
		return
	end

	-- The bar never runs ahead of the real progress. MinimumTime only slows it down.
	local allowed = self.Target
	if self.MinimumTime > 0 and not self.Skipped then
		allowed = min(allowed, max(now - 0.6, 0) / max(self.MinimumTime * self.Speed - 0.6, 0.1))
	end
	local gap = allowed - self.Shown
	if gap > 0 then
		self.Shown += min(gap, max(gap * 8, 0.3) * dt)
	elseif self.Target < self.Shown then
		self.Shown = self.Target
	end
	self:DrawProgress(dt, now)

	local reached = MILESTONES[self.Milestone]
	if reached and self.Shown >= reached then
		self.Milestone += 1
		self:PulseFrom(self.Ring, 96)
		self:Kick(self.RingScale, "Scale", 1.6, "Bouncy")
		self:Kick(self.Parts.Percent, "TextSize", 70, "Bouncy")
		self.PlaySheen()
	end

	-- A script error elsewhere must not leave the player stuck behind this card.
	if self.Phase == "Loading" and now - self.LastChange > self.Timeout * self.Speed then
		warn(string.format("Loader closed itself after %d seconds without progress", self.Timeout))
		self:Finish()
	end
	if self.Phase == "Finishing" and self.Shown >= 0.999 then
		self:Celebrate()
	elseif self.Phase == "Holding" then
		self.Held += dt
		if self.Held >= self.HoldTime then
			self:Leave()
		end
	end
	self.Motion:Step(dt)
end

function Loader:DrawProgress(dt, now)
	local shown = self.Shown
	local still = self.Motion.Reduced
	self.Parts.Percent.Text = tostring(floor(shown * 100 + 0.5)) .. "%"

	local head = now * 22 % RING_TICKS
	for index, tick in self.Ticks do
		local lit = shown > 0 and index / RING_TICKS <= shown + 0.0001
		if lit ~= tick.Lit then
			tick.Lit = lit
			tick.Frame.BackgroundTransparency = 0
			self:Paint(tick.Frame, "BackgroundColor3", if lit then "Accent" else "Line", "Quick")
			self:Move(tick.Frame, { Size = px(2, if lit then 11 else 7) }, "Bouncy")
		elseif not lit and not still then
			-- A soft gap runs around the unlit ticks, so the ring never looks frozen.
			tick.Frame.BackgroundTransparency = clamp((head - index) % RING_TICKS / 10, 0, 0.65)
		end
	end

	local unfolded = clamp((now - 0.95) * 1.6, 0, 1)
	local front = shown * WAVE_BARS
	local isDone = self.Phase == "Holding"
	for index, bar in self.Bars do
		local lit = index - 0.5 <= front
		if lit ~= bar.Lit then
			bar.Lit = lit
			self:Paint(bar.Frame, "BackgroundColor3", if lit then "Accent" else "Line", "Quick")
		end
		local goal = 4
		if lit then
			local ripple = if still then 0.5 else math.abs(math.sin(now * 3 - index * 0.32))
			local lead = max(1 - math.abs(front - index) / 4, 0)
			goal = 8 + ripple * (if isDone then 20 else 9) + lead * 12
		elseif not still then
			goal = 4 + max(math.sin(now * 2.2 - index * 0.25), 0) * 3
		end
		if index / WAVE_BARS > unfolded then
			goal = 0
		end
		bar.Height += (goal - bar.Height) * min(dt * 13, 1)
		bar.Frame.Size = px(4, min(bar.Height, WAVE_HEIGHT))
	end

	if not still then
		for gradient, phase in self.Edges do
			gradient.Rotation = (now * 70 + phase) % 360
		end
		self.Aura.Rotation = 60 + math.sin(now * 0.8) * 50
		if self.Phase ~= "Leaving" then
			self.Stage.Position = px(0, math.sin(now * 1.5) * 3)
			-- A quarter turn of the logo, a rest, and another quarter turn.
			if now > 1.4 and now // 1.3 ~= self.Turn then
				self.Turn = now // 1.3
				self:Move(self.Logo, { Rotation = self.Logo.Rotation // 90 * 90 + 90 }, "Morph")
			end
		end
	end
end

function Loader:Celebrate()
	self.Phase = "Holding"
	self:RemoveSkip()
	self:SetStatus(self.FinishText or self.Options.FinishText or "Ready")
	self:Pulse(self.Screen.AbsolutePosition + self:Viewport() / 2, 420)
	self:PulseFrom(self.Ring, 130)
	self:Move(self.Logo, { Rotation = self.Logo.Rotation + 360 }, "Morph")
	self:Kick(self.LogoScale, "Scale", 5, "Bouncy")
	self:Kick(self.RingScale, "Scale", 2.4, "Bouncy")
	self.PlaySheen()
	if self.FinishSound then
		self.FinishSound:Play()
	end
end

-- With a menu waiting the card becomes its bar: same surface, and logo and title glide to their places in it.
function Loader:Leave()
	self.Phase = "Leaving"
	local motion = self.Motion
	self:FadeTo(self.Content, 1, "Quick")
	motion:To(self.Blur, { Size = 0 }, "Fade")
	motion:To(self.Dim, { BackgroundTransparency = 1 }, "Fade")
	motion:To(self.Stage, { Position = UDim2.new() }, "Quick")
	if self.LoopSound then
		motion:To(self.LoopSound, { Volume = 0 }, "Fade")
	end

	local bar = self.Bar and self.Bar()
	if bar then
		motion:To(self.Holder, { Size = px(bar.Size.X, bar.Size.Y), Position = bar.Position }, "Morph", 0.08)
		motion:To(self.Logo, {
			Position = px(22, bar.Size.Y / 2), Size = px(22, 22),
			Rotation = self.Logo.Rotation // 90 * 90 + 180,
		}, "Morph", 0.08)
		motion:To(self.TitleLabel, { Position = px(42, bar.Size.Y / 2), TextSize = 16 }, "Morph", 0.08)
		self:After(1.15, function()
			self:Complete()
			self:Destroy()
		end)
	else
		motion:To(self.TitleLabel, { TextTransparency = 1 }, "Quick")
		motion:To(self.Holder, { Size = px(TILE, TILE) }, "Morph", 0.08)
		motion:To(self.Logo, {
			Position = rel(0.5, 0.5), Rotation = self.Logo.Rotation // 90 * 90 + 180,
		}, "Morph", 0.08)
		self:After(0.5, function()
			self:Complete()
		end)
		self:After(0.72, function()
			self:PulseFrom(self.Card, 120)
			motion:To(self.LogoScale, { Scale = 0 }, "Snappy")
			motion:To(self.Holder, { Size = UDim2.new() }, "Snappy")
		end)
		self:After(1.5, function()
			self:Destroy()
		end)
	end
end

-- Progress -------------------------------------------------------------------

function Loader:SetProgress(progress, text)
	if progress ~= progress then
		return
	end
	self.Target = clamp(progress, 0, 1)
	self.LastChange = self.Elapsed
	if text then
		self:SetStatus(text)
	end
end

function Loader:SetStatus(text, isError)
	if self.Destroyed or (self.StatusText == text and not isError) then
		return
	end
	self.StatusText = text
	self.LastChange = self.Elapsed
	local motion = self.Motion
	local previous = self.StatusLine
	if previous then
		motion:To(previous, { TextTransparency = 1 }, "Quick")
		motion:To(previous, { Position = px(0, -20) }, "Snappy", nil, function()
			previous:Destroy()
		end)
	end
	local line = self:Text({
		Name = "Status", Position = px(0, 20), Size = rel(1, 1), TextTruncate = ELLIPSIS,
		Parent = self.StatusWindow,
	}, if isError then "Bad" else "Text")
	self.StatusLine = line
	self:Decode(line, text)
	motion:To(line, { Position = UDim2.new() }, "Snappy")
end

-- Runs the steps in order and fills the bar by their weight. Yields when a step yields.
-- Pass a goal below 1 to leave room for work that happens afterwards.
function Loader:Run(steps, goal)
	local start = self.Target
	local reach = (goal or 1) - start
	local total = 0
	for _, step in steps do
		total += step.Weight or 1
	end
	local done = 0
	for index, step in steps do
		if self.Destroyed then
			return false
		end
		self.Parts.Steps.Text = string.format("%d/%d", index, #steps)
		local weight = step.Weight or 1
		local base = start + reach * done / total
		if step.Run and not (step.Optional and self.Skipped) then
			repeat
				self:SetStatus(step.Name)
				local succeeded, reason = pcall(step.Run, function(fraction, text)
					self:SetProgress(base + reach * weight / total * clamp(fraction, 0, 1), text)
				end)
				local retry = not succeeded and self:HandleError(step.Name, tostring(reason)) == "Retry"
			until not retry or self.Destroyed
		end
		done += weight
		self:SetProgress(start + reach * done / total)
	end
	return not self.Destroyed
end

-- OnError may answer "Retry" or "Continue" itself. Without an answer the player gets two buttons.
function Loader:HandleError(stepName, reason)
	warn(string.format("Loading step '%s' failed: %s", stepName, reason))
	if self.Options.OnError then
		local answer = self.Options.OnError(stepName, reason)
		if answer then
			return answer
		end
	end
	if self.Destroyed or self.Phase ~= "Loading" then
		return "Continue"
	end
	self:RemoveSkip()
	self:SetStatus(stepName .. " failed", true)
	self:Kick(self.Holder, "Position", px(620, 0), "Jolt")

	local choice
	local buttons = {
		self:CardButton("Retry", "Retry", -48, "Accent", function()
			choice = "Retry"
		end),
		self:CardButton("Continue", "Continue", 44, "Surface", function()
			choice = "Continue"
		end),
	}
	repeat
		task.wait()
		self.LastChange = self.Elapsed
	until choice or self.Destroyed
	for _, button in buttons do
		button.Remove()
	end
	return choice or "Continue"
end

-- Ready-made steps ---------------------------------------------------------------

function Loader.GameStep(name)
	return {
		Name = name or "Waiting for the game",
		Run = function()
			if not game:IsLoaded() then
				game.Loaded:Wait()
			end
		end,
	}
end

function Loader.CharacterStep(name)
	return {
		Name = name or "Loading your character",
		Run = function()
			local player = Players.LocalPlayer
			local character = player.Character or player.CharacterAdded:Wait()
			character:WaitForChild("HumanoidRootPart", 15)
		end,
	}
end

-- Assets are instances or content ids such as "rbxassetid://...".
function Loader.AssetStep(name, assets, weight)
	return {
		Name = name, Weight = weight, Optional = true,
		Run = function(report)
			for index, asset in assets do
				ContentProvider:PreloadAsync({ asset })
				report(index / #assets, string.format("%s %d/%d", name, index, #assets))
			end
		end,
	}
end

-- Lifecycle ------------------------------------------------------------------

function Loader:SkipOptional()
	if self.Skipped or (self.Phase ~= "Loading" and self.Phase ~= "Finishing") then
		return
	end
	self.Skipped = true
	self:RemoveSkip()
	if self.Options.OnSkip then
		task.spawn(self.Options.OnSkip)
	end
end

function Loader:OnFinished(handler)
	if self.Finished then
		task.spawn(handler)
	else
		insert(self.Handlers, handler)
	end
end

-- Fills the bar, waits for MinimumTime and plays the ending. Returns at once; use Wait to hold the script.
function Loader:Finish(text)
	if self.Phase ~= "Loading" or self.Destroyed then
		return
	end
	self.Phase = "Finishing"
	self.FinishText = text
	self:SetProgress(1)
end

function Loader:Wait()
	while not self.Finished do
		task.wait()
	end
end

function Loader:Complete()
	if self.Finished then
		return
	end
	self.Finished = true
	for _, handler in self.Handlers do
		task.spawn(handler)
	end
	table.clear(self.Handlers)
end

-- Removes the card at once. Finish is the animated way out.
function Loader:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	for _, connection in self.Connections do
		connection:Disconnect()
	end
	table.clear(self.Connections)
	table.clear(self.Tickers)
	self.Blur:Destroy()
	if self.FinishSound and self.Finished then
		-- The finishing sound may still be playing, so its container leaves a little later.
		self.Screen.Visible = false
		self.EffectLayer.Visible = false
		self.Stage.Visible = false
		local gui = self.Gui
		task.delay(4, function()
			gui:Destroy()
		end)
	else
		self.Gui:Destroy()
	end
	self:Complete()
end

-- Construction ---------------------------------------------------------------

function Vertex.new(options: VertexOptions?)
	local settings = options or {}
	local themeName = settings.Theme or "Graphite"
	if not THEMES[themeName] then
		error("Vertex has no theme named " .. tostring(themeName), 2)
	end

	local reduced = settings.ReducedMotion
	if reduced == nil then
		reduced = GuiService.ReducedMotionEnabled
	end

	local motion = Motion.new(reduced)
	local self = setmetatable({
		Motion = motion,
		Skin = Skin.new(motion, THEMES[themeName], 1 - clamp(settings.Opacity or 0.92, 0.2, 1)),
		Theme = themeName,
		Title = settings.Title or "Vertex",
		LogoImage = settings.Logo,
		ToggleKey = settings.ToggleKey or Enum.KeyCode.RightShift,
		TopInset = GuiService:GetGuiInset().Y, CanvasFades = settings.CanvasFades ~= false,
		BlurEnabled = settings.Blur ~= false, Open = false, Destroyed = false, StartedAt = os.clock(),
		Fps = 60, UserScale = 1, ScaleFactor = 1, ControlCount = 0, RailY = 0,
		WindowSize = settings.Size or DEFAULT_WINDOW,
		PreferredSize = settings.Size or DEFAULT_WINDOW,
		WindowOffset = Vector2.zero, Flags = {}, Pins = {}, Edges = {}, Controls = {}, Commands = {},
		Activity = {}, Decoding = {}, PulseCount = 0, Widgets = {}, WidgetHomes = {}, UnloadHandlers = {},
		Connections = {}, Tickers = {}, Bindings = {}, Scales = {}, Tabs = {}, Toasts = {},
	}, Vertex)

	self.Gui = create("ScreenGui", {
		Name = "Vertex", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = settings.DisplayOrder or 20,
		Parent = settings.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	self.Screen = self:Layer("Screen", 1)
	self.WidgetLayer = self:Layer("Widgets", 2)
	self.MenuLayer = self:Layer("Menu", 3)
	self.DialogLayer = self:Layer("Dialogs", 4)
	self.ToastLayer = self:Layer("Toasts", 5)
	self.EffectLayer = self:Layer("Effects", 6)
	self.ScaleFactor = computeScale(self:Viewport())

	self.ToastColumn = blank({
		Name = "Column", AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -SCREEN_MARGIN, 1, -SCREEN_MARGIN), Size = px(300, 10),
		Parent = self.ToastLayer,
	})
	self:Scaled(self.ToastColumn)
	self.BlurEffect = create("BlurEffect", { Name = "VertexBlur", Size = 0, Enabled = false, Parent = Lighting })

	self.Config = Config.new(self, settings.ConfigFolder, settings.Storage)
	self:BuildShell(self.Title)
	self:BuildTooltip()
	self:BindInput()
	self:Connect(self.Screen:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:RefreshScale()
	end)
	self:Connect(RunService.RenderStepped, function(dt)
		if self.Waiting then
			return
		end
		local frame = min(dt, 0.1)
		local now = os.clock()
		if dt > 0 then
			self.Fps += (1 / dt - self.Fps) * 0.08
		end
		for ticker in table.clone(self.Tickers) do
			ticker(frame, now)
		end
		self.Motion:Step(frame)
	end)

	-- Behind a loading screen nothing moves or times out until that screen opens up.
	local loader = settings.Loader
	if settings.Loading and not loader then
		local look = if type(settings.Loading) == "table" then table.clone(settings.Loading) else {}
		look.Title = look.Title or self.Title
		look.Theme = look.Theme or themeName
		if look.Logo == nil then
			look.Logo = settings.Logo
		end
		loader = Loader.new(look)
		if look.Steps then
			task.spawn(function()
				loader:Run(look.Steps)
				loader:Finish()
			end)
		elseif not look.Manual then
			-- Deferred, so the screen stays until the calling script has built its pages.
			task.defer(function()
				loader:Finish()
			end)
		end
	end
	self.LoadingScreen = loader
	if loader and not loader.Finished then
		self.Waiting = true
		self.Gui.Enabled = false
		function loader.Bar()
			local y = self.TopInset + 8 + PILL_HEIGHT * loader.ScaleFactor / 2
			return { Size = self.PillSize, Position = UDim2.new(0.5, 0, 0, y) }
		end
		loader:OnFinished(function()
			if not self.Destroyed then
				self.Waiting = false
				self.Gui.Enabled = true
				self:ShowBar()
			end
		end)
	else
		self:PlayIntro()
	end
	return self
end

return Vertex
