--==============================================================
--   BUF · Build 1.0.4 "Pink Mercy"
--   Universal · Delta (Mobile) / Xeno (PC)
--   Murderers VS Sheriffs DUELS · BAC guard
--==============================================================

if _G.BUF_UNLOAD then pcall(_G.BUF_UNLOAD) end

local Players = game:GetService("Players")
local LP      = Players.LocalPlayer

local function safe(f, ...)
	local ok, res = pcall(f, ...)
	if ok then return res end
end

local function showError(msg)
	pcall(function()
		local pg = LP:WaitForChild("PlayerGui", 5)
		if not pg then return end
		local g = Instance.new("ScreenGui")
		g.Name = "BUF_ERR"; g.ResetOnSpawn = false; g.DisplayOrder = 99999; g.IgnoreGuiInset = true
		g.Parent = pg
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(560, 240); f.Position = UDim2.fromScale(0.5, 0.5)
		f.AnchorPoint = Vector2.new(0.5, 0.5); f.BackgroundColor3 = Color3.fromRGB(28, 10, 16)
		f.BorderSizePixel = 0; f.Parent = g
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = f
		local t = Instance.new("TextLabel")
		t.Text = "BUF · ERROR DE EJECUCION"
		t.Font = Enum.Font.GothamBlack; t.TextSize = 13; t.TextColor3 = Color3.fromRGB(255, 105, 180)
		t.TextXAlignment = Enum.TextXAlignment.Left; t.BackgroundTransparency = 1
		t.Size = UDim2.new(1, -24, 0, 20); t.Position = UDim2.fromOffset(12, 10); t.Parent = f
		local b = Instance.new("TextLabel")
		b.Text = tostring(msg)
		b.Font = Enum.Font.Code; b.TextSize = 11; b.TextColor3 = Color3.fromRGB(235, 225, 235)
		b.TextWrapped = true; b.TextXAlignment = Enum.TextXAlignment.Left
		b.BackgroundTransparency = 1; b.Size = UDim2.new(1, -24, 1, -44)
		b.Position = UDim2.fromOffset(12, 34); b.Parent = f
	end)
end

print("[BUF] arranque 1.0.4")

local okRun, errRun = xpcall(function()

local function safe2(f, ...) return safe(f, ...) end

print("[BUF] 1/8 servicios")

local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local TS         = game:GetService("TweenService")
local Stats      = game:GetService("Stats")
local Http       = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local VIM        = safe(game.GetService, game, "VirtualInputManager")

--==============================================================
-- 0. BAC GUARD (a prueba de ejecutores)
--==============================================================
local Guard = { enabled = true, blocked = 0, last = 0, log = {}, active = false, restore = nil }

do
	local function report(msg)
		Guard.blocked += 1
		table.insert(Guard.log, 1, msg)
		if #Guard.log > 8 then table.remove(Guard.log) end
		local now = os.clock()
		if now - Guard.last > 0.8 and _G.BUF_NOTIFY then
			Guard.last = now
			_G.BUF_NOTIFY("BAC", "Kick bloqueado · " .. tostring(msg):sub(1, 70), 5)
		end
	end

	-- [FIX] la original se toma del metatable, NO del retorno de hookmetamethod
	local rawmt = safe(function() return getrawmetatable(game) end)
	local original = rawmt and rawmt.__namecall

	if not original then
		print("[BUF] sin metatable: guard off")
		Guard.enabled = false
	else
		local function handler(self, ...)
			local okCall, packed = pcall(function()
				local method = safe(getnamecallmethod)
				if Guard.enabled and method == "Kick" then
					local isPlayer = (self == LP) or (safe(function() return self.ClassName end) == "Player")
					if isPlayer then
						report(safe(function() return tostring((...)) end) or "?")
						return table.pack("__BUF_BLOCKED__")
					end
				end
				return table.pack(original(self, ...))
			end)
			if not okCall then return original(self, ...) end
			if packed.n == 1 and packed[1] == "__BUF_BLOCKED__" then return end
			return table.unpack(packed, 1, packed.n)
		end

		local installed = safe(function()
			hookmetamethod(game, "__namecall", newcclosure(handler))
			return true
		end)
		if not installed then
			installed = safe(function()
				setreadonly(rawmt, false)
				rawmt.__namecall = newcclosure(handler)
				setreadonly(rawmt, true)
				return true
			end)
		end

		-- autoprueba: si el namecall no responde, se revierte solo
		local probe = safe(function() return workspace:FindFirstChildOfClass("Camera") end)
		if installed and probe then
			Guard.active = true
			Guard.restore = function()
				safe(function() hookmetamethod(game, "__namecall", original) end)
				safe(function()
					setreadonly(rawmt, false)
					rawmt.__namecall = original
					setreadonly(rawmt, true)
				end)
			end
			print("[BUF] guard activo")
		else
			safe(function()
				setreadonly(rawmt, false)
				rawmt.__namecall = original
				setreadonly(rawmt, true)
			end)
			Guard.enabled = false
			print("[BUF] guard revertido (namecall inestable)")
		end
	end
end

if not game:IsLoaded() then
	local t0 = os.clock()
	pcall(function() game.Loaded:Wait(15) end)
	while not game:IsLoaded() and os.clock() - t0 < 15 do task.wait(0.1) end
end
if not workspace.CurrentCamera then
	local t1 = os.clock()
	while not workspace.CurrentCamera and os.clock() - t1 < 10 do task.wait(0.1) end
end

local Camera = workspace.CurrentCamera
local Mouse  = safe(LP.GetMouse, LP)
local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

local SPEED_CAP = 22
local FLY_CAP   = 45
local JUMP_CAP  = 70

local Connections, AccentObjs, InkObjs, TextObjs, BodyObjs, PanelObjs = {}, {}, {}, {}, {}, {}
local Registry, Pages, TabButtons = {}, {}, {}

local hud, hudFps, hudPing, quickMenu, perfWin, crosshair
local profileName
local PaintCrosshair, SyncRGB, selectTab

--==============================================================
-- 1. THEME
--==============================================================
local Theme = {
	accent   = Color3.fromRGB(255, 105, 180),
	ink      = Color3.fromRGB(8, 6, 9),
	text     = Color3.fromRGB(226, 218, 228),
	body     = Color3.fromRGB(15, 12, 17),
	panel    = Color3.fromRGB(25, 21, 28),
	border   = Color3.fromRGB(255, 105, 180),
	transparency = 0.06,
	radius   = 14,
	animations = true,
	sounds   = true,
	scale    = 1,
}

--==============================================================
-- 2. CONFIG
--==============================================================
local Cfg = {
	aimbot = false, silentAim = false, autoAim = false, autoShoot = false, autoFire = false,
	aimAssist = false, fovCircle = true, aimPrediction = true, hitboxVisualizer = false,
	fovSize = 120, aimSmooth = 0.22, aimSens = 1, targetPriority = "Distance", teamCheck = true,
	esp = false, playerEsp = true, nameEsp = true, distanceEsp = true, healthEsp = true,
	roleEsp = true, murdererHighlight = true, sheriffHighlight = true, weaponEsp = false,
	tracers = false, skeletonEsp = false, boxEsp = true, chams = false,
	fly = false, flySpeed = 42, speed = 16, noclip = false, infiniteJump = false,
	highJump = false, jumpPower = 65, noClipAnim = false, movementPreset = "Default",
	spectateInfo = true, playerList = true,
	antiAfk = true, fpsCounter = false, pingDisplay = false, crosshair = false,
	crosshairColor = Color3.fromRGB(255, 105, 180), menuKey = Enum.KeyCode.RightControl,
	panicKey = Enum.KeyCode.Delete, uiScale = 1, interfaceLock = false, hud = true,
	rgbMode = false, menuAnimations = true, menuSounds = true,
}

--==============================================================
-- 3. HELPERS
--==============================================================
local function track(c) table.insert(Connections, c) return c end

local function new(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then inst[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = inst end
	if props and props.Parent then inst.Parent = props.Parent end
	return inst
end

local function tw(inst, time, props, style)
	local t = TS:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function corner(obj, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or Theme.radius), Parent = obj })
end

local function stroke(obj, color, thickness, trans)
	return new("UIStroke", {
		Color = color or Theme.border, Thickness = thickness or 1, Transparency = trans or 0.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = obj,
	})
end

local function reg(list, obj, prop) table.insert(list, { obj = obj, prop = prop }) end

local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end

local function fromHex(s)
	local ok, c = pcall(function() return Color3.fromHex(s) end)
	return ok and c or nil
end

local function playSound(id)
	if not Theme.sounds or not Cfg.menuSounds then return end
	local s = new("Sound", { SoundId = id, Volume = 0.2, Parent = gui })
	s:Play()
	task.delay(0.6, function() pcall(function() s:Destroy() end) end)
end

--==============================================================
-- 4. NOTIFICATIONS
--==============================================================
local NotifHolder

local function notify(title, body, life)
	if not NotifHolder then return end
	local card = new("Frame", {
		Size = UDim2.fromOffset(250, 54), BackgroundColor3 = Theme.panel,
		BackgroundTransparency = 0.05, Parent = NotifHolder,
	})
	corner(card, 10)
	stroke(card, Theme.accent, 1, 0.35)
	new("Frame", { Size = UDim2.new(0, 3, 1, -16), Position = UDim2.fromOffset(0, 8), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = card })
	new("TextLabel", {
		Text = title, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.accent, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7),
		Size = UDim2.new(1, -20, 0, 14), Parent = card,
	})
	new("TextLabel", {
		Text = body, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Theme.text,
		BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 23),
		Size = UDim2.new(1, -20, 0, 26), Parent = card,
	})
	card.Position = UDim2.fromOffset(270, 0)
	tw(card, 0.25, { Position = UDim2.fromOffset(0, 0) })
	task.delay(life or 3.2, function()
		tw(card, 0.22, { Position = UDim2.fromOffset(270, 0) })
		task.wait(0.25)
		pcall(function() card:Destroy() end)
	end)
end

_G.BUF_NOTIFY = notify

--==============================================================
-- 5. ROOT GUI  (PlayerGui primero: renderiza siempre)
--==============================================================
local parentGui = safe(function() return LP:WaitForChild("PlayerGui", 10) end)
	or safe(function() return game:GetService("CoreGui") end)
print("[BUF] 2/8 parent: " .. tostring(parentGui and parentGui.Name or "nil"))

local gui = new("ScreenGui", {
	Name = "BUF_UI", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999, Parent = parentGui,
})

if not gui.Parent then
	gui.Parent = safe(function() return game:GetService("CoreGui") end)
		or safe(function() return LP:WaitForChild("PlayerGui", 10) end)
end
print("[BUF] 3/8 gui parent: " .. tostring(gui.Parent and gui.Parent.Name or "nil"))

local uiScale = new("UIScale", { Scale = 1, Parent = gui })

local window = new("Frame", {
	Name = "Window", Size = UDim2.fromOffset(640, 420), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Theme.body,
	BackgroundTransparency = Theme.transparency, BorderSizePixel = 0, Visible = true, Parent = gui,
})
reg(BodyObjs, window, "BackgroundColor3")
corner(window)
stroke(window, Theme.border, 1, 0.55)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = window,
})

local function applyResponsive()
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	local factor = Cfg.uiScale
	if vp.X < 700 then factor *= 0.78 elseif vp.X < 1100 then factor *= 0.9 end
	uiScale.Scale = factor
	window.Size = IsMobile and UDim2.fromScale(0.92, 0.68) or UDim2.fromOffset(640, 420)
end
applyResponsive()
if Camera then track(Camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsive)) end

--==============================================================
-- 6. TOPBAR
--==============================================================
local topbar = new("TextButton", {
	Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Text = "",
	AutoButtonColor = false, Parent = window,
})

local logoPill = new("Frame", {
	Size = UDim2.fromOffset(92, 30), Position = UDim2.fromOffset(14, 12),
	BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = topbar,
})
reg(AccentObjs, logoPill, "BackgroundColor3")
corner(logoPill, 9)
new("TextLabel", {
	Text = "BUF", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = Theme.ink,
	BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = logoPill,
})
reg(InkObjs, logoPill:FindFirstChildOfClass("TextLabel"), "TextColor3")

new("TextLabel", {
	Text = "cry for mercy", Font = Enum.Font.GothamMedium, TextSize = 10,
	TextColor3 = Theme.text, TextTransparency = 0.35, BackgroundTransparency = 1,
	Position = UDim2.fromOffset(114, 20), Size = UDim2.fromOffset(130, 14),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = topbar,
})

local function topButton(text, x, cb, filled)
	local b = new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
		Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -x, 0, 12),
		BackgroundColor3 = filled and Theme.accent or Theme.panel, TextColor3 = filled and Theme.ink or Theme.text,
		AutoButtonColor = false, BorderSizePixel = 0, Parent = topbar,
	})
	if filled then reg(AccentObjs, b, "BackgroundColor3"); reg(InkObjs, b, "TextColor3") end
	corner(b, 8)
	b.MouseButton1Click:Connect(function() playSound("rbxassetid://6895079853"); cb() end)
	return b
end

--==============================================================
-- 7. SIDEBAR
--==============================================================
local sidebar = new("ScrollingFrame", {
	Size = UDim2.new(0, 152, 1, -64), Position = UDim2.fromOffset(12, 54),
	BackgroundColor3 = Theme.panel, BackgroundTransparency = 0.35,
	BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = window,
})
reg(PanelObjs, sidebar, "BackgroundColor3")
corner(sidebar, 10)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = sidebar })
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sidebar })

--==============================================================
-- 8. CONTENT
--==============================================================
local content = new("Frame", {
	Size = UDim2.new(1, -180, 1, -64), Position = UDim2.fromOffset(172, 54),
	BackgroundColor3 = Theme.panel, BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = window,
})
reg(PanelObjs, content, "BackgroundColor3")
corner(content, 10)

local header = new("Frame", { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, Parent = content })
local pageTitle = new("TextLabel", {
	Text = "HOME", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Theme.accent,
	TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
	Size = UDim2.new(0, 140, 1, 0), Parent = header,
})
reg(TextObjs, pageTitle, "TextColor3")

local searchBox = new("TextBox", {
	PlaceholderText = "Buscar función...", Font = Enum.Font.Gotham, TextSize = 11,
	TextColor3 = Theme.text, PlaceholderColor3 = Color3.fromRGB(120, 112, 126),
	BackgroundColor3 = Theme.body, BackgroundTransparency = 0.2, BorderSizePixel = 0,
	Size = UDim2.fromOffset(180, 26), Position = UDim2.new(1, -180, 0, 2),
	TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = header,
})
corner(searchBox, 8)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = searchBox })

local pagesHolder = new("Frame", {
	Size = UDim2.new(1, -16, 1, -46), Position = UDim2.fromOffset(8, 42),
	BackgroundTransparency = 1, Parent = content,
})

local searchResults = new("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
	ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = pagesHolder,
})
new("UIListLayout", { Padding = UDim.new(0, 5), Parent = searchResults })

--==============================================================
-- 9. COMPONENTS
--==============================================================
local function flash(row)
	local s = stroke(row, Theme.accent, 1, 0)
	tw(s, 0.45, { Transparency = 1 })
	task.delay(0.5, function() pcall(function() s:Destroy() end) end)
end

local function register(name, row, page)
	table.insert(Registry, { name = name, row = row, page = page })
end

local function rowBase(page, h)
	return new("Frame", { Size = UDim2.new(1, -8, 0, h or 34), BackgroundTransparency = 1, Parent = page })
end

local function makeLabel(page, text, sub)
	local r = rowBase(page, sub and 44 or 32)
	local l = new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -90, 0, sub and 18 or 32), Position = UDim2.fromOffset(4, 0), Parent = r,
	})
	reg(TextObjs, l, "TextColor3")
	if sub then
		local s = new("TextLabel", {
			Text = sub, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.text,
			TextTransparency = 0.45, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 24), Position = UDim2.fromOffset(4, 18), Parent = r,
		})
		reg(TextObjs, s, "TextColor3")
	end
	register(text, r, page.Name)
	return r
end

local function section(page, title)
	local f = new("Frame", { Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, Parent = page })
	new("TextLabel", {
		Text = string.upper(title), Font = Enum.Font.GothamBlack, TextSize = 10,
		TextColor3 = Theme.accent, TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = f,
	})
	local line = new("Frame", {
		Size = UDim2.new(0, 26, 0, 2), Position = UDim2.new(0, 4, 1, -6),
		BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = f,
	})
	reg(AccentObjs, line, "BackgroundColor3")
end

local function makeToggle(page, text, getter, setter)
	local r = rowBase(page, 34)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = r,
	})
	local btn = new("TextButton", {
		Text = "", Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -44, 0.5, -10),
		BackgroundColor3 = Theme.panel, AutoButtonColor = false, BorderSizePixel = 0, Parent = r,
	})
	corner(btn, 10)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = btn })
	corner(fill, 10)
	local knob = new("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(240, 236, 242), BorderSizePixel = 0, Parent = btn })
	corner(knob, 8)

	local function refresh()
		local on = getter()
		tw(fill, 0.16, { Size = on and UDim2.fromScale(1, 1) or UDim2.fromScale(0, 1) })
		tw(knob, 0.16, { Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2) })
	end
	btn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://6895079853")
		setter(not getter())
		refresh()
	end)
	refresh()
	register(text, r, page.Name)
	return r
end

local function makeSlider(page, text, min, max, getter, setter, suffix)
	local r = rowBase(page, 44)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -60, 0, 18), Position = UDim2.fromOffset(4, 0), Parent = r,
	})
	local val = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.accent,
		TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
		Size = UDim2.fromOffset(50, 18), Position = UDim2.new(1, -54, 0, 0), Parent = r,
	})
	local track = new("Frame", {
		Size = UDim2.new(1, -12, 0, 5), Position = UDim2.new(0, 4, 0, 27),
		BackgroundColor3 = Theme.body, BorderSizePixel = 0, Parent = r,
	})
	corner(track, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = track })
	corner(fill, 3)
	local knob = new("Frame", { Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, Parent = track })
	corner(knob, 6)

	local function paint()
		local a = (getter() - min) / (max - min)
		fill.Size = UDim2.fromScale(a, 1)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		val.Text = tostring(math.floor(getter() * 10) / 10) .. (suffix or "")
	end

	local dragging = false
	local function update(input)
		local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		setter(min + (max - min) * rel)
		paint()
	end
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; update(i)
		end
	end)
	track.InputEnded:Connect(function() dragging = false end)
	table.insert(Connections, UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i) end
	end))
	paint()
	register(text, r, page.Name)
	return r
end

local function makeDropdown(page, text, options, getter, setter)
	local r = rowBase(page, 34)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = r,
	})
	local btn = new("TextButton", {
		Text = "", Size = UDim2.fromOffset(110, 24), Position = UDim2.new(1, -114, 0.5, -12),
		BackgroundColor3 = Theme.body, AutoButtonColor = false, BorderSizePixel = 0, Parent = r,
	})
	corner(btn, 7)
	stroke(btn, Theme.border, 1, 0.75)
	local cur = new("TextLabel", {
		Text = getter(), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.text,
		BackgroundTransparency = 1, Size = UDim2.new(1, -18, 1, 0), Parent = btn,
	})
	local list = new("Frame", {
		Size = UDim2.fromOffset(110, 0), Position = UDim2.new(1, -114, 0, 30),
		BackgroundColor3 = Theme.panel, Visible = false, ZIndex = 20, Parent = r,
	})
	corner(list, 7)
	stroke(list, Theme.border, 1, 0.6)
	new("UIListLayout", { Padding = UDim.new(0, 1), Parent = list })
	local opened = false
	btn.MouseButton1Click:Connect(function()
		opened = not opened
		list.Visible = opened
		tw(list, 0.15, { Size = opened and UDim2.fromOffset(110, #options * 22) or UDim2.fromOffset(110, 0) })
	end)
	for _, opt in ipairs(options) do
		local o = new("TextButton", {
			Text = opt, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.text,
			BackgroundColor3 = Theme.panel, AutoButtonColor = false, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 21), ZIndex = 21, Parent = list,
		})
		o.MouseButton1Click:Connect(function()
			setter(opt); cur.Text = opt
			opened = false; list.Visible = false
		end)
	end
	register(text, r, page.Name)
	return r
end

local function makeButton(page, text, cb, accent)
	local b = new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 11,
		Size = UDim2.new(1, -8, 0, 28), BackgroundColor3 = accent and Theme.accent or Theme.panel,
		TextColor3 = accent and Theme.ink or Theme.text, AutoButtonColor = false,
		BorderSizePixel = 0, Parent = page,
	})
	corner(b, 8)
	if accent then reg(AccentObjs, b, "BackgroundColor3"); reg(InkObjs, b, "TextColor3") end
	b.MouseButton1Click:Connect(function() playSound("rbxassetid://6895079853"); cb() end)
	register(text, b, page.Name)
	return b
end

local function makeTextbox(page, placeholder, getter, setter)
	local r = rowBase(page, 32)
	local tb = new("TextBox", {
		Text = getter() or "", PlaceholderText = placeholder, Font = Enum.Font.Gotham, TextSize = 11,
		TextColor3 = Theme.text, BackgroundColor3 = Theme.body, BorderSizePixel = 0,
		Size = UDim2.new(1, -8, 0, 26), Position = UDim2.fromOffset(4, 0),
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = r,
	})
	corner(tb, 7)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = tb })
	tb.FocusLost:Connect(function() setter(tb.Text) end)
	register(placeholder, r, page.Name)
	return r
end

local function makeKeybind(page, text, getter, setter)
	local r = rowBase(page, 34)
	new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(4, 0), Parent = r,
	})
	local b = new("TextButton", {
		Text = tostring(getter()):gsub("Enum.KeyCode.", ""), Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = Theme.ink, BackgroundColor3 = Theme.accent, AutoButtonColor = false, BorderSizePixel = 0,
		Size = UDim2.fromOffset(100, 24), Position = UDim2.new(1, -104, 0.5, -12), Parent = r,
	})
	reg(AccentObjs, b, "BackgroundColor3"); reg(InkObjs, b, "TextColor3")
	corner(b, 7)
	local listening = false
	b.MouseButton1Click:Connect(function()
		listening = true
		b.Text = "..."
	end)
	track(UIS.InputBegan:Connect(function(i, gp)
		if listening and not gp and i.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			setter(i.KeyCode)
			b.Text = tostring(i.KeyCode):gsub("Enum.KeyCode.", "")
		end
	end))
	register(text, r, page.Name)
end

--==============================================================
-- 10. DRAG
--==============================================================
do
	local dragging, startPos, startInput
	topbar.InputBegan:Connect(function(i)
		if Cfg.interfaceLock then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInput = i.Position
			startPos = window.Position
		end
	end)
	track(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - startInput
		local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
		local abs = window.AbsoluteSize
		local x = math.clamp(startPos.X.Offset + d.X, 0, math.max(0, vp.X - abs.X))
		local y = math.clamp(startPos.Y.Offset + d.Y, 0, math.max(0, vp.Y - abs.Y))
		window.Position = UDim2.fromOffset(x, y)
	end))
end

--==============================================================
-- 11. TAB SYSTEM
--==============================================================
local function createTab(name, order)
	local btn = new("TextButton", {
		Text = "  " .. name, Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = Theme.accent, BackgroundTransparency = 1, AutoButtonColor = false,
		BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = order, Parent = sidebar,
	})
	corner(btn, 8)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), Parent = btn })

	local page = new("ScrollingFrame", {
		Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = pagesHolder,
	})
	new("UIListLayout", { Padding = UDim.new(0, 4), Parent = page })

	Pages[name] = page
	TabButtons[name] = btn

	btn.MouseButton1Click:Connect(function() selectTab(name) end)
	return page
end

selectTab = function(name)
	local page = Pages[name]
	if not page then return end
	playSound("rbxassetid://6895079853")
	for n, p in pairs(Pages) do
		p.Visible = (n == name)
		local tabButton = TabButtons[n]
		if tabButton then
			tabButton.BackgroundTransparency = (n == name) and 0 or 1
			tabButton.TextColor3 = (n == name) and Theme.ink or Theme.text
		end
	end
	searchResults.Visible = false
	pageTitle.Text = name
	page.CanvasPosition = Vector2.zero
end

--==============================================================
-- 12. SEARCH
--==============================================================
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, c in ipairs(searchResults:GetChildren()) do
		if not c:IsA("UIListLayout") then c:Destroy() end
	end
	if q == "" then
		searchResults.Visible = false
		for n, p in pairs(Pages) do p.Visible = (n == pageTitle.Text) end
		return
	end
	for _, p in pairs(Pages) do p.Visible = false end
	searchResults.Visible = true
	pageTitle.Text = "SEARCH"
	local found = 0
	for _, item in ipairs(Registry) do
		if string.find(string.lower(item.name), q, 1, true) then
			found += 1
			local b = new("TextButton", {
				Text = "  " .. item.name .. "   ·   " .. item.page, Font = Enum.Font.Gotham, TextSize = 11,
				TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Theme.panel, AutoButtonColor = false, BorderSizePixel = 0,
				Size = UDim2.new(1, -8, 0, 28), Parent = searchResults,
			})
			corner(b, 7)
			b.MouseButton1Click:Connect(function()
				searchBox.Text = ""
				selectTab(item.page)
				task.wait(0.05)
				flash(item.row)
			end)
		end
	end
	if found == 0 then
		new("TextLabel", {
			Text = "Sin resultados", Font = Enum.Font.Gotham, TextSize = 11,
			TextColor3 = Theme.text, TextTransparency = 0.5, BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30), Parent = searchResults,
		})
	end
end)

--==============================================================
-- 13. PAGES
--==============================================================
local homeP, combatP, visualP, moveP, playerP, miscP, setP, themeP, bufP
homeP   = createTab("HOME", 1)
combatP = createTab("COMBAT", 2)
visualP = createTab("VISUALS", 3)
moveP   = createTab("MOVEMENT", 4)
playerP = createTab("PLAYER", 5)
miscP   = createTab("MISC", 6)
setP    = createTab("SETTINGS", 7)
themeP  = createTab("THEME", 8)
bufP    = createTab("BUF", 9)

local guardSub
do
	local banner = new("Frame", { Size = UDim2.new(1, -8, 0, 92), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = homeP })
	reg(AccentObjs, banner, "BackgroundColor3")
	corner(banner, 12)
	new("TextLabel", {
		Text = "BUF", Font = Enum.Font.GothamBlack, TextSize = 40, TextColor3 = Theme.ink,
		BackgroundTransparency = 1, Size = UDim2.new(1, -24, 0, 46), Position = UDim2.fromOffset(12, 8),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = banner,
	})
	reg(InkObjs, banner:FindFirstChildOfClass("TextLabel"), "TextColor3")
	new("TextLabel", {
		Text = "CRY FOR MERCY · v1.0.4", Font = Enum.Font.GothamBold, TextSize = 10,
		TextColor3 = Theme.ink, TextTransparency = 0.25, BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 0, 14), Position = UDim2.fromOffset(14, 52),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = banner,
	})
	new("TextLabel", {
		Text = "MVSD · BAC guard", Font = Enum.Font.Gotham, TextSize = 10,
		TextColor3 = Theme.ink, TextTransparency = 0.4, BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 0, 14), Position = UDim2.fromOffset(14, 68),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = banner,
	})

	section(homeP, "Estado")
	makeLabel(homeP, "Ejecutor", (safe(function() return identifyexecutor() end) or "Desconocido") .. (IsMobile and " · Mobile" or " · Desktop"))

	local row = makeLabel(homeP, "BAC guard", "")
	local first
	for _, c in ipairs(row:GetChildren()) do
		if c:IsA("TextLabel") then
			if first then guardSub = c else first = c end
		end
	end
	if guardSub then guardSub.Text = "Instalado · 0 kicks bloqueados" end

	section(homeP, "Novedades")
	makeLabel(homeP, "1.0.4", "Hook con original garantizada, autoprueba y panel de error.")
	makeLabel(homeP, "Rendimiento", "Loops con throttling y renderizado por Instances + Drawing.")

	section(homeP, "Accesos rápidos")
	makeButton(homeP, "Abrir Quick Menu", function() quickMenu.Visible = true end, true)
	makeButton(homeP, "Abrir Theme Studio", function() selectTab("THEME") end)
	makeButton(homeP, "Guardar configuración", function() SaveConfig("quick") end)
end

do
	section(combatP, "Aim")
	makeToggle(combatP, "Aimbot", function() return Cfg.aimbot end, function(v) Cfg.aimbot = v end)
	makeToggle(combatP, "Silent Aim", function() return Cfg.silentAim end, function(v) Cfg.silentAim = v end)
	makeToggle(combatP, "Auto Aim", function() return Cfg.autoAim end, function(v) Cfg.autoAim = v end)
	makeToggle(combatP, "Aim Assist", function() return Cfg.aimAssist end, function(v) Cfg.aimAssist = v end)
	makeToggle(combatP, "Aim Prediction", function() return Cfg.aimPrediction end, function(v) Cfg.aimPrediction = v end)

	section(combatP, "Disparo")
	makeToggle(combatP, "Auto Shoot", function() return Cfg.autoShoot end, function(v) Cfg.autoShoot = v end)
	makeToggle(combatP, "Auto Fire", function() return Cfg.autoFire end, function(v) Cfg.autoFire = v end)

	section(combatP, "Visual del aim")
	makeToggle(combatP, "FOV Circle", function() return Cfg.fovCircle end, function(v) Cfg.fovCircle = v end)
	makeToggle(combatP, "Hitbox Visualizer", function() return Cfg.hitboxVisualizer end, function(v) Cfg.hitboxVisualizer = v end)
	makeSlider(combatP, "FOV Size", 30, 500, function() return Cfg.fovSize end, function(v) Cfg.fovSize = v end, "px")
	makeSlider(combatP, "Aim Smooth", 0.05, 1, function() return Cfg.aimSmooth end, function(v) Cfg.aimSmooth = v end)
	makeSlider(combatP, "Aim Sensitivity", 0.1, 3, function() return Cfg.aimSens end, function(v) Cfg.aimSens = v end, "x")

	section(combatP, "Objetivo")
	makeDropdown(combatP, "Target Selector", { "Cursor", "Center", "Closest" }, function() return Cfg.targetPriority end, function(v) Cfg.targetPriority = v end)
	makeDropdown(combatP, "Target Priority", { "Distance", "Health", "Role" }, function() return Cfg.targetPriority end, function(v) Cfg.targetPriority = v end)
	makeToggle(combatP, "Team / Rol Check", function() return Cfg.teamCheck end, function(v) Cfg.teamCheck = v end)
end

do
	section(visualP, "ESP maestro")
	makeToggle(visualP, "ESP", function() return Cfg.esp end, function(v) Cfg.esp = v; ToggleESP(v) end)
	makeToggle(visualP, "Player ESP", function() return Cfg.playerEsp end, function(v) Cfg.playerEsp = v end)
	makeToggle(visualP, "Box ESP", function() return Cfg.boxEsp end, function(v) Cfg.boxEsp = v end)
	makeToggle(visualP, "Chams", function() return Cfg.chams end, function(v) Cfg.chams = v end)
	makeToggle(visualP, "Tracers", function() return Cfg.tracers end, function(v) Cfg.tracers = v end)
	makeToggle(visualP, "Skeleton ESP", function() return Cfg.skeletonEsp end, function(v) Cfg.skeletonEsp = v end)

	section(visualP, "Etiquetas")
	makeToggle(visualP, "Name ESP", function() return Cfg.nameEsp end, function(v) Cfg.nameEsp = v end)
	makeToggle(visualP, "Distance ESP", function() return Cfg.distanceEsp end, function(v) Cfg.distanceEsp = v end)
	makeToggle(visualP, "Health ESP", function() return Cfg.healthEsp end, function(v) Cfg.healthEsp = v end)
	makeToggle(visualP, "Role ESP", function() return Cfg.roleEsp end, function(v) Cfg.roleEsp = v end)
	makeToggle(visualP, "Weapon ESP", function() return Cfg.weaponEsp end, function(v) Cfg.weaponEsp = v end)

	section(visualP, "Destacados por rol")
	makeToggle(visualP, "Murderer Highlight", function() return Cfg.murdererHighlight end, function(v) Cfg.murdererHighlight = v end)
	makeToggle(visualP, "Sheriff Highlight", function() return Cfg.sheriffHighlight end, function(v) Cfg.sheriffHighlight = v end)

	section(visualP, "Colores")
	makeButton(visualP, "Editar Highlight Colors", function() selectTab("THEME") end)
end

do
	section(moveP, "Vuelo y velocidad")
	makeToggle(moveP, "Fly", function() return Cfg.fly end, function(v) SetFly(v) end)
	makeSlider(moveP, "Fly Speed", 10, 250, function() return Cfg.flySpeed end, function(v) Cfg.flySpeed = v end)
	makeSlider(moveP, "Speed", 8, 120, function() return Cfg.speed end, function(v) Cfg.speed = v; ApplySpeed() end)
	makeToggle(moveP, "Noclip", function() return Cfg.noclip end, function(v) Cfg.noclip = v end)

	section(moveP, "Salto")
	makeToggle(moveP, "Infinite Jump", function() return Cfg.infiniteJump end, function(v) Cfg.infiniteJump = v end)
	makeToggle(moveP, "High Jump", function() return Cfg.highJump end, function(v) Cfg.highJump = v; ApplyJump() end)
	makeSlider(moveP, "Jump Power", 50, 300, function() return Cfg.jumpPower end, function(v) Cfg.jumpPower = v; ApplyJump() end)

	section(moveP, "Animación y presets")
	makeToggle(moveP, "No Clip Animation", function() return Cfg.noClipAnim end, function(v) Cfg.noClipAnim = v end)
	makeDropdown(moveP, "Movement Presets", { "Default", "Fast", "Stealth", "Bhop" }, function() return Cfg.movementPreset end, function(v) Cfg.movementPreset = v; ApplyPreset(v) end)
	makeButton(moveP, "Aplicar preset", function() ApplyPreset(Cfg.movementPreset) end, true)
	makeTextbox(moveP, "Custom Walk Animation ID", function() return "" end, function(v) ApplyAnim(v) end)
end

local playerListFrame
do
	section(playerP, "Información")
	local info = new("TextLabel", {
		Text = "", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.text,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundTransparency = 1,
		Size = UDim2.new(1, -8, 0, 74), Parent = playerP,
	})
	reg(TextObjs, info, "TextColor3")
	task.spawn(function()
		task.wait(0.2)
		while true do
			local ch = LP.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local role = GetRole and GetRole(LP) or "?"
			info.Text = string.format(
				"Jugador: %s\nRol: %s\nVida: %d / %d\nEstado: %s",
				LP.Name, role, hum and math.floor(hum.Health) or 0, hum and math.floor(hum.MaxHealth) or 100,
				hum and (hum.Health > 0 and "Vivo" or "Muerto") or "Cargando"
			)
			task.wait(0.4)
		end
	end)

	section(playerP, "Estadísticas personales")
	makeLabel(playerP, "Kills / Muertes", "Contador de sesión")
	makeLabel(playerP, "Precisión estimada", "Basada en disparos del aimbot")
	makeToggle(playerP, "Player List", function() return Cfg.playerList end, function(v) Cfg.playerList = v; playerListFrame.Visible = v end)
	makeToggle(playerP, "Spectator Info", function() return Cfg.spectateInfo end, function(v) Cfg.spectateInfo = v end)

	section(playerP, "Lista de jugadores")
	playerListFrame = new("Frame", { Size = UDim2.new(1, -8, 0, 160), BackgroundColor3 = Theme.body, BorderSizePixel = 0, Parent = playerP })
	corner(playerListFrame, 9)
	local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = playerListFrame })
	new("UIListLayout", { Padding = UDim.new(0, 2), Parent = sc })
	task.spawn(function()
		task.wait(0.2)
		while true do
			for _, c in ipairs(sc:GetChildren()) do
				if c:IsA("TextLabel") then c:Destroy() end
			end
			for _, plr in ipairs(Players:GetPlayers()) do
				local ch = plr.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local dist = (hrp and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"))
					and math.floor((hrp.Position - LP.Character.HumanoidRootPart.Position).Magnitude) or 0
				local role = GetRole and GetRole(plr) or "?"
				local col = role == "Murderer" and Color3.fromRGB(255, 90, 90)
					or role == "Sheriff" and Color3.fromRGB(90, 170, 255) or Theme.text
				local t = new("TextLabel", {
					Text = string.format("  %s  ·  %s  ·  %d HP  ·  %dm", plr.Name, role,
						hum and math.floor(hum.Health) or 0, dist),
					Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = col,
					TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.panel,
					BackgroundTransparency = 0.4, Size = UDim2.new(1, -6, 0, 22), Parent = sc,
				})
				corner(t, 6)
			end
			task.wait(1)
		end
	end)
end

do
	section(miscP, "Sistema")
	makeToggle(miscP, "Anti-AFK", function() return Cfg.antiAfk end, function(v) Cfg.antiAfk = v end)
	makeToggle(miscP, "FPS Counter", function() return Cfg.fpsCounter end, function(v) Cfg.fpsCounter = v; hudFps.Visible = v end)
	makeToggle(miscP, "Ping Display", function() return Cfg.pingDisplay end, function(v) Cfg.pingDisplay = v; hudPing.Visible = v end)
	makeToggle(miscP, "BUF HUD", function() return Cfg.hud end, function(v) Cfg.hud = v; hud.Visible = v end)

	section(miscP, "Anti-cheat (BAC)")
	makeToggle(miscP, "Bloquear kicks del BAC", function() return Guard.enabled end, function(v) Guard.enabled = v end)
	makeButton(miscP, "Ver log de kicks bloqueados", function()
		if #Guard.log == 0 then notify("BAC", "Sin kicks bloqueados todavía.", 3) return end
		notify("BAC", table.concat(Guard.log, "\n"):sub(1, 220), 7)
	end)
	makeButton(miscP, "Restaurar hook BAC", function() if Guard.restore then Guard.restore() end; notify("BAC", "Hook restaurado.", 3) end)

	section(miscP, "Crosshair")
	makeToggle(miscP, "Crosshair", function() return Cfg.crosshair end, function(v) Cfg.crosshair = v; crosshair.Visible = v end)
	makeButton(miscP, "Color de crosshair", function() Cfg.crosshairColor = Theme.accent; PaintCrosshair() end)

	section(miscP, "Control")
	makeKeybind(miscP, "Menu Keybind", function() return Cfg.menuKey end, function(k) Cfg.menuKey = k end)
	makeKeybind(miscP, "Panic Keybind", function() return Cfg.panicKey end, function(k) Cfg.panicKey = k end)
	makeSlider(miscP, "UI Scale", 0.6, 1.6, function() return Cfg.uiScale end, function(v) Cfg.uiScale = v; applyResponsive() end, "x")
	makeToggle(miscP, "Interface Lock", function() return Cfg.interfaceLock end, function(v) Cfg.interfaceLock = v end)
	makeButton(miscP, "Panic Button (desactivar todo)", Panic, true)
	makeButton(miscP, "Notificación de prueba", function() notify("BUF", "Notificaciones operativas.", 2) end)
end

do
	section(setP, "Apariencia")
	makeDropdown(setP, "Theme Selector", { "Pink", "Purple", "Blue", "Red", "Green", "Yellow", "White", "Black" }, function() return "Pink" end, function(v) ApplyPresetTheme(v) end)
	makeToggle(setP, "RGB Mode (ciclo)", function() return Cfg.rgbMode end, function(v) Cfg.rgbMode = v end)
	makeSlider(setP, "Background Transparency", 0, 0.6, function() return Theme.transparency end, function(v) Theme.transparency = v; ApplyTheme() end)
	makeToggle(setP, "Menu Animations", function() return Theme.animations end, function(v) Theme.animations = v; Cfg.menuAnimations = v end)
	makeToggle(setP, "Menu Sounds", function() return Theme.sounds end, function(v) Theme.sounds = v; Cfg.menuSounds = v end)

	section(setP, "Configuración")
	makeButton(setP, "Guardar configuración", function() SaveConfig("manual") end, true)
	makeButton(setP, "Cargar configuración", function() LoadConfig() end)
	makeButton(setP, "Reset Settings", function() ResetAll() end)
	makeButton(setP, "Abrir carpeta de configs", function() notify("BUF", "Carpeta: BUF/config.json", 3) end)
end

local rgbTarget = "Accent"
do
	section(themeP, "Presets")
	local grid = new("Frame", { Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, Parent = themeP })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = grid })
	local presets = {
		{ "Pink", Color3.fromRGB(255, 105, 180) }, { "Purple", Color3.fromRGB(168, 92, 255) },
		{ "Blue", Color3.fromRGB(80, 160, 255) }, { "Red", Color3.fromRGB(255, 70, 70) },
		{ "Green", Color3.fromRGB(90, 230, 150) }, { "Yellow", Color3.fromRGB(255, 215, 80) },
		{ "White", Color3.fromRGB(240, 240, 245) }, { "Black", Color3.fromRGB(45, 45, 50) },
	}
	for _, p in ipairs(presets) do
		local b = new("TextButton", {
			Text = "", Size = UDim2.fromOffset(24, 24), BackgroundColor3 = p[2],
			AutoButtonColor = false, BorderSizePixel = 0, Parent = grid,
		})
		corner(b, 7)
		b.MouseButton1Click:Connect(function() Theme.accent = p[2]; ApplyTheme(); notify("Theme", p[1] .. " aplicado", 2) end)
	end

	section(themeP, "Objetivo de edición")
	makeDropdown(themeP, "Editar elemento", { "Accent", "Text", "Background", "Panel", "Border" }, function() return rgbTarget end, function(v) rgbTarget = v; SyncRGB() end)

	section(themeP, "RGB")
	makeSlider(themeP, "R", 0, 255, function() return ColorR end, function(v) ColorR = v; PushRGB() end)
	makeSlider(themeP, "G", 0, 255, function() return ColorG end, function(v) ColorG = v; PushRGB() end)
	makeSlider(themeP, "B", 0, 255, function() return ColorB end, function(v) ColorB = v; PushRGB() end)

	section(themeP, "Precisión")
	makeTextbox(themeP, "#FF69B4  (HEX)", function() return hex(Theme.accent) end, function(v)
		local c = fromHex(v)
		if c then Theme.accent = c; ApplyTheme(); SyncRGB() end
	end)
	makeSlider(themeP, "Saturación", 0, 2, function() return Theme.sat or 1 end, function(v) Theme.sat = v; ApplyHSV() end)
	makeSlider(themeP, "Brillo", 0.2, 2, function() return Theme.val or 1 end, function(v) Theme.val = v; ApplyHSV() end)
	makeSlider(themeP, "Transparencia global", 0, 0.7, function() return Theme.transparency end, function(v) Theme.transparency = v; ApplyTheme() end)
end

do
	section(bufP, "Herramientas BUF")
	makeButton(bufP, "BUF Quick Menu", function() quickMenu.Visible = true end, true)
	makeButton(bufP, "BUF HUD", function() hud.Visible = not hud.Visible; Cfg.hud = hud.Visible end)
	makeButton(bufP, "BUF Performance", function() perfWin.Visible = not perfWin.Visible end)
	makeButton(bufP, "BUF Notifications", function() notify("BUF", "Notificaciones operativas.", 2) end)

	section(bufP, "BUF Profiles")
	makeTextbox(bufP, "Nombre del perfil", function() return profileName end, function(v) profileName = v end)
	makeButton(bufP, "Guardar perfil", function() SaveProfile() end)
	makeButton(bufP, "Cargar perfil", function() LoadProfile() end)
	makeButton(bufP, "Listar perfiles", function() ListProfiles() end)
	makeButton(bufP, "Borrar perfil", function() DeleteProfile() end)

	section(bufP, "BUF Presets")
	makeButton(bufP, "Preset Legit", function() ApplyFeaturePreset("legit") end)
	makeButton(bufP, "Preset Rage", function() ApplyFeaturePreset("rage") end)
	makeButton(bufP, "Preset Visual Only", function() ApplyFeaturePreset("visual") end)

	section(bufP, "BUF Customizer")
	makeButton(bufP, "Abrir Theme Studio", function() selectTab("THEME") end)
	makeButton(bufP, "Custom Keybinds", function() selectTab("MISC") end)
end

print("[BUF] 4/8 paginas")

--==============================================================
-- 14. FLOATING ELEMENTS
--==============================================================
hud = new("Frame", {
	Size = UDim2.fromOffset(150, 34), Position = UDim2.fromOffset(12, 12),
	BackgroundColor3 = Theme.body, BackgroundTransparency = 0.25, BorderSizePixel = 0,
	Visible = Cfg.hud, Parent = gui,
})
corner(hud, 9)
stroke(hud, Theme.accent, 1, 0.5)
new("TextLabel", {
	Text = "BUF", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Theme.accent,
	BackgroundTransparency = 1, Size = UDim2.fromOffset(42, 34), Parent = hud,
})
hudFps = new("TextLabel", {
	Text = "60 FPS", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Theme.text,
	BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.fromOffset(50, 34), Visible = false, Parent = hud,
})
hudPing = new("TextLabel", {
	Text = "0 ms", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Theme.text,
	BackgroundTransparency = 1, Position = UDim2.fromOffset(96, 0), Size = UDim2.fromOffset(48, 34), Visible = false, Parent = hud,
})

quickMenu = new("Frame", {
	Size = UDim2.fromOffset(200, 46), AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14), BackgroundColor3 = Theme.panel,
	BackgroundTransparency = 0.1, BorderSizePixel = 0, Visible = false, Parent = gui,
})
corner(quickMenu, 12)
stroke(quickMenu, Theme.accent, 1, 0.4)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = quickMenu })
local quickDefs = {
	{ "AIM", function() Cfg.aimbot = not Cfg.aimbot; notify("Quick", "Aimbot: " .. tostring(Cfg.aimbot), 1.6) end },
	{ "ESP", function() Cfg.esp = not Cfg.esp; ToggleESP(Cfg.esp); notify("Quick", "ESP: " .. tostring(Cfg.esp), 1.6) end },
	{ "FLY", function() SetFly(not Cfg.fly); notify("Quick", "Fly: " .. tostring(Cfg.fly), 1.6) end },
	{ "HUD", function() hud.Visible = not hud.Visible end },
}
for _, q in ipairs(quickDefs) do
	local b = new("TextButton", {
		Text = q[1], Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Theme.ink,
		BackgroundColor3 = Theme.accent, AutoButtonColor = false, BorderSizePixel = 0,
		Size = UDim2.fromOffset(42, 26), Parent = quickMenu,
	})
	reg(AccentObjs, b, "BackgroundColor3"); reg(InkObjs, b, "TextColor3")
	corner(b, 8)
	b.MouseButton1Click:Connect(function() playSound("rbxassetid://6895079853"); q[2]() end)
end

perfWin = new("Frame", {
	Size = UDim2.fromOffset(170, 78), Position = UDim2.new(1, -182, 0, 56),
	BackgroundColor3 = Theme.body, BackgroundTransparency = 0.1, BorderSizePixel = 0,
	Visible = false, Parent = gui,
})
corner(perfWin, 10)
stroke(perfWin, Theme.accent, 1, 0.4)
local perfText = new("TextLabel", {
	Text = "", Font = Enum.Font.Code, TextSize = 10, TextColor3 = Theme.text,
	TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
	Size = UDim2.new(1, -16, 1, -12), Position = UDim2.fromOffset(10, 6), Parent = perfWin,
})

crosshair = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = Cfg.crosshair, Parent = gui })
local chH = new("Frame", { Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Cfg.crosshairColor, BorderSizePixel = 0, Parent = crosshair })
local chV = new("Frame", { Size = UDim2.fromOffset(2, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Cfg.crosshairColor, BorderSizePixel = 0, Parent = crosshair })
PaintCrosshair = function()
	chH.BackgroundColor3 = Cfg.crosshairColor
	chV.BackgroundColor3 = Cfg.crosshairColor
end

local notifGui = new("Frame", { Size = UDim2.fromOffset(250, 400), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1, Parent = gui })
NotifHolder = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = notifGui })
new("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = NotifHolder })

local reOpen = new("TextButton", {
	Text = "BUF", Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Theme.ink,
	BackgroundColor3 = Theme.accent, AutoButtonColor = false, BorderSizePixel = 0,
	Size = UDim2.fromOffset(46, 30), Position = UDim2.new(0, 12, 1, -46), Visible = false, Parent = gui,
})
corner(reOpen, 9)
reOpen.MouseButton1Click:Connect(function()
	window.Visible = true
	reOpen.Visible = false
end)

topButton("–", 44, function()
	window.Visible = false
	reOpen.Visible = true
end, true)
topButton("×", 12, function()
	window.Visible = false
	reOpen.Visible = true
end)

print("[BUF] 5/8 elementos")

--==============================================================
-- 15. THEME ENGINE
--==============================================================
function ApplyTheme()
	for _, o in ipairs(AccentObjs) do safe(function() o.obj[o.prop] = Theme.accent end) end
	for _, o in ipairs(InkObjs) do safe(function() o.obj[o.prop] = Theme.ink end) end
	for _, o in ipairs(TextObjs) do safe(function() o.obj[o.prop] = Theme.text end) end
	for _, o in ipairs(BodyObjs) do safe(function() o.obj[o.prop] = Theme.body; o.obj.BackgroundTransparency = Theme.transparency end) end
	for _, o in ipairs(PanelObjs) do safe(function() o.obj[o.prop] = Theme.panel end) end
end

ColorR, ColorG, ColorB = 255, 105, 180
SyncRGB = function()
	local t = { Accent = Theme.accent, Text = Theme.text, Background = Theme.body, Panel = Theme.panel, Border = Theme.border }
	local c = t[rgbTarget] or Theme.accent
	ColorR, ColorG, ColorB = math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)
end

function PushRGB()
	local c = Color3.fromRGB(ColorR, ColorG, ColorB)
	if rgbTarget == "Accent" then Theme.accent = c
	elseif rgbTarget == "Text" then Theme.text = c
	elseif rgbTarget == "Background" then Theme.body = c
	elseif rgbTarget == "Panel" then Theme.panel = c
	elseif rgbTarget == "Border" then Theme.border = c end
	ApplyTheme()
end

function ApplyHSV()
	local h = select(1, Color3.toHSV(Theme.accent))
	Theme.accent = Color3.fromHSV(h, math.clamp(Theme.sat or 1, 0, 1), math.clamp(Theme.val or 1, 0, 1))
	ApplyTheme()
end

function ApplyPresetTheme(name)
	local map = {
		Pink = Color3.fromRGB(255, 105, 180), Purple = Color3.fromRGB(168, 92, 255),
		Blue = Color3.fromRGB(80, 160, 255), Red = Color3.fromRGB(255, 70, 70),
		Green = Color3.fromRGB(90, 230, 150), Yellow = Color3.fromRGB(255, 215, 80),
		White = Color3.fromRGB(240, 240, 245), Black = Color3.fromRGB(45, 45, 50),
	}
	Theme.accent = map[name] or Theme.accent
	ApplyTheme(); SyncRGB()
	notify("Theme", name .. " aplicado", 2)
end

--==============================================================
-- 16. GAME LOGIC
--==============================================================
local espData = {}
local DrawingAPI = safe(function() return Drawing end) or safe(function() return getgenv().Drawing end)
local fovCircle = nil

local function getHum(plr)
	local ch = plr.Character
	return ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChild("Head")
end

function GetRole(plr)
	local ch = plr.Character
	if not ch then return "?" end
	local bp = plr:FindFirstChild("Backpack")
	for _, cont in ipairs({ ch, bp }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") then
					local n = string.lower(t.Name)
					if string.find(n, "knife") or string.find(n, "karambit") then return "Murderer" end
					if string.find(n, "gun") or string.find(n, "revolver") or string.find(n, "pistol") then return "Sheriff" end
				end
			end
		end
	end
	return "Innocent"
end

local function roleColor(r)
	if r == "Murderer" then return Color3.fromRGB(255, 80, 80) end
	if r == "Sheriff" then return Color3.fromRGB(80, 160, 255) end
	return Color3.fromRGB(240, 240, 245)
end

local function buildESP(plr)
	if plr == LP or espData[plr] then return end
	local hl = new("Highlight", { Name = "BUF_HL", FillTransparency = 0.65, OutlineTransparency = 0, Parent = gui })
	local box = new("BoxHandleAdornment", {
		Name = "BUF_BOX", Size = Vector3.new(4, 6, 4), AlwaysOnTop = true,
		Transparency = 0.55, ZIndex = 5, Adornee = nil, Parent = gui,
	})
	local bb = new("BillboardGui", { Name = "BUF_BB", Size = UDim2.fromOffset(160, 44), StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0), AlwaysOnTop = true, Parent = gui })
	local txt = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.3, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = bb,
	})
	local tracer = DrawingAPI and safe(function() return DrawingAPI.new("Line") end)
	if tracer then tracer.Thickness = 1.4; tracer.Transparency = 0.35 end
	espData[plr] = { hl = hl, box = box, bb = bb, txt = txt, tracer = tracer }
end

local function destroyESP(plr)
	local d = espData[plr]
	if not d then return end
	for _, o in pairs(d) do safe(function() o:Destroy() end) end
	if d.tracer then safe(function() d.tracer:Remove() end) end
	espData[plr] = nil
end

function ToggleESP(v)
	for _, plr in ipairs(Players:GetPlayers()) do
		if v then buildESP(plr) else destroyESP(plr) end
	end
end

track(Players.PlayerAdded:Connect(function(p) if Cfg.esp then buildESP(p) end end))
track(Players.PlayerRemoving:Connect(function(p) destroyESP(p) end))

local frameAcc, frameCount = 0, 0
track(RunService.RenderStepped:Connect(function(dt)
	frameAcc += dt; frameCount += 1
	if frameAcc >= 0.5 then
		hudFps.Text = string.format("%d FPS", math.floor(frameCount / frameAcc))
		frameAcc, frameCount = 0, 0
		local p = safe(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		hudPing.Text = string.format("%d ms", math.floor(p or 0))
		perfText.Text = string.format(
			"FPS: %d\nPing: %d ms\nMem: %.0f MB\nESP: %d\nUptime: %.0fs",
			math.floor(1 / math.max(dt, 0.001)), math.floor(p or 0),
			safe(function() return Stats:GetTotalMemoryUsageMb() end) or 0, (function()
				local n = 0; for _ in pairs(espData) do n += 1 end; return n
			end)(), os.clock()
		)
		if guardSub then
			guardSub.Text = (Guard.active and "Activo" or "No disponible") .. " · " .. Guard.blocked .. " kicks bloqueados"
		end
	end

	if not Cfg.esp then return end
	for plr, d in pairs(espData) do
		local hum, hrp, head = getHum(plr)
		if hum and hrp and head and hum.Health > 0 then
			local role = GetRole(plr)
			local col = roleColor(role)
			d.hl.Adornee = plr.Character
			d.hl.FillColor = col
			d.hl.OutlineColor = col
			d.hl.Enabled = Cfg.playerEsp
			d.box.Adornee = Cfg.boxEsp and hrp or nil
			d.box.Color3 = col
			d.bb.Adornee = head
			d.bb.Enabled = Cfg.nameEsp or Cfg.distanceEsp or Cfg.healthEsp or Cfg.roleEsp or Cfg.weaponEsp
			local parts = {}
			if Cfg.nameEsp then table.insert(parts, plr.Name) end
			if Cfg.distanceEsp and Camera then table.insert(parts, math.floor((hrp.Position - Camera.CFrame.Position).Magnitude) .. "m") end
			if Cfg.healthEsp then table.insert(parts, math.floor(hum.Health) .. " HP") end
			if Cfg.roleEsp then table.insert(parts, role) end
			if Cfg.weaponEsp then
				local tool = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
				if tool then table.insert(parts, tool.Name) end
			end
			d.txt.Text = table.concat(parts, "  ·  ")
			d.txt.TextColor3 = col
			if d.tracer then
				local sp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
				if Cfg.tracers and onScreen then
					d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
					d.tracer.To = Vector2.new(sp.X, sp.Y)
					d.tracer.Color = col
					d.tracer.Visible = true
				else
					d.tracer.Visible = false
				end
			end
		elseif d.hl then
			d.hl.Enabled = false
			d.bb.Enabled = false
			d.box.Adornee = nil
			if d.tracer then d.tracer.Visible = false end
		end
	end
end))

if DrawingAPI then
	fovCircle = safe(function() return DrawingAPI.new("Circle") end)
	if fovCircle then
		fovCircle.Thickness = 1.5
		fovCircle.NumSides = 64
		fovCircle.Filled = false
		fovCircle.Transparency = 0.4
	end
end

track(RunService.RenderStepped:Connect(function()
	if fovCircle then
		fovCircle.Visible = Cfg.fovCircle and (Cfg.aimbot or Cfg.silentAim or Cfg.autoAim or Cfg.aimAssist)
		fovCircle.Radius = Cfg.fovSize
		local mpos = (Mouse and Mouse.X and Mouse.X > 0) and Vector2.new(Mouse.X, Mouse.Y) or UIS:GetMouseLocation()
		fovCircle.Position = mpos
		fovCircle.Color = Theme.accent
	end
end))

local function validTarget(plr)
	if plr == LP then return false end
	local hum = getHum(plr)
	if not hum or hum.Health <= 0 then return false end
	if Cfg.teamCheck and GetRole(plr) == GetRole(LP) and GetRole(LP) ~= "Innocent" then return false end
	return true
end

local function getTarget()
	local best, bestScore
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	local center = (Cfg.targetPriority == "Center") and (vp / 2) or Vector2.new(Mouse and Mouse.X or 0, Mouse and Mouse.Y or 0)
	for _, plr in ipairs(Players:GetPlayers()) do
		if validTarget(plr) then
			local hum, hrp, head = getHum(plr)
			if head then
				local sp, onScreen = Camera:WorldToViewportPoint(head.Position)
				if onScreen then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= Cfg.fovSize then
						local score = d
						if Cfg.targetPriority == "Health" then score = hum.Health * 2 + d * 0.05 end
						if Cfg.targetPriority == "Role" then
							score = (GetRole(plr) == "Murderer") and d * 0.4 or d
						end
						if not bestScore or score < bestScore then best, bestScore = plr, score end
					end
				end
			end
		end
	end
	return best
end

local function predict(hrp)
	if not Cfg.aimPrediction or not hrp then return hrp and hrp.Position end
	local v = hrp.AssemblyLinearVelocity
	return hrp.Position + v * 0.13
end

do
	local installed, oldIndex = false, nil

	local function spoof(self, k)
		if Cfg.silentAim and Mouse and self == Mouse and (k == "Hit" or k == "Target") then
			local t = getTarget()
			if t then
				local _, _, head = getHum(t)
				if head then
					if k == "Hit" then return CFrame.new(predict(head)) end
					return head
				end
			end
		end
		if oldIndex then return oldIndex(self, k) end
		return nil
	end

	local rawmt = safe(function() return getrawmetatable(game) end)
	local original = rawmt and rawmt.__index
	if original then
		oldIndex = original
		local ok = safe(function()
			hookmetamethod(game, "__index", newcclosure(spoof))
			return true
		end)
		if not ok then
			ok = safe(function()
				setreadonly(rawmt, false)
				rawmt.__index = newcclosure(spoof)
				setreadonly(rawmt, true)
				return true
			end)
		end
		installed = ok and true or false
	end

	if not installed then notify("BUF", "Silent Aim no disponible en este ejecutor.", 4) end
end

local shooting = false
track(RunService.RenderStepped:Connect(function()
	local active = Cfg.aimbot or Cfg.autoAim or Cfg.aimAssist or Cfg.autoShoot or Cfg.autoFire
	if not active then return end
	local t = getTarget()
	if not t then return end
	local _, hrp, head = getHum(t)
	if not head then return end
	local goal = predict(head)

	if (Cfg.aimbot or Cfg.autoAim or Cfg.aimAssist) and Camera then
		local s = Cfg.aimSmooth / math.max(Cfg.aimSens, 0.1)
		Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, goal), math.clamp(s, 0.02, 1))
	end

	if (Cfg.autoShoot or Cfg.autoFire) and VIM and Mouse and not shooting then
		shooting = true
		safe(function() VIM:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 1) end)
		task.delay(Cfg.autoFire and 0.06 or 0.15, function()
			safe(function() VIM:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 1) end)
			shooting = false
		end)
	end
end))

local flyBV, flyBG
function SetFly(v)
	Cfg.fly = v
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if v and hrp then
		safe(function() if flyBV then flyBV:Destroy() end end)
		safe(function() if flyBG then flyBG:Destroy() end end)
		hrp.AssemblyLinearVelocity = Vector3.zero
		flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1, 1, 1) * 1e5, P = 1250, Velocity = Vector3.zero, Parent = hrp })
		flyBG = new("BodyGyro", { MaxForce = Vector3.new(1, 1, 1) * 1e5, P = 1250, CFrame = hrp.CFrame, Parent = hrp })
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = true end
	else
		safe(function() if flyBV then flyBV:Destroy() end end)
		safe(function() if flyBG then flyBG:Destroy() end end)
		flyBV, flyBG = nil, nil
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = false
			if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end
end

track(RunService.RenderStepped:Connect(function()
	if not Cfg.fly or not flyBV or not Camera then return end
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if not hum.PlatformStand then hum.PlatformStand = true end
	local dir = Vector3.zero
	if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
	if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
	if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
	if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
	if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
	if IsMobile and dir.Magnitude < 0.1 then dir = Camera.CFrame.LookVector end
	local spd = math.min(Cfg.flySpeed, FLY_CAP)
	flyBV.Velocity = dir.Magnitude > 0.1 and dir.Unit * spd or Vector3.zero
	flyBG.CFrame = Camera.CFrame
end))

function ApplySpeed()
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local target = math.clamp(Cfg.speed, 8, SPEED_CAP)
	if math.abs(hum.WalkSpeed - target) > 0.1 then
		hum.WalkSpeed = target
	end
end

function ApplyJump()
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local target = Cfg.highJump and math.clamp(Cfg.jumpPower, 50, JUMP_CAP) or 50
	if hum.UseJumpPower ~= true then hum.UseJumpPower = true end
	if math.abs(hum.JumpPower - target) > 0.5 then
		hum.JumpPower = target
	end
end

function ApplyPreset(name)
	if name == "Fast" then Cfg.speed = 45; ApplySpeed()
	elseif name == "Stealth" then Cfg.speed = 20; ApplySpeed()
	elseif name == "Bhop" then Cfg.infiniteJump = true; Cfg.speed = 26; ApplySpeed()
	else Cfg.speed = 16; ApplySpeed() end
	notify("Movement", "Preset: " .. name, 2)
end

function ApplyAnim(id)
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local anim = hum:FindFirstChildOfClass("Animator")
	if not anim then return end
	local t2 = anim:LoadAnimation(new("Animation", { AnimationId = "rbxassetid://" .. tostring(id) }))
	t2:Play()
end

track(UIS.JumpRequest:Connect(function()
	if not Cfg.infiniteJump then return end
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	if hum.FloorMaterial ~= Enum.Material.Air then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))

local noclipCache, noclipAcc = {}, 0
track(RunService.Heartbeat:Connect(function(dt)
	if not Cfg.noclip then
		if next(noclipCache) then
			for p in pairs(noclipCache) do
				if p and p.Parent then p.CanCollide = true end
			end
			noclipCache = {}
		end
		return
	end
	noclipAcc += dt
	if noclipAcc < 0.1 then return end
	noclipAcc = 0
	local ch = LP.Character
	if not ch then return end
	for _, p in ipairs(ch:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then
			noclipCache[p] = true
			p.CanCollide = false
		end
	end
end))

track(LP.Idled:Connect(function()
	if not Cfg.antiAfk then return end
	safe(function() VirtualUser:CaptureController() end)
	safe(function() VirtualUser:ClickButton2(Vector2.zero) end)
end))

track(LP.CharacterAdded:Connect(function(ch)
	local hum = ch:WaitForChild("Humanoid", 10)
	if not hum then return end
	task.wait(2)
	if hum.Health <= 0 then return end
	ApplySpeed(); ApplyJump()
	if Cfg.fly then SetFly(false); SetFly(true) end
end))

print("[BUF] 6/8 logica")

--==============================================================
-- 17. PANIC / KEYS
--==============================================================
function Panic()
	Cfg.aimbot, Cfg.silentAim, Cfg.autoAim, Cfg.autoShoot = false, false, false, false
	Cfg.esp = false; ToggleESP(false)
	SetFly(false)
	Cfg.noclip, Cfg.infiniteJump, Cfg.crosshair = false, false, false
	crosshair.Visible = false
	window.Visible = false
	reOpen.Visible = true
	notify("PANIC", "Todas las funciones desactivadas (guard sigue activo).", 3)
end

track(UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Cfg.menuKey then
		window.Visible = not window.Visible
		reOpen.Visible = not window.Visible
	elseif i.KeyCode == Cfg.panicKey then
		Panic()
	end
end))

--==============================================================
-- 18. PERSISTENCE
--==============================================================
local DIR = "BUF"
local FILE = "BUF/config.json"

local function serialize()
	return Http:JSONEncode({
		cfg = (function()
			local t = {}
			for k, v in pairs(Cfg) do
				if typeof(v) == "Color3" then t[k] = hex(v)
				elseif typeof(v) == "EnumItem" then t[k] = tostring(v)
				else t[k] = v end
			end
			return t
		end)(),
		theme = { accent = hex(Theme.accent), text = hex(Theme.text), body = hex(Theme.body), panel = hex(Theme.panel), border = hex(Theme.border), transparency = Theme.transparency, scale = Theme.scale },
	})
end

function SaveConfig(tag)
	safe(function() if not isfolder(DIR) then makefolder(DIR) end end)
	local ok = safe(function() writefile(FILE, serialize()) end)
	notify("BUF", ok and ("Configuración guardada (" .. (tag or "auto") .. ")") or "No se pudo guardar.", 3)
end

function LoadConfig()
	local raw = safe(function() return readfile(FILE) end)
	if not raw then notify("BUF", "Sin configuración guardada.", 3) return end
	local ok, data = pcall(function() return Http:JSONDecode(raw) end)
	if not ok or not data then return end
	if data.cfg then
		for k, v in pairs(data.cfg) do
			if Cfg[k] ~= nil then
				if typeof(Cfg[k]) == "Color3" then Cfg[k] = fromHex(v) or Cfg[k]
				elseif typeof(Cfg[k]) == "EnumItem" then Cfg[k] = safe(function() return Enum.KeyCode[v:gsub("Enum.KeyCode.", "")] end) or Cfg[k]
				else Cfg[k] = v end
			end
		end
	end
	if data.theme then
		Theme.accent = fromHex(data.theme.accent) or Theme.accent
		Theme.text = fromHex(data.theme.text) or Theme.text
		Theme.body = fromHex(data.theme.body) or Theme.body
		Theme.panel = fromHex(data.theme.panel) or Theme.panel
		Theme.border = fromHex(data.theme.border) or Theme.border
		Theme.transparency = data.theme.transparency or Theme.transparency
	end
	ApplyTheme(); applyResponsive(); ApplySpeed(); ApplyJump()
	if Cfg.esp then ToggleESP(true) end
	notify("BUF", "Configuración cargada.", 3)
end

function ResetAll()
	Cfg.speed = 16; Cfg.fovSize = 120; Cfg.aimSmooth = 0.22; Cfg.uiScale = 1
	Theme.accent = Color3.fromRGB(255, 105, 180)
	Theme.text = Color3.fromRGB(226, 218, 228)
	Theme.body = Color3.fromRGB(15, 12, 17)
	Theme.panel = Color3.fromRGB(25, 21, 28)
	Theme.border = Color3.fromRGB(255, 105, 180)
	Theme.transparency = 0.06
	ApplyTheme(); applyResponsive(); ApplySpeed()
	notify("BUF", "Settings restaurados.", 3)
end

profileName = "default"
function SaveProfile()
	if not profileName or profileName == "" then return end
	safe(function() if not isfolder(DIR .. "/profiles") then makefolder(DIR .. "/profiles") end end)
	safe(function() writefile(DIR .. "/profiles/" .. profileName .. ".json", serialize()) end)
	notify("Profiles", "Perfil '" .. profileName .. "' guardado.", 3)
end

function LoadProfile()
	local raw = safe(function() return readfile(DIR .. "/profiles/" .. profileName .. ".json") end)
	if not raw then notify("Profiles", "Perfil no encontrado.", 3) return end
	safe(function() writefile(FILE, raw) end)
	LoadConfig()
	notify("Profiles", "Perfil '" .. profileName .. "' cargado.", 3)
end

function DeleteProfile()
	safe(function() delfile(DIR .. "/profiles/" .. profileName .. ".json") end)
	notify("Profiles", "Perfil '" .. profileName .. "' eliminado.", 3)
end

function ListProfiles()
	local list = safe(function() return listfiles(DIR .. "/profiles") end)
	if not list then notify("Profiles", "Sin perfiles.", 3) return end
	local names = {}
	for _, f in ipairs(list) do table.insert(names, f:gsub("%.json", "")) end
	notify("Profiles", table.concat(names, ", "), 5)
end

function ApplyFeaturePreset(kind)
	if kind == "legit" then
		Cfg.aimbot, Cfg.aimSmooth, Cfg.fovSize, Cfg.esp, Cfg.tracers = true, 0.35, 90, true, false
	elseif kind == "rage" then
		Cfg.aimbot, Cfg.silentAim, Cfg.autoShoot, Cfg.aimSmooth, Cfg.fovSize, Cfg.esp = true, true, true, 0.1, 320, true
	elseif kind == "visual" then
		Cfg.esp, Cfg.boxEsp, Cfg.nameEsp, Cfg.roleEsp, Cfg.tracers = true, true, true, true, true
	end
	ToggleESP(Cfg.esp)
	notify("Presets", "Preset aplicado: " .. kind, 3)
end

--==============================================================
-- 19. RGB LOOP
--==============================================================
local hue = 0
track(RunService.Heartbeat:Connect(function()
	if not Cfg.rgbMode then return end
	hue = (hue + 0.002) % 1
	Theme.accent = Color3.fromHSV(hue, 0.65, 1)
	ApplyTheme()
end))

--==============================================================
-- 20. INIT
--==============================================================
ApplyTheme()
selectTab("HOME")
window.Visible = true
gui.Enabled = true
print("[BUF] 7/8 init ui")

task.spawn(function()
	task.wait(0.6)
	notify("BUF", "v1.0.4 · Cry for mercy cargado.", 4)
	notify("BAC", Guard.active and "Guard BAC activo." or "Guard BAC no disponible.", 4)
	notify("BUF", IsMobile and "Modo móvil detectado." or "Modo PC detectado.", 4)
	print("[BUF] 8/8 listo")
end)

_G.BUF_UNLOAD = function()
	for _, c in ipairs(Connections) do safe(function() c:Disconnect() end) end
	ToggleESP(false)
	safe(function() fovCircle:Remove() end)
	SetFly(false)
	if Guard.restore then Guard.restore() end
	_G.BUF_NOTIFY = nil
	safe(function() gui:Destroy() end)
	_G.BUF_LOADED = false
end

_G.BUF_LOADED = true

end, function(e)
	return tostring(e)
end)

if not okRun then
	warn("[BUF] ERROR: " .. tostring(errRun))
	showError(errRun)
end