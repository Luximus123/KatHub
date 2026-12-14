-- KatHub - load with: loadstring(game:HttpGet("<raw github url>"))()
if (function(): boolean
	local ok, g = pcall(function() return (getfenv() :: any).getgenv() end)
	if not ok or type(g) ~= "table" then return false end
	local now = os.clock()
	if type(g.KatHubLoadingAt) == "number" and now - g.KatHubLoadingAt < 10 and now >= g.KatHubLoadingAt then
		return true
	end
	g.KatHubLoadingAt = now
	return false
end)() then return end
if not (function(): boolean
	local KEYS_URL = "https://raw.githubusercontent.com/Luximus123/KatHub/refs/heads/main/keys.json"
	local KEY_PATH = "DagonHub/key.txt"
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local function sha256(msg: string): string
		local band, bor, bxor, bnot, rrotate, rshift, lshift =
			bit32.band, bit32.bor, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift, bit32.lshift
		local k = {
			0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
			0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
			0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
			0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
			0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
			0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
			0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
			0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
		}
		local h = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
		local len = #msg
		msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64)
		local bits = len * 8
		for i = 7, 0, -1 do
			msg = msg .. string.char(math.floor(bits / 2 ^ (8 * i)) % 256)
		end
		local w = {}
		for chunk = 1, #msg, 64 do
			for i = 0, 15 do
				local a, b, c, d = string.byte(msg, chunk + i * 4, chunk + i * 4 + 3)
				w[i] = bor(lshift(a, 24), lshift(b, 16), lshift(c, 8), d)
			end
			for i = 16, 63 do
				local s0 = bxor(rrotate(w[i - 15], 7), rrotate(w[i - 15], 18), rshift(w[i - 15], 3))
				local s1 = bxor(rrotate(w[i - 2], 17), rrotate(w[i - 2], 19), rshift(w[i - 2], 10))
				w[i] = band(w[i - 16] + s0 + w[i - 7] + s1, 0xffffffff)
			end
			local a, b, c, d, e, f, g, hh = h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8]
			for i = 0, 63 do
				local S1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
				local ch = bxor(band(e, f), band(bnot(e), g))
				local t1 = band(hh + S1 + ch + k[i + 1] + w[i], 0xffffffff)
				local S0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
				local maj = bxor(band(a, b), band(a, c), band(b, c))
				local t2 = band(S0 + maj, 0xffffffff)
				hh, g, f, e, d, c, b, a = g, f, e, band(d + t1, 0xffffffff), c, b, a, band(t1 + t2, 0xffffffff)
			end
			h[1] = band(h[1] + a, 0xffffffff); h[2] = band(h[2] + b, 0xffffffff)
			h[3] = band(h[3] + c, 0xffffffff); h[4] = band(h[4] + d, 0xffffffff)
			h[5] = band(h[5] + e, 0xffffffff); h[6] = band(h[6] + f, 0xffffffff)
			h[7] = band(h[7] + g, 0xffffffff); h[8] = band(h[8] + hh, 0xffffffff)
		end
		local out = {}
		for i = 1, 8 do out[i] = string.format("%08x", h[i]) end
		return table.concat(out)
	end
	local function myHwid(): string
		local ok, id = pcall(function()
			if type(env.gethwid) == "function" then return env.gethwid() end
			return game:GetService("RbxAnalyticsService"):GetClientId()
		end)
		return ok and tostring(id) or "unknown"
	end
	local function check(key: string): (boolean, string)
		key = string.gsub(key or "", "%s", "")
		if key == "" then return false, "Enter a key" end
		local ok, body = pcall(function() return game:HttpGet(KEYS_URL .. "?t=" .. tostring(os.time())) end)
		if not ok or type(body) ~= "string" then return false, "Couldn't reach the key server" end
		local okJson, data = pcall(function() return Http:JSONDecode(body) end)
		if not okJson or type(data) ~= "table" or type(data.keys) ~= "table" then
			return false, "Key list is broken - tell the owner"
		end
		local hash = sha256(key)
		for _, entry in data.keys do
			if type(entry) == "table" and entry.hash == hash then
				local expires = tonumber(entry.expires) or 0
				if expires > 0 and os.time() > expires then return false, "This key has expired" end
				local lock = tostring(entry.hwid or "")
				if lock ~= "" and lock ~= myHwid() then return false, "This key is locked to another PC" end
				return true, tostring(entry.note or "valid")
			end
		end
		return false, "Invalid key"
	end
	local function saveKey(key: string)
		pcall(function()
			if type(env.isfolder) == "function" and not env.isfolder("DagonHub") then env.makefolder("DagonHub") end
			env.writefile(KEY_PATH, key)
		end)
	end
	local preset = type(env.getgenv) == "function" and env.getgenv().KatHubKey or nil
	if type(preset) == "string" and preset ~= "" then
		local ok, msg = check(preset)
		if ok then
			saveKey((string.gsub(preset, "%s", "")))
			print("[KatHub] Key OK (" .. msg .. ")")
			return true
		end
		warn("[KatHub] Loader key rejected: " .. msg)
	end
	local saved = ""
	pcall(function()
		if type(env.isfile) == "function" and env.isfile(KEY_PATH) then saved = env.readfile(KEY_PATH) end
	end)
	if saved ~= "" then
		local ok, msg = check(saved)
		if ok then
			print("[KatHub] Key OK (" .. msg .. ")")
			return true
		end
		warn("[KatHub] Saved key rejected: " .. msg)
	end
	local TweenService = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local C = {
		Bg = Color3.fromRGB(15, 15, 18), Row = Color3.fromRGB(25, 25, 30), Line = Color3.fromRGB(38, 38, 45),
		Accent = Color3.fromRGB(88, 178, 156), Text = Color3.fromRGB(226, 226, 230),
		Sub = Color3.fromRGB(128, 128, 138), Dim = Color3.fromRGB(84, 84, 94), Danger = Color3.fromRGB(214, 88, 88),
	}
	local function tween(o: Instance, t: number, props: { [string]: any }, style: Enum.EasingStyle?)
		local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end
	local function make(class: string, props: { [string]: any }): any
		local o = Instance.new(class)
		for p, v in props do (o :: any)[p] = v end
		return o
	end
	local parent: Instance = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	pcall(function()
		if type(env.gethui) == "function" then parent = env.gethui() else parent = game:GetService("CoreGui") end
	end)
	local gui = make("ScreenGui", { Name = "KatHubKey", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true, Parent = parent })
	local win = make("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 156),
		BackgroundColor3 = C.Bg, GroupTransparency = 1, Parent = gui,
	})
	make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = win })
	make("UIStroke", { Color = C.Line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = win })
	local scale = make("UIScale", { Scale = 0.96, Parent = win })
	local header = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), Parent = win })
	local dot = make("Frame", { BackgroundColor3 = C.Accent, Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(6, 6), Parent = header })
	make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	make("TextLabel", {
		Text = "KATHUB", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Text,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -60, 1, 0), Parent = header,
	})
	local close = make("TextButton", {
		Text = "×", Font = Enum.Font.GothamMedium, TextSize = 16, TextColor3 = C.Dim, AutoButtonColor = false,
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5),
		Size = UDim2.fromOffset(24, 24), Parent = header,
	})
	make("Frame", { BackgroundColor3 = C.Line, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 1), Parent = win })
	make("TextLabel", {
		Text = "Enter your key to continue", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Sub,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 44), Size = UDim2.new(1, -28, 0, 14), Parent = win,
	})
	local field = make("Frame", { BackgroundColor3 = C.Row, Position = UDim2.fromOffset(14, 64),
		Size = UDim2.new(1, -28, 0, 30), Parent = win })
	make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = field })
	local fieldStroke = make("UIStroke", { Color = C.Line, Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = field })
	local box = make("TextBox", {
		Text = "", PlaceholderText = "KAT-XXXX-XXXX-XXXX", ClearTextOnFocus = false,
		Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.Text, PlaceholderColor3 = C.Dim,
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ClipsDescendants = true,
		Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Parent = field,
	})
	local button = make("TextButton", {
		Text = "Continue", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Bg, AutoButtonColor = false,
		BackgroundColor3 = C.Accent, Position = UDim2.fromOffset(14, 102), Size = UDim2.new(1, -28, 0, 28), Parent = win,
	})
	make("UICorner", { CornerRadius = UDim.new(0, 4), Parent = button })
	local status = make("TextLabel", {
		Text = saved ~= "" and "Your saved key stopped working" or "", Font = Enum.Font.Gotham, TextSize = 10,
		TextColor3 = saved ~= "" and C.Danger or C.Sub, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 134), Size = UDim2.new(1, -28, 0, 14), Parent = win,
	})
	local bar = make("Frame", { BackgroundColor3 = C.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(0, 0, 0, 2), Parent = win })
	tween(win, 0.35, { GroupTransparency = 0 })
	tween(scale, 0.35, { Scale = 1 })
	local accentHover = C.Accent:Lerp(Color3.new(1, 1, 1), 0.12)
	button.MouseEnter:Connect(function() tween(button, 0.15, { BackgroundColor3 = accentHover }) end)
	button.MouseLeave:Connect(function() tween(button, 0.15, { BackgroundColor3 = C.Accent }) end)
	close.MouseEnter:Connect(function() tween(close, 0.15, { TextColor3 = C.Text }) end)
	close.MouseLeave:Connect(function() tween(close, 0.15, { TextColor3 = C.Dim }) end)
	box.Focused:Connect(function() tween(fieldStroke, 0.2, { Color = C.Accent }) end)
	box.FocusLost:Connect(function() tween(fieldStroke, 0.2, { Color = C.Line }) end)
	local dragging, dragStart, startPos = false, Vector2.zero, win.Position
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, win.Position
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	local function shake()
		local base = win.Position
		for _, dx in { 6, -5, 4, -3, 2, 0 } do
			tween(win, 0.04, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine).Completed:Wait()
		end
	end
	local result: boolean? = nil
	local busy = false
	local function try()
		if busy then return end
		busy = true
		local key = string.gsub(box.Text, "%s", "")
		button.Text = "Checking..."
		status.Text = ""
		bar.Size = UDim2.new(0, 0, 0, 2)
		tween(bar, 1.2, { Size = UDim2.new(0.8, 0, 0, 2) }, Enum.EasingStyle.Sine)
		local ok, msg = check(key)
		if ok then
			saveKey(key)
			print("[KatHub] Key OK (" .. msg .. ")")
			tween(bar, 0.2, { Size = UDim2.new(1, 0, 0, 2) })
			button.Text = "Welcome"
			status.TextColor3 = C.Accent
			status.Text = msg
			task.wait(0.45)
			tween(scale, 0.25, { Scale = 0.97 })
			tween(win, 0.25, { GroupTransparency = 1 }).Completed:Wait()
			result = true
		else
			tween(bar, 0.2, { Size = UDim2.new(0, 0, 0, 2) })
			button.Text = "Continue"
			status.TextColor3 = C.Danger
			status.Text = msg
			tween(fieldStroke, 0.15, { Color = C.Danger })
			shake()
			task.delay(1.2, function()
				if not box:IsFocused() then tween(fieldStroke, 0.3, { Color = C.Line }) end
			end)
		end
		busy = false
	end
	button.MouseButton1Click:Connect(try)
	box.FocusLost:Connect(function(enter) if enter then try() end end)
	close.MouseButton1Click:Connect(function()
		tween(scale, 0.2, { Scale = 0.97 })
		tween(win, 0.2, { GroupTransparency = 1 }).Completed:Wait()
		result = false
	end)
	while result == nil do task.wait(0.1) end
	gui:Destroy()
	return result == true
end)() then
	return
end
do
	local env = getfenv() :: any
	if type(env.getgenv) == "function" then
		local g = env.getgenv()
		if type(g.KatHubStop) == "function" then
			pcall(g.KatHubStop)
			g.KatHubStop = nil
		end
	end
	pcall(function()
		local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local marker = pg:FindFirstChild("KatHubInstanceToken")
		if marker then marker.Value = "replaced-" .. tostring(os.clock()) end
		local oldGui = pg:FindFirstChild("DagonFarmHub")
		if oldGui then oldGui:Destroy() end -- the old menu's Destroying handler shuts that copy down too
	end)
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ISLAND_FOLDER_NAME = "SeaBossZone"    -- folder in workspace
local ISLAND_PART_NAME   = "SeaBossIsland"  -- the block inside it you land on
local COMPASS_TEXT       = "COMPASS"        -- on-screen compass that appears when the island spawns
local BOSS_PANEL_TEXT    = "SEA BOSS"       -- boss panel text ("SEA BOSS | DAGON") = Dagon is up
local ROD_NAME           = ""               -- force a specific rod (e.g. "Excalibur Rod"); "" = best rod you own
local ROD_PRIORITY       = { "Excalibur Rod" } -- only used when rod stats can't be read: earlier = better
local ROD_LUCK_WEIGHT    = 1
local ROD_SPEED_WEIGHT   = 1
local ROD_RETRY_COOLDOWN = 20
local INVENTORY_KEYWORDS = { "Inventory", "Backpack", "Bag", "Storage", "Owned", "Items" }
local SHOP_KEYWORDS      = { "Shop", "Store", "Merchant", "Purchase", "Market", "Buy" }
local FISH_AUTO_MARKERS = { "Roll", "Unequip", "Casts" }        -- the Auto right of the Roll button
local BOSS_AUTO_MARKERS = { "Stop At", "Sea Boss", "Leaves" }   -- the AUTO on the boss panel
local WORLDS_OPEN_BUTTON_PATH = { "SidebarGui", "SidebarFrame", "WorldsBtn" }
local WORLDS_MENU_OPEN_DELAY  = 1
local WORLDS_GUI_NAME       = "WorldsGui"
local LOBBY_WORLD_NAME      = "Lobby"
local WORLD_TELEPORT_BUTTON = "Teleport"
local DAGON_NAME         = "Dagon"          -- boss model in workspace (backup spawn check)
local ISLAND_LAND_OFFSET = Vector3.new(0, 0, 0)
local ISLAND_LAND_HEIGHT = 4
local DAGON_ISLAND_CFRAME: CFrame? = nil
local DAGON_FIGHT_CFRAME: CFrame?  = nil
local LOBBY_CFRAME: CFrame?        = nil
local CFG: any = {}
CFG.SEA_WAIT_HEIGHT    = 10                   -- "Wait over water": platform top height (water is ~6)
CFG.BOAT_MIN_DISTANCE  = 300                  -- "Boat mode": shorter trips just stay put
CFG.BOAT_PARK_CLEARANCE = 0.5                 -- "Boat mode": gap between the hull's bottom and the island sand
CFG.BOAT_HOP_DISTANCE  = 150
CFG.BOAT_SINK_INTO_ISLAND = false             -- Boat mode: always sink the boat so the driver seat sits ON the sand (otherwise only when Dagon says "get on the raft")
CFG.BOAT_FLOAT_AT_ISLAND  = true
CFG.SELF_RESTART          = true
CFG.STUCK_LOOP_SECONDS    = 60
CFG.STUCK_LOBBY_SECONDS   = 60
CFG.WEBHOOK_MAX_CARDS     = 40
CFG.WATER_LEVEL           = 6
CFG.BOAT_SEAT_ABOVE_SAND  = 1.5
CFG.BOAT_HOP_DELAY     = 0.1
CFG.BOAT_SAIL          = false                -- true = drive there at the boat's real speed instead of hopping
CFG.BOAT_ARRIVE_EXTRA  = 25                   -- stop this many studs past half the boat's length
CFG.RAID_KEYWORD         = "Raid"
CFG.RAID_DIFFICULTY      = "Nightmare"  -- button clicked before starting each fight
CFG.RAID_START_BUTTONS   = { "Start", "Enter", "Join", "Play", "Begin", "Fight", "Challenge" }
CFG.RAID_DONE_TEXTS      = { "No attempts", "Out of attempts", "Limit reached", "Come back",
	"Already completed", "Raid closed", "Raids closed", "Not enough" }
CFG.RAID_OPEN_WORDS      = { "Open", "Active", "Started", "Ends in" } -- "Raid ends in 1:23" = open
CFG.RAID_WINDOW_MINUTES  = 15
CFG.RAID_LOAD_WAIT       = 4
CFG.RAID_MAX_START_FAILS = 4
local RAIDS_INTERRUPT_DAGON = false
CFG.RAID_SPOTS_PATH       = "DagonHub/raid_spots.json" -- learned raid/boss positions
CFG.RAID_LEARN_ON_START   = true
CFG.RAID_DIRECT_SETTLE    = 1.5
CFG.RAID_STATUS_NAME      = "RaidStatus"  -- ReplicatedStorage folder holding raid state/timers
CFG.RAID_NOTIFY_REMOTE    = "RaidNotify"  -- server announcement when raids open
CFG.RAID_LISTEN_REMOTES   = { "RaidNotify", "RaidProgress", "RaidBattleStarted" } -- logged to F9/log
CFG.RAID_FIGHT_BUTTON     = "Fight"   -- button on the boss panel (never clicks "Leave")
CFG.RAID_BOSS_REFIGHT_COOLDOWN = 600  -- Auto Fight Boss: don't re-engage a finished boss for this long
CFG.RAID_NPC_FOLDER       = "NPCs"    -- Workspace.NPCs holds the raid bosses (Yhwach, Beerus, Reid)
CFG.RAID_BOSS_SEARCH_RADIUS = 3000    -- nearest "Raid ends in" NPC within this range = this world's boss
CFG.RAID_BOSS_DISTANCE    = 8
CFG.RAID_FIGHT_CHECK_DELAY = 2
CFG.RAID_REOPEN_INTERVAL  = 4
CFG.RAID_BOSS_MISSING_LIMIT = 20
CFG.RAID_STOP_WHEN_CLEARED = false    -- also stop when 4 "Cleared" labels show (RaidProgress is used anyway)
CFG.RAID_PHASE_COUNT      = 4
CFG.RAID_CLEARED_WORDS    = { "Cleared", "Completed", "Defeated" }
CFG.STREAM_SEARCH_POINTS = {
}
local POSITION_HINT_WORDS          = { "SeaBossZone", "SeaBossIsland", "Dagon" }
CFG.STREAM_GRID_SWEEP            = true
CFG.STREAM_GRID_MIN              = Vector3.new(-6500, 0, -46500)
CFG.STREAM_GRID_MAX              = Vector3.new(7500, 0, -32500)
CFG.STREAM_GRID_STEP             = 1500
CFG.STREAM_GRID_Y                = 10
CFG.STREAM_GRID_POINTS_PER_SCAN  = 4
CFG.STREAM_MAX_REQUESTS_PER_SCAN = 6
CFG.STREAM_REQUEST_TIMEOUT       = 3
local Builtin: any = {}
local function ISLAND_CHECK_FUNCTION(): boolean
	return Builtin.compassVisible() or Builtin.islandPartExists()
end
local function DAGON_CHECK_FUNCTION(): boolean
	return Builtin.dagonCheck()
end
local function RAID_OPEN_CHECK_FUNCTION(): (boolean, string?)
	return Builtin.raidOpenCheck()
end
local function TOGGLE_AUTO_FISH_FUNCTION(state: boolean)
	Builtin.autoFish(state)
end
local function TOGGLE_AUTO_FIGHT_FUNCTION(state: boolean)
	Builtin.autoFight(state)
end
local function RETURN_TO_LOBBY_FUNCTION()
	Builtin.worldTeleportToLobby()
end
local MAIN_LOOP_INTERVAL       = 0.25
local FISHING_TELEPORT_RADIUS  = 10
local DAGON_TELEPORT_RADIUS    = 150
local LOBBY_TELEPORT_RADIUS    = 50
local TELEPORT_SETTLE_TIME     = 0.3
local COMPASS_GONE_GRACE       = 3     -- compass must be gone this long before "island despawned"
local ISLAND_GONE_GRACE        = 0.75  -- SeaBossIsland missing this long = despawned (instant if you're in water)
local RETRIGGER_COOLDOWN       = 90
local DAGON_GONE_GRACE         = 1.5   -- boss panel must be gone this long before "Dagon left"
local REASSERT_INTERVAL        = 2     -- re-check the Auto buttons' On/Off text this often
local FISH_DURING_DAGON        = true
CFG.FISH_WHILE_WAITING        = true
local GUI_RESCAN_INTERVAL      = 1     -- seconds between PlayerGui searches when something isn't on screen
local ZONE_RESCAN_INTERVAL     = 3
local ISLAND_PROBE_INTERVAL    = 5
local FISH_CLICK_INTERVAL      = 1     -- only used by the "click with rod" fallback
local FAST_ATTACK_ON_BY_DEFAULT = true
local FAST_ATTACK_DEFAULT      = 0.05
local FAST_ATTACK_MIN          = 0.01
local FAST_ATTACK_MAX          = 1.00
local TOGGLE_MENU_KEY          = Enum.KeyCode.RightShift
CFG.LAG_HIDE_NAMES           = { "Ripple", "Splash", "VFX", "Effect", "Droplet", "Bubble", "Rain",
	"Ring", "Wave", "Shock", "Circle", "Aura", "Pulse", "Bobber" }
CFG.LAG_EFFECT_RADIUS        = 30
CFG.LAG_HIDE_GUIS            = { "BattleGui", "BattleGui2" }
CFG.CATCH_POPUP_WORDS        = { "You caught" }
CFG.POPUP_MAX_PARTS          = 25
CFG.CATCH_EFFECT_RADIUS      = 40
CFG.REWARD_WHITELIST = {
	{ "Instant Ticket", "Instant Ticket" },
	{ "Grade Reroll", "Grade Reroll" },
	{ "Floor Ticket (250)", "Floor Ticket 250" },
	{ "Floor Ticket (500)", "Floor Ticket 500" },
	{ "Floor Ticket (1000)", "Floor Ticket 1000" },
	{ "Neptune Potion", "Neptune" },
}
CFG.REWARD_TAIL_SECONDS      = 3
CFG.REWARD_SHOW_SECONDS      = 45
CFG.REWARD_REMOTE_WORDS      = { "Reward", "Drop", "Loot", "Notify", "Prize", "Item", "Catch", "Toast", "Message", "Grant" }
CFG.REWARD_STAT_IGNORE       = { "Cast", "Floor", "Roll", "Time", "Played", "Stage", "Luck", "Speed", "Level", "Exp", "XP", "Ping", "FPS" }
local SCRIPT_VERSION = "2.87.3 (portal team)" -- shown in the menu header and the log, to spot old copies
local LOG_PATH = "DagonHub/log_" .. game:GetService("Players").LocalPlayer.Name .. ".txt"
local print, warn
do
	local env = getfenv() :: any
	local rawPrint, rawWarn = env.print, env.warn
	local canLog = type(env.writefile) == "function" and type(env.appendfile) == "function"
	if canLog then
		canLog = pcall(function()
			if type(env.isfolder) == "function" and not env.isfolder("DagonHub") then
				env.makefolder("DagonHub")
			end
			pcall(function()
				if type(env.isfile) == "function" and env.isfile(LOG_PATH) then
					env.writefile((string.gsub(LOG_PATH, "%.txt$", "_prev.txt")), env.readfile(LOG_PATH))
				end
			end)
			env.writefile(LOG_PATH, ("=== KatHub %s - session %s ===\n"):format(SCRIPT_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
		end)
	end
	local function logLine(prefix: string, ...)
		if not canLog then return end
		local args = table.pack(...)
		local parts = {}
		for i = 1, args.n do parts[i] = tostring(args[i]) end
		pcall(env.appendfile, LOG_PATH, os.date("%H:%M:%S") .. " " .. prefix .. table.concat(parts, " ") .. "\n")
	end
	print = function(...)
		rawPrint(...)
		logLine("", ...)
	end
	warn = function(...)
		rawWarn(...)
		logLine("WARN ", ...)
	end
	if not canLog then
		rawWarn("[DagonHub] writefile/appendfile not available - logs only go to F9.")
	end
end
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService       = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
local GUI_NAME    = "DagonFarmHub"
local okVim, VirtualInputManager = pcall(function()
	return game:GetService("VirtualInputManager")
end)
if not okVim then VirtualInputManager = nil end
local execGetConnections = (getfenv() :: any).getconnections
local State = {
	alive           = true,
	reduceLag       = false,
	farmEnabled     = false,
	fastAttack      = FAST_ATTACK_ON_BY_DEFAULT,
	attackDelay     = FAST_ATTACK_DEFAULT,
	phase           = "Idle", -- Idle | Waiting | Locating | Fishing | Fighting
	pulsing         = false,
	islandUp        = false,
	lastCompassSeen = -math.huge,
	lastDagonSeen   = -math.huge,
	islandMissingSince = nil :: number?,
	awaitCompassReset  = false,
	leftIslandAt       = -math.huge,
	lastReassert       = -math.huge,
	farmStartedAt      = nil :: number?,
	bestRodChecked     = false,
	lastProbe          = -math.huge,
	wasOnIsland        = false,
	lobbySpot          = nil :: CFrame?,
	autoFishOn      = nil :: boolean?,
	autoFightOn     = nil :: boolean?,
}
local connections: { RBXScriptConnection } = {}
local function track(conn: RBXScriptConnection)
	table.insert(connections, conn)
	return conn
end
local setStatus: (string) -> () = function() end
local function safeCall(label: string, fn: (...any) -> ...any, ...)
	local ok, result = pcall(fn, ...)
	if not ok then
		warn(("[DagonHub] %s failed: %s"):format(label, tostring(result)))
		return nil
	end
	return result
end
local lastWarn: { [string]: number } = {}
local function warnThrottled(key: string, msg: string)
	if os.clock() - (lastWarn[key] or -math.huge) > 10 then
		lastWarn[key] = os.clock()
		warn("[DagonHub] " .. msg)
	end
end
local function normalize(s: string): string
	return (string.upper(s):gsub("[^%w]", ""))
end
local function getText(obj: Instance): string?
	if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
		local text = (obj :: any).ContentText
		if text == nil or text == "" then
			text = (obj :: any).Text
		end
		return text
	end
	return nil
end
local function matchesKey(obj: Instance, key: string): boolean
	if string.find(string.upper(obj.Name), key, 1, true) then
		return true
	end
	local text = getText(obj)
	return text ~= nil and text ~= "" and string.find(normalize(text), key, 1, true) ~= nil
end
local function isOnScreen(obj: Instance): boolean
	if not obj:IsDescendantOf(PlayerGui) then return false end
	if not obj:FindFirstAncestorWhichIsA("ScreenGui") then return false end -- skip billboards
	local current: Instance? = obj
	while current and current ~= PlayerGui do
		if current:IsA("GuiObject") and not current.Visible then return false end
		if current:IsA("LayerCollector") and not (current :: any).Enabled then return false end
		current = current.Parent
	end
	return true
end
local function visibleGuiDescendants(): { Instance }
	local out = {}
	for _, sg in PlayerGui:GetChildren() do
		if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
			local list = sg:GetDescendants()
			table.move(list, 1, #list, #out + 1, out)
		end
	end
	return out
end
local function makeGuiFinder(searchText: string)
	local key = normalize(searchText)
	local cached: GuiObject? = nil
	local lastScan = -math.huge
	return function(force: boolean?): GuiObject?
		if cached and cached:IsDescendantOf(PlayerGui) and matchesKey(cached, key) then
			if isOnScreen(cached) then return cached end
		else
			cached = nil
		end
		if not force and os.clock() - lastScan < GUI_RESCAN_INTERVAL then
			return nil
		end
		lastScan = os.clock()
		local own = PlayerGui:FindFirstChild(GUI_NAME)
		local hiddenMatch: GuiObject? = nil
		for _, obj in visibleGuiDescendants() do
			if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) and matchesKey(obj, key) then
				if isOnScreen(obj) then
					cached = obj
					return obj
				end
				hiddenMatch = hiddenMatch or obj
			end
		end
		cached = hiddenMatch
		return nil
	end
end
local findCompass   = makeGuiFinder(COMPASS_TEXT)
local findBossPanel = makeGuiFinder(BOSS_PANEL_TEXT)
local function isAutoToggle(obj: Instance): boolean
	local text = getText(obj)
	if not text then return false end
	local n = normalize(text)
	return n == "AUTOON" or n == "AUTOOFF" or n == "AUTO"
end
local function containsAny(n: string, words: { string }): boolean
	for _, w in words do
		if string.find(n, normalize(w), 1, true) then return true end
	end
	return false
end
local function classifyAuto(obj: Instance): string?
	if not obj:IsA("GuiObject") then return nil end
	local center = obj.AbsolutePosition + obj.AbsoluteSize / 2
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	local nearestFish, nearestBoss = math.huge, math.huge
	for _, d in visibleGuiDescendants() do
		if d ~= obj and d:IsA("GuiObject") and not d:IsDescendantOf(obj)
			and not (own and d:IsDescendantOf(own)) then
			local t = getText(d)
			if t and not isAutoToggle(d) then
				local n = normalize(t)
				local fish, boss = containsAny(n, FISH_AUTO_MARKERS), containsAny(n, BOSS_AUTO_MARKERS)
				if (fish or boss) and isOnScreen(d) then
					local dist = ((d.AbsolutePosition + d.AbsoluteSize / 2) - center).Magnitude
					if fish then nearestFish = math.min(nearestFish, dist) end
					if boss then nearestBoss = math.min(nearestBoss, dist) end
				end
			end
		end
	end
	if nearestFish == math.huge and nearestBoss == math.huge then return nil end
	return nearestFish <= nearestBoss and "fish" or "boss"
end
local function makeAutoFinder(kind: string)
	local cached: GuiObject? = nil
	local lastScan = -math.huge
	return function(force: boolean?): GuiObject?
		if cached and cached:IsDescendantOf(PlayerGui) and isAutoToggle(cached) and isOnScreen(cached) then
			return cached
		end
		cached = nil
		if os.clock() - lastScan < (if force then 0.35 else GUI_RESCAN_INTERVAL) then
			return nil
		end
		lastScan = os.clock()
		local own = PlayerGui:FindFirstChild(GUI_NAME)
		for _, obj in visibleGuiDescendants() do
			if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own))
				and isAutoToggle(obj) and isOnScreen(obj)
				and (if kind == "notfish" then classifyAuto(obj) ~= "fish" else classifyAuto(obj) == kind) then
				cached = obj
				return obj
			end
		end
		return nil
	end
end
local findFishAuto = makeAutoFinder("fish")
local findBossAuto = makeAutoFinder("boss")
local findRaidAuto = makeAutoFinder("notfish") -- raid boss AUTO: any Auto that isn't the fishing one
local function findButtonByText(text: string): GuiObject?
	local key = normalize(text)
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	local partial: GuiObject? = nil
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			local n = t and normalize(t) or normalize(obj.Name)
			if (n == key or string.find(n, key, 1, true)) and isOnScreen(obj) then
				if n == key then return obj end
				partial = partial or obj
			end
		end
	end
	return partial
end
local function getClickable(obj: GuiObject): GuiObject
	if obj:IsA("GuiButton") then return obj end
	local ancestor = obj:FindFirstAncestorWhichIsA("GuiButton")
	if ancestor then return ancestor end
	return obj:FindFirstChildWhichIsA("GuiButton", true) or obj
end
local function readToggleState(obj: GuiObject): boolean?
	local clickable = getClickable(obj)
	local texts = {}
	for _, o in { obj, clickable } :: { Instance } do
		local t = getText(o)
		if t then table.insert(texts, t) end
	end
	for _, d in clickable:GetDescendants() do
		local t = getText(d)
		if t then table.insert(texts, t) end
	end
	for _, t in texts do
		local u = string.upper(t)
		if string.find(u, "%f[%a]OFF%f[%A]") then return false end
		if string.find(u, "%f[%a]ON%f[%A]") then return true end
	end
	return nil
end
local function clickMethodName(): string
	if execGetConnections then return "getconnections" end
	if VirtualInputManager then return "VirtualInputManager" end
	return "NONE"
end
local function clickGui(obj: GuiObject): boolean
	local target = getClickable(obj)
	if execGetConnections and target:IsA("GuiButton") then
		local button = target :: GuiButton
		for _, signal in { button.MouseButton1Click, button.Activated, button.MouseButton1Down } :: { any } do
			local ok, conns = pcall(execGetConnections, signal)
			if ok and conns and #conns > 0 then
				for _, conn in conns do
					local fired = pcall(function() conn:Fire() end)
					if not fired and conn.Function then
						pcall(conn.Function)
					end
				end
				return true
			end
		end
	end
	if VirtualInputManager then
		local pos = target.AbsolutePosition + target.AbsoluteSize / 2
		local screenGui = target:FindFirstAncestorWhichIsA("ScreenGui")
		if screenGui and not screenGui.IgnoreGuiInset then
			pos += (GuiService:GetGuiInset())
		end
		local ok = pcall(function()
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
		end)
		if ok then return true end
	end
	warnThrottled("click", "Can't click game buttons in this environment (no getconnections / VirtualInputManager).")
	return false
end
local guiTracked = { fish = false, fight = false }
local function setGuiToggle(obj: GuiObject, desired: boolean, key: string, blind: boolean?)
	local current = if blind then nil else readToggleState(obj)
	if current == nil then
		current = guiTracked[key]
	end
	if current ~= desired then
		if clickGui(obj) then
			guiTracked[key] = desired
		end
	else
		guiTracked[key] = desired
	end
end
local function clickAnywhere(obj: GuiObject): boolean
	if execGetConnections or isOnScreen(obj) then
		return clickGui(obj)
	end
	local restored: { { any } } = {}
	local current: Instance? = getClickable(obj)
	while current and current ~= PlayerGui do
		if current:IsA("GuiObject") and not current.Visible then
			table.insert(restored, { current, "Visible", false })
			current.Visible = true
		elseif current:IsA("LayerCollector") and not (current :: any).Enabled then
			local layer: any = current
			table.insert(restored, { current, "Enabled", false })
			layer.Enabled = true
		end
		current = current.Parent
	end
	task.wait(0.15)
	local ok = clickGui(obj)
	task.wait(0.15)
	for _, entry in restored do
		if entry[1].Parent then
			(entry[1] :: any)[entry[2]] = entry[3]
		end
	end
	return ok
end
local function findButtonNear(root: Instance, labelText: string, buttonText: string): GuiObject?
	local labelKey, buttonKey = normalize(labelText), normalize(buttonText)
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in root:GetDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local text = getText(obj)
			if (text and normalize(text) == labelKey) or normalize(obj.Name) == labelKey then
				local current: Instance? = obj.Parent
				local depth = 0
				while current and current ~= root.Parent and depth < 4 do
					for _, d in current:GetDescendants() do
						local t = getText(d)
						if d:IsA("GuiObject") and ((t and normalize(t) == buttonKey)
							or (d:IsA("GuiButton") and normalize(d.Name) == buttonKey)) then
							return d
						end
					end
					current = current.Parent
					depth += 1
				end
			end
		end
	end
	return nil
end
local findEquippedRod, anyRodEquipped, collectRods, pickBestRod, describeRod, equipBestRod, equipRod, getRodSummary
local function buildRods()
type RodInfo = {
	name: string,
	tool: Tool?,
	label: GuiObject?,
	container: Instance?,
	luck: number?,
	speed: number?,
	score: number?,
	equipped: boolean,
}
local function looksLikeRodName(s: string): boolean
	local trimmed = string.match(s, "^%s*(.-)%s*$") or s
	local upper = string.upper(trimmed)
	return #trimmed > 3 and #trimmed <= 40
		and string.match(upper, "ROD$") ~= nil
		and not string.find(trimmed, "[%.%%:%+]")             -- not a description / stat line
		and not string.find(upper, "FISHING ROD", 1, true)     -- "Fishing rod. +7 Speed..."
end
local function parseRodStats(s: string): (number?, number?)
	local u = string.upper(s)
	local luck = tonumber(string.match(u, "(%d+%.?%d*)%%%s*FISHING%s*LUCK"))
		or tonumber(string.match(u, "(%d+%.?%d*)%%%s*LUCK"))
	local speed = tonumber(string.match(u, "(%d+%.?%d*)%s*SPEED"))
	return luck, speed
end
local function rodScore(luck: number?, speed: number?): number?
	if luck == nil and speed == nil then return nil end
	return (luck or 0) * ROD_LUCK_WEIGHT + (speed or 0) * ROD_SPEED_WEIGHT
end
local function priorityIndex(name: string): number
	local key = normalize(name)
	for i, n in ROD_PRIORITY do
		if normalize(n) == key then return i end
	end
	return math.huge
end
local function ancestorNameHas(obj: Instance, words: { string }): boolean
	local current: Instance? = obj
	while current and current ~= PlayerGui do
		if containsAny(normalize(current.Name), words) then return true end
		current = current.Parent
	end
	return false
end
function findEquippedRod(): Tool?
	local character = LocalPlayer.Character
	if not character then return nil end
	for _, child in character:GetChildren() do
		if child:IsA("Tool") and looksLikeRodName(child.Name) then
			return child
		end
	end
	return nil
end
local findUnequipButton = makeGuiFinder("Unequip")
function anyRodEquipped(): boolean
	return findEquippedRod() ~= nil or findFishAuto() ~= nil or findUnequipButton() ~= nil
end
local function rodCardFor(label: Instance): Instance
	local card: Instance = label.Parent or label
	local current: Instance? = label.Parent
	for _ = 1, 3 do
		if not current or current == PlayerGui or current:IsA("ScreenGui") then break end
		local rodNames = 0
		for _, d in current:GetDescendants() do
			local t = getText(d)
			if t and looksLikeRodName(t) then rodNames += 1 end
		end
		if rodNames > 1 then break end
		card = current
		current = current.Parent
	end
	return card
end
local function isOwnedEntry(label: Instance, card: Instance): boolean
	if ancestorNameHas(label, SHOP_KEYWORDS) then return false end
	local hasEquip = false
	for _, d in card:GetDescendants() do
		local t = getText(d)
		if t then
			local n = normalize(t)
			if n == "BUY" or n == "PURCHASE" or string.find(t, "%$") or string.find(n, "ROBUX", 1, true) then
				return false
			end
			if n == "EQUIP" or n == "UNEQUIP" or n == "EQUIPPED" then hasEquip = true end
		end
	end
	return hasEquip or ancestorNameHas(label, INVENTORY_KEYWORDS)
end
local function findTextIn(container: Instance, exact: string): GuiObject?
	local key = normalize(exact)
	for _, d in container:GetDescendants() do
		local t = getText(d)
		if d:IsA("GuiObject") and t and normalize(t) == key then return d end
	end
	return nil
end
function collectRods(): { RodInfo }
	local rods: { RodInfo } = {}
	local byKey: { [string]: RodInfo } = {}
	local function add(info: RodInfo)
		local key = normalize(info.name)
		local existing = byKey[key]
		if not existing then
			byKey[key] = info
			table.insert(rods, info)
			return
		end
		existing.tool = existing.tool or info.tool
		existing.label = existing.label or info.label
		existing.container = existing.container or info.container
		existing.luck = existing.luck or info.luck
		existing.speed = existing.speed or info.speed
		existing.equipped = existing.equipped or info.equipped
	end
	local character = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	for _, container in { character, backpack } :: { Instance? } do
		if container then
			for _, tool in container:GetChildren() do
				if tool:IsA("Tool") and looksLikeRodName(tool.Name) then
					local luck, speed = parseRodStats(tool.ToolTip)
					for attr, value in tool:GetAttributes() do
						if type(value) == "number" then
							local n = normalize(attr)
							if string.find(n, "LUCK", 1, true) then luck = luck or value end
							if string.find(n, "SPEED", 1, true) then speed = speed or value end
						end
					end
					add({ name = tool.Name, tool = tool, luck = luck, speed = speed,
						equipped = container == character })
				end
			end
		end
	end
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in PlayerGui:GetDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			if t and looksLikeRodName(t) then
				local card = rodCardFor(obj)
				if isOwnedEntry(obj, card) then
					local luck, speed, equipped = nil, nil, false
					for _, d in card:GetDescendants() do
						local dt = getText(d)
						if dt then
							local l, s = parseRodStats(dt)
							luck, speed = luck or l, speed or s
							local n = normalize(dt)
							if n == "UNEQUIP" or n == "EQUIPPED" then equipped = true end
						end
					end
					add({
						name = string.match(t, "^%s*(.-)%s*$") or t,
						label = obj,
						container = card,
						luck = luck,
						speed = speed,
						equipped = equipped,
					})
				end
			end
		end
	end
	for _, rod in rods do
		rod.score = rodScore(rod.luck, rod.speed)
	end
	return rods
end
function pickBestRod(rods: { RodInfo }): RodInfo?
	if ROD_NAME ~= "" then
		for _, rod in rods do
			if normalize(rod.name) == normalize(ROD_NAME) then return rod end
		end
	end
	local best: RodInfo? = nil
	for _, rod in rods do
		if not best then
			best = rod
		else
			local b = best :: RodInfo
			local better
			if rod.score and b.score then
				better = rod.score > b.score or (rod.score == b.score and rod.equipped and not b.equipped)
			elseif rod.score or b.score then
				better = rod.score ~= nil
			else
				local pr, pb = priorityIndex(rod.name), priorityIndex(b.name)
				better = pr < pb or (pr == pb and rod.equipped and not b.equipped)
			end
			if better then best = rod end
		end
	end
	return best
end
function describeRod(rod: RodInfo): string
	return ("%s (luck %s, speed %s, score %s%s)"):format(rod.name,
		rod.luck and (rod.luck .. "%") or "?", rod.speed and tostring(rod.speed) or "?",
		rod.score and tostring(rod.score) or "?", rod.equipped and ", EQUIPPED" or "")
end
local function equipRodInfo(rod: RodInfo): boolean
	if rod.equipped then return true end
	if rod.tool then
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			print("[DagonHub] Equipping " .. rod.name .. " (Tool)")
			humanoid:EquipTool(rod.tool)
			task.wait(0.3)
			return true
		end
		return false
	end
	local button = rod.container and findTextIn(rod.container, "Equip") or nil
	if not button and rod.label then
		clickAnywhere(rod.label)
		task.wait(0.5)
		local root = rod.label:FindFirstAncestorWhichIsA("ScreenGui") or PlayerGui
		button = findButtonNear(root, rod.name, "Equip")
	end
	if button then
		print("[DagonHub] Equipping " .. rod.name .. " (inventory Equip button)")
		clickAnywhere(button)
		task.wait(0.5)
		return true
	end
	warnThrottled("rodequip", "Couldn't find an Equip button for " .. rod.name)
	return false
end
local lastRodAttempt = -math.huge
function equipBestRod(): boolean
	if os.clock() - lastRodAttempt < ROD_RETRY_COOLDOWN then
		return anyRodEquipped()
	end
	lastRodAttempt = os.clock()
	local rods = collectRods()
	local best = pickBestRod(rods)
	if not best then
		print("[DagonHub] No owned rods found in your inventory - keeping the rod you have out.")
		return anyRodEquipped()
	end
	for _, rod in rods do
		if rod.equipped and (rod == best or (rod.score and best.score and rod.score >= best.score)) then
			print("[DagonHub] Best owned rod already equipped: " .. describeRod(rod))
			return true
		end
	end
	print("[DagonHub] Best owned rod: " .. describeRod(best) .. " - equipping")
	equipRodInfo(best)
	return anyRodEquipped()
end
function equipRod(): boolean
	if anyRodEquipped() then return true end
	return equipBestRod()
end
function getRodSummary(): (boolean, string)
	local rods = collectRods()
	local best = pickBestRod(rods)
	if not best then
		return anyRodEquipped(), anyRodEquipped() and "Rod equipped (inventory not loaded)" or "No owned rods found"
	end
	return true, ("Best owned rod: %s (%d owned)"):format(best.name, #rods)
end
end
buildRods()
local function findRemoteIn(container: Instance, keyword: string): Instance?
	local key = normalize(keyword)
	for _, d in container:GetDescendants() do
		if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and string.find(normalize(d.Name), key, 1, true) then
			return d
		end
	end
	return nil
end
local fishClickActive = false
local lastFishMethod = ""
local function logFishMethod(method: string)
	if method ~= lastFishMethod then
		lastFishMethod = method
		print("[DagonHub] Auto Fish method: " .. method)
	end
end
Builtin.autoFish = function(state: boolean)
	if state then
		if not State.bestRodChecked then
			State.bestRodChecked = true
			equipBestRod()
		else
			equipRod()
		end
	end
	local button = findFishAuto(true)
	if state and not button then
		local deadline = os.clock() + 2
		repeat
			task.wait(0.2)
			button = findFishAuto(true)
		until button or os.clock() > deadline
	end
	if button then
		logFishMethod("Auto button next to Roll (" .. getClickable(button):GetFullName() .. ")")
		fishClickActive = false
		setGuiToggle(button, state, "fish")
		return
	end
	local rod = findEquippedRod()
	local remote = rod and findRemoteIn(rod, "AutoFish")
	if remote then
		logFishMethod("remote inside rod (" .. remote:GetFullName() .. ")")
		fishClickActive = false
		if remote:IsA("RemoteEvent") then
			remote:FireServer(state)
		else
			task.spawn((remote :: RemoteFunction).InvokeServer, remote :: RemoteFunction, state)
		end
		return
	end
	logFishMethod("clicking with the rod every " .. FISH_CLICK_INTERVAL .. "s")
	fishClickActive = state
end
Builtin.autoFight = function(state: boolean)
	local finder = if State.raidActive then findRaidAuto else findBossAuto
	local button = finder(State.pulsing)
	if not button then
		if state and not State.pulsing and State.phase == "Fighting" then
			warnThrottled("fightgui", "Boss panel AUTO button not found on screen.")
		end
		return
	end
	setGuiToggle(button, state, "fight", State.pulsing)
end
Builtin.compassVisible = function(): boolean
	return findCompass() ~= nil
end
State.seaBossActive = false
State.seaBossSyncAt = -math.huge
State.dagonFinishedAt = nil :: number?
do
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local function hook(name: string, fn: (...any) -> ())
		local remote = remotes and remotes:FindFirstChild(name)
		if remote and remote:IsA("RemoteEvent") then
			track(remote.OnClientEvent:Connect(fn))
		end
	end
	local logged: { [string]: number } = {}
	local function findPosition(v: any, depth: number): Vector3?
		local kind = typeof(v)
		if kind == "Vector3" then return v end
		if kind == "CFrame" then return v.Position end
		if kind == "Instance" and v:IsA("BasePart") then return v.Position end
		if type(v) == "table" and depth < 4 then
			if type(v.x) == "number" and type(v.z) == "number" then
				return Vector3.new(v.x, v.y or 5, v.z)
			end
			for _, x in v do
				local p = findPosition(x, depth + 1)
				if p then return p end
			end
		end
		return nil
	end
	for _, name in { "SeaBossSync", "SeaBossAlert", "SeaBossNotify", "SeaBossSpawn", "SeaBossIsland" } do
		hook(name, function(...)
			logged[name] = (logged[name] or 0) + 1
			local args = table.pack(...)
			if logged[name] <= 5 and name ~= "SeaBossAlert" then
				local parts = {}
				for i = 1, args.n do
					local v = args[i]
					if type(v) == "table" then
						local inner = {}
						for k, x in v do
							if #inner < 15 then table.insert(inner, tostring(k) .. "=" .. tostring(x)) end
						end
						parts[i] = "{" .. table.concat(inner, ", ") .. "}"
					else
						parts[i] = tostring(v)
					end
				end
				print(("[DagonHub] %s: %s"):format(name, string.sub(table.concat(parts, " | "), 1, 500)))
			end
			for i = 1, args.n do
				local pos = findPosition(args[i], 0)
				if pos then
					local old = Builtin.remoteIslandPos
					Builtin.remoteIslandPos = pos
					Builtin.remoteIslandPosAt = os.clock()
					if not old or (old - pos).Magnitude > 50 then
						print(("[DagonHub] Server says the sea boss is at %d, %d"):format(math.floor(pos.X), math.floor(pos.Z)))
					end
					break
				end
			end
		end)
	end
	hook("SeaBossSync", function(data)
		if type(data) == "table" and data.active ~= nil then
			if (data.active == true) ~= State.seaBossActive then
				print("[DagonHub] SeaBossSync: Dagon " .. (data.active and "ACTIVE" or "inactive"))
			end
			State.seaBossActive = data.active == true
			State.seaBossSyncAt = os.clock()
		end
	end)
	hook("SeaBossNotify", function(msg)
		if string.find(string.upper(tostring(msg)), "RAFT") then
			State.needRaftPark = true
		end
	end)
	hook("SeaBossAlert", function(kind)
		print("[DagonHub] SeaBossAlert: " .. tostring(kind))
		if string.lower(tostring(kind)) == "finish" then
			State.seaBossActive = false
			State.seaBossSyncAt = os.clock()
			State.dagonFinishedAt = os.clock()
			local stamp = State.dagonFinishedAt
			task.delay(3, function()
				if State.dagonFinishedAt == stamp and State.farmEnabled and not State.raidActive
					and State.phase ~= "Returning" and Builtin.leaveIsland then
					warn("[DagonHub] Main loop didn't react to Dagon finishing (step: "
						.. tostring(State.masterStep) .. ") - leaving directly")
					State.dagonFinishedAt = nil
					Builtin.leaveIsland("Dagon finished")
				end
			end)
		end
	end)
end
Builtin.dagonCheck = function(): boolean
	if State.seaBossActive and os.clock() - State.seaBossSyncAt < 900 then
		return true
	end
	if findBossPanel() or findBossAuto() then
		return true
	end
	if os.clock() - (Builtin._lastDagonSearch or 0) < 2 then
		return Builtin._lastDagonResult == true
	end
	Builtin._lastDagonSearch = os.clock()
	local dagon = workspace:FindFirstChild(DAGON_NAME, true)
	local humanoid = dagon and dagon:FindFirstChildOfClass("Humanoid")
	Builtin._lastDagonResult = humanoid ~= nil and humanoid.Health > 0
	return Builtin._lastDagonResult
end
local function isDagonSpawned(): boolean
	return safeCall("DAGON_CHECK_FUNCTION", DAGON_CHECK_FUNCTION) == true
end
local function isIslandSignal(): boolean
	return safeCall("ISLAND_CHECK_FUNCTION", ISLAND_CHECK_FUNCTION) == true
end
local function setAutoFish(on: boolean, force: boolean?)
	if not force and State.autoFishOn == on then return end
	State.autoFishOn = on
	safeCall("TOGGLE_AUTO_FISH_FUNCTION", TOGGLE_AUTO_FISH_FUNCTION, on)
end
local function setAutoFight(on: boolean, force: boolean?)
	if not force and State.autoFightOn == on then return end
	State.autoFightOn = on
	safeCall("TOGGLE_AUTO_FIGHT_FUNCTION", TOGGLE_AUTO_FIGHT_FUNCTION, on)
end
local FOLDER_KEY = normalize(ISLAND_FOLDER_NAME)
local PART_KEY   = normalize(ISLAND_PART_NAME)
local zoneCache: Instance? = nil
local lastZoneScan = -math.huge
local function findZone(force: boolean?): Instance?
	if zoneCache and zoneCache:IsDescendantOf(workspace) then
		return zoneCache
	end
	zoneCache = workspace:FindFirstChild(ISLAND_FOLDER_NAME, true)
	if zoneCache then return zoneCache end
	if not force and os.clock() - lastZoneScan < ZONE_RESCAN_INTERVAL then
		return nil
	end
	lastZoneScan = os.clock()
	for i, obj in workspace:GetDescendants() do
		if normalize(obj.Name) == FOLDER_KEY then
			zoneCache = obj
			return obj
		end
		if i % 4000 == 0 then task.wait() end
	end
	return nil
end
local function findIslandPart(zone: Instance): BasePart?
	local direct = zone:FindFirstChild(ISLAND_PART_NAME, true)
	if direct and direct:IsA("BasePart") then return direct end
	for _, d in zone:GetDescendants() do
		if d:IsA("BasePart") and normalize(d.Name) == PART_KEY then
			return d
		end
	end
	return nil
end
Builtin.islandPartExists = function(): boolean
	local zone = findZone()
	return zone ~= nil and findIslandPart(zone) ~= nil
end
local function zoneApproxPosition(zone: Instance): Vector3?
	if zone:IsA("BasePart") then return zone.Position end
	if zone:IsA("Model") then return zone:GetPivot().Position end
	local part = zone:FindFirstChildWhichIsA("BasePart", true)
	if part then return part.Position end
	local model = zone:FindFirstChildWhichIsA("Model", true)
	if model then return model:GetPivot().Position end
	return nil
end
local knownIslandPositions: { Vector3 } = table.clone(CFG.STREAM_SEARCH_POINTS)
local islandFileEnv = getfenv() :: any
local HttpServiceIsland = game:GetService("HttpService")
local ISLAND_POSITIONS_PATH = "DagonHub/island_positions.json"
local ISLAND_LIVE_PATH = "DagonHub/island_live.txt"
local function canFiles(): boolean
	return type(islandFileEnv.writefile) == "function" and type(islandFileEnv.readfile) == "function"
		and type(islandFileEnv.isfile) == "function"
end
do
	if canFiles() then
		pcall(function()
			if islandFileEnv.isfile(ISLAND_POSITIONS_PATH) then
				local list = HttpServiceIsland:JSONDecode(islandFileEnv.readfile(ISLAND_POSITIONS_PATH))
				for _, t in list do
					table.insert(knownIslandPositions, Vector3.new(t[1], t[2], t[3]))
				end
			end
		end)
	end
end
local function addKnownPosition(pos: Vector3)
	for _, p in knownIslandPositions do
		if (p - pos).Magnitude < 100 then return end
	end
	table.insert(knownIslandPositions, pos)
	print(("[DagonHub] New island position saved: %d, %d, %d"):format(math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)))
	if canFiles() then
		pcall(function()
			local list = {}
			for _, p in knownIslandPositions do
				table.insert(list, { math.floor(p.X), math.floor(p.Y), math.floor(p.Z) })
			end
			islandFileEnv.writefile(ISLAND_POSITIONS_PATH, HttpServiceIsland:JSONEncode(list))
		end)
	end
end
local lastLiveWrite = -math.huge
local function shareIslandLive(pos: Vector3?)
	if not canFiles() then return end
	if pos and os.clock() - lastLiveWrite < 10 then return end
	lastLiveWrite = os.clock()
	local now = workspace:GetServerTimeNow()
	pcall(islandFileEnv.writefile, ISLAND_LIVE_PATH, pos
		and ("%d,%d,%d,%d"):format(math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z), math.floor(now))
		or ("gone,%d"):format(math.floor(now)))
end
local function readIslandLive(): Vector3?
	if not canFiles() then return nil end
	local ok, result = pcall(function()
		if not islandFileEnv.isfile(ISLAND_LIVE_PATH) then return nil end
		local raw = islandFileEnv.readfile(ISLAND_LIVE_PATH)
		local x, y, z, t = string.match(raw, "^(%-?%d+),(%-?%d+),(%-?%d+),(%d+)")
		if not x then return nil end
		if workspace:GetServerTimeNow() - tonumber(t) > 20 * 60 then return nil end
		return Vector3.new(tonumber(x), tonumber(y), tonumber(z))
	end)
	return ok and result or nil
end
Builtin.shareIslandLive = shareIslandLive
Builtin.readIslandLive = readIslandLive
local gridPoints: { Vector3 } = {}
if CFG.STREAM_GRID_SWEEP then
	for x = CFG.STREAM_GRID_MIN.X, CFG.STREAM_GRID_MAX.X, CFG.STREAM_GRID_STEP do
		for z = CFG.STREAM_GRID_MIN.Z, CFG.STREAM_GRID_MAX.Z, CFG.STREAM_GRID_STEP do
			table.insert(gridPoints, Vector3.new(x, CFG.STREAM_GRID_Y, z))
		end
	end
end
local gridIndex = 0
local function requestStreamAround(pos: Vector3)
	local done = false
	task.spawn(function()
		local ok, err = pcall(function()
			LocalPlayer:RequestStreamAroundAsync(pos, CFG.STREAM_REQUEST_TIMEOUT)
		end)
		if not ok then
			warnThrottled("stream", "RequestStreamAroundAsync failed: " .. tostring(err))
		end
		done = true
	end)
	local deadline = os.clock() + (tonumber(CFG.STREAM_REQUEST_TIMEOUT) or 3) + 1
	while not done and os.clock() < deadline do task.wait(0.1) end
end
local function positionFromValue(v: any): Vector3?
	local kind = typeof(v)
	if kind == "Vector3" then return v end
	if kind == "CFrame" then return v.Position end
	if kind == "Instance" then
		if v:IsA("BasePart") then return v.Position end
		if v:IsA("Model") then return v:GetPivot().Position end
	end
	return nil
end
local function nameHasHint(name: string): boolean
	local n = normalize(name)
	for _, word in POSITION_HINT_WORDS do
		if string.find(n, normalize(word), 1, true) then return true end
	end
	return false
end
local function findPositionHints(): { Vector3 }
	local hints = {}
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	local function checkAttributes(obj: Instance, nameMatched: boolean)
		for attrName, value in obj:GetAttributes() do
			if nameMatched or nameHasHint(attrName) then
				local pos = positionFromValue(value)
				if pos then table.insert(hints, pos) end
			end
		end
	end
	for _, root in { workspace, ReplicatedStorage, LocalPlayer } :: { Instance } do
		checkAttributes(root, false)
		for _, child in root:GetChildren() do
			checkAttributes(child, false)
		end
		for i, obj in root:GetDescendants() do
			if nameHasHint(obj.Name) and not (own and (obj == own or obj:IsDescendantOf(own))) then
				if obj:IsA("Vector3Value") or obj:IsA("CFrameValue") or obj:IsA("ObjectValue") then
					local pos = positionFromValue((obj :: any).Value)
					if pos then table.insert(hints, pos) end
				elseif obj:IsA("BasePart") or obj:IsA("Model") then
					table.insert(hints, positionFromValue(obj) :: Vector3)
				end
				checkAttributes(obj, true)
			end
			if i % 4000 == 0 then task.wait() end
		end
	end
	return hints
end
local function streamInIsland()
	local candidates: { Vector3 } = {}
	local live = readIslandLive()
	if live then table.insert(candidates, live) end
	if Builtin.remoteIslandPos then table.insert(candidates, Builtin.remoteIslandPos) end
	for _, p in knownIslandPositions do table.insert(candidates, p) end
	local zone = findZone(true)
	local approx = zone and zoneApproxPosition(zone)
	if approx then table.insert(candidates, 1, approx) end
	for _, p in findPositionHints() do table.insert(candidates, p) end
	for _ = 1, math.min(CFG.STREAM_GRID_POINTS_PER_SCAN, #gridPoints) do
		gridIndex = gridIndex % #gridPoints + 1
		table.insert(candidates, gridPoints[gridIndex])
	end
	for i, pos in candidates do
		if i > CFG.STREAM_MAX_REQUESTS_PER_SCAN or not State.alive or not State.farmEnabled then
			return
		end
		local z = findZone(true)
		if z and findIslandPart(z) then return end
		setStatus(("Status: Locating island - loading area %d, %d"):format(math.floor(pos.X), math.floor(pos.Z)))
		requestStreamAround(pos)
	end
end
local landingCache: CFrame? = nil
local landingPart: BasePart? = nil
local function getIslandLandingCFrame(): CFrame?
	if DAGON_ISLAND_CFRAME then return DAGON_ISLAND_CFRAME end
	local zone = findZone()
	local island = zone and findIslandPart(zone)
	if not island then return nil end
	if landingCache and landingPart == island and island:IsDescendantOf(workspace) then
		return landingCache
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { island }
	local origin = island.Position + ISLAND_LAND_OFFSET
	local result = workspace:Raycast(origin + Vector3.new(0, 500, 0), Vector3.new(0, -1000, 0), params)
	local surface = if result
		then result.Position
		else origin + Vector3.new(0, island.Size.Y / 2, 0) -- fallback: top of the part's box
	landingCache = CFrame.new(surface + Vector3.new(0, ISLAND_LAND_HEIGHT, 0))
	landingPart = island
	State.lastLanding = landingCache
	print(("[DagonHub] Landing on %s at %s"):format(island:GetFullName(), tostring(landingCache.Position)))
	addKnownPosition(island.Position)
	shareIslandLive(island.Position)
	return landingCache
end
local function getRoot(): BasePart?
	local character = LocalPlayer.Character
	if not character then return nil end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return root :: BasePart
end
local function teleportIfFar(root: BasePart, target: CFrame, radius: number): boolean
	if (root.Position - target.Position).Magnitude <= radius then
		return false
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = target
	root.Anchored = false
	task.wait(TELEPORT_SETTLE_TIME)
	return true
end
local function findWorldsOpenButton(): GuiObject?
	local current: Instance? = PlayerGui
	for _, name in WORLDS_OPEN_BUTTON_PATH do
		current = current and current:FindFirstChild(name)
	end
	return current and current:IsA("GuiObject") and current :: GuiObject or nil
end
Builtin.worldsTab = function(name: string): boolean
	local wg = PlayerGui:FindFirstChild(WORLDS_GUI_NAME)
	local frame = wg and wg:FindFirstChild("WorldsFrame")
	local tab = frame and frame:FindFirstChild(name .. "Tab")
	if tab and tab:IsA("GuiObject") then
		clickAnywhere(tab)
		task.wait(0.6)
		return true
	end
	return false
end
local function findLobbyTeleportButton(): GuiObject?
	local worldsGui = PlayerGui:FindFirstChild(WORLDS_GUI_NAME)
	return worldsGui and findButtonNear(worldsGui, LOBBY_WORLD_NAME, WORLD_TELEPORT_BUTTON) or nil
end
Builtin.worldTeleportToLobby = function()
	local button = findLobbyTeleportButton()
	if not (button and isOnScreen(button)) then
		local openButton = findWorldsOpenButton()
		if openButton then
			print("[DagonHub] World Teleport: opening Worlds menu via " .. openButton:GetFullName())
			clickAnywhere(openButton)
			local deadline = os.clock() + WORLDS_MENU_OPEN_DELAY + 2
			task.wait(WORLDS_MENU_OPEN_DELAY)
			button = findLobbyTeleportButton()
			while not (button and isOnScreen(button)) and os.clock() < deadline do
				task.wait(0.25)
				button = findLobbyTeleportButton()
			end
		else
			warn("[DagonHub] World Teleport: Worlds button not found at PlayerGui."
				.. table.concat(WORLDS_OPEN_BUTTON_PATH, "."))
		end
	end
	if not button and Builtin.worldsTab("Worlds") then
		button = findLobbyTeleportButton()
	end
	if not button then
		warn(("[DagonHub] World Teleport: couldn't find %s > %q > %q. Press Scan Now."):format(
			WORLDS_GUI_NAME, LOBBY_WORLD_NAME, WORLD_TELEPORT_BUTTON))
		local root = getRoot()
		if LOBBY_CFRAME and root then
			teleportIfFar(root, LOBBY_CFRAME, LOBBY_TELEPORT_RADIUS)
		end
		return
	end
	print("[DagonHub] World Teleport: clicking " .. getClickable(button):GetFullName())
	clickAnywhere(button) -- still works if the menu didn't visibly open
	task.wait(1)
end
track(LocalPlayer.CharacterAdded:Connect(function()
	State.autoFishOn = nil
	State.autoFightOn = nil
	State.bestRodChecked = false
	if State.farmEnabled and State.wasOnIsland then
		print("[DagonHub] Respawned while farming - will check the island and go back")
	end
	if State.farmEnabled then
		setStatus("Status: Respawned - resuming...")
	end
end))
local runRaids, raidLoop, printRaidScan, raidNames, raidWindowLeft, learnRaidSpots, bossLoop
local function buildRaids()
State.raidsEnabled        = false
State.raidNightmare       = true
State.raidLogSignals      = false
State.raidActive          = false
State.raidStop            = false
State.raidWindowOpen      = false
State.raidOpenedAt        = -math.huge
State.raidsDoneThisWindow = false
State.raidCurrent         = ""
State.raidsCompleted      = 0
State.raidLastSignal      = "none yet"
State.raidSpotsCount      = 0
State.autoFightBoss       = false
local RAID_KEY     = normalize(CFG.RAID_KEYWORD)
local TELEPORT_KEY = normalize(WORLD_TELEPORT_BUTTON)
local NOT_OPEN_WORDS = { "Closed", "Opens in", "Open in", "Starts in", "Next raid", "Opening in" }
local function raidLog(msg: string)
	if State.raidLogSignals then
		print("[DagonHub][Raids] " .. msg)
	end
end
local function textSaysOpen(s: string): boolean
	local n = normalize(s)
	return string.find(n, RAID_KEY, 1, true) ~= nil
		and containsAny(n, CFG.RAID_OPEN_WORDS)
		and not containsAny(n, NOT_OPEN_WORDS)
end
local function findExactButton(label: string): GuiObject?
	local key = normalize(label)
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			if t and normalize(t) == key and isOnScreen(obj) then
				return obj
			end
		end
	end
	return nil
end
local function findVisibleText(phrases: { string }): string?
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			if t and t ~= "" and containsAny(normalize(t), phrases) and isOnScreen(obj) then
				return t
			end
		end
	end
	return nil
end
type RaidWorld = { name: string, button: GuiObject, card: Instance, cardText: string }
local function countTeleports(container: Instance): number
	local seen: { [Instance]: boolean } = {}
	local c = 0
	for _, d in container:GetDescendants() do
		local t = getText(d)
		if d:IsA("GuiObject") and t and normalize(t) == TELEPORT_KEY then
			local button = getClickable(d)
			if not seen[button] then
				seen[button] = true
				c += 1
			end
		end
	end
	return c
end
local function worldCardFor(teleportLabel: Instance, root: Instance): Instance
	local card: Instance = teleportLabel.Parent or teleportLabel
	local current: Instance? = teleportLabel.Parent
	while current and current ~= root do
		if countTeleports(current) > 1 then break end
		card = current
		current = current.Parent
	end
	return card
end
local function cardTitle(card: Instance, teleportLabel: GuiObject): string
	local skip = getClickable(teleportLabel)
	local best, bestSize = nil, -1
	for _, d in card:GetDescendants() do
		local t = getText(d)
		if t and d:IsA("GuiObject") and d ~= skip and not d:IsDescendantOf(skip) then
			local n = normalize(t)
			if n ~= "" and n ~= TELEPORT_KEY then
				local size = math.max(d.AbsoluteSize.Y, (d :: any).TextSize or 0)
				if size > bestSize then
					best, bestSize = t, size
				end
			end
		end
	end
	return best or card.Name
end
local lastRaidsTabClick = -math.huge
local function findRaidWorlds(retried: boolean?): { RaidWorld }
	local worldsGui = PlayerGui:FindFirstChild(WORLDS_GUI_NAME)
	if not worldsGui then return {} end
	local raids: { RaidWorld } = {}
	local seenButtons: { [Instance]: boolean } = {}
	for _, d in worldsGui:GetDescendants() do
		local t = getText(d)
		if d:IsA("GuiObject") and t and normalize(t) == TELEPORT_KEY and not seenButtons[getClickable(d)] then
			seenButtons[getClickable(d)] = true
			local card = worldCardFor(d, worldsGui)
			local texts = { card.Name }
			for _, x in card:GetDescendants() do
				local xt = getText(x)
				if xt and xt ~= "" then table.insert(texts, xt) end
			end
			local all = table.concat(texts, " | ")
			if string.find(normalize(all), RAID_KEY, 1, true) then
				table.insert(raids, { name = cardTitle(card, d), button = d, card = card, cardText = all })
			end
		end
	end
	local menu = worldsGui:FindFirstChild("WorldsFrame")
	local menuOpen = menu and menu:IsA("GuiObject") and menu.Visible
	if #raids == 0 and not retried and menuOpen and os.clock() - lastRaidsTabClick > 5 then
		lastRaidsTabClick = os.clock()
		if Builtin.worldsTab("Raids") then
			return findRaidWorlds(true)
		end
	end
	return raids
end
function raidNames(): string
	local names = {}
	for _, r in findRaidWorlds() do table.insert(names, r.name) end
	return #names > 0 and table.concat(names, ", ") or "none found"
end
local raidInstances: { Instance } = {}
local raidInstancesAt = -math.huge
local function refreshRaidInstances()
	if os.clock() - raidInstancesAt < 10 then return end
	raidInstancesAt = os.clock()
	table.clear(raidInstances)
	for _, root in { workspace, ReplicatedStorage } :: { Instance } do
		for i, d in root:GetDescendants() do
			local t = getText(d)
			if string.find(normalize(d.Name), RAID_KEY, 1, true)
				or (t and string.find(normalize(t), RAID_KEY, 1, true)) then
				table.insert(raidInstances, d)
			end
			if i % 4000 == 0 then task.wait() end
		end
	end
end
local function serialize(v: any, depth: number?): string
	depth = depth or 0
	if type(v) == "table" then
		if (depth :: number) > 3 then return "{...}" end
		local parts = {}
		for k, x in v do
			table.insert(parts, tostring(k) .. "=" .. serialize(x, (depth :: number) + 1))
			if #parts > 25 then table.insert(parts, "...") break end
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif typeof(v) == "Instance" then
		return v:GetFullName()
	end
	return tostring(v)
end
local function getRaidStatusFolder(): Instance?
	return ReplicatedStorage:FindFirstChild(CFG.RAID_STATUS_NAME)
end
local function raidStatusEntries(): { { any } }
	local entries = {}
	local folder = getRaidStatusFolder()
	if not folder then return entries end
	local function add(inst: Instance)
		if inst:IsA("ValueBase") then
			table.insert(entries, { inst:GetFullName(), inst.Name, (inst :: any).Value, inst })
		end
		for attr, value in inst:GetAttributes() do
			table.insert(entries, { inst:GetFullName() .. "@" .. attr, attr, value, inst })
		end
	end
	add(folder)
	for _, d in folder:GetDescendants() do add(d) end
	return entries
end
local function secondsFromNumber(n: number): number?
	if n > 1e9 then
		local left = n - workspace:GetServerTimeNow()
		if left > 0 and left < 6 * 3600 then return left end
		return nil
	end
	if n > 0 and n < 6 * 3600 then return n end
	return nil
end
local function readRaidStatus(): (boolean?, string?, number?, string)
	local isOpen: boolean? = nil
	local kind, secs, desc = nil, nil, ""
	local changesAt: number? = nil
	for _, e in raidStatusEntries() do
		local path, name, value = e[1], normalize(e[2]), e[3]
		local parentName = e[4].Parent and normalize(e[4].Name) or ""
		if type(value) == "boolean" and containsAny(name, { "Open", "Active", "Started", "Running" }) then
			isOpen = isOpen or value
			if value then desc = path .. "=true" end
		elseif type(value) == "string" and containsAny(normalize(value), { "Open", "Active" })
			and not containsAny(normalize(value), { "Closed", "Opens in" }) then
			isOpen = true
			desc = path .. "=" .. value
		elseif type(value) == "number" and name == "CHANGESAT" then
			changesAt = value
		elseif type(value) == "number" and not kind then
			local s = secondsFromNumber(value)
			if s then
				if containsAny(name, { "End", "Close", "Left", "Remain", "Expire" }) then
					kind, secs, desc = "ends", s, path .. "=" .. tostring(value)
				elseif containsAny(name, { "Open", "Start", "Next", "Spawn" })
					or containsAny(parentName, { "Next" }) then
					kind, secs, desc = "opens", s, path .. "=" .. tostring(value)
				end
			end
		end
	end
	if changesAt then
		local left = changesAt - workspace:GetServerTimeNow()
		if left > 0 then
			kind = if isOpen then "ends" else "opens"
			secs = left
			desc = ("RaidStatus ChangesAt (%s in %ds)"):format(kind, math.floor(left))
		end
	end
	if kind == "ends" and isOpen == nil then isOpen = true end
	return isOpen, kind, secs, desc
end
State.raidNotifyOpenAt = -math.huge
State.raidProgress = nil :: any
State.raidProgressAt = -math.huge
State.raidNotifyText = ""
do
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	for _, remoteName in CFG.RAID_LISTEN_REMOTES do
		local remote = remotes and remotes:FindFirstChild(remoteName)
		if remote and remote:IsA("RemoteEvent") then
			track(remote.OnClientEvent:Connect(function(...)
				local args = table.pack(...)
				local parts = {}
				for i = 1, args.n do parts[i] = serialize(args[i]) end
				local text = table.concat(parts, " | ")
				print(("[DagonHub][Raids] %s fired: %s"):format(remoteName, text))
				if remoteName == "RaidProgress" and type(args[1]) == "table" then
					State.raidProgress = args[1]
					State.raidProgressAt = os.clock()
				end
				if remoteName == CFG.RAID_NOTIFY_REMOTE then
					State.raidNotifyText = text
					local n = normalize(text)
					if containsAny(n, { "Open", "Start", "Spawn", "Begin" }) and not containsAny(n, { "Close", "Ended", "Over" }) then
						State.raidNotifyOpenAt = os.clock()
					end
				end
			end))
		end
	end
end
do
	local folder = getRaidStatusFolder()
	if folder then
		local function watch(inst: Instance)
			track(inst.AttributeChanged:Connect(function(attr)
				raidLog(("STATUS %s@%s = %s"):format(inst:GetFullName(), attr, serialize(inst:GetAttribute(attr))))
			end))
			if inst:IsA("ValueBase") then
				track((inst :: any).Changed:Connect(function(v)
					raidLog(("STATUS %s = %s"):format(inst:GetFullName(), serialize(v)))
				end))
			end
		end
		watch(folder)
		for _, d in folder:GetDescendants() do watch(d) end
		track(folder.DescendantAdded:Connect(function(d)
			raidLog(("STATUS ADDED %s [%s] %s"):format(d:GetFullName(), d.ClassName,
				d:IsA("ValueBase") and serialize((d :: any).Value) or ""))
			watch(d)
		end))
		track(folder.DescendantRemoving:Connect(function(d)
			raidLog(("STATUS REMOVED %s"):format(d:GetFullName()))
		end))
	else
		warn("[DagonHub] ReplicatedStorage." .. CFG.RAID_STATUS_NAME .. " not found")
	end
end
Builtin.raidOpenCheck = function(): (boolean, string)
	local statusOpen, _, _, statusDesc = readRaidStatus()
	if statusOpen then
		return true, "RaidStatus " .. statusDesc
	end
	if os.clock() - State.raidNotifyOpenAt < CFG.RAID_WINDOW_MINUTES * 60 then
		return true, "RaidNotify: " .. State.raidNotifyText
	end
	refreshRaidInstances()
	for _, root in { workspace, ReplicatedStorage } :: { Instance } do
		for attr, value in root:GetAttributes() do
			local n = normalize(attr)
			if value == true and string.find(n, RAID_KEY, 1, true) and containsAny(n, CFG.RAID_OPEN_WORDS) then
				return true, "attribute " .. root.Name .. "." .. attr
			end
		end
	end
	for _, inst in raidInstances do
		if inst.Parent then
			local n = normalize(inst.Name)
			if inst:IsA("BoolValue") and inst.Value and containsAny(n, CFG.RAID_OPEN_WORDS) then
				return true, "BoolValue " .. inst:GetFullName()
			end
			for attr, value in inst:GetAttributes() do
				if value == true and containsAny(normalize(attr), CFG.RAID_OPEN_WORDS) then
					return true, "attribute " .. inst:GetFullName() .. "." .. attr
				end
			end
			local t = getText(inst)
			if t and textSaysOpen(t) then
				return true, ("text %q at %s"):format(t, inst:GetFullName())
			end
		end
	end
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			if t and textSaysOpen(t) and isOnScreen(obj) and not obj:FindFirstAncestor("TeleportTransitionGui") then
				return true, ("screen text %q"):format(t)
			end
		end
	end
	for _, r in findRaidWorlds() do
		if textSaysOpen(r.cardText) then
			return true, "WorldsGui card " .. r.name
		end
	end
	return false, ""
end
local function describeValue(inst: Instance): string
	local ok, v = pcall(function() return (inst :: any).Value end)
	return ok and tostring(v) or ""
end
local function watchRaidInstance(inst: Instance)
	track(inst.AttributeChanged:Connect(function(attr)
		raidLog(("ATTRIBUTE %s.%s = %s"):format(inst:GetFullName(), attr, tostring(inst:GetAttribute(attr))))
	end))
	if inst:IsA("ValueBase") then
		track((inst :: any).Changed:Connect(function(v)
			raidLog(("VALUE %s = %s"):format(inst:GetFullName(), tostring(v)))
		end))
	end
end
local function isRaidNamed(inst: Instance): boolean
	return string.find(normalize(inst.Name), RAID_KEY, 1, true) ~= nil
end
for _, root in { workspace, ReplicatedStorage } :: { Instance } do
	track(root.AttributeChanged:Connect(function(attr)
		if string.find(normalize(attr), RAID_KEY, 1, true) then
			raidLog(("ATTRIBUTE %s.%s = %s"):format(root.Name, attr, tostring(root:GetAttribute(attr))))
		end
	end))
	track(root.DescendantAdded:Connect(function(inst)
		if isRaidNamed(inst) then
			raidLog(("ADDED %s [%s] %s"):format(inst:GetFullName(), inst.ClassName, describeValue(inst)))
			watchRaidInstance(inst)
		end
	end))
	track(root.DescendantRemoving:Connect(function(inst)
		if isRaidNamed(inst) then
			raidLog(("REMOVED %s [%s]"):format(inst:GetFullName(), inst.ClassName))
		end
	end))
	task.spawn(function()
		for i, inst in root:GetDescendants() do
			if isRaidNamed(inst) then watchRaidInstance(inst) end
			if i % 4000 == 0 then task.wait() end
		end
	end)
end
local seenRaidTexts: { [Instance]: string } = {}
task.spawn(function()
	while State.alive do
		if State.raidLogSignals then
			local own = PlayerGui:FindFirstChild(GUI_NAME)
			for _, root in { PlayerGui, workspace } :: { Instance } do
				for i, obj in root:GetDescendants() do
					if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
						local t = getText(obj)
						if t and string.find(normalize(t), RAID_KEY, 1, true) then
							local shape = string.gsub(normalize(t), "%d", "")
							if seenRaidTexts[obj] ~= shape then
								if seenRaidTexts[obj] ~= nil or isOnScreen(obj) or root == workspace then
									raidLog(("TEXT %q at %s"):format(t, obj:GetFullName()))
								end
								seenRaidTexts[obj] = shape
							end
						end
					end
					if i % 4000 == 0 then task.wait() end
				end
			end
		end
		task.wait(5)
	end
end)
local ENDS_WORDS  = { "Ends in", "Closes in", "Time left", "Remaining", "Ending in" }
local OPENS_WORDS = { "Opens in", "Open in", "Starts in", "Next raid", "Opening in", "Spawns in" }
local function parseClock(s: string): number?
	local h, m, sec = string.match(s, "(%d+):(%d%d):(%d%d)")
	if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(sec) end
	local m2, s2 = string.match(s, "(%d+):(%d%d)")
	if m2 then return tonumber(m2) * 60 + tonumber(s2) end
	local u = string.lower(s)
	local hh = tonumber(string.match(u, "(%d+)%s*h"))
	local mm = tonumber(string.match(u, "(%d+)%s*m"))
	local ss = tonumber(string.match(u, "(%d+)%s*s"))
	if hh or mm or ss then
		return (hh or 0) * 3600 + (mm or 0) * 60 + (ss or 0)
	end
	return nil
end
local function readRaidTimer(): (string?, number?, string?, string?)
	local _, statusKind, statusSecs, statusDesc = readRaidStatus()
	if statusKind then
		return statusKind, statusSecs, statusDesc, "ReplicatedStorage." .. CFG.RAID_STATUS_NAME
	end
	refreshRaidInstances()
	local candidates: { Instance } = {}
	for _, inst in raidInstances do table.insert(candidates, inst) end
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own))
			and not obj:FindFirstAncestor("TeleportTransitionGui") then
			local t = getText(obj)
			if t and string.find(normalize(t), RAID_KEY, 1, true) then
				table.insert(candidates, obj)
			end
		end
	end
	for _, inst in candidates do
		local t = inst.Parent and getText(inst)
		if t then
			local n = normalize(t)
			if string.find(n, RAID_KEY, 1, true) then
				local secs = parseClock(t)
				if secs then
					if containsAny(n, ENDS_WORDS) then
						return "ends", secs, t, inst:GetFullName()
					elseif containsAny(n, OPENS_WORDS) then
						return "opens", secs, t, inst:GetFullName()
					end
				end
			end
		end
	end
	return nil, nil, nil, nil
end
State.raidTimerKind    = nil :: string?
State.raidTimerSeconds = 0
State.raidTimerReadAt  = -math.huge
State.raidTimerText    = ""
State.raidTimerSource  = ""
local function updateRaidTimer()
	local kind, secs, t, source = readRaidTimer()
	if kind then
		if source ~= State.raidTimerSource then
			raidLog(("Timer found: %q at %s"):format(tostring(t), tostring(source)))
		end
		State.raidTimerKind = kind
		State.raidTimerSeconds = secs :: number
		State.raidTimerReadAt = os.clock()
		State.raidTimerText = t :: string
		State.raidTimerSource = source :: string
	end
end
local function timerSecondsLeft(kind: string): number?
	if State.raidTimerKind ~= kind then return nil end
	local age = os.clock() - State.raidTimerReadAt
	if age > 60 then return nil end
	return math.max(0, State.raidTimerSeconds - age)
end
Builtin.raidTimer = function(): (string?, number?, string)
	local ends = timerSecondsLeft("ends")
	if ends then return "ends", ends, State.raidTimerText end
	local opens = timerSecondsLeft("opens")
	if opens then return "opens", opens, State.raidTimerText end
	return nil, nil, State.raidTimerText
end
function raidWindowLeft(): number
	local ends = timerSecondsLeft("ends")
	if ends then return ends end -- the game's own "Raid ends in" countdown
	return CFG.RAID_WINDOW_MINUTES * 60 - (os.clock() - State.raidOpenedAt)
end
local function teleportToRaid(raid: RaidWorld): RaidWorld
	if not isOnScreen(raid.button) and not execGetConnections then
		local openButton = findWorldsOpenButton()
		if openButton then
			clickAnywhere(openButton)
			task.wait(WORLDS_MENU_OPEN_DELAY)
		end
	end
	for _, fresh in findRaidWorlds() do
		if fresh.name == raid.name then raid = fresh break end
	end
	local root = getRoot()
	local before = root and root.Position
	raidLog("Teleporting to " .. raid.name .. " via " .. getClickable(raid.button):GetFullName())
	clickAnywhere(raid.button)
	task.wait(CFG.RAID_LOAD_WAIT)
	local after = getRoot()
	if before and after and (after.Position - before).Magnitude < 30 then
		warn("[DagonHub] Teleport to " .. raid.name .. " didn't seem to move us - trying to fight anyway")
	end
	return raid
end
local function raidBossActive(): boolean
	return findRaidAuto() ~= nil or findBossPanel() ~= nil
end
local HttpService = game:GetService("HttpService")
local fileEnv = getfenv() :: any
local raidSpots: { [string]: any } = {}
local function cfToList(cf: CFrame): { number }
	return { cf:GetComponents() }
end
local function listToCf(t: any): CFrame?
	if type(t) == "table" and #t == 12 then
		return CFrame.new(table.unpack(t))
	end
	return nil
end
local function countSpots()
	local n = 0
	for _ in raidSpots do n += 1 end
	State.raidSpotsCount = n
end
local function saveRaidSpots()
	countSpots()
	if type(fileEnv.writefile) ~= "function" then return end
	pcall(function()
		fileEnv.writefile(CFG.RAID_SPOTS_PATH, HttpService:JSONEncode(raidSpots))
	end)
end
do
	if type(fileEnv.readfile) == "function" and type(fileEnv.isfile) == "function" then
		pcall(function()
			if fileEnv.isfile(CFG.RAID_SPOTS_PATH) then
				local data = HttpService:JSONDecode(fileEnv.readfile(CFG.RAID_SPOTS_PATH))
				if type(data) == "table" then raidSpots = data end
			end
		end)
	end
	countSpots()
end
local function getSpot(name: string): any
	return raidSpots[normalize(name)]
end
local function recordSpot(name: string, bossPart: BasePart?)
	local root = getRoot()
	local entry = getSpot(name) or { name = name }
	if root then entry.arrival = cfToList(root.CFrame) end
	if bossPart then
		entry.boss = cfToList(bossPart.CFrame)
		local model = bossPart:FindFirstAncestorWhichIsA("Model")
		if model and model ~= workspace then entry.bossNpc = model.Name end
	end
	raidSpots[normalize(name)] = entry
	saveRaidSpots()
	raidLog(("Saved spot for %s: arrival %s, boss %s"):format(name,
		root and tostring(root.Position) or "?", bossPart and tostring(bossPart.Position) or "not seen"))
end
local function rememberBoss(name: string, bossPart: BasePart)
	local entry = getSpot(name)
	local saved = entry and listToCf(entry.boss)
	if not saved or (saved.Position - bossPart.Position).Magnitude > 5 then
		recordSpot(name, bossPart)
	end
end
local function savedBossCFrame(name: string): CFrame?
	local entry = getSpot(name)
	return entry and listToCf(entry.boss) or nil
end
local function frontOf(cf: CFrame): CFrame
	local pos = cf.Position + cf.LookVector * CFG.RAID_BOSS_DISTANCE
	return CFrame.lookAt(pos, Vector3.new(cf.Position.X, pos.Y, cf.Position.Z))
end
local function goToRaid(raid: any): any
	if not raid.button then
		for _, fresh in findRaidWorlds() do
			if normalize(fresh.name) == normalize(raid.name) then raid = fresh break end
		end
	end
	if not raid.button then
		local openButton = findWorldsOpenButton()
		if openButton then
			clickAnywhere(openButton)
			task.wait(WORLDS_MENU_OPEN_DELAY)
			for _, fresh in findRaidWorlds() do
				if normalize(fresh.name) == normalize(raid.name) then raid = fresh break end
			end
		end
	end
	if raid.button then
		local fresh = teleportToRaid(raid)
		local entry = getSpot(fresh.name)
		if not (entry and entry.arrival) then recordSpot(fresh.name, nil) end
		return fresh
	end
	warn("[DagonHub] No Enter button for " .. tostring(raid.name) .. " in WorldsGui")
	return raid
end
local execFirePrompt = (getfenv() :: any).fireproximityprompt
local execFireClick  = (getfenv() :: any).fireclickdetector
local function raidBossName(raidName: string): string
	return (string.gsub(raidName, "%s*[Rr][Aa][Ii][Dd]%s*$", ""))
end
local function partOf(inst: Instance?): BasePart?
	if not inst then return nil end
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart
			or inst:FindFirstChild("HumanoidRootPart") :: BasePart?
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end
local function hasRaidSign(model: Instance): boolean
	for _, d in model:GetDescendants() do
		if d:IsA("TextLabel") then
			local n = normalize(d.Text)
			if string.find(n, "RAIDENDSIN", 1, true) or n == "RAIDBOSS" then
				return true
			end
		end
	end
	return false
end
local function bossRoot(model: Instance): BasePart?
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then return hrp end
	return partOf(model)
end
local function findRaidBoss(raidName: string): (BasePart?, Instance?)
	local npcs = workspace:FindFirstChild(CFG.RAID_NPC_FOLDER)
	local entry = raidName ~= "" and getSpot(raidName) or nil
	if entry and entry.bossNpc then
		local m = (npcs and npcs:FindFirstChild(entry.bossNpc)) or workspace:FindFirstChild(entry.bossNpc, true)
		local p = m and bossRoot(m)
		if p then return p, m end
	end
	local key = raidName ~= "" and normalize(raidBossName(raidName)) or nil
	local root = getRoot()
	local best: BasePart?, bestModel: Instance?, bestDist = nil, nil, math.huge
	local pool = if npcs then npcs:GetChildren() else workspace:GetDescendants()
	for i, m in pool do
		if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then
			if key and normalize(m.Name) == key then
				local p = bossRoot(m)
				if p then return p, m end
			end
			if hasRaidSign(m) then
				local p = bossRoot(m)
				if p then
					local d = root and (p.Position - root.Position).Magnitude or 0
					if d < bestDist then
						best, bestModel, bestDist = p, m, d
					end
				end
			end
		end
		if i % 2000 == 0 then task.wait() end
	end
	if best and bestDist <= CFG.RAID_BOSS_SEARCH_RADIUS then
		return best, bestModel
	end
	return nil, nil
end
local function teleportInFrontOf(bossPart: BasePart)
	local root = getRoot()
	if not root then return end
	teleportIfFar(root, frontOf(bossPart.CFrame), CFG.RAID_BOSS_DISTANCE)
end
local function openBossPanel(bossPart: BasePart, bossModel: Instance?): boolean
	if findExactButton(CFG.RAID_FIGHT_BUTTON) then return true end
	local prompt: ProximityPrompt? = nil
	local clicker: ClickDetector? = nil
	local searchIn: { Instance } = {}
	if bossModel then table.insert(searchIn, bossModel) end
	local params = OverlapParams.new()
	for _, part in workspace:GetPartBoundsInRadius(bossPart.Position, 30, params) do
		table.insert(searchIn, part)
	end
	for _, container in searchIn do
		prompt = prompt or container:FindFirstChildWhichIsA("ProximityPrompt", true)
		clicker = clicker or container:FindFirstChildWhichIsA("ClickDetector", true)
		if prompt and clicker then break end
	end
	if prompt then
		raidLog("Opening boss panel via ProximityPrompt " .. prompt:GetFullName())
		local fired = false
		if execFirePrompt then
			fired = pcall(execFirePrompt, prompt)
		end
		if not fired then
			pcall(function()
				prompt:InputHoldBegin()
				task.wait(prompt.HoldDuration + 0.1)
				prompt:InputHoldEnd()
			end)
		end
	elseif clicker and execFireClick then
		raidLog("Opening boss panel via ClickDetector " .. clicker:GetFullName())
		pcall(execFireClick, clicker)
	end
	local deadline = os.clock() + 3
	while os.clock() < deadline do
		if findExactButton(CFG.RAID_FIGHT_BUTTON) then return true end
		task.wait(0.2)
	end
	return false
end
local function raidPhasesCleared(): boolean
	if not CFG.RAID_STOP_WHEN_CLEARED then return false end
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	local count = 0
	for _, obj in visibleGuiDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) then
			local t = getText(obj)
			if t and containsAny(normalize(t), CFG.RAID_CLEARED_WORDS) and isOnScreen(obj) then
				count += 1
			end
		end
	end
	return count >= CFG.RAID_PHASE_COUNT
end
local function fightRaid(raid: RaidWorld, forced: boolean): string
	local bossName = raidBossName(raid.name)
	local failedClicks = 0
	local bossMissingSince: number? = nil
	local lastReopen = -math.huge
	local fights = 0
	State.phase = "RaidStarting"
	while State.alive and not State.raidStop do
		if not forced and raidWindowLeft() <= 0 then
			return "raid window ended"
		end
		local done = findVisibleText(CFG.RAID_DONE_TEXTS)
		if done then
			return ("game says %q"):format(done)
		end
		local prog = State.raidProgress
		if prog and os.clock() - State.raidProgressAt < 900 then
			local id = normalize(tostring(prog.raidId or ""))
			local entry = getSpot(raid.name)
			local mine = raid.name == "" or id == ""
				or string.find(normalize(raid.name), id, 1, true) ~= nil
				or (entry and entry.bossNpc and normalize(entry.bossNpc) == id)
			if mine then
				if prog.completed == true then
					return "raid completed (all phases cleared)"
				end
				if type(prog.lockReasons) == "table" and next(prog.lockReasons) ~= nil then
					return "locked: " .. serialize(prog.lockReasons)
				end
				if prog.isOpen == false then
					return "raid closed"
				end
			end
		end
		local fightButton = findExactButton(CFG.RAID_FIGHT_BUTTON)
		if fightButton then
			if raidPhasesCleared() then
				return "all phases cleared"
			end
			if State.raidNightmare then
				local difficulty = findExactButton(CFG.RAID_DIFFICULTY)
				if difficulty then
					clickGui(difficulty)
					task.wait(0.25)
				end
			end
			clickGui(fightButton)
			fights += 1
			setStatus(("Raid: %s - Fight #%d%s"):format(bossName, fights, State.raidNightmare and " (Nightmare)" or ""))
			task.wait(CFG.RAID_FIGHT_CHECK_DELAY)
			if findExactButton(CFG.RAID_FIGHT_BUTTON) then
				failedClicks += 1
				raidLog(("%s: Fight didn't start (%d/%d)"):format(bossName, failedClicks, CFG.RAID_MAX_START_FAILS))
				if failedClicks >= CFG.RAID_MAX_START_FAILS then
					return "can't fight any more (Fight does nothing)"
				end
			else
				failedClicks = 0
				State.phase = "RaidFighting"
			end
		else
			local auto = findRaidAuto()
			if auto then
				setGuiToggle(auto, true, "fight")
			end
			if os.clock() - lastReopen > CFG.RAID_REOPEN_INTERVAL then
				lastReopen = os.clock()
				local bossPart, bossModel = findRaidBoss(raid.name)
				if not bossPart then
					local saved = savedBossCFrame(raid.name)
					local root = getRoot()
					if saved and root then
						requestStreamAround(saved.Position)
						teleportIfFar(root, frontOf(saved), CFG.RAID_BOSS_DISTANCE)
						task.wait(0.5)
						bossPart, bossModel = findRaidBoss(raid.name)
					end
				end
				if bossPart then
					bossMissingSince = nil
					rememberBoss(raid.name, bossPart)
					teleportInFrontOf(bossPart)
					if not openBossPanel(bossPart, bossModel) then
						setStatus(("Raid: %s - fighting / waiting for panel"):format(bossName))
					end
				else
					bossMissingSince = bossMissingSince or os.clock()
					setStatus(("Raid: looking for %s..."):format(bossName))
					if os.clock() - (bossMissingSince :: number) > CFG.RAID_BOSS_MISSING_LIMIT then
						return "boss not found (raid closed?)"
					end
				end
			end
			task.wait(0.5)
		end
	end
	return "stopped"
end
function learnRaidSpots(force: boolean)
	if State.raidActive then return end
	local raids = findRaidWorlds()
	if #raids == 0 then
		local openButton = findWorldsOpenButton()
		if openButton then
			clickAnywhere(openButton)
			task.wait(WORLDS_MENU_OPEN_DELAY)
			raids = findRaidWorlds()
		end
	end
	local waitUntil = os.clock() + 4
	while #raids == 0 and os.clock() < waitUntil do
		task.wait(0.5)
		raids = findRaidWorlds()
	end
	local todo = {}
	for _, r in raids do
		local entry = getSpot(r.name)
		if force or not (entry and entry.arrival) then
			table.insert(todo, r)
		end
	end
	if #todo == 0 then
		raidLog(("Raid spots already saved (%d) - no learning trip needed"):format(State.raidSpotsCount))
		if not State.lobbySpawn and not LOBBY_CFRAME then
			State.raidActive = true
			Builtin.learnLobbySpawn()
			State.phase = "Waiting"
			State.raidActive = false
		end
		return
	end
	State.raidActive = true
	State.raidStop = false
	local root = getRoot()
	local home = root and root.CFrame
	local humanoid = root and root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	if home and humanoid and humanoid.FloorMaterial ~= Enum.Material.Water
		and humanoid:GetState() ~= Enum.HumanoidStateType.Swimming and Builtin.saveLobbySpot then
		Builtin.saveLobbySpot(home)
	end
	for i, raid in todo do
		if not State.alive or State.raidStop then break end
		setStatus(("Learning raid spots %d/%d: %s"):format(i, #todo, raid.name))
		local fresh = teleportToRaid(raid)
		task.wait(1)
		local bossPart = findRaidBoss(fresh.name)
		recordSpot(fresh.name, bossPart)
	end
	Builtin.learnLobbySpawn()
	State.phase = "Waiting"
	State.raidActive = false
	setStatus(("Raid spots saved: %d"):format(State.raidSpotsCount))
end
local RAID_NPC_BY_ID: { [string]: string } = { soul_king = "Yhwach", destroyer_cat = "Beerus", chopstick_saint = "Reid" }
local raidProgressLast: any = nil
local raidBattleStartedAt = -math.huge
local raidProgressAt = -math.huge
local raidBusyUntil = -math.huge      -- "Finish your current battle first!" -> wait before asking again
local battleEndedAt = -math.huge
local raidAlreadyDone = false -- "YOU ALREADY DEFEATED ... THIS RAID. COME BACK NEXT TIME."
local raidDoneThisCycle: { [string]: any } = {}
local raidCycle: any = nil
do
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local prog = rem and rem:FindFirstChild("RaidProgress")
	if prog and prog:IsA("RemoteEvent") then
		track(prog.OnClientEvent:Connect(function(data)
			if type(data) == "table" then
				raidProgressLast = data
				raidProgressAt = os.clock()
				if data.cycleId then raidCycle = data.cycleId end
				local done = data.completedRaidId or (data.completed == true and data.raidId)
				if done then raidDoneThisCycle[tostring(done)] = data.cycleId or true end
			end
		end))
	end
	for _, pair in { { "RaidBattleStarted", "start" }, { "BattleEnd", "end" } } do
		local r = rem and rem:FindFirstChild(pair[1])
		if r and r:IsA("RemoteEvent") then
			track(r.OnClientEvent:Connect(function()
				if pair[2] == "start" then raidBattleStartedAt = os.clock() else battleEndedAt = os.clock() end
			end))
		end
	end
	local notify = rem and rem:FindFirstChild("RaidNotify")
	if notify and notify:IsA("RemoteEvent") then
		track(notify.OnClientEvent:Connect(function(msg)
			local up = string.upper(tostring(msg))
			if string.find(up, "ALREADY DEFEATED", 1, true) then raidAlreadyDone = true end
			if string.find(up, "FINISH YOUR CURRENT BATTLE", 1, true) then raidBusyUntil = os.clock() + 6 end
		end))
	end
	local gm = rem and rem:FindFirstChild("GlobalMessage")
	if gm and gm:IsA("RemoteEvent") then
		track(gm.OnClientEvent:Connect(function(...)
			for _, v in { ... } do
				if type(v) == "string" and string.find(string.upper(v), "ALREADY DEFEATED", 1, true) then raidAlreadyDone = true end
			end
		end))
	end
end
local function raidPanelSaysDefeated(): boolean
	for _, sg in PlayerGui:GetChildren() do
		if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
			for _, d in sg:GetDescendants() do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and normalize(d.Text) == "DEFEATED" then
					local ok, shown = pcall(isOnScreen, d)
					if ok and shown then return true end
				end
			end
		end
	end
	return false
end
local function closeRaidWindow()
	for _, sg in PlayerGui:GetChildren() do
		if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
			local enemy, leave = nil, nil
			for _, d in sg:GetDescendants() do
				if d:IsA("GuiObject") and d.Visible then
					local t = getText(d)
					if t then
						local n = normalize(t)
						if n == "ENEMY" then enemy = d end
						if n == "LEAVE" then leave = d end
					end
				end
			end
			if enemy and leave and isOnScreen(leave) then
				clickAnywhere(getClickable(leave))
				task.wait(0.3)
				if isOnScreen(enemy) then
					local top: Instance = enemy
					while top.Parent and top.Parent ~= sg do top = top.Parent end
					if top:IsA("GuiObject") then top.Visible = false end
				end
				raidLog("Closed the raid window")
			end
		end
	end
end
CFG.RAID_PRIORITY = CFG.RAID_PRIORITY or ""
local function sortByPriority(ids: { string }): { string }
	local rank: { [string]: number } = {}
	local i = 0
	for w in string.gmatch(string.lower(CFG.RAID_PRIORITY or ""), "[^,%s]+") do
		i += 1
		rank[w] = rank[w] or i
	end
	table.sort(ids, function(a, b)
		local ra, rb = rank[string.lower(a)] or 1000, rank[string.lower(b)] or 1000
		if ra ~= rb then return ra < rb end
		return a < b
	end)
	return ids
end
local function readyRaidIds(): { string }
	local ids = {}
	local status = ReplicatedStorage:FindFirstChild("RaidStatus")
	if status then
		for k, v in status:GetAttributes() do
			local id = string.match(k, "^Ready_(.+)$")
			if id and v == true then table.insert(ids, id) end
		end
	end
	table.sort(ids)
	return ids
end
local lastRaidDialog: string? = nil
local listenForDialog = false
local listenForBattleEnd = false -- true while a raid runs: catches the game saying "my battle screen is done"
local battleViewDoneAt = -math.huge -- SyncInBattle(false): the server won't start the next phase before this
local raidDialogHooked = false
local function hookRaidDialog()
	if raidDialogHooked then return end
	local env = getfenv() :: any
	local hookmeta, getnc = env.hookmetamethod, env.getnamecallmethod
	if type(hookmeta) ~= "function" or type(getnc) ~= "function" then return end
	raidDialogHooked = true
	local original
	original = hookmeta(game, "__namecall", function(self, ...)
		if (listenForDialog or listenForBattleEnd) and getnc() == "FireServer" and typeof(self) == "Instance" then
			local nm = self.Name
			if nm == "OpenNPCDialog" and listenForDialog then
				local arg = ...
				if type(arg) == "string" then lastRaidDialog = arg end
			elseif nm == "SyncInBattle" and listenForBattleEnd then
				local arg = ...
				if arg == false then battleViewDoneAt = os.clock() end
			end
		end
		return original(self, ...)
	end)
end
local function currentRaidBoss(): Model?
	local npcs = workspace:FindFirstChild("NPCs")
	if not npcs then return nil end
	local root = getRoot()
	local best, bestD = nil, math.huge
	for _, m in npcs:GetChildren() do
		if m:IsA("Model") and hasRaidSign(m) then
			local p = bossRoot(m)
			local d = (p and root) and (p.Position - root.Position).Magnitude or 0
			if d < bestD then best, bestD = m, d end
		end
	end
	return best
end
local function raidWorldName(id: string): string
	if id == "soul_king" then return "RaidWorld" end
	local parts = {}
	for w in string.gmatch(id, "[^_]+") do
		table.insert(parts, string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2))
	end
	return "RaidWorld_" .. table.concat(parts)
end
local bossSpots: { [string]: CFrame } = {}
local function saveBossSpots()
	local env = getfenv() :: any
	local out = {}
	for id, cf in bossSpots do out[id] = { cf:GetComponents() } end
	pcall(function() env.writefile("DagonHub/raid_boss_spots.json", game:GetService("HttpService"):JSONEncode(out)) end)
end
pcall(function()
	local env = getfenv() :: any
	if type(env.isfile) == "function" and env.isfile("DagonHub/raid_boss_spots.json") then
		for id, t in game:GetService("HttpService"):JSONDecode(env.readfile("DagonHub/raid_boss_spots.json")) do
			bossSpots[id] = CFrame.new(table.unpack(t))
		end
	end
end)
local KNOWN_BOSS_SPOTS = {
	soul_king = CFrame.lookAt(Vector3.new(-9886, 180, 2359), Vector3.new(-9880, 180, 2359)),
	beerus = CFrame.lookAt(Vector3.new(-9928, 403, 24996), Vector3.new(-9922, 403, 24996)),
	reid = CFrame.lookAt(Vector3.new(-9928, 415, 33000), Vector3.new(-9922, 415, 33000)),
	guts = CFrame.lookAt(Vector3.new(99940, 13, 5118), Vector3.new(99941, 13, 5124)),
	meliodas = CFrame.lookAt(Vector3.new(-10036, 420, 41045), Vector3.new(-10042, 420, 41045)),
}
for id, cf in KNOWN_BOSS_SPOTS do
	if not bossSpots[id] then bossSpots[id] = cf end
end
Builtin.runRaidsNew = function(forced: boolean?): boolean
	local rem = ReplicatedStorage:FindFirstChild("Remotes")
	local toWorld = rem and rem:FindFirstChild("TeleportToWorld")
	local start = rem and rem:FindFirstChild("StartRaidBattle")
	if not (toWorld and start) then return false end
	State.raidActive = true
	State.raidStop = false
	setAutoFish(false, true)
	setAutoFight(false, true)
	local env = getfenv() :: any
	if Builtin.useTeam then Builtin.useTeam("raid") end
	local ids = sortByPriority(readyRaidIds())
	if #ids == 0 then ids = { "soul_king" } end
	raidLog("Raid order: " .. table.concat(ids, ", "))
	for _, wantId in ids do
		if State.raidStop or not State.alive then break end
		if raidCycle and raidDoneThisCycle[wantId] == raidCycle then
			raidLog(wantId .. " already defeated this raid - skipping")
			continue
		end
		local npc: Model? = nil
		local saved = bossSpots[wantId]
		if saved then
			local root0 = getRoot()
			if root0 then
				raidLog(("Raid %s: straight to the boss"):format(wantId))
				root0.AssemblyLinearVelocity = Vector3.zero
				root0.Anchored = true
				root0.CFrame = saved
				requestStreamAround(saved.Position)
				local t0 = os.clock() + 5
				repeat npc = currentRaidBoss() if not npc then task.wait(0.25) end until npc or os.clock() > t0
				root0.Anchored = false
				if npc then
					local bp = bossRoot(npc :: Model)
					if not bp or (bp.Position - saved.Position).Magnitude > 60 then npc = nil end -- that's another raid's boss
				end
			end
		end
		if not npc then
			raidLog(("Raid %s: going to %s"):format(wantId, raidWorldName(wantId)))
			pcall(function() toWorld:FireServer(raidWorldName(wantId)) end)
			task.wait(3)
			local t = os.clock() + 12
			repeat npc = currentRaidBoss() if not npc then task.wait(0.5) end until npc or os.clock() > t
		end
		if not npc then
			raidLog("No raid boss found for " .. wantId .. " - skipping")
			continue
		end
		local bossPart = bossRoot(npc :: Model)
		local root = getRoot()
		if bossPart and root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.lookAt((bossPart.CFrame * CFrame.new(0, 0, -6)).Position, bossPart.Position)
			if not bossSpots[wantId] or (bossSpots[wantId].Position - root.Position).Magnitude > 5 then
				bossSpots[wantId] = root.CFrame
				saveBossSpots()
			end
			task.wait(0.5)
		end
		local preAsked: number? = nil
		raidAlreadyDone = false
		do
			while os.clock() < raidBusyUntil and not State.raidStop and State.alive do task.wait(0.25) end
			hookRaidDialog()
			listenForBattleEnd = true
			local askedDirect = os.clock()
			pcall(function() start:FireServer(wantId) end)
			local by = os.clock() + 4
			while os.clock() < by and raidBattleStartedAt < askedDirect and not raidAlreadyDone do task.wait(0.1) end
			if raidBattleStartedAt >= askedDirect then
				preAsked = askedDirect
				raidLog(("Started %s directly - no raid window"):format(wantId))
			else
				listenForBattleEnd = false
			end
		end
		lastRaidDialog = nil
		if not preAsked and not raidAlreadyDone then
			hookRaidDialog()
			listenForDialog = true
			local prompt = (npc :: Model):FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt and type(env.fireproximityprompt) == "function" then pcall(env.fireproximityprompt, prompt) end
			task.wait(1)
			listenForDialog = false
		end
		local id = (lastRaidDialog and string.match(lastRaidDialog, "^raid_(.+)_npc$")) or wantId
		raidLog(("Fighting %s (raid %s)"):format((npc :: Model).Name, id))
		setStatus("Status: Raid - fighting " .. (npc :: Model).Name)
		raidProgressLast = nil
		if raidAlreadyDone then
			raidLog(id .. " - the server says it's already defeated this raid, next one")
			raidDoneThisCycle[id] = raidCycle or true
			continue
		end
		if raidPanelSaysDefeated() then
			raidLog(id .. " shows Defeated - already beaten this raid, next one")
			raidDoneThisCycle[id] = raidCycle or true
			closeRaidWindow()
			continue
		end
		local deadline = os.clock() + 300
		while not State.raidStop and State.alive and os.clock() < deadline and (npc :: Model).Parent do
			while os.clock() < raidBusyUntil and not State.raidStop and State.alive do task.wait(0.25) end
			if raidPanelSaysDefeated() then
				raidAlreadyDone = true -- the window shows "Defeated": nothing left to fight here
			else
				hookRaidDialog()
				listenForBattleEnd = true -- listen BEFORE asking: with "Auto Hide Battle" the game reports right away
			end
			local askedAt = os.clock()
			if preAsked then
				askedAt = preAsked
				preAsked = nil
			elseif not raidAlreadyDone then
				pcall(function() start:FireServer(id) end)
			end
			local startedBy = os.clock() + 8
			while os.clock() < startedBy and raidBattleStartedAt < askedAt and not raidAlreadyDone do task.wait(0.1) end
			if raidBattleStartedAt < askedAt and not raidAlreadyDone and bossSpots[wantId] then
				raidLog(("Raid %s didn't start from the direct spot - using the world teleport"):format(id))
				bossSpots[wantId] = nil
				saveBossSpots()
				pcall(function() toWorld:FireServer(raidWorldName(wantId)) end)
				task.wait(4)
				local again = currentRaidBoss()
				local bp2 = again and bossRoot(again)
				local root2 = getRoot()
				if bp2 and root2 then
					root2.CFrame = CFrame.lookAt((bp2.CFrame * CFrame.new(0, 0, -6)).Position, bp2.Position)
					local pr = again:FindFirstChildWhichIsA("ProximityPrompt", true)
					if pr and type(env.fireproximityprompt) == "function" then pcall(env.fireproximityprompt, pr) end
					task.wait(1)
				end
				continue
			end
			if raidBattleStartedAt >= askedAt then
				local endBy = os.clock() + 240
				local startedAt = raidBattleStartedAt
				while os.clock() < endBy and not State.raidStop and State.alive do
					if raidDialogHooked and battleViewDoneAt > askedAt then break end
					if raidProgressAt > startedAt + 0.05 and os.clock() - raidProgressAt > (if raidDialogHooked then 15 else 3) then break end
					if raidAlreadyDone or raidPanelSaysDefeated() then break end
					task.wait(0.2)
				end
				listenForBattleEnd = false
				task.wait(0.6)
			elseif not raidAlreadyDone then
				task.wait(4)
			end
			if raidAlreadyDone or raidPanelSaysDefeated() then
				raidLog(id .. " already defeated this raid - next one")
				raidDoneThisCycle[id] = raidCycle or true
				closeRaidWindow()
				break
			end
			local p = raidProgressLast
			if p and (p.completedRaidId == id or (p.raidId == id and (p.completed == true or p.isOpen == false))) then
				raidLog(("%s done (%s)"):format(id, tostring(p.difficulty)))
				task.wait(1)
				closeRaidWindow()
				break
			end
		end
	end
	State.raidCurrent = nil
	State.raidActive = false
	if State.raidStop and State.raidStopForDagon then
		raidLog("Raids paused - Dagon has priority (they continue after the Dagon)")
		State.raidStopForDagon = false
		State.raidStop = false
		return true
	end
	State.raidsDoneThisWindow = not State.raidStop
	pcall(closeRaidWindow)
	if Builtin.useTeam then task.spawn(Builtin.useTeam, "dagon") end
	if Builtin.goToLobby and not State.raidStop then pcall(Builtin.goToLobby) end
	return true
end
task.spawn(function()
	while State.alive do
		task.wait(1)
		if State.raidActive and State.priority ~= "Raids" and State.farmEnabled and isDagonSpawned() and not State.raidStop then
			raidLog("Dagon spawned - leaving the raid (Dagon first)")
			State.raidStopForDagon = true
			State.raidStop = true
		end
	end
end)
function runRaids(forced: boolean)
	if State.raidActive then return end
	if Builtin.runRaidsNew and Builtin.runRaidsNew(forced) then return end
	State.raidActive = true
	State.raidStop = false
	setAutoFish(false, true)
	setAutoFight(false, true)
	local raids = findRaidWorlds()
	if #raids == 0 then
		local openButton = findWorldsOpenButton()
		if openButton then
			clickAnywhere(openButton)
			task.wait(WORLDS_MENU_OPEN_DELAY)
			raids = findRaidWorlds()
		end
	end
	local have: { [string]: boolean } = {}
	for _, r in raids do have[normalize(r.name)] = true end
	for key, entry in raidSpots do
		if not have[key] and type(entry) == "table" and entry.name then
			table.insert(raids, { name = entry.name, cardText = "" } :: any)
		end
	end
	local names = {}
	for _, r in raids do table.insert(names, r.name) end
	raidLog(("Running %d raid(s): %s"):format(#raids, table.concat(names, ", ")))
	if #raids == 0 then
		warn("[DagonHub] No raids found in " .. WORLDS_GUI_NAME .. " (no card containing '" .. CFG.RAID_KEYWORD .. "').")
	end
	for i, raid in raids do
		if not State.alive or State.raidStop then break end
		if not forced and raidWindowLeft() <= 0 then break end
		State.raidCurrent = ("%s (%d/%d)"):format(raid.name, i, #raids)
		setStatus(("Raid %d/%d: %s - teleporting"):format(i, #raids, raid.name))
		local fresh = goToRaid(raid)
		local result = fightRaid(fresh, forced)
		raidLog(("%s finished: %s"):format(raid.name, result))
		State.raidsCompleted += 1
		State.phase = "RaidStarting"
		setAutoFight(false, true)
	end
	State.raidCurrent = ""
	State.raidsDoneThisWindow = true
	setStatus("Raids done - back to lobby spawn")
	Builtin.learnLobbySpawn()
	task.wait(1)
	State.phase = "Waiting"
	State.wasOnIsland = false
	State.autoFishOn = nil
	State.autoFightOn = nil
	State.raidActive = false
	setStatus("Raids done - back to Dagon farm")
end
local finishedBosses: { [string]: number } = {}
function bossLoop()
	while State.alive do
		if State.autoFightBoss and not State.raidActive then
			local part, model = findRaidBoss("")
			local name = model and model.Name or ""
			if part and model and os.clock() - (finishedBosses[name] or -math.huge) > CFG.RAID_BOSS_REFIGHT_COOLDOWN then
				local raidName = name
				for _, entry in raidSpots do
					if type(entry) == "table" and entry.bossNpc == name and entry.name then
						raidName = entry.name
					end
				end
				State.raidActive = true
				State.raidStop = false
				State.raidCurrent = "Boss: " .. name
				setAutoFish(false, true)
				raidLog("Auto Fight Boss: fighting " .. name)
				local result = fightRaid({ name = raidName, cardText = "" } :: any, true)
				raidLog(("Auto Fight Boss: %s - %s"):format(name, result))
				if result ~= "stopped" then
					finishedBosses[name] = os.clock()
					Builtin.learnLobbySpawn()
				end
				State.raidCurrent = ""
				State.phase = "Waiting"
				State.autoFishOn = nil
				State.autoFightOn = nil
				State.raidActive = false
				setStatus(("Boss %s: %s"):format(name, result))
			end
		end
		task.wait(2)
	end
end
function raidLoop()
	while State.alive do
		pcall(updateRaidTimer)
		local ok, isOpen, reason = pcall(RAID_OPEN_CHECK_FUNCTION)
		local open = ok and isOpen == true
		local endsLeft = timerSecondsLeft("ends")
		if not open and endsLeft and endsLeft > 0 then
			open, reason = true, "timer " .. State.raidTimerText
		end
		if open then
			State.raidLastSignal = tostring(reason)
		end
		if open and not State.raidWindowOpen then
			State.raidWindowOpen = true
			State.raidOpenedAt = os.clock()
			State.raidsDoneThisWindow = false
			print("[DagonHub] RAIDS OPEN - signal: " .. tostring(reason))
		elseif State.raidWindowOpen and not open and raidWindowLeft() <= 0 then
			State.raidWindowOpen = false
			raidLog("Raid window closed")
		end
		if State.raidsEnabled and State.raidWindowOpen and not State.raidsDoneThisWindow
			and not State.raidActive and raidWindowLeft() > 0
			and (RAIDS_INTERRUPT_DAGON or State.priority == "Raids" or (State.phase ~= "Fighting" and not isDagonSpawned())) then
			runRaids(false)
		end
		task.wait(2)
	end
end
function printRaidScan()
	local function p(...) print("[DagonHub][Raids]", ...) end
	p("============ RAID SCAN ============")
	local raids = findRaidWorlds()
	p(("Raid worlds in %s: %d"):format(WORLDS_GUI_NAME, #raids))
	for i, r in raids do
		p(("  %d. %s  -> %s"):format(i, r.name, getClickable(r.button):GetFullName()))
		p("     card text: " .. r.cardText)
	end
	local open, reason = Builtin.raidOpenCheck()
	p("Open right now:", tostring(open), reason ~= "" and ("(" .. reason .. ")") or "")
	local folder = getRaidStatusFolder()
	p(("---- ReplicatedStorage.%s ----"):format(CFG.RAID_STATUS_NAME), folder and "" or "NOT FOUND")
	if folder then
		for _, d in folder:GetDescendants() do
			p(("  %s [%s]"):format(d:GetFullName(), d.ClassName))
		end
		for _, e in raidStatusEntries() do
			local value = e[3]
			local extra = ""
			if type(value) == "number" and value > 1e9 then
				extra = ("  (unix time: %+.0fs from now)"):format(value - workspace:GetServerTimeNow())
			end
			p(("  VALUE %s = %s%s"):format(e[1], serialize(value), extra))
		end
	end
	p("Last RaidNotify:", State.raidNotifyText ~= "" and State.raidNotifyText or "none since script start")
	local kind, secs, timerText, timerSource = readRaidTimer()
	p("Raid timer:", kind and ("%s in %ds - %q at %s"):format(kind, secs, timerText, timerSource)
		or "no countdown text found (raid signs may only exist inside raid worlds)")
	p("Raid window:", State.raidWindowOpen and ("open, " .. math.floor(raidWindowLeft()) .. "s left") or "closed")
	refreshRaidInstances()
	local shown = 0
	for _, inst in raidInstances do
		shown += 1
		if shown > 60 then p("  ...more not shown") break end
		local t = getText(inst)
		p(("  workspace item: %s [%s] %s%s"):format(inst:GetFullName(), inst.ClassName,
			describeValue(inst), t and (" text=%q"):format(t) or ""))
	end
	for _, r in raids do
		local bossPart = findRaidBoss(r.name)
		p(("Boss %q in this world:"):format(raidBossName(r.name)),
			bossPart and bossPart:GetFullName() or "no (not in this world / not loaded)")
	end
	p("Fight button visible:", findExactButton(CFG.RAID_FIGHT_BUTTON) and "yes" or "no")
	p("Nightmare button visible:", findExactButton(CFG.RAID_DIFFICULTY) and "yes" or "no")
	for _, label in CFG.RAID_START_BUTTONS do
		if findExactButton(label) then p("Start-type button visible:", label) end
	end
	p("Battle AUTO visible:", findRaidAuto() and "yes" or "no",
		" | fireproximityprompt:", execFirePrompt and "yes" or "no")
	p("===================================")
end
end
buildRaids()
local screenGui: ScreenGui
local closeButton: TextButton
local closeAnimation: () -> ()
local function buildUI()
local TweenService = game:GetService("TweenService")
State.antiAfk  = true
State.afkSaves = 0
local okVu, VirtualUser = pcall(function()
	return game:GetService("VirtualUser")
end)
if not okVu then VirtualUser = nil end
local function antiAfkMethod(): string
	if VirtualUser then return "VirtualUser" end
	if VirtualInputManager then return "VirtualInputManager" end
	return "NONE"
end
local function pokeAfk()
	local ok = false
	if VirtualUser then
		ok = pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
	if not ok and VirtualInputManager then
		ok = pcall(function()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F13, false, game)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F13, false, game)
		end)
	end
	if ok then
		State.afkSaves += 1
		print("[DagonHub] Anti-AFK: prevented idle kick (#" .. State.afkSaves .. ")")
	else
		warnThrottled("afk", "Anti-AFK has no input method in this environment.")
	end
end
track(LocalPlayer.Idled:Connect(function()
	if State.antiAfk then
		pokeAfk()
	end
end))
State.afkClicker = true
State.afkClickEvery = 300
State.afkClicks = 0
local function emptyScreenSpot(): Vector2?
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local size = cam.ViewportSize
	local inset = game:GetService("GuiService"):GetGuiInset()
	local tries = {
		{ 0.5, 0.18 }, { 0.3, 0.15 }, { 0.7, 0.15 }, { 0.15, 0.3 }, { 0.85, 0.3 },
		{ 0.5, 0.3 }, { 0.2, 0.5 }, { 0.8, 0.5 }, { 0.4, 0.25 }, { 0.6, 0.25 },
	}
	for _, t in tries do
		local x, y = size.X * t[1], size.Y * t[2]
		local guiY = y - inset.Y
		local blocked = false
		local ok, objs = pcall(function() return PlayerGui:GetGuiObjectsAtPosition(x, guiY) end)
		if ok then
			for _, o in objs do
				if o.Visible and (o:IsA("GuiButton") or o:IsA("TextBox") or o.BackgroundTransparency < 0.95
					or (o:IsA("TextLabel") and o.Text ~= "")) then
					blocked = true
					break
				end
			end
		end
		if not blocked then return Vector2.new(x, y) end
	end
	return nil
end
local function afkClick()
	if not VirtualInputManager then
		warnThrottled("afkclick", "AFK clicker needs VirtualInputManager - not available here.")
		return
	end
	local spot = emptyScreenSpot()
	if not spot then
		print("[DagonHub] AFK clicker: no empty spot on screen right now - moving the mouse instead")
	end
	pcall(function()
		local p = spot or Vector2.new(5, 5)
		VirtualInputManager:SendMouseMoveEvent(p.X, p.Y, game)
		if spot then
			VirtualInputManager:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
			task.wait(0.05)
			VirtualInputManager:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
		end
	end)
	State.afkClicks += 1
	if spot then
		print(("[DagonHub] AFK clicker: clicked empty spot %d, %d (#%d)"):format(math.floor(spot.X), math.floor(spot.Y), State.afkClicks))
	end
end
task.spawn(function()
	local last = os.clock()
	while State.alive ~= false do
		task.wait(5)
		if State.afkClicker and os.clock() - last >= State.afkClickEvery then
			last = os.clock()
			pcall(afkClick)
		end
	end
end)
local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end
local WINDOW_W, WINDOW_H = 372, 420
local HEADER_H, STATUS_H, TABS_H, HINT_H = 30, 22, 26, 22
local Theme = {
	Bg       = Color3.fromRGB(15, 15, 18),
	Panel    = Color3.fromRGB(20, 20, 24),
	Row      = Color3.fromRGB(25, 25, 30),
	RowHover = Color3.fromRGB(31, 31, 37),
	Line     = Color3.fromRGB(38, 38, 45),
	Accent   = Color3.fromRGB(88, 178, 156),
	Text     = Color3.fromRGB(226, 226, 230),
	Sub      = Color3.fromRGB(128, 128, 138),
	Dim      = Color3.fromRGB(84, 84, 94),
	Warn     = Color3.fromRGB(222, 168, 74),
	Danger   = Color3.fromRGB(214, 88, 88),
	Purple   = Color3.fromRGB(150, 128, 220),
}
Theme.Card, Theme.CardHover, Theme.Inset, Theme.Stroke = Theme.Row, Theme.RowHover, Theme.Panel, Theme.Line
Theme.SubText, Theme.Accent1, Theme.Accent2, Theme.On = Theme.Sub, Theme.Accent, Theme.Purple, Theme.Accent
local FONT       = Enum.Font.GothamMedium
local FONT_BOLD  = Enum.Font.GothamBold
local FONT_MONO  = Enum.Font.RobotoMono
local PHASE_COLORS = {
	Idle         = Theme.Dim,
	Waiting      = Theme.Warn,
	Locating     = Theme.Warn,
	Returning    = Theme.Purple,
	Fishing      = Theme.Accent,
	Fighting     = Theme.Danger,
	Sailing      = Theme.Accent,
	RaidStarting = Theme.Purple,
	RaidFighting = Theme.Danger,
}
local function tween(obj: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local function create(className: string, props: { [string]: any }, children: { Instance }?): Instance
	local inst = Instance.new(className)
	for key, value in props do
		if key ~= "Parent" then
			(inst :: any)[key] = value
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end
local function corner(radius: number)
	return create("UICorner", { CornerRadius = UDim.new(0, math.min(radius, 5)) })
end
local function stroke(color: Color3, thickness: number?, transparency: number?)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end
local function accentGradient(_rotation: number?)
	return create("UIGradient", { Color = ColorSequence.new(Theme.Accent) })
end
local function text(props: { [string]: any }, children: { Instance }?): TextLabel
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do merged[k] = v end
	if merged.Font == Enum.Font.GothamBlack then merged.Font = FONT_BOLD end
	if merged.Font == Enum.Font.Gotham then merged.Font = FONT end
	merged.TextSize = math.min(merged.TextSize, 13)
	return create("TextLabel", merged, children) :: TextLabel
end
local function hover(obj: GuiObject, normal: Color3, hovered: Color3)
	track(obj.MouseEnter:Connect(function() tween(obj, 0.12, { BackgroundColor3 = hovered }) end))
	track(obj.MouseLeave:Connect(function() tween(obj, 0.12, { BackgroundColor3 = normal }) end))
end
local function pressEffect(button: GuiButton)
	local scale = create("UIScale", { Parent = button }) :: UIScale
	track(button.MouseButton1Down:Connect(function() tween(scale, 0.06, { Scale = 0.97 }) end))
	track(button.MouseButton1Up:Connect(function() tween(scale, 0.12, { Scale = 1 }) end))
	track(button.MouseLeave:Connect(function() tween(scale, 0.12, { Scale = 1 }) end))
end
screenGui = create("ScreenGui", {
	Name = GUI_NAME,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = PlayerGui,
}) :: ScreenGui
local window = create("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 24, 0.5, 0),
	Size = UDim2.fromOffset(WINDOW_W, WINDOW_H),
	BackgroundColor3 = Theme.Bg,
	ClipsDescendants = true,
	Visible = false,
	Parent = screenGui,
}, { corner(6), stroke(Theme.Line, 1, 0) }) :: Frame
local windowScale = create("UIScale", { Scale = 0.96, Parent = window }) :: UIScale
local function hline(y: number)
	create("Frame", {
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Line,
		BorderSizePixel = 0,
		Parent = window,
	})
end
local header = create("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, HEADER_H),
	BackgroundTransparency = 1,
	Parent = window,
}) :: Frame
text({
	Text = "KATHUB",
	Font = FONT_BOLD,
	TextSize = 12,
	Position = UDim2.fromOffset(12, 0),
	Size = UDim2.new(0, 100, 1, 0),
	Parent = header,
})
text({
	Text = "v" .. string.match(SCRIPT_VERSION, "^%S+"),
	Font = FONT_MONO,
	TextSize = 10,
	TextColor3 = Theme.Dim,
	Position = UDim2.fromOffset(84, 1),
	Size = UDim2.new(0, 30, 1, 0),
	Parent = header,
})
local function headerButton(label: string, xOffset: number, hoverColor: Color3): TextButton
	local b = create("TextButton", {
		Text = label,
		Font = FONT_BOLD,
		TextSize = 12,
		TextColor3 = Theme.Sub,
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Bg,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, xOffset, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		Parent = header,
	}, { corner(4) }) :: TextButton
	hover(b, Theme.Bg, hoverColor)
	return b
end
local minimizeButton = headerButton("-", -32, Theme.Row)
closeButton = headerButton("x", -8, Theme.Danger)
local statusDot = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0, HEADER_H + STATUS_H / 2),
	Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = Theme.Dim,
	Parent = window,
}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) }) :: Frame
local statusLabel = text({
	Text = "Idle",
	TextSize = 11,
	TextColor3 = Theme.Sub,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.fromOffset(24, HEADER_H),
	Size = UDim2.new(1, -84, 0, STATUS_H),
	Parent = window,
})
local uptimeValue = text({
	Text = "--:--",
	Font = FONT_MONO,
	TextSize = 11,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, HEADER_H),
	Size = UDim2.fromOffset(60, STATUS_H),
	Parent = window,
})
hline(HEADER_H + STATUS_H)
local lastStatus = ""
setStatus = function(newText: string)
	newText = (newText:gsub("^Status:%s*", ""))
	if newText ~= lastStatus and statusLabel.Parent then
		lastStatus = newText
		Builtin.lastStatus = newText
		statusLabel.Text = newText
	end
end
local TABS_Y = HEADER_H + STATUS_H + 1
local tabHolder = create("Frame", {
	Name = "Tabs",
	Position = UDim2.fromOffset(0, TABS_Y),
	Size = UDim2.new(0, 84, 1, -(TABS_Y + HINT_H + 1)),
	BackgroundColor3 = Theme.Panel,
	BorderSizePixel = 0,
	Parent = window,
}, {
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
	}),
	create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
}) :: Frame
create("Frame", { -- divider between sidebar and pages
	Position = UDim2.fromOffset(84, TABS_Y),
	Size = UDim2.new(0, 1, 1, -(TABS_Y + HINT_H + 1)),
	BackgroundColor3 = Theme.Line,
	BorderSizePixel = 0,
	Parent = window,
})
local pagesHolder = create("Frame", {
	Name = "Pages",
	Position = UDim2.fromOffset(85, TABS_Y),
	Size = UDim2.new(1, -85, 1, -(TABS_Y + HINT_H + 1)),
	BackgroundTransparency = 1,
	Parent = window,
}) :: Frame
local function makePage(name: string): ScrollingFrame
	return create("ScrollingFrame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Line,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = pagesHolder,
	}, {
		create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }),
		create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 10),
		}),
	}) :: ScrollingFrame
end
local farmPage   = makePage("Farm")
local combatPage = makePage("Combat")
local raidPage   = makePage("Raids")
local visualPage = makePage("Visual")
local miscPage   = makePage("Misc")
local configPage = makePage("Config")
Builtin.teleportPage = makePage("Teleport") -- (Builtin field, not a local: buildUI is near Luau's 200-local limit)
Builtin.minePage = makePage("Mine")
Builtin.portalPage = makePage("Portals")
local content: Instance = farmPage
hline(WINDOW_H - HINT_H - 1)
local DEFAULT_HINT = "RightShift hides the menu"
local hintLabel = text({
	Text = DEFAULT_HINT,
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextTruncate = Enum.TextTruncate.AtEnd,
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 12, 1, 0),
	Size = UDim2.new(1, -24, 0, HINT_H),
	Parent = window,
})
local function withHint(obj: GuiObject, hint: string)
	track(obj.MouseEnter:Connect(function() hintLabel.Text = hint end))
	track(obj.MouseLeave:Connect(function() hintLabel.Text = DEFAULT_HINT end))
end
local tabs: { { button: TextButton, bar: Frame, page: ScrollingFrame } } = {}
local function selectTab(index: number)
	for i, tab in tabs do
		local active = i == index
		tab.page.Visible = active
		tween(tab.button, 0.15, {
			TextColor3 = active and Theme.Text or Theme.Sub,
			BackgroundTransparency = active and 0 or 1,
		})
		tween(tab.bar, 0.15, { BackgroundTransparency = active and 0 or 1 })
	end
end
local function addTab(label: string, page: ScrollingFrame)
	local index = #tabs + 1
	local button = create("TextButton", {
		Text = label,
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = index,
		Parent = tabHolder,
	}, { corner(4), create("UIPadding", { PaddingLeft = UDim.new(0, 12) }) }) :: TextButton
	local bar = create("Frame", { -- accent marker on the left of the active tab
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -12, 0.5, 0),
		Size = UDim2.new(0, 2, 0.55, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = button,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) }) :: Frame
	track(button.MouseEnter:Connect(function()
		if tabs[index] and not tabs[index].page.Visible then tween(button, 0.12, { TextColor3 = Theme.Text }) end
	end))
	track(button.MouseLeave:Connect(function()
		if tabs[index] and not tabs[index].page.Visible then tween(button, 0.12, { TextColor3 = Theme.Sub }) end
	end))
	tabs[index] = { button = button, bar = bar, page = page }
	track(button.MouseButton1Click:Connect(function() selectTab(index) end))
end
addTab("Farm", farmPage)
addTab("Combat", combatPage)
addTab("Raids", raidPage)
addTab("Visual", visualPage)
addTab("Misc", miscPage)
addTab("Portals", Builtin.portalPage)
addTab("Mine", Builtin.minePage)
addTab("TP", Builtin.teleportPage)
addTab("Config", configPage)
local order = 0
local function nextOrder(): number
	order += 1
	return order
end
local function sectionHeader(title: string)
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = content,
	}) :: Frame
	text({
		Text = string.upper(title),
		Font = FONT_BOLD,
		TextSize = 9,
		TextColor3 = Theme.Sub,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(2, 6),
		Size = UDim2.new(0, 0, 0, 14),
		Parent = holder,
	})
	create("Frame", { -- faint rule under the title
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		Size = UDim2.new(1, -4, 0, 1),
		BackgroundColor3 = Theme.Line,
		BorderSizePixel = 0,
		Parent = holder,
	})
end
local toggleRegistry: { [string]: { get: () -> boolean, set: (boolean) -> () } } = {}
local toggleOrder: { string } = {}
local applyAutoload: () -> () = function() end
local function createToggle(title: string, description: string, default: boolean, onChanged: (boolean) -> ())
	local value = default
	local row = create("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundColor3 = Theme.Row,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, { corner(4) }) :: TextButton
	hover(row, Theme.Row, Theme.RowHover)
	withHint(row, description)
	text({
		Text = title,
		TextSize = 12,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -54, 1, 0),
		Parent = row,
	})
	local switch = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(26, 14),
		BackgroundColor3 = Theme.Line,
		Parent = row,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) }) :: Frame
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = Theme.Sub,
		Parent = switch,
	}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) }) :: Frame
	local function render(animate: boolean)
		local t = animate and 0.15 or 0
		tween(switch, t, { BackgroundColor3 = value and Theme.Accent or Theme.Line })
		tween(knob, t, {
			Position = value and UDim2.new(0, 14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
			BackgroundColor3 = value and Theme.Bg or Theme.Sub,
		})
	end
	track(row.MouseButton1Click:Connect(function()
		value = not value
		render(true)
		onChanged(value)
	end))
	render(false)
	Builtin.toggles = toggleRegistry
	toggleRegistry[title] = {
		get = function() return value end,
		set = function(v: boolean)
			if v ~= value then
				value = v
				render(true)
				onChanged(v)
			end
		end,
	}
	table.insert(toggleOrder, title)
end
local function createButton(parent: Instance, label: string, primary: boolean, size: UDim2): TextButton
	label = (label:gsub("^[^%w]+%s*", "")) -- strip any icon prefix
	local bg = primary and Theme.Accent or Theme.Row
	local b = create("TextButton", {
		Text = label,
		Font = FONT,
		TextSize = 11,
		TextColor3 = primary and Theme.Bg or Theme.Text,
		AutoButtonColor = false,
		BackgroundColor3 = bg,
		Size = UDim2.new(size.X.Scale, size.X.Offset, 0, 26),
		Parent = parent,
	}, { corner(4), stroke(primary and Theme.Accent or Theme.Line, 1, 0) }) :: TextButton
	hover(b, bg, primary and Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.12) or Theme.RowHover)
	pressEffect(b)
	return b
end
local function buttonRow(height: number?): Frame
	return create("Frame", {
		Size = UDim2.new(1, 0, 0, height or 26),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, {
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
		}),
	}) :: Frame
end
local function infoLine(label: string): TextLabel
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = content,
	})
	text({ Text = label, TextSize = 11, TextColor3 = Theme.Sub, Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0.5, 0, 1, 0), Parent = row })
	return text({
		Text = "-",
		Font = FONT_MONO,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 0),
		Size = UDim2.new(0.6, 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
end
content = farmPage
sectionHeader("Dagon")
createToggle("Master Farm", "Lobby, island, fish, Dagon, back to lobby", false, function(on)
	State.masterToggle = on
	State.farmEnabled = on or State.fishOnly == true
	State.farmStartedAt = State.farmEnabled and os.clock() or nil
	if not State.farmEnabled then setStatus("Stopping...") end
end)
createToggle("Fish Dagon out only", "Same loop as Master Farm, but never fights Dagon - just keeps fishing on the island to bring it out", false, function(on)
	State.fishOnly = on
	State.farmEnabled = on or State.masterToggle == true
	State.farmStartedAt = State.farmEnabled and os.clock() or nil
	State.autoFightOn = nil
	if on then setAutoFight(false, true) end
	if not State.farmEnabled then setStatus("Stopping...") end
end)
createToggle("Fight for drops (share guard)", "Fish Dagon out only: fights until you have 6% of the bar so you still get Dagon drops, then only fishes", true, function(on)
	State.shareGuard = on
end)
createToggle("Wait over water", "Off: go to the lobby after Dagon. On: stay, standing just above the water", false, function(on)
	State.waitAtSea = on
	if not on and State.atSea and Builtin.removeSeaPlatform then
		Builtin.removeSeaPlatform()
		if State.farmEnabled and State.phase == "Waiting" then
			task.spawn(Builtin.goToLobby)
		end
	end
end)
createToggle("Boat mode", "Ride your fastest boat to each island (turns itself off if the server controls the boat)", false, function(on)
	State.travelByBoat = on
end)
Builtin.disableBoatMode = function()
	local t = toggleRegistry["Boat mode"]
	if t then t.set(false) else State.travelByBoat = false end
end
local lobbyRow = buttonRow()
local lobbyButton = createButton(lobbyRow, "Go to lobby", false, UDim2.fromScale(1, 0))
withHint(lobbyButton, "Teleport to the lobby spawn now")
local lobbyBusy = false
track(lobbyButton.MouseButton1Click:Connect(function()
	if lobbyBusy then return end
	lobbyBusy = true
	setStatus("Going to lobby...")
	task.spawn(function()
		if not Builtin.goToLobby() then
			safeCall("RETURN_TO_LOBBY_FUNCTION", RETURN_TO_LOBBY_FUNCTION)
		end
		lobbyBusy = false
	end)
end))
sectionHeader("Session")
local islandsValue = infoLine("Islands visited")
local dagonsValue  = infoLine("Dagons fought")
local afkValue     = infoLine("AFK kicks blocked")
local function buildDropStats()
	sectionHeader("Drops per hour")
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local PATH = "DagonHub/drops_" .. LocalPlayer.Name .. ".json"
	local data = { seconds = 0, dagons = 0, items = {} :: { [string]: number } }
	pcall(function()
		if type(env.isfile) == "function" and env.isfile(PATH) then
			local saved = Http:JSONDecode(env.readfile(PATH))
			if type(saved) == "table" then
				data.seconds = tonumber(saved.seconds) or 0
				data.dagons = tonumber(saved.dagons) or 0
				data.items = type(saved.items) == "table" and saved.items or {}
			end
		end
	end)
	local function save()
		if type(env.writefile) ~= "function" then return end
		pcall(function()
			if type(env.isfolder) == "function" and not env.isfolder("DagonHub") then env.makefolder("DagonHub") end
			env.writefile(PATH, Http:JSONEncode(data))
		end)
	end
	local timeValue = infoLine("Farm time")
	local dagonRate = infoLine("Dagons")
	local itemValues: { [string]: TextLabel } = {}
	for _, entry in CFG.REWARD_WHITELIST do
		itemValues[entry[1]] = infoLine(entry[1])
	end
	Builtin.onDrop = function(name: string, amount: number)
		local n = normalize(name)
		for _, entry in CFG.REWARD_WHITELIST do
			if string.find(n, normalize(entry[2]), 1, true) then
				data.items[entry[1]] = (data.items[entry[1]] or 0) + amount
				return
			end
		end
	end
	Builtin.onDagonFought = function()
		data.dagons += 1
	end
	local function fmt(total: number): string
		local hours = data.seconds / 3600
		if hours < 0.01 then return ("%d"):format(total) end
		return ("%d  (%.1f/h)"):format(total, total / hours)
	end
	local function refresh()
		local t = math.floor(data.seconds)
		timeValue.Text = ("%d:%02d:%02d"):format(t // 3600, (t // 60) % 60, t % 60)
		dagonRate.Text = fmt(data.dagons)
		for label, value in itemValues do
			value.Text = fmt(data.items[label] or 0)
		end
	end
	local resetRow = buttonRow()
	local resetButton = createButton(resetRow, "Reset drop stats", false, UDim2.fromScale(1, 0))
	withHint(resetButton, "Start the drops-per-hour count over from zero")
	track(resetButton.MouseButton1Click:Connect(function()
		data.seconds, data.dagons, data.items = 0, 0, {}
		save()
		refresh()
	end))
	refresh()
	task.spawn(function()
		local last = os.clock()
		local sinceSave = 0
		while State.alive ~= false do
			task.wait(1)
			local now = os.clock()
			if State.farmEnabled then
				data.seconds += now - last
				sinceSave += now - last
			end
			last = now
			refresh()
			if sinceSave >= 30 then
				sinceSave = 0
				save()
			end
		end
		save()
	end)
	Builtin.saveDropStats = save
end
buildDropStats()
content = combatPage
sectionHeader("Dagon fight")
createToggle("Fast attack", "Rapidly toggles the boss panel AUTO for more damage", FAST_ATTACK_ON_BY_DEFAULT, function(on)
	State.fastAttack = on
end)
local delayCard = create("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = Theme.Row,
	LayoutOrder = nextOrder(),
	Parent = content,
}, { corner(4) }) :: Frame
withHint(delayCard, "Seconds between AUTO on/off - lower is faster")
text({
	Text = "Attack delay",
	TextSize = 12,
	Position = UDim2.fromOffset(10, 4),
	Size = UDim2.new(1, -70, 0, 18),
	Parent = delayCard,
})
local delayBox = create("TextBox", {
	Text = string.format("%.2f", FAST_ATTACK_DEFAULT),
	Font = FONT_MONO,
	TextSize = 11,
	TextColor3 = Theme.Accent,
	ClearTextOnFocus = false,
	BackgroundColor3 = Theme.Panel,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 5),
	Size = UDim2.fromOffset(44, 16),
	Parent = delayCard,
}, { corner(3), stroke(Theme.Line, 1, 0) }) :: TextBox
local sliderBar = create("Frame", {
	Position = UDim2.fromOffset(10, 29),
	Size = UDim2.new(1, -20, 0, 3),
	BackgroundColor3 = Theme.Line,
	BorderSizePixel = 0,
	Parent = delayCard,
}) :: Frame
local sliderFill = create("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = Theme.Accent,
	BorderSizePixel = 0,
	Parent = sliderBar,
}) :: Frame
local sliderKnob = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0, 0.5),
	Size = UDim2.fromOffset(9, 9),
	BackgroundColor3 = Theme.Text,
	ZIndex = 2,
	Parent = sliderBar,
}, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) }) :: Frame
local function setDelay(value: number)
	value = math.clamp(value, FAST_ATTACK_MIN, FAST_ATTACK_MAX)
	value = math.floor(value * 100 + 0.5) / 100
	State.attackDelay = value
	local alpha = (value - FAST_ATTACK_MIN) / (FAST_ATTACK_MAX - FAST_ATTACK_MIN)
	sliderFill.Size = UDim2.fromScale(alpha, 1)
	sliderKnob.Position = UDim2.fromScale(alpha, 0.5)
	delayBox.Text = string.format("%.2f", value)
end
local sliding = false
local function slideTo(x: number)
	local alpha = math.clamp((x - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
	setDelay(FAST_ATTACK_MIN + alpha * (FAST_ATTACK_MAX - FAST_ATTACK_MIN))
end
local sliderHitbox = create("TextButton", {
	Text = "",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 0, 0.5, -8),
	ZIndex = 3,
	Parent = sliderBar,
}) :: TextButton
track(sliderHitbox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		sliding = true
		slideTo(input.Position.X)
	end
end))
track(delayBox.FocusLost:Connect(function()
	setDelay(tonumber(delayBox.Text) or State.attackDelay)
end))
setDelay(FAST_ATTACK_DEFAULT)
content = miscPage
sectionHeader("General")
createToggle("Anti-AFK", "Blocks the 20-minute idle kick", true, function(on)
	State.antiAfk = on
end)
createToggle("AFK clicker (5 min)", "Clicks an empty spot of the screen every 5 minutes so you don't get idle-kicked", true, function(on)
	State.afkClicker = on
end)
content = visualPage
sectionHeader("Performance")
local restoreGraphics: () -> ()
local function buildExtras()
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local EFFECT_CLASSES = {
	ParticleEmitter = "Enabled", Trail = "Enabled", Beam = "Enabled",
	Smoke = "Enabled", Fire = "Enabled", Sparkles = "Enabled",
}
local function setPropIn(store: { [Instance]: { [string]: any } }, inst: Instance, prop: string, value: any)
	local ok, current = pcall(function() return (inst :: any)[prop] end)
	if not ok or current == value then return end
	store[inst] = store[inst] or {}
	if store[inst][prop] == nil then
		store[inst][prop] = current
	end
	pcall(function() (inst :: any)[prop] = value end)
end
local function restoreAll(store: { [Instance]: { [string]: any } })
	for inst, props in store do
		if inst.Parent then
			for prop, value in props do
				pcall(function() (inst :: any)[prop] = value end)
			end
		end
	end
	table.clear(store)
end
local function looksLikeEffect(inst: Instance): boolean
	local n = normalize(inst.Name)
	for _, word in CFG.LAG_HIDE_NAMES do
		if string.find(n, normalize(word), 1, true) then return true end
	end
	return false
end
local lagStore: { [Instance]: { [string]: any } } = {}
local lagConnections: { RBXScriptConnection } = {}
local function calm(inst: Instance)
	local prop = EFFECT_CLASSES[inst.ClassName]
	if prop then
		setPropIn(lagStore, inst, prop, false)
	elseif inst:IsA("Explosion") then
		setPropIn(lagStore, inst, "Visible", false)
	elseif inst:IsA("BasePart") and not inst.CanCollide and looksLikeEffect(inst) then
		setPropIn(lagStore, inst, "LocalTransparencyModifier", 1) -- never solid parts
	elseif (inst:IsA("Decal") or inst:IsA("Texture")) and inst.Parent and looksLikeEffect(inst.Parent) then
		setPropIn(lagStore, inst, "Transparency", 1)
	end
end
local loggedEffects = 0
local function isEffectLooking(part: BasePart): boolean
	if looksLikeEffect(part) then return true end
	if part.Transparency > 0.05 or part.Material == Enum.Material.ForceField
		or part.Material == Enum.Material.Neon or part.Material == Enum.Material.Glass then
		return true
	end
	return part:FindFirstChildWhichIsA("Decal") ~= nil or part:FindFirstChildWhichIsA("Texture") ~= nil
end
local function calmNearbyEffect(part: BasePart)
	if not part.Parent or part.CanCollide then return end
	local root = getRoot()
	if not root or (part.Position - root.Position).Magnitude > CFG.LAG_EFFECT_RADIUS then return end
	local model = part:FindFirstAncestorWhichIsA("Model")
	while model do
		if Players:GetPlayerFromCharacter(model) then return end
		model = model.Parent and model.Parent:FindFirstAncestorWhichIsA("Model")
	end
	if part:FindFirstAncestorWhichIsA("Tool") then return end
	local current: Instance? = part.Parent
	while current and current ~= workspace do
		local upper = string.upper(current.Name)
		if string.find(upper, "PET", 1, true) or current.Name == "FishingBoats" then return end -- pets, boats
		current = current.Parent
	end
	if not isEffectLooking(part) then return end
	setPropIn(lagStore, part, "LocalTransparencyModifier", 1)
	for _, d in part:GetDescendants() do
		if d:IsA("Decal") or d:IsA("Texture") then
			setPropIn(lagStore, d, "Transparency", 1)
		end
	end
	if loggedEffects < 10 then
		loggedEffects += 1
		print("[DagonHub] Reduce Lag hid effect: " .. part:GetFullName())
	end
end
local guiSpawnCounts: { [string]: number } = {}
local function setReduceLag(on: boolean)
	for _, c in lagConnections do c:Disconnect() end
	table.clear(lagConnections)
	if on then
		task.spawn(function()
			for i, d in workspace:GetDescendants() do
				calm(d)
				if i % 3000 == 0 then task.wait() end
			end
		end)
		table.insert(lagConnections, workspace.DescendantAdded:Connect(function(d)
			calm(d)
			if d:IsA("BasePart") then
				task.defer(calmNearbyEffect, d)
			end
		end))
		setPropIn(lagStore, Lighting, "GlobalShadows", false)
		for _, e in Lighting:GetChildren() do
			if e:IsA("PostEffect") then setPropIn(lagStore, e, "Enabled", false) end
		end
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			setPropIn(lagStore, terrain, "WaterWaveSize", 0)
			setPropIn(lagStore, terrain, "WaterWaveSpeed", 0)
			setPropIn(lagStore, terrain, "WaterReflectance", 0)
			setPropIn(lagStore, terrain, "Decoration", false)
		end
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		table.insert(lagConnections, PlayerGui.DescendantAdded:Connect(function(d)
			local sg = d:FindFirstAncestorWhichIsA("ScreenGui")
			if sg and sg.Name ~= GUI_NAME then
				guiSpawnCounts[sg.Name] = (guiSpawnCounts[sg.Name] or 0) + 1
			end
		end))
		task.spawn(function()
			while State.reduceLag and State.alive do
				task.wait(60)
				local list = {}
				for name, count in guiSpawnCounts do table.insert(list, { name, count }) end
				table.sort(list, function(a, b) return a[2] > b[2] end)
				local parts = {}
				for i = 1, math.min(5, #list) do
					table.insert(parts, ("%s x%d"):format(list[i][1], list[i][2]))
				end
				if #parts > 0 then
					print("[DagonHub] Busiest screen GUIs last minute (for hiding popups): " .. table.concat(parts, ", "))
				end
				table.clear(guiSpawnCounts)
			end
		end)
		print("[DagonHub] Reduce Lag ON")
	else
		restoreAll(lagStore)
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
		print("[DagonHub] Reduce Lag OFF - settings restored")
	end
end
local hideStore: { [Instance]: { [string]: any } } = {}
State.hidePlayers = false
local function hideVisual(inst: Instance)
	if inst:IsA("BasePart") then
		setPropIn(hideStore, inst, "LocalTransparencyModifier", 1)
	elseif inst:IsA("Decal") or inst:IsA("Texture") then
		setPropIn(hideStore, inst, "Transparency", 1)
	elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
		setPropIn(hideStore, inst, "Enabled", false)
	elseif EFFECT_CLASSES[inst.ClassName] then
		setPropIn(hideStore, inst, EFFECT_CLASSES[inst.ClassName], false)
	elseif inst:IsA("Highlight") then
		setPropIn(hideStore, inst, "Enabled", false)
	end
end
local function hideModel(model: Instance)
	hideVisual(model)
	for _, d in model:GetDescendants() do hideVisual(d) end
end
local function petOwner(model: Instance): Player?
	for attr, value in model:GetAttributes() do
		local n = normalize(attr)
		if string.find(n, "OWNER", 1, true) or n == "USERID" or n == "PLAYER" then
			for _, p in Players:GetPlayers() do
				if value == p.UserId or value == p.Name or tostring(value) == tostring(p.UserId) then return p end
			end
		end
	end
	local ownerValue = model:FindFirstChild("Owner")
	if ownerValue and ownerValue:IsA("ObjectValue") and ownerValue.Value and ownerValue.Value:IsA("Player") then
		return ownerValue.Value :: Player
	end
	for _, p in Players:GetPlayers() do
		if string.find(model.Name, p.Name, 1, true) then return p end
	end
	return nil
end
local function hideOthersOnce()
	for _, p in Players:GetPlayers() do
		if p ~= LocalPlayer and p.Character then
			hideModel(p.Character)
		end
	end
	for _, child in workspace:GetChildren() do
		if string.find(normalize(child.Name), "PET", 1, true) and not child:IsA("BasePart") then
			for _, pet in child:GetDescendants() do
				if pet:IsA("Model") and pet.Parent and not pet.Parent:IsA("Model") then
					local owner = petOwner(pet)
					if owner ~= LocalPlayer then hideModel(pet) end
				end
			end
			for _, pet in child:GetChildren() do
				if pet:IsA("Model") or pet:IsA("Folder") then
					local owner = petOwner(pet)
					if owner ~= LocalPlayer then hideModel(pet) end
				end
			end
		end
	end
end
local function setHidePlayers(on: boolean)
	State.hidePlayers = on
	if on then
		task.spawn(function()
			while State.hidePlayers and State.alive do
				pcall(hideOthersOnce)
				task.wait(3)
			end
		end)
		print("[DagonHub] Hiding other players and pets")
	else
		restoreAll(hideStore)
		print("[DagonHub] Other players and pets visible again")
	end
end
local blackoutGui = create("ScreenGui", {
	Name = "KatHubBlackout",
	DisplayOrder = -1000,
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = screenGui.Parent,
}) :: ScreenGui
track(screenGui.Destroying:Connect(function() blackoutGui:Destroy() end))
local blackout = create("Frame", {
	Name = "Blackout",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BorderSizePixel = 0,
	ZIndex = 0,
	Visible = false,
	Parent = blackoutGui,
}, {
	text({
		Text = "Black screen on - farming keeps running",
		TextSize = 12,
		TextColor3 = Color3.fromRGB(70, 74, 92),
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.new(1, 0, 0, 16),
	}),
}) :: Frame
local function setBlackScreen(on: boolean)
	blackout.Visible = on
	pcall(function() RunService:Set3dRenderingEnabled(not on) end)
end
createToggle("Reduce lag", "Hides fishing battle animation, ripples, particles, shadows", false, function(on)
	State.reduceLag = on
	setReduceLag(on)
end)
createToggle("Hide players & pets", "Other people, their pets and name tags (your screen only)", false, function(on)
	setHidePlayers(on)
end)
State.hideCatchPopups = false
local popupConnections: { RBXScriptConnection } = {}
local function popupRoot(label: Instance): Instance?
	local billboard = label:FindFirstAncestorWhichIsA("BillboardGui")
	if billboard then return billboard end
	local screen = label:FindFirstAncestorWhichIsA("ScreenGui")
	if not screen or screen.Name == GUI_NAME then return nil end
	local root: Instance = label
	local current = label.Parent
	while current and current ~= screen and #current:GetDescendants() <= CFG.POPUP_MAX_PARTS do
		root = current
		current = current.Parent
	end
	return root
end
local function hideVisualTree(inst: Instance)
	local function hideOne(x: Instance)
		if x:IsA("BasePart") then
			x.LocalTransparencyModifier = 1
		elseif x:IsA("Decal") or x:IsA("Texture") then
			x.Transparency = 1
		elseif x:IsA("BillboardGui") or x:IsA("SurfaceGui") or x:IsA("Highlight") then
			(x :: any).Enabled = false
		elseif x:IsA("GuiObject") then
			x.Visible = false
		elseif x:IsA("ParticleEmitter") or x:IsA("Trail") or x:IsA("Beam") or x:IsA("Sparkles") then
			(x :: any).Enabled = false
		end
	end
	pcall(hideOne, inst)
	for _, d in inst:GetDescendants() do pcall(hideOne, d) end
end
local function insideCharacter(inst: Instance): boolean
	local model = inst:FindFirstAncestorWhichIsA("Model")
	while model do
		if Players:GetPlayerFromCharacter(model) then return true end
		model = model.Parent and model.Parent:FindFirstAncestorWhichIsA("Model")
	end
	return false
end
local recentLoose: { { any } } = {}
State.lastCatchAt = -math.huge
local loggedHides = 0
local function looseNearby(part: BasePart): boolean
	local root = getRoot()
	local boats = workspace:FindFirstChild("FishingBoats")
	if boats and part:IsDescendantOf(boats) then return false end
	return root ~= nil and not part.CanCollide and not insideCharacter(part)
		and (part.Position - root.Position).Magnitude < CFG.CATCH_EFFECT_RADIUS
end
local function hideLoose(part: BasePart)
	local model = part:FindFirstAncestorWhichIsA("Model")
	local target: Instance = part
	if model and model ~= workspace and not insideCharacter(model) and #model:GetDescendants() <= 80 then
		target = model
	end
	hideVisualTree(target)
	if loggedHides < 8 then
		loggedHides += 1
		print("[DagonHub] Hid catch effect: " .. target:GetFullName())
	end
end
local function hidePopup(label: Instance)
	if not State.hideCatchPopups or not label.Parent then return end
	local t = getText(label)
	if not t or not containsAny(normalize(t), CFG.CATCH_POPUP_WORDS) then return end
	local root = popupRoot(label)
	if not root then return end
	State.lastCatchAt = os.clock()
	hideVisualTree(root)
	local anchor = root.Parent
	if root:IsA("BillboardGui") then
		local adornee = (root :: BillboardGui).Adornee
		anchor = adornee or anchor
	end
	if anchor and anchor:IsDescendantOf(workspace) then
		local holder: Instance = anchor
		if anchor:IsA("Attachment") and anchor.Parent then holder = anchor.Parent end
		local model = holder:FindFirstAncestorWhichIsA("Model")
		if model and model ~= workspace and not insideCharacter(model) and #model:GetDescendants() <= 80 then
			holder = model
		end
		if not insideCharacter(holder) and #holder:GetDescendants() <= 80 then
			hideVisualTree(holder)
		end
	end
	if loggedHides < 8 then
		loggedHides += 1
		print("[DagonHub] Hid catch popup: " .. root:GetFullName())
	end
	for _, entry in recentLoose do
		if os.clock() - entry[2] < 1.5 and entry[1].Parent then
			hideLoose(entry[1])
		end
	end
	table.clear(recentLoose)
end
local function onAdded(d: Instance)
	if d:IsA("TextLabel") then
		task.defer(hidePopup, d)
		task.delay(0.15, hidePopup, d)
	elseif d:IsA("BasePart") and d:IsDescendantOf(workspace) then
		task.defer(function()
			if not d.Parent or not looseNearby(d) then return end
			if os.clock() - State.lastCatchAt < 2.5 then
				hideLoose(d)
			else
				table.insert(recentLoose, { d, os.clock() })
				if #recentLoose > 40 then table.remove(recentLoose, 1) end
			end
		end)
	end
end
local function setHideCatchPopups(on: boolean)
	State.hideCatchPopups = on
	for _, c in popupConnections do c:Disconnect() end
	table.clear(popupConnections)
	if on then
		table.insert(popupConnections, PlayerGui.DescendantAdded:Connect(onAdded))
		table.insert(popupConnections, workspace.DescendantAdded:Connect(onAdded))
		for _, d in PlayerGui:GetDescendants() do
			if d:IsA("TextLabel") then hidePopup(d) end
		end
	end
end
createToggle("Hide catch popups", "Hides 'You caught x1 ...' popups and the item that flies out", false, function(on)
	setHideCatchPopups(on)
end)
createToggle("Black screen", "Fully black + stops drawing 3D - max FPS for AFK farming", false, function(on)
	setBlackScreen(on)
end)
do
	local envL = getfenv() :: any
	if type(envL.setfpscap) == "function" then pcall(envL.setfpscap, 60) end
	createToggle("Low PC mode", "Turns on Reduce lag, Black screen, Hide players, Hide catch popups (FPS is left to Roblox's own setting)", false, function(on)
		if on then
			for _, name in { "Reduce lag", "Black screen", "Hide players & pets", "Hide catch popups" } do
				local t = toggleRegistry[name]
				if t and not t.get() then t.set(true) end
			end
		end
	end)
	Builtin.setFpsCap = nil
end
local battleStore: { [Instance]: { [string]: any } } = {}
task.spawn(function()
	while State.alive and screenGui.Parent do
		local hide = State.reduceLag and State.phase == "Fishing" and not State.raidActive
		if hide then
			for _, name in CFG.LAG_HIDE_GUIS do
				local g = PlayerGui:FindFirstChild(name)
				if g and g:IsA("ScreenGui") then
					setPropIn(battleStore, g, "Enabled", false)
				end
			end
		elseif next(battleStore) then
			restoreAll(battleStore)
		end
		task.wait(0.5)
	end
end)
function restoreGraphics()
	restoreAll(battleStore)
	setHideCatchPopups(false)
	if State.reduceLag then
		State.reduceLag = false
		setReduceLag(false)
	end
	if State.hidePlayers then
		setHidePlayers(false)
	end
	setBlackScreen(false)
end
State.showRewards = true
local rewardStroke = stroke(Theme.Line, 1, 0)
local rewardPanel = create("Frame", {
	Name = "DagonRewards",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.16, 0),
	Size = UDim2.fromOffset(240, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = Theme.Bg,
	BackgroundTransparency = 0.04,
	Visible = false,
	ZIndex = 5,
	Parent = screenGui,
}, {
	corner(14),
	rewardStroke,
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }),
	create("UIPadding", {
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
	}),
}) :: Frame
local rewardScale = create("UIScale", { Parent = rewardPanel }) :: UIScale
text({
	Text = "DAGON REWARDS",
	Font = FONT_BOLD,
	TextSize = 11,
	TextColor3 = Theme.Sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, 0, 0, 14),
	LayoutOrder = 1,
	Parent = rewardPanel,
})
local rewardStatus = text({
	Text = "",
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, 0, 0, 14),
	LayoutOrder = 2,
	Parent = rewardPanel,
})
local rewardList = create("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = 3,
	Parent = rewardPanel,
}, {
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
}) :: Frame
local rewardFooter = text({
	Text = "",
	TextSize = 10,
	TextColor3 = Theme.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, 0, 0, 13),
	LayoutOrder = 4,
	Parent = rewardPanel,
})
local current: { [string]: number } = {}
local currentOrder: { string } = {}
local displayNames: { [string]: string } = {}
local sessionTotals: { [string]: number } = {}
local statStart: { [string]: number }? = nil
local statLabel: { [string]: string } = {}
local tracking = false
local trackUntil = 0
local lastEndedAt = -math.huge
local sessionDagons = 0
local recentTexts: { [string]: number } = {}
local loggedRemotes: { [string]: boolean } = {}
local function addReward(name: string, amount: number?)
	name = string.match(name, "^%s*(.-)%s*$") or name
	if not amount or amount <= 0 or #name < 2 then return end
	local key = normalize(name)
	if key == "" then return end
	if current[key] == nil then
		current[key] = 0
		table.insert(currentOrder, key)
	end
	displayNames[key] = displayNames[key] or name
	current[key] += amount
	sessionTotals[key] = (sessionTotals[key] or 0) + amount
	print(("[DagonHub][Rewards] +%d %s"):format(amount, name))
	if Builtin.onDrop then pcall(Builtin.onDrop, name, amount) end
end
local function parseRewardText(t: string)
	if recentTexts[t] and os.clock() - recentTexts[t] < 1 then return end
	recentTexts[t] = os.clock()
	local NAME = "([%a][%w%s%(%)'%-]*)"
	for amount, name in string.gmatch(t, "(%d[%d,]*)%s*[xX]%s+" .. NAME) do
		addReward(name, tonumber((string.gsub(amount, ",", ""))))
	end
	for amount, name in string.gmatch(t, "%+(%d[%d,]*)%s+" .. NAME) do
		addReward(name, tonumber((string.gsub(amount, ",", ""))))
	end
end
local function scanArgs(v: any, depth: number)
	if type(v) == "string" then
		parseRewardText(v)
	elseif type(v) == "table" and depth < 4 then
		local name = v.name or v.item or v.itemName or v.Name or v.Item or v.reward or v.displayName
		local amount = v.amount or v.count or v.qty or v.quantity or v.Amount or v.Count
		if type(name) == "string" and type(amount) == "number" then
			addReward(name, amount)
			return
		end
		for _, x in v do scanArgs(x, depth + 1) end
	end
end
local function shortDump(v: any, depth: number): string
	if type(v) == "table" then
		if depth > 2 then return "{...}" end
		local parts = {}
		for k, x in v do
			table.insert(parts, tostring(k) .. "=" .. shortDump(x, depth + 1))
			if #parts > 12 then table.insert(parts, "...") break end
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return tostring(v)
end
do
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		for _, remote in remotes:GetDescendants() do
			if remote:IsA("RemoteEvent") then
				local rname = remote.Name
				track(remote.OnClientEvent:Connect(function(...)
					if not tracking then return end
					local args = table.pack(...)
					if not loggedRemotes[rname] then
						loggedRemotes[rname] = true
						local dump = {}
						for i = 1, args.n do dump[i] = shortDump(args[i], 0) end
						print(("[DagonHub][Rewards] remote %s fired during Dagon: %s"):format(
							rname, string.sub(table.concat(dump, " | "), 1, 300)))
					end
					if containsAny(normalize(rname), CFG.REWARD_REMOTE_WORDS) then
						for i = 1, args.n do scanArgs(args[i], 0) end
					end
				end))
			end
		end
	end
end
local function snapshotStats(): { [string]: number }
	local snap = {}
	for k, v in LocalPlayer:GetAttributes() do
		if type(v) == "number" then
			snap["@" .. k] = v
			statLabel["@" .. k] = k
		end
	end
	for _, d in LocalPlayer:GetDescendants() do
		if not d:IsDescendantOf(PlayerGui) then
			if d:IsA("IntValue") or d:IsA("NumberValue") then
				local key = d:GetFullName()
				snap[key] = (d :: any).Value
				statLabel[key] = d.Name
			end
			for k, v in d:GetAttributes() do
				if type(v) == "number" then
					local key = d:GetFullName() .. "@" .. k
					snap[key] = v
					statLabel[key] = k
				end
			end
		end
	end
	return snap
end
local function whitelistName(name: string): string?
	local n = normalize(name)
	for _, entry in CFG.REWARD_WHITELIST do
		if string.find(n, normalize(entry[2]), 1, true) then
			return entry[1]
		end
	end
	return nil
end
local function statIgnored(label: string): boolean
	local n = normalize(label)
	if string.find(n, "TICKET", 1, true) then return false end
	return containsAny(n, CFG.REWARD_STAT_IGNORE)
end
local lastSignature = ""
local function renderRewards(lines: { { any } })
	local sig = ""
	for _, l in lines do sig ..= l[1] .. l[2] .. ";" end
	if sig == lastSignature then return end
	lastSignature = sig
	for _, child in rewardList:GetChildren() do
		if child:IsA("TextLabel") or child:IsA("Frame") then child:Destroy() end
	end
	if #lines == 0 then
		text({
			Text = tracking and "Waiting for drops..." or "No tracked drops this time",
			TextSize = 11,
			TextColor3 = Theme.Sub,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 18),
			Parent = rewardList,
		})
		return
	end
	for i, l in lines do
		if i > 14 then break end
		local line = create("Frame", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = rewardList,
		})
		text({ Text = l[1], TextSize = 12, Size = UDim2.new(1, -60, 1, 0), Parent = line })
		text({
			Text = "+" .. l[2],
			Font = FONT_MONO,
			TextSize = 12,
			TextColor3 = Theme.Accent,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0, 60, 1, 0),
			Parent = line,
		})
	end
end
local function formatNumber(n: number): string
	local s = tostring(math.floor(n))
	local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (formatted:gsub("^,", ""))
end
task.spawn(function()
	while State.alive and screenGui.Parent do
		local fighting = State.phase == "Fighting" and not State.raidActive and State.farmEnabled
		if fighting and not tracking then
			tracking = true
			table.clear(current)
			table.clear(currentOrder)
			statStart = snapshotStats()
			rewardScale.Scale = 0.85
			tween(rewardScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		if tracking and fighting then
			trackUntil = os.clock() + CFG.REWARD_TAIL_SECONDS
		end
		if tracking and not fighting and os.clock() > trackUntil then
			tracking = false
			lastEndedAt = os.clock()
			sessionDagons += 1
			local parts = {}
			for _, key in currentOrder do
				table.insert(parts, ("+%d %s"):format(current[key], displayNames[key]))
			end
			print(("[DagonHub][Rewards] Dagon #%d done: %s"):format(sessionDagons,
				#parts > 0 and table.concat(parts, ", ") or "nothing detected"))
			if Builtin.onDagonDone then
				local list = {}
				for _, key in currentOrder do
					table.insert(list, { name = displayNames[key], amount = current[key] })
				end
				task.spawn(pcall, Builtin.onDagonDone, sessionDagons, list)
			end
		end
		local show = State.showRewards and (tracking or os.clock() - lastEndedAt < CFG.REWARD_SHOW_SECONDS)
		rewardPanel.Visible = show
		if show then
			local announced: { [string]: number } = {}
			for _, key in currentOrder do
				local shown = whitelistName(displayNames[key])
				if shown then announced[shown] = (announced[shown] or 0) + current[key] end
			end
			local fromStats: { [string]: number } = {}
			if statStart then
				local now = snapshotStats()
				for key, startValue in statStart :: { [string]: number } do
					local value = now[key]
					if value and value > startValue then
						local shown = whitelistName(statLabel[key] or key)
						if shown then fromStats[shown] = (fromStats[shown] or 0) + (value - startValue) end
					end
				end
			end
			local lines: { { any } } = {}
			for _, entry in CFG.REWARD_WHITELIST do
				local amount = announced[entry[1]] or fromStats[entry[1]]
				if amount and amount > 0 then
					table.insert(lines, { entry[1], formatNumber(amount) })
				end
			end
			renderRewards(lines)
			if tracking then
				rewardStatus.Text = State.phase == "Fighting" and "Fighting Dagon..." or "Collecting rewards..."
			else
				rewardStatus.Text = ("Last Dagon - %ds ago"):format(math.floor(os.clock() - lastEndedAt))
			end
			rewardFooter.Text = ("Session: %d Dagon%s"):format(sessionDagons, sessionDagons == 1 and "" or "s")
		end
		task.wait(1)
	end
end)
sectionHeader("Overlays")
createToggle("Dagon rewards popup", "Shows tickets/rerolls/potions from each Dagon, mid-screen", true, function(on)
	State.showRewards = on
end)
end
buildExtras()
content = miscPage
sectionHeader("Tools")
local toolsRow = buttonRow()
local scanButton = createButton(toolsRow, "Scan (prints to F9)", false, UDim2.fromScale(1, 0))
withHint(scanButton, "Prints what the script can find on screen and in the world")
sectionHeader("Info")
infoLine("Button clicks").Text = clickMethodName()
infoLine("Anti-AFK method").Text = antiAfkMethod()
infoLine("Hide/show menu").Text = TOGGLE_MENU_KEY.Name
content = raidPage
sectionHeader("Raid status")
local raidCard = create("Frame", {
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = Theme.Row,
	LayoutOrder = nextOrder(),
	Parent = content,
}, {
	corner(4),
	create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
	create("UIPadding", {
		PaddingTop = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 7),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}),
}) :: Frame
local raidWindowLabel = text({
	Text = "Raids: closed",
	Font = FONT_BOLD,
	TextSize = 12,
	Size = UDim2.new(1, 0, 0, 18),
	LayoutOrder = 1,
	Parent = raidCard,
})
local raidNowLabel = text({
	Text = "Idle",
	TextSize = 11,
	TextColor3 = Theme.SubText,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Size = UDim2.new(1, 0, 0, 14),
	LayoutOrder = 3,
	Parent = raidCard,
})
local raidListLabel = text({
	Text = "Raids: open the Worlds menu or press Scan raids",
	TextSize = 11,
	TextColor3 = Theme.SubText,
	TextWrapped = true,
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.new(1, 0, 0, 14),
	LayoutOrder = 4,
	Parent = raidCard,
})
local raidTimerLabel = text({
	Text = "Timer: not seen yet",
	Font = FONT_MONO,
	TextSize = 11,
	TextColor3 = Theme.Accent,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Size = UDim2.new(1, 0, 0, 15),
	LayoutOrder = 2,
	Parent = raidCard,
})
local raidSignalLabel = text({
	Text = "Last signal: none yet",
	TextSize = 10,
	TextColor3 = Theme.SubText,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Size = UDim2.new(1, 0, 0, 13),
	LayoutOrder = 5,
	Parent = raidCard,
})
sectionHeader("Automation")
createToggle("Auto fight boss", "In a raid world: teleport to its boss and keep fighting it", false, function(on)
	State.autoFightBoss = on
	if not on and State.raidActive and string.sub(State.raidCurrent, 1, 5) == "Boss:" then
		State.raidStop = true
	end
end)
State.priority = State.priority or "Dagon"
do
	local prioRow = buttonRow()
	local dagonB = createButton(prioRow, "Dagon first", State.priority == "Dagon", UDim2.fromScale(0.5, 0))
	local raidB = createButton(prioRow, "Raids first", State.priority == "Raids", UDim2.fromScale(0.5, 0))
	withHint(dagonB, "Raids wait for a Dagon fight, and a Dagon spawning stops the raid until it's dead")
	withHint(raidB, "Raids start as soon as they open, even in the middle of a Dagon fight")
	local function paint()
		dagonB.BackgroundColor3 = if State.priority == "Dagon" then Theme.Accent else Theme.Row
		raidB.BackgroundColor3 = if State.priority == "Raids" then Theme.Accent else Theme.Row
		dagonB.TextColor3 = if State.priority == "Dagon" then Theme.Bg else Theme.Text
		raidB.TextColor3 = if State.priority == "Raids" then Theme.Bg else Theme.Text
	end
	local env3 = getfenv() :: any
	pcall(function()
		if type(env3.isfile) == "function" and env3.isfile("DagonHub/priority.txt") then
			local v = env3.readfile("DagonHub/priority.txt")
			if v == "Raids" or v == "Dagon" then State.priority = v end
		end
	end)
	local function choose(v: string)
		State.priority = v
		pcall(function() env3.writefile("DagonHub/priority.txt", v) end)
		paint()
		setStatus("Priority: " .. v .. " first")
	end
	Builtin.setPriority = choose
	track(dagonB.MouseButton1Click:Connect(function() choose("Dagon") end))
	track(raidB.MouseButton1Click:Connect(function() choose("Raids") end))
	paint()
end
createToggle("Auto raids", "Runs every raid each time they open", false, function(on)
	State.raidsEnabled = on
	if not on then State.raidStop = true end
end)
createToggle("Nightmare mode", "Picks Nightmare before every fight", true, function(on)
	State.raidNightmare = on
end)
createToggle("Log raid signals", "Debug: prints raid changes to F9/log (costs FPS)", false, function(on)
	State.raidLogSignals = on
end)
local raidButtons = create("Frame", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(),
	Parent = content,
}, {
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}),
}) :: Frame
local runRaidsButton  = createButton(raidButtons, "Run raids now", true, UDim2.new(0.5, -2, 1, 0))
local scanRaidsButton = createButton(raidButtons, "Scan raids", false, UDim2.new(0.5, -2, 1, 0))
withHint(runRaidsButton, "Run every raid once right now (ignores the timer)")
withHint(scanRaidsButton, "Prints raid worlds, timer and boss info to F9")
local learnRow = create("Frame", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(),
	Parent = content,
}) :: Frame
local learnButton = createButton(learnRow, "Re-learn raid spots", false, UDim2.fromScale(1, 0))
withHint(learnButton, "Visit each raid once to save its position and boss")
track(learnButton.MouseButton1Click:Connect(function()
	if State.raidActive then return end
	task.spawn(learnRaidSpots, true)
end))
track(runRaidsButton.MouseButton1Click:Connect(function()
	if State.raidActive then
		State.raidStop = true
		setStatus("Stopping raids...")
		return
	end
	task.spawn(function()
		State.raidOpenedAt = os.clock()
		runRaids(true)
	end)
end))
local raidScanBusy = false
track(scanRaidsButton.MouseButton1Click:Connect(function()
	if raidScanBusy then return end
	raidScanBusy = true
	task.spawn(function()
		local ok, err = pcall(printRaidScan)
		if not ok then warn("[DagonHub] Raid scan failed: " .. tostring(err)) end
		raidListLabel.Text = "Raids: " .. raidNames()
		setStatus("Raid scan done - see F9")
		raidScanBusy = false
	end)
end))
task.spawn(function()
	local lastListRefresh = -math.huge
	while State.alive and screenGui.Parent do
		local function clock(secs: number): string
			secs = math.max(0, math.floor(secs))
			if secs >= 3600 then
				return ("%d:%02d:%02d"):format(math.floor(secs / 3600), math.floor(secs / 60) % 60, secs % 60)
			end
			return ("%d:%02d"):format(math.floor(secs / 60), secs % 60)
		end
		local timerKind, timerLeft, timerText = Builtin.raidTimer()
		if State.raidWindowOpen then
			raidWindowLabel.Text = "Raids open"
			raidWindowLabel.TextColor3 = Theme.Accent
		elseif timerKind == "opens" then
			raidWindowLabel.Text = "Raids closed"
			raidWindowLabel.TextColor3 = Theme.Text
		else
			raidWindowLabel.Text = "Raids closed - waiting for signal"
			raidWindowLabel.TextColor3 = Theme.Text
		end
		if timerKind then
			raidTimerLabel.Text = ("%s %s"):format(
				timerKind == "ends" and "Ends in" or "Opens in", clock(timerLeft :: number))
		elseif timerText ~= "" then
			raidTimerLabel.Text = "Timer: " .. timerText
		end
		if State.raidActive then
			raidNowLabel.Text = "Running: " .. (State.raidCurrent ~= "" and State.raidCurrent or "starting...")
		elseif State.raidsDoneThisWindow and State.raidWindowOpen then
			raidNowLabel.Text = "All raids done this window"
		else
			raidNowLabel.Text = ("Raids done: %d - saved spots: %d"):format(
				State.raidsCompleted, State.raidSpotsCount)
		end
		runRaidsButton.Text = State.raidActive and "Stop raids" or "Run raids now"
		raidSignalLabel.Text = "Last signal: " .. State.raidLastSignal
		if os.clock() - lastListRefresh > 15 and not State.raidActive then
			lastListRefresh = os.clock()
			local names = raidNames()
			if names ~= "none found" then
				raidListLabel.Text = "Raids: " .. names
			end
		end
		task.wait(0.5)
	end
end)
local function buildConfigTab()
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local CONFIG_DIR = "DagonHub/configs"
	local AUTOLOAD_PATH = "DagonHub/autoload_" .. LocalPlayer.Name .. ".txt"
	local SHARED_AUTOLOAD = "DagonHub/autoload.txt"
	local SCRIPT_COPY = "DagonHub/DagonFarmHub.lua"
	local function canFiles(): boolean
		return type(env.writefile) == "function" and type(env.readfile) == "function" and type(env.isfile) == "function"
	end
	local function ensureDir()
		pcall(function()
			if type(env.isfolder) == "function" and not env.isfolder(CONFIG_DIR) then
				env.makefolder(CONFIG_DIR)
			end
		end)
	end
	local function cleanName(n: string): string
		n = string.gsub(n or "", "[^%w%s%-_]", "")
		n = string.gsub(n, "^%s+", "")
		return (string.gsub(n, "%s+$", ""))
	end
	local function collect()
		local data = { toggles = {}, attackDelay = State.attackDelay }
		for name, t in toggleRegistry do data.toggles[name] = t.get() end
		return data
	end
	local function apply(data: any)
		if type(data) ~= "table" then return end
		if type(data.attackDelay) == "number" then setDelay(data.attackDelay) end
		local master: boolean? = nil
		for _, name in toggleOrder do
			local v = type(data.toggles) == "table" and data.toggles[name]
			if type(v) == "boolean" and toggleRegistry[name] then
				if name == "Master Farm" then master = v else toggleRegistry[name].set(v) end
			end
		end
		if master ~= nil then toggleRegistry["Master Farm"].set(master) end -- last, after everything else
	end
	local function listConfigs(): { string }
		local names = {}
		if type(env.listfiles) == "function" then
			pcall(function()
				for _, path in env.listfiles(CONFIG_DIR) do
					local n = string.match(tostring(path), "([^/\\]+)%.json$")
					if n then table.insert(names, n) end
				end
			end)
		end
		table.sort(names)
		return names
	end
	Builtin.listConfigs = listConfigs
	local function configPath(name: string): string
		return CONFIG_DIR .. "/" .. name .. ".json"
	end
	local function saveConfig(name: string): boolean
		if not canFiles() then return false end
		ensureDir()
		return (pcall(env.writefile, configPath(name), Http:JSONEncode(collect())))
	end
	Builtin.saveConfig = saveConfig
	Builtin.setAutoload = function(name: string)
		pcall(env.writefile, AUTOLOAD_PATH, name)
	end
	local function loadConfig(name: string): boolean
		if not canFiles() then return false end
		local ok, data = pcall(function()
			if not env.isfile(configPath(name)) then return nil end
			return Http:JSONDecode(env.readfile(configPath(name)))
		end)
		if not ok or not data then return false end
		apply(data)
		return true
	end
	Builtin.loadConfig = loadConfig
	local function getAutoload(): string
		if not canFiles() then return "" end
		local ok, v = pcall(function()
			if env.isfile(AUTOLOAD_PATH) then return env.readfile(AUTOLOAD_PATH) end
			return env.isfile(SHARED_AUTOLOAD) and env.readfile(SHARED_AUTOLOAD) or ""
		end)
		return ok and v or ""
	end
	content = configPage
	sectionHeader("Configs")
	local nameRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Theme.Row,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, { corner(4) })
	local nameBox = create("TextBox", {
		Text = "",
		PlaceholderText = "config name",
		PlaceholderColor3 = Theme.Dim,
		Font = FONT,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Parent = nameRow,
	}) :: TextBox
	local row1 = buttonRow()
	local saveB = createButton(row1, "Save", true, UDim2.new(1 / 3, -3, 0, 0))
	local loadB = createButton(row1, "Load", false, UDim2.new(1 / 3, -3, 0, 0))
	local delB = createButton(row1, "Delete", false, UDim2.new(1 / 3, -2, 0, 0))
	local row2 = buttonRow()
	local autoB = createButton(row2, "Set as autoload", false, UDim2.new(0.5, -2, 0, 0))
	local clearB = createButton(row2, "Clear autoload", false, UDim2.new(0.5, -2, 0, 0))
	withHint(saveB, "Save all current toggles + attack delay under this name")
	withHint(autoB, "Load this config automatically every time the script starts")
	local autoLabel = infoLine("Autoload")
	sectionHeader("Saved configs")
	local listHolder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, { create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) }) :: Frame
	local function refresh()
		for _, c in listHolder:GetChildren() do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local auto = getAutoload()
		autoLabel.Text = auto ~= "" and auto or "none"
		local names = listConfigs()
		if #names == 0 then
			text({ Text = "none yet", TextSize = 11, TextColor3 = Theme.Dim, Size = UDim2.new(1, 0, 0, 18), Parent = listHolder })
		end
		for i, n in names do
			local b = create("TextButton", {
				Text = n .. (n == auto and "   - autoload" or ""),
				Font = FONT,
				TextSize = 11,
				TextColor3 = n == auto and Theme.Accent or Theme.Sub,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Row,
				Size = UDim2.new(1, 0, 0, 22),
				LayoutOrder = i,
				Parent = listHolder,
			}, { corner(4), create("UIPadding", { PaddingLeft = UDim.new(0, 10) }) }) :: TextButton
			hover(b, Theme.Row, Theme.RowHover)
			track(b.MouseButton1Click:Connect(function() nameBox.Text = n end))
		end
	end
	local function currentName(): string?
		local n = cleanName(nameBox.Text)
		if n == "" then
			setStatus("Type a config name first")
			return nil
		end
		return n
	end
	track(saveB.MouseButton1Click:Connect(function()
		local n = currentName()
		if not n then return end
		setStatus(saveConfig(n) and ("Saved config: " .. n) or "Couldn't save (no file access)")
		refresh()
	end))
	track(loadB.MouseButton1Click:Connect(function()
		local n = currentName()
		if not n then return end
		setStatus(loadConfig(n) and ("Loaded config: " .. n) or ("No config named " .. n))
	end))
	track(delB.MouseButton1Click:Connect(function()
		local n = currentName()
		if not n then return end
		if type(env.delfile) == "function" then pcall(env.delfile, configPath(n)) end
		if getAutoload() == n then pcall(env.writefile, AUTOLOAD_PATH, "") end
		setStatus("Deleted config: " .. n)
		refresh()
	end))
	track(autoB.MouseButton1Click:Connect(function()
		local n = currentName()
		if not n then return end
		if not (canFiles() and env.isfile(configPath(n))) then saveConfig(n) end
		pcall(env.writefile, AUTOLOAD_PATH, n)
		setStatus("Autoload for " .. LocalPlayer.Name .. ": " .. n)
		refresh()
	end))
	track(clearB.MouseButton1Click:Connect(function()
		pcall(env.writefile, AUTOLOAD_PATH, "")
		setStatus("Autoload cleared for " .. LocalPlayer.Name)
		refresh()
	end))
	sectionHeader("Server")
	State.rerunOnTeleport = true
	State.autoRejoin = true
	local queue = env.queue_on_teleport or env.queueonteleport
		or (type(env.syn) == "table" and env.syn.queue_on_teleport) or nil
	local scriptUrl = type(env.getgenv) == "function" and env.getgenv().KatHubURL or nil
	local QUEUE_CODE = if type(scriptUrl) == "string" and scriptUrl ~= ""
		then ('if game.PlaceId == %d then getgenv().KatHubAutoRun = true getgenv().KatHubURL = %q pcall(function() loadstring(game:HttpGet(%q))() end) end')
			:format(game.PlaceId, scriptUrl, scriptUrl)
		else ('if game.PlaceId == %d then getgenv().KatHubAutoRun = true pcall(function() loadstring(readfile("%s"))() end) end')
			:format(game.PlaceId, SCRIPT_COPY)
	local queued = false
	local function queueRerun()
		if queued or not State.rerunOnTeleport then return end
		if not queue then
			warnThrottled("rerun", "Re-run after teleport: this executor has no queue_on_teleport")
			return
		end
		if not scriptUrl and not (canFiles() and env.isfile(SCRIPT_COPY)) then
			warnThrottled("rerun", "Re-run after teleport: script copy missing (workspace/" .. SCRIPT_COPY .. ")")
			return
		end
		queued = pcall(queue, QUEUE_CODE)
		if queued then print("[DagonHub] Will re-run automatically after the next teleport") end
	end
	Builtin.queueRerun = queueRerun
	track(LocalPlayer.OnTeleport:Connect(function(state)
		if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
			queueRerun()
		end
	end))
	local rejoining = false
	local function tryRejoin(reason: string)
		if rejoining then return end
		do
			local text = reason
			pcall(function()
				local m = GuiService:GetErrorMessage()
				if m and m ~= "" then text = m end
			end)
			local u = string.upper(text)
			local takenOver = string.find(u, "SAME ACCOUNT", 1, true) or string.find(u, "DIFFERENT DEVICE", 1, true)
				or string.find(u, "ANOTHER DEVICE", 1, true) or string.find(u, "273", 1, true)
			if takenOver or State.closeOnDisconnect then
				rejoining = true
				print("[DagonHub] Disconnected (" .. text .. ") - closing this Roblox window")
				if Builtin.alert then
					pcall(Builtin.alert, { title = "Disconnected", description = ("**%s**: %s\nClosing the window so Account Manager relaunches it."):format(LocalPlayer.Name, text), color = 0xE74C3C }, false)
				end
				task.delay(3, function()
					pcall(function() game:Shutdown() end)
				end)
				return
			end
		end
		if not State.autoRejoin then return end
		rejoining = true
		print("[DagonHub] Disconnected (" .. reason .. ") - rejoining this same server")
		queueRerun()
		for attempt = 1, 30 do
			local ok, err = pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
			end)
			if not ok then
				warn(("[DagonHub] Rejoin try %d failed: %s"):format(attempt, tostring(err)))
			end
			task.wait(10)
		end
		warn("[DagonHub] Couldn't rejoin this server (it may have shut down). Not joining a public server.")
		rejoining = false
	end
	track(GuiService.ErrorMessageChanged:Connect(function(msg)
		if msg and msg ~= "" then tryRejoin(msg) end
	end))
	pcall(function()
		local prompt = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
		local overlay = prompt and prompt:FindFirstChild("promptOverlay")
		if overlay then
			track(overlay.ChildAdded:Connect(function(child)
				if child.Name == "ErrorPrompt" then tryRejoin("error prompt") end
			end))
		end
	end)
	createToggle("Re-run after teleport", "Runs this script again when the game moves you to a new server", true, function(on)
		State.rerunOnTeleport = on
		if on then queueRerun() end
	end)
	createToggle("Auto-rejoin same server", "If you get disconnected, rejoin this exact server - never a public one", true, function(on)
		State.autoRejoin = on
	end)
	State.closeOnDisconnect = true
	createToggle("Close Roblox on disconnect", "For Roblox Account Manager: close the kicked window so RAM relaunches into your private server (turns off auto-rejoin)", true, function(on)
		State.closeOnDisconnect = on
	end)
	State.privateOnly = true
	createToggle("Private servers only", "If a teleport, rejoin or game update drops you into a public server while you're away, stop and leave the game", true, function(on)
		State.privateOnly = on
	end)
	do
		local env4 = getfenv() :: any
		local g = type(env4.getgenv) == "function" and env4.getgenv() or {}
		local autoRun = g.KatHubAutoRun == true
		g.KatHubAutoRun = nil
		local serverLine = infoLine("This server")
		serverLine.Text = "checking..."
		Builtin.strangersInServer = function(): { string }
			local allowed: { [string]: boolean } = {}
			local list = "Celxrix, lxvjae, thisgameismudd"
			pcall(function()
				if type(env4.isfile) == "function" and env4.isfile("DagonHub/allowed_players.txt") then
					list = list .. "," .. env4.readfile("DagonHub/allowed_players.txt")
				elseif type(env4.writefile) == "function" then
					env4.writefile("DagonHub/allowed_players.txt", "Celxrix, lxvjae, thisgameismudd")
				end
			end)
			for name in string.gmatch(list, "[^,%s]+") do allowed[string.lower(name)] = true end
			allowed[string.lower(LocalPlayer.Name)] = true
			local out = {}
			for _, plr in Players:GetPlayers() do
				if not allowed[string.lower(plr.Name)] then table.insert(out, plr.Name) end
			end
			return out
		end
		task.spawn(function()
			task.wait(8)
			local strangers = Builtin.strangersInServer()
			local isPublic = #strangers > 0
			serverLine.Text = if isPublic then ("public (%d others)"):format(#strangers) else "private (only your accounts)"
			print(("[DagonHub] Server check: %d other players%s autoRun=%s"):format(#strangers,
				#strangers > 0 and (" (" .. table.concat(strangers, ", ", 1, math.min(#strangers, 5)) .. ")") or "",
				tostring(autoRun)))
			if not (autoRun and isPublic) then return end
			local hunting = false
			pcall(function()
				local d = game:GetService("HttpService"):JSONDecode(env4.readfile("DagonHub/weather_hunt_" .. LocalPlayer.Name .. ".json"))
				hunting = type(d) == "table" and d.on == true
			end)
			if hunting then return end
			if not State.privateOnly then return end
			warn("[DagonHub] Auto-joined a PUBLIC server - stopping and leaving (private servers only)")
			if Builtin.webhookSend then
				Builtin.webhookSend({ title = "Left a public server", color = 0xE74C3C,
					description = LocalPlayer.Name .. " was moved into a public server after a reset/update and left it." })
			end
			State.farmEnabled = false
			State.raidsEnabled = false
			for i = 10, 1, -1 do
				setStatus(("Public server - leaving in %ds (turn off 'Private servers only' to stay)"):format(i))
				task.wait(1)
				if not State.privateOnly or not State.alive then setStatus("Staying in this public server") return end
			end
			task.wait(1)
			LocalPlayer:Kick("KatHub: you were moved into a public server while AFK, so it left. Rejoin your private server.")
			task.wait(2)
			pcall(function() game:Shutdown() end)
		end)
	end
	infoLine("Re-run support").Text = queue and "yes" or "no"
	queueRerun()
	sectionHeader("Boats")
	local BOAT_WORDS = { "BOAT", "SHIP", "VESSEL", "RAFT", "YACHT", "SAIL", "LAUNCH", "MOOR", "DOCK", "TRAVEL" }
	local function boatHit(s: string): boolean
		local u = string.upper(s)
		for _, w in BOAT_WORDS do
			if string.find(u, w, 1, true) then return true end
		end
		return false
	end
	local function dump(v: any, depth: number?): string
		depth = depth or 0
		if type(v) == "table" then
			if (depth :: number) > 2 then return "{...}" end
			local parts = {}
			for k, x in v do
				table.insert(parts, tostring(k) .. "=" .. dump(x, (depth :: number) + 1))
				if #parts > 30 then table.insert(parts, "...") break end
			end
			return "{" .. table.concat(parts, ", ") .. "}"
		elseif typeof(v) == "Instance" then
			return v:GetFullName()
		end
		return tostring(v)
	end
	local boatRow = buttonRow()
	local boatScanB = createButton(boatRow, "Scan boats (to log)", false, UDim2.fromScale(1, 0))
	withHint(boatScanB, "Writes boat types, stats, launch points and owned boats to the log")
	track(boatScanB.MouseButton1Click:Connect(function()
		task.spawn(function()
			local function p(...) print("[DagonHub][Boats]", ...) end
			p("============ BOAT SCAN ============")
			local assets = ReplicatedStorage:FindFirstChild("FishingAssets")
			local boats = assets and assets:FindFirstChild("Boats")
			if boats then
				for _, b in boats:GetChildren() do
					local attrs = {}
					for k, v in b:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
					p(("TYPE %s  %s"):format(b.Name, table.concat(attrs, ", ")))
				end
			end
			local launches = workspace:FindFirstChild("BoatLaunches")
			if launches then
				for _, d in launches:GetDescendants() do
					local extra = ""
					if d:IsA("ProximityPrompt") then
						extra = (" action=%q object=%q key=%s hold=%.1f"):format(d.ActionText, d.ObjectText, d.KeyboardKeyCode.Name, d.HoldDuration)
					elseif d:IsA("BasePart") then
						extra = " at " .. tostring(d.Position)
					end
					local attrs = {}
					for k, v in d:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
					p(("LAUNCH %s [%s]%s %s"):format(d:GetFullName(), d.ClassName, extra, table.concat(attrs, ", ")))
				end
			end
			local live = workspace:FindFirstChild("FishingBoats")
			if live then
				for _, b in live:GetChildren() do
					local attrs = {}
					for k, v in b:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
					p(("SPAWNED %s [%s] %s"):format(b:GetFullName(), b.ClassName, table.concat(attrs, ", ")))
				end
			end
			local modules = ReplicatedStorage:FindFirstChild("ModuleScripts")
			if modules then
				for _, m in modules:GetChildren() do
					if m:IsA("ModuleScript") and (boatHit(m.Name) or string.find(string.upper(m.Name), "FISH", 1, true)) then
						local ok, data = pcall(require, m)
						if ok and type(data) == "table" then
							local found = 0
							for k, v in data do
								if boatHit(tostring(k)) or (type(v) == "table" and type(k) == "string" and string.find(k, "boat_", 1, true)) then
									found += 1
									if found <= 20 then p(("MODULE %s.%s = %s"):format(m.Name, tostring(k), dump(v))) end
								end
							end
							if boatHit(m.Name) and found == 0 then
								p(("MODULE %s = %s"):format(m.Name, string.sub(dump(data), 1, 600)))
							end
						else
							p(("MODULE %s (could not read: %s)"):format(m.Name, tostring(data)))
						end
					end
				end
			end
			for _, d in LocalPlayer:GetDescendants() do
				if not d:IsDescendantOf(PlayerGui) then
					if boatHit(d.Name) and d:IsA("ValueBase") then
						p(("YOUR %s = %s"):format(d:GetFullName(), tostring((d :: any).Value)))
					end
					for k, v in d:GetAttributes() do
						if boatHit(k) then p(("YOUR %s@%s = %s"):format(d:GetFullName(), k, tostring(v))) end
					end
				end
			end
			for k, v in LocalPlayer:GetAttributes() do
				if boatHit(k) then p(("YOUR @%s = %s"):format(k, tostring(v))) end
			end
			p("===================================")
			setStatus("Boat scan done - say 'check the log'")
		end)
	end))
	State.recordBoats = false
	local hooked = false
	local function startRecorder()
		if hooked then return end
		local hookmeta = env.hookmetamethod
		local getnc = env.getnamecallmethod
		local checkcaller = env.checkcaller
		if type(hookmeta) ~= "function" or type(getnc) ~= "function" then
			warn("[DagonHub] Recorder: this executor can't watch remote calls (no hookmetamethod)")
			return
		end
		hooked = true
		local original
		original = hookmeta(game, "__namecall", function(self, ...)
			if State.recordBoats and not (checkcaller and checkcaller()) then
				local ok, method = pcall(getnc)
				if ok and (method == "FireServer" or method == "InvokeServer") then
					local isRemote, name = pcall(function() return self.Name end)
					if isRemote and type(name) == "string" then
						local args = table.pack(...)
						task.spawn(function()
							print(("[DagonHub][BoatRec] %s:%s(%s)"):format(name, method, dump(args)))
						end)
					end
				end
			end
			return original(self, ...)
		end)
		print("[DagonHub] Recorder ready")
	end
	local ProximityPromptService = game:GetService("ProximityPromptService")
	track(ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if State.recordBoats then
			print(("[DagonHub][BoatRec] PROMPT %s action=%q object=%q"):format(prompt:GetFullName(), prompt.ActionText, prompt.ObjectText))
		end
	end))
	local liveBoats = workspace:FindFirstChild("FishingBoats")
	if liveBoats then
		track(liveBoats.ChildAdded:Connect(function(b)
			if State.recordBoats then
				task.wait(0.5)
				local attrs = {}
				for k, v in b:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
				local seats = {}
				for _, d in b:GetDescendants() do
					if d:IsA("Seat") or d:IsA("VehicleSeat") then table.insert(seats, d.Name .. "[" .. d.ClassName .. "]") end
				end
				print(("[DagonHub][BoatRec] BOAT SPAWNED %s %s seats: %s"):format(b:GetFullName(), table.concat(attrs, ", "), table.concat(seats, ", ")))
			end
		end))
	end
	local function watchSeat(character: Model)
		local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
		if humanoid then
			track(humanoid.Seated:Connect(function(active, seat)
				if State.recordBoats then
					print(("[DagonHub][BoatRec] SEATED=%s %s"):format(tostring(active), seat and seat:GetFullName() or ""))
				end
			end))
		end
	end
	if LocalPlayer.Character then task.spawn(watchSeat, LocalPlayer.Character) end
	track(LocalPlayer.CharacterAdded:Connect(watchSeat))
	local recRemotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	if recRemotes then
		for _, r in recRemotes:GetChildren() do
			local n = string.upper(r.Name)
			if r:IsA("RemoteEvent") and (string.find(n, "MINING") or string.find(n, "DIG")) then
				track(r.OnClientEvent:Connect(function(...)
					if State.recordBoats then
						local args = table.pack(...)
						task.spawn(function()
							print(("[DagonHub][Rec] server -> %s(%s)"):format(r.Name, string.sub(dump(args), 1, 1500)))
						end)
					end
				end))
			end
		end
	end
	createToggle("Record my actions (mining etc.)", "Debug: logs every game action while YOU do something once (mine an ore, dig...)", false, function(on)
		State.recordBoats = on
		if on then
			startRecorder()
			setStatus("Recording - mine a few ores yourself, then 'check the log'")
		end
	end)
	createToggle("Record boat actions", "Debug: logs what happens while YOU spawn/ride a boat once", false, function(on)
		State.recordBoats = on
		if on then
			startRecorder()
			setStatus("Recording - use a boat once, then 'check the log'")
		end
	end)
	refresh()
	applyAutoload = function()
		local n = getAutoload()
		if n ~= "" then
			if loadConfig(n) then
				print("[DagonHub] Autoloaded config: " .. n)
				setStatus("Autoloaded config: " .. n)
			else
				warn("[DagonHub] Autoload config not found: " .. n)
			end
		end
	end
end
Builtin.buildTeleportTab = function()
	local ISLANDS = { "Abandoned Island", "Twin Beaches", "Windmill Isle", "Sky Quarry" }
	local Http = game:GetService("HttpService")
	local env = getfenv() :: any
	local SPOTS_PATH = "DagonHub/island_tp.json"
	local saved: { [string]: { number } } = {}
	pcall(function()
		if type(env.isfile) == "function" and env.isfile(SPOTS_PATH) then
			saved = Http:JSONDecode(env.readfile(SPOTS_PATH))
		end
	end)
	local function saveSpot(name: string, pos: Vector3)
		saved[name] = { pos.X, pos.Y, pos.Z }
		pcall(function() env.writefile(SPOTS_PATH, Http:JSONEncode(saved)) end)
	end
	local KEYWORDS = {
		["Abandoned Island"] = { "ABANDONEDISLAND", "ABANDONED" },
		["Twin Beaches"] = { "TWINBEACHES", "TWINBEACH" },
		["Windmill Isle"] = { "WINDMILLISLE", "WINDMILL" },
		["Sky Quarry"] = { "SKYQUARRY" },
	}
	local function centerOf(obj: Instance): Vector3?
		if obj:IsA("BasePart") then return obj.Position end
		if obj:IsA("Model") then
			local ok, cf = pcall(function() return (obj :: Model):GetBoundingBox() end)
			if ok then return cf.Position end
		end
		if obj:IsA("BillboardGui") then
			local a = obj.Adornee or obj.Parent
			if a and a:IsA("BasePart") then return a.Position end
			if a and a:IsA("Attachment") then return a.WorldPosition end
		end
		if obj:IsA("Folder") or obj:IsA("Model") then
			local sum, n = Vector3.zero, 0
			for _, d in obj:GetDescendants() do
				if d:IsA("BasePart") then sum += d.Position n += 1 end
				if n >= 200 then break end
			end
			if n > 0 then return sum / n end
		end
		return nil
	end
	local ANCHORS = {
		["Abandoned Island"] = "IslandWaypointAnchor",
		["Twin Beaches"] = "IslandWaypoint_twin_beachesAnchor",
		["Windmill Isle"] = "IslandWaypoint_windmill_isleAnchor",
		["Sky Quarry"] = "IslandWaypoint_sky_quarryAnchor",
	}
	local function findIslandSpot(name: string): Vector3?
		local anchor = ANCHORS[name] and workspace:FindFirstChild(ANCHORS[name])
		if anchor and anchor:IsA("BasePart") then return anchor.Position end
		local keys = KEYWORDS[name] or { normalize(name) }
		local best: Vector3? = nil
		local own = PlayerGui:FindFirstChild(GUI_NAME)
		for i, obj in workspace:GetDescendants() do
			if i % 5000 == 0 then task.wait() end
			if not obj:IsDescendantOf(Players) and not (own and obj:IsDescendantOf(own)) then
				local n = normalize(obj.Name)
				local hit = false
				for _, k in keys do
					if n == k or (#k >= 8 and string.find(n, k, 1, true)) then hit = true break end
				end
				if not hit and obj:IsA("TextLabel") and normalize(obj.Text) == normalize(name) then
					local bb = obj:FindFirstAncestorOfClass("BillboardGui")
					if bb then obj = bb hit = true end
				end
				if hit then
					local p = centerOf(obj)
					if p then
						best = p
						if obj:IsA("Model") or obj:IsA("Folder") then break end -- the island itself: best match
					end
				end
			end
		end
		return best
	end
	local function groundAt(pos: Vector3): Vector3
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local char = LocalPlayer.Character
		params.FilterDescendantsInstances = char and { char } or {}
		local hit = workspace:Raycast(pos + Vector3.new(0, 400, 0), Vector3.new(0, -800, 0), params)
		if hit and hit.Instance ~= workspace.Terrain then
			return hit.Position + Vector3.new(0, 4, 0)
		end
		return pos + Vector3.new(0, 6, 0)
	end
	local function goToIsland(name: string)
		if State.raidActive then setStatus("Can't teleport during a raid") return end
		local root = getRoot()
		if not root then return end
		setStatus("Finding " .. name .. "...")
		local pos = findIslandSpot(name)
		if pos then
			saveSpot(name, pos)
		elseif saved[name] then
			local v = saved[name]
			pos = Vector3.new(v[1], v[2], v[3])
		end
		if not pos then
			warn("[DagonHub] Island teleport: couldn't find " .. name .. " in the map (not loaded yet?)")
			setStatus("Couldn't find " .. name .. " - get near it once so it's saved")
			return
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = true
		root.CFrame = CFrame.new(pos + Vector3.new(0, 30, 0))
		requestStreamAround(pos)
		task.wait(1)
		local landing = groundAt(pos)
		root.CFrame = CFrame.new(landing)
		root.Anchored = false
		print(("[DagonHub] Island teleport: %s at %d, %d, %d"):format(name, math.floor(landing.X), math.floor(landing.Y), math.floor(landing.Z)))
		setStatus("Teleported to " .. name .. (if State.farmEnabled then " (Master Farm will move you for the next island)" else ""))
	end
	content = Builtin.teleportPage
	sectionHeader("Islands")
	for _, name in ISLANDS do
		local row = buttonRow()
		local b = createButton(row, name, false, UDim2.fromScale(1, 0))
		withHint(b, "Teleport straight onto " .. name)
		track(b.MouseButton1Click:Connect(function()
			task.spawn(goToIsland, name)
		end))
	end
	Builtin.goToIsland = goToIsland
	local NPCS = {
		{ label = "Secret Seer", model = "SecretSeerNPC", at = Vector3.new(-125, 97, -40524) },
		{ label = "Secret Angler (when it's out)", model = "SecretAnglerNPC", at = Vector3.new(-209, 34, -40382) },
		{ label = "Hakari (Spin)", model = "HakariNPC", at = Vector3.new(6836, 267, -54381) },
		{ label = "Echidna", model = "Echidna NPC", at = Vector3.new(8993, 304, -60500) },
		{ label = "Lone Reader (secret)", model = "LoneReaderNPC", match = "LONEREADER" },
	}
	local function findNpc(modelName: string, match: string?): Instance?
		local npcs = workspace:FindFirstChild("NPCs")
		local exact = (npcs and npcs:FindFirstChild(modelName)) or workspace:FindFirstChild(modelName, true)
		if exact or not match then return exact end
		local function byName(root: Instance): Instance?
			for _, m in root:GetDescendants() do
				if m:IsA("Model") and string.find(normalize(m.Name), match, 1, true) then return m end
			end
			return nil
		end
		local hit = (npcs and byName(npcs)) or byName(workspace)
		if hit then return hit end
		for _, d in workspace:GetDescendants() do
			if d:IsA("TextLabel") and string.find(normalize(d.Text), match, 1, true) then
				local m = d:FindFirstAncestorWhichIsA("Model")
				if m then return m end
			end
		end
		return nil
	end
	local function goToNpc(npc: any)
		if State.raidActive then setStatus("Can't teleport during a raid") return end
		local root = getRoot()
		if not root then return end
		setStatus("Teleporting to " .. npc.label .. "...")
		local model = findNpc(npc.model, npc.match)
		if not model and not npc.at then
			setStatus(npc.label .. " isn't loaded here - go near it once, or run a game scan")
			return
		end
		if not model then
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
			root.CFrame = CFrame.new(npc.at + Vector3.new(0, 5, 0))
			requestStreamAround(npc.at)
			local deadline = os.clock() + 6
			repeat task.wait(0.25) model = findNpc(npc.model, npc.match) until model or os.clock() > deadline
			root.Anchored = false
		end
		local target = npc.at
		if model then
			local ok, p = pcall(function()
				if model:IsA("Model") then return (model :: Model):GetPivot() end
				return (model :: any).CFrame
			end)
			if ok and p then
				local cf = p :: CFrame
				target = (cf * CFrame.new(0, 0, -6)).Position
				root.CFrame = CFrame.lookAt(target, Vector3.new(cf.Position.X, target.Y, cf.Position.Z))
			else
				root.CFrame = CFrame.new(target + Vector3.new(0, 4, 0))
			end
		else
			root.CFrame = CFrame.new(target + Vector3.new(0, 4, 0))
		end
		print(("[DagonHub] NPC teleport: %s (%s)"):format(npc.label, model and model:GetFullName() or "not loaded - used saved spot"))
		setStatus("Teleported to " .. npc.label)
	end
	local PICKUP_FOLDERS = { "EvoPickupSpots", "DigChestPoints", "SixEyesSpots", "LXHarvestDrops" }
	local autoGrab = false
	local lastPickup: Instance? = nil
	local function pickupPos(obj: Instance): Vector3?
		local ok, p = pcall(function()
			if obj:IsA("BasePart") then return obj.Position end
			if obj:IsA("Model") then return (obj :: Model):GetPivot().Position end
			local part = obj:FindFirstChildWhichIsA("BasePart", true)
			return part and part.Position
		end)
		return ok and p or nil
	end
	local function grab(obj: Instance)
		local root = getRoot()
		local p = obj.Parent and pickupPos(obj)
		if not root or not p then return end
		if State.raidActive or State.phase == "Fighting" then return end
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(p + Vector3.new(0, 3, 0))
		task.wait(0.3)
		local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
		local env = getfenv() :: any
		if prompt and type(env.fireproximityprompt) == "function" then
			pcall(env.fireproximityprompt, prompt)
		end
		print("[DagonHub] Pickup: went to " .. obj:GetFullName())
	end
	local function onNewPickup(obj: Instance, folderName: string)
		task.wait(0.2)
		lastPickup = obj
		local p = pickupPos(obj)
		print(("[DagonHub] NEW PICKUP in %s: %s @ %s"):format(folderName, obj.Name,
			p and ("%d, %d, %d"):format(math.floor(p.X), math.floor(p.Y), math.floor(p.Z)) or "?"))
		setStatus("New pickup: " .. obj.Name .. " (" .. folderName .. ")")
		if autoGrab then grab(obj) end
	end
	for _, fname in PICKUP_FOLDERS do
		local f = workspace:FindFirstChild(fname)
		if f then
			track(f.ChildAdded:Connect(function(obj) onNewPickup(obj, fname) end))
		end
	end
	track(workspace.DescendantAdded:Connect(function(d)
		local cls = d.ClassName
		if cls == "TextLabel" or cls == "ProximityPrompt" then
			local text = if d:IsA("TextLabel") then d.Text
				elseif d:IsA("ProximityPrompt") then d.ObjectText .. " " .. d.ActionText else d.Name
			local up = string.upper(text)
			if string.find(up, "OTAKU") or string.find(up, "SECRET CARD") then
				local model = d:FindFirstAncestorOfClass("Model") or d
				print("[DagonHub] SECRET SPOTTED: " .. d:GetFullName() .. " - " .. text)
				setStatus("Secret spotted: " .. text)
				lastPickup = model
				if autoGrab then task.spawn(grab, model) end
			end
		end
	end))
	local npcFolder = workspace:FindFirstChild("NPCs")
	local function isSecretNpc(m: Instance): boolean
		if string.find(string.upper(m.Name), "SECRET") then return true end
		local nm = normalize(m.Name)
		if string.find(nm, "LONEREADER", 1, true) then
			local ok, cf = pcall(function() return (m :: any):GetPivot() end)
			print("[DagonHub] Lone Reader spawned: " .. m:GetFullName() .. (if ok and cf then (" @ %d, %d, %d"):format(cf.X, cf.Y, cf.Z) else ""))
			return true
		end
		for k in m:GetAttributes() do
			if string.find(string.upper(k), "SECRET") then return true end
		end
		return false
	end
	if npcFolder then
		track(npcFolder.ChildAdded:Connect(function(m)
			task.wait(0.5)
			if m.Parent and isSecretNpc(m) and m.Name ~= "SecretSeerNPC" then
				local p = pickupPos(m)
				local _ = p
				lastPickup = m
				if autoGrab then task.spawn(grab, m) end
			end
		end))
	end
	sectionHeader("Pickups")
	createToggle("Auto grab pickups", "Teleport to new pickups / secret spawns the moment they appear (not during Dagon or raids)", false, function(on)
		autoGrab = on
	end)
	local lastRow = buttonRow()
	local lastButton = createButton(lastRow, "Go to latest pickup", false, UDim2.fromScale(1, 0))
	withHint(lastButton, "Teleport to the newest pickup / secret spawn seen")
	track(lastButton.MouseButton1Click:Connect(function()
		if lastPickup and lastPickup.Parent then
			task.spawn(grab, lastPickup)
		else
			setStatus("No pickup seen yet - leave the script running")
		end
	end))
	sectionHeader("NPCs")
	for _, npc in NPCS do
		local row = buttonRow()
		local b = createButton(row, npc.label, false, UDim2.fromScale(1, 0))
		withHint(b, "Teleport in front of " .. npc.label)
		track(b.MouseButton1Click:Connect(function()
			task.spawn(goToNpc, npc)
		end))
	end
	content = configPage
	do
		local env2 = getfenv() :: any
		local PRIO_PATH = "DagonHub/raid_priority.txt"
		pcall(function()
			if type(env2.isfile) == "function" and env2.isfile(PRIO_PATH) then CFG.RAID_PRIORITY = env2.readfile(PRIO_PATH) end
		end)
		content = raidPage
		sectionHeader("Raid order")
		local known = {}
		local status = game:GetService("ReplicatedStorage"):FindFirstChild("RaidStatus")
		if status then
			for k in status:GetAttributes() do
				local id = string.match(k, "^Ready_(.+)$")
				if id then table.insert(known, id) end
			end
		end
		table.sort(known)
		local order: { string } = {}
		for w in string.gmatch(string.lower(CFG.RAID_PRIORITY or ""), "[^,]+") do
			w = string.gsub(string.gsub(w, "^%s+", ""), "%s+$", "")
			w = string.gsub(w, "%s+", "_") -- "soul king" -> soul_king
			if w ~= "" and not table.find(order, w) then table.insert(order, w) end
		end
		for _, id in known do
			if not table.find(order, id) then table.insert(order, id) end
		end
		local function pretty(id: string): string
			local out = {}
			for w in string.gmatch(id, "[^_]+") do table.insert(out, string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2)) end
			return table.concat(out, " ")
		end
		local list = create("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = content,
		}, { create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }) })
		local function save()
			CFG.RAID_PRIORITY = table.concat(order, ",")
			pcall(function() env2.writefile(PRIO_PATH, CFG.RAID_PRIORITY) end)
		end
		local rebuild: () -> ()
		local function arrow(parent: Instance, label: string, x: number, onClick: () -> ())
			local b = create("TextButton", {
				Text = label, Font = FONT_BOLD, TextSize = 10, TextColor3 = Theme.Sub,
				AutoButtonColor = false, BackgroundColor3 = Theme.Panel,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(22, 18),
				Parent = parent,
			}, { corner(3) }) :: TextButton
			hover(b, Theme.Panel, Theme.RowHover)
			track(b.MouseButton1Click:Connect(onClick))
		end
		function rebuild()
			for _, c in list:GetChildren() do
				if c:IsA("Frame") then c:Destroy() end
			end
			if #order == 0 then
				local row = create("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.Row, Parent = list }, { corner(4) })
				text({ Text = "Open raids once and the list fills in", TextSize = 11, TextColor3 = Theme.Sub,
					Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Parent = row })
				return
			end
			for i, id in order do
				local row = create("Frame", {
					Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.Row, LayoutOrder = i, Parent = list,
				}, { corner(4) }) :: Frame
				text({ Text = tostring(i), Font = FONT_MONO, TextSize = 11, TextColor3 = Theme.Accent,
					Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 16, 1, 0), Parent = row })
				text({ Text = pretty(id), TextSize = 12, Position = UDim2.fromOffset(28, 0),
					Size = UDim2.new(1, -90, 1, 0), Parent = row })
				arrow(row, "▲", -32, function()
					if i > 1 then order[i], order[i - 1] = order[i - 1], order[i] save() rebuild() end
				end)
				arrow(row, "▼", -6, function()
					if i < #order then order[i], order[i + 1] = order[i + 1], order[i] save() rebuild() end
				end)
			end
		end
		rebuild()
		save()
		Builtin.raidOrder = function(): { string } return order end
		Builtin.moveRaid = function(id: string, dir: string): boolean
			local i = table.find(order, id)
			if not i then return false end
			local j = if dir == "up" then i - 1 elseif dir == "down" then i + 1 elseif dir == "top" then 1 else i
			if j < 1 or j > #order or j == i then return true end
			local item = table.remove(order, i)
			table.insert(order, j, item)
			save()
			rebuild()
			return true
		end
		content = configPage
	end
	sectionHeader("Game update")
	local scanRow = buttonRow()
	local scanButton = createButton(scanRow, "Scan game (after an update)", false, UDim2.fromScale(1, 0))
	withHint(scanButton, "Writes raids, NPCs, fishing buttons and rods to DagonHub/scan_<name>.txt")
	Builtin.gameScanButton = scanButton
	track(scanButton.MouseButton1Click:Connect(function()
		task.spawn(function()
			setStatus("Scanning the game...")
			local env = getfenv() :: any
			local out = { ("=== KatHub scan %s - %s ==="):format(SCRIPT_VERSION, os.date("%Y-%m-%d %H:%M:%S")) }
			local function add(line: string) table.insert(out, line) end
			local function pos(inst: Instance): string
				local p: Vector3? = nil
				pcall(function()
					if inst:IsA("BasePart") then p = inst.Position
					elseif inst:IsA("Model") then p = (inst :: Model):GetPivot().Position end
				end)
				return p and ("%d, %d, %d"):format(math.floor(p.X), math.floor(p.Y), math.floor(p.Z)) or "?"
			end
			local wg = PlayerGui:FindFirstChild(WORLDS_GUI_NAME)
			if wg then
				local open = findWorldsOpenButton()
				if open then clickAnywhere(open) task.wait(1) end
				Builtin.worldsTab("Raids")
				task.wait(0.5)
				add("\n-- WorldsGui cards / buttons")
				for _, d in wg:GetDescendants() do
					if d:IsA("GuiObject") then
						local t = getText(d)
						if (t and t ~= "") or d:IsA("GuiButton") or string.find(d.Name, "^World_") or string.find(d.Name, "Raid") then
							add(("%s | %s | text=%q"):format(d:GetFullName(), d.ClassName, t or ""))
						end
					end
				end
				local frame = wg:FindFirstChild("WorldsFrame")
				if frame and frame:IsA("GuiObject") then frame.Visible = false end
			end
			add("\n-- NPCs (humanoid models)")
			for i, m in workspace:GetDescendants() do
				if i % 5000 == 0 then task.wait() end
				if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(m) then
					local prompt = m:FindFirstChildWhichIsA("ProximityPrompt", true)
					local labels = {}
					for _, d in m:GetDescendants() do
						if d:IsA("TextLabel") and d.Text ~= "" and #labels < 4 then table.insert(labels, d.Text) end
					end
					add(("%s @ %s%s | %s"):format(m:GetFullName(), pos(m),
						prompt and (" | prompt: %s / %s"):format(prompt.ObjectText, prompt.ActionText) or "",
						table.concat(labels, " / ")))
				end
			end
			add("\n-- ProximityPrompts")
			for i, p in workspace:GetDescendants() do
				if i % 5000 == 0 then task.wait() end
				if p:IsA("ProximityPrompt") then
					add(("%s @ %s | %s / %s"):format(p:GetFullName(), p.Parent and pos(p.Parent) or "?", p.ObjectText, p.ActionText))
				end
			end
			add("\n-- Fishing HUD")
			for _, sg in PlayerGui:GetChildren() do
				if string.find(string.upper(sg.Name), "FISH") then
					for _, d in sg:GetDescendants() do
						if d:IsA("GuiButton") or (d:IsA("TextLabel") and d.Text ~= "") then
							add(("%s | %s | text=%q"):format(d:GetFullName(), d.ClassName, getText(d) or ""))
						end
					end
				end
			end
			add("\n-- Rods (tools + inventory text with ROD)")
			local char = LocalPlayer.Character
			for _, holder in { LocalPlayer:FindFirstChild("Backpack"), char } do
				if holder then
					for _, t in holder:GetChildren() do
						if t:IsA("Tool") then add("tool: " .. t:GetFullName()) end
					end
				end
			end
			for _, d in PlayerGui:GetDescendants() do
				if d:IsA("TextLabel") and string.find(string.upper(d.Text), "ROD") then
					add(("%s | text=%q"):format(d:GetFullName(), d.Text))
				end
			end
			local function attrs(inst: Instance): string
				local t = {}
				for k, v in inst:GetAttributes() do table.insert(t, k .. "=" .. tostring(v)) end
				return #t > 0 and (" {" .. table.concat(t, ", ") .. "}") or ""
			end
			add("\n-- Obtainable folders")
			for _, fname in { "EvoPickupSpots", "DigChestPoints", "DigMarks", "SixEyesSpots", "LXHarvestDrops",
				"LXHarvestNodes", "LXHarvestMining", "LXHarvestTrees", "TravelSpots", "PortalModeGates", "Effects" } do
				local f = workspace:FindFirstChild(fname)
				if f then
					local kids = f:GetChildren()
					add(("%s: %d children"):format(fname, #kids))
					for i, c in kids do
						if i > 60 then add("  ...") break end
						local prompt = c:FindFirstChildWhichIsA("ProximityPrompt", true)
						local click = c:FindFirstChildWhichIsA("ClickDetector", true)
						add(("  %s (%s) @ %s%s%s%s"):format(c.Name, c.ClassName, pos(c), attrs(c),
							prompt and (" | prompt: %s / %s"):format(prompt.ObjectText, prompt.ActionText) or "",
							click and " | click" or ""))
					end
				end
			end
			add("\n-- Named like secret / otaku / card / pickup / collect / chest / reward")
			local seen = 0
			for i, d in game:GetDescendants() do
				if i % 5000 == 0 then task.wait() end
				local ok, n = pcall(function() return string.upper(d.Name) end)
				if ok and (string.find(n, "SECRET") or string.find(n, "OTAKU") or string.find(n, "PICKUP")
					or string.find(n, "COLLECT") or string.find(n, "CHEST") or string.find(n, "HIDDEN"))
					and not d:IsDescendantOf(PlayerGui) then
					seen += 1
					if seen > 150 then break end
					local okPos, where = pcall(pos, d)
					add(("%s (%s) @ %s%s"):format(d:GetFullName(), d.ClassName, okPos and where or "?", attrs(d)))
				end
			end
			for i, d in workspace:GetDescendants() do
				if i % 5000 == 0 then task.wait() end
				if (d:IsA("TextLabel") and string.find(string.upper(d.Text), "OTAKU"))
					or (d:IsA("ProximityPrompt") and string.find(string.upper(d.ObjectText .. d.ActionText), "SECRET")) then
					add("TEXT: " .. d:GetFullName())
				end
			end
			add("\n-- Riddle text on screen")
			for _, d in PlayerGui:GetDescendants() do
				if d:IsA("TextLabel") and string.find(string.upper(d.Text), "ISEKAID") then
					add(d:GetFullName() .. " = " .. d.Text)
					local holder = d.Parent and d.Parent.Parent
					if holder then
						for _, x in holder:GetDescendants() do
							if x:IsA("TextLabel") and x.Text ~= "" then add("   near: " .. x:GetFullName() .. " = " .. x.Text) end
						end
					end
				end
			end
			local remsS = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
			for _, rn in { "SecretSeerState", "SecretCardInfo", "SecretReveal" } do
				local r = remsS and remsS:FindFirstChild(rn)
				if r then add(("%s is a %s"):format(rn, r.ClassName)) end
				if r and r:IsA("RemoteFunction") then
					local okI, res = pcall(function() return r:InvokeServer() end)
					local txt = okI and (if type(res) == "table" then game:GetService("HttpService"):JSONEncode(res) else tostring(res)) or ("error " .. tostring(res))
					add(rn .. "() -> " .. string.sub(txt, 1, 6000))
				end
			end
			add("\n-- Card data mentioning OTAKU / secret / angler / seer")
			local Http = game:GetService("HttpService")
			local found = 0
			for _, m in game:GetService("ReplicatedStorage"):GetDescendants() do
				if m:IsA("ModuleScript") and found < 40 then
					local ok, data = pcall(require, m)
					if ok and type(data) == "table" then
						local function walk(t: any, path: string, depth: number)
							if depth > 4 or found >= 40 then return end
							for k, v in t do
								if type(v) == "table" then
									local okJ, json = pcall(function() return Http:JSONEncode(v) end)
									local up = okJ and string.upper(json) or ""
									if okJ and #json < 2500 and (string.find(up, "OTAKU") or string.find(up, "SC_KURAPIKA") or string.find(up, "RIDDLE")
										or string.find(up, "ISEKAID") or string.find(up, "ENDLESS HOUSE") or string.find(up, "EXTREME CHAINS")
										or (string.find(up, "SECRET") and (string.find(up, "ANGLER") or string.find(up, "SEER")))) then
										found += 1
										add(("%s.%s = %s"):format(path, tostring(k), json))
									elseif not okJ or #json >= 2500 then
										walk(v, path .. "." .. tostring(k), depth + 1)
									end
								elseif type(v) == "string" and string.find(string.upper(v), "OTAKU") then
									found += 1
									add(("%s.%s = %q"):format(path, tostring(k), v))
								end
							end
						end
						pcall(walk, data, m:GetFullName(), 0)
					end
				end
			end
			add("\n-- Mining detail")
			for _, fname in { "LXHarvestMining", "LXHarvestNodes", "LXHarvestDrops" } do
				local f = workspace:FindFirstChild(fname)
				if f then
					for i, c in f:GetChildren() do
						if i > 3 then break end
						add(("%s.%s (%s) @ %s%s"):format(fname, c.Name, c.ClassName, pos(c), attrs(c)))
						for j, d in c:GetDescendants() do
							if j > 40 then add("    ...") break end
							add(("    %s (%s)%s%s"):format(d:GetFullName(), d.ClassName, attrs(d),
								d:IsA("ProximityPrompt") and (" prompt: %s / %s"):format(d.ObjectText, d.ActionText) or ""))
						end
					end
				end
			end
			local maps = workspace:FindFirstChild("Maps")
			local cavern = maps and maps:FindFirstChild("CrystalCavern")
			if cavern then
				add("CrystalCavern children:")
				for i, c in cavern:GetChildren() do
					if i > 80 then add("  ...") break end
					add(("  %s (%s) @ %s%s | %d inside"):format(c.Name, c.ClassName, pos(c), attrs(c), #c:GetDescendants()))
				end
			end
			local oreCount = 0
			for i, d in workspace:GetDescendants() do
				if i % 5000 == 0 then task.wait() end
				if (d:IsA("Model") or d:IsA("BasePart")) and oreCount < 30 then
					for k in d:GetAttributes() do
						local u = string.upper(k)
						if string.find(u, "ORE") or string.find(u, "MINE") or string.find(u, "HP") or string.find(u, "NODE") then
							oreCount += 1
							add(("ORE? %s (%s) @ %s%s"):format(d:GetFullName(), d.ClassName, pos(d), attrs(d)))
							break
						end
					end
				end
			end
			local rs = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
			local getState = rs and rs:FindFirstChild("MiningGetState")
			if getState and getState:IsA("RemoteFunction") then
				local ok, st = pcall(function() return getState:InvokeServer() end)
				add("MiningGetState -> " .. (ok and (if type(st) == "table" then game:GetService("HttpService"):JSONEncode(st) else tostring(st)) or ("error " .. tostring(st))):sub(1, 4000))
			end
			for _, holder in { LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character } do
				local pick = holder and holder:FindFirstChild("Pickaxe")
				if pick then
					add(("Pickaxe tool: %s%s"):format(pick:GetFullName(), attrs(pick)))
					for _, d in pick:GetDescendants() do add(("    %s (%s)%s"):format(d.Name, d.ClassName, attrs(d))) end
				end
			end
			add("\n-- Card list")
			local names: { [string]: string } = {}
			for _, m in game:GetService("ReplicatedStorage"):GetDescendants() do
				if m:IsA("ModuleScript") and string.find(string.upper(m.Name), "CARD") then
					local ok, data = pcall(require, m)
					if ok and type(data) == "table" then
						local function scanT(t: any, depth: number)
							if depth > 3 then return end
							for k, v in t do
								if type(v) == "table" then
									local id = (type(k) == "string" and k) or v.cardId or v.id
									if type(id) == "string" and type(v.name) == "string" then
										names[id] = v.name .. (v.rarity and (" | 1 in " .. tostring(v.rarity)) or "")
											.. (v.world and (" | " .. tostring(v.world)) or "")
									else
										scanT(v, depth + 1)
									end
								end
							end
						end
						pcall(scanT, data, 0)
					end
				end
			end
			local ids = {}
			for id in names do table.insert(ids, id) end
			table.sort(ids)
			for _, id in ids do add(id .. " = " .. names[id]) end
			add("\n-- Workspace children")
			for _, c in workspace:GetChildren() do add(("%s (%s) @ %s"):format(c.Name, c.ClassName, pos(c))) end
			add("\n-- Remotes")
			local rem = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
			if rem then
				local names = {}
				for _, r in rem:GetChildren() do table.insert(names, r.Name) end
				table.sort(names)
				add(table.concat(names, ", "))
			end
			add("\n-- Right side of the screen (visible text)")
			pcall(function()
				local cam = workspace.CurrentCamera
				local w = if cam then cam.ViewportSize.X else 1920
				local n = 0
				for _, d in PlayerGui:GetDescendants() do
					if d:IsA("TextLabel") and n < 120 and isOnScreen(d) and d.AbsolutePosition.X > w * 0.6 and d.Text ~= "" then
						n += 1
						add(("%s | x=%d y=%d | %q"):format(d:GetFullName(), d.AbsolutePosition.X, d.AbsolutePosition.Y, string.sub(d.Text, 1, 80)))
					end
				end
			end)
			add("\n-- Portals (gates in the world, the portal window, remotes named Remote)")
			pcall(function()
				local gates = workspace:FindFirstChild("PortalModeGates")
				if gates then
					for _, d in gates:GetDescendants() do
						if d:IsA("Model") or d:IsA("BasePart") or d:IsA("ProximityPrompt") or d:IsA("TouchTransmitter") then
							local pos = ""
							pcall(function()
								local p = if d:IsA("BasePart") then d.Position elseif d:IsA("Model") then d:GetPivot().Position else nil
								if p then pos = (" @ %d, %d, %d"):format(p.X, p.Y, p.Z) end
							end)
							local extra = ""
							if d:IsA("ProximityPrompt") then extra = " prompt: " .. d.ObjectText .. " / " .. d.ActionText end
							local attrs = {}
							for k, v in d:GetAttributes() do table.insert(attrs, k .. "=" .. tostring(v)) end
							add(d:GetFullName() .. " [" .. d.ClassName .. "]" .. pos .. extra .. (if #attrs > 0 then " {" .. table.concat(attrs, ", ") .. "}" else ""))
						end
					end
				else
					add("(no PortalModeGates folder)")
				end
				local pg = PlayerGui:FindFirstChild("PortalModeGui")
				if pg then
					for _, d in pg:GetDescendants() do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
							add(d:GetFullName() .. " | visible=" .. tostring(isOnScreen(d)) .. " | " .. string.sub(d.Text, 1, 100))
						elseif d:IsA("GuiButton") then
							add(d:GetFullName() .. " [" .. d.ClassName .. "] visible=" .. tostring(isOnScreen(d)))
						end
					end
				end
				for _, d in game:GetDescendants() do
					if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name == "Remote" then
						add("remote named Remote: " .. d:GetFullName())
					end
				end
			end)
			add("\n-- Weather state (RequestWeatherState)")
			pcall(function()
				local r = findRemoteIn(game:GetService("ReplicatedStorage"), "RequestWeatherState")
				if r and r:IsA("RemoteFunction") then
					local res = (r :: RemoteFunction):InvokeServer()
					add("reply: " .. string.sub(game:GetService("HttpService"):JSONEncode(res), 1, 4000))
				elseif r and r:IsA("RemoteEvent") then
					local ev = r :: RemoteEvent
					ev:FireServer()
					add("(RemoteEvent - fired; the answer arrives as WeatherChanged in the log)")
				else
					add("(not found)")
				end
			end)
			add("\n-- Any text mentioning CARD (labels + buttons, shown or not)")
			pcall(function()
				local n = 0
				for _, d in PlayerGui:GetDescendants() do
					if (d:IsA("TextLabel") or d:IsA("TextButton")) and n < 80 then
						local t = string.upper(d.Text)
						if string.find(t, "CARD", 1, true) and string.find(t, "%d") then
							n += 1
							add(("%s | onScreen=%s x=%d y=%d | %q"):format(d:GetFullName(), tostring(isOnScreen(d)),
								d.AbsolutePosition.X, d.AbsolutePosition.Y, string.sub(d.Text, 1, 80)))
						end
					end
				end
			end)
			add("\n-- Expedition window buttons")
			pcall(function()
				local eg = PlayerGui:FindFirstChild("ExpeditionGui")
				if not eg then add("(no ExpeditionGui)") return end
				for _, d in eg:GetDescendants() do
					if d:IsA("GuiButton") then
						add(("%s | %s | visible=%s onScreen=%s | text=%q"):format(d:GetFullName(), d.ClassName, tostring(d.Visible),
							tostring(isOnScreen(d)), tostring(getText(d))))
					end
				end
			end)
			add("\n-- Sea boss + speed data modules")
			local function ser(v: any, depth: number, seen: { [any]: boolean }): string
				local t = typeof(v)
				if t == "string" then return string.format("%q", v) end
				if t ~= "table" then return tostring(v) end
				if depth > 7 then return "{...}" end
				if seen[v] then return "{cycle}" end
				seen[v] = true
				local parts = {}
				local count = 0
				for k, x in v do
					count += 1
					if count > 200 then table.insert(parts, "...") break end
					table.insert(parts, tostring(k) .. "=" .. ser(x, depth + 1, seen))
				end
				seen[v] = nil
				return "{" .. table.concat(parts, ", ") .. "}"
			end
			local moduleNames = {}
			for _, m in game:GetService("ReplicatedStorage"):GetDescendants() do
				if m:IsA("ModuleScript") then
					local u = string.upper(m.Name)
					table.insert(moduleNames, m.Name)
					if string.find(u, "SEABOSS", 1, true) or string.find(u, "DAGON", 1, true)
						or string.find(u, "SEA_BOSS", 1, true) or (string.find(u, "SEA", 1, true) and string.find(u, "BOSS", 1, true))
						or string.find(u, "SPEED", 1, true) or string.find(u, "DUNGEON", 1, true) or string.find(u, "WEATHER", 1, true) then
						local ok, data = pcall(require, m)
						add(("%s:\n%s"):format(m:GetFullName(), string.sub(ok and ser(data, 0, {}) or ("require failed: " .. tostring(data)), 1, 20000)))
					end
				end
			end
			table.sort(moduleNames)
			add("All data modules: " .. table.concat(moduleNames, ", "))
			local path = "DagonHub/scan_" .. LocalPlayer.Name .. ".txt"
			pcall(function() env.writefile(path, table.concat(out, "\n")) end)
			print("[DagonHub] Game scan saved: " .. path .. " (" .. #out .. " lines)")
			setStatus("Scan saved - " .. #out .. " lines")
		end)
	end))
end
Builtin.buildTeleportTab()
Builtin.buildMining = function()
	local rs = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local action = rs and rs:FindFirstChild("MiningAction")
	local getState = rs and rs:FindFirstChild("MiningGetState")
	local update = rs and rs:FindFirstChild("MiningUpdate")
	local CAVE_ARRIVAL = Vector3.new(6850, 266, -54418)
	local ORES = {
		{ label = "Coal", id = "ore_coal" }, { label = "Copper", id = "ore_copper" },
		{ label = "Iron", id = "ore_iron" }, { label = "Sulphur", id = "ore_sulphur" },
		{ label = "Titanium", id = "ore_titanium" }, { label = "Sky Crystal", id = "ore_sky_crystal" },
	}
	local wanted: { [string]: boolean } = {}
	local autoMine = false
	local mined = 0
	local lastResult: { [number]: string } = {}
	if update and update:IsA("RemoteEvent") then
		track(update.OnClientEvent:Connect(function(kind, data)
			if type(data) == "table" and data.veinId then
				lastResult[tonumber(data.veinId) or -1] = tostring(kind)
				if kind == "Mined" then
					mined += 1
					print(("[DagonHub][Mine] +%s %s (vein %s) - %d mined"):format(tostring(data.amount), tostring(data.itemId), tostring(data.veinId), mined))
				elseif kind == "MineFail" then
					print("[DagonHub][Mine] " .. tostring(data.message))
				end
			end
		end))
	end
	local function nodesFolder(): Instance?
		local maps = workspace:FindFirstChild("Maps")
		local cave = maps and maps:FindFirstChild("CrystalCavern")
		return cave and cave:FindFirstChild("MiningNodes")
	end
	local function respawning(): { [string]: number }
		if not (getState and getState:IsA("RemoteFunction")) then return {} end
		local ok, st = pcall(function() return getState:InvokeServer() end)
		if ok and type(st) == "table" and type(st.respawns) == "table" then return st.respawns end
		return {}
	end
	local function standSpot(vein: Model): Vector3
		local ok, cf, size = pcall(function() return vein:GetBoundingBox() end)
		if ok then
			return (cf :: CFrame).Position + Vector3.new(0, (size :: Vector3).Y / 2 + 3, 0)
		end
		return vein:GetPivot().Position + Vector3.new(0, 4, 0)
	end
	local function holdPickaxe()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or (char and char:FindFirstChild("Pickaxe")) then return end
		local pick = LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Pickaxe")
		if pick then pcall(function() hum:EquipTool(pick) end) end
	end
	local shop = rs and rs:FindFirstChild("MiningShop")
	local function pickaxePower(id: string): number
		for _, m in game:GetService("ReplicatedStorage"):GetDescendants() do
			if m:IsA("ModuleScript") and (string.find(string.upper(m.Name), "PICKAXE") or string.find(string.upper(m.Name), "MINING")) then
				local ok, data = pcall(require, m)
				if ok and type(data) == "table" then
					local function find(t: any, depth: number): number?
						if depth > 3 then return nil end
						for k, v in t do
							if type(v) == "table" then
								if k == id or v.id == id then
									local pw = tonumber(v.minePower or v.MinePower or v.power or v.Power or v.speed or v.damage)
									if pw then return pw end
								end
								local r = find(v, depth + 1)
								if r then return r end
							end
						end
						return nil
					end
					local okF, pw = pcall(find, data, 0)
					if okF and pw then return pw end
				end
			end
		end
		if string.find(id, "secret") then return 1e6 end
		return tonumber(string.match(id, "(%d+)")) or 0
	end
	local function equipBestPickaxe()
		if not (getState and getState:IsA("RemoteFunction") and shop and shop:IsA("RemoteFunction")) then return end
		local ok, st = pcall(function() return getState:InvokeServer() end)
		if not ok or type(st) ~= "table" or type(st.pickaxes) ~= "table" then return end
		local best, bestPower = nil, -math.huge
		for id, owned in st.pickaxes do
			if owned then
				local pw = pickaxePower(tostring(id))
				if pw > bestPower then best, bestPower = tostring(id), pw end
			end
		end
		if best and best ~= st.equippedPickaxe then
			print(("[DagonHub][Mine] Equipping best pickaxe: %s (was %s)"):format(best, tostring(st.equippedPickaxe)))
			pcall(function() shop:InvokeServer("Equip", best) end)
		elseif best then
			print("[DagonHub][Mine] Best pickaxe already equipped: " .. best)
		end
	end
	local function setGameAutoMine(on: boolean)
		if action then pcall(function() action:FireServer("Auto", on) end) end
	end
	local function farmBusy(): boolean
		if State.raidActive then return true end
		return State.farmEnabled and (State.islandUp or State.phase ~= "Waiting")
	end
	local function mineOnce(): boolean
		local root = getRoot()
		if not root or not action then return false end
		local folder = nodesFolder()
		if not folder or (root.Position - CAVE_ARRIVAL).Magnitude > 1500 then
			setStatus("Auto Mine: going to the Crystal Cavern...")
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.new(CAVE_ARRIVAL)
			requestStreamAround(CAVE_ARRIVAL)
			task.wait(2)
			folder = nodesFolder()
			if not folder then return false end
		end
		local cooldown = respawning()
		local best: Model?, bestDist = nil, math.huge
		for _, v in folder:GetChildren() do
			local id = v:GetAttribute("VeinId")
			local ore = v:GetAttribute("Ore")
			if v:IsA("Model") and id and ore and wanted[ore] then
				local left = tonumber(cooldown[tostring(id)]) or 0
				if left <= 0 then
					local d = (v:GetPivot().Position - root.Position).Magnitude
					if d < bestDist then best, bestDist = v, d end
				end
			end
		end
		if not best then
			setStatus("Auto Mine: all chosen ores are growing back...")
			return false
		end
		local vein = best :: Model
		local id = tonumber(vein:GetAttribute("VeinId")) :: number
		holdPickaxe()
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(standSpot(vein))
		task.wait(0.25)
		setStatus(("Auto Mine: %s (vein %d) - %d mined"):format(vein.Name, id, mined))
		lastResult[id] = nil
		pcall(function() action:FireServer("Start", id) end)
		local deadline = os.clock() + 8
		while autoMine and os.clock() < deadline do
			local r = lastResult[id]
			if r == "Mined" or r == "MineStop" or r == "MineFail" then break end
			task.wait(0.1)
		end
		if lastResult[id] == "MineFail" then
			root.CFrame = CFrame.new(vein:GetPivot().Position + Vector3.new(0, 3, 0))
			lastResult[id] = nil
			pcall(function() action:FireServer("Start", id) end)
			local d2 = os.clock() + 8
			while autoMine and os.clock() < d2 and lastResult[id] ~= "Mined" and lastResult[id] ~= "MineStop" do task.wait(0.1) end
		end
		return lastResult[id] == "Mined"
	end
	content = Builtin.minePage
	sectionHeader("Auto Mine (Crystal Cavern)")
	createToggle("Auto Mine", "Teleports to the ores you pick below and mines them (pauses while Master Farm is busy)", false, function(on)
		autoMine = on
		if on and not action then
			warn("[DagonHub] Auto Mine: MiningAction not found - game changed?")
		end
		if on then
			task.spawn(function()
				pcall(equipBestPickaxe)
				setGameAutoMine(true) -- the game's own Auto mining switch
				local lastEquipCheck = os.clock()
				while autoMine and State.alive do
					if os.clock() - lastEquipCheck > 300 then
						lastEquipCheck = os.clock()
						pcall(equipBestPickaxe)
						setGameAutoMine(true)
					end
					if farmBusy() then
						task.wait(2)
					else
						local ok, got = pcall(mineOnce)
						if not ok then warn("[DagonHub] Auto Mine error: " .. tostring(got)) end
						task.wait(if ok and got then 0.2 else 2)
					end
				end
				setGameAutoMine(false)
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and char and char:FindFirstChild("Pickaxe") then pcall(function() hum:UnequipTools() end) end
				if State.alive then setStatus("Auto Mine off - " .. mined .. " mined") end
			end)
		end
	end)
	for _, ore in ORES do
		wanted[ore.id] = true
		createToggle("Mine " .. ore.label, "Include " .. ore.label .. " in Auto Mine", true, function(on)
			wanted[ore.id] = on
		end)
	end
end
Builtin.buildMining()
Builtin.buildTeams = function()
	local rs = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local switch = rs and rs:FindFirstChild("SwitchTeam")
	local env = getfenv() :: any
	local PATH = "DagonHub/teams.json"
	local Http = game:GetService("HttpService")
	local teams = { dagon = 0, raid = 0, portal = 0 } -- 0 = don't change
	pcall(function()
		if type(env.isfile) == "function" and env.isfile(PATH) then
			local t = Http:JSONDecode(env.readfile(PATH))
			teams.dagon = tonumber(t.dagon) or 0
			teams.raid = tonumber(t.raid) or 0
			teams.portal = tonumber(t.portal) or 0
		end
	end)
	local function save() pcall(function() env.writefile(PATH, Http:JSONEncode(teams)) end) end
	local current: number? = nil
	Builtin.useTeam = function(kind: string)
		local team = teams[kind]
		if not team or team <= 0 or not switch then return end
		if current == team then return end
		local ok, err = pcall(function() switch:FireServer(team, false, 2) end)
		print(("[DagonHub] Team: Slot 2 -> Team %d for %s%s"):format(team, kind, ok and "" or (" (error " .. tostring(err) .. ")")))
		current = team
		task.wait(0.3)
	end
	content = combatPage
	sectionHeader("Teams")
	local painters = {}
	Builtin.getTeams = function() return teams end
	Builtin.setTeam = function(kind: string, n: number)
		if teams[kind] == nil then return false end
		teams[kind] = math.clamp(math.floor(n), 0, 4)
		current = nil
		save()
		if painters[kind] then painters[kind]() end
		return true
	end
	local function slotButton(kind: string, label: string)
		local row = buttonRow()
		local b = createButton(row, "", false, UDim2.fromScale(1, 0))
		local function paint()
			b.Text = ("%s team: %s"):format(label, teams[kind] > 0 and ("Team " .. teams[kind]) or "don't change")
		end
		painters[kind] = paint
		withHint(b, "Click to cycle which team goes in Slot 2 for " .. label .. " fights (don't change, Team 1-4)")
		track(b.MouseButton1Click:Connect(function()
			teams[kind] = (teams[kind] + 1) % 5
			save()
			paint()
		end))
		paint()
	end
	slotButton("dagon", "Dagon")
	slotButton("raid", "Raid")
	Builtin.teamSlotButton = slotButton
end
Builtin.buildTeams()
Builtin.buildDagonPanel = function()
	content = farmPage
	sectionHeader("Dagon status")
	local formL = infoLine("Form")
	local barL = infoLine("Bar")
	local timeL = infoLine("Time left")
	local paceL = infoLine("Pace")
	local shareL = infoLine("My share")
	local tallyL = infoLine("Ended at form 1/2/3/4")
	formL.Text, barL.Text, timeL.Text, paceL.Text, shareL.Text = "not up", "-", "-", "-", "-"
	local st = { active = false, form = 0, name = "", bar = 0, barMax = 0, endsAt = 0, samples = {}, posted = {}, keysLogged = false,
		myShare = 0, minShare = 0.05, maxForm = 0, maxName = "", spawnedAt = 0, last = nil :: any }
	local env5 = getfenv() :: any
	local TALLY_PATH = "DagonHub/dagon_tally_" .. LocalPlayer.Name .. ".json"
	local tally = { 0, 0, 0, 0 }
	pcall(function()
		if type(env5.isfile) == "function" and env5.isfile(TALLY_PATH) then
			local t = game:GetService("HttpService"):JSONDecode(env5.readfile(TALLY_PATH))
			for i = 1, 4 do tally[i] = tonumber(t[i]) or 0 end
		end
	end)
	local function tallyText(): string
		local total = tally[1] + tally[2] + tally[3] + tally[4]
		if total == 0 then return "none yet" end
		return ("%d / %d / %d / %d  (Toji %d%% of %d)"):format(tally[1], tally[2], tally[3], tally[4],
			math.floor(tally[4] / total * 100 + 0.5), total)
	end
	Builtin.dagonActive = function(): boolean return st.active == true end
	Builtin.dagonShare = function(): (number, number)
		return st.myShare, st.minShare
	end
	Builtin.dagonInfo = function(): any
		local src = if st.active then { form = st.maxForm, name = st.maxName, share = st.myShare, minShare = st.minShare, secs = os.clock() - st.spawnedAt } else st.last
		if not src then return nil end
		return { form = src.form, name = src.name, share = src.share, minShare = src.minShare, secs = src.secs, tally = tallyText() }
	end
	local FORM_NAMES = { "Baby", "Awakened", "Domain", "Toji" }
	local function short(n: number): string
		if n >= 1e6 then return ("%.1fM"):format(n / 1e6) end
		if n >= 1e3 then return ("%.0fK"):format(n / 1e3) end
		return tostring(math.floor(n))
	end
	local function iPost(): boolean
		local strangers = {}
		if Builtin.strangersInServer then
			for _, n in Builtin.strangersInServer() do strangers[string.lower(n)] = true end
		end
		local mine = {}
		for _, plr in Players:GetPlayers() do
			local n = string.lower(plr.Name)
			if not strangers[n] or plr == LocalPlayer then table.insert(mine, n) end
		end
		table.sort(mine)
		return mine[1] == string.lower(LocalPlayer.Name)
	end
	local r = findRemoteIn(ReplicatedStorage, "SeaBossSync")
	if r and r:IsA("RemoteEvent") then
		track((r :: RemoteEvent).OnClientEvent:Connect(function(data)
			if type(data) ~= "table" then return end
			if not st.keysLogged and data.active then
				st.keysLogged = true
				local keys = {}
				for k, v in data do if type(v) ~= "table" then table.insert(keys, tostring(k) .. "=" .. tostring(v)) end end
				table.sort(keys)
				print("[DagonHub][Dagon] Sync fields: " .. table.concat(keys, ", "))
			end
			local wasActive = st.active
			st.active = data.active == true
			if st.active and not wasActive then
				st.spawnedAt, st.maxForm, st.maxName, st.myShare = os.clock(), 0, "", 0
			end
			if not st.active then
				if wasActive and st.maxForm >= 1 and st.maxForm <= 4 then
					st.last = { form = st.maxForm, name = st.maxName, share = st.myShare, minShare = st.minShare, secs = os.clock() - st.spawnedAt }
					tally[st.maxForm] += 1
					pcall(function()
						if type(env5.writefile) == "function" then
							env5.writefile(TALLY_PATH, game:GetService("HttpService"):JSONEncode(tally))
						end
					end)
					print(("[DagonHub][Dagon] Over after %ds - highest form %d (%s), my share %.1f%%"):format(
						math.floor(st.last.secs), st.maxForm, st.maxName, st.myShare * 100))
				end
				st.form, st.samples, st.posted = 0, {}, {}
				return
			end
			st.myShare = tonumber(data.myShare) or st.myShare
			st.minShare = tonumber(data.minShare) or st.minShare
			local form = tonumber(data.formIndex) or st.form
			if form ~= st.form then
				if st.form > 0 then
					print(("[DagonHub][Dagon] Form %d -> %d (%s)"):format(st.form, form, tostring(data.formName)))
				end
				st.form = form
				st.samples = {}
				if form >= 3 and not st.posted[form] and Builtin.webhookSend and iPost() then
					st.posted[form] = true
					Builtin.webhookSend({
						title = if form >= 4 then "Dagon vs Toji is up!" else "Dagon reached Domain Expansion",
						description = ("Form %d: **%s**\nGuaranteed: %s"):format(form, tostring(data.formName or FORM_NAMES[form]),
							if form >= 4 then "3 Instant Tickets" else "1 Instant Ticket"),
						color = if form >= 4 then 0xF1C40F else 0x9B59B6,
					})
				end
			end
			st.name = tostring(data.formName or FORM_NAMES[form] or "?")
			if form >= st.maxForm then st.maxForm, st.maxName = form, st.name end
			st.bar = tonumber(data.bar) or st.bar
			st.barMax = tonumber(data.barMax) or st.barMax
			st.endsAt = tonumber(data.endsAt) or st.endsAt
			table.insert(st.samples, { t = os.clock(), bar = st.bar })
			while #st.samples > 0 and os.clock() - st.samples[1].t > 60 do table.remove(st.samples, 1) end
		end))
	end
	task.spawn(function()
		while State.alive do
			task.wait(1)
			tallyL.Text = tallyText()
			if not st.active then
				formL.Text, barL.Text, timeL.Text, paceL.Text, shareL.Text = "not up", "-", "-", "-", "-"
			else
				shareL.Text = ("%.1f%% (need %d%%)%s"):format(st.myShare * 100, math.floor(st.minShare * 100 + 0.5),
					if st.myShare < st.minShare then " - NO DROPS YET" else "")
				shareL.TextColor3 = if st.myShare < st.minShare then Color3.fromRGB(224, 108, 108) else Theme.Text
				formL.Text = ("%d/4  %s"):format(st.form, st.name)
				local pct = if st.barMax > 0 then st.bar / st.barMax * 100 else 0
				barL.Text = ("%s / %s  (%d%%)"):format(short(st.bar), short(st.barMax), math.floor(pct))
				local left = math.max(0, st.endsAt - DateTime.now().UnixTimestamp)
				timeL.Text = ("%d:%02d"):format(math.floor(left / 60), left % 60)
				local first, last = st.samples[1], st.samples[#st.samples]
				if first and last and last.t - first.t >= 10 and left > 0 then
					local rate = (last.bar - first.bar) / (last.t - first.t)
					local need = (st.barMax - st.bar) / left
					if left > 180 and rate >= need then
						paceL.Text = ("%s/s - time isn't a limit"):format(short(rate))
					else
						paceL.Text = ("%s/s - need %s/s %s"):format(short(rate), short(need),
							if rate >= need then "(on pace)" else "(too slow)")
					end
				else
					paceL.Text = "measuring..."
				end
			end
		end
	end)
end
task.spawn(function()
	local Http = game:GetService("HttpService")
	local last = ""
	for _, name in { "SyncDungeonState", "DungeonNotify" } do
		local r = findRemoteIn(ReplicatedStorage, name)
		if r and r:IsA("RemoteEvent") then
			track((r :: RemoteEvent).OnClientEvent:Connect(function(...)
				local args = table.pack(...)
				local ok, j = pcall(function() return Http:JSONEncode(args) end)
				j = ok and j or tostring(args[1])
				if name == "SyncDungeonState" then
					if j == last then return end
					last = j
					Builtin.lastDungeonState = args[1]
				end
				print(("[DagonHub][Dungeon] %s: %s"):format(name, string.sub(j, 1, 1500)))
			end))
		end
	end
end)
Builtin.buildDigWait = function()
	local digAction = findRemoteIn(ReplicatedStorage, "DigAction")
	local digShop = findRemoteIn(ReplicatedStorage, "DigShop")
	local digGet = findRemoteIn(ReplicatedStorage, "DigGetState")
	local digUpdate = findRemoteIn(ReplicatedStorage, "DigUpdate")
	local DIG_SPOT = Vector3.new(-6008, 23.4, -40586)
	local dig = { on = false, state = nil :: any, digging = false, mode = "idle", digs = 0, lastResult = 0, equippedOnce = false }
	if digUpdate and digUpdate:IsA("RemoteEvent") then
		track((digUpdate :: RemoteEvent).OnClientEvent:Connect(function(kind, data)
			if kind == "State" and type(data) == "table" then
				dig.state = data
				dig.digging = data.digging == true
			elseif kind == "DigStart" then
				dig.digging = true
			elseif kind == "DigResult" then
				dig.digging = false
				dig.digs += 1
				dig.lastResult = os.clock()
			end
		end))
	end
	local function fireDig(...)
		local args = table.pack(...)
		pcall(function()
			if digAction and digAction:IsA("RemoteEvent") then (digAction :: RemoteEvent):FireServer(table.unpack(args, 1, args.n)) end
		end)
	end
	local function refreshState()
		pcall(function()
			if digGet and digGet:IsA("RemoteFunction") then
				local st = (digGet :: RemoteFunction):InvokeServer()
				if type(st) == "table" then dig.state = st end
			end
		end)
	end
	local function shovelScore(id: string): number
		local score = 0
		pcall(function()
			local mod = ReplicatedStorage:FindFirstChild("DigData", true)
			local data = mod and mod:IsA("ModuleScript") and require(mod) :: any
			local function look(t: any, depth: number): any
				if type(t) ~= "table" or depth > 3 then return nil end
				if type(t[id]) == "table" then return t[id] end
				for _, v in t do
					local r = look(v, depth + 1)
					if r then return r end
				end
				return nil
			end
			local info = data and look(data, 0)
			if type(info) == "table" then
				local luck = tonumber(info.luck or info.Luck) or 0
				local speed = tonumber(info.speed or info.Speed or info.digSpeed) or 0
				local power = tonumber(info.power or info.tier or info.rank or info.order) or 0
				score = luck * 100 + speed * 10 + power
			end
		end)
		if score > 0 then return score end
		if string.find(id, "secret", 1, true) then return 1e6 end
		local n = tonumber(string.match(id, "(%d+)$"))
		return if n then n * 10 else 1
	end
	local function holdShovel()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local held = char:FindFirstChild("DigShovel")
		if held and held:IsA("Tool") then return end
		local tool = LocalPlayer.Backpack:FindFirstChild("DigShovel")
		if tool and tool:IsA("Tool") then
			pcall(function() hum:UnequipTools() end)
			pcall(function() hum:EquipTool(tool :: Tool) end)
			print("[DagonHub][Dig] Shovel out")
		end
	end
	local autoLabel: Instance? = nil
	local function autoButton(): GuiButton?
		for _, sg in PlayerGui:GetChildren() do
			if sg:IsA("ScreenGui") and sg.Enabled then
				local isDig = false
				for _, d in sg:GetDescendants() do
					if d:IsA("TextLabel") and string.find(string.upper(d.Text), "DIGS:", 1, true) and isOnScreen(d) then isDig = true break end
				end
				if isDig then
					for _, d in sg:GetDescendants() do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and isOnScreen(d)
							and string.find(string.upper(d.Text), "AUTO:", 1, true) then
							local b = if d:IsA("GuiButton") then d else d:FindFirstAncestorWhichIsA("GuiButton")
							if b then
								autoLabel = d
								return b :: GuiButton
							end
						end
					end
				end
			end
		end
		return nil
	end
	local lastAutoPress = 0
	local lastAutoCheck = 0
	local function ensureAutoDig()
		if os.clock() - lastAutoPress < 2 or os.clock() - lastAutoCheck < 3 then return end
		lastAutoCheck = os.clock()
		local b = autoButton()
		local txt = if autoLabel then string.upper((autoLabel :: any).Text) else ""
		if b and string.find(txt, "OFF", 1, true) then
			lastAutoPress = os.clock()
			clickAnywhere(b)
			print("[DagonHub][Dig] Pressed Auto dig")
		end
	end
	local function equipBest()
		refreshState()
		local owned = dig.state and dig.state.shovels
		if type(owned) ~= "table" then return end
		local best, bestScore = nil, -1
		for id, has in owned do
			if has and type(id) == "string" then
				local sc = shovelScore(id)
				if sc > bestScore then best, bestScore = id, sc end
			end
		end
		if best and best ~= dig.state.equippedShovel then
			pcall(function()
				if digShop and digShop:IsA("RemoteFunction") then (digShop :: RemoteFunction):InvokeServer("EquipShovel", best) end
			end)
			print("[DagonHub][Dig] Equipped the best shovel: " .. best)
		end
	end
	local function dagonUp(): boolean
		return Builtin.dagonActive ~= nil and Builtin.dagonActive()
	end
	local function goDig()
		local root = getRoot()
		if not root then return end
		if (root.Position - DIG_SPOT).Magnitude > 60 then
			setStatus("Status: going to Twin Beaches to dig")
			if Builtin.goToIsland then pcall(Builtin.goToIsland, "Twin Beaches") end
			task.wait(1.5)
			root = getRoot()
			if not root then return end
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.new(DIG_SPOT + Vector3.new(0, 4, 0))
			task.wait(1)
		end
	end
	task.spawn(function()
		local dagonGoneAt = 0
		while State.alive do
			task.wait(0.5)
			if not dig.on then
				if dig.mode == "digging" then fireDig("Auto", false) end
				dig.mode = "idle"
				continue
			end
			if State.raidActive then continue end
			if dagonUp() then
				dagonGoneAt = 0
				if dig.mode ~= "dagon" then
					fireDig("Auto", false)
					pcall(function()
						local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
						if hum then hum:UnequipTools() end
					end)
					dig.mode = "dagon"
					State.farmEnabled = true
					State.farmStartedAt = os.clock()
					print("[DagonHub][Dig] Dagon is up - off to fight it")
				end
			else
				if dig.mode == "dagon" then
					dagonGoneAt = if dagonGoneAt == 0 then os.clock() else dagonGoneAt
					if os.clock() - dagonGoneAt < 4 then continue end
					State.farmEnabled = false
					print("[DagonHub][Dig] Dagon done - back to digging")
				end
				State.farmEnabled = false
				if dig.mode ~= "digging" then
					pcall(setAutoFish, false)
					goDig()
					equipBest()
					holdShovel()
					fireDig("Auto", true) -- the game's own Auto dig does the digging
					dig.mode = "digging"
					dig.lastResult = os.clock()
					print("[DagonHub][Dig] Digging at Twin Beaches (Auto dig on)")
				end
				holdShovel()
				ensureAutoDig() -- and the dig bar's Auto switched on
				local root = getRoot()
				if root and (root.Position - DIG_SPOT).Magnitude > 60 then
					dig.mode = "moving" -- got moved away: go back next tick
				end
				if os.clock() - dig.lastResult > 30 then
					dig.lastResult = os.clock()
					fireDig("Auto", true) -- nothing dug for a while: switch Auto dig on again
				end
				setStatus(("Status: digging at Twin Beaches (%d digs) - waiting for Dagon"):format(dig.digs))
			end
		end
	end)
	content = farmPage
	createToggle("Dig while waiting for Dagon", "Digs at Twin Beaches with your best shovel; fights each Dagon with Master Farm, then goes back to digging. Leave Master Farm off - this runs it", false, function(on)
		dig.on = on
		if on then
			dig.mode = "idle"
		else
			fireDig("Auto", false)
			if dig.mode == "digging" then State.farmEnabled = State.masterToggle == true or State.fishOnly == true end
		end
	end)
end
Builtin.buildWeatherHunter = function()
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local TeleportService = game:GetService("TeleportService")
	local PATH = "DagonHub/weather_hunt_" .. LocalPlayer.Name .. ".json"
	local hunt = { on = false, stay = false, targets = {} :: { string }, visited = {} :: { [string]: number }, found = "", hops = 0, startedAt = 0 }
	pcall(function()
		if env.isfile(PATH) then
			local d = Http:JSONDecode(env.readfile(PATH))
			if type(d) == "table" then for k, v in d do hunt[k] = v end end
		end
	end)
	local function save()
		pcall(function() env.writefile(PATH, Http:JSONEncode(hunt)) end)
	end
	Builtin.weatherHunting = function(): boolean return hunt.on == true end
	local weatherNow: string? = nil
	pcall(function()
		local r = findRemoteIn(ReplicatedStorage, "WeatherChanged")
		if r and r:IsA("RemoteEvent") then
			track((r :: RemoteEvent).OnClientEvent:Connect(function(id)
				weatherNow = if id == nil or id == "" then nil else tostring(id)
			end))
		end
	end)
	pcall(function()
		local r = findRemoteIn(ReplicatedStorage, "GlobalMessage")
		if r and r:IsA("RemoteEvent") then
			track((r :: RemoteEvent).OnClientEvent:Connect(function(m)
				local text = tostring(m)
				local up = string.upper(text)
				if not string.find(up, "ROLLED", 1, true) then
					print("[DagonHub][Weather] Global message: " .. string.sub(text, 1, 300))
				end
				for _, t in hunt.targets do
					if hunt.on and normalize(t) ~= "" and string.find(normalize(text), normalize(t), 1, true) then
						if Builtin.alert then
							Builtin.alert({ title = "Global message about " .. t, description = text, color = 0x9B59B6 }, true)
						end
					end
				end
			end))
		end
	end)
	local function weatherOnScreen(): string?
		for _, sg in PlayerGui:GetChildren() do
			if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
				for _, d in sg:GetDescendants() do
					if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
						local t = string.gsub(d.Text, "<[^>]->", "")
						local name = string.match(t, "^%s*%[%s*([%a][%a%s]-)%s*%]%s*$")
						if name then return name end
					end
				end
			end
		end
		return nil
	end
	local function currentWeather(): string
		return weatherOnScreen() or weatherNow or "Clear"
	end
	local function matches(w: string): string?
		local nw = normalize(w)
		for _, t in hunt.targets do
			local nt = normalize(t)
			if nt ~= "" and (string.find(nw, nt, 1, true) or string.find(nt, nw, 1, true)) then return t end
		end
		return nil
	end
	local function joinLink(): string
		return ("https://www.roblox.com/games/start?placeId=%d&gameInstanceId=%s"):format(game.PlaceId, game.JobId)
	end
	local cursor: string? = nil
	local function nextServer(): string?
		for _ = 1, 5 do
			local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100%s"):format(
				game.PlaceId, if cursor then "&cursor=" .. cursor else "")
			local ok, body = pcall(function() return game:HttpGet(url) end)
			if not ok then return nil end
			local okJ, data = pcall(function() return Http:JSONDecode(body) end)
			if not okJ or type(data) ~= "table" or type(data.data) ~= "table" then return nil end
			cursor = data.nextPageCursor
			local now = os.time()
			for _, srv in data.data do
				local id = tostring(srv.id)
				local seen = tonumber(hunt.visited[id])
				if id ~= game.JobId and (tonumber(srv.playing) or 0) < (tonumber(srv.maxPlayers) or 0) - 1
					and (not seen or now - seen > 1800) then
					return id
				end
			end
			if not cursor then break end
		end
		return nil
	end
	local function hop()
		local id = nextServer()
		if not id then
			print("[DagonHub][Weather] No unvisited public server found - trying again in 30 s")
			task.wait(30)
			return
		end
		hunt.visited[id] = os.time()
		hunt.hops += 1
		local n = 0
		for k, t in hunt.visited do
			n += 1
			if os.time() - t > 3600 then hunt.visited[k] = nil end
		end
		save()
		if Builtin.queueRerun then pcall(Builtin.queueRerun) end
		print(("[DagonHub][Weather] Hopping to server %s (hop #%d)"):format(id, hunt.hops))
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer) end)
		task.wait(20) -- if we're still here the teleport failed; the loop tries another
	end
	task.spawn(function()
		task.wait(10)
		while State.alive do
			if hunt.on and #hunt.targets > 0 then
				State.farmEnabled = false
				hunt.visited[game.JobId] = os.time()
				local w = currentWeather()
				local hit = matches(w)
				if hit then
					if hunt.found ~= game.JobId then
						hunt.found = game.JobId
						save()
						print(("[DagonHub][Weather] FOUND %s in server %s after %d hops"):format(w, game.JobId, hunt.hops))
						if Builtin.alert then
							local tp = ("game:GetService('TeleportService'):TeleportToPlaceInstance(%d, '%s', game.Players.LocalPlayer)"):format(game.PlaceId, game.JobId)
							Builtin.alert({
								title = "✨ " .. w .. " detected!",
								description = ("**%s** is active in a public server (%d players).\n\n**Join:** [tap here](%s)\n\n**Teleport command** (paste in your executor):\n```lua\n%s\n```"):format(
									w, #Players:GetPlayers(), joinLink(), tp),
								footer = { text = "Job ID: " .. game.JobId .. " - found by " .. LocalPlayer.Name },
								color = 0x9B59B6,
							}, true)
						end
					end
					if hunt.stay then
						task.wait(15)
					else
						task.wait(3)
						hop()
					end
				else
					if hunt.found == game.JobId then
						hunt.found = ""
						save()
						print("[DagonHub][Weather] The weather here changed to " .. w .. " - hunting again")
					end
					print(("[DagonHub][Weather] %s here - not what we want (%s)"):format(w, table.concat(hunt.targets, ", ")))
					hop()
				end
			else
				task.wait(3)
			end
		end
	end)
	Builtin.setWeatherHunt = function(on: boolean, targets: { string }?, stay: boolean?)
		hunt.on = on
		hunt.stay = stay == true
		if targets then hunt.targets = targets end
		hunt.found = ""
		if on then hunt.hops = 0 hunt.startedAt = os.time() end
		save()
	end
	Builtin.weatherHuntInfo = function(): any
		return { on = hunt.on, targets = hunt.targets, hops = hunt.hops, weather = currentWeather(), found = hunt.found == game.JobId }
	end
end
Builtin.buildPortalFarm = function()
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local pf = { on = false, mode = "idle", kills = 0, runs = 0, opened = 0, status = "off", launched = {} :: { [number]: any } }
	local BOSSES = {
		{ "Goku", -50901, -14, -731 }, { "Vegeta", -50867, -13, -730 }, { "Frieza", -50857, -13, -708 },
		{ "Naruto", -561, 1315, 12233 }, { "Kakashi", -517, 1315, 12255 }, { "Pain", -476, 1315, 12243 },
		{ "Usopp", 49959, 360, -224 }, { "Sanji", 49973, 360, -248 }, { "Doflamingo", 49990, 361, -236 },
		{ "Itadori", -10012, 6, -144 }, { "Toji", -9975, 6, -119 }, { "Sukuna", -9947, 5, -132 },
		{ "Rukia", 532, 152, 6235 }, { "Ichigo", 564, 151, 6273 }, { "Aizen", 597, 153, 6253 },
		{ "Power", -7308, 307, 9961 }, { "Denji", -7290, 307, 9981 }, { "Makima", -7268, 307, 9971 },
		{ "Magna", -10495, 1033, 4610 }, { "Nacht", -10455, 1033, 4715 }, { "Yami", -10396, 1036, 4659 },
		{ "Tanya", 29915, 196, 29972 }, { "John Smith", 29962, 208, 29998 }, { "Rimuru", 30049, 253, 29967 },
	}
	local OPEN_SPOT = Vector3.new(-50870, -8, -722)
	local PORTAL_WORLDS = {
		{ "namek", Vector3.new(-50870, -8, -722) }, { "dragon", Vector3.new(-50870, -8, -722) },
		{ "leaf", Vector3.new(-520, 1320, 12245) }, { "naruto", Vector3.new(-520, 1320, 12245) },
		{ "pirate", Vector3.new(49970, 365, -236) }, { "piece", Vector3.new(49970, 365, -236) },
		{ "jujutsu", Vector3.new(-9978, 10, -130) }, { "shibuya", Vector3.new(-9978, 10, -130) },
		{ "soul", Vector3.new(564, 156, 6255) }, { "karakura", Vector3.new(564, 156, 6255) },
		{ "chainsaw", Vector3.new(-7290, 312, 9970) }, { "devil", Vector3.new(-7290, 312, 9970) },
		{ "clover", Vector3.new(-10450, 1040, 4660) },
		{ "isekai", Vector3.new(29975, 215, 29980) }, { "tempest", Vector3.new(29975, 215, 29980) },
	}
	local function spotFor(item: string): Vector3
		for _, w in PORTAL_WORLDS do
			if string.find(item, w[1], 1, true) then return w[2] end
		end
		return OPEN_SPOT
	end
	local itemFailUntil: { [string]: number } = {}
	local listenAll = 0
	local listened = false
	local function hookReplies()
		if listened then return end
		listened = true
		local skip = { SyncInBattle = true, SeaBossSync = true, SyncItems = true, WeatherChanged = true, GlobalMessage = true, DigUpdate = true }
		for _, r in ReplicatedStorage:GetDescendants() do
			if r:IsA("RemoteEvent") and not skip[r.Name] then
				track((r :: RemoteEvent).OnClientEvent:Connect(function(...)
					local first = ...
					if type(first) == "table" and first.op == "launch" and first.userId then
						pf.launched[tonumber(first.userId) or 0] = { gate = tostring(first.gateName), at = os.clock() }
						local who = Players:GetPlayerByUserId(tonumber(first.userId) or 0)
						print(("[DagonHub][Portal] %s went through %s"):format(who and who.Name or tostring(first.userId), tostring(first.gateName)))
					end
					if type(first) == "table" and first.op == "toast" and type(first.text) == "string" then
						pf.lastToast = first.text
						pf.toastAt = os.clock()
						print("[DagonHub][Portal] game says: " .. first.text)
					end
					if os.clock() < listenAll then
						local parts = {}
						for i, v in { ... } do
							local t = if type(v) == "table" then (pcall(function() return Http:JSONEncode(v) end) and Http:JSONEncode(v) or "{table}") else tostring(v)
							parts[i] = string.sub(t, 1, 200)
						end
						print("[DagonHub][Portal] server -> " .. r.Name .. ": " .. table.concat(parts, " | "))
					end
				end))
			end
		end
	end
	local readyAt: { [string]: number } = {}
	local fails: { [string]: number } = {}
	local IDS_PATH = "DagonHub/boss_ids.json"
	local bossIds: { [string]: string } = {}
	pcall(function()
		if env.isfile(IDS_PATH) then bossIds = Http:JSONDecode(env.readfile(IDS_PATH)) end
	end)
	local portals: { [string]: number } = {}
	pcall(function()
		local r = findRemoteIn(ReplicatedStorage, "SyncItems")
		if r and r:IsA("RemoteEvent") then
			track((r :: RemoteEvent).OnClientEvent:Connect(function(data)
				if type(data) ~= "table" then return end
				local fresh = {}
				for k, v in data do
					if type(k) == "string" and string.sub(k, 1, 7) == "portal_" and type(v) == "number" then fresh[k] = v end
				end
				portals = fresh
			end))
		end
	end)
	local function requestItems()
		pcall(function()
			local r = findRemoteIn(ReplicatedStorage, "RequestItemSync")
			if r and r:IsA("RemoteEvent") then (r :: RemoteEvent):FireServer() end
		end)
	end
	local function remote(name: string): Instance?
		local rem = ReplicatedStorage:FindFirstChild("Remotes")
		return (rem and rem:FindFirstChild(name)) or findRemoteIn(ReplicatedStorage, name)
	end
	local function fire(r: Instance?, ...)
		local args = table.pack(...)
		pcall(function()
			if r and r:IsA("RemoteEvent") then (r :: RemoteEvent):FireServer(table.unpack(args, 1, args.n))
			elseif r and r:IsA("RemoteFunction") then (r :: RemoteFunction):InvokeServer(table.unpack(args, 1, args.n)) end
		end)
	end
	local function tp(pos: Vector3, look: Vector3?)
		local root = getRoot()
		if not root then return end
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = if look then CFrame.lookAt(pos, Vector3.new(look.X, pos.Y, look.Z)) else CFrame.new(pos)
		requestStreamAround(pos)
	end
	local function gatesFolder(): Instance? return workspace:FindFirstChild("PortalModeGates") end
	local function openGates(): { Model }
		local out = {}
		local f = gatesFolder()
		if f then
			for _, g in f:GetChildren() do
				if g:IsA("Model") and string.sub(g.Name, 1, 5) == "Gate_" and g:FindFirstChild("TravelTrigger") then table.insert(out, g) end
			end
		end
		return out
	end
	local function nearArena(pos: Vector3): boolean
		local f = gatesFolder()
		if not f then return false end
		for _, a in f:GetChildren() do
			if a:IsA("Model") and string.sub(a.Name, 1, 6) == "Arena_" then
				local ok, p = pcall(function() return a:GetPivot().Position end)
				if ok and p and (p - pos).Magnitude < 400 then return true end
			end
		end
		return false
	end
	local function playerInRun(plr: Player): boolean
		local c = plr.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		return hrp ~= nil and hrp:IsA("BasePart") and nearArena(hrp.Position)
	end
	local function inRun(): boolean return playerInRun(LocalPlayer) end
	local function wentThrough(plr: Player, gateName: string, since: number): boolean
		local l = pf.launched[plr.UserId]
		return l ~= nil and l.gate == gateName and l.at >= since
	end
	local badRuns: { [string]: boolean } = {} -- gates we couldn't get into (already started)
	local function joinGate(g: Model): boolean
		local trig = g:FindFirstChild("TravelTrigger")
		if not (trig and trig:IsA("BasePart")) then return false end
		local since = os.clock()
		setStatus("Status: Portal - walking into " .. tostring(g:GetAttribute("World") or g.Name))
		print("[DagonHub][Portal] Walking into " .. g.Name)
		task.wait(math.random() * 1.5) -- don't all step in at the same moment
		local by = os.clock() + 45
		while os.clock() < by and State.alive and g.Parent do
			if wentThrough(LocalPlayer, g.Name, since) then
				task.wait(1.5)
				print("[DagonHub][Portal] In through " .. g.Name)
				return true
			end
			local root = getRoot()
			if root and inRun() and (root.Position - trig.Position).Magnitude > 300 then
				task.wait(1.5)
				if inRun() then return true end
			end
			tp(trig.Position)
			if type(env.firetouchinterest) == "function" then
				root = getRoot()
				if root then
					pcall(env.firetouchinterest, root, trig, 0)
					task.wait(0.1)
					pcall(env.firetouchinterest, root, trig, 1)
				end
			end
			task.wait(2 + math.random())
		end
		print("[DagonHub][Portal] Couldn't get through " .. g.Name)
		return false
	end
	local function heartbeat()
		pcall(function() env.writefile("DagonHub/portal_on_" .. LocalPlayer.Name .. ".txt", tostring(os.time())) end)
	end
	local wantsWorld: (string, string) -> boolean
	local partyWorld = "" -- world of the portal being opened (accounts that turned it off aren't waited for)
	local function partyAccounts(): { Player }
		local out = {}
		for _, plr in Players:GetPlayers() do
			if plr ~= LocalPlayer then
				local ok, t = pcall(function()
					local p = "DagonHub/portal_on_" .. plr.Name .. ".txt"
					return if env.isfile(p) then tonumber(env.readfile(p)) else nil
				end)
				if ok and t and os.time() - t < 40 and (partyWorld == "" or wantsWorld(plr.Name, partyWorld)) then
					table.insert(out, plr)
				end
			end
		end
		return out
	end
	local LOCK = "DagonHub/portal_lock.json"
	local function readLock(): any
		local ok, d = pcall(function() return if env.isfile(LOCK) then Http:JSONDecode(env.readfile(LOCK)) else nil end)
		return if ok and type(d) == "table" then d else nil
	end
	local function takeLock(): boolean
		local l = readLock()
		if l and l.by ~= LocalPlayer.Name and os.time() - (tonumber(l.at) or 0) < 150 then return false end
		pcall(function() env.writefile(LOCK, Http:JSONEncode({ by = LocalPlayer.Name, at = os.time() })) end)
		task.wait(1 + math.random() * 1.5)
		local again = readLock()
		return again ~= nil and again.by == LocalPlayer.Name
	end
	local function dropLock()
		local l = readLock()
		if l and l.by == LocalPlayer.Name then pcall(function() env.writefile(LOCK, "{}") end) end
	end
	local PICK_PATH = "DagonHub/portal_pick_" .. LocalPlayer.Name .. ".json"
	local picks: { [string]: boolean } = {}
	pcall(function()
		if env.isfile(PICK_PATH) then picks = Http:JSONDecode(env.readfile(PICK_PATH)) end
	end)
	local function savePicks()
		pcall(function() env.writefile(PICK_PATH, Http:JSONEncode(picks)) end)
	end
	local function picksOf(name: string): { [string]: boolean }
		if name == LocalPlayer.Name then return picks end
		local ok, d = pcall(function()
			local p = "DagonHub/portal_pick_" .. name .. ".json"
			return if env.isfile(p) then Http:JSONDecode(env.readfile(p)) else nil
		end)
		return if ok and type(d) == "table" then d else {}
	end
	wantsWorld = function(name: string, world: string): boolean
		local pk = picksOf(name)
		local seen = false
		for id, on in pk do
			if string.find(id, "portal_" .. world, 1, true) then
				if on ~= false then return true end
				seen = true
			end
		end
		return not seen
	end
	local function portalItem(): string?
		local best: string? = nil
		for id, n in portals do
			if n > 0 and picks[id] ~= false and (itemFailUntil[id] or 0) < os.time() and (not best or id < best) then best = id end
		end
		return best
	end
	local function startRun()
		local r = ReplicatedStorage:FindFirstChild("PortalMode")
		fire(r and r:FindFirstChild("Remote"), { op = "start" })
	end
	task.defer(function() pcall(function() hookReplies() end) end)
	local function openPortal(item: string): boolean
		if not takeLock() then return false end
		if #openGates() > 0 then dropLock() return false end
		local before = {}
		for _, g in openGates() do before[g] = true end
		setStatus("Status: Portal - opening " .. item)
		tp(spotFor(item))
		task.wait(1.5)
		print("[DagonHub][Portal] Opening " .. item .. " at " .. tostring(spotFor(item)))
		hookReplies()
		listenAll = os.clock() + 4
		fire(remote("UseItem"), item, 1)
		local gate: Model? = nil
		local by = os.clock() + 10
		repeat
			for _, g in openGates() do if not before[g] then gate = g end end
			if not gate then task.wait(0.3) end
		until gate or os.clock() > by
		if not gate then
			print("[DagonHub][Portal] No gate appeared after using " .. item .. " - not trying it again for 15 min")
			itemFailUntil[item] = os.time() + 900
			requestItems()
			dropLock()
			return false
		end
		pf.opened += 1
		partyWorld = tostring((gate :: Model):GetAttribute("World") or "")
		local openedAt = os.clock() - 1
		local gateName = (gate :: Model).Name
		local function inside(plr: Player): boolean
			return wentThrough(plr, gateName, openedAt) or playerInRun(plr)
		end
		if not joinGate(gate :: Model) then
			print("[DagonHub][Portal] Couldn't walk into the gate I opened")
			dropLock()
			return false
		end
		local waitUntil = os.clock() + 120
		while State.alive and pf.on and os.clock() < waitUntil do
			heartbeat()
			local party = partyAccounts()
			local names = {}
			local n = 0
			for _, plr in party do
				if inside(plr) then n += 1 else table.insert(names, plr.Name) end
			end
			if n >= #party then break end
			setStatus(("Status: Portal - waiting for %s to join (%d/%d in)"):format(table.concat(names, ", "), n + 1, #party + 1))
			task.wait(1)
		end
		local party = partyAccounts()
		local count = 1
		for _, plr in party do if inside(plr) then count += 1 end end
		print(("[DagonHub][Portal] Starting %s with %d/%d of your accounts inside"):format(item, count, #party + 1))
		if pf.stopNightmare then
			local nightmare = string.find(item, "nightmare", 1, true) ~= nil
			local r = ReplicatedStorage:FindFirstChild("PortalMode")
			fire(r and r:FindFirstChild("Remote"), { op = "stopOnLoss", on = nightmare })
			print("[DagonHub][Portal] Stop Auto On Loss " .. (if nightmare then "ON (Nightmare)" else "OFF"))
			task.wait(0.3)
		end
		for attempt = 1, 5 do
			if not inRun() then joinGate(gate :: Model) end
			local asked = os.clock()
			startRun()
			task.wait(3)
			local refused = (pf.toastAt or 0) >= asked and string.find(string.upper(pf.lastToast or ""), "WALK INTO", 1, true)
			if not refused then break end
			print("[DagonHub][Portal] Start refused (" .. tostring(pf.lastToast) .. ") - try " .. attempt)
		end
		dropLock()
		return true
	end
	local function npcModel(name: string): Model?
		local npcs = workspace:FindFirstChild("NPCs")
		local m = npcs and npcs:FindFirstChild(name)
		return if m and m:IsA("Model") then m else nil
	end
	local function cooldownLeft(m: Model?): number?
		if not m then return nil end
		for _, d in m:GetDescendants() do
			if d:IsA("TextLabel") then
				local t = string.lower(string.gsub(d.Text, "<[^>]->", ""))
				if string.find(t, "%d") and string.match(t, "^[%d%shms:]+$") and string.find(t, "[hms]") then
					local total = 0
					for num, unit in string.gmatch(t, "(%d+)%s*([hms])") do
						total += tonumber(num) * (if unit == "h" then 3600 elseif unit == "m" then 60 else 1)
					end
					if total > 0 then return total end
				end
			end
		end
		return nil
	end
	local function guessId(name: string): string
		return "boss_" .. string.gsub(string.lower(name), "%s+", "_")
	end
	local DIFFS = { "easy", "medium", "hard", "extreme", "nightmare" }
	local function idsFor(name: string): { string }
		local base = string.gsub(string.lower(name), "%s+", "_")
		local out = { base, "boss_" .. base }
		if string.find(base, "_", 1, true) then
			local squished = string.gsub(base, "_", "")
			table.insert(out, squished)
			table.insert(out, "boss_" .. squished)
		end
		return out
	end
	local function fightBoss(b: any): boolean
		local name = b[1]
		local m = npcModel(name)
		local spot = Vector3.new(b[2], b[3], b[4])
		local part: BasePart? = nil
		pcall(function()
			local hrp = m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true))
			if hrp and hrp:IsA("BasePart") then part = hrp end
		end)
		local bossPos = if part then part.Position else spot
		setStatus("Status: Portal farm - fighting " .. name)
		print("[DagonHub][Portal] Fighting " .. name .. " on every difficulty")
		tp(bossPos + Vector3.new(0, 2, 6), bossPos)
		task.wait(0.6)
		local setDiff, start = remote("SetNPCDifficulty"), remote("StartNPCBattle")
		hookReplies()
		for _, diff in DIFFS do
			if not pf.on or not State.alive then return false end
			if #openGates() > 0 and not inRun() then return false end
			for _, id in idsFor(name) do
				fire(setDiff, id, diff)
				task.wait(0.2)
				fire(start, id)
			end
			listenAll = os.clock() + 2
			task.wait(4.5)
		end
		readyAt[name] = os.time() + 600 + 5
		pf.kills += 1
		return true
	end
	local function runLoop()
		local lastBeat, lastItems = 0, 0
		local wasInRun = false
		while State.alive do
			task.wait(0.5)
			if not pf.on then pf.status = "off" continue end
			State.farmEnabled = false
			if os.clock() - lastBeat > 10 then lastBeat = os.clock() heartbeat() end
			if os.clock() - lastItems > 60 then lastItems = os.clock() requestItems() end
			if State.raidActive then continue end
			if Builtin.useTeam then Builtin.useTeam("portal") end -- your Portal farm team (does nothing if already on it)
			if inRun() then
				if not wasInRun then wasInRun = true pf.runs += 1 print("[DagonHub][Portal] In a portal run") end
				pf.status = "in a portal run"
				setStatus("Status: Portal run - Auto Fight is playing it")
				continue
			end
			if wasInRun then wasInRun = false print("[DagonHub][Portal] Portal run over") end
			local gates = openGates()
			local joined = false
			for _, g in gates do
				local key = tostring(g:GetAttribute("RunId") or g.Name) .. tostring(g:GetAttribute("SpawnedAt") or "")
				if not badRuns[key] and not wantsWorld(LocalPlayer.Name, tostring(g:GetAttribute("World") or "")) then
					badRuns[key] = true
					print("[DagonHub][Portal] Skipping the " .. tostring(g:GetAttribute("World")) .. " portal (turned off in the Portals tab)")
				end
				if not badRuns[key] then
					pf.status = "joining a portal"
					if joinGate(g) then joined = true break end
					badRuns[key] = true
					print("[DagonHub][Portal] Couldn't get into " .. g.Name .. " (already started?)")
				end
			end
			if joined then continue end
			local lk = readLock()
			if lk and lk.by and lk.by ~= LocalPlayer.Name and os.time() - (tonumber(lk.at) or 0) < 150 then
				pf.status = "waiting for " .. tostring(lk.by) .. " to open a portal"
				setStatus("Status: Portal - " .. pf.status)
				task.wait(1)
				continue
			end
			if #gates == 0 then
				local item = portalItem()
				if item then
					pf.status = "opening " .. item
					if openPortal(item) then continue end
				end
			end
			local now = os.time()
			local nxt: any = nil
			for _, b in BOSSES do
				if (readyAt[b[1]] or 0) <= now then nxt = b break end
			end
			if nxt then
				pf.status = "fighting " .. nxt[1]
				fightBoss(nxt)
			else
				local soonest = math.huge
				for _, b in BOSSES do soonest = math.min(soonest, readyAt[b[1]] or 0) end
				pf.status = ("all bosses on cooldown (next in %ds)"):format(math.max(0, soonest - now))
				setStatus("Status: Portal farm - " .. pf.status)
				task.wait(2)
			end
		end
	end
	task.spawn(function()
		while State.alive do
			local ok, err = pcall(runLoop)
			if not ok then
				print("[DagonHub][Portal] Loop error (restarting): " .. tostring(err))
				task.wait(2)
			end
		end
	end)
	Builtin.portalInfo = function(): any
		local items = {}
		for id, n in portals do if n > 0 then table.insert(items, string.sub(id, 8) .. " x" .. n) end end
		return { on = pf.on, status = pf.status, kills = pf.kills, runs = pf.runs, opened = pf.opened, items = items }
	end
	content = Builtin.portalPage
	sectionHeader("Portal farm")
	createToggle("Portal farm", "Beats every world boss (10 min cooldowns) and runs portals: joins any open portal, otherwise opens one of yours, waits for your other accounts to walk in, then starts it. Replaces Dagon farming on this account", false, function(on)
		pf.on = on
		if on then
			requestItems()
			heartbeat()
		else
			pcall(function() env.writefile("DagonHub/portal_on_" .. LocalPlayer.Name .. ".txt", "0") end)
			dropLock()
			State.farmEnabled = State.masterToggle == true or State.fishOnly == true
		end
	end)
	if Builtin.teamSlotButton then Builtin.teamSlotButton("portal", "Portal farm") end
	createToggle("Stop on loss for Nightmare only", "Before starting a portal: Nightmare portal = Stop Auto On Loss ON, normal portal = OFF", true, function(on)
		pf.stopNightmare = on
	end)
	pf.stopNightmare = true
	local doingLine = infoLine("Doing")
	local statsLine = infoLine("Bosses / opened / runs")
	sectionHeader("Portals to use (also which ones to join)")
	local pickHint = infoLine("In your bag")
	pickHint.Text = "on = open + join it"
	local made: { [string]: boolean } = {}
	local function pretty(id: string): string
		local t = string.gsub(string.sub(id, 8), "_", " ")
		return (string.gsub(t, "(%a)([%w]*)", function(a, b) return string.upper(a) .. b end))
	end
	local function addPortalRows()
		local ids = {}
		for id in portals do if not made[id] then table.insert(ids, id) end end
		for id in picks do if not made[id] then table.insert(ids, id) end end
		table.sort(ids)
		if #ids == 0 then return end
		local was = content
		content = Builtin.portalPage
		for _, id in ids do
			if not made[id] then
				made[id] = true
				if picks[id] == nil then picks[id] = true savePicks() end
				createToggle(pretty(id), "Open this portal when you have it, and join it when another account opens one", picks[id] ~= false, function(on)
					picks[id] = on
					savePicks()
				end)
			end
		end
		content = was
	end
	task.spawn(function()
		while State.alive do
			pcall(function()
				addPortalRows()
				doingLine.Text = tostring(pf.status)
				statsLine.Text = ("%d / %d / %d"):format(pf.kills, pf.opened, pf.runs)
				local have = {}
				for id, n in portals do if n > 0 then table.insert(have, pretty(id) .. " x" .. n) end end
				pickHint.Text = if #have > 0 then table.concat(have, ", ") else "no portals in your bag"
			end)
			task.wait(1)
		end
	end)
	requestItems()
end
Builtin.buildWorldBoss = function()
	local Http = game:GetService("HttpService")
	local wb = { on = false, inFight = false, lastNotify = "", notifyAt = 0, nextTry = 0, kills = 0 }
	local action = findRemoteIn(ReplicatedStorage, "WorldBossAction")
	local syncInBattle = findRemoteIn(ReplicatedStorage, "SyncInBattle")
	wb.fast = true
	for _, name in { "WorldBossSync", "WorldBossNotify" } do
		local r = findRemoteIn(ReplicatedStorage, name)
		if r and r:IsA("RemoteEvent") then
			local n = 0
			track((r :: RemoteEvent).OnClientEvent:Connect(function(data, ...)
				n += 1
				if name == "WorldBossSync" and type(data) == "table" then
					wb.inFight = data.inFight == true
					if data.repeatOn ~= nil then wb.repeatOn = data.repeatOn == true wb.synced = true end
					if data.killedThisSpawn ~= nil then wb.killedThisSpawn = data.killedThisSpawn == true end
					local copy = {}
					for k, v in data do
						if k == "open" or k == "repeatOn" or k == "repeatChain" or k == "killedThisSpawn" then copy[k] = v end
					end
					local ok, j = pcall(function() return Http:JSONEncode(copy) end)
					j = ok and j or "?"
					if j ~= wb.lastSyncText then
						wb.lastSyncText = j
						print("[DagonHub][WorldBoss] Sync: " .. string.sub(j, 1, 1200))
					end
				elseif name == "WorldBossNotify" then
					wb.lastNotify = tostring(data)
					wb.notifyAt = os.clock()
					local up = string.upper(wb.lastNotify)
					if string.find(up, "KILLED", 1, true) or string.find(up, "DAMAGE TO KILL", 1, true) then
						wb.lastFightAt = os.clock()
					end
					local upN = string.upper(wb.lastNotify)
					local routine = string.find(upN, "DEAL 50K", 1, true) or string.find(upN, "YOU KILLED", 1, true)
						or string.find(upN, "REPEAT IS ALREADY", 1, true)
					wb.routineCount = (wb.routineCount or 0) + (if routine then 1 else 0)
					if not routine or wb.routineCount % 50 == 1 then
						print("[DagonHub][WorldBoss] " .. wb.lastNotify)
					end
					if Builtin.onWorldBossNotify then task.spawn(pcall, Builtin.onWorldBossNotify, wb.lastNotify) end
				end
			end))
		end
	end
	local function cooldownFrom(text: string): number?
		local u = string.upper(text)
		local h, m, sec = string.match(u, "(%d+):(%d+):(%d+)")
		if h then return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(sec) end
		local mm, ss = string.match(u, "(%d+):(%d+)")
		if mm then return tonumber(mm) * 60 + tonumber(ss) end
		local total = 0
		for num, unit in string.gmatch(u, "(%d+)%s*([HMS])") do
			total += tonumber(num) * (if unit == "H" then 3600 elseif unit == "M" then 60 else 1)
		end
		return if total > 0 then total else nil
	end
	local function fire(...)
		local args = table.pack(...)
		pcall(function()
			if action:IsA("RemoteEvent") then (action :: RemoteEvent):FireServer(table.unpack(args, 1, args.n))
			else (action :: RemoteFunction):InvokeServer(table.unpack(args, 1, args.n)) end
		end)
	end
	local function ensureRepeat(): boolean
		if wb.repeatOn then return true end
		fire("repeat", true) -- what the window's Repeat button sends
		task.wait(1)
		if wb.repeatOn then print("[DagonHub][WorldBoss] Repeat turned on") return true end
		for _, d in PlayerGui:GetDescendants() do
			if d:IsA("GuiButton") and d:FindFirstAncestorWhichIsA("ScreenGui") ~= nil then
				local label = string.upper(d.Name .. " " .. (getText(d) or ""))
				local inBossUi = false
				local p = d.Parent
				while p and p ~= PlayerGui do
					if string.find(string.upper(p.Name), "WORLDBOSS", 1, true) or string.find(string.upper(p.Name), "WB", 1, true) then inBossUi = true break end
					p = p.Parent
				end
				if inBossUi and string.find(label, "REPEAT", 1, true) and not string.find(label, "STOP", 1, true)
					and not string.find(string.upper(d:GetFullName()), "STOP", 1, true) then
					print("[DagonHub][WorldBoss] Pressing Repeat: " .. d:GetFullName())
					clickAnywhere(d)
					task.wait(1)
					if wb.repeatOn then return true end
				end
			end
		end
		for _, try in { { "repeat", true }, { "setRepeat", true }, { "toggleRepeat" }, { "repeat" } } do
			fire(table.unpack(try))
			task.wait(1)
			if wb.repeatOn then
				print("[DagonHub][WorldBoss] Repeat turned on with WorldBossAction(" .. tostring(try[1]) .. ", " .. tostring(try[2]) .. ")")
				return true
			end
		end
		print("[DagonHub][WorldBoss] Couldn't turn the game's Repeat on - using KatHub's own loop")
		return false
	end
	local repeatTried = false
	task.spawn(function()
		while State.alive do
			task.wait(if wb.fast then 0.05 else 0.3)
			if wb.on and wb.useRepeat and action and wb.synced and not wb.repeatOn
				and (not repeatTried or os.clock() - (wb.repeatTriedAt or 0) > 60) then
				repeatTried = true
				wb.repeatTriedAt = os.clock()
				ensureRepeat()
			end
			if wb.on and wb.repeatOn and (wb.inFight or os.clock() - (wb.lastFightAt or -math.huge) < 8) then
				wb.nextTry = math.max(wb.nextTry, os.clock() + 1)
			end
			if wb.on and action and os.clock() >= wb.nextTry and not wb.inFight
				and not State.raidActive and not (State.phase == "Fighting" and not State.fishOnly) then
				local sentAt = os.clock()
				pcall(function()
					if action:IsA("RemoteEvent") then (action :: RemoteEvent):FireServer("fight")
					else (action :: RemoteFunction):InvokeServer("fight") end
				end)
				local deadline = os.clock() + 4
				while os.clock() < deadline and wb.notifyAt < sentAt and not wb.inFight do task.wait(0.05) end
				local msg = if wb.notifyAt >= sentAt then string.upper(wb.lastNotify) else ""
				if string.find(msg, "REPEAT IS ALREADY", 1, true) then
					wb.nextTry = os.clock() + 8 -- the game's repeat has it
				elseif string.find(msg, "KILL", 1, true) or wb.inFight then
					if wb.fast and syncInBattle then
						pcall(function() (syncInBattle :: RemoteEvent):FireServer(false) end)
					end
					local untilT = os.clock() + 20
					while os.clock() < untilT do
						if wb.notifyAt >= sentAt and string.find(string.upper(wb.lastNotify), "KILLED", 1, true) then break end
						if not wb.inFight and os.clock() - sentAt > 0.5 then break end
						task.wait(0.05)
					end
					wb.kills += 1
					if wb.kills % 25 == 1 then
						print("[DagonHub][WorldBoss] Fighting the world boss (" .. wb.kills .. " fights this session)")
					end
					wb.nextTry = os.clock() + (if wb.fast then 0.1 else 0.5)
				else
					local cd = cooldownFrom(msg)
					wb.nextTry = os.clock() + (if cd then math.clamp(cd + 3, 10, 3700) elseif msg == "" then 1 else 30)
					if msg ~= "" and not cd then print("[DagonHub][WorldBoss] Not available: " .. msg) end
					if cd then print(("[DagonHub][WorldBoss] On cooldown - trying again in %ds"):format(cd + 3)) end
					if cd then wb.returnsAt = os.time() + cd end
				end
			end
		end
	end)
	Builtin.worldBossFights = function(): number return wb.kills end
	Builtin.worldBossStatus = function(): any
		local state
		if os.clock() - (wb.lastFightAt or -math.huge) < 30 or wb.inFight then
			state = "up - fighting"
		elseif wb.returnsAt and wb.returnsAt > os.time() then
			local left = wb.returnsAt - os.time()
			state = ("gone - back in %d:%02d"):format(left // 60, left % 60)
		else
			state = "unknown (no fight tried yet)"
		end
		local cur, max = nil, nil
		if Builtin.worldBossMeter then cur, max = Builtin.worldBossMeter() end
		return { state = state, on = wb.on, repeatOn = wb.repeatOn, fights = wb.kills,
			meter = if cur and max then ("%.1fM / %.0fM"):format(cur / 1e6, max / 1e6) else "?" }
	end
	content = farmPage
	createToggle("Auto World Boss", "Fights the world boss straight away whenever it's off cooldown (no window, no teleport). Works with Fish Dagon out only", false, function(on)
		wb.on = on
		wb.nextTry = 0
		if on and not action then setStatus("World boss remote not found") end
	end)
	wb.useRepeat = true
	createToggle("Use the game's Repeat", "Turns on the World Boss Repeat before the first fight so the game chains the fights itself", true, function(on)
		wb.useRepeat = on
		repeatTried = false
	end)
	wb.once = false
	Builtin.worldBossOnce = function(): boolean
		wb.onceNow = true
		return action ~= nil
	end
	local leavesLabel: TextLabel? = nil
	local function leavesIn(): number?
		if not (leavesLabel and leavesLabel.Parent) then
			leavesLabel = nil
			for _, d in PlayerGui:GetDescendants() do
				if d:IsA("TextLabel") and string.match(string.upper(d.Text), "LEAVES%s+%d+:%d+") then leavesLabel = d break end
			end
		end
		if not leavesLabel then return nil end
		local m, sec = string.match(string.upper(leavesLabel.Text), "LEAVES%s+(%d+):(%d+)")
		return if m then tonumber(m) * 60 + tonumber(sec) else nil
	end
	local meterLabel: TextLabel? = nil
	local function num(n: string, unit: string): number
		local v = tonumber(n) or 0
		return v * (if unit == "M" then 1e6 elseif unit == "K" then 1e3 elseif unit == "B" then 1e9 else 1)
	end
	local function meter(): (number?, number?)
		if not (meterLabel and meterLabel.Parent) then
			meterLabel = nil
			for _, d in PlayerGui:GetDescendants() do
				if d:IsA("TextLabel") and string.match(string.upper(d.Text), "^%s*[%d%.]+[KMB]?%s*/%s*[%d%.]+[KMB]?%s*$") then
					local gui = d:FindFirstAncestorWhichIsA("ScreenGui")
					local near = false
					if gui then
						for _, x in gui:GetDescendants() do
							if x:IsA("TextLabel") and string.find(string.upper(x.Text), "SERVER METER", 1, true) then near = true break end
						end
					end
					if near then meterLabel = d break end
				end
			end
		end
		if not meterLabel then return nil, nil end
		local a, ua, b, ub = string.match(string.upper(meterLabel.Text), "([%d%.]+)([KMB]?)%s*/%s*([%d%.]+)([KMB]?)")
		if not a then return nil, nil end
		return num(a, ua), num(b, ub)
	end
	local function meterFull(): boolean
		local cur, max = meter()
		return cur ~= nil and max ~= nil and max > 0 and cur >= max * 0.999
	end
	Builtin.worldBossMeter = meter
	task.spawn(function()
		local nextOnce = 0
		local lastWhy = 0
		while State.alive do
			task.wait(1)
			if wb.once and not wb.on and os.clock() - lastWhy > 300 then
				lastWhy = os.clock()
				local okM, cur, max = pcall(meter)
				local okL, left = pcall(leavesIn)
				print(("[DagonHub][WorldBoss] Once-mode check: meter %s/%s, leaves in %s, killedThisSpawn=%s, inFight=%s, phase=%s, raid=%s"):format(
					tostring(okM and cur), tostring(okM and max), tostring(okL and left), tostring(wb.killedThisSpawn),
					tostring(wb.inFight), tostring(State.phase), tostring(State.raidActive)))
			end
			local want = (wb.once and not wb.on and not wb.killedThisSpawn and meterFull()
				and (leavesIn() or 999) > 20) or wb.onceNow
			if want and action and os.clock() >= nextOnce and not wb.inFight and not State.raidActive
				and State.phase ~= "Fighting" then
				if wb.synced and wb.repeatOn then fire("repeat") task.wait(1) end
				local sentAt = os.clock()
				fire("fight")
				local deadline = os.clock() + 5
				while os.clock() < deadline and wb.notifyAt < sentAt and not wb.inFight do task.wait(0.1) end
				local msg = if wb.notifyAt >= sentAt then string.upper(wb.lastNotify) else ""
				if string.find(msg, "KILL", 1, true) or wb.inFight then
					local untilT = os.clock() + 30
					while os.clock() < untilT and not wb.killedThisSpawn do task.wait(0.2) end
					wb.killedThisSpawn = true
					wb.onceNow = false
					local leaves = leavesIn()
					nextOnce = os.clock() + (if leaves then leaves + 5 else 600)
					print(("[DagonHub][WorldBoss] Killed it once this spawn - next check in %ds"):format(math.floor(nextOnce - os.clock())))
				else
					local cd = cooldownFrom(msg)
					if cd then
						wb.killedThisSpawn = false
						wb.returnsAt = os.time() + cd
						nextOnce = os.clock() + math.clamp(cd + 3, 10, 3700)
					else
						nextOnce = os.clock() + 30
					end
				end
			end
			if wb.once and wb.killedThisSpawn and os.clock() >= nextOnce then
				wb.killedThisSpawn = false
			end
		end
	end)
	createToggle("World Boss once per spawn", "Waits until the server meter is full, kills it once (all milestones at once), then back to Dagon. Use instead of Auto World Boss", false, function(on)
		wb.once = on
	end)
	createToggle("Fast world boss fights", "Skips the battle view and starts the next fight the moment one ends", true, function(on)
		wb.fast = on
	end)
end
Builtin.buildPopupCloser = function()
	local closeExp = true
	local lastExp = 0
	local expDumped = false
	local EXP_WORDS = { "COMPLETE", "RETURNED", "REWARD", "LOOT", "FINISHED" }
	local BUTTON_PRIORITY = { "CLAIMALL", "CLAIM", "COLLECT", "OK", "CONTINUE", "AWESOME", "NICE", "CLOSE", "X" }
	task.spawn(function()
		while State.alive do
			task.wait(1.5)
			if closeExp and os.clock() - lastExp > 2 then
				local eg = PlayerGui:FindFirstChild("ExpeditionGui")
				local popup = eg and eg:FindFirstChild("ClaimPopup")
				local ok = popup and popup:FindFirstChild("OkButton")
				if ok and ok:IsA("GuiButton") and isOnScreen(ok) then
					clickAnywhere(ok)
					print("[DagonHub] Expedition rewards: pressed OK")
					lastExp = os.clock()
				end
			end
			if false and closeExp and os.clock() - lastExp > 3 then
				for _, sg in PlayerGui:GetChildren() do
					if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
						local hasExp, hasDone = false, false
						for _, d in sg:GetDescendants() do
							if d:IsA("TextLabel") and isOnScreen(d) then
								local t = normalize(d.Text)
								if string.find(t, "EXPEDITION", 1, true) then hasExp = true end
								for _, w in EXP_WORDS do
									if string.find(t, w, 1, true) then hasDone = true end
								end
							end
						end
						if hasExp and hasDone then
							local best, bestRank = nil, math.huge
							for _, d in sg:GetDescendants() do
								if d:IsA("GuiButton") and isOnScreen(d) then
									local label = normalize((getText(d) or "") .. " ")
									local name = normalize(d.Name)
									for rank, key in BUTTON_PRIORITY do
										if rank < bestRank and (label == key or string.find(label, key, 1, true) and #key > 2
											or string.find(name, key, 1, true) and #key > 2 or (key == "X" and (label == "X" or name == "X"))) then
											best, bestRank = d, rank
										end
									end
								end
							end
							if best then
								clickAnywhere(best :: GuiObject)
								print(("[DagonHub] Expedition rewards: pressed %s (%s)"):format((best :: Instance):GetFullName(), tostring(getText(best :: Instance))))
								lastExp = os.clock()
							else
								if not expDumped then
									expDumped = true
									local bits = {}
									for _, d in sg:GetDescendants() do
										if (d:IsA("TextLabel") or d:IsA("GuiButton")) and isOnScreen(d) and #bits < 40 then
											table.insert(bits, d.ClassName .. " " .. d.Name .. "=" .. tostring(getText(d)))
										end
									end
									print("[DagonHub] Expedition window has no Claim/OK button (" .. sg.Name .. "): " .. table.concat(bits, " | "))
								end
								lastExp = os.clock() + 300
							end
						end
					end
				end
			end
		end
	end)
	content = miscPage
	createToggle("Auto close expedition rewards", "Presses Claim / OK on the expedition rewards window when an expedition comes back", true, function(on)
		closeExp = on
	end)
	local closeIt = true
	content = miscPage
	createToggle("Auto close World Boss popup", "Closes the World Boss window when it pops up while Master Farm or Auto raids is on", true, function(on)
		closeIt = on
	end)
	local lastClose = 0
	task.spawn(function()
		while State.alive do
			task.wait(1)
			if closeIt and (State.farmEnabled or State.raidsEnabled) and os.clock() - lastClose > 2 then
				for _, sg in PlayerGui:GetChildren() do
					if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
						local title: GuiObject? = nil
						for _, d in sg:GetDescendants() do
							if d:IsA("TextLabel") and normalize(d.Text) == "WORLDBOSS" and isOnScreen(d) then title = d break end
						end
						if title then
							local closer: GuiObject? = nil
							for _, d in sg:GetDescendants() do
								if d:IsA("GuiButton") and isOnScreen(d) then
									local n = string.upper(d.Name)
									local t = getText(d)
									if string.find(n, "CLOSE") or n == "X" or (t and (t == "x" or t == "X" or t == "×")) then closer = d break end
								end
							end
							if closer then
								clickAnywhere(closer)
							else
								local top: Instance = title
								while top.Parent and top.Parent ~= sg do top = top.Parent end
								if top:IsA("GuiObject") then top.Visible = false end
							end
							lastClose = os.clock()
							print("[DagonHub] Closed the World Boss popup (" .. sg.Name .. ")")
						end
					end
				end
			end
		end
	end)
end
Builtin.buildPopupCloser()
Builtin.buildWorldBoss()
Builtin.buildDagonPanel()
Builtin.buildDigWait()
Builtin.buildPortalFarm()
local function buildWebhook()
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local URL_PATH = "DagonHub/webhook.txt"
	local requestFn = env.request or env.http_request
		or (type(env.syn) == "table" and env.syn.request)
		or (type(env.http) == "table" and env.http.request)
	local webhookUrl = ""
	pcall(function()
		if type(env.isfile) == "function" and env.isfile(URL_PATH) then
			webhookUrl = string.gsub(env.readfile(URL_PATH), "%s", "")
		end
	end)
	local queue: { any } = {}
	local function send(embed: any)
		local botReady = Builtin.botCanPost and Builtin.botCanPost()
		if not botReady and (webhookUrl == "" or not string.find(webhookUrl, "^https://")) then return end
		embed.footer = embed.footer or { text = "KatHub - " .. LocalPlayer.Name }
		embed.timestamp = DateTime.now():ToIsoDate()
		table.insert(queue, embed)
	end
	Builtin.webhookSend = send
	task.spawn(function()
		while State.alive ~= false do
			local embed = table.remove(queue, 1)
			if embed and Builtin.botCanPost and Builtin.botCanPost() and Builtin.botPost(embed) then
				print("[DagonHub][Webhook] Sent via bot: " .. tostring(embed.title))
				task.wait(0.5)
			elseif embed and (webhookUrl == "" or not string.find(webhookUrl, "^https://")) then
				warn("[DagonHub][Webhook] Bot couldn't send and no webhook URL is set: " .. tostring(embed.title))
			elseif embed then
				if type(requestFn) ~= "function" then
					warn("[DagonHub][Webhook] Your executor has no request() function - can't send webhooks")
					table.clear(queue)
				else
					local ok, res = pcall(requestFn, {
						Url = webhookUrl,
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = Http:JSONEncode({ username = "KatHub", embeds = { embed } }),
					})
					local code = ok and type(res) == "table" and tonumber(res.StatusCode) or nil
					if not ok or (code and code >= 300) then
						warn("[DagonHub][Webhook] Send failed: " .. (if ok then "HTTP " .. tostring(code) else tostring(res)))
					else
						print("[DagonHub][Webhook] Sent: " .. tostring(embed.title))
					end
				end
				task.wait(0.5)
			else
				task.wait(0.1)
			end
		end
	end)
	content = configPage
	sectionHeader("Discord webhook")
	local urlRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Theme.Row,
		LayoutOrder = nextOrder(),
		Parent = content,
	}, { corner(4) })
	local urlBox = create("TextBox", {
		Text = webhookUrl,
		PlaceholderText = "paste Discord webhook URL",
		PlaceholderColor3 = Theme.Dim,
		Font = FONT,
		TextSize = 11,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Parent = urlRow,
	}) :: TextBox
	withHint(urlBox, "Discord: channel settings > Integrations > Webhooks > Copy URL")
	track(urlBox.FocusLost:Connect(function()
		webhookUrl = string.gsub(urlBox.Text, "%s", "")
		urlBox.Text = webhookUrl
		if type(env.writefile) == "function" then
			pcall(function()
				if type(env.isfolder) == "function" and not env.isfolder("DagonHub") then env.makefolder("DagonHub") end
				env.writefile(URL_PATH, webhookUrl)
			end)
		end
	end))
	local sendTickets, sendCastle = true, true
	createToggle("Webhook: Instant Tickets", "Send a message when you get Instant Tickets", true, function(on)
		sendTickets = on
	end)
	createToggle("Webhook: Infinite Castle", "Send your cards + rarity when an Infinite Castle run ends", true, function(on)
		sendCastle = on
	end)
	local testRow = buttonRow()
	local testB = createButton(testRow, "Send test message", false, UDim2.fromScale(1, 0))
	track(testB.MouseButton1Click:Connect(function()
		if webhookUrl == "" and not (Builtin.botCanPost and Builtin.botCanPost()) then setStatus("Paste a webhook URL first") return end
		send({ title = "Test message", description = "KatHub webhook works!", color = 0x5865F2 })
		setStatus("Webhook test queued")
	end))
	local ticketsPending, ticketsTotal, lastTicketAt = 0, 0, 0
	local prevOnDrop = Builtin.onDrop
	Builtin.onDrop = function(name: string, amount: number)
		if prevOnDrop then pcall(prevOnDrop, name, amount) end
		if string.find(normalize(name), normalize("Instant Ticket"), 1, true) then
			ticketsTotal += amount
			lastTicketAt = os.clock()
			if sendTickets then
				send({
					title = ("+%d Instant Ticket%s"):format(amount, amount == 1 and "" or "s"),
					description = ("This session: **%d**"):format(ticketsTotal),
					color = 0xF1C40F,
				})
			end
		end
	end
	local sendDagon = true
	createToggle("Webhook: Dagon rewards", "Send what you got after each Dagon", true, function(on)
		sendDagon = on
	end)
	Builtin.onDagonDone = function(number: number, list: { any })
		if not sendDagon then return end
		local top, rest = {}, {}
		for _, item in list do
			local n = normalize(item.name)
			if not string.find(n, "BAR", 1, true) then
				local line = ("+%d %s"):format(item.amount, item.name)
				local wanted = false
				for _, entry in CFG.REWARD_WHITELIST do
					if string.find(n, normalize(entry[2]), 1, true) then wanted = true end
				end
				if wanted then
					table.insert(top, "**" .. line .. "**")
				else
					table.insert(rest, line)
				end
			end
		end
		table.move(rest, 1, #rest, #top + 1, top)
		local text = #top > 0 and table.concat(top, "\n") or "_Nothing detected_"
		if #text > 3900 then text = string.sub(text, 1, 3890) .. "\n..." end
		local fields = nil
		local info = Builtin.dagonInfo and Builtin.dagonInfo()
		if info then
			fields = {
				{ name = "Highest form", value = ("%d/4 - %s"):format(info.form, tostring(info.name)), inline = true },
				{ name = "My share", value = ("%.1f%%%s"):format(info.share * 100, if info.share < info.minShare then " (under 5%: no drops)" else ""), inline = true },
				{ name = "Lasted", value = ("%ds"):format(math.floor(info.secs)), inline = true },
				{ name = "Ended at form 1/2/3/4", value = info.tally, inline = false },
			}
		end
		send({ title = ("Dagon #%d defeated"):format(number), description = text, color = 0x1ABC9C, fields = fields })
	end
	local cardNames: { [string]: string }? = nil
	local function loadCardNames()
		if cardNames then return end
		cardNames = {}
		local names = cardNames :: { [string]: string }
		local roots = { game:GetService("ReplicatedStorage") }
		for _, root in roots do
			for _, m in root:GetDescendants() do
				if m:IsA("ModuleScript") and string.find(string.upper(m.Name), "CARD") then
					local ok, data = pcall(require, m)
					if ok and type(data) == "table" then
						local function scan(t: any, depth: number)
							if depth > 3 or type(t) ~= "table" then return end
							for k, v in t do
								if type(v) == "table" then
									local id = (type(k) == "string" and k) or v.cardId or v.id
									if type(id) == "string" and type(v.name) == "string" and not names[id] then
										names[id] = v.name
									else
										scan(v, depth + 1)
									end
								end
							end
						end
						pcall(scan, data, 0)
					end
				end
			end
		end
		local count = 0
		for _ in names do count += 1 end
		print(("[DagonHub][Webhook] Loaded %d card names"):format(count))
	end
	local function prettyId(id: string): string
		local words = {}
		for w in string.gmatch(id, "[^_]+") do
			table.insert(words, string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2))
		end
		return table.concat(words, " ")
	end
	local function commas(n: number): string
		local str = tostring(math.floor(n))
		local out = string.reverse((string.gsub(string.reverse(str), "(%d%d%d)", "%1,")))
		return (string.gsub(out, "^,", ""))
	end
	local weatherId: string? = nil
	local function weatherFromScreen(): (string?, string?)
		local name, mult = nil, nil
		for _, sg in PlayerGui:GetChildren() do
			if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= GUI_NAME then
				for _, d in sg:GetDescendants() do
					if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
						local t = string.gsub(d.Text, "<[^>]->", "")
						name = name or string.match(t, "^%s*%[%s*([%a][%a%s]-)%s*%]%s*$")
						mult = mult or string.match(string.upper(t), "^%s*([%d%.]+X)%s*MULTIPLIER")
					end
				end
			end
		end
		return name, mult
	end
	local runPotions: { [string]: number } = {}
	local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local function onRemote(name: string, fn: (...any) -> ())
		local r = remotes and remotes:FindFirstChild(name)
		if r and r:IsA("RemoteEvent") then
			track(r.OnClientEvent:Connect(function(...)
				local ok, err = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end, ...)
				if not ok then
					warn(("[DagonHub][Webhook] %s handler error: %s"):format(name, tostring(err)))
					if name == "TowerReward" then
						send({ title = "Infinite Castle finished", description = "(couldn't read the cards: "
							.. string.sub(tostring(err), 1, 200) .. ")", color = 0x9B59B6 })
					end
				end
			end))
		end
	end
	onRemote("WeatherChanged", function(id)
		weatherId = if id == nil or id == "" then nil else tostring(id)
	end)
	for _, rn in { "SecretCardInfo", "SecretReveal", "SecretSeerState" } do
		local r = remotes and remotes:FindFirstChild(rn)
		if r and r:IsA("RemoteEvent") then
			track(r.OnClientEvent:Connect(function(...)
				local parts = {}
				for i, v in { ... } do
					parts[i] = if type(v) == "table" then Http:JSONEncode(v) else tostring(v)
				end
				print(("[DagonHub][Secret] %s: %s"):format(rn, string.sub(table.concat(parts, " | "), 1, 3000)))
			end))
		end
	end
	onRemote("TowerPotionDrop", function(list)
		if type(list) ~= "table" then return end
		for _, p in list do
			if type(p) == "table" and p.id then
				runPotions[tostring(p.id)] = (runPotions[tostring(p.id)] or 0) + (tonumber(p.count) or 1)
			end
		end
	end)
	local sendRaidCards = false
	createToggle("Webhook: Raid card rewards", "Also send the card list after each raid phase (off = no raid spam)", false, function(on)
		sendRaidCards = on
	end)
	onRemote("TowerReward", function(generated, floor, cards)
		local isRaid = type(floor) == "string" and string.find(string.upper(floor), "RAID") ~= nil
		if isRaid and not sendRaidCards then return end
		print(("[DagonHub][Castle] TowerReward: floor %s, %s generated, %d cards"):format(
			tostring(floor), tostring(generated), type(cards) == "table" and #cards or 0))
		if not sendCastle and not isRaid then table.clear(runPotions) return end
		loadCardNames()
		local list = {}
		if type(cards) == "table" then
			for _, c in cards do
				if type(c) == "table" and c.cardId then table.insert(list, c) end
			end
		end
		table.sort(list, function(a, b) return (tonumber(a.baseRarity) or 0) > (tonumber(b.baseRarity) or 0) end)
		local BORDERS = { "Normal", "Gold", "Rainbow", "Universal", "Infernal" }
		local lines = {}
		for i, c in list do
			if i > CFG.WEBHOOK_MAX_CARDS then break end
			local id = tostring(c.cardId)
			local name = (cardNames :: any)[id] or prettyId(id)
			local rarity = tonumber(c.baseRarity)
			table.insert(lines, ("%s**%s** - 1 in %s%s"):format(
				(tonumber(c.count) or 1) > 1 and (tostring(c.count) .. "x ") or "",
				name,
				rarity and commas(rarity) or "?",
				c.borderLevel and (" (%s)"):format(BORDERS[tonumber(c.borderLevel) or 0] or ("border " .. tostring(c.borderLevel))) or ""))
		end
		local fields, chunk = {}, ""
		for _, line in lines do
			if #chunk + #line + 1 > 1000 then
				table.insert(fields, chunk)
				chunk = ""
				if #fields >= 4 then break end
			end
			chunk ..= (chunk == "" and "" or "\n") .. line
		end
		if chunk ~= "" and #fields < 4 then table.insert(fields, chunk) end
		local embedFields = {}
		for i, f in fields do
			table.insert(embedFields, {
				name = i == 1 and (if #list > #lines then ("Top %d of %d cards"):format(#lines, #list) else ("Cards (%d)"):format(#list))
					or "Cards (cont.)",
				value = f,
			})
		end
		if #embedFields == 0 then
			table.insert(embedFields, { name = "Cards (0)", value = "_No cards this run_" })
		end
		local potionLines = {}
		for id, n in runPotions do table.insert(potionLines, ("%dx %s"):format(n, prettyId(id))) end
		table.clear(runPotions)
		if #potionLines > 0 then
			table.insert(embedFields, { name = "Potions", value = table.concat(potionLines, "\n") })
		end
		local screenWeather, multiplier = weatherFromScreen()
		local weather = screenWeather or (weatherId and prettyId(weatherId)) or "None"
		print("[DagonHub][Castle] Weather at the end: " .. weather)
		if not isRaid then
			Builtin.lastCastle = { floor = floor, generated = generated, weather = weather, multiplier = multiplier,
				fields = embedFields, at = os.time() }
		end
		send({
			title = if isRaid then "Raid reward" else "Infinite Castle finished",
			description = ("Floor **%s** - %s cards generated\nWeather: **%s**%s"):format(
				tostring(floor), tonumber(generated) and commas(tonumber(generated) :: number) or tostring(generated),
				weather, multiplier and ("  (%s multiplier)"):format(multiplier) or ""),
			color = 0x9B59B6,
			fields = embedFields,
		})
	end)
end
Builtin.buildDiscordBot = function()
	local env = getfenv() :: any
	local Http = game:GetService("HttpService")
	local requestFn = env.request or env.http_request
		or (type(env.syn) == "table" and env.syn.request)
		or (type(env.http) == "table" and env.http.request)
	local function readF(path: string, default: string): string
		local out = default
		pcall(function()
			if type(env.isfile) == "function" and env.isfile(path) then out = string.gsub(env.readfile(path), "%s", "") end
		end)
		return out
	end
	local function writeF(path: string, text: string)
		pcall(function()
			if type(env.isfolder) == "function" and not env.isfolder("DagonHub") then env.makefolder("DagonHub") end
			env.writefile(path, text)
		end)
	end
	local function commas(n: number): string
		local str = tostring(math.floor(n))
		local out = string.reverse((string.gsub(string.reverse(str), "(%d%d%d)", "%1,")))
		return (string.gsub(out, "^,", ""))
	end
	local cfg = {
		token = readF("DagonHub/bot_token.txt", ""),
		channel = readF("DagonHub/bot_channel.txt", "1579707894545518704"),
		on = true,
	}
	local itemData: any = nil
	local itemDataAt = -math.huge
	local loggedItems = false
	local function findTickets(v: any, depth: number): number?
		if type(v) ~= "table" or depth > 6 then return nil end
		for k, x in v do
			if type(k) == "string" and normalize(k) == "INSTANTTICKET" then
				if type(x) == "number" then return x end
				if type(x) == "table" then
					for _, f in { "count", "amount", "qty", "quantity", "owned", "value", "n" } do
						if type(x[f]) == "number" then return x[f] end
					end
				end
			end
		end
		local idText = ""
		for _, f in { "name", "id", "itemId", "item", "Name", "Id" } do
			if type(v[f]) == "string" then idText ..= v[f] end
		end
		if idText ~= "" and normalize(idText) == "INSTANTTICKET" then
			for _, f in { "count", "amount", "qty", "quantity", "owned", "value", "n", "Count", "Amount" } do
				if type(v[f]) == "number" then return v[f] end
			end
		end
		for _, x in v do
			if type(x) == "table" then
				local r = findTickets(x, depth + 1)
				if r then return r end
			end
		end
		return nil
	end
	pcall(function()
		local syncItems = findRemoteIn(ReplicatedStorage, "SyncItems")
		if syncItems and syncItems:IsA("RemoteEvent") then
			track((syncItems :: RemoteEvent).OnClientEvent:Connect(function(...)
				local args = table.pack(...)
				itemData = args
				itemDataAt = os.clock()
				if not loggedItems then
					loggedItems = true
					local ok, j = pcall(function() return Http:JSONEncode(args[1]) end)
					print("[DagonHub][Bot] SyncItems: " .. string.sub(ok and j or tostring(args[1]), 1, 1500))
					print("[DagonHub][Bot] Instant Tickets found: " .. tostring(findTickets(args, 0)))
				end
			end))
		end
	end)
	local function requestItems()
		pcall(function()
			local r = findRemoteIn(ReplicatedStorage, "RequestItemSync")
			if r and r:IsA("RemoteEvent") then (r :: RemoteEvent):FireServer()
			elseif r and r:IsA("RemoteFunction") then
				local res = (r :: RemoteFunction):InvokeServer()
				if type(res) == "table" then itemData = { res, n = 1 } itemDataAt = os.clock() end
			end
		end)
	end
	task.delay(5, requestItems)
	local gained = 0
	local prevOnDrop = Builtin.onDrop
	Builtin.onDrop = function(name: string, amount: number)
		if prevOnDrop then pcall(prevOnDrop, name, amount) end
		if string.find(normalize(name), "INSTANTTICKET", 1, true) then gained += amount end
	end
	local function api(method: string, path: string, body: any?): (number?, any)
		if type(requestFn) ~= "function" or cfg.token == "" then return nil, nil end
		local ok, res = pcall(requestFn, {
			Url = "https://discord.com/api/v10" .. path,
			Method = method,
			Headers = { ["Authorization"] = "Bot " .. cfg.token, ["Content-Type"] = "application/json" },
			Body = body and Http:JSONEncode(body) or nil,
		})
		if not ok or type(res) ~= "table" then return nil, nil end
		local decoded = nil
		pcall(function() decoded = Http:JSONDecode(res.Body) end)
		return tonumber(res.StatusCode), decoded
	end
	cfg.alerts = true
	Builtin.botCanPost = function(): boolean
		return cfg.alerts and cfg.token ~= "" and cfg.channel ~= "" and type(requestFn) == "function"
	end
	Builtin.botPost = function(embed: any): boolean
		local code = api("POST", "/channels/" .. cfg.channel .. "/messages", { embeds = { embed } })
		if code and code < 300 then return true end
		warn("[DagonHub][Bot] Couldn't post alert (HTTP " .. tostring(code) .. ") - falling back to the webhook")
		return false
	end
	local function reply(msgId: string, text: string)
		api("POST", "/channels/" .. cfg.channel .. "/messages", {
			content = text,
			message_reference = { message_id = msgId, fail_if_not_exists = false },
			allowed_mentions = { parse = {} },
		})
	end
	local function newer(a: string, b: string): boolean
		if #a ~= #b then return #a > #b end
		return a > b
	end
	local COLORS = { tickets = 0xF1C40F, online = 0x2ECC71, dagon = 0x9B59B6, drops = 0x1ABC9C, items = 0x3498DB,
		farm = 0xE67E22, help = 0x5865F2, warn = 0xE74C3C }
	local function card(msgId: string, color: number, title: string, desc: string?, fields: { any }?)
		api("POST", "/channels/" .. cfg.channel .. "/messages", {
			embeds = { {
				title = title,
				description = desc,
				color = color,
				fields = fields,
				footer = { text = "KatHub - " .. LocalPlayer.Name },
				timestamp = DateTime.now():ToIsoDate(),
			} },
			message_reference = { message_id = msgId, fail_if_not_exists = false },
			allowed_mentions = { parse = {} },
		})
	end
	local towerFloor: number? = nil
	local towerFloorAt = 0
	local floorAtStart: number? = nil
	pcall(function()
		local r = findRemoteIn(ReplicatedStorage, "SyncTowerFloor")
		if r and r:IsA("RemoteEvent") then
			track((r :: RemoteEvent).OnClientEvent:Connect(function(v)
				local n = tonumber(v)
				if n then
					towerFloor = n
					towerFloorAt = os.time()
					floorAtStart = floorAtStart or n
				end
			end))
		end
	end)
	local dagonsDone = 0
	local startedAt = os.clock()
	local lastDrops: { string } = {}
	local lastDropsAt = 0
	local prevDone = Builtin.onDagonDone
	Builtin.onDagonDone = function(number: number, list: { any })
		if prevDone then pcall(prevDone, number, list) end
		lastDrops = {}
		for _, item in list do
			if not string.find(normalize(item.name), "BAR", 1, true) then
				table.insert(lastDrops, ("+%s %s"):format(commas(item.amount), item.name))
			end
		end
		lastDropsAt = os.time()
		dagonsDone += 1
	end
	local function myAccountsHere(): { string }
		local strangers = {}
		if Builtin.strangersInServer then
			for _, n in Builtin.strangersInServer() do strangers[string.lower(n)] = true end
		end
		local mine = {}
		for _, plr in Players:GetPlayers() do
			if not strangers[string.lower(plr.Name)] then table.insert(mine, string.lower(plr.Name)) end
		end
		table.sort(mine)
		return mine
	end
	local function ago(t: number): string
		local d = os.time() - t
		if d < 60 then return d .. "s ago" end
		if d < 3600 then return math.floor(d / 60) .. "m ago" end
		return math.floor(d / 3600) .. "h ago"
	end
	local STATUS_DIR = "DagonHub/status_"
	local function today(): string return os.date("%Y-%m-%d") :: string end
	local day = { date = today(), tickets = 0, dagons = 0, toji = 0, wb = 0, wbStart = 0 }
	pcall(function()
		local old = Http:JSONDecode(env.readfile(STATUS_DIR .. LocalPlayer.Name .. ".json"))
		if type(old) == "table" and type(old.day) == "table" and old.day.date == today() then
			for k, v in old.day do day[k] = v end
		end
	end)
	day.wbStart = (Builtin.worldBossFights and Builtin.worldBossFights() or 0) - (tonumber(day.wb) or 0)
	local lastDagonAt = os.time()
	local function readF2(path: string): string?
		local ok, v = pcall(function() return env.isfile(path) and env.readfile(path) or nil end)
		return if ok then v else nil
	end
	local mentionId = string.gsub(readF2("DagonHub/mention.txt") or "", "%D", "")
	Builtin.alert = function(embed: any, ping: boolean?)
		embed.footer = embed.footer or { text = "KatHub - " .. LocalPlayer.Name }
		embed.timestamp = embed.timestamp or DateTime.now():ToIsoDate()
		if ping and mentionId ~= "" and Builtin.botCanPost and Builtin.botCanPost() then
			local code = api("POST", "/channels/" .. cfg.channel .. "/messages", {
				content = "<@" .. mentionId .. ">",
				embeds = { embed },
				allowed_mentions = { users = { mentionId } },
			})
			if code and code < 300 then return end
		end
		if Builtin.webhookSend then Builtin.webhookSend(embed) end
	end
	local function isLeader(): boolean return myAccountsHere()[1] == string.lower(LocalPlayer.Name) end
	local prevDone2 = Builtin.onDagonDone
	Builtin.onDagonDone = function(number: number, list: { any })
		if prevDone2 then pcall(prevDone2, number, list) end
		lastDagonAt = os.time()
		day.dagons += 1
		local info = Builtin.dagonInfo and Builtin.dagonInfo()
		if info and info.form == 4 then day.toji += 1 end
	end
	local RARE = { "CURSEDWOMB", "BABYDAGON", "AWAKENEDDAGON", "DOMAINEXPANSION", "DAGONVSTOJI", "SEADAGON" }
	local prevDrop2 = Builtin.onDrop
	Builtin.onDrop = function(name: string, amount: number)
		if prevDrop2 then pcall(prevDrop2, name, amount) end
		local n = normalize(name)
		if string.find(n, "INSTANTTICKET", 1, true) then day.tickets += amount end
		for _, r in RARE do
			if string.find(n, r, 1, true) then
				Builtin.alert({ title = "Rare drop!", description = ("**%s** got **+%d %s**"):format(LocalPlayer.Name, amount, name), color = 0xE91E63 }, true)
				break
			end
		end
	end
	Builtin.onWorldBossNotify = function(text: string)
		if string.find(string.upper(text), "MILESTONE", 1, true) then
			Builtin.alert({ title = "World Boss milestone", description = LocalPlayer.Name .. ": " .. text, color = 0xE67E22 }, false)
		end
	end
	local lastRestartPost = 0
	local restartWrapped = false
	local function wrapRestart()
		local prevRestart = Builtin.restartFarm
		if restartWrapped or not prevRestart then return end
		restartWrapped = true
		Builtin.restartFarm = function(reason: string)
			prevRestart(reason)
			if os.clock() - lastRestartPost > 600 then
				lastRestartPost = os.clock()
				Builtin.alert({ title = "Farm restarted", description = ("**%s**: %s"):format(LocalPlayer.Name, tostring(reason)), color = 0xE67E22 }, false)
			end
		end
	end
	local function myStatus(): any
		local strangers = Builtin.strangersInServer and Builtin.strangersInServer() or {}
		local wbNow = Builtin.worldBossFights and Builtin.worldBossFights() or 0
		day.wb = wbNow - day.wbStart
		local total = itemData and findTickets(itemData, 0)
		return {
			name = LocalPlayer.Name, t = os.time(), version = SCRIPT_VERSION,
			farm = State.farmEnabled == true, doing = Builtin.lastStatus or tostring(State.phase),
			server = if #strangers > 0 then "public" else "private",
			tickets = total, up = math.floor(os.clock() - startedAt),
			session = { dagons = dagonsDone, wb = wbNow, tickets = gained },
			hunting = Builtin.weatherHunting ~= nil and Builtin.weatherHunting(),
			day = day,
		}
	end
	local function allStatuses(): { any }
		local out = {}
		pcall(function()
			for _, path in env.listfiles("DagonHub") do
				local file = string.match(path, "status_([^/\\]+)%.json$")
				if file then
					local ok, data = pcall(function() return Http:JSONDecode(env.readfile(path)) end)
					if ok and type(data) == "table" then table.insert(out, data) end
				end
			end
		end)
		table.sort(out, function(a, b) return tostring(a.name) < tostring(b.name) end)
		return out
	end
	local function statusFields(kind: string): { any }
		local fields = {}
		for _, st in allStatuses() do
			local age = os.time() - (tonumber(st.t) or 0)
			if age < 86400 then
				local line
				if age > 240 then
					line = ("**offline?** last seen %s"):format(ago(tonumber(st.t) or 0))
				elseif kind == "day" then
					local d = st.day or {}
					line = ("Tickets **+%s** - Dagons %s (Toji %s) - World Boss %s"):format(
						tostring(d.tickets or 0), tostring(d.dagons or 0), tostring(d.toji or 0), tostring(d.wb or 0))
				else
					local up = tonumber(st.up) or 0
					line = ("%s server - farm %s - %s\nTickets **%s** (+%s) - Dagons %s - World Boss %s - up %dh%02dm"):format(
						tostring(st.server), st.farm and "on" or "off", tostring(st.doing),
						st.tickets and commas(st.tickets) or "?", tostring(st.session and st.session.tickets or 0),
						tostring(st.session and st.session.dagons or 0), tostring(st.session and st.session.wb or 0),
						up // 3600, (up % 3600) // 60)
				end
				table.insert(fields, { name = tostring(st.name), value = line, inline = false })
			end
		end
		return fields
	end
	Builtin.postReport = function(kind: string)
		if kind == "day" then
			Builtin.alert({ title = "Daily summary - " .. today(), color = 0x9B59B6, fields = statusFields("day") }, false)
		else
			Builtin.alert({ title = "Hourly status", color = 0x2ECC71, fields = statusFields("hour") }, false)
		end
	end
	track(Players.PlayerRemoving:Connect(function(plr)
		if plr == LocalPlayer then return end
		local strangers = {}
		if Builtin.strangersInServer then for _, n in Builtin.strangersInServer() do strangers[string.lower(n)] = true end end
		if strangers[string.lower(plr.Name)] then return end
		local okH, stH = pcall(function() return Http:JSONDecode(env.readfile(STATUS_DIR .. plr.Name .. ".json")) end)
		if okH and type(stH) == "table" and stH.hunting then return end -- weather hunter hopping
		task.wait(1)
		if isLeader() then
			Builtin.alert({ title = "Account left the server", description = ("**%s** left - Account Manager should bring it back."):format(plr.Name), color = 0xE74C3C }, true)
		end
	end))
	track(Players.PlayerAdded:Connect(function(plr)
		task.wait(12)
		local strangers = {}
		if Builtin.strangersInServer then for _, n in Builtin.strangersInServer() do strangers[string.lower(n)] = true end end
		if not strangers[string.lower(plr.Name)] and isLeader() and plr ~= LocalPlayer then
			Builtin.alert({ title = "Account back", description = ("**%s** rejoined the server."):format(plr.Name), color = 0x2ECC71 }, false)
		end
	end))
	local STUCK_MINUTES = 45
	local idleSince: { [string]: number } = {}
	local idleWarned: { [string]: boolean } = {}
	local lastHourPosted, lastDayPosted = (os.date("*t") :: any).hour, readF2("DagonHub/summary_last.txt") or ""
	task.spawn(function()
		task.wait(20)
		while State.alive ~= false do
			wrapRestart()
			if day.date ~= today() then
				day = { date = today(), tickets = 0, dagons = 0, toji = 0, wb = 0, wbStart = Builtin.worldBossFights and Builtin.worldBossFights() or 0 }
			end
			pcall(function() env.writefile(STATUS_DIR .. LocalPlayer.Name .. ".json", Http:JSONEncode(myStatus())) end)
			if State.farmEnabled and not State.raidActive and os.time() - lastDagonAt > STUCK_MINUTES * 60 then
				lastDagonAt = os.time()
				Builtin.alert({ title = "No Dagon for " .. STUCK_MINUTES .. " minutes", description = LocalPlayer.Name .. " - restarting its farm loop.", color = 0xE67E22 }, true)
				if Builtin.restartFarm then Builtin.restartFarm("no Dagon for " .. STUCK_MINUTES .. " min") end
			end
			if isLeader() then
				local strangers = {}
				if Builtin.strangersInServer then for _, n in Builtin.strangersInServer() do strangers[string.lower(n)] = true end end
				for _, plr in Players:GetPlayers() do
					local n = plr.Name
					if plr ~= LocalPlayer and not strangers[string.lower(n)] then
						local okF, st = pcall(function() return Http:JSONDecode(env.readfile(STATUS_DIR .. n .. ".json")) end)
						local age = if okF and type(st) == "table" then os.time() - (tonumber(st.t) or 0) else math.huge
						idleSince[n] = idleSince[n] or os.time()
						if age < 180 then
							idleSince[n] = os.time()
							idleWarned[n] = nil
						elseif os.time() - idleSince[n] > 300 and not idleWarned[n] then
							idleWarned[n] = true
							Builtin.alert({ title = "KatHub isn't running on " .. n,
								description = ("**%s** is in the game but its KatHub stopped (no update for %s). It's probably standing AFK - is Wave open? Re-run the loader on it."):format(
									n, if age == math.huge then "a while" else math.floor(age / 60) .. " min"),
								color = 0xE74C3C }, true)
						end
					end
				end
				local now = os.date("*t") :: any
				if now.min < 2 and now.hour ~= lastHourPosted then
					lastHourPosted = now.hour
					Builtin.postReport("hour")
				end
				local hour = tonumber(readF2("DagonHub/summary_hour.txt") or "") or 21
				if now.hour == hour and lastDayPosted ~= today() then
					lastDayPosted = today()
					pcall(function() env.writefile("DagonHub/summary_last.txt", lastDayPosted) end)
					Builtin.postReport("day")
				end
			end
			task.wait(60)
		end
	end)
	local refresh = { on = true, hours = tonumber(readF2("DagonHub/refresh_hours.txt") or "") or 10 }
	local stagger = 0
	for i = 1, #LocalPlayer.Name do stagger += string.byte(LocalPlayer.Name, i) end
	stagger = (stagger % 3) * 40 * 60
	Builtin.refreshInfo = function(): (boolean, number, number)
		local dueIn = refresh.hours * 3600 + stagger - (os.clock() - startedAt)
		return refresh.on, refresh.hours, dueIn
	end
	Builtin.setRefreshHours = function(h: number)
		refresh.hours = math.clamp(h, 1, 48)
		pcall(function() env.writefile("DagonHub/refresh_hours.txt", tostring(refresh.hours)) end)
	end
	Builtin.setRefreshOn = function(on: boolean) refresh.on = on end
	task.spawn(function()
		while State.alive ~= false do
			task.wait(30)
			local due = refresh.hours * 3600 + stagger
			if refresh.on and os.clock() - startedAt > due and State.phase ~= "Fighting"
				and not State.raidActive and not State.pulsing then
				Builtin.alert({ title = "Scheduled refresh", description = ("**%s** has run %dh - closing the game so Account Manager starts it fresh."):format(
					LocalPlayer.Name, math.floor((os.clock() - startedAt) / 3600)), color = 0x95A5A6 }, false)
				pcall(function() env.writefile(STATUS_DIR .. LocalPlayer.Name .. ".json", Http:JSONEncode(myStatus())) end)
				task.wait(4)
				pcall(function() game:Shutdown() end)
				break
			end
		end
	end)
	local timers: { any } = {}
	local function handle(msg: any)
		if type(msg) ~= "table" or type(msg.content) ~= "string" then return end
		if type(msg.author) == "table" and msg.author.bot then return end
		local text = string.lower(string.gsub(msg.content, "^%s+", ""))
		local cmd, rest = string.match(text, "^!(%a+)%s*(.*)$")
		if not cmd then return end
		local words = {}
		for w in string.gmatch(rest or "", "%S+") do table.insert(words, w) end
		local me = string.lower(LocalPlayer.Name)
		local function isMe(arg: string?): boolean
			return arg == nil or arg == "" or arg == "all" or string.sub(me, 1, #(arg :: string)) == arg
		end
		if cmd == "help" or cmd == "commands" then
			if myAccountsHere()[1] ~= me then return end
			card(msg.id, COLORS.help, "KatHub commands", "`[name]` = one account (`lxv` is enough). No name or `all` = every account.", {
				{ name = "📊 Info", inline = false, value = table.concat({
					"`!tickets` `!items <item>` `!top` - tickets / any item / biggest stacks",
					"`!online` `!where` `!stats` `!today` `!version` - status, session, today",
					"`!dagon` `!drops` `!castle` `!floor` - Dagon tally, last drops, last Castle run, Castle floor",
					"`!worldboss status` `!raids status` `!compare` `!report` `!summary`",
				}, "\n") },
				{ name = "🎣 Farm", inline = false, value = table.concat({
					"`!start` `!stop` `!restart` - Master Farm on / off / restart loop",
					"`!raids on|off` `!worldboss on|off|once` `!fishonly on|off` `!dig on|off` `!portal on|off`",
					"`!priority dagon|raids` `!raidorder [<raid> up|down|top]`",
					"`!team [dagon|raid <1-4>]` `!mine on|off` `!ore <ore> on|off`",
					"`!toggle <setting> on|off` `!toggles`",
				}, "\n") },
				{ name = "💾 Configs", inline = false, value = "`!configs` `!config <cfg>` `!save <cfg>` `!autoload <cfg>`" },
				{ name = "🖥️ PC", inline = false, value = table.concat({
					"`!perf` - FPS / memory / ping  -  `!hide` `!show` menu",
					"`!refresh [hours|on|off]` - restart the game every few hours before Roblox crashes",
					"`!update` newest KatHub  -  `!rejoin <name>`  -  `!closeall confirm`",
				}, "\n") },
				{ name = "🌦️ Weather hunter", inline = false, value = "`!weather <account> <weather, ...>` hop public servers until found  -  `!weather <account> stop`  -  `!weather` status" },
				{ name = "⏰ Alerts & timers", inline = false, value = "`!timer <min> <command>` `!timers` `!pingme [off]` `!log` `!scan`" },
			})
			return
		end
		if cmd == "tickets" or cmd == "ticket" then
			if not isMe(words[1]) then return end
			if os.clock() - itemDataAt > 20 then
				local before = itemDataAt
				requestItems()
				local untilT = os.clock() + 2.5
				while itemDataAt == before and os.clock() < untilT do task.wait(0.1) end
			end
			local n = itemData and findTickets(itemData, 0)
			card(msg.id, COLORS.tickets, LocalPlayer.Name, nil, {
				{ name = "Instant Tickets", value = n and ("**" .. commas(n) .. "**") or "couldn't read yet", inline = true },
				{ name = "This session", value = "+" .. gained, inline = true },
			})
		elseif cmd == "items" or cmd == "item" then
			local query = words[1]
			if not query or not isMe(words[2]) then return end
			if os.clock() - itemDataAt > 20 then
				local before = itemDataAt
				requestItems()
				local untilT = os.clock() + 2.5
				while itemDataAt == before and os.clock() < untilT do task.wait(0.1) end
			end
			local data = itemData and itemData[1]
			local lines = {}
			if type(data) == "table" then
				local q = normalize(query)
				local hits = {}
				for k, v in data do
					if type(k) == "string" and type(v) == "number" and string.find(normalize(k), q, 1, true) then
						table.insert(hits, { k = k, v = v })
					end
				end
				table.sort(hits, function(x, y) return x.v > y.v end)
				for i = 1, math.min(#hits, 12) do
					table.insert(lines, ("`%s` **%s**"):format(string.gsub(hits[i].k, "_", " "), commas(hits[i].v)))
				end
			end
			card(msg.id, COLORS.items, ("%s - \"%s\""):format(LocalPlayer.Name, query),
				#lines > 0 and table.concat(lines, "\n") or "No items match that.")
		elseif cmd == "online" or cmd == "status" then
			if not isMe(words[1]) then return end
			local strangers = Builtin.strangersInServer and Builtin.strangersInServer() or {}
			card(msg.id, COLORS.online, LocalPlayer.Name .. " is in", nil, {
				{ name = "Server", value = #strangers > 0 and ("public (" .. #strangers .. " others)") or "private", inline = true },
				{ name = "Master Farm", value = State.farmEnabled and "on" or "off", inline = true },
				{ name = "Doing", value = tostring(State.masterStep or State.phase or "-"), inline = true },
			})
		elseif cmd == "dagon" then
			if not isMe(words[1]) then return end
			local info = Builtin.dagonInfo and Builtin.dagonInfo()
			local up = Builtin.dagonShare ~= nil and State.phase == "Fighting"
			local fields = {}
			if info then
				table.insert(fields, { name = up and "Now" or "Last Dagon",
					value = ("Form %d/4 - %s"):format(info.form, tostring(info.name)), inline = true })
				table.insert(fields, { name = "My share", value = ("%.1f%%"):format(info.share * 100)
					.. (info.share < info.minShare and " (no drops)" or ""), inline = true })
				table.insert(fields, { name = "Lasted", value = math.floor(info.secs) .. "s", inline = true })
			end
			table.insert(fields, { name = "Ended at form 1 / 2 / 3 / 4", value = info and info.tally or "none yet", inline = false })
			card(msg.id, COLORS.dagon, LocalPlayer.Name .. " - Dagon", nil, fields)
		elseif cmd == "drops" then
			if not isMe(words[1]) then return end
			if #lastDrops == 0 then
				card(msg.id, COLORS.drops, LocalPlayer.Name .. " - last Dagon", "No Dagon finished since KatHub started.")
			else
				local body = table.concat(lastDrops, "\n")
				if #body > 3900 then body = string.sub(body, 1, 3890) .. "\n..." end
				card(msg.id, COLORS.drops, LocalPlayer.Name .. " - last Dagon (" .. ago(lastDropsAt) .. ")", body)
			end
		elseif cmd == "stop" or cmd == "start" then
			if not isMe(words[1]) then return end
			local on = cmd == "start"
			local t = toggleRegistry["Master Farm"]
			if t then t.set(on) else State.farmEnabled = on end
			card(msg.id, if on then COLORS.online else COLORS.farm, LocalPlayer.Name,
				"Master Farm turned **" .. (on and "on" or "off") .. "**")
		elseif cmd == "update" then
			if not isMe(words[1]) then return end
			local g = type(env.getgenv) == "function" and env.getgenv() or {}
			local url = g.KatHubURL or "https://raw.githubusercontent.com/Luximus123/KatHub/refs/heads/main/KatHub.lua"
			url = string.gsub(url, "/KatHub/[0-9a-f]+/KatHub%.lua", "/KatHub/refs/heads/main/KatHub.lua")
			pcall(function()
				local raw = game:HttpGet("https://api.github.com/repos/Luximus123/KatHub/commits/main?t=" .. tostring(os.time()))
				local sha = string.match(raw, '"sha"%s*:%s*"(%x+)"')
				if sha and #sha >= 7 then
					url = "https://raw.githubusercontent.com/Luximus123/KatHub/" .. sha .. "/KatHub.lua"
				end
			end)
			card(msg.id, COLORS.help, LocalPlayer.Name, "Updating KatHub (was " .. SCRIPT_VERSION .. ")...")
			task.wait(1)
			task.spawn(function()
				local ok, err = pcall(function()
					local code = game:HttpGet(url .. "?t=" .. tostring(os.time()))
					local fn = loadstring(code)
					if not fn then error("couldn't compile the download") end
					fn()
				end)
				if not ok then card(msg.id, COLORS.warn, LocalPlayer.Name, "Update failed: " .. tostring(err)) end
			end)
		elseif cmd == "restart" then
			if not isMe(words[1]) then return end
			if Builtin.restartFarm then
				Builtin.restartFarm("Discord !restart")
				card(msg.id, COLORS.farm, LocalPlayer.Name, "Farm loop restarted.")
			else
				card(msg.id, COLORS.warn, LocalPlayer.Name, "Restart isn't available in this version.")
			end
		elseif cmd == "toggles" then
			if not isMe(words[1]) then return end
			local lines = {}
			for _, name in toggleOrder do
				local t = toggleRegistry[name]
				if t then table.insert(lines, (if t.get() then "🟢 " else "⚫ ") .. name) end
			end
			local body = table.concat(lines, "\n")
			if #body > 3900 then body = string.sub(body, 1, 3890) .. "\n..." end
			card(msg.id, COLORS.help, LocalPlayer.Name .. " - toggles", body)
		elseif cmd == "worldboss" and words[1] == "once" then
			if not isMe(words[2]) then return end
			local ok = Builtin.worldBossOnce and Builtin.worldBossOnce()
			card(msg.id, COLORS.farm, LocalPlayer.Name, if ok then "Fighting the World Boss once (as soon as it's not busy with Dagon or a raid)." else "World Boss remote not found.")
		elseif cmd == "portal" and words[1] ~= "on" and words[1] ~= "off" then
			local who = if words[1] == "status" then words[2] else words[1]
			if not isMe(who) then return end
			local p = Builtin.portalInfo and Builtin.portalInfo() or {}
			card(msg.id, if p.on then COLORS.farm else COLORS.warn, LocalPlayer.Name .. " - Portal farm", nil, {
				{ name = "Portal farm", value = p.on and "on" or "off (`!portal on`)", inline = true },
				{ name = "Doing", value = tostring(p.status or "-"), inline = true },
				{ name = "Portals in bag", value = (p.items and #p.items > 0) and table.concat(p.items, "\n") or "none", inline = false },
				{ name = "Bosses done", value = tostring(p.kills or 0), inline = true },
				{ name = "Portals opened", value = tostring(p.opened or 0), inline = true },
				{ name = "Portal runs", value = tostring(p.runs or 0), inline = true },
			})
		elseif (cmd == "worldboss" or cmd == "raids") and words[1] == "status" then
			if not isMe(words[2]) then return end
			if cmd == "worldboss" then
				local wbs = Builtin.worldBossStatus and Builtin.worldBossStatus() or {}
				card(msg.id, COLORS.farm, LocalPlayer.Name .. " - World Boss", nil, {
					{ name = "Boss", value = tostring(wbs.state or "?"), inline = true },
					{ name = "Auto World Boss", value = wbs.on and "on" or "off", inline = true },
					{ name = "Game's Repeat", value = wbs.repeatOn and "on" or "off", inline = true },
					{ name = "Fights this session", value = tostring(wbs.fights or 0), inline = true },
					{ name = "Server meter", value = tostring(wbs.meter or "?"), inline = true },
				})
			else
				card(msg.id, COLORS.farm, LocalPlayer.Name .. " - Raids", nil, {
					{ name = "Raid window", value = State.raidWindowOpen and "open" or "closed", inline = true },
					{ name = "Timer", value = tostring(State.raidTimerText or "-"), inline = true },
					{ name = "Done this window", value = State.raidsDoneThisWindow and "yes" or "no", inline = true },
					{ name = "Auto raids", value = State.raidsEnabled and "on" or "off", inline = true },
					{ name = "In a raid now", value = State.raidActive and "yes" or "no", inline = true },
				})
			end
		elseif cmd == "toggle" or cmd == "raids" or cmd == "worldboss" or cmd == "fishonly" or cmd == "dig" or cmd == "portal" then
			local query, state, who
			if cmd == "toggle" then
				local idx = table.find(words, "on") or table.find(words, "off")
				if idx and idx > 1 then
					query = table.concat(words, " ", 1, idx - 1)
					state, who = words[idx], words[idx + 1]
				end
			else
				local SHORT = { raids = "auto raids", worldboss = "auto world boss", fishonly = "fish dagon out only", dig = "dig while waiting for dagon", portal = "portal farm" }
				query = SHORT[cmd]
				state, who = words[1], words[2]
			end
			if not query or (state ~= "on" and state ~= "off") then
				if myAccountsHere()[1] == me then
					card(msg.id, COLORS.warn, "How to use it",
						"`!toggle <setting> on|off [name]` - e.g. `!toggle fast attack off lxv`\n`!raids on`, `!worldboss off cel`, `!fishonly on`")
				end
				return
			end
			if not isMe(who) then return end
			local q = normalize(query)
			local starts, contains = {}, {}
			for _, name in toggleOrder do
				local n = normalize(name)
				if n == q then starts = { name } contains = {} break end
				if string.sub(n, 1, #q) == q then table.insert(starts, name)
				elseif string.find(n, q, 1, true) then table.insert(contains, name) end
			end
			local hits = if #starts > 0 then starts else contains
			if #hits == 0 then
				card(msg.id, COLORS.warn, LocalPlayer.Name, "No setting matches `" .. query .. "` - try `!toggles`.")
			elseif #hits > 1 then
				card(msg.id, COLORS.warn, LocalPlayer.Name,
					"More than one setting matches - be more specific:\n" .. table.concat(hits, "\n", 1, math.min(#hits, 10)))
			else
				local name = hits[1]
				toggleRegistry[name].set(state == "on")
				card(msg.id, if state == "on" then COLORS.online else COLORS.farm, LocalPlayer.Name,
					("**%s** turned **%s**"):format(name, state))
			end
		elseif cmd == "config" or cmd == "configs" then
			local cfgName, who = words[1], words[2]
			if cmd == "configs" or not cfgName or cfgName == "list" then
				if not isMe(if cmd == "configs" then words[1] else who) then return end
				local list = Builtin.listConfigs and Builtin.listConfigs() or {}
				card(msg.id, COLORS.help, LocalPlayer.Name .. " - saved configs",
					if #list > 0 then table.concat(list, "\n") else "No saved configs.")
				return
			end
			if not isMe(who) then return end
			local real = nil
			for _, n in (Builtin.listConfigs and Builtin.listConfigs() or {}) do
				if string.lower(n) == cfgName then real = n end
			end
			if real and Builtin.loadConfig and Builtin.loadConfig(real) then
				card(msg.id, COLORS.online, LocalPlayer.Name, "Loaded config **" .. real .. "**")
			else
				card(msg.id, COLORS.warn, LocalPlayer.Name, "No config named `" .. cfgName .. "` - try `!configs`.")
			end
		elseif cmd == "log" then
			if not isMe(words[1]) then return end
			local lines = {}
			pcall(function()
				for line in string.gmatch(env.readfile(LOG_PATH), "[^\n]+") do
					table.insert(lines, line)
					if #lines > 15 then table.remove(lines, 1) end
				end
			end)
			local body = string.gsub(table.concat(lines, "\n"), "`", "'")
			if #body > 3800 then body = string.sub(body, -3800) end
			card(msg.id, COLORS.help, LocalPlayer.Name .. " - last log lines", "```\n" .. body .. "\n```")
		elseif cmd == "stats" then
			if not isMe(words[1]) then return end
			local up = math.floor(os.clock() - startedAt)
			card(msg.id, COLORS.dagon, LocalPlayer.Name .. " - this session", nil, {
				{ name = "Uptime", value = ("%dh %02dm"):format(up // 3600, (up % 3600) // 60), inline = true },
				{ name = "Dagons beaten", value = tostring(dagonsDone), inline = true },
				{ name = "World Boss fights", value = tostring(if Builtin.worldBossFights then Builtin.worldBossFights() else 0), inline = true },
				{ name = "Instant Tickets", value = "+" .. gained, inline = true },
				{ name = "Version", value = SCRIPT_VERSION, inline = true },
			})
		elseif cmd == "version" or cmd == "v" then
			if not isMe(words[1]) then return end
			card(msg.id, COLORS.help, LocalPlayer.Name, "KatHub **" .. SCRIPT_VERSION .. "**")
		elseif cmd == "refresh" then
			local a, who = words[1], words[2]
			local h = tonumber(a)
			if a ~= "on" and a ~= "off" and not h then who = a end
			if not isMe(who) then return end
			if h then Builtin.setRefreshHours(h) end
			if a == "on" or a == "off" then
				local t = toggleRegistry["Scheduled refresh"]
				if t then t.set(a == "on") else Builtin.setRefreshOn(a == "on") end
			end
			local on, hours, dueIn = Builtin.refreshInfo()
			card(msg.id, COLORS.help, LocalPlayer.Name .. " - scheduled refresh", nil, {
				{ name = "Status", value = on and "on" or "off", inline = true },
				{ name = "Every", value = hours .. " h", inline = true },
				{ name = "Next", value = if not on then "-" elseif dueIn <= 0 then "as soon as it's not fighting" else ("in %dh %02dm"):format(dueIn // 3600, (dueIn % 3600) // 60), inline = true },
			})
		elseif cmd == "weather" then
			local who = words[1]
			if not who or who == "status" then
				local info = Builtin.weatherHuntInfo and Builtin.weatherHuntInfo()
				if info and info.on then
					card(msg.id, COLORS.items, LocalPlayer.Name .. " - weather hunt", nil, {
						{ name = "Looking for", value = table.concat(info.targets, ", "), inline = true },
						{ name = "Weather here", value = tostring(info.weather) .. (if info.found then " ✅" else ""), inline = true },
						{ name = "Servers checked", value = tostring(info.hops), inline = true },
					})
				elseif isLeader() then
					card(msg.id, COLORS.help, "Weather hunter", "No account is hunting.\nStart: `!weather <account> <weather>` - e.g. `!weather this typhoon` or `!weather this typhoon, blood moon`\nStop: `!weather <account> stop`")
				end
				return
			end
			if string.sub(me, 1, #who) ~= who or who == "all" then return end
			local rest3 = string.match(text, "^!weather%s+%S+%s+(.+)$")
			if not rest3 or rest3 == "stop" or rest3 == "off" then
				if Builtin.setWeatherHunt then Builtin.setWeatherHunt(false) end
				card(msg.id, COLORS.farm, LocalPlayer.Name, "Stopped the weather hunt. Use `!rejoin` or Account Manager to bring it back to your private server.")
				return
			end
			local stay = false
			if string.sub(rest3, 1, 5) == "stay " then stay = true rest3 = string.sub(rest3, 6) end
			local targets = {}
			for t in string.gmatch(rest3, "[^,]+") do
				t = string.gsub(string.gsub(t, "^%s+", ""), "%s+$", "")
				if t ~= "" then table.insert(targets, t) end
			end
			if Builtin.setWeatherHunt then Builtin.setWeatherHunt(true, targets, stay) end
			card(msg.id, COLORS.items, LocalPlayer.Name, ("Scouting public servers for **%s** nonstop - every find gets posted here with a join link and teleport command.%s"):format(
				table.concat(targets, ", "), if stay then " (stay mode: it stops in the first server it finds)" else ""))
		elseif cmd == "where" then
			if not isMe(words[1]) then return end
			card(msg.id, COLORS.online, LocalPlayer.Name, nil, {
				{ name = "Doing", value = tostring(Builtin.lastStatus or State.phase or "-"), inline = false },
				{ name = "Master Farm", value = State.farmEnabled and "on" or "off", inline = true },
				{ name = "Step", value = tostring(State.masterStep or "-"), inline = true },
			})
		elseif cmd == "report" then
			if not isLeader() then return end
			Builtin.postReport("hour")
		elseif cmd == "summary" then
			if not isLeader() then return end
			if words[1] == "at" and tonumber(words[2]) then
				local h = math.clamp(math.floor(tonumber(words[2]) :: number), 0, 23)
				pcall(function() env.writefile("DagonHub/summary_hour.txt", tostring(h)) end)
				card(msg.id, COLORS.dagon, "Daily summary", ("Will post every day at **%d:00** (this PC's time)."):format(h))
			else
				Builtin.postReport("day")
			end
		elseif cmd == "pingme" then
			if not isLeader() then return end
			local id = type(msg.author) == "table" and tostring(msg.author.id) or ""
			if words[1] == "off" then id = "" end
			mentionId = id
			pcall(function() env.writefile("DagonHub/mention.txt", id) end)
			card(msg.id, COLORS.help, "Mentions", if id ~= "" then "You'll be @mentioned on important alerts (left server, stuck, rare drops)." else "Mentions turned off.")
		elseif cmd == "timer" or cmd == "timers" then
			if cmd == "timers" or words[1] == "list" then
				if not isLeader() then return end
				local lines = {}
				for _, t in timers do
					table.insert(lines, ("`!%s` in %d min"):format(t.command, math.max(0, math.ceil((t.at - os.clock()) / 60))))
				end
				card(msg.id, COLORS.help, "Timers", if #lines > 0 then table.concat(lines, "\n") else "No timers set.")
				return
			end
			local mins = tonumber(words[1])
			local rest2 = string.match(text, "^!timers?%s+%S+%s+!?(.+)$")
			if not mins or not rest2 or mins <= 0 then
				if isLeader() then card(msg.id, COLORS.warn, "Timer", "Use `!timer <minutes> <command>` - e.g. `!timer 60 raids off`") end
				return
			end
			local entry = { at = os.clock() + mins * 60, command = rest2 }
			table.insert(timers, entry)
			if isLeader() then
				card(msg.id, COLORS.help, "Timer set", ("`!%s` in **%d min**"):format(rest2, mins))
			end
			task.delay(mins * 60, function()
				local i = table.find(timers, entry)
				if i then table.remove(timers, i) end
				if State.alive ~= false then
					handle({ id = msg.id, content = "!" .. rest2, author = { bot = false, id = msg.author and msg.author.id } })
				end
			end)
		elseif cmd == "priority" then
			local v, who = words[1], words[2]
			if v ~= "dagon" and v ~= "raids" and v ~= "raid" then
				if not isMe(v) then return end
				card(msg.id, COLORS.farm, LocalPlayer.Name, "Priority: **" .. tostring(State.priority) .. " first**\nChange it: `!priority dagon|raids [name]`")
				return
			end
			if not isMe(who) then return end
			local val = if v == "dagon" then "Dagon" else "Raids"
			if Builtin.setPriority then Builtin.setPriority(val) else State.priority = val end
			card(msg.id, COLORS.farm, LocalPlayer.Name, "Priority set to **" .. val .. " first**")
		elseif cmd == "raidorder" then
			local order = Builtin.raidOrder and Builtin.raidOrder() or {}
			local dirIdx = table.find(words, "up") or table.find(words, "down") or table.find(words, "top")
			if not dirIdx then
				if not isMe(words[1]) then return end
				local lines = {}
				for i, id in order do table.insert(lines, ("`%d` %s"):format(i, (string.gsub(id, "_", " ")))) end
				card(msg.id, COLORS.farm, LocalPlayer.Name .. " - raid order",
					(if #lines > 0 then table.concat(lines, "\n") else "Empty - open raids once.") .. "\n\nMove one: `!raidorder <raid> up|down|top [name]`")
				return
			end
			if not isMe(words[dirIdx + 1]) then return end
			local q = normalize(table.concat(words, " ", 1, dirIdx - 1))
			local found = nil
			for _, id in order do
				if q ~= "" and string.find(normalize(id), q, 1, true) then found = id break end
			end
			if not found or not Builtin.moveRaid then
				card(msg.id, COLORS.warn, LocalPlayer.Name, "No raid matches that - try `!raidorder`.")
				return
			end
			Builtin.moveRaid(found, words[dirIdx])
			local lines = {}
			for i, id in (Builtin.raidOrder and Builtin.raidOrder() or {}) do
				table.insert(lines, (if id == found then "**" else "") .. ("`%d` %s"):format(i, (string.gsub(id, "_", " "))) .. (if id == found then "**" else ""))
			end
			card(msg.id, COLORS.farm, LocalPlayer.Name .. " - raid order", table.concat(lines, "\n"))
		elseif cmd == "team" or cmd == "teams" then
			local kind, n, who = words[1], tonumber(words[2]), words[3]
			if (kind ~= "dagon" and kind ~= "raid") or not n then
				if not isMe(if kind == "dagon" or kind == "raid" then words[3] else words[1]) then return end
				local t = Builtin.getTeams and Builtin.getTeams() or {}
				local function show(v: number?) return if v and v > 0 then "Team " .. v else "don't change" end
				card(msg.id, COLORS.farm, LocalPlayer.Name .. " - teams", nil, {
					{ name = "Dagon", value = show(t.dagon), inline = true },
					{ name = "Raid", value = show(t.raid), inline = true },
					{ name = "Change", value = "`!team dagon|raid <1-4> [name]` (0 = don't change)", inline = false },
				})
				return
			end
			if not isMe(who) then return end
			local ok = Builtin.setTeam and Builtin.setTeam(kind, n :: number)
			card(msg.id, COLORS.farm, LocalPlayer.Name,
				if ok then ("**%s** fights now use **%s**"):format(kind, if n == 0 then "whatever team is set" else "Team " .. math.floor(n :: number)) else "Teams aren't available.")
		elseif cmd == "save" or cmd == "autoload" then
			local cfgName, who = words[1], words[2]
			if not cfgName then
				if isLeader() then card(msg.id, COLORS.warn, "Configs", "`!save <config> [name]` saves the current settings\n`!autoload <config> [name]` makes it load on start") end
				return
			end
			if not isMe(who) then return end
			if cmd == "save" then
				local ok = Builtin.saveConfig and Builtin.saveConfig(cfgName)
				card(msg.id, if ok then COLORS.online else COLORS.warn, LocalPlayer.Name,
					if ok then "Saved the current settings as **" .. cfgName .. "**" else "Couldn't save that config.")
			else
				local real = nil
				for _, n2 in (Builtin.listConfigs and Builtin.listConfigs() or {}) do
					if string.lower(n2) == cfgName then real = n2 end
				end
				if not real then
					card(msg.id, COLORS.warn, LocalPlayer.Name, "No config named `" .. cfgName .. "` - save it first with `!save " .. cfgName .. "`.")
				elseif Builtin.setAutoload then
					Builtin.setAutoload(real)
					card(msg.id, COLORS.online, LocalPlayer.Name, "**" .. real .. "** now loads every time this account starts.")
				end
			end
		elseif cmd == "mine" or cmd == "ore" then
			local query, state, who
			if cmd == "mine" then
				query, state, who = "Auto Mine", words[1], words[2]
			else
				local idx = table.find(words, "on") or table.find(words, "off")
				if idx and idx > 1 then
					query, state, who = "Mine " .. table.concat(words, " ", 1, idx - 1), words[idx], words[idx + 1]
				end
			end
			if not query or (state ~= "on" and state ~= "off") then
				if isLeader() then card(msg.id, COLORS.warn, "Mining", "`!mine on|off [name]`\n`!ore <ore> on|off [name]` - e.g. `!ore sky crystal on`") end
				return
			end
			if not isMe(who) then return end
			local q = normalize(query)
			local hit = nil
			for _, name in toggleOrder do
				if string.sub(normalize(name), 1, #q) == q then hit = name break end
			end
			if not hit then
				card(msg.id, COLORS.warn, LocalPlayer.Name, "No mining setting matches `" .. query .. "`.")
			else
				toggleRegistry[hit].set(state == "on")
				card(msg.id, COLORS.farm, LocalPlayer.Name, ("**%s** turned **%s**"):format(hit, state))
			end
		elseif cmd == "perf" then
			if not isMe(words[1]) then return end
			local frames, t0 = 0, os.clock()
			local conn = game:GetService("RunService").Heartbeat:Connect(function() frames += 1 end)
			task.wait(2)
			conn:Disconnect()
			local fps = frames / (os.clock() - t0)
			local mem = 0
			pcall(function() mem = game:GetService("Stats"):GetTotalMemoryUsageMb() end)
			local ping = 0
			pcall(function() ping = LocalPlayer:GetNetworkPing() * 1000 end)
			card(msg.id, if fps < 5 or mem > 3500 then COLORS.warn else COLORS.online, LocalPlayer.Name .. " - performance", nil, {
				{ name = "FPS", value = ("%.0f"):format(fps), inline = true },
				{ name = "Memory", value = ("%.0f MB"):format(mem), inline = true },
				{ name = "Ping", value = ("%.0f ms"):format(ping), inline = true },
				{ name = "Low PC mode", value = (toggleRegistry["Low PC mode"] and toggleRegistry["Low PC mode"].get()) and "on" or "off", inline = true },
			})
		elseif cmd == "closeall" then
			if words[1] ~= "confirm" then
				if isLeader() then
					card(msg.id, COLORS.warn, "Close all games?", "This closes **every** account's game. Account Manager will relaunch them unless you close it too.\nType `!closeall confirm` to do it.")
				end
				return
			end
			card(msg.id, COLORS.warn, LocalPlayer.Name, "Closing the game.")
			task.wait(2)
			pcall(function() game:Shutdown() end)
		elseif cmd == "top" then
			if not isMe(words[1]) then return end
			if os.clock() - itemDataAt > 20 then
				local before = itemDataAt
				requestItems()
				local untilT = os.clock() + 2.5
				while itemDataAt == before and os.clock() < untilT do task.wait(0.1) end
			end
			local data = itemData and itemData[1]
			local list = {}
			if type(data) == "table" then
				for k, v in data do
					if type(k) == "string" and type(v) == "number" and v > 0 then table.insert(list, { k = k, v = v }) end
				end
			end
			table.sort(list, function(a, b) return a.v > b.v end)
			local lines = {}
			for i = 1, math.min(15, #list) do
				table.insert(lines, ("`%2d` %s **%s**"):format(i, (string.gsub(list[i].k, "_", " ")), commas(list[i].v)))
			end
			card(msg.id, COLORS.items, LocalPlayer.Name .. " - biggest stacks", if #lines > 0 then table.concat(lines, "\n") else "Couldn't read items yet.")
		elseif cmd == "compare" then
			if not isLeader() then return end
			local all = allStatuses()
			local function rank(title: string, get: (any) -> number): any
				table.sort(all, function(a, b) return get(a) > get(b) end)
				local lines = {}
				for i, st in all do
					if os.time() - (tonumber(st.t) or 0) < 86400 then
						table.insert(lines, ("%s %s **%s**"):format(if i == 1 then "🥇" elseif i == 2 then "🥈" elseif i == 3 then "🥉" else "-",
							tostring(st.name), commas(get(st))))
					end
				end
				return { name = title, value = if #lines > 0 then table.concat(lines, "\n") else "-", inline = true }
			end
			card(msg.id, COLORS.dagon, "Account comparison", nil, {
				rank("Instant Tickets", function(st) return tonumber(st.tickets) or 0 end),
				rank("Tickets today", function(st) return tonumber(st.day and st.day.tickets) or 0 end),
				rank("Dagons today", function(st) return tonumber(st.day and st.day.dagons) or 0 end),
				rank("World Boss today", function(st) return tonumber(st.day and st.day.wb) or 0 end),
			})
		elseif cmd == "today" then
			if not isMe(words[1]) then return end
			local wbNow = Builtin.worldBossFights and Builtin.worldBossFights() or 0
			card(msg.id, COLORS.dagon, LocalPlayer.Name .. " - today (" .. today() .. ")", nil, {
				{ name = "Instant Tickets", value = "+" .. tostring(day.tickets), inline = true },
				{ name = "Dagons", value = tostring(day.dagons), inline = true },
				{ name = "Toji", value = tostring(day.toji), inline = true },
				{ name = "World Boss fights", value = tostring(wbNow - day.wbStart), inline = true },
			})
		elseif cmd == "scan" then
			if not isMe(words[1]) then return end
			local b = Builtin.gameScanButton
			if not b then
				card(msg.id, COLORS.warn, LocalPlayer.Name, "Scan isn't available in this version.")
				return
			end
			clickAnywhere(b)
			card(msg.id, COLORS.help, LocalPlayer.Name, "Scanning the game - the scan file will be ready in a few seconds.")
		elseif cmd == "floor" or cmd == "tower" then
			if not isMe(words[1]) then return end
			local cardsText: string? = nil
			pcall(function()
				local cam = workspace.CurrentCamera
				local w = if cam then cam.ViewportSize.X else 1920
				for _, d in PlayerGui:GetDescendants() do
					if d:IsA("TextLabel") and d.AbsolutePosition.X > w * 0.55 and isOnScreen(d) then
						local t = string.upper(d.Text)
						if string.find(t, "CARD", 1, true) and string.find(t, "%d") then
							cardsText = d.Text
							break
						end
					end
				end
			end)
			if not towerFloor then
				card(msg.id, COLORS.dagon, LocalPlayer.Name, "Haven't seen the Infinite Castle floor yet - it shows up once the tower moves a floor."
					.. (if cardsText then "\nCards counter: " .. (string.gsub(cardsText :: string, "<[^>]+>", "")) else ""))
				return
			end
			local gainedF = towerFloor - (floorAtStart or towerFloor)
			local up = math.max(1, os.clock() - startedAt)
			card(msg.id, COLORS.dagon, LocalPlayer.Name .. " - Infinite Castle", nil, {
				{ name = "Floor", value = "**" .. commas(towerFloor) .. "**", inline = true },
				{ name = "This session", value = "+" .. commas(gainedF), inline = true },
				{ name = "Per hour", value = commas(gainedF / up * 3600), inline = true },
				{ name = "Updated", value = ago(towerFloorAt), inline = true },
				{ name = "Cards counter", value = if cardsText then (string.gsub(cardsText, "<[^>]+>", "")) else "not found on screen", inline = false },
			})
		elseif cmd == "castle" then
			if not isMe(words[1]) then return end
			local c = Builtin.lastCastle
			if not c then
				card(msg.id, COLORS.dagon, LocalPlayer.Name, "No Infinite Castle run finished since KatHub started.")
				return
			end
			local fields = { }
			for i, f in (c.fields or {}) do if i <= 3 then table.insert(fields, f) end end
			card(msg.id, COLORS.dagon, LocalPlayer.Name .. " - last Infinite Castle (" .. ago(c.at) .. ")",
				("Floor **%s** - %s cards generated\nWeather: **%s**%s"):format(tostring(c.floor),
					if tonumber(c.generated) then commas(tonumber(c.generated) :: number) else tostring(c.generated),
					tostring(c.weather), if c.multiplier then "  (" .. tostring(c.multiplier) .. " multiplier)" else ""), fields)
		elseif cmd == "hide" or cmd == "show" then
			if not isMe(words[1]) then return end
			if Builtin.setMenuVisible then Builtin.setMenuVisible(cmd == "show") end
			card(msg.id, COLORS.help, LocalPlayer.Name, "KatHub menu " .. (if cmd == "show" then "shown" else "hidden") .. " - it keeps running either way.")
		elseif cmd == "rejoin" then
			local arg = words[1]
			if not arg or arg == "all" or string.sub(me, 1, #arg) ~= arg then return end
			card(msg.id, COLORS.warn, LocalPlayer.Name, "Closing this Roblox window - Account Manager will relaunch it.")
			task.wait(2)
			pcall(function() game:Shutdown() end)
		end
	end
	local INBOX = "DagonHub/bot_inbox.json"
	local function readInbox(): { any }
		local ok, data = pcall(function() return Http:JSONDecode(env.readfile(INBOX)) end)
		return if ok and type(data) == "table" then data else {}
	end
	local function addToInbox(m: any)
		if type(m) ~= "table" or type(m.id) ~= "string" or type(m.content) ~= "string" then return end
		if type(m.author) == "table" and m.author.bot then return end -- our own replies
		if string.sub(m.content, 1, 1) ~= "!" then return end
		local box = readInbox()
		for _, x in box do if x.id == m.id then return end end
		table.insert(box, { id = m.id, content = m.content,
			author = { id = type(m.author) == "table" and tostring(m.author.id) or "", bot = type(m.author) == "table" and m.author.bot == true } })
		while #box > 30 do table.remove(box, 1) end
		pcall(function() env.writefile(INBOX, Http:JSONEncode(box)) end)
	end
	local function leaderNow(): boolean return myAccountsHere()[1] == string.lower(LocalPlayer.Name) end
	local WS = env.WebSocket or (type(env.syn) == "table" and env.syn.websocket) or nil
	local gw = { socket = nil :: any, seq = nil :: any, connected = false, beat = 0, lastAck = true }
	local function gwClose()
		if gw.socket then pcall(function() gw.socket:Close() end) end
		gw.socket, gw.connected = nil, false
	end
	local function gwConnect()
		if not (WS and type(WS.connect) == "function") or cfg.token == "" then return end
		local ok, sock = pcall(WS.connect, "wss://gateway.discord.gg/?v=10&encoding=json")
		if not ok or not sock then return end
		gw.socket, gw.connected, gw.lastAck = sock, false, true
		local function send(t: any) pcall(function() sock:Send(Http:JSONEncode(t)) end) end
		sock.OnMessage:Connect(function(raw)
			local okJ, p = pcall(function() return Http:JSONDecode(raw) end)
			if not okJ or type(p) ~= "table" then return end
			if p.s ~= nil then gw.seq = p.s end
			if p.op == 10 then
				local interval = (tonumber(p.d and p.d.heartbeat_interval) or 41250) / 1000
				gw.beat += 1
				local myBeat = gw.beat
				task.spawn(function()
					while gw.socket == sock and gw.beat == myBeat and State.alive ~= false do
						task.wait(interval)
						if gw.socket ~= sock then break end
						if not gw.lastAck then gwClose() break end
						gw.lastAck = false
						send({ op = 1, d = gw.seq })
					end
				end)
				send({ op = 2, d = { token = cfg.token, intents = 33280,
					properties = { os = "windows", browser = "kathub", device = "kathub" } } })
			elseif p.op == 11 then
				gw.lastAck = true
			elseif p.op == 1 then
				send({ op = 1, d = gw.seq })
			elseif p.op == 7 or p.op == 9 then
				gwClose()
			elseif p.op == 0 then
				if p.t == "READY" then
					gw.connected = true
					print("[DagonHub][Bot] Live Discord connection - commands are instant")
				elseif p.t == "MESSAGE_CREATE" and type(p.d) == "table" and tostring(p.d.channel_id) == cfg.channel then
					addToInbox(p.d)
				end
			end
		end)
		pcall(function()
			sock.OnClose:Connect(function()
				if gw.socket == sock then gw.socket, gw.connected = nil, false end
			end)
		end)
	end
	task.spawn(function()
		local lastId: string? = nil
		local nextGateway = 0
		task.wait(3)
		while State.alive ~= false do
			if cfg.token == "" then cfg.token = readF("DagonHub/bot_token.txt", "") end
			local leader = cfg.on and cfg.token ~= "" and cfg.channel ~= "" and leaderNow()
			if not leader then
				if gw.socket then gwClose() end
				lastId = nil
				task.wait(2)
			else
				if not gw.socket and os.clock() >= nextGateway then
					nextGateway = os.clock() + 30
					gwConnect()
				end
				if gw.connected then
					task.wait(1)
				else
					local path = "/channels/" .. cfg.channel .. "/messages?limit=" .. (if lastId then "20&after=" .. lastId else "1")
					local code, data = api("GET", path)
					if code == 200 and type(data) == "table" then
						local batch = {}
						for _, m in data do
							if type(m) == "table" and type(m.id) == "string" then table.insert(batch, m) end
						end
						table.sort(batch, function(x, y) return newer(y.id, x.id) end)
						for _, m in batch do
							if lastId then addToInbox(m) end
							if not lastId or newer(m.id, lastId) then lastId = m.id end
						end
						lastId = lastId or "0"
					elseif code == 429 and type(data) == "table" then
						task.wait(tonumber(data.retry_after) or 5)
					elseif code == 401 or code == 403 then
						warn("[DagonHub][Bot] Discord said " .. tostring(code) .. " - check the bot token, Message Content Intent and channel permissions")
						task.wait(60)
					end
					task.wait(1.5)
				end
			end
		end
		gwClose()
	end)
	task.spawn(function()
		local seen: string? = nil
		for _, m in readInbox() do
			if not seen or newer(m.id, seen) then seen = m.id end
		end
		seen = seen or "0"
		while State.alive ~= false do
			task.wait(0.4)
			if cfg.on then
				for _, m in readInbox() do
					if newer(m.id, seen :: string) then
						seen = m.id
						task.spawn(handle, m)
					end
				end
			end
		end
	end)
	track(screenGui.Destroying:Connect(gwClose))
	content = configPage
	sectionHeader("Discord commands")
	local function box(placeholder: string, value: string, hint: string, onSave: (string) -> ())
		local row = create("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = Theme.Row,
			LayoutOrder = nextOrder(),
			Parent = content,
		}, { corner(4) })
		local tb = create("TextBox", {
			Text = value,
			PlaceholderText = placeholder,
			PlaceholderColor3 = Theme.Dim,
			Font = FONT,
			TextSize = 11,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ClearTextOnFocus = false,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Parent = row,
		}) :: TextBox
		withHint(tb, hint)
		track(tb.FocusLost:Connect(function()
			local v = string.gsub(tb.Text, "%s", "")
			onSave(v)
		end))
		return tb
	end
	local tokenBox: TextBox
	tokenBox = box("bot token", "", "Discord Developer Portal > your app > Bot > Reset Token. Saved on this PC only", function(v)
		if v ~= "" then
			cfg.token = v
			writeF("DagonHub/bot_token.txt", v)
			print("[DagonHub][Bot] Bot token saved (" .. #v .. " characters)")
			setStatus("Bot token saved")
		end
		tokenBox.Text = "" -- never leave the token on screen
		tokenBox.PlaceholderText = if cfg.token ~= "" then "bot token saved (paste to replace)" else "paste bot token"
	end)
	tokenBox.PlaceholderText = if cfg.token ~= "" then "bot token saved (paste to replace)" else "paste bot token"
	local channelBox: TextBox
	channelBox = box("channel id", cfg.channel, "Right-click the channel > Copy Channel ID (Developer Mode on)", function(v)
		cfg.channel = v
		channelBox.Text = v
		writeF("DagonHub/bot_channel.txt", v)
	end)
	createToggle("Discord commands", "Answer !tickets / !tickets <name> / !online in that channel", true, function(on)
		cfg.on = on
	end)
	createToggle("Scheduled refresh", "Closes this game every few hours (default 10, staggered per account, never mid-fight) so Account Manager restarts it before Roblox gets slow or crashes", true, function(on)
		if Builtin.setRefreshOn then Builtin.setRefreshOn(on) end
	end)
	createToggle("Send alerts through the bot", "Ticket / Castle / Dagon / raid messages are posted by your bot in that channel instead of the webhook", true, function(on)
		cfg.alerts = on
	end)
end
buildWebhook()
Builtin.buildDiscordBot()
Builtin.buildWeatherHunter()
buildConfigTab()
selectTab(1)
local scanning = false
track(scanButton.MouseButton1Click:Connect(function()
	if scanning then return end
	scanning = true
	setStatus("Scanning...")
	local function p(...) print("[DagonHub]", ...) end
	local function path(obj: Instance?) return obj and obj:GetFullName() or "NOT FOUND" end
	p("================ SCAN ================")
	p("Click method:", clickMethodName())
	p("StreamingEnabled:", workspace.StreamingEnabled)
	local compass = findCompass(true)
	p("Compass on screen:", path(compass))
	p("Boss panel on screen:", path(findBossPanel(true)))
	for _, info in { { "Fishing Auto (next to Roll)", findFishAuto(true) }, { "Boss panel AUTO", findBossAuto(true) } } :: { any } do
		local btn = info[2]
		p(info[1] .. ":", path(btn))
		if btn then
			p("  clicks:", getClickable(btn):GetFullName(), " shows:", tostring(readToggleState(btn)))
		end
	end
	p("Worlds open button:", path(findWorldsOpenButton()))
	local worldsGui = PlayerGui:FindFirstChild(WORLDS_GUI_NAME)
	p(WORLDS_GUI_NAME .. ":", path(worldsGui))
	if worldsGui then
		local tp = findButtonNear(worldsGui, LOBBY_WORLD_NAME, WORLD_TELEPORT_BUTTON)
		p(("  %q card -> %q button:"):format(LOBBY_WORLD_NAME, WORLD_TELEPORT_BUTTON),
			tp and getClickable(tp):GetFullName() or "NOT FOUND")
	end
	local rods = collectRods()
	p(("Owned rods found: %d (shop items are skipped)"):format(#rods))
	for _, rod in rods do
		p("  " .. describeRod(rod), rod.tool and "[Tool]" or (rod.label and ("[GUI " .. rod.label:GetFullName() .. "]") or ""))
	end
	local best = pickBestRod(rods)
	p("Best owned rod:", best and best.name or "NONE", " | a rod is out now:", tostring(anyRodEquipped()))
	local rodTool = findEquippedRod()
	if rodTool then
		p("  AutoFish remote inside rod:", path(findRemoteIn(rodTool, "AutoFish")))
	end
	local zone = findZone(true)
	p("Island folder:", path(zone))
	if zone then
		local island = findIslandPart(zone)
		p("Island part:", path(island), island and ("at " .. tostring(island.Position)) or "(not loaded yet)")
		local approx = zoneApproxPosition(zone)
		p("Zone approx position:", approx and tostring(approx) or "unknown")
	end
	p("---- on-screen buttons ----")
	local own = PlayerGui:FindFirstChild(GUI_NAME)
	local count = 0
	for _, obj in PlayerGui:GetDescendants() do
		if obj:IsA("GuiObject") and not (own and obj:IsDescendantOf(own)) and isOnScreen(obj) then
			local text = getText(obj)
			local buttonish = obj:IsA("GuiButton") or obj:FindFirstAncestorWhichIsA("GuiButton") ~= nil
			if text and text ~= "" and (buttonish or isAutoToggle(obj)
				or string.find(normalize(text), "COMPASS", 1, true)) then
				count += 1
				if count > 120 then
					p("  ...more not shown")
					break
				end
				local extra = isAutoToggle(obj) and (" (Auto type: " .. tostring(classifyAuto(obj)) .. ")") or ""
				p(("  %q -> %s%s"):format(text, obj:GetFullName(), extra))
			end
		end
	end
	for _, pos in findPositionHints() do
		p(("Position hint: Vector3.new(%d, %d, %d)"):format(math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)))
	end
	p("======================================")
	setStatus("Scan done - see F9 console")
	scanning = false
end))
local stats = { islands = 0, dagons = 0 }
local lastPhase = State.phase
task.spawn(function()
	while State.alive and screenGui.Parent do
		local phase = State.phase
		if phase ~= lastPhase then
			if phase == "Fishing" and lastPhase ~= "Fighting" then
				stats.islands += 1
			elseif phase == "Fighting" and not State.raidActive then
				stats.dagons += 1
				if Builtin.onDagonFought then pcall(Builtin.onDagonFought) end
			end
			lastPhase = phase
		end
		tween(statusDot, 0.25, { BackgroundColor3 = PHASE_COLORS[phase] or Theme.Dim })
		if State.farmStartedAt then
			local elapsed = math.floor(os.clock() - State.farmStartedAt)
			local h, m, s = math.floor(elapsed / 3600), math.floor(elapsed / 60) % 60, elapsed % 60
			uptimeValue.Text = h > 0 and ("%d:%02d:%02d"):format(h, m, s) or ("%02d:%02d"):format(m, s)
		else
			uptimeValue.Text = "--:--"
		end
		islandsValue.Text = tostring(stats.islands)
		dagonsValue.Text = tostring(stats.dagons)
		afkValue.Text = tostring(State.afkSaves)
		task.wait(0.25)
	end
end)
local dragging = false
local dragStart: Vector3
local startPos: UDim2
track(header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = window.Position
	end
end))
track(UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	if dragging then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	elseif sliding then
		slideTo(input.Position.X)
	end
end))
track(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		sliding = false
	end
end))
local minimized = false
track(minimizeButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	minimizeButton.Text = minimized and "+" or "-"
	tween(window, 0.2, { Size = UDim2.fromOffset(WINDOW_W, minimized and (HEADER_H + STATUS_H) or WINDOW_H) })
end))
track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == TOGGLE_MENU_KEY then
		window.Visible = not window.Visible
	end
end))
Builtin.setMenuVisible = function(on: boolean)
	window.Visible = on
end
Builtin.menuVisible = function(): boolean
	return window.Visible
end
function closeAnimation()
	restoreGraphics()
	tween(windowScale, 0.12, { Scale = 0.95 })
	task.wait(0.12)
	screenGui:Destroy()
end
do
	local card = create("Frame", {
		Name = "Loading",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(260, 92),
		BackgroundColor3 = Theme.Bg,
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = screenGui,
	}, { corner(6), stroke(Theme.Line, 1, 1) }) :: Frame
	local cardStroke = card:FindFirstChildOfClass("UIStroke") :: UIStroke
	local title = text({
		Text = "KATHUB",
		Font = FONT_BOLD,
		TextSize = 12,
		TextTransparency = 1,
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 16),
		ZIndex = 51,
		Parent = card,
	})
	local stepLabel = text({
		Text = "Starting...",
		TextSize = 11,
		TextColor3 = Theme.Sub,
		TextTransparency = 1,
		Position = UDim2.fromOffset(14, 28),
		Size = UDim2.new(1, -28, 0, 14),
		ZIndex = 51,
		Parent = card,
	})
	local barBg = create("Frame", {
		Position = UDim2.fromOffset(14, 50),
		Size = UDim2.new(1, -28, 0, 2),
		BackgroundColor3 = Theme.Line,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 51,
		Parent = card,
	}) :: Frame
	local barFill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 52,
		Parent = barBg,
	}) :: Frame
	local logLabel = text({
		Text = "",
		Font = FONT_MONO,
		TextSize = 10,
		TextColor3 = Theme.Dim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextTransparency = 1,
		Position = UDim2.fromOffset(14, 60),
		Size = UDim2.new(1, -28, 0, 22),
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		ZIndex = 51,
		Parent = card,
	})
	tween(card, 0.25, { BackgroundTransparency = 0 })
	tween(cardStroke, 0.25, { Transparency = 0 })
	tween(barBg, 0.25, { BackgroundTransparency = 0 })
	for _, l in { title, stepLabel, logLabel } do tween(l, 0.25, { TextTransparency = 0 }) end
	local steps: { { any } } = {
		{ "Checking executor", function()
			return clickMethodName() ~= "NONE", "clicks: " .. clickMethodName()
		end },
		{ "Waiting for character", function()
			local deadline = os.clock() + 8
			while not getRoot() and os.clock() < deadline do task.wait(0.2) end
			return getRoot() ~= nil, getRoot() and "character ready" or "character not loaded"
		end },
		{ "Looking for " .. ISLAND_FOLDER_NAME, function()
			local zone = findZone(true)
			return true, zone and "island zone found" or "island not up - will wait"
		end },
		{ "Finding Worlds menu", function()
			local b = findWorldsOpenButton()
			return b ~= nil, b and "worlds menu found" or "worlds menu not found"
		end },
		{ "Checking rods", function()
			local ok, msg = getRodSummary()
			return ok, string.lower(msg)
		end },
		{ "Starting anti-AFK", function()
			return antiAfkMethod() ~= "NONE", "anti-afk: " .. antiAfkMethod()
		end },
	}
	local warnings = 0
	for i, step in steps do
		stepLabel.Text = step[1]
		local okCall, good, message = pcall(step[2])
		if not okCall then
			good, message = false, step[1] .. " failed: " .. tostring(good)
		end
		if good ~= true then warnings += 1 end
		logLabel.Text = (good == true and "ok  " or "!   ") .. tostring(message)
		logLabel.TextColor3 = good == true and Theme.Dim or Theme.Warn
		print("[DagonHub] " .. (good == true and "OK  " or "WARN ") .. tostring(message))
		tween(barFill, 0.2, { Size = UDim2.fromScale(i / #steps, 1) })
		task.wait(0.15)
	end
	stepLabel.Text = warnings == 0 and "Ready" or ("Ready - %d warning%s (see F9)"):format(warnings, warnings == 1 and "" or "s")
	task.wait(0.4)
	tween(card, 0.2, { BackgroundTransparency = 1 })
	tween(cardStroke, 0.2, { Transparency = 1 })
	tween(barBg, 0.2, { BackgroundTransparency = 1 })
	tween(barFill, 0.2, { BackgroundTransparency = 1 })
	for _, l in { title, stepLabel, logLabel } do tween(l, 0.2, { TextTransparency = 1 }) end
	task.wait(0.2)
	card:Destroy()
	window.Visible = true
	windowScale.Scale = 0.96
	tween(windowScale, 0.2, { Scale = 1 })
	task.defer(applyAutoload)
end
end
buildUI()
local function isInWater(): boolean
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return false end
	return humanoid:GetState() == Enum.HumanoidStateType.Swimming
		or humanoid.FloorMaterial == Enum.Material.Water
end
do
	local env = getfenv() :: any
	local SPOT_PATH = "DagonHub/lobby_spot.txt"
	local lastSaved: Vector3? = nil
	Builtin.saveLobbySpot = function(cf: CFrame)
		State.lobbySpot = cf
		if lastSaved and (lastSaved - cf.Position).Magnitude < 5 then return end
		lastSaved = cf.Position
		if type(env.writefile) == "function" then
			pcall(env.writefile, SPOT_PATH, table.concat({ cf:GetComponents() }, ","))
		end
	end
	local SPAWN_PATH = "DagonHub/lobby_spawn.txt"
	local function readCf(path: string): CFrame?
		if type(env.readfile) ~= "function" or type(env.isfile) ~= "function" then return nil end
		local ok, cf = pcall(function()
			if not env.isfile(path) then return nil end
			local nums = {}
			for n in string.gmatch(env.readfile(path), "[^,]+") do table.insert(nums, tonumber(n)) end
			return #nums == 12 and CFrame.new(table.unpack(nums)) or nil
		end)
		return ok and cf or nil
	end
	State.lobbySpawn = readCf(SPAWN_PATH)
	if State.lobbySpawn then
		print("[DagonHub] Loaded lobby spawn " .. tostring((State.lobbySpawn :: CFrame).Position))
	end
	Builtin.lobbyTarget = function(): CFrame?
		return LOBBY_CFRAME or State.lobbySpawn or State.lobbySpot
	end
	Builtin.learnLobbySpawn = function(): boolean
		local root = getRoot()
		if not root then return false end
		local button = findLobbyTeleportButton()
		if not button then
			local openButton = findWorldsOpenButton()
			if openButton then
				clickAnywhere(openButton)
				local until_ = os.clock() + 6
				repeat
					task.wait(0.5)
					button = findLobbyTeleportButton()
				until button or os.clock() > until_
			end
		end
		if not button then
			warn("[DagonHub] Can't learn the lobby spawn: Lobby Teleport button not found.")
			return false
		end
		local before = root.Position
		print("[DagonHub] Learning lobby spawn via " .. getClickable(button):GetFullName())
		clickAnywhere(button)
		local deadline = os.clock() + 8
		repeat
			task.wait(0.25)
			root = getRoot()
		until (root and (root.Position - before).Magnitude > 30) or os.clock() > deadline
		task.wait(1.5)
		root = getRoot()
		if not root then return false end
		root.Anchored = false
		State.lobbySpawn = root.CFrame
		if type(env.writefile) == "function" then
			pcall(env.writefile, SPAWN_PATH, table.concat({ root.CFrame:GetComponents() }, ","))
		end
		print("[DagonHub] Lobby spawn saved " .. tostring(root.Position))
		return true
	end
	Builtin.goToLobby = function(): boolean
		local root = getRoot()
		local target = LOBBY_CFRAME or State.lobbySpawn
		if root and target then
			requestStreamAround(target.Position)
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = target
			root.Anchored = false
			return true
		end
		if Builtin.learnLobbySpawn() then return true end
		if root and State.lobbySpot then
			root.CFrame = State.lobbySpot :: CFrame
			root.Anchored = false
			return true
		end
		return false
	end
	if type(env.readfile) == "function" and type(env.isfile) == "function" then
		pcall(function()
			if env.isfile(SPOT_PATH) then
				local nums = {}
				for n in string.gmatch(env.readfile(SPOT_PATH), "[^,]+") do
					table.insert(nums, tonumber(n))
				end
				if #nums == 12 then
					State.lobbySpot = CFrame.new(table.unpack(nums))
					lastSaved = (State.lobbySpot :: CFrame).Position
					print("[DagonHub] Loaded saved lobby spot " .. tostring(lastSaved))
				end
			end
		end)
	end
end
local function buildBoats()
local sitInDriverSeat: (Model) -> boolean
State.travelByBoat = false
local RunService = game:GetService("RunService")
local boatCache: { id: string?, name: string?, forward: number?, turnRate: number? } = {}
local boatEnv = getfenv() :: any
local DEALER_PATH = "DagonHub/boat_dealer.txt"
local function remotesFolder(): Instance?
	return ReplicatedStorage:FindFirstChild("Remotes")
end
local function boatData(): { [string]: any }?
	local modules = ReplicatedStorage:FindFirstChild("ModuleScripts")
	local fishingData = modules and modules:FindFirstChild("FishingData")
	if not fishingData then return nil end
	local ok, data = pcall(require, fishingData)
	if ok and type(data) == "table" and type(data.BoatsById) == "table" then
		return data.BoatsById
	end
	return nil
end
local function myBoat(): Model?
	local folder = workspace:FindFirstChild("FishingBoats")
	if not folder then return nil end
	for _, b in folder:GetChildren() do
		if b:IsA("Model") and b:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
			return b
		end
	end
	return nil
end
local boatFailures: { number } = {}
State.boatPausedUntil = 0
local function noteBoatFailure(why: string)
	table.insert(boatFailures, os.clock())
	while #boatFailures > 0 and os.clock() - boatFailures[1] > 120 do
		table.remove(boatFailures, 1)
	end
	warn("[DagonHub][Boat] " .. why)
	if #boatFailures >= 2 then
		State.boatPausedUntil = os.clock() + 600
		table.clear(boatFailures)
		warn("[DagonHub][Boat] Boat keeps failing - Boat mode paused for 10 minutes (teleporting instead)")
	end
end
do
	local folder = workspace:FindFirstChild("FishingBoats")
	if folder then
		local lastSeen: { [Instance]: Vector3 } = {}
		task.spawn(function()
			while State.alive ~= false and folder.Parent do
				for _, b in folder:GetChildren() do
					local owner = b:GetAttribute("OwnerUserId")
					if b:IsA("Model") and owner and owner ~= LocalPlayer.UserId then
						local pos = b:GetPivot().Position
						local old = lastSeen[b]
						if not old or (old - pos).Magnitude > 60 then
							lastSeen[b] = pos
							local plr = Players:GetPlayerByUserId(owner)
							print(("[DagonHub][Boat] %s's boat (%s) is at %d, %d, %d")
								:format(plr and plr.Name or tostring(owner), b.Name,
									math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)))
						end
					end
				end
				task.wait(5)
			end
		end)
	end
	if folder then
		track(folder.ChildRemoved:Connect(function(b)
			if b:GetAttribute("OwnerUserId") == LocalPlayer.UserId and State.travelByBoat then
				noteBoatFailure("Your boat was removed by the game (" .. b.Name .. ")")
			end
		end))
	end
end
local loggedState = false
local function ownedBoats(): { [string]: boolean }
	local owned: { [string]: boolean } = {}
	local current = myBoat()
	if current and current:GetAttribute("BoatId") then
		owned[current:GetAttribute("BoatId")] = true
	end
	local remote = remotesFolder() and (remotesFolder() :: Instance):FindFirstChild("FishingGetState")
	if remote and remote:IsA("RemoteFunction") then
		local ok, state = pcall(function() return remote:InvokeServer() end)
		if ok and type(state) == "table" then
			if not loggedState then
				loggedState = true
				local keys = {}
				for k, v in state do
					table.insert(keys, tostring(k) .. (type(v) == "table" and "{}" or ("=" .. tostring(v))))
					if #keys > 40 then break end
				end
				print("[DagonHub][Boat] Fishing state keys: " .. table.concat(keys, ", "))
			end
			local function walk(t: any, path: string, depth: number)
				for k, v in t do
					local key = string.lower(tostring(k))
					local here = path .. "." .. key
					local ownershipy = string.find(here, "own", 1, true) or string.find(here, "boats", 1, true)
						or string.find(here, "unlock", 1, true)
					if ownershipy then
						if type(k) == "string" and string.match(k, "^boat_%d+$") and v then owned[k] = true end
						if type(v) == "string" and string.match(v, "^boat_%d+$") then owned[v] = true end
					end
					if type(v) == "table" and depth < 4 then walk(v, here, depth + 1) end
				end
			end
			walk(state, "", 0)
		end
	end
	return owned
end
local function pickFastestBoat(): (string?, any)
	local data = boatData()
	if not data then return nil, nil end
	local owned = ownedBoats()
	local bestId, best = nil, nil
	for id, info in data do
		if owned[id] and type(info) == "table" and type(info.forward) == "number" then
			if not best or info.forward > best.forward then
				bestId, best = id, info
			end
		end
	end
	return bestId, best
end
local function rememberDealer()
	local npcs = workspace:FindFirstChild("NPCs")
	local dealer = npcs and npcs:FindFirstChild("BoatDealerNPC")
	local hrp = dealer and dealer:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") and type(boatEnv.writefile) == "function" then
		local p = hrp.Position
		pcall(boatEnv.writefile, DEALER_PATH, ("%d,%d,%d"):format(math.floor(p.X), math.floor(p.Y), math.floor(p.Z)))
		return p
	end
	if type(boatEnv.readfile) == "function" and type(boatEnv.isfile) == "function" then
		local ok, p = pcall(function()
			if not boatEnv.isfile(DEALER_PATH) then return nil end
			local x, y, z = string.match(boatEnv.readfile(DEALER_PATH), "(%-?%d+),(%-?%d+),(%-?%d+)")
			return x and Vector3.new(tonumber(x), tonumber(y), tonumber(z)) or nil
		end)
		if ok then return p end
	end
	return nil
end
local function seatedIn(boat: Model): boolean
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.SeatPart ~= nil and humanoid.SeatPart:IsDescendantOf(boat)
end
local lastLaunch = -math.huge
local function launchBoat(): (Model?, any)
	local id, info = pickFastestBoat()
	if not id then
		warn("[DagonHub][Boat] Couldn't work out which boats you own")
		return nil, nil
	end
	if boatCache.id ~= id then
		boatCache.id, boatCache.name = id, info.name
		print(("[DagonHub][Boat] Fastest owned boat: %s (%s studs/s)"):format(tostring(info.name), tostring(info.forward)))
	end
	local remote = remotesFolder() and (remotesFolder() :: Instance):FindFirstChild("FishingShop")
	if not (remote and remote:IsA("RemoteFunction")) then
		warn("[DagonHub][Boat] FishingShop remote not found")
		return nil, nil
	end
	local function tryLaunch(): Model?
		local wait = 5.5 - (os.clock() - lastLaunch) -- the game's 5 s launch cooldown
		if wait > 0 then task.wait(wait) end
		lastLaunch = os.clock()
		pcall(function() remote:InvokeServer("SpawnBoat", id) end)
		local deadline = os.clock() + 6
		repeat
			task.wait(0.25)
			local b = myBoat()
			if b and b:GetAttribute("BoatId") == id and b:GetAttribute("BoatMoored") ~= true then
				return b
			end
		until os.clock() > deadline
		return nil
	end
	local boat: Model? = nil
	local existing = myBoat()
	if existing and existing:GetAttribute("BoatId") == id and existing:GetAttribute("BoatMoored") ~= true then
		boat = existing
	else
		boat = tryLaunch()
	end
	if not boat then
		local dealerPos = rememberDealer()
		local root = getRoot()
		if dealerPos and root then
			print("[DagonHub][Boat] Launching from the Boat Dealer")
			requestStreamAround(dealerPos)
			root.CFrame = CFrame.new(dealerPos + Vector3.new(0, 3, 6))
			task.wait(1)
			boat = tryLaunch()
		end
	end
	if not boat then
		warn("[DagonHub][Boat] Launch failed")
		return nil, nil
	end
	local launched = boat :: Model
	local deadline = os.clock() + 4
	while not seatedIn(launched) and os.clock() < deadline do task.wait(0.2) end
	if not seatedIn(launched) then
		local seat = launched:FindFirstChildWhichIsA("VehicleSeat", true)
		local root = getRoot()
		if seat and root then
			root.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
			local until_ = os.clock() + 3
			while not seatedIn(launched) and os.clock() < until_ do task.wait(0.2) end
		end
	end
	if not sitInDriverSeat(launched) then
		warn("[DagonHub][Boat] Couldn't get into the driver seat")
		return nil, nil
	end
	return launched, info
end
local function sailTo(boat: Model, info: any, target: Vector3): boolean
	local hull = boat.PrimaryPart or boat:FindFirstChild("Root")
	local seat = boat:FindFirstChildWhichIsA("VehicleSeat", true)
	if not (hull and hull:IsA("BasePart")) or not seat then return false end
	local speed = tonumber(info.forward) or 60
	local turnRate = math.rad(tonumber(info.turnRate) or 45)
	local length = tonumber(boat:GetAttribute("Length")) or 30
	local arriveRadius = length / 2 + CFG.BOAT_ARRIVE_EXTRA
	local seatOffset = (hull :: BasePart).CFrame:ToObjectSpace((seat :: BasePart).CFrame).Rotation
	local best = math.huge
	local lastProgress = os.clock()
	local current = 0
	while State.alive and boat.Parent and seatedIn(boat) do
		local dt = RunService.Heartbeat:Wait()
		local h = hull :: BasePart
		local pos = h.Position
		local flat = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
		local dist = flat.Magnitude
		if dist < arriveRadius then
			h.AssemblyLinearVelocity = Vector3.new(0, h.AssemblyLinearVelocity.Y, 0)
			return true
		end
		if dist < best - 5 then
			best = dist
			lastProgress = os.clock()
		elseif os.clock() - lastProgress > 8 then
			warn("[DagonHub][Boat] Stuck while sailing")
			return false
		end
		local bow = (h.CFrame * seatOffset).LookVector
		local bowFlat = Vector3.new(bow.X, 0, bow.Z)
		if bowFlat.Magnitude < 1e-3 then bowFlat = flat end
		local fromYaw = math.atan2(-bowFlat.X, -bowFlat.Z)
		local toYaw = math.atan2(-flat.X, -flat.Z)
		local diff = (toYaw - fromYaw + math.pi) % (2 * math.pi) - math.pi
		local step = math.clamp(diff, -turnRate * dt, turnRate * dt)
		h.CFrame = CFrame.new(pos) * CFrame.Angles(0, step, 0) * h.CFrame.Rotation
		local accel = tonumber(info.acceleration) or 20
		local target = speed * (1 - math.min(math.abs(diff) / math.pi, 0.6))
		current = math.min(target, current + accel * dt)
		local newBow = (h.CFrame * seatOffset).LookVector
		local dir = Vector3.new(newBow.X, 0, newBow.Z).Unit
		h.AssemblyLinearVelocity = Vector3.new(dir.X * current, h.AssemblyLinearVelocity.Y, dir.Z * current)
	end
	return false
end
local function hopOff()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
		humanoid.Jump = true
	end
	task.wait(0.3)
end
local function driverSeatOf(boat: Model): BasePart?
	local seat = boat:FindFirstChild("DriverSeat", true) or boat:FindFirstChildWhichIsA("VehicleSeat", true)
	return seat and seat:IsA("BasePart") and seat or nil
end
local function myHumanoid(): Humanoid?
	local character = LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end
local function inDriverSeat(boat: Model): boolean
	local humanoid = myHumanoid()
	local seat = driverSeatOf(boat)
	return humanoid ~= nil and seat ~= nil and humanoid.SeatPart == seat
end
function sitInDriverSeat(boat: Model): boolean
	if inDriverSeat(boat) then return true end
	local seat = driverSeatOf(boat)
	local humanoid = myHumanoid()
	if not seat or not humanoid then return false end
	if humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(0.25)
	end
	for _ = 1, 3 do
		pcall(function() (seat :: any):Sit(humanoid) end)
		task.wait(0.2)
		if inDriverSeat(boat) then return true end
		local root = getRoot()
		if root then
			root.CFrame = (seat :: BasePart).CFrame * CFrame.new(0, 2.5, 0)
		end
		local until_ = os.clock() + 1.5
		while not inDriverSeat(boat) and os.clock() < until_ do task.wait(0.1) end
		if inDriverSeat(boat) then return true end
	end
	return false
end
local function boatHull(boat: Model): BasePart?
	local hull = boat.PrimaryPart or boat:FindFirstChild("Root")
	return hull and hull:IsA("BasePart") and hull or nil
end
local function hopTo(boat: Model, target: Vector3, opts: any?): boolean
	if not sitInDriverSeat(boat) then
		warn("[DagonHub][Boat] Not in the driver seat - not moving the boat")
		return false
	end
	local hull = boatHull(boat)
	if hull and not hull.Anchored and not State.boatFloatY then
		local y = boat:GetPivot().Position.Y
		if y > CFG.WATER_LEVEL - 10 and y < CFG.WATER_LEVEL + 20 then
			State.boatFloatY = y
			print(("[DagonHub][Boat] Learned float height: %.1f"):format(y))
		end
	end
	if hull then hull.Anchored = false end
	local env_ = getfenv() :: any
	if hull and type(env_.isnetworkowner) == "function" then
		local okOwn, own = pcall(env_.isnetworkowner, hull)
		if okOwn and not State.loggedBoatOwner then
			State.loggedBoatOwner = true
			print("[DagonHub][Boat] You own the boat's physics: " .. tostring(own)
				.. (if own then "" else " (moves may NOT show for the server)"))
		end
	end
	local function still()
		for _, part in boat:GetDescendants() do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end
	local function floatY(): number
		if State.boatFloatY then return State.boatFloatY end
		local lowest = math.huge
		for _, part in boat:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 0.6 and not part:IsA("Seat") and not part:IsA("VehicleSeat") then
				local cf = part.CFrame
				local half = math.abs(cf.RightVector.Y) * part.Size.X / 2
					+ math.abs(cf.UpVector.Y) * part.Size.Y / 2
					+ math.abs(cf.LookVector.Y) * part.Size.Z / 2
				lowest = math.min(lowest, part.Position.Y - half)
			end
		end
		if lowest == math.huge then return boat:GetPivot().Position.Y end
		return CFG.WATER_LEVEL + (boat:GetPivot().Position.Y - lowest) - 2.5
	end
	if State.boatGhosted then
		for part, was in State.boatGhosted do
			if part.Parent then part.CanCollide = was end
		end
		State.boatGhosted = nil
	end
	local seat = driverSeatOf(boat) :: BasePart
	local pivot = boat:GetPivot()
	local seatOffset = pivot:ToObjectSpace(seat.CFrame).Rotation
	local start = pivot.Position
	local flatTarget = Vector3.new(target.X, start.Y, target.Z)
	local travel = flatTarget - start
	local rotation = pivot.Rotation
	local zone = findZone()
	local islandPart = zone and findIslandPart(zone)
	local nearIsland = islandPart ~= nil and (Vector3.new(islandPart.Position.X, 0, islandPart.Position.Z)
		- Vector3.new(target.X, 0, target.Z)).Magnitude < 250
	local wantSink = CFG.BOAT_SINK_INTO_ISLAND
	if opts and opts.sink ~= nil then wantSink = opts.sink end
	local sink = wantSink and nearIsland
	if sink then
		opts = opts or {}
		opts.seatAt = true
		if not opts.faceToward and Builtin.dagonPosition then
			opts.faceToward = Builtin.dagonPosition()
		end
	end
	local faceDir = travel
	if opts and opts.faceToward then
		faceDir = (opts.faceToward :: Vector3) - target
	end
	if Vector3.new(faceDir.X, 0, faceDir.Z).Magnitude > 1 then
		local bowWanted = CFrame.lookAt(Vector3.zero, Vector3.new(faceDir.X, 0, faceDir.Z))
		rotation = bowWanted * seatOffset:Inverse()
	end
	if opts and opts.seatAt then
		local seatLocal = pivot:ToObjectSpace(seat.CFrame).Position
		local seatWorld = rotation:VectorToWorldSpace(seatLocal)
		target = target - Vector3.new(seatWorld.X, 0, seatWorld.Z)
		flatTarget = Vector3.new(target.X, start.Y, target.Z)
		travel = flatTarget - start
	end
	local waterY = floatY()
	requestStreamAround(target)
	local steps = math.max(1, math.ceil(travel.Magnitude / CFG.BOAT_HOP_DISTANCE))
	for i = 1, steps do
		if not boat.Parent then return false end
		if not inDriverSeat(boat) and not sitInDriverSeat(boat) then
			warn("[DagonHub][Boat] Lost the driver seat mid-trip")
			return false
		end
		local p = start:Lerp(flatTarget, i / steps)
		boat:PivotTo(CFrame.new(p.X, waterY, p.Z) * rotation)
		still()
		task.wait(CFG.BOAT_HOP_DELAY)
	end
	local params = RaycastParams.new()
	if nearIsland then
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { islandPart }
	else
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { boat, LocalPlayer.Character :: Instance }
		params.IgnoreWater = true
	end
	local hit = workspace:Raycast(Vector3.new(target.X, target.Y + 300, target.Z), Vector3.new(0, -600, 0), params)
	if hit and hit.Instance ~= workspace.Terrain then
		local lowest = math.huge
		for _, part in boat:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 0.6 and not part:IsA("Seat") and not part:IsA("VehicleSeat") then
				local cf = part.CFrame
				local half = math.abs(cf.RightVector.Y) * part.Size.X / 2
					+ math.abs(cf.UpVector.Y) * part.Size.Y / 2
					+ math.abs(cf.LookVector.Y) * part.Size.Z / 2
				lowest = math.min(lowest, part.Position.Y - half)
			end
		end
		if lowest == math.huge then
			local bbCf, bbSize = boat:GetBoundingBox()
			lowest = bbCf.Position.Y - bbSize.Y / 2
		end
		local pivotY = boat:GetPivot().Position.Y
		local bottomOffset = pivotY - lowest
		local y = hit.Position.Y + bottomOffset + CFG.BOAT_PARK_CLEARANCE
		if sink and hit.Instance == islandPart then
			local seatOffset_ = pivotY - seat.Position.Y
			y = hit.Position.Y + seatOffset_ + CFG.BOAT_SEAT_ABOVE_SAND
		end
		local floating = CFG.BOAT_FLOAT_AT_ISLAND and not sink and hit.Instance == islandPart
		if floating then
			y = waterY
			local ghosted = {}
			for _, part in boat:GetDescendants() do
				if part:IsA("BasePart") and not part:IsA("Seat") and not part:IsA("VehicleSeat") and part.CanCollide then
					ghosted[part] = true
					part.CanCollide = false
				end
			end
			State.boatGhosted = ghosted
		end
		boat:PivotTo(CFrame.new(target.X, y, target.Z) * rotation)
		State.boatSunk = sink and hit.Instance == islandPart
		if floating then
			print(("[DagonHub][Boat] Sitting in the water at %s (normal boat height %.1f, passes through the sand)")
				:format(hit.Instance.Name, y))
		elseif sink and hit.Instance == islandPart then
			print(("[DagonHub][Boat] Sunk into %s - driver seat %.1f studs above the sand")
				:format(hit.Instance.Name, seat.Position.Y - hit.Position.Y))
		else
			print(("[DagonHub][Boat] Parked on %s (hull bottom %.1f studs from the sand, minus = sunk in)")
				:format(hit.Instance.Name, CFG.BOAT_PARK_CLEARANCE))
		end
	end
	if not (hit and hit.Instance ~= workspace.Terrain) then
		boat:PivotTo(CFrame.new(target.X, waterY, target.Z) * rotation)
		print("[DagonHub][Boat] Floating in the water")
	end
	if hull then
		for _, part in boat:GetDescendants() do
			if part:IsA("BasePart") then
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
			end
		end
		hull.Anchored = false
	end
	task.wait(0.2)
	return boat.Parent ~= nil and inDriverSeat(boat)
end
Builtin.dagonPosition = function(): Vector3?
	local dagon = workspace:FindFirstChild(DAGON_NAME, true)
	if dagon and not Players:GetPlayerFromCharacter(dagon) then
		if dagon:IsA("Model") then return dagon:GetPivot().Position end
		if dagon:IsA("BasePart") then return dagon.Position end
	end
	if Builtin.remoteIslandPos and os.clock() - (Builtin.remoteIslandPosAt or 0) < 900 then
		return Builtin.remoteIslandPos
	end
	return nil
end
Builtin.parkForFight = function(force: boolean?): boolean
	local boat = myBoat()
	if not boat or not inDriverSeat(boat) then return false end
	local landing = getIslandLandingCFrame()
	local zone = findZone()
	local islandPart = zone and findIslandPart(zone)
	if not landing or not islandPart then return false end
	local seat = driverSeatOf(boat) :: BasePart
	local flat = Vector3.new(seat.Position.X - landing.Position.X, 0, seat.Position.Z - landing.Position.Z).Magnitude
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { islandPart }
	local hit = workspace:Raycast(seat.Position + Vector3.new(0, 300, 0), Vector3.new(0, -600, 0), params)
	local height = if hit then seat.Position.Y - hit.Position.Y else math.huge
	local inPlace = hit ~= nil and flat < 12 and height < CFG.BOAT_SEAT_ABOVE_SAND + 2.5
	if not force and (inPlace or not State.boatSunkForFight) then return true end
	if os.clock() - (State.lastFightPark or 0) < 4 then return false end
	State.lastFightPark = os.clock()
	print(("[DagonHub][Boat] Putting the driver seat on the raft (was %d studs away, %s studs up)")
		:format(math.floor(flat), if hit then tostring(math.floor(height)) else "not over the island"))
	State.boatSunkForFight = true
	return hopTo(boat, landing.Position, { faceToward = Builtin.dagonPosition(), sink = false })
end
Builtin.unsinkBoat = function()
	if not State.boatSunkForFight then return end
	State.boatSunkForFight = false
	local boat = myBoat()
	local landing = getIslandLandingCFrame()
	if boat and landing and inDriverSeat(boat) then
		print("[DagonHub][Boat] Fight over - lifting the boat back onto the sand")
		hopTo(boat, landing.Position, { sink = false })
	end
end
Builtin.releaseBoat = function()
	local b = myBoat()
	local hull = b and boatHull(b)
	if hull then hull.Anchored = false end
end
Builtin.onBoat = function(): boolean
	local b = myBoat()
	return b ~= nil and inDriverSeat(b)
end
Builtin.travel = function(destination: CFrame): boolean
	local root = getRoot()
	if not root then return false end
	if State.travelByBoat and os.clock() < State.boatPausedUntil then
		setStatus("Status: Boat mode paused - teleporting")
	end
	if State.travelByBoat and os.clock() >= State.boatPausedUntil then
		local before = State.phase
		State.phase = "Sailing"
		local boat, info = nil, nil
		local current = myBoat()
		if current and (inDriverSeat(current) or sitInDriverSeat(current)) then
			boat = current
			local data = boatData()
			info = data and data[current:GetAttribute("BoatId")] or { name = current.Name, forward = 60 }
		else
			setStatus("Status: Getting into your boat...")
			boat, info = launchBoat()
		end
		local env_ = getfenv() :: any
		local hull = boat and ((boat :: Model).PrimaryPart or (boat :: Model):FindFirstChild("Root"))
		if boat and not CFG.BOAT_SAIL and hull and hull:IsA("BasePart") and type(env_.isnetworkowner) == "function" then
			local okOwn, own = pcall(env_.isnetworkowner, hull)
			if okOwn and own == false then
				warn("[DagonHub][Boat] The server controls your boat - teleporting it would only move it on YOUR screen. Boat mode turned OFF, using normal teleport.")
				if Builtin.disableBoatMode then Builtin.disableBoatMode() end
				local hum = myHumanoid()
				if hum then hum.Sit = false end
				task.wait(0.3)
				boat = nil
				setStatus("Status: Boat mode off (server controls boats) - teleporting")
				State.phase = before
			end
		end
		local ok = false
		if not State.travelByBoat then
		elseif boat then
			requestStreamAround(destination.Position)
			local far = (destination.Position - (boat :: Model):GetPivot().Position).Magnitude > CFG.BOAT_MIN_DISTANCE
			if CFG.BOAT_SAIL and far then
				setStatus(("Status: Sailing on %s"):format(tostring(info.name)))
				ok = sailTo(boat :: Model, info, destination.Position)
			else
				setStatus(("Status: Moving %s to the island"):format(tostring(info and info.name or "boat")))
				ok = hopTo(boat :: Model, destination.Position)
			end
		end
		State.phase = before
		if ok then
			setStatus(("Status: On %s"):format(tostring(info and info.name or "boat")))
			return true
		end
		if State.travelByBoat then noteBoatFailure("Boat trip failed - teleporting instead") end
	end
	local r = getRoot()
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.CFrame = destination
	end
	return true
end
end
buildBoats()
State.waitAtSea = false
State.atSea = false
local seaPlatform: Part? = nil
local function hoverAt(pos: Vector3)
	if not seaPlatform or not seaPlatform.Parent then
		local part = Instance.new("Part")
		part.Name = "DagonHubSeaPlatform"
		part.Anchored = true
		part.CanCollide = true
		part.Transparency = 1
		part.Size = Vector3.new(16, 1, 16)
		part.Parent = workspace
		seaPlatform = part
	end
	local platform = seaPlatform :: Part
	platform.CFrame = CFrame.new(pos.X, CFG.SEA_WAIT_HEIGHT - 0.5, pos.Z)
	local root = getRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = false
		root.CFrame = CFrame.new(pos.X, CFG.SEA_WAIT_HEIGHT + 3, pos.Z)
	end
	State.atSea = true
end
Builtin.removeSeaPlatform = function()
	if seaPlatform then
		seaPlatform:Destroy()
		seaPlatform = nil
	end
	State.atSea = false
end
local function leaveIsland(reason: string)
	local hoverSpot = (State.lastLanding :: CFrame?) and (State.lastLanding :: CFrame).Position
		or (getRoot() and (getRoot() :: BasePart).Position)
	State.phase = "Returning"
	setAutoFight(false)
	setAutoFish(CFG.FISH_WHILE_WAITING)
	State.awaitCompassReset = true
	State.leftIslandAt = os.clock()
	State.islandMissingSince = nil
	State.wasOnIsland = false
	State.lastLanding = nil
	landingCache, landingPart = nil, nil
	if reason ~= "Dagon finished" then
		shareIslandLive(nil) -- tell the other accounts it's gone
	end
	if State.travelByBoat then
		if not Builtin.onBoat() then
			Builtin.travel(CFrame.new(hoverSpot or Vector3.zero))
		end
		print(("[DagonHub] %s - waiting on the boat"):format(reason))
		State.phase = "Waiting"
		State.bestRodChecked = false
		setStatus("Status: Waiting on boat for next Dagon")
		return
	end
	if State.waitAtSea and hoverSpot then
		hoverAt(hoverSpot)
		print(("[DagonHub] %s - waiting above the water"):format(reason))
		State.phase = "Waiting"
		State.bestRodChecked = false
		setStatus("Status: Waiting over water for next Dagon")
		return
	end
	local root = getRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		if not (LOBBY_CFRAME or State.lobbySpawn) then
			root.Anchored = true -- spawn not learned yet: freeze so we can't drown while it's learned
		end
	end
	local arrived = false
	for attempt = 1, 3 do
		Builtin.goToLobby()
		task.wait(1.5)
		local r = getRoot()
		local target = LOBBY_CFRAME or State.lobbySpawn
		if r and target and (r.Position - target.Position).Magnitude < 60 then
			arrived = true
			break
		end
		warn(("[DagonHub] Lobby teleport didn't stick (try %d)"):format(attempt))
	end
	if not arrived then
		arrived = Builtin.learnLobbySpawn()
	end
	print(("[DagonHub] %s - %s"):format(reason, arrived and "back at lobby spawn" or "COULD NOT reach the lobby"))
	local after = getRoot()
	if after then after.Anchored = false end
	State.phase = "Waiting"
	State.bestRodChecked = false
	setStatus("Status: In Lobby - waiting for next island")
end
Builtin.leaveIsland = leaveIsland
local function masterLoop()
	while State.alive do
		State.masterTickAt = os.clock()
		State.masterStep = "start"
		if State.raidActive then
		elseif State.farmEnabled then
			local now = os.clock()
			State.masterStep = "dagon check"
			if isDagonSpawned() then State.lastDagonSeen = now end
			State.masterStep = "island check"
			if isIslandSignal() then State.lastCompassSeen = now end
			State.masterStep = "island gone check"
			local compassUp = now - State.lastCompassSeen < COMPASS_GONE_GRACE
			local dagonUp = now - State.lastDagonSeen < DAGON_GONE_GRACE
			if State.awaitCompassReset
				and (not compassUp or now - State.leftIslandAt > RETRIGGER_COOLDOWN) then
				State.awaitCompassReset = false
			end
			State.islandUp = compassUp and not State.awaitCompassReset
			local onIsland = State.wasOnIsland
			local islandGone = false
			if onIsland then
				local zone = findZone()
				local here = getRoot()
				local last = State.lastLanding :: CFrame?
				local farAway = here ~= nil and last ~= nil and (here.Position - last.Position).Magnitude > 300
				if zone and findIslandPart(zone) then
					State.islandMissingSince = nil
				elseif farAway then
					setStatus("Status: Respawned - checking the island is still up")
					requestStreamAround((last :: CFrame).Position)
					local z2 = findZone(true)
					if z2 and findIslandPart(z2) then
						State.islandMissingSince = nil
						State.lastCompassSeen = now
					else
						islandGone = true
					end
				else
					State.islandMissingSince = State.islandMissingSince or now
					islandGone = isInWater()
						or now - (State.islandMissingSince :: number) > ISLAND_GONE_GRACE
				end
				if not compassUp and not dagonUp and not farAway then
					islandGone = true
				end
			end
			if State.dagonFinishedAt and not onIsland then
				State.dagonFinishedAt = nil -- finished while we weren't there
			end
			local reassert = now - State.lastReassert > REASSERT_INTERVAL
			if reassert then State.lastReassert = now end
			local root = getRoot()
			State.masterStep = "phase " .. tostring(State.phase)
			if not root then
				setStatus("Status: Waiting for character...")
			elseif islandGone or (State.dagonFinishedAt and onIsland) then
				local why = if State.dagonFinishedAt then "Dagon finished" else ISLAND_PART_NAME .. " gone"
				State.dagonFinishedAt = nil
				State.lastDagonSeen = -math.huge
				State.masterStep = "leaving island"
				leaveIsland(why)
			elseif dagonUp and (State.islandUp or onIsland) then
				if State.phase ~= "Fighting" then
					if Builtin.useTeam then task.spawn(Builtin.useTeam, "dagon") end
					State.phase = "Fighting"
					if not FISH_DURING_DAGON then setAutoFish(false) end
					setStatus("Status: Dagon Spawned - Fighting")
				end
				local target = DAGON_FIGHT_CFRAME or getIslandLandingCFrame()
				local fightingFromBoat = State.travelByBoat and Builtin.onBoat and Builtin.onBoat()
				if fightingFromBoat then
					State.masterStep = "boat onto the raft"
					local force = State.needRaftPark == true
					State.needRaftPark = false
					Builtin.parkForFight(force)
				elseif target then
					teleportIfFar(root, target, DAGON_TELEPORT_RADIUS)
				end
				if FISH_DURING_DAGON then
					setAutoFish(true, reassert)
				end
				local where = if fightingFromBoat then " (from boat)" else ""
				if State.fishOnly then
					local share, need = 0, 0.05
					if Builtin.dagonShare then share, need = Builtin.dagonShare() end
					setAutoFish(true, reassert)
					if State.shareGuard ~= false and share < need + 0.01 then
						setAutoFight(true, reassert)
						setStatus(("Status: Dagon - fighting for drops (share %.1f%%)"):format(share * 100))
					else
						setAutoFight(false)
						setStatus(("Status: Dagon up - fishing only (share %.1f%%)"):format(share * 100))
					end
				elseif State.fastAttack then
					setStatus("Status: Dagon - Fast Attacking" .. where)
				else
					setAutoFight(true, reassert)
					setStatus("Status: Dagon - Fighting" .. where)
				end
			elseif State.islandUp or onIsland then
				if State.phase == "Fighting" then
					setStatus("Status: Dagon Gone - Back to Fishing")
					if Builtin.unsinkBoat then task.spawn(Builtin.unsinkBoat) end
					guiTracked.fight = false
				end
				setAutoFight(false)
				local landing = getIslandLandingCFrame()
				if not landing then
					if State.phase ~= "Locating" then
						setStatus("Status: Compass up - locating " .. ISLAND_PART_NAME .. "...")
					end
					State.phase = "Locating"
					setAutoFish(CFG.FISH_WHILE_WAITING, reassert)
					local pos = Builtin.remoteIslandPos
					if pos and os.clock() - (Builtin.remoteIslandPosAt or -math.huge) < 600
						and os.clock() - (State.lastBlindHop or 0) > 6 then
						State.lastBlindHop = os.clock()
						local spot = Vector3.new(pos.X, 14, pos.Z + 34)
						if (root.Position - spot).Magnitude > 60 then
							print(("[DagonHub] Island not loaded yet - going to the server's position %d, %d")
								:format(math.floor(spot.X), math.floor(spot.Z)))
							setStatus("Status: Going to the island (loading it in)...")
							root.AssemblyLinearVelocity = Vector3.zero
							root.Anchored = true
							root.CFrame = CFrame.new(spot)
							requestStreamAround(spot)
							local untilT = os.clock() + 15
							while os.clock() < untilT and not getIslandLandingCFrame() do task.wait(0.2) end
							root.Anchored = false
						end
					end
				else
					if State.phase ~= "Fishing" then
						setStatus("Status: Island Spawned - Teleporting")
					end
					if not State.wasOnIsland and not isInWater() and not State.atSea then
						Builtin.saveLobbySpot(root.CFrame)
					end
					State.phase = "Fishing"
					State.wasOnIsland = true
					if State.atSea then Builtin.removeSeaPlatform() end
					local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z)
						- Vector3.new(landing.Position.X, 0, landing.Position.Z)).Magnitude
					local boatParked = State.travelByBoat and flatDist < 150
					if not boatParked and (root.Position - landing.Position).Magnitude > FISHING_TELEPORT_RADIUS then
						Builtin.travel(landing)
					end
					setAutoFish(true, reassert)
					shareIslandLive(landing.Position)
					setStatus("Status: Fishing on " .. ISLAND_PART_NAME)
				end
			else
				if State.phase ~= "Waiting" then
					setStatus("Status: Waiting in Lobby - watching for island")
					State.bestRodChecked = false
					landingCache, landingPart = nil, nil
				end
				State.phase = "Waiting"
				setAutoFight(false)
				setAutoFish(CFG.FISH_WHILE_WAITING, reassert)
				local humanoid = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air and not isInWater() and not State.atSea
					and not humanoid.SeatPart then
					Builtin.saveLobbySpot(root.CFrame)
				end
			end
		elseif State.phase ~= "Idle" then
			State.phase = "Idle"
			State.wasOnIsland = false
			if State.atSea then Builtin.removeSeaPlatform() end
			if Builtin.releaseBoat then pcall(Builtin.releaseBoat) end
			setAutoFish(false)
			setAutoFight(false)
			local root = getRoot()
			if root and root.Anchored then root.Anchored = false end
			setStatus("Status: Idle")
		end
		task.wait(MAIN_LOOP_INTERVAL)
	end
end
local function fastAttackLoop()
	local function shouldPulse(): boolean
		if not State.fastAttack or State.fishOnly or not getRoot() then return false end
		if (State.farmEnabled or State.raidActive) then return State.phase == "Fighting" end
		return isDagonSpawned() and findBossAuto() ~= nil
	end
	while State.alive do
		if shouldPulse() then
			State.pulsing = true
			setAutoFight(true, true)
			task.wait(State.attackDelay)
			if State.alive and shouldPulse() then
				setAutoFight(false, true)
			end
			task.wait(State.attackDelay)
		else
			if State.pulsing then
				State.pulsing = false
				State.autoFightOn = nil
			end
			task.wait(0.1)
		end
	end
end
local function fishClickLoop()
	while State.alive do
		if fishClickActive and State.farmEnabled and State.phase == "Fishing" and getRoot() then
			if not anyRodEquipped() then equipRod() end
			local rod = findEquippedRod()
			if rod then
				pcall(function() rod:Activate() end)
			end
			task.wait(FISH_CLICK_INTERVAL)
		else
			task.wait(0.2)
		end
	end
end
local function islandScanLoop()
	while State.alive do
		if State.farmEnabled and not State.raidActive and workspace.StreamingEnabled then
			local zone = findZone(true)
			if not (zone and findIslandPart(zone)) then
				if State.islandUp then
					streamInIsland() -- compass says it's up: keep loading until found
				elseif State.phase == "Waiting" and Builtin.remoteIslandPos
					and os.clock() - (Builtin.remoteIslandPosAt or -math.huge) < 600
					and os.clock() - State.lastProbe > 2 then
					State.lastProbe = os.clock()
					setStatus("Status: Server reported the island - loading it")
					requestStreamAround(Builtin.remoteIslandPos)
				elseif State.phase == "Waiting" and readIslandLive() and os.clock() - State.lastProbe > 2 then
					State.lastProbe = os.clock()
					local live = readIslandLive() :: Vector3
					setStatus("Status: Island found by another account - loading it")
					requestStreamAround(live)
				elseif State.phase == "Waiting" and os.clock() - State.lastProbe > ISLAND_PROBE_INTERVAL then
					State.lastProbe = os.clock()
					streamInIsland()
					if State.phase == "Waiting" then
						setStatus("Status: Waiting in Lobby - watching for island")
					end
				end
			end
		end
		task.wait(1)
	end
end
print(("[DagonHub] Loaded. Click method: %s | StreamingEnabled: %s")
	:format(clickMethodName(), tostring(workspace.StreamingEnabled)))
local function antiDrownLoop()
	local wetSince: number? = nil
	local lastStuckWarn = -math.huge
	local awaySince: number? = nil
	while State.alive do
		if CFG.SELF_RESTART and State.farmEnabled and Builtin.restartFarm and not State.raidActive then
			local frozen = os.clock() - (State.masterTickAt or os.clock())
			if frozen > CFG.STUCK_LOOP_SECONDS then
				Builtin.restartFarm(("main loop frozen for %ds at %s"):format(math.floor(frozen), tostring(State.masterStep)))
			end
			local root = getRoot()
			local lobby = LOBBY_CFRAME or State.lobbySpawn
			local inLobby = root and lobby and (root.Position - lobby.Position).Magnitude < 150
			if inLobby and State.islandUp then
				awaySince = awaySince or os.clock()
				if os.clock() - (awaySince :: number) > CFG.STUCK_LOBBY_SECONDS then
					awaySince = nil
					Builtin.restartFarm(("island is up but you've been in the lobby for %ds"):format(CFG.STUCK_LOBBY_SECONDS))
				end
			else
				awaySince = nil
			end
		end
		if State.farmEnabled and os.clock() - (State.masterTickAt or os.clock()) > 15
			and os.clock() - lastStuckWarn > 30 then
			lastStuckWarn = os.clock()
			warn(("[DagonHub] Main loop hasn't ticked for %ds - stuck at step: %s"):format(
				math.floor(os.clock() - State.masterTickAt), tostring(State.masterStep)))
		end
		if State.farmEnabled and not State.raidActive and State.phase ~= "Returning"
			and State.phase ~= "Sailing" and isInWater() then
			wetSince = wetSince or os.clock()
			if os.clock() - (wetSince :: number) > 0.6 then
				local root = getRoot()
				local landing = getIslandLandingCFrame()
				if root and State.travelByBoat then
					warn("[DagonHub] In the water - back into the boat")
					Builtin.travel(landing or CFrame.new(root.Position))
				elseif root and landing then
					warn("[DagonHub] In the water - back onto the island")
					root.AssemblyLinearVelocity = Vector3.zero
					root.CFrame = landing
				else
					State.wasOnIsland = false
					State.awaitCompassReset = true
					State.leftIslandAt = os.clock()
					if State.waitAtSea then
						warn("[DagonHub] In the water and no island - standing above the water")
						hoverAt(root and root.Position or Vector3.zero)
					else
						warn("[DagonHub] In the water and no island - going to the lobby")
						Builtin.goToLobby()
					end
					State.phase = "Waiting"
				end
				wetSince = nil
				task.wait(1.5)
			end
		else
			wetSince = nil
		end
		task.wait(0.3)
	end
end
local loopThreads: { [string]: any } = {}
local function supervise(name: string, fn: () -> ())
	local function runner()
		while State.alive do
			local ok, err = xpcall(fn, function(e)
				return tostring(e) .. "\n" .. debug.traceback()
			end)
			if not State.alive then break end
			warn(("[DagonHub] %s crashed - restarting: %s"):format(name, ok and "returned" or tostring(err)))
			task.wait(1)
		end
	end
	loopThreads[name] = { thread = task.spawn(runner), runner = runner }
end
Builtin.restartFarm = function(reason: string)
	local entry = loopThreads["Master loop"]
	if not entry or not State.alive then return end
	warn("[DagonHub] FARM RESTART (no re-execute): " .. reason)
	pcall(task.cancel, entry.thread)
	local root = getRoot()
	if root then root.Anchored = false end
	State.phase = "Waiting"
	State.wasOnIsland = false
	State.lastLanding = nil
	State.awaitCompassReset = false
	State.dagonFinishedAt = nil
	State.bestRodChecked = false
	State.masterStep = "restarted"
	State.masterTickAt = os.clock()
	setAutoFight(false, true)
	setStatus("Status: Farm restarted - " .. reason)
	entry.thread = task.spawn(entry.runner)
end
supervise("Master loop", masterLoop)
supervise("Fast attack loop", fastAttackLoop)
supervise("Fish click loop", fishClickLoop)
supervise("Island scan loop", islandScanLoop)
supervise("Raid loop", raidLoop)
supervise("Boss loop", bossLoop)
supervise("Anti-drown", antiDrownLoop)
if CFG.RAID_LEARN_ON_START then
	task.spawn(function()
		task.wait(2)
		if not State.raidsEnabled then return end
		learnRaidSpots(false)
		if not State.raidActive then
			local wg = PlayerGui:FindFirstChild("WorldsGui")
			local frame = wg and wg:FindFirstChild("WorldsFrame")
			if frame and frame:IsA("GuiObject") then frame.Visible = false end
		end
	end)
end
local function shutdown()
	if not State.alive then return end
	State.alive = false
	State.farmEnabled = false
	fishClickActive = false
	pcall(Builtin.removeSeaPlatform)
	if Builtin.releaseBoat then pcall(Builtin.releaseBoat) end
	setAutoFish(false, true)
	setAutoFight(false, true)
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	closeAnimation()
end
closeButton.MouseButton1Click:Connect(shutdown)
Builtin.selfRestart = function(reason: string)
	if State.restarting or not State.alive then return end
	State.restarting = true
	warn("[DagonHub] SELF-RESTART: " .. reason)
	local env = getfenv() :: any
	local src: string? = nil
	local url = type(env.getgenv) == "function" and env.getgenv().KatHubURL or nil
	if type(url) == "string" and url ~= "" then
		pcall(function() src = game:HttpGet(url .. "?t=" .. tostring(os.time())) end)
	end
	if not src and type(env.isfile) == "function" and env.isfile("DagonHub/DagonFarmHub.lua") then
		pcall(function() src = env.readfile("DagonHub/DagonFarmHub.lua") end)
	end
	local fn = src and loadstring(src :: string)
	if not fn then
		warn("[DagonHub] Self-restart failed: couldn't load the script again - will retry in 30s")
		task.delay(30, function() State.restarting = false end)
		return
	end
	if type(env.getgenv) == "function" then env.getgenv().KatHubResume = State.farmEnabled end
	shutdown()
	task.wait(1)
	pcall(function() screenGui:Destroy() end)
	task.spawn(fn)
end
do
	local env = getfenv() :: any
	if type(env.getgenv) == "function" and env.getgenv().KatHubResume then
		env.getgenv().KatHubResume = nil
		task.delay(3, function()
			local t = Builtin.toggles and Builtin.toggles["Master Farm"]
			if t and State.alive and not t.get() then
				print("[DagonHub] Resuming Master Farm after self-restart")
				t.set(true)
			end
		end)
	end
end
do
	local marker = PlayerGui:FindFirstChild("KatHubInstanceToken")
	if not marker then
		marker = Instance.new("StringValue")
		marker.Name = "KatHubInstanceToken"
		marker.Parent = PlayerGui
	end
	local myToken = tostring(os.clock()) .. "-" .. tostring(math.random(1, 1e9))
	marker.Value = myToken
	task.spawn(function()
		while State.alive do
			task.wait(1)
			if not marker.Parent or marker.Value ~= myToken then
				warn("[DagonHub] Another KatHub copy is running - this one stops")
				shutdown()
				pcall(function() screenGui:Destroy() end)
				break
			end
		end
	end)
end
do
	local env = getfenv() :: any
	if type(env.getgenv) == "function" then
		local g = env.getgenv()
		local token = tostring(os.clock()) .. "-" .. tostring(math.random(1, 1e9))
		if type(g.KatHubStop) == "function" then
			print("[DagonHub] Stopping the older KatHub copy")
			pcall(g.KatHubStop)
		end
		g.KatHubToken = token
		g.KatHubStop = function()
			shutdown()
			pcall(function() screenGui:Destroy() end)
		end
		task.spawn(function()
			while State.alive do
				task.wait(1)
				if g.KatHubToken ~= token then
					warn("[DagonHub] A newer KatHub copy started - this one stops")
					shutdown()
					pcall(function() screenGui:Destroy() end)
					break
				end
			end
		end)
	end
end
screenGui.Destroying:Connect(function()
	pcall(shutdown)
	State.alive = false
end)
