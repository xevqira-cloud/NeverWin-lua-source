-- Made by : xevqire and BoyKisser | Last update 28.12.2026
local PRELOADED_ICONS = {}
do
	local npc = game:GetService("Players")
	local rs = game:GetService("ReplicatedStorage")
	local lp = npc.LocalPlayer
	local okPg, pg = pcall(function() return lp and lp:WaitForChild("PlayerGui", 5) end)
	if not okPg then pg = nil end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NW_IconLoader"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	gui.Parent = pg or (lp and lp:FindFirstChildOfClass("PlayerGui"))

	local card = Instance.new("Frame")
	card.Name = "Loader"
	card.Size = UDim2.fromOffset(340, 64)
	card.Position = UDim2.new(0.5, -170, 0, 32)
	card.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	card.BorderSizePixel = 0
	card.ZIndex = 10
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 82, 110)
	stroke.Thickness = 1
	stroke.Transparency = 0.35
	stroke.Parent = card

	local pctLabel = Instance.new("TextLabel")
	pctLabel.BackgroundTransparency = 1
	pctLabel.Text = "0%"
	pctLabel.TextSize = 14
	pctLabel.Font = Enum.Font.GothamBold
	pctLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
	pctLabel.TextXAlignment = Enum.TextXAlignment.Right
	pctLabel.Size = UDim2.new(1, -24, 0, 18)
	pctLabel.Position = UDim2.fromOffset(12, 7)
	pctLabel.ZIndex = 11
	pctLabel.Parent = card

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Text = "NEVER.WIN  |  LOADING ICONS"
	title.TextSize = 10
	title.Font = Enum.Font.GothamMedium
	title.TextColor3 = Color3.fromRGB(150, 165, 190)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Size = UDim2.new(1, -80, 0, 18)
	title.Position = UDim2.fromOffset(12, 7)
	title.ZIndex = 11
	title.Parent = card

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -24, 0, 8)
	track.Position = UDim2.fromOffset(12, 30)
	track.BackgroundColor3 = Color3.fromRGB(10, 13, 20)
	track.BorderSizePixel = 0
	track.ZIndex = 11
	track.Parent = card
	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 4)
	trackCorner.Parent = track
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.fromRGB(75, 200, 95)
	fill.BorderSizePixel = 0
	fill.ZIndex = 12
	fill.Parent = track
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = fill

	local status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Text = "Checking icons..."
	status.TextSize = 9
	status.Font = Enum.Font.Gotham
	status.TextColor3 = Color3.fromRGB(130, 145, 170)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Size = UDim2.new(1, -24, 0, 14)
	status.Position = UDim2.fromOffset(12, 44)
	status.ZIndex = 11
	status.Parent = card

	local cacheHolder = Instance.new("Frame")
	cacheHolder.Size = UDim2.fromOffset(1, 1)
	cacheHolder.Position = UDim2.fromOffset(-1200, -1200)
	cacheHolder.BackgroundTransparency = 1
	cacheHolder.BorderSizePixel = 0
	cacheHolder.Parent = gui

	local function setProgress(p, msg)
		p = math.clamp(math.floor(p + 0.5), 0, 100)
		fill.Size = UDim2.fromScale(p / 100, 1)
		pctLabel.Text = p .. "%"
		if msg then status.Text = msg end
	end

	local GENERIC = {
		image = true, icon = true, texture = true, decal = true, imagelabel = true,
		imagebutton = true, thumbnail = true, iconimage = true, itemicon = true,
		portrait = true, face = true, avatar = true, headshot = true,
	}
	local BAD = { "face", "avatar", "headshot", "thumb", "username", "usericon", "badge", "emote", "loading", "placeholder", "default" }
	local ICON_ATTRS = { "Icon", "IconId", "Image", "ImageId", "Texture", "TextureId", "ItemIcon", "ImageUrl", "IconImage" }

	local function cleanKey(s)
		return tostring(s or ""):lower():gsub("[^%w]", "")
	end

	local function isSafeKey(k)
		k = tostring(k or ""):lower()
		if k == "" or GENERIC[k] or #k < 2 then return false end
		for _, b in ipairs(BAD) do
			if k:find(b, 1, true) then return false end
		end
		return true
	end

	local function normImage(v)
		if type(v) ~= "string" or v == "" then return nil end
		local id = v:match("%d+")
		if id == "0" then return nil end
		local out
		if v:find("rbxassetid://") or v:find("rbxasset://") or v:find("^https?://") then out = v
		elseif id and #v < 32 then out = "rbxassetid://" .. id
		else return nil end
		local low = out:lower()
		if low:find("textures/face", 1, true) or low:find("avatar", 1, true) or low:find("headshot", 1, true)
			or low:find("thumbnails", 1, true) or low:find("users/", 1, true) then
			return nil
		end
		return out
	end

	local function attrImage(inst)
		for _, a in ipairs(ICON_ATTRS) do
			local ok, v = pcall(function() return inst:GetAttribute(a) end)
			if ok then
				local img = normImage(v)
				if img then return img end
			end
		end
		return nil
	end

	-- Collect (keys, image) only from item/hotbar subtrees, never avatar/face UI.
	local candidates = {}
	local seenSource = {}
	local warmed = {}

	local function addCandidate(inst, extraKeys)
		local raw = attrImage(inst)
		if not raw and (inst:IsA("ImageLabel") or inst:IsA("ImageButton")) then
			raw = normImage(inst.Image)
		elseif not raw and (inst:IsA("Decal") or inst:IsA("Texture")) then
			raw = normImage(inst.Texture)
		end
		local img = normImage(raw)
		if not img then return end
		local keys = {}
		local function addKey(k)
			k = cleanKey(k)
			if isSafeKey(k) then keys[#keys + 1] = k end
		end
		addKey(inst.Name)
		local okAttrs, attrs = pcall(function() return inst:GetAttributes() end)
		if okAttrs and attrs then
			for k, v in pairs(attrs) do
				if tostring(k):lower():find("id") or tostring(k):lower():find("item") then
					addKey(tostring(v))
				end
			end
		end
		local par = inst.Parent
		if par then
			addKey(par.Name)
			for _, a in ipairs({ "ItemName", "Item", "ItemId", "Id", "Name" }) do
				local okA, v = pcall(function() return par:GetAttribute(a) end)
				if okA and v ~= nil then addKey(tostring(v)) end
			end
			local okSibs, sibs = pcall(function() return par:GetChildren() end)
			if okSibs then
				for _, s in ipairs(sibs) do
					if s:IsA("TextLabel") and s.Text ~= "" then addKey(s.Text) end
				end
			end
		end
		if extraKeys then
			for _, k in ipairs(extraKeys) do addKey(k) end
		end
		if #keys == 0 then return end
		candidates[#candidates + 1] = { keys = keys, image = img }
	end

	local function safeBranch(inst)
		local cur = inst
		for _ = 1, 6 do
			if not cur or cur == game then break end
			local n = string.lower(cur.Name)
			if n:find("avatar") or n:find("face") or n:find("character") or n:find("headshot") then
				return false
			end
			cur = cur.Parent
		end
		return true
	end

	local function scanRoot(root, onlyItemFolders)
		if not root then return end
		local ok, list = pcall(function() return root:GetDescendants() end)
		if not ok then return end
		for _, d in ipairs(list) do
			if seenSource[d] then continue end
			seenSource[d] = true
			if not safeBranch(d) then continue end
			local path = ""
			local par = d.Parent
			for _ = 1, 4 do
				if not par then break end
				path = path .. " " .. string.lower(par.Name)
				par = par.Parent
			end
			if onlyItemFolders then
				local hit = path:find("items") or path:find("assets") or path:find("icons") or path:find("hotbar") or path:find("inventory")
				if not hit then continue end
			end
			local isImg = d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("Decal") or d:IsA("Texture")
			local hasAttr = attrImage(d) ~= nil
			if isImg or hasAttr then
				pcall(function() addCandidate(d) end)
			end
		end
	end

	local function collect()
		local okAssets, assets = pcall(function() return rs:FindFirstChild("Assets", true) end)
		if okAssets and assets then scanRoot(assets, false) end
		scanRoot(rs, true)
		local okSg, sg = pcall(function() return game:GetService("StarterGui") end)
		if okSg and sg then scanRoot(sg, true) end
		if pg then
			for _, name in ipairs({ "HUD", "InventoryGui" }) do
				local okF, f = pcall(function() return pg:FindFirstChild(name) end)
				if okF and f then scanRoot(f, false) end
			end
		end
		-- Local hotbar slots expose their item image directly
		if pg then
			local okH, h = pcall(function() return pg:FindFirstChild("HUD") and pg.HUD:FindFirstChild("Hotbar") end)
			if okH and h then
				for _, slot in ipairs(h:GetChildren()) do
					local n = string.lower(slot.Name)
					if n:find("slot") then
						pcall(function() addCandidate(slot, { slot.Name }) end)
					end
				end
			end
		end
	end

	setProgress(6, "Checking icons...")
	collect()
	setProgress(24, "Found " .. #candidates .. " sources")

	local iconCount, warmCount = 0, 0
	local MAX_WARM = 180
	local n = #candidates
	for i = 1, n do
		local c = candidates[i]
		for _, k in ipairs(c.keys) do
			if not PRELOADED_ICONS[k] then
				PRELOADED_ICONS[k] = c.image
				iconCount = iconCount + 1
			end
		end
		if warmCount < MAX_WARM and not warmed[c.image] then
			warmed[c.image] = true
			local ok = pcall(function()
				local img = Instance.new("ImageLabel")
				img.Size = UDim2.fromOffset(16, 16)
				img.BackgroundTransparency = 1
				img.Image = c.image
				img.Parent = cacheHolder
			end)
			if ok then warmCount = warmCount + 1 end
		end
		if i % 12 == 0 then
			setProgress(24 + (i / math.max(n, 1)) * 62, "Loading " .. warmCount .. " icons...")
			task.wait()
		end
	end
	setProgress(90, "Ready (" .. iconCount .. " icons)")

	for step = 1, 10 do
		setProgress(90 + step)
		task.wait(0.05)
	end
	setProgress(100, "Ready")

	pcall(function() gui:Destroy() end)
end

local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/bouibot/noname.hack/main/lib.lua"))()
warn("[NeverWIN] library loaded")

local NONAME_ASSETS = {
	["https://i.imgur.com/wpDRqVH.png"] = table.concat({
		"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",
	}),
	["https://i.imgur.com/iEOsHFv.png"] = table.concat({
		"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",
	}),
	["https://i.imgur.com/GeMU2Ke.png"] = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAABmJLR0QA/wD/AP+gvaeTAAABdElEQVR42u3dsRECMRAEwXtK+SdILI8I44zpjkDG1L6Qw3Pv/Q5ZZ2bu9iHYc2bmt30I9gggTgBx7gBxFiBOAHEC",
		"iHMHiLMAcQKIE0CcAOIEECeAOD8D4yxAnADiBBAngDgBxAkgTgBxAogTQJwA4gQQJ4A4AcSdmXm3D8EeCxAngDgBxAkgTgBxAogTQJwA4jwExVmAOAHECSBOAHECiBNAnADivAPEWYA4AcQJIE4AcQKIE0CcAOK8",
		"A8RZgDgBxAkgTgBxAogTQJwA4gQQ5yEozgLECSBOAHECiBNAnADiBBAngDgBxAkgTgBxAogTQJx/D4+zAHECiBNAnADiBBAngDg/A+MsQJwA4gQQ5w4QZwHiBBAngDh3gDgLEGcB4ixAnADifALiLECcBYizAHEW",
		"IE4AcT4BcRYgzgLEWYA4AcQJIM4dIM4CxAkgTgBxAogTQJwA4gQQJ4A4AcQJIE4AcZ/tA7BLAHECiBNAnADiBBD3B5l3fe/t4sFaAAAAAElFTkSuQmCC",
	}),
	["https://i.imgur.com/j9y4dux.png"] = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAYAAAD0eNT6AAAABmJLR0QA/wD/AP+gvaeTAAAInklEQVR42u3bsQ3DMBAEQVJg/y0/E9UgBTsDOHe4OL72zCwAoOX5+w8AAN8TAAAQJAAAIEgAAECQAACAIAEAAEEC",
		"AACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgA",
		"AECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkA",
		"AAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEA",
		"AEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAA",
		"IEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAA",
		"BAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACA",
		"IAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQ",
		"JAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAIAEAAEECAACCBAAABAkAAAgSAAAQJAAAIEgAAECQAACAoP3+AIAQCwAABAkAAAg6yxMAAORYAAAgSAAAQJAnAAAIsgAAQJAAAIAg",
		"TwAAEGQBAIAgCwAABFkAACBIAABAkCcAAAiyAABAkAUAAIIsAAAQJAAAIMgTAAAEWQAAIMgCAABBFgAACLIAAECQBQAAggQAAAR5AgCAIAsAAARZAAAgyAIAAEEWAAAIsgAAQJAFAACCLAAAEGQBAIAgCwAABFkA",
		"ACDIAgAAQRYAAAiyAABAkAUAAIIsAAAQZAEAgCALAAAEWQAAIMgCAABBFgAACLIAAECQBQAAgiwAABBkAQCAIAEAAEGeAAAgyAIAAEEWAAAIsgAAQJAFAACCLAAAEGQBAIAgCwAABAkAAAjyBAAAQRYAAAiyAABA",
		"kAUAAIIEAAAEeQIAgCALAAAEWQAAIMgCAABBAgAAgjwBAECQBQAAggQAAAR5AgCAIAsAAARZAAAgyAIAAEECAACCPAEAQJAFAACCBAAABHkCAIAgCwAABAkAAAjyBAAAQRYAAAgSAAAQ5AkAAIIsAAAQJAAAIMgT",
		"AAAEWQAAIEgAAECQJwAACLIAAECQAACAIE8AABBkAQCAIAEAAEGeAAAgyAIAAEECAACCPAEAQJAFAACCBAAABAkAAAhyAwAAQRYAAAgSAAAQ5AkAAIIsAAAQJAAAIEgAAECQGwAACLIAAECQAACAIAEAAEFuAAAg",
		"yAIAAEECAACCBAAABLkBAIAgCwAABAkAAAgSAAAQ5AYAAIIsAAAQJAAAIEgAAECQGwAACLIAAECQAACAIAEAAEFuAAAgyAIAAEECAACCBAAABLkBAIAgCwAABAkAAAgSAAAQJAAAIMgRIAAEWQAAIEgAAECQAACA",
		"IDcAABBkAQCAIAEAAEECAACCBAAABDkCBIAgCwAABAkAAAgSAAAQJAAAIMgRIAAEWQAAIEgAAECQAACAIDcAABBkAQCAIAEAAEECAACCBAAABDkCBIAgCwAABAkAAAgSAAAQJAAAIMgRIAAEWQAAIEgAAECQAACA",
		"IAEAAEECAACCfAUAAEEWAAAIEgAAECQAACBIAABAkCNAAAiyAABAkAAAgCABAABBAgAAghwBAkCQBQAAggQAAAQJAAAIEgAAEOQIEACCLAAAECQAACBIAABAkAAAgCABAABBvgIAgCALAAAECQAACBIAABAkAAAg",
		"yBEgAARZAAAgSAAAQJAAAIAgAQAAQY4AASDIAgAAQQIAAIIEAAAECQAACHIECABBFgAACBIAABAkAAAgSAAAQJAAAIAgXwEAQJAFAACCBAAABAkAAAgSAAAQ5AgQAIIsAAAQJAAAIEgAAECQAACAIEeAABBkAQCA",
		"IAEAAEECAACC3AAAQJAFAACCBAAABAkAAAgSAAAQ5AgQAIIsAAAQJAAAIEgAAECQAACAIEeAABBkAQCAIAEAAEECAACC3AAAQJAFAACCBAAABAkAAAgSAAAQ5AgQAIIsAAAQJAAAIEgAAECQGwAACLIAAECQAACA",
		"IAEAAEFuAAAgyAIAAEECAACCBAAABLkBAIAgCwAABAkAAAgSAAAQ5AYAAIIsAAAQJAAAIEgAAECQGwAACLIAAECQAACAIAEAAEFuAAAgyAIAAEECAACCBAAABLkBAIAgCwAABF2EjglDacuObQAAAABJRU5ErkJg",
		"gg==",
	}),
	["https://i.imgur.com/tVqy0nL.png"] = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAAAkAAAAGCAYAAAARx7TFAAAAPklEQVQImX2PMQ4AMAgCj/5/1ufSRU0XS+IgOUUBAvCnQoBts0kSB0hJKwBk91EbRx01ExU3YAPbGf1EvOYFRSMrxXsJNakAAAAASUVORK5CYII=",
	}),
	["https://i.imgur.com/SL9cbQp.png"] = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAAAkAAAAGCAYAAAARx7TFAAAAOUlEQVQImXWOQQoAMAjD0v/f/W53mBtTWUBECaVQCcC5K7av4H0YiPzXhJeeOIQuKoVR4SCplP1NLM+2QaVikJf/AAAAAElFTkSuQmCC",
	}),
}
do
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local lookup = {}
	for i = 1, #chars do lookup[chars:sub(i, i)] = i - 1 end
	local function b64decode(s)
		local out, acc, nbits = {}, 0, 0
		for i = 1, #s do
			local v = lookup[s:sub(i, i)]
			if v then
				acc = acc * 64 + v
				nbits = nbits + 6
				while nbits >= 8 do
					nbits = nbits - 8
					local pw = 2 ^ nbits
					table.insert(out, string.char(math.floor(acc / pw)))
					acc = acc % pw
				end
			end
		end
		return table.concat(out)
	end
	for url, data in pairs(NONAME_ASSETS) do
		library.preloaded_images[url] = b64decode(data)
	end
end


local Services = {
	Players = game:GetService("Players"),
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
	UIS = game:GetService("UserInputService"),
	TweenService = game:GetService("TweenService"),
	RunService = game:GetService("RunService"),
	Lighting = game:GetService("Lighting"),
	VirtualUser = game:GetService("VirtualUser"),
	SoundService = game:GetService("SoundService"),
	Stats = game:GetService("Stats"),
}

local Env = {
	lp = Services.Players.LocalPlayer,
	camera = workspace.CurrentCamera,
	WHITE = Color3.fromRGB(255, 255, 255),
	BLACK = Color3.new(0, 0, 0),
	Left = Enum.TextXAlignment.Left,
	Right = Enum.TextXAlignment.Right,
	Center = Enum.TextXAlignment.Center,
}

local C = {
	bg = Color3.fromRGB(22, 26, 38),
	bgTop = Color3.fromRGB(30, 36, 52),
	bgBot = Color3.fromRGB(18, 22, 32),
	side = Color3.fromRGB(26, 31, 45),
	sideTop = Color3.fromRGB(34, 40, 58),
	panel = Color3.fromRGB(32, 38, 55),
	panelTop = Color3.fromRGB(40, 48, 68),
	panelHover = Color3.fromRGB(46, 55, 78),
	line = Color3.fromRGB(54, 64, 90),
	lineBright = Color3.fromRGB(86, 102, 144),
	text = Color3.fromRGB(244, 246, 252),
	sub = Color3.fromRGB(148, 158, 184),
	accent = Env.WHITE,
	accent2 = Env.WHITE,
	accentCyan = Env.WHITE,
	accentSoft = Color3.fromRGB(45, 50, 68),
	activeBg = Color3.fromRGB(46, 52, 72),
	off = Color3.fromRGB(66, 74, 96),
	hpGood = Env.WHITE,
	hpWarn = Env.WHITE,
	hpLow = Env.WHITE,
	white = Env.WHITE,
	shadow = Color3.fromRGB(8, 10, 16),
}

local Runtime = {
	defaultAmbient = Services.Lighting.Ambient,
	defaultColorShiftBottom = Services.Lighting.ColorShift_Bottom,
	defaultColorShiftTop = Services.Lighting.ColorShift_Top,
	defaultFov = Env.camera and Env.camera.FieldOfView or 70,
	unloaded = false,
	connections = {},
	hudThumbCache = {},
}

local function trackConn(conn)
	table.insert(Runtime.connections, conn)
	return conn
end

local function isSameTeam(otherPlayer)
	if not otherPlayer or otherPlayer == Env.lp then return false end
	local lp = Env.lp
	if lp.Team and otherPlayer.Team then return lp.Team == otherPlayer.Team end
	if lp.TeamColor and otherPlayer.TeamColor then
		local white = BrickColor.new("White")
		if lp.TeamColor ~= white and otherPlayer.TeamColor ~= white then
			return lp.TeamColor == otherPlayer.TeamColor
		end
	end
	return false
end

local state = {
	keybind = false,
	target = true,
	watermark = true,

	-- Rage / SilentAim
	silentAim = false,
	silentTargetPart = "Head",
	silentHitChance = 100,
	silentTeamCheck = true,
	silentNpcCheck = true,
	silentVisibleCheck = true,
	silentIgnoreForceField = false,
	silentSnapline = false,
	silentSnaplineColor = Env.WHITE,
	silentFov = 220,
	silentShowFov = false,
	silentFovColor = Env.WHITE,
	silentFovRainbow = false,
	silentFovOutline = false,
	silentFovOutlineStrength = 1,
	silentFovFilled = false,
	silentFovFillColor = Env.WHITE,
	silentFovFillStrength = 20,
	silentFovRotate = false,
	silentFovRotateSpeed = 90,
	silentMaxDistance = 10000,
	silentPrediction = false,
	silentPredictionPower = 100,

	hitScan = false,
	hitScanColor = Color3.fromRGB(0, 255, 0),

	aimbot = false,
	aimMode = "Camera",
	aimTeamCheck = true,
	aimNpcCheck = true,
	aimVisibleCheck = true,
	aimSnapline = false,
	aimSnaplineColor = Env.WHITE,
	aimSmoothness = 25,
	aimPrediction = false,
	aimPredictionPower = 100,

	-- Ballistics / bullet drop (shared by Aimbot and SilentAim Prediction)
	ballisticAuto = true,
	ballisticSpeed = 300,
	ballisticDrop = 45,
	ballisticShowTrajectory = false,
	ballisticTrajectoryColor = Env.WHITE,
	ballisticShowStatus = false,

	showFov = false,
	fovRadius = 180,
	fovStyle = 1,
	fovColor = Env.WHITE,
	fovRainbow = false,
	fovOutline = false,
	fovOutlineStrength = 1,
	fovFilled = false,
	fovFillColor = Env.WHITE,
	fovFillStrength = 25,
	fovRotate = false,
	fovRotateSpeed = 90,

	fly = false,
	flyArmed = true,
	flySpeed = 15,

	freeCam = false,
	freeCamArmed = true,
	freeCamSpeed = 40,
	freeCamSlowSpeed = 10,
	freeCamFreezeChar = true,
	freeCamHideGui = false,

	bulletTracer = false,
	tracerColor = Env.WHITE,
	tracerThickness = 2,
	tracerSize = 24,
	tracerTime = 3,
	tracerMax = 50,

	crosshair = false,
	crosshairStyle = 1,
	crosshairSize = 14,
	crosshairGap = 5,
	crosshairThickness = 1.5,
	crosshairColor = Env.WHITE,
	crosshairRainbow = false,
	crosshairOutline = true,
	crosshairRotate = false,
	crosshairRotateSpeed = 90,

	esp = false,
	espAutoScale = true,
	espScale = 100,
	espMaxDistance = 5000,
	espName = true,
	espFullBox = true,
	espFullBoxColor = Env.WHITE,
	espCornerBox = false,
	espCornerBoxColor = Env.WHITE,
	espUseVisibleColor = false,
	espVisibleColor = Env.WHITE,
	espHiddenColor = Env.WHITE,
	espDistance = true,
	espDistanceColor = Env.WHITE,
	espHealthbar = true,
	espHealthbarColor = Env.WHITE,
	espWeapon = false,
	espWeaponColor = Env.WHITE,
	espTracers = false,
	espTracersColor = Env.WHITE,
	espSkeleton = false,
	espSkeletonColor = Env.WHITE,
	espHead = false,
	espHeadColor = Env.WHITE,
	espShowNpc = false,
	espShowNpcColor = Env.WHITE,
	espNpcCheck = false,
	espNpcCheckColor = Env.WHITE,
	espTeamCheck = true,
	espTeamCheckColor = Env.WHITE,
	espVisibleCheck = false,
	espVisibleCheckColor = Env.WHITE,
	espIcons = true,
	slotsPanel = true,
	slotsCount = 5,
	slotsSize = 42,

	entityEsp = false,
	entityEspBox = true,
	entityEspName = true,
	entityEspDistance = true,
	entityEspColor = Env.WHITE,
	entityShowStone = true,
	entityStoneColor = Env.WHITE,
	entityShowNitratOre = true,
	entityNitratOreColor = Env.WHITE,
	entityShowIronOre = true,
	entityIronOreColor = Env.WHITE,
	entityShowBackpack = true,
	entityBackpackColor = Env.WHITE,

	chams = false,
	chamsColor = Env.WHITE,
	chamsOutlines = true,
	chamsOutlineColor = Env.WHITE,
	chamsVisibleOnly = false,
	chamsHighlightStyle = 1,


	customSky = false,
	skySelectedId = "138820118883293",
	skySelectedName = "Galaxy",
	skyTimeFreeze = true,
	skyTimeValue = 14,
	skyNoFog = false,
	skyHideSunMoon = false,

	customViewModel = false,
	vmModeIdx = 1,
	vmX = 0,
	vmY = 0,
	vmZ = 0,

	speedhack = false,
	fullbright = false,
	removeGrass = false,
	noRecoil = false,
	noSpread = false,
	selfChams = false,
	chamsStyle = 1,
	selfChamsColor = Env.WHITE,
	hitSound = false,
	hitSoundStyle = 1,

	fovChanger = false,
	fovValue = 70,
	zoomArmed = true,
	zoomStrength = 3,
	rmbFovBoost = true,
	motionBlur = false,
	motionBlurStrength = 50,
	antiAfk = false,
	style = 1,
	width = 264,
	scale = 100,
	autoLoadConfig = false,
	spectate = false,
}

---------------------------------------------------------------- instance helpers (overlays only)
local UI = {}

function UI.new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

function UI.corner(o, r)
	return UI.new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

function UI.stroke(o, col, t, trans)
	return UI.new("UIStroke", {
		Color = col,
		Thickness = t or 1,
		Transparency = trans or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
end

function UI.grad(o, c1, c2, rot, transSeq)
	local g = UI.new("UIGradient", {
		Color = ColorSequence.new(c1, c2),
		Rotation = rot or 90,
	}, o)
	if transSeq then
		g.Transparency = transSeq
	end
	return g
end

function UI.addShadow(parent, radius, spread, alpha)
	local s = spread or 12
	local sh = UI.new("Frame", {
		Name = "DropShadow",
		Size = UDim2.new(1, s * 2, 1, s * 2),
		Position = UDim2.fromOffset(-s, -s + 3),
		BackgroundColor3 = C.shadow,
		BackgroundTransparency = alpha or 0.72,
		BorderSizePixel = 0,
		ZIndex = math.max(parent.ZIndex - 1, 0),
	}, parent)
	UI.corner(sh, radius + math.floor(s * 0.7))
	UI.stroke(sh, C.shadow, 2, 0.82)

	local glow = UI.new("Frame", {
		Name = "AccentGlow",
		Size = UDim2.new(1, 6, 1, 6),
		Position = UDim2.fromOffset(-3, -3),
		BackgroundColor3 = Env.WHITE,
		BackgroundTransparency = 0.95,
		BorderSizePixel = 0,
		ZIndex = math.max(parent.ZIndex - 1, 0),
	}, parent)
	UI.corner(glow, radius + 3)
	return sh, glow
end

function UI.addTopGloss(parent, radius)
	local gloss = UI.new("Frame", {
		Name = "TopGloss",
		Size = UDim2.new(1, -2, 0, 1),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = Env.WHITE,
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		ZIndex = parent.ZIndex + 2,
	}, parent)
	UI.corner(gloss, radius)
	return gloss
end

function UI.text(parent, str, size, col, font, pos, sz, align)
	return UI.new("TextLabel", {
		BackgroundTransparency = 1,
		Text = str,
		TextSize = size,
		TextColor3 = col,
		Font = font or Enum.Font.GothamMedium,
		Position = pos,
		Size = sz,
		TextXAlignment = align or Env.Left,
		BorderSizePixel = 0,
	}, parent)
end

function UI.handleButton(parent, zindex)
	return UI.new("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zindex or 10,
		BorderSizePixel = 0,
	}, parent)
end

function UI.makeBar(parent, pos, widthSub, height, c1, c2)
	local bg = UI.new("Frame", { Size = UDim2.new(1, -widthSub, 0, height), Position = pos, BackgroundColor3 = Color3.fromRGB(44, 52, 74), BorderSizePixel = 0, ZIndex = parent.ZIndex + 1 }, parent)
	UI.corner(bg, math.floor(height / 2)); UI.stroke(bg, C.line, 1, 0.35)
	local fill = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c1 or Env.WHITE, BorderSizePixel = 0, ZIndex = parent.ZIndex + 2 }, bg)
	UI.corner(fill, math.floor(height / 2))
	if c1 and c2 then UI.grad(fill, c1, c2, 0) end
	return bg, fill
end

---------------------------------------------------------------- gui root
local gui = UI.new("ScreenGui", {
	Name = "NWNeverWin",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 100,
}, Env.lp:WaitForChild("PlayerGui"))

local Layout = {}
Layout.vp0 = Env.camera and Env.camera.ViewportSize or Vector2.new(1920, 1080)

---------------------------------------------------------------- drag overlay (TargetHud / overlays)
local dragUI = {}
do
	dragUI.overlay = UI.new("Frame", {
		Name = "DragOverlay",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 200,
		Active = false,
	}, gui)

	dragUI.lineH = UI.new("Frame", { BackgroundColor3 = Env.WHITE, BackgroundTransparency = 0.2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), ZIndex = 200 }, dragUI.overlay)
	dragUI.lineV = UI.new("Frame", { BackgroundColor3 = Env.WHITE, BackgroundTransparency = 0.2, BorderSizePixel = 0, Size = UDim2.new(0, 1, 1, 0), ZIndex = 200 }, dragUI.overlay)
	dragUI.centerDot = UI.new("Frame", { Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Env.WHITE, BorderSizePixel = 0, ZIndex = 201 }, dragUI.overlay)
	UI.corner(dragUI.centerDot, 3)

	dragUI.coordBadge = UI.new("Frame", {
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		ZIndex = 201,
	}, dragUI.overlay)
	UI.corner(dragUI.coordBadge, 7)
	UI.stroke(dragUI.coordBadge, C.lineBright, 1)
	UI.grad(dragUI.coordBadge, C.panelTop, C.bgBot, 90)
	UI.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, dragUI.coordBadge)

	dragUI.coordLabel = UI.new("TextLabel", {
		BackgroundTransparency = 1,
		TextColor3 = Env.WHITE,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0),
		Text = "",
		ZIndex = 202,
	}, dragUI.coordBadge)

	function dragUI.updateCross(frame)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
		local cx, cy = math.floor(vp.X / 2), math.floor(vp.Y / 2)
		dragUI.lineH.Size = UDim2.new(0, vp.X, 0, 1)
		dragUI.lineH.Position = UDim2.fromOffset(0, cy)
		dragUI.lineV.Size = UDim2.new(0, 1, 0, vp.Y)
		dragUI.lineV.Position = UDim2.fromOffset(cx, 0)
		dragUI.centerDot.Position = UDim2.fromOffset(cx, cy)
		dragUI.coordBadge.Position = UDim2.fromOffset(cx, cy + 12)
		local p = frame.AbsolutePosition
		dragUI.coordLabel.Text = string.format("x: %d   y: %d   z: %d", math.floor(p.X), math.floor(p.Y), frame.ZIndex)
	end

	function dragUI.makeDraggable(frame, handle, onMove, canDrag)
		local dragging, startMouse, startPos = false, nil, nil

		trackConn(handle.InputBegan:Connect(function(input)
			if Runtime.unloaded then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if canDrag and not canDrag() then return end
			dragging = true
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startPos = frame.AbsolutePosition
			dragUI.overlay.Visible = true
			dragUI.updateCross(frame)
		end))

		trackConn(Services.UIS.InputChanged:Connect(function(input)
			if Runtime.unloaded or not dragging then return end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local np = startPos + (Vector2.new(input.Position.X, input.Position.Y) - startMouse)
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
			local sz = frame.AbsoluteSize
			np = Vector2.new(math.clamp(np.X, 0, math.max(vp.X - sz.X, 0)), math.clamp(np.Y, 0, math.max(vp.Y - sz.Y, 0)))
			frame.Position = UDim2.fromOffset(np.X, np.Y)
			dragUI.updateCross(frame)
			if onMove then onMove() end
		end))

		trackConn(Services.UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then
					dragging = false
					dragUI.overlay.Visible = false
				end
			end
		end))
	end
end


local window
local binds = {}
local unloadScript
local recoilCtrl, btCtrl

local function bindActive(kb)
	if not kb or not window then return false end
	return table.find(window.kbds, kb.pointer) ~= nil
end

---------------------------------------------------------------- Aimbot, SilentAim & Show FOV Engine
local aim = {
	currentTarget = nil,
	silentTarget = nil,
	bindActive = false,
	fovAngleDeg = 0,
	silentFovAngleDeg = 0,
	circleBoost = 1,
	targetsCache = {},
	masterCache = {},
	lastScan = 0,
	visCache = setmetatable({}, { __mode = "k" }),
	lastVisScan = 0,
}

do
	local aimOverlay = UI.new("Frame", { Name = "AimbotFovOverlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 2, Active = false }, gui)
	local fovFillFrame = UI.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(360, 360),
		BackgroundColor3 = state.fovFillColor,
		BackgroundTransparency = 1 - (state.fovFillStrength / 100),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 2,
	}, aimOverlay)
	UI.corner(fovFillFrame, 9999)

	local silentFovFillFrame = UI.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(440, 440),
		BackgroundColor3 = state.silentFovFillColor,
		BackgroundTransparency = 1 - (state.silentFovFillStrength / 100),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 2,
	}, aimOverlay)
	UI.corner(silentFovFillFrame, 9999)

	local outlineBySegList = {}
	local BLACK = Color3.new(0, 0, 0)

	local fovRingOutline = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(360, 360), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
	UI.corner(fovRingOutline, 9999)
	local fovRingOutlineStroke = UI.stroke(fovRingOutline, BLACK, 4.4, 0)

	local fovRing = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(360, 360), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)
	UI.corner(fovRing, 9999)
	local fovRingStroke = UI.stroke(fovRing, state.fovColor, 1.6, 0)

	local silentFovRingOutline = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(440, 440), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
	UI.corner(silentFovRingOutline, 9999)
	local silentFovRingOutlineStroke = UI.stroke(silentFovRingOutline, BLACK, 4.4, 0)

	local silentFovRing = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(440, 440), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)
	UI.corner(silentFovRing, 9999)
	local silentFovRingStroke = UI.stroke(silentFovRing, state.silentFovColor, 1.6, 0)

	-- HitScan bar (below silent FOV)
	local hitScanBar = Drawing.new("Line")
	hitScanBar.Visible = false
	hitScanBar.Thickness = 8
	hitScanBar.Color = Color3.new(0, 0, 0)
	hitScanBar.ZIndex = 6

	local hitScanFill = Drawing.new("Line")
	hitScanFill.Visible = false
	hitScanFill.Thickness = 6
	hitScanFill.Color = Color3.new(0, 0, 0)
	hitScanFill.ZIndex = 7

	aim.hitScanBar = hitScanBar
	aim.hitScanFill = hitScanFill

	local hitScanLastRoll, hitScanCanHit = 0, true

	local FOV_SEGMENTS = 48
	local fovSegFrames, silentFovSegFrames = {}, {}
	local fovSegOutlines, silentFovSegOutlines = {}, {}
	for i = 1, FOV_SEGMENTS do
		local os1 = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BLACK, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
		UI.corner(os1, 3)
		fovSegOutlines[i] = os1
		local seg = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = state.fovColor, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)
		UI.corner(seg, 2)
		fovSegFrames[i] = seg

		local os2 = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BLACK, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
		UI.corner(os2, 3)
		silentFovSegOutlines[i] = os2
		local sSeg = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = state.silentFovColor, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)
		UI.corner(sSeg, 2)
		silentFovSegFrames[i] = sSeg
	end
	outlineBySegList[fovSegFrames] = { ring = fovRingOutline, ringStroke = fovRingOutlineStroke, segs = fovSegOutlines }
	outlineBySegList[silentFovSegFrames] = { ring = silentFovRingOutline, ringStroke = silentFovRingOutlineStroke, segs = silentFovSegOutlines }

	local snaplineOutline = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Env.BLACK, BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
	local snaplineFrame = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = state.aimSnaplineColor, BackgroundTransparency = 0.1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)
	local silentSnaplineOutline = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Env.BLACK, BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, aimOverlay)
	local silentSnaplineFrame = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = state.silentSnaplineColor, BackgroundTransparency = 0.1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, aimOverlay)

	aim.overlay = aimOverlay

	function aim.isEngaged()
		if Runtime.unloaded or not state.aimbot then return false end
		return aim.bindActive == true
	end

	function aim.rmbCircleBoostTarget()
		if not state.rmbFovBoost then return 1 end
		local char = Env.lp.Character
		if not char or not char:FindFirstChildOfClass("Tool") then return 1 end
		if not Services.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return 1 end
		return 2
	end

	local function getAimOriginScreen(cam)
		if state.aimMode == "Mouse" then
			local mPos = Services.UIS:GetMouseLocation()
			return Vector2.new(mPos.X, mPos.Y)
		end
		local vp = cam.ViewportSize
		return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	end

	local function getSilentOriginScreen(cam)
		local mPos = Services.UIS:GetMouseLocation()
		if mPos.X == 0 and mPos.Y == 0 and cam then
			return Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		end
		return Vector2.new(mPos.X, mPos.Y)
	end

	local function hasForceField(model)
		return model and model:FindFirstChildOfClass("ForceField") ~= nil
	end

	local function resolveTargetPart(model, preferred)
		if not model then return nil end
		if preferred == "Smart" then
			return model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart")
		elseif preferred == "Torso" then
			return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
		elseif preferred == "HumanoidRootPart" then
			return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
		end
		return model:FindFirstChild(preferred or "Head") or model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	end

	local function buildMasterTargets()
		local now = os.clock()
		if (now - aim.lastScan) < 0.10 then return aim.masterCache end
		aim.lastScan = now
		table.clear(aim.masterCache)

		local myChar = Env.lp.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

		for _, p in ipairs(Services.Players:GetPlayers()) do
			if p ~= Env.lp and p.Character and p.Character.Parent then
				local hum = p.Character:FindFirstChildOfClass("Humanoid")
				local aimPart = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
				local root = p.Character:FindFirstChild("HumanoidRootPart") or aimPart
				if hum and hum.Health > 0 and aimPart and aimPart:IsA("BasePart") then
					aim.masterCache[#aim.masterCache + 1] = {
						player = p, model = p.Character, part = aimPart, root = root, hum = hum,
						label = p.DisplayName, isNpc = false,
						dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0,
					}
				end
			end
		end

		for _, inst in ipairs(workspace:GetChildren()) do
			if inst:IsA("Model") and inst ~= myChar and Services.Players:GetPlayerFromCharacter(inst) == nil then
				local hum = inst:FindFirstChildOfClass("Humanoid")
				local aimPart = inst:FindFirstChild("Head") or inst:FindFirstChild("HumanoidRootPart")
				local root = inst:FindFirstChild("HumanoidRootPart") or aimPart
				if hum and hum.Health > 0 and aimPart and aimPart:IsA("BasePart") then
					aim.masterCache[#aim.masterCache + 1] = {
						player = nil, model = inst, part = aimPart, root = root, hum = hum,
						label = inst.Name ~= "" and inst.Name or "NPC", isNpc = true,
						dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0,
					}
				end
			end
		end

		return aim.masterCache
	end

	local function refreshTargetsCache(teamCheck, npcCheck, ignoreFF)
		local master = buildMasterTargets()
		table.clear(aim.targetsCache)
		for _, c in ipairs(master) do
			local sameTeam = teamCheck and c.player and isSameTeam(c.player)
			local blockedByFF = ignoreFF and hasForceField(c.model)
			if not sameTeam and not blockedByFF then
				aim.targetsCache[#aim.targetsCache + 1] = c
			end
		end
		return aim.targetsCache
	end

	local function isTargetVisible(cam, part, model, enabled)
		if not enabled then return true end
		if not cam or not part then return false end
		local now = os.clock()
		if (now - aim.lastVisScan) > 0.06 then
			aim.lastVisScan = now
			table.clear(aim.visCache)
		elseif aim.visCache[model] ~= nil then
			return aim.visCache[model]
		end

		local origin = cam.CFrame.Position
		local delta = part.Position - origin
		if delta.Magnitude < 0.5 then
			aim.visCache[model] = true
			return true
		end

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = Env.lp.Character and { Env.lp.Character } or {}
		local res = workspace:Raycast(origin, delta, params)
		local visible = (not res) or (model and res.Instance:IsDescendantOf(model)) or false
		aim.visCache[model] = visible
		return visible
	end

	--[[ Ballistic auto-calibration -------------------------------------------
	     A separate profile is kept for every equipped weapon:
	       1) BulletSpeed / BulletDrop (GravityFactor) are read from the weapon
	          settings & attributes -> works from the very first shot;
	       2) real fired projectiles are measured with os.clock() timestamps:
	          y(t) = c + b*t + a*t^2 -> gravity = -2*a, XZ slope -> speed;
	          non-ballistic (curving/homing/bouncing) shots are rejected;
	       3) median of the last shots overrides settings when they disagree or
	          are missing, so each gun is tuned automatically.                  ]]
	local UP = Vector3.new(0, 1, 0)
	local ballistic = {
		profiles = {},
		activeKey = "_unarmed",
		lastStatus = "Auto: calibrating...",
	}

	local function ballMedian(list)
		local n = #list
		if n == 0 then return nil end
		local s = {}
		for i = 1, n do s[i] = list[i] end
		table.sort(s)
		if n % 2 == 1 then return s[(n + 1) / 2] end
		return (s[n / 2] + s[n / 2 + 1]) * 0.5
	end

	local function currentTool()
		local char = Env.lp.Character
		return char and char:FindFirstChildOfClass("Tool") or nil
	end

	local function getProfile(key)
		local p = ballistic.profiles[key]
		if not p then
			p = {
				speedSamples = {}, gravitySamples = {},
				settingsSpeed = nil, settingsGravity = nil, settingsAt = 0,
				shots = 0,
			}
			ballistic.profiles[key] = p
		end
		return p
	end

	local BALLISTIC_SPEED_KEYS = { "BulletSpeed", "ProjectileSpeed", "BulletVelocity", "MuzzleVelocity", "Velocity", "Speed" }
	local BALLISTIC_DROP_KEYS = { "GravityFactor", "GravityMultiplier", "BulletGravity", "ProjectileGravity", "BulletDrop", "Drop", "Gravity" }

	local function readSettingsBallistics(tool)
		local speed, gravity, settings = nil, nil, nil
		if tool then
			local ok = pcall(function()
				settings = recoilCtrl and recoilCtrl.findSettings and recoilCtrl.findSettings(tool)
			end)
			if not ok then settings = nil end
		end
		local worldG = workspace.Gravity or 196.2
		local function checkPair(get)
			for _, k in ipairs(BALLISTIC_SPEED_KEYS) do
				local v = tonumber(get(k))
				if v and v >= 30 and v <= 5000 then speed = v; break end
			end
			for _, k in ipairs(BALLISTIC_DROP_KEYS) do
				local v = tonumber(get(k))
				if v and v >= 0 and v <= 20 then gravity = v * worldG; break
				elseif v and v > 20 and v <= 1000 then gravity = v; break end
			end
		end
		if type(settings) == "table" then checkPair(function(k) return settings[k] end) end
		if tool then
			pcall(function()
				if not speed or not gravity then checkPair(function(k) return tool:GetAttribute(k) end) end
			end)
		end
		return speed, gravity
	end

	local function refreshSettings(tool)
		local key = tool and tool:GetFullName() or "_unarmed"
		local p = getProfile(key)
		local ss, sg = readSettingsBallistics(tool)
		if ss or sg then
			p.settingsSpeed = ss or p.settingsSpeed
			p.settingsGravity = sg or p.settingsGravity
			p.settingsAt = os.clock()
		end
		ballistic.activeKey = key
		return p
	end

	-- Returns true when the measurement is accepted (tracker retries otherwise)
	function aim.observeBullet(hist, times)
		if not hist or not times or #hist < 6 or #times ~= #hist then return false end
		local n = #hist
		local t0 = times[1]
		local span = times[n] - t0
		if span < 0.05 or span > 4 then return false end

		local s1, s2, s3, s4 = 0, 0, 0, 0
		local sy, sty, st2y = 0, 0, 0
		local sx, stx, sz, stz = 0, 0, 0, 0
		for i = 1, n do
			local t = times[i] - t0
			local p = hist[i]
			local t2 = t * t
			s1 += t; s2 += t2; s3 += t2 * t; s4 += t2 * t2
			sy += p.Y; sty += t * p.Y; st2y += t2 * p.Y
			sx += p.X; stx += t * p.X
			sz += p.Z; stz += t * p.Z
		end

		-- Least squares: y = c + b*t + a*t^2 (gravity = -2*a)
		local M = {
			{ n, s1, s2, sy },
			{ s1, s2, s3, sty },
			{ s2, s3, s4, st2y },
		}
		for col = 1, 3 do
			local piv = col
			for r = col + 1, 3 do
				if math.abs(M[r][col]) > math.abs(M[piv][col]) then piv = r end
			end
			if math.abs(M[piv][col]) < 1e-9 then return false end
			M[col], M[piv] = M[piv], M[col]
			local div = M[col][col]
			for c = col, 4 do M[col][c] /= div end
			for r = 1, 3 do
				if r ~= col then
					local f = M[r][col]
					if f ~= 0 then
						for c = col, 4 do M[r][c] -= f * M[col][c] end
					end
				end
			end
		end
		local c, b, a = M[1][4], M[2][4], M[3][4]
		local gravity = -2 * a
		if gravity ~= gravity or gravity < -5 or gravity > 1000 then return false end
		if gravity < 0 then gravity = 0 end

		-- XZ linear velocity is constant for a ballistic projectile
		local meanT = s1 / n
		local denom = s2 - n * meanT * meanT
		if denom <= 1e-9 then return false end
		local vx = (stx - sx * meanT) / denom
		local vz = (stz - sz * meanT) / denom
		local sh = math.sqrt(vx * vx + vz * vz)
		if sh ~= sh or sh < 30 or sh > 5000 then return false end
		local speed = math.sqrt(sh * sh + b * b)
		if speed ~= speed or speed < 30 or speed > 5000 then return false end

		-- Reject homing / bouncing / accelerating projectiles
		local maxRes = 0
		for i = 1, n do
			local t = times[i] - t0
			local err = math.abs(hist[i].Y - (c + b * t + a * t * t))
			if err > maxRes then maxRes = err end
		end
		if maxRes > math.max(3, sh * span * 0.04) then return false end

		local tool = currentTool()
		local p = refreshSettings(tool)
		p.shots += 1
		p.speedSamples[#p.speedSamples + 1] = speed
		p.gravitySamples[#p.gravitySamples + 1] = gravity
		if #p.speedSamples > 10 then table.remove(p.speedSamples, 1) end
		if #p.gravitySamples > 10 then table.remove(p.gravitySamples, 1) end
		ballistic.lastStatus = string.format("Measured %s: %.0f st/s, g=%.0f (%d)",
			tool and tool.Name or "bullet", speed, gravity, p.shots)
		return true
	end

	function aim.resetBallistics()
		local tool = currentTool()
		ballistic.profiles[tool and tool:GetFullName() or "_unarmed"] = nil
		if tool and recoilCtrl and recoilCtrl.settingsCache then recoilCtrl.settingsCache[tool] = nil end
		refreshSettings(tool)
		ballistic.lastStatus = "Auto: recalibrating..."
	end

	function aim.getBallisticStatus()
		return ballistic.lastStatus
	end

	local function getBallistics()
		local tool = currentTool()
		local key = tool and tool:GetFullName() or "_unarmed"
		if ballistic.activeKey ~= key then refreshSettings(tool) end
		local p = getProfile(key)

		local speed = tonumber(state.ballisticSpeed) or 300
		local gravity = tonumber(state.ballisticDrop) or 45
		if speed < 10 then speed = 10 end
		if gravity < 0 then gravity = 0 end
		local source = "Manual"

		if state.ballisticAuto then
			if not p.settingsSpeed and not p.settingsGravity and (p.settingsAt == 0 or os.clock() - p.settingsAt > 0.5) then
				refreshSettings(tool)
			end
			local ss, sg = p.settingsSpeed, p.settingsGravity
			if ss then speed = ss end
			if sg then gravity = sg end
			if ss or sg then source = "Settings" end

			local ms = ballMedian(p.speedSamples)
			local mg = ballMedian(p.gravitySamples)
			-- Two consistent flat shots prove the gun has no drop (hitscan / flat
			-- projectile). Also: with Auto ON we never invent drop from the manual
			-- slider — unknown gravity means aim straight until real shots prove it.
			local flatLimit = (#p.gravitySamples >= 3) and 8 or 3
			if mg and #p.gravitySamples >= 2 and mg < flatLimit then
				gravity = 0
				p.settingsGravity = 0
				source = "Bullets"
			else
				if not sg then gravity = 0; source = (ss and "Settings" or "Calibrating") end
				-- Settings win until >=2 real shots consistently disagree (or settings are absent)
				if ms and (#p.speedSamples >= 2 or not ss) then
					if not (ss and math.abs(ms - ss) / ss <= 0.15) then speed = ms; source = "Bullets" end
				end
				if mg and (#p.gravitySamples >= 2 or not sg) then
					gravity = mg; source = "Bullets"
				end
			end
			if gravity < flatLimit then gravity = 0 end

			if gravity == 0 then
				ballistic.lastStatus = string.format("%s | %.0f st/s | Flat | %s",
					tool and tool.Name or "Idle", speed, source == "Calibrating" and "Calibrating (aim straight)" or source)
			elseif source == "Settings" then
				ballistic.lastStatus = string.format("%s | %.0f st/s | g=%.0f | Settings",
					tool and tool.Name or "Idle", speed, gravity)
			elseif source == "Bullets" then
				ballistic.lastStatus = string.format("%s | %.0f st/s | g=%.0f | Bullets (%d)",
					tool and tool.Name or "Idle", speed, gravity, #p.speedSamples)
			else
				ballistic.lastStatus = string.format("%s | %.0f st/s | g=%.0f | Calibrating",
					tool and tool.Name or "Idle", speed, gravity)
			end
		else
			ballistic.lastStatus = string.format("Manual | %.0f st/s | g=%.0f", speed, gravity)
		end
		return speed, gravity
	end

	local function solveFlightTime(origin, targetPos, targetVel, speed, gravity, maxTime)
		local D = targetPos - origin
		local dist = D.Magnitude
		if dist < 0.1 then return 0.001, true end
		local maxT = math.max(maxTime or 6, 0.5)

		local function residual(t)
			local u = D / t + targetVel + 0.5 * gravity * t * UP
			return u.Magnitude - speed
		end

		local lo = math.max(dist / speed * 0.001, 1e-4)
		if residual(lo) <= 0 then return lo, true end

		-- Scan upwards for the first + -> - crossing: smallest positive root
		-- is the flat/direct trajectory (also works for targets moving towards us).
		local prevT = lo
		local t = math.min(prevT * 1.25, maxT)
		while true do
			if residual(t) <= 0 then
				for _ = 1, 30 do
					local mid = (prevT + t) * 0.5
					if residual(mid) > 0 then prevT = mid else t = mid end
				end
				return t, true
			end
			if t >= maxT then break end
			prevT = t
			t = math.min(t * 1.25, maxT)
		end

		-- No physical solution (out of range): caller must NOT add drop
		return math.min(dist / speed, maxT), false
	end

	function aim.solvePrediction(origin, part, root, powerPct)
		if not part then return nil end
		local targetPos = part.Position
		local power = math.clamp((tonumber(powerPct) or 0) / 100, 0, 2)
		if power <= 0 or not origin then
			return {
				aimPos = targetPos,
				launchVel = origin and (targetPos - origin) or Vector3.zero,
				flightTime = 0, drop = 0, lead = Vector3.zero,
				targetFuturePos = targetPos, speed = 0, gravity = 0, origin = origin,
			}
		end
		-- In auto mode the calibrated gun profile supplies the exact solution;
		-- ignore the manual power slider so drop is always fully compensated.
		if state.ballisticAuto then power = 1 end

		local speed, gravity = getBallistics()
		local ok, vel = pcall(function() return root and root.AssemblyLinearVelocity end)
		local rawVel = (ok and typeof(vel) == "Vector3") and vel or Vector3.zero
		if rawVel.Magnitude < 2 then rawVel = Vector3.zero end -- ignore idle physics jitter
		local targetVel = rawVel * power
		local effGravity = (state.ballisticAuto and gravity < 8) and 0 or (gravity * power)
		local dist = (targetPos - origin).Magnitude
		local maxT = tonumber(state.ballisticMaxTime) or 6

		local t, valid = solveFlightTime(origin, targetPos, targetVel, speed, effGravity, maxT)
		local futurePos = targetPos + targetVel * t
		if valid then
			-- Verify the root really corresponds to this bullet speed
			local uSolve = (futurePos - origin) / math.max(t, 1e-4) + 0.5 * effGravity * t * UP
			if math.abs(uSolve.Magnitude - speed) > speed * 0.03 then valid = false end
		end

		local drop, aimPos = 0, nil
		if valid then
			drop = 0.5 * effGravity * t * t
			local maxDrop = math.max(2, dist * 0.3) -- never lift absurdly high
			if drop > maxDrop then drop = maxDrop end
			aimPos = futurePos + drop * UP
		else
			-- Out of range / no physical solution: flat lead only, no invented lift
			t = dist / math.max(speed, 10)
			futurePos = targetPos + targetVel * t
			aimPos = futurePos
		end

		-- Dead zone: skip pointless micro-corrections (close range, flat guns,
		-- stationary targets) and aim directly at the target.
		local offset = aimPos - targetPos
		local minCorrection = math.max(1.5, dist * 0.004) -- ~0.23 deg
		if offset.Magnitude < minCorrection then
			aimPos = targetPos
			futurePos = targetPos
			drop = 0
			t = dist / math.max(speed, 10)
			offset = Vector3.zero
		end

		local maxOffset = math.max(120, dist * 0.75)
		if offset.Magnitude > maxOffset then
			aimPos = targetPos + offset.Unit * maxOffset
		end
		local launchVel = (aimPos - origin) / math.max(t, 1e-4)
		local drawGravity = t > 0 and (2 * drop / (t * t)) or 0

		return {
			aimPos = aimPos,
			launchVel = launchVel,
			flightTime = t,
			drop = drop,
			lead = futurePos - targetPos,
			targetFuturePos = futurePos,
			speed = speed,
			gravity = drawGravity,
			origin = origin,
		}
	end

	function aim.getAimPoint(cam, part, root)
		if not part then return nil end
		if not state.aimPrediction or not cam then return part.Position end
		local sol = aim.solvePrediction(cam.CFrame.Position, part, root, state.aimPredictionPower)
		return sol and sol.aimPos or part.Position
	end

	function aim.findBestAimTarget(cam)
		if not cam then return nil end
		local origin2D = getAimOriginScreen(cam)
		local best, bestDist2D = nil, state.fovRadius * (aim.circleBoost or 1)

		for _, c in ipairs(refreshTargetsCache(state.aimTeamCheck, state.aimNpcCheck, false)) do
			if c.part and c.part.Parent and c.hum and c.hum.Health > 0 then
				local vpPt, onScreen = cam:WorldToViewportPoint(c.part.Position)
				if onScreen and vpPt.Z > 0.1 then
					local sp = Vector2.new(vpPt.X, vpPt.Y)
					local d2d = (sp - origin2D).Magnitude
					if d2d <= bestDist2D and isTargetVisible(cam, c.part, c.model, state.aimVisibleCheck) then
						local sol
						if state.aimPrediction then
							sol = aim.solvePrediction(cam.CFrame.Position, c.part, c.root, state.aimPredictionPower)
						end
						local aimPoint = sol and sol.aimPos or c.part.Position
						bestDist2D = d2d
						best = {
							player = c.player, model = c.model, part = c.part, root = c.root, hum = c.hum,
							label = c.label, isNpc = c.isNpc, dist = c.dist, screenPos = sp,
							aimPos = aimPoint, ballistics = sol,
						}
					end
				end
			end
		end
		return best
	end

	function aim.findBestSilentTarget(cam)
		if not cam or not state.silentAim then return nil end
		local origin2D = getSilentOriginScreen(cam)
		local best, bestDist2D = nil, state.silentFov * (aim.circleBoost or 1)

		for _, c in ipairs(refreshTargetsCache(state.silentTeamCheck, state.silentNpcCheck, state.silentIgnoreForceField)) do
			if c.model and c.model.Parent and c.hum and c.hum.Health > 0 then
				local chosenPart = resolveTargetPart(c.model, state.silentTargetPart) or c.part
				if chosenPart and chosenPart.Parent then
					local vpPt, onScreen = cam:WorldToViewportPoint(chosenPart.Position)
					if onScreen and vpPt.Z > 0.1 then
						local maxD = state.silentMaxDistance or math.huge
						if c.dist <= maxD then
							local sp = Vector2.new(vpPt.X, vpPt.Y)
							local d2d = (sp - origin2D).Magnitude
							if d2d <= bestDist2D and isTargetVisible(cam, chosenPart, c.model, state.silentVisibleCheck) then
								local sol
								if state.silentPrediction then
									sol = aim.solvePrediction(cam.CFrame.Position, chosenPart, c.root, state.silentPredictionPower)
								end
								bestDist2D = d2d
								best = {
									player = c.player, model = c.model, part = chosenPart, root = c.root, hum = c.hum,
									label = c.label, isNpc = c.isNpc, dist = c.dist, screenPos = sp,
									aimPos = sol and sol.aimPos or chosenPart.Position, ballistics = sol,
								}
							end
						end
					end
				end
			end
		end
		return best
	end

	local function getSilentAimDirection(originPos)
		local t = aim.silentTarget
		if not state.silentAim or not t or not t.part or not t.part.Parent then return nil end
		local hc = math.clamp(state.silentHitChance or 100, 0, 100)
		if hc <= 0 or (hc < 100 and math.random(1, 100) > hc) then return nil end
		local aimPos = t.aimPos or t.part.Position
		if state.silentPrediction and originPos then
			local sol = aim.solvePrediction(originPos, t.part, t.root, state.silentPredictionPower)
			if sol then aimPos = sol.aimPos end
		end
		local delta = aimPos - originPos
		if delta.Magnitude < 1e-4 then return nil end
		return delta.Unit, aimPos
	end

	rawset(_G, "NW_SilentAim", {
		getDirection = getSilentAimDirection,
		getTarget = function() return aim.silentTarget end,
	})

	function aim.applyToTarget(cam, target, dt)
		if not cam or not target or not target.part then return end
		local targetPos = target.aimPos or target.part.Position
		local s = math.clamp(state.aimSmoothness, 0, 100)
		local alpha
		if s <= 0 then
			alpha = 1
		else
			local strength = 1.2 + ((1 - (s / 100)) ^ 1.65) * 28.0
			alpha = math.clamp(1 - math.exp(-strength * math.max(dt, 0.001)), 0.004, 1)
		end

		if state.aimMode == "Mouse" then
			local vp = cam.ViewportSize
			local vpPt, onScreen = cam:WorldToViewportPoint(targetPos)
			local mouseLocked = Services.UIS.MouseBehavior ~= Enum.MouseBehavior.Default
			if onScreen and vpPt.Z > 0.1 and mouseLocked and type(mousemoverel) == "function" then
				local dx = math.clamp((vpPt.X - vp.X * 0.5) * alpha, -80, 80)
				local dy = math.clamp((vpPt.Y - vp.Y * 0.5) * alpha, -80, 80)
				if math.abs(dx) > 0.15 or math.abs(dy) > 0.15 then pcall(mousemoverel, dx, dy) end
				return
			end
		end

		local desiredCF = CFrame.lookAt(cam.CFrame.Position, targetPos)
		cam.CFrame = alpha >= 0.999 and desiredCF or cam.CFrame:Lerp(desiredCF, alpha)
	end

	local function renderCircleRing(origin2D, radius, col, style, rotate, speed, angleRefName, segList, fillFrame, fillEnabled, fillCol, fillStrength, dt, ringFrame, ringStroke, rainbow, outlineEnabled, outlineStrength)
		aim[angleRefName] = rotate and ((aim[angleRefName] + speed * math.max(dt, 0.001)) % 360) or 0
		local baseRad = math.rad(aim[angleRefName])

		local hue = (os.clock() * 0.35) % 1
		if rainbow then
			col = Color3.fromHSV(hue, 1, 1)
			fillCol = col
		end

		local out = outlineBySegList[segList]
		local oExtra = math.clamp(tonumber(outlineStrength) or 1, 0.5, 12)
		if out then
			local showRingOut = (outlineEnabled and style == 1)
			out.ring.Visible = showRingOut
			if showRingOut then
				out.ring.Position = UDim2.fromOffset(origin2D.X, origin2D.Y)
				out.ring.Size = UDim2.fromOffset(radius * 2, radius * 2)
				out.ringStroke.Thickness = 1.6 + oExtra
			end
			for i = 1, FOV_SEGMENTS do out.segs[i].Visible = false end
		end

		fillFrame.Visible = fillEnabled
		if fillEnabled then
			fillFrame.Position = UDim2.fromOffset(origin2D.X, origin2D.Y)
			fillFrame.Size = UDim2.fromOffset(radius * 2, radius * 2)
			fillFrame.BackgroundColor3 = fillCol
			fillFrame.BackgroundTransparency = math.clamp(1 - (fillStrength / 100), 0.05, 0.95)
		end

		if ringFrame then
			local useRing = (style == 1)
			ringFrame.Visible = useRing
			if useRing then
				ringFrame.Position = UDim2.fromOffset(origin2D.X, origin2D.Y)
				ringFrame.Size = UDim2.fromOffset(radius * 2, radius * 2)
				if ringStroke then ringStroke.Color = col end
			end
		end

		local stepAngle = (math.pi * 2) / FOV_SEGMENTS
		local chordLen = 2 * radius * math.sin(stepAngle * 0.5)
		for i = 1, FOV_SEGMENTS do
			local seg = segList[i]
			local visibleSeg, segLen, segThick, segCol = true, math.max(chordLen + 1.2, 2), 1.6, col
			if style == 1 then
				visibleSeg = rotate and (i == 1)
				if visibleSeg then
					segLen, segThick, segCol = math.max(chordLen * 2.2, 10), 3.2, col
				end
			elseif style == 2 then
				segLen, segThick = 3.6, 3.6
			elseif style == 3 then
				visibleSeg = (i % 2 == 1)
				segLen, segThick = math.max(chordLen * 0.72, 4), 1.8
			end
			seg.Visible = visibleSeg
			if visibleSeg then
				local ang = baseRad + (i - 1) * stepAngle
				if rainbow then
					seg.BackgroundColor3 = Color3.fromHSV((hue + (i - 1) / FOV_SEGMENTS) % 1, 1, 1)
				else
					seg.BackgroundColor3 = segCol
				end
				seg.Size = UDim2.fromOffset(segLen, segThick)
				seg.Position = UDim2.fromOffset(origin2D.X + math.cos(ang) * radius, origin2D.Y + math.sin(ang) * radius)
				seg.Rotation = math.deg(ang + math.pi * 0.5)
				if outlineEnabled and out then
					local oSeg = out.segs[i]
					oSeg.Visible = true
					oSeg.Size = UDim2.fromOffset(segLen + oExtra, segThick + oExtra)
					oSeg.Position = seg.Position
					oSeg.Rotation = seg.Rotation
				end
			end
		end
	end

	local function hideCircleRing(segList, fillFrame, ringFrame)
		fillFrame.Visible = false
		if ringFrame then ringFrame.Visible = false end
		local out = outlineBySegList[segList]
		if out then
			out.ring.Visible = false
			for i = 1, FOV_SEGMENTS do out.segs[i].Visible = false end
		end
		for i = 1, FOV_SEGMENTS do segList[i].Visible = false end
	end

	local function updateLineFrame(lineFrame, origin2D, targetPos2D, col, thickness)
		local diff = targetPos2D - origin2D
		local dist2d = diff.Magnitude
		lineFrame.Visible = dist2d > 2
		if dist2d > 2 then
			lineFrame.BackgroundColor3 = col
			lineFrame.Size = UDim2.fromOffset(dist2d, thickness or 1.8)
			lineFrame.Position = UDim2.fromOffset((origin2D.X + targetPos2D.X) * 0.5, (origin2D.Y + targetPos2D.Y) * 0.5)
			lineFrame.Rotation = math.deg(math.atan2(diff.Y, diff.X))
		end
	end

	local function silentCanHit(cam, t)
		if not t or not t.part or not t.part.Parent then return false end
		if not t.hum or t.hum.Health <= 0 then return false end
		if (state.silentHitChance or 100) <= 0 then return false end
		return isTargetVisible(cam, t.part, t.model, true)
	end

	-- shared hit-chance roll: the HitScan bar and the real shot use the same result
	local hitRollAt, hitRollOk = 0, true
	function aim.rollHitChance()
		local now = os.clock()
		if now - hitRollAt > 0.05 then
			hitRollAt = now
			local hc = math.clamp(state.silentHitChance or 100, 0, 100)
			hitRollOk = hc >= 100 or (hc > 0 and math.random(1, 100) <= hc)
		end
		return hitRollOk
	end

	-- Predicted bullet trajectory overlay: parabolic arc, future target position,
	-- and the vertical lift needed to compensate bullet drop.
	local TRAJ_SEGMENTS = 28
	local trajOutline, trajLines = {}, {}
	for i = 1, TRAJ_SEGMENTS do
		local o = Drawing.new("Line"); o.Visible = false; o.Thickness = 3; o.Color = Env.BLACK; o.ZIndex = 5
		local l = Drawing.new("Line"); l.Visible = false; l.Thickness = 1.6; l.Color = state.ballisticTrajectoryColor; l.ZIndex = 6
		trajOutline[i], trajLines[i] = o, l
	end
	local trajLift = Drawing.new("Line"); trajLift.Visible = false; trajLift.Thickness = 1.2; trajLift.Color = state.ballisticTrajectoryColor; trajLift.ZIndex = 6
	local trajImpact = Drawing.new("Circle"); trajImpact.Visible = false; trajImpact.Radius = 3.5; trajImpact.NumSides = 16; trajImpact.Thickness = 1.4; trajImpact.Color = state.ballisticTrajectoryColor; trajImpact.ZIndex = 7
	local trajAim = Drawing.new("Circle"); trajAim.Visible = false; trajAim.Radius = 4.5; trajAim.NumSides = 16; trajAim.Thickness = 1.8; trajAim.Color = state.ballisticTrajectoryColor; trajAim.ZIndex = 7
	local trajStatus = Drawing.new("Text")
	pcall(function()
		trajStatus.Visible = false; trajStatus.Size = 14; trajStatus.Center = true
		trajStatus.Outline = true; trajStatus.ZIndex = 8; trajStatus.Color = state.ballisticTrajectoryColor
	end)

	local function hideTrajectory()
		for i = 1, TRAJ_SEGMENTS do trajOutline[i].Visible = false; trajLines[i].Visible = false end
		trajLift.Visible = false; trajImpact.Visible = false; trajAim.Visible = false
	end

	local function updateStatus(cam)
		if Runtime.unloaded or not state.ballisticShowStatus or not cam then
			pcall(function() trajStatus.Visible = false end)
			return
		end
		pcall(function()
			trajStatus.Text = aim.getBallisticStatus() or ""
			trajStatus.Color = state.ballisticTrajectoryColor
			trajStatus.Position = Vector2.new(cam.ViewportSize.X * 0.5, 46)
			trajStatus.Visible = true
		end)
	end

	function aim.updateTrajectory(cam)
		updateStatus(cam)
		if Runtime.unloaded or not state.ballisticShowTrajectory or not cam then hideTrajectory(); return end
		local t = aim.currentTarget or aim.silentTarget
		if not t or not t.part or not t.part.Parent then hideTrajectory(); return end
		local origin = cam.CFrame.Position
		local power = (aim.currentTarget == t)
			and (state.aimPrediction and state.aimPredictionPower or 0)
			or (state.silentPrediction and state.silentPredictionPower or 0)
		local sol = aim.solvePrediction(origin, t.part, t.root, power)
		if not sol or power <= 0 then hideTrajectory(); return end
		local u, T, g = sol.launchVel, sol.flightTime, sol.gravity
		if not u or T <= 0 then hideTrajectory(); return end

		local prevVp, prevOk = nil, false
		for i = 0, TRAJ_SEGMENTS do
			local tau = T * (i / TRAJ_SEGMENTS)
			local pos = origin + u * tau - 0.5 * g * tau * tau * UP
			local vp, onScreen = cam:WorldToViewportPoint(pos)
			local ok = onScreen and vp.Z > 0
			if i > 0 then
				if prevOk and ok then
					local oLine, lLine = trajOutline[i], trajLines[i]
					local alpha = 0.9 - 0.55 * (i / TRAJ_SEGMENTS)
					oLine.From = Vector2.new(prevVp.X, prevVp.Y); oLine.To = Vector2.new(vp.X, vp.Y)
					lLine.From = oLine.From; lLine.To = oLine.To
					oLine.Transparency = alpha; lLine.Transparency = alpha
					oLine.Color = Env.BLACK; lLine.Color = state.ballisticTrajectoryColor
					oLine.Visible = true; lLine.Visible = true
				else
					trajOutline[i].Visible = false; trajLines[i].Visible = false
				end
			end
			prevVp, prevOk = vp, ok
		end

		local vpAim, okAim = cam:WorldToViewportPoint(sol.aimPos)
		local vpImpact, okImpact = cam:WorldToViewportPoint(sol.targetFuturePos)
		trajAim.Visible = okAim and vpAim.Z > 0
		if trajAim.Visible then
			trajAim.Position = Vector2.new(vpAim.X, vpAim.Y)
			trajAim.Color = state.ballisticTrajectoryColor
		end
		trajImpact.Visible = okImpact and vpImpact.Z > 0
		if trajImpact.Visible then
			trajImpact.Position = Vector2.new(vpImpact.X, vpImpact.Y)
			trajImpact.Color = state.ballisticTrajectoryColor
		end
		trajLift.Visible = trajAim.Visible and trajImpact.Visible
		if trajLift.Visible then
			trajLift.From = trajImpact.Position; trajLift.To = trajAim.Position
			trajLift.Color = state.ballisticTrajectoryColor
			trajLift.Transparency = 0.45
		end
	end

	function aim.cleanupTrajectory()
		for i = 1, TRAJ_SEGMENTS do pcall(function() trajOutline[i]:Remove(); trajLines[i]:Remove() end) end
		for _, d in ipairs({ trajLift, trajImpact, trajAim, trajStatus }) do pcall(function() d:Remove() end) end
	end

	function aim.updateFovAndSnapline(cam, aimTarget, silentTarget, dt)
		local boostTarget = Runtime.unloaded and 1 or aim.rmbCircleBoostTarget()
		aim.circleBoost = (aim.circleBoost or 1) + (boostTarget - (aim.circleBoost or 1)) * math.clamp(math.max(dt or 1/60, 0) * 16, 0, 1)
		if math.abs(boostTarget - aim.circleBoost) < 0.002 then aim.circleBoost = boostTarget end
		local effAimFov = state.fovRadius * aim.circleBoost
		local effSilentFov = state.silentFov * aim.circleBoost

		local showAimFovNow = (not Runtime.unloaded) and state.showFov and (cam ~= nil)
		local showSilentFovNow = (not Runtime.unloaded) and state.silentAim and state.silentShowFov and (cam ~= nil)
		local showSnapNow = (not Runtime.unloaded) and state.aimbot and state.aimSnapline and (aimTarget ~= nil) and (aimTarget.screenPos ~= nil) and (cam ~= nil)
		local showSilentSnapNow = (not Runtime.unloaded) and state.silentAim and state.silentSnapline and (silentTarget ~= nil) and (silentTarget.screenPos ~= nil) and (cam ~= nil) and silentCanHit(cam, silentTarget)
		local showHitScanNow = (not Runtime.unloaded) and state.hitScan and state.silentAim and (cam ~= nil)

		if not showAimFovNow and not showSilentFovNow and not showSnapNow and not showSilentSnapNow and not showHitScanNow then
			aimOverlay.Visible = false
			aim.hitScanBar.Visible = false
			aim.hitScanFill.Visible = false
			return
		end

		aimOverlay.Visible = true

		if showAimFovNow then
			renderCircleRing(
				getAimOriginScreen(cam), effAimFov, state.fovColor, state.fovStyle,
				state.fovRotate, state.fovRotateSpeed, "fovAngleDeg", fovSegFrames,
				fovFillFrame, state.fovFilled, state.fovFillColor, state.fovFillStrength, dt,
				fovRing, fovRingStroke, state.fovRainbow, state.fovOutline, state.fovOutlineStrength
			)
		else
			hideCircleRing(fovSegFrames, fovFillFrame, fovRing)
		end

		if showSilentFovNow then
			renderCircleRing(
				getSilentOriginScreen(cam), effSilentFov, state.silentFovColor, 1,
				state.silentFovRotate, state.silentFovRotateSpeed, "silentFovAngleDeg", silentFovSegFrames,
				silentFovFillFrame, state.silentFovFilled, state.silentFovFillColor, state.silentFovFillStrength, dt,
				silentFovRing, silentFovRingStroke, state.silentFovRainbow, state.silentFovOutline, state.silentFovOutlineStrength
			)
		else
			hideCircleRing(silentFovSegFrames, silentFovFillFrame, silentFovRing)
		end

		if showSnapNow then
			local o = getAimOriginScreen(cam)
			updateLineFrame(snaplineOutline, o, aimTarget.screenPos, Env.BLACK, 2.8)
			updateLineFrame(snaplineFrame, o, aimTarget.screenPos, state.aimSnaplineColor, 1.2)
		else
			snaplineOutline.Visible = false
			snaplineFrame.Visible = false
		end

		if showSilentSnapNow then
			local o = getSilentOriginScreen(cam)
			updateLineFrame(silentSnaplineOutline, o, silentTarget.screenPos, Env.BLACK, 3.4)
			updateLineFrame(silentSnaplineFrame, o, silentTarget.screenPos, state.silentSnaplineColor, 1.6)
		else
			silentSnaplineOutline.Visible = false
			silentSnaplineFrame.Visible = false
		end

		-- HitScan bar below silent FOV: green fill = the shot will register, black = it won't
		if showHitScanNow then
			local now = os.clock()
			if now - hitScanLastRoll > 0.05 then
				hitScanLastRoll = now
				local hasTarget = silentTarget ~= nil and silentTarget.part ~= nil and silentTarget.part.Parent ~= nil
					and silentTarget.hum ~= nil and silentTarget.hum.Health > 0
					and (silentTarget.dist or 0) <= (state.silentMaxDistance or math.huge)
					and silentCanHit(cam, silentTarget)
				hitScanCanHit = hasTarget and aim.rollHitChance()
			end

			local o = getSilentOriginScreen(cam)
			local by = o.Y + (state.silentShowFov and effSilentFov or 40) + 22
			local bw = 160
			local hc = math.clamp(state.silentHitChance or 100, 0, 100)
			local fillLen = hitScanCanHit and (bw * (hc / 100)) or 0

			aim.hitScanBar.Visible = true
			aim.hitScanBar.From = Vector2.new(o.X - bw * 0.5, by)
			aim.hitScanBar.To = Vector2.new(o.X + bw * 0.5, by)
			aim.hitScanBar.Color = Color3.new(0, 0, 0)

			aim.hitScanFill.Visible = fillLen > 0.5
			aim.hitScanFill.From = Vector2.new(o.X - bw * 0.5 + 1, by)
			aim.hitScanFill.To = Vector2.new(o.X - bw * 0.5 + fillLen - 1, by)
			aim.hitScanFill.Color = state.hitScanColor
		else
			aim.hitScanBar.Visible = false
			aim.hitScanFill.Visible = false
		end
	end
end

---------------------------------------------------------------- Silent Aim hooks (real redirection)
do
	local hookMeta = type(hookmetamethod) == "function" and hookmetamethod or nil
	local checkCaller = type(checkcaller) == "function" and checkcaller or nil
	local getNamecall = type(getnamecallmethod) == "function" and getnamecallmethod or nil

	local function hasTarget()
		local t = aim.silentTarget
		return state.silentAim and t ~= nil and t.part ~= nil and t.part.Parent ~= nil
	end

	local function hitRoll()
		return aim.rollHitChance()
	end

	local function isWeaponRemote(name)
		name = string.lower(name or "")
		for _, bad in ipairs({ "door", "open", "close", "interact", "prompt", "unlock", "pickup", "take", "use", "equip", "reload" }) do
			if name:find(bad, 1, true) then return false end
		end
		for _, good in ipairs({ "gunfire", "weaponfire", "shoot", "fire", "bullet", "projectile", "bow", "hitscan" }) do
			if name:find(good, 1, true) then return true end
		end
		return false
	end

	local function rewriteArgs(args)
		local t = aim.silentTarget
		if not t or not t.part then return args end
		local targetPos = t.aimPos or t.part.Position
		local cam = workspace.CurrentCamera

		local bigIdx, smallIdx = {}, {}
		for i = 1, #args do
			local v = args[i]
			if typeof(v) == "Vector3" then
				if v.Magnitude > 2 then
					bigIdx[#bigIdx + 1] = i
				else
					smallIdx[#smallIdx + 1] = i
				end
			end
		end

		-- Prefer the shot origin the game sent (a large Vector3 argument) so the
		-- direction is correct from the muzzle, not only from the camera.
		local origin = cam and cam.CFrame.Position or targetPos
		if #bigIdx > 0 and #smallIdx > 0 then
			origin = args[bigIdx[1]]
		end
		if state.silentPrediction then
			local sol = aim.solvePrediction(origin, t.part, t.root, state.silentPredictionPower)
			if sol then targetPos = sol.aimPos end
		end
		local delta = targetPos - origin
		if delta.Magnitude < 1e-3 then return args end
		local dir = delta.Unit

		for _, i in ipairs(smallIdx) do
			local mag = args[i].Magnitude
			if mag < 1e-4 then mag = 1 end
			args[i] = dir * mag
		end
		-- (origin, direction * speed): keep the speed, fix the direction
		if #smallIdx == 0 and #bigIdx >= 2 then
			args[bigIdx[2]] = dir * args[bigIdx[2]].Magnitude
		end

		for i = 1, #args do
			local v = args[i]
			if typeof(v) == "CFrame" then
				args[i] = CFrame.lookAt(v.Position, targetPos)
			end
		end
		return args
	end

	aim.hooks = {}
	if hookMeta then
		local okHooks = pcall(function()
			local oldNamecall
			oldNamecall = hookMeta(game, "__namecall", function(self, ...)
				local method = getNamecall and getNamecall() or nil
				if method == "FireServer" and hasTarget() and hitRoll()
					and typeof(self) == "Instance" and self.ClassName == "RemoteEvent" and isWeaponRemote(self.Name) then
					if checkCaller and checkCaller() then return oldNamecall(self, ...) end
					local args = { ... }
					return oldNamecall(self, table.unpack(rewriteArgs(args)))
				end
				return oldNamecall(self, ...)
			end)
			aim.hooks.namecall = oldNamecall

			local mouse = Env.lp:GetMouse()
			local oldIndex
			oldIndex = hookMeta(game, "__index", function(self, key)
				if self == mouse and hasTarget() and (key == "Hit" or key == "Target" or key == "UnitRay") then
					if checkCaller and checkCaller() then return oldIndex(self, key) end
					local t = aim.silentTarget
					local targetPos = t.aimPos or t.part.Position
					local cam = workspace.CurrentCamera
					if state.silentPrediction and cam then
						local sol = aim.solvePrediction(cam.CFrame.Position, t.part, t.root, state.silentPredictionPower)
						if sol then targetPos = sol.aimPos end
					end
					if key == "Hit" then return CFrame.new(targetPos) end
					if key == "Target" then return t.part end
					if key == "UnitRay" then
						local origin = cam and cam.CFrame.Position or targetPos
						local delta = targetPos - origin
						if delta.Magnitude > 1e-3 then
							-- full length so the ray still reaches far-away targets
							return Ray.new(origin, delta.Unit * (delta.Magnitude + 100))
						end
					end
				end
				return oldIndex(self, key)
			end)
			aim.hooks.index = oldIndex
		end)
		if not okHooks then
			warn("[NeverWIN] silent aim hooks unavailable on this executor")
		end
	end
end

---------------------------------------------------------------- Fly Engine
local flyCtrl = {
	char = nil,
	root = nil,
	plat = nil,
}

do
	local function bindFlyCharacter(char)
		flyCtrl.char = char
		flyCtrl.root = char and char:FindFirstChild("HumanoidRootPart") or nil
		if char and not flyCtrl.root then
			task.spawn(function()
				local hrp = char:WaitForChild("HumanoidRootPart", 10)
				if not Runtime.unloaded and flyCtrl.char == char then
					flyCtrl.root = hrp
				end
			end)
		end
	end

	if Env.lp.Character then bindFlyCharacter(Env.lp.Character) end
	trackConn(Env.lp.CharacterAdded:Connect(function(char)
		if Runtime.unloaded then return end
		if flyCtrl.plat then flyCtrl.plat:Destroy(); flyCtrl.plat = nil end
		state.fly = false
		bindFlyCharacter(char)
	end))

	function flyCtrl.setState(enabled, syncToggleUI)
		if Runtime.unloaded then enabled = false end
		local r = flyCtrl.root or (Env.lp.Character and Env.lp.Character:FindFirstChild("HumanoidRootPart"))
		if enabled and not r then enabled = false end

		state.fly = enabled

		if enabled then
			if flyCtrl.plat and flyCtrl.plat.Parent then flyCtrl.plat:Destroy(); flyCtrl.plat = nil end
			local plat = Instance.new("Part")
			plat.Name = "NW_FlyPlat"
			plat.Size = Vector3.new(8, 1, 8)
			plat.Transparency = 1
			plat.Anchored = true
			plat.CanCollide = true
			plat.Parent = workspace
			plat.CFrame = r.CFrame * CFrame.new(0, -3.5, 0)
			flyCtrl.plat = plat
		else
			if flyCtrl.plat then flyCtrl.plat:Destroy(); flyCtrl.plat = nil end
			if r and r.Parent then
				task.spawn(function()
					local bv = Instance.new("BodyVelocity")
					bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
					bv.Velocity = Vector3.zero
					bv.Parent = r
					task.wait(0.2)
					if bv and bv.Parent then bv:Destroy() end
				end)
			end
		end
	end

	trackConn(Services.RunService.Heartbeat:Connect(function()
		if Runtime.unloaded or not state.fly then return end
		local r = flyCtrl.root or (Env.lp.Character and Env.lp.Character:FindFirstChild("HumanoidRootPart"))
		local plat = flyCtrl.plat
		local camObj = workspace.CurrentCamera
		if not r or not plat or not plat.Parent or not camObj then return end

		local camCF = camObj.CFrame
		local dir = Vector3.zero
		if Services.UIS:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
		if Services.UIS:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
		if Services.UIS:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
		if Services.UIS:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end

		local stepSpeed = state.flySpeed / 10
		local newPos = plat.Position
		if dir.Magnitude > 0 then newPos = plat.Position + (dir * stepSpeed) end

		local camLook = camCF.LookVector
		plat.CFrame = CFrame.new(newPos, newPos + Vector3.new(camLook.X, 0, camLook.Z))
		r.CFrame = plat.CFrame * CFrame.new(0, 3.5, 0)
		r.Velocity = Vector3.zero
	end))
end

---------------------------------------------------------------- FreeCam Engine
local fcCtrl = {
	active = false,
	pos = Vector3.zero,
	yaw = 0,
	pitch = 0,
	savedCamType = nil,
	savedMouseBehavior = nil,
	savedMouseIcon = nil,
	savedAnchors = {},
	hiddenGuis = {},
}

do
	local fcHud = UI.new("Frame", {
		Name = "FreeCamHud",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(290, 28),
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 150,
		Active = false,
	}, gui)
	UI.corner(fcHud, 8)
	UI.stroke(fcHud, Env.WHITE, 1, 0.35)
	UI.text(fcHud, "FREECAM · WASD + Q/E · MOUSE LOOK · SHIFT SLOW", 11, Env.WHITE, Enum.Font.GothamBold, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Env.Center).ZIndex = 151

	trackConn(Services.UIS.InputChanged:Connect(function(input)
		if Runtime.unloaded or not fcCtrl.active then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		local sens = 0.25
		fcCtrl.yaw = fcCtrl.yaw - math.rad(input.Delta.X * sens)
		fcCtrl.pitch = math.clamp(fcCtrl.pitch - math.rad(input.Delta.Y * sens), math.rad(-89), math.rad(89))
	end))

	function fcCtrl.setAnchors(freeze)
		if freeze then
			table.clear(fcCtrl.savedAnchors)
			local char = Env.lp.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") and (part.Name == "HumanoidRootPart" or part.Name == "UpperTorso" or part.Name == "LowerTorso" or part.Name == "Torso" or part.Name == "Head") then
						fcCtrl.savedAnchors[part] = part.Anchored
						pcall(function()
							part.Anchored = true
							part.AssemblyLinearVelocity = Vector3.zero
							part.AssemblyAngularVelocity = Vector3.zero
						end)
					end
				end
			end
		else
			for part, wasAnchored in pairs(fcCtrl.savedAnchors) do
				if part and part.Parent then
					pcall(function() part.Anchored = wasAnchored end)
				end
			end
			table.clear(fcCtrl.savedAnchors)
		end
	end

	local function setHiddenGuis(hide)
		if hide then
			table.clear(fcCtrl.hiddenGuis)
			local pg = Env.lp:FindFirstChildOfClass("PlayerGui")
			if pg then
				for _, g in ipairs(pg:GetChildren()) do
					if g:IsA("ScreenGui") and g ~= gui and g.Enabled then
						fcCtrl.hiddenGuis[#fcCtrl.hiddenGuis + 1] = g
						g.Enabled = false
					end
				end
			end
		else
			for _, g in ipairs(fcCtrl.hiddenGuis) do
				if g and g.Parent then pcall(function() g.Enabled = true end) end
			end
			table.clear(fcCtrl.hiddenGuis)
		end
	end

	function fcCtrl.setState(enabled, syncToggleUI)
		if Runtime.unloaded then enabled = false end
		local camObj = workspace.CurrentCamera
		if enabled and not camObj then enabled = false end

		state.freeCam = enabled

		if enabled and not fcCtrl.active then
			fcCtrl.active = true
			fcCtrl.savedCamType = camObj.CameraType
			fcCtrl.savedMouseBehavior = Services.UIS.MouseBehavior
			fcCtrl.savedMouseIcon = Services.UIS.MouseIconEnabled

			local look = camObj.CFrame.LookVector
			fcCtrl.pitch = math.asin(math.clamp(look.Y, -0.99, 0.99))
			fcCtrl.yaw = math.atan2(-look.X, -look.Z)
			fcCtrl.pos = camObj.CFrame.Position

			camObj.CameraType = Enum.CameraType.Scriptable
			camObj.CFrame = CFrame.new(fcCtrl.pos) * CFrame.fromEulerAnglesYXZ(fcCtrl.pitch, fcCtrl.yaw, 0)

			if state.freeCamFreezeChar then fcCtrl.setAnchors(true) end
			if state.freeCamHideGui then setHiddenGuis(true) end
			fcHud.Visible = true
		elseif not enabled and fcCtrl.active then
			fcCtrl.active = false
			fcHud.Visible = false
			fcCtrl.setAnchors(false)
			setHiddenGuis(false)

			local curCam = workspace.CurrentCamera
			if curCam then curCam.CameraType = fcCtrl.savedCamType or Enum.CameraType.Custom end
			pcall(function()
				Services.UIS.MouseBehavior = fcCtrl.savedMouseBehavior or Enum.MouseBehavior.Default
				Services.UIS.MouseIconEnabled = fcCtrl.savedMouseIcon ~= false
			end)
			fcCtrl.savedCamType = nil
			fcCtrl.savedMouseBehavior = nil
			fcCtrl.savedMouseIcon = nil
		end
	end

	trackConn(Env.lp.CharacterAdded:Connect(function()
		if Runtime.unloaded then return end
		if fcCtrl.active and state.freeCamFreezeChar then
			task.defer(function()
				if not Runtime.unloaded and fcCtrl.active and state.freeCamFreezeChar then fcCtrl.setAnchors(true) end
			end)
		end
	end))
end

---------------------------------------------------------------- CustomSky & CustomViewModel Engines
local skyCtrl = {
	presets = {
		{ name = "Galaxy", id = "138820118883293", color = Env.WHITE },
		{ name = "Black", id = "911025794", color = Env.WHITE },
		{ name = "Purple void", id = "239322099", color = Env.WHITE },
	},
	faces = { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" },
	ourSky = nil,
	activeFaces = nil,
	originals = {},
	fogOrig = nil,
	atmoOrig = {},
	cache = {},
	setStatus = function() end,
}

do
	local function resolveFaces(id)
		if skyCtrl.cache[id] then return skyCtrl.cache[id] end
		local asset = "rbxassetid://" .. id
		local faces = {}
		for _, f in ipairs(skyCtrl.faces) do faces[f] = asset end
		local ok, objs = pcall(function() return game:GetObjects(asset) end)
		if ok and objs and objs[1] then
			local o = objs[1]
			if o:IsA("Sky") then
				for _, f in ipairs(skyCtrl.faces) do faces[f] = o["Skybox" .. f] end
			elseif o:IsA("Decal") or o:IsA("Texture") then
				for _, f in ipairs(skyCtrl.faces) do faces[f] = o.Texture end
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
				for _, f in ipairs(skyCtrl.faces) do faces[f] = o.Image end
			end
			pcall(function() o:Destroy() end)
		end
		skyCtrl.cache[id] = faces
		return faces
	end

	local function stashOriginals()
		for _, v in ipairs(Services.Lighting:GetChildren()) do
			if v:IsA("Sky") and v ~= skyCtrl.ourSky then
				table.insert(skyCtrl.originals, v)
				v.Parent = nil
			end
		end
	end

	local function buildSky(faces)
		if skyCtrl.ourSky then skyCtrl.ourSky:Destroy(); skyCtrl.ourSky = nil end
		local s = Instance.new("Sky")
		s.Name = "NW_Sky"
		for _, f in ipairs(skyCtrl.faces) do s["Skybox" .. f] = faces[f] end
		s.StarCount = 3000
		s.CelestialBodiesShown = not state.skyHideSunMoon
		s.Parent = Services.Lighting
		skyCtrl.ourSky = s
	end

	function skyCtrl.applyId(id, presetName)
		if Runtime.unloaded or not state.customSky then return end
		state.skySelectedId = tostring(id)
		state.skySelectedName = presetName
		skyCtrl.setStatus("Loading " .. id .. "...")
		task.spawn(function()
			local faces = resolveFaces(state.skySelectedId)
			if Runtime.unloaded or not state.customSky then return end
			skyCtrl.activeFaces = faces
			stashOriginals()
			buildSky(faces)
			skyCtrl.setStatus("Active sky: " .. state.skySelectedId)
		end)
	end

	local function killAtmo(a)
		if not skyCtrl.atmoOrig[a] then
			skyCtrl.atmoOrig[a] = { Density = a.Density, Haze = a.Haze, Glare = a.Glare }
		end
		a.Density = 0; a.Haze = 0; a.Glare = 0
	end

	function skyCtrl.setNoFog(on)
		state.skyNoFog = on
		if on then
			if not skyCtrl.fogOrig then skyCtrl.fogOrig = { Services.Lighting.FogStart, Services.Lighting.FogEnd } end
			Services.Lighting.FogEnd = 1e6
			for _, v in ipairs(Services.Lighting:GetChildren()) do
				if v:IsA("Atmosphere") then killAtmo(v) end
			end
		else
			if skyCtrl.fogOrig then
				Services.Lighting.FogStart, Services.Lighting.FogEnd = skyCtrl.fogOrig[1], skyCtrl.fogOrig[2]
				skyCtrl.fogOrig = nil
			end
			for a, o in pairs(skyCtrl.atmoOrig) do
				if a and a.Parent then a.Density, a.Haze, a.Glare = o.Density, o.Haze, o.Glare end
			end
			skyCtrl.atmoOrig = {}
		end
	end

	function skyCtrl.reset()
		skyCtrl.activeFaces = nil
		if skyCtrl.ourSky then skyCtrl.ourSky:Destroy(); skyCtrl.ourSky = nil end
		for _, v in ipairs(skyCtrl.originals) do
			if v then v.Parent = Services.Lighting end
		end
		table.clear(skyCtrl.originals)
		if state.skyNoFog then skyCtrl.setNoFog(false); state.skyNoFog = false end
		skyCtrl.setStatus("Default sky")
	end

	function skyCtrl.setEnabled(enabled)
		state.customSky = enabled
		if enabled then
			if state.skyTimeFreeze then Services.Lighting.ClockTime = state.skyTimeValue end
			if state.skyNoFog then skyCtrl.setNoFog(true) end
			skyCtrl.applyId(state.skySelectedId, state.skySelectedName)
		else
			skyCtrl.reset()
		end
	end

	trackConn(Services.Lighting.ChildAdded:Connect(function(child)
		if Runtime.unloaded then return end
		if state.customSky and skyCtrl.activeFaces and child:IsA("Sky") and child ~= skyCtrl.ourSky then
			task.defer(function()
				if not Runtime.unloaded and state.customSky then
					table.insert(skyCtrl.originals, child); child.Parent = nil
				end
			end)
		end
		if state.customSky and state.skyNoFog and child:IsA("Atmosphere") then
			task.defer(function() if not Runtime.unloaded and state.customSky then killAtmo(child) end end)
		end
	end))

	trackConn(Services.RunService.Heartbeat:Connect(function()
		if Runtime.unloaded or not state.customSky then return end
		if state.skyTimeFreeze and Services.Lighting.ClockTime ~= state.skyTimeValue then Services.Lighting.ClockTime = state.skyTimeValue end
		if state.skyNoFog and Services.Lighting.FogEnd < 1e6 then Services.Lighting.FogEnd = 1e6 end
		if skyCtrl.activeFaces and (not skyCtrl.ourSky or skyCtrl.ourSky.Parent ~= Services.Lighting) then buildSky(skyCtrl.activeFaces) end
	end))
end

local vmCtrl = {
	modes = { "Auto", "CameraVM", "CharArms" },
	armMotors = { ["Right Shoulder"] = true, ["Left Shoulder"] = true, ["RightShoulder"] = true, ["LeftShoulder"] = true },
	charMotorBases = setmetatable({}, { __mode = "k" }),
	vmMotorBases = setmetatable({}, { __mode = "k" }),
	lastStatus = "",
	setStatus = function() end,
}

do
	local function isVmModelWithParts(inst)
		if not inst or not inst:IsA("Model") then return false end
		if Services.Players:GetPlayerFromCharacter(inst) then return false end
		return inst:FindFirstChildWhichIsA("BasePart", true) ~= nil
	end

	local function findExternalViewModels(cam)
		local found = {}
		if not cam then return found end
		for _, ch in ipairs(cam:GetDescendants()) do
			if isVmModelWithParts(ch) then
				local n = ch.Name:lower()
				if n:find("viewmodel") or n:find("arms") or n:find("vm") or n:find("rig") then
					table.insert(found, ch)
				end
			end
		end
		return found
	end

	local function captureAndApplyMotorOffset(motor, cache, offset)
		if not motor or not motor.Parent then return end
		if cache[motor] == nil then cache[motor] = motor.C0 end
		pcall(function() motor.C0 = cache[motor] * offset end)
	end

	local function restoreMotorCache(cache)
		for motor, baseC0 in pairs(cache) do
			if motor and motor.Parent then pcall(function() motor.C0 = baseC0 end) end
		end
	end

	function vmCtrl.restoreTransforms()
		restoreMotorCache(vmCtrl.charMotorBases)
		restoreMotorCache(vmCtrl.vmMotorBases)
	end

	function vmCtrl.step()
		if Runtime.unloaded or not state.customViewModel then return end
		local cam = workspace.CurrentCamera
		local mode = vmCtrl.modes[state.vmModeIdx] or "Auto"
		local x = math.clamp(tonumber(state.vmX) or 0, -5, 5)
		local y = math.clamp(tonumber(state.vmY) or 0, -5, 5)
		local z = math.clamp(tonumber(state.vmZ) or 0, -5, 5)
		local offset = CFrame.new(x, y, z)
		local txt, foundAny = "Nothing found", false

		vmCtrl.restoreTransforms()

		if mode ~= "CameraVM" and Env.lp.Character then
			local motors = {}
			for _, m in ipairs(Env.lp.Character:GetDescendants()) do
				if m:IsA("Motor6D") and vmCtrl.armMotors[m.Name] then table.insert(motors, m) end
			end
			if #motors > 0 then
				for _, m in ipairs(motors) do captureAndApplyMotorOffset(m, vmCtrl.charMotorBases, offset) end
				txt, foundAny = "CharArms (Motor6D)", true
			end
		end

		if mode ~= "CharArms" then
			local vms = findExternalViewModels(cam)
			if #vms > 0 then
				local names = {}
				for _, m in ipairs(vms) do
					table.insert(names, m.Name)
					local root = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)
					for _, desc in ipairs(m:GetDescendants()) do
						if desc:IsA("Motor6D") and (not root or desc.Part0 == root) then
							captureAndApplyMotorOffset(desc, vmCtrl.vmMotorBases, offset)
						end
					end
				end
				txt = (foundAny and (txt .. " | ") or "") .. "VM: " .. table.concat(names, ", ")
				foundAny = true
			end
		end

		if txt ~= vmCtrl.lastStatus then
			vmCtrl.lastStatus = txt
			vmCtrl.setStatus(txt, foundAny)
		end
	end
end

---------------------------------------------------------------- Speedhack Engine
do
	local cfg = {
		ForceSprintEnabled = false,
		BaseSpeed = 65,
		DescentSpeedBoost = 35,
		MaxSpeed = 115,
		MinSpeed = 22,
		DecayRate = 14,
		JumpBoost = 4,
		AirHoldTime = 0.65,
		FallVelocity = -7,
		SprintSpeed = 18,
		ActivationKeys = { Enum.KeyCode.C, Enum.KeyCode.LeftShift },
	}
	local shCurrentSpeed, shAirTimer = cfg.BaseSpeed, 0

	local function getRoot()
		local customMiddle = workspace:FindFirstChild("Const")
			and workspace.Const:FindFirstChild("Ignore")
			and workspace.Const.Ignore:FindFirstChild("LocalCharacter")
			and workspace.Const.Ignore.LocalCharacter:FindFirstChild("Middle")
		if customMiddle then return customMiddle end
		local char = Env.lp.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function getMoveDir()
		local camObj = workspace.CurrentCamera
		if not camObj then return Vector3.zero end
		local look = camObj.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude == 0 then return Vector3.zero end
		flatLook = flatLook.Unit
		local right = Vector3.new(-flatLook.Z, 0, flatLook.X)
		local dir = Vector3.zero
		if Services.UIS:IsKeyDown(Enum.KeyCode.W) then dir += flatLook end
		if Services.UIS:IsKeyDown(Enum.KeyCode.S) then dir -= flatLook end
		if Services.UIS:IsKeyDown(Enum.KeyCode.D) then dir += right end
		if Services.UIS:IsKeyDown(Enum.KeyCode.A) then dir -= right end
		return dir.Magnitude > 0 and dir.Unit or Vector3.zero
	end

	local function isComboHeld()
		for _, key in ipairs(cfg.ActivationKeys) do
			if not Services.UIS:IsKeyDown(key) then return false end
		end
		return true
	end

	trackConn(Services.RunService.RenderStepped:Connect(function(delta)
		if Runtime.unloaded or not state.speedhack then shCurrentSpeed, shAirTimer = cfg.BaseSpeed, 0; return end
		local root = getRoot()
		if not root then return end
		local direction = getMoveDir()
		if isComboHeld() then
			if shAirTimer == 0 and cfg.JumpBoost > 0 then root.CFrame = root.CFrame + Vector3.new(0, cfg.JumpBoost, 0) end
			local isDescending = (shAirTimer >= cfg.AirHoldTime) or (root.AssemblyLinearVelocity.Y < -0.2)
			if isDescending then
				shCurrentSpeed = math.clamp(shCurrentSpeed + delta * cfg.DescentSpeedBoost * 2.5, cfg.MinSpeed, cfg.MaxSpeed)
			else
				shCurrentSpeed = math.clamp(shCurrentSpeed - delta * cfg.DecayRate, cfg.MinSpeed, cfg.BaseSpeed)
			end
			local targetY = shAirTimer < cfg.AirHoldTime and 0 or cfg.FallVelocity
			root.AssemblyLinearVelocity = Vector3.new(direction.X * shCurrentSpeed, targetY, direction.Z * shCurrentSpeed)
			shAirTimer += delta
		else
			if cfg.ForceSprintEnabled and direction ~= Vector3.zero then
				root.AssemblyLinearVelocity = Vector3.new(direction.X * cfg.SprintSpeed, root.AssemblyLinearVelocity.Y, direction.Z * cfg.SprintSpeed)
			end
			shCurrentSpeed, shAirTimer = cfg.BaseSpeed, 0
		end
	end))
end

---------------------------------------------------------------- Local, HitSound & Self Chams
local hitCtrl = {
	presets = {
		{ name = "neverlose.cc", id = "139452805868562", badge = "NL" },
		{ name = "bonk", id = "5682262154", badge = "BK" },
		{ name = "Rust", id = "138750331387064", badge = "RS" },
	},
	currentSound = nil,
	lastGlobalPlay = 0,
	lastLocalAttack = 0,
	recentPlayerHit = setmetatable({}, { __mode = "k" }),
	lastPlayerSound = setmetatable({}, { __mode = "k" }),
}

local chamsSelfCtrl = {
	savedProps = setmetatable({}, { __mode = "k" }),
	presets = {
		{ name = "ForceField", material = Enum.Material.ForceField, transparency = 0.15 },
		{ name = "Neon Glow", material = Enum.Material.Neon, transparency = 0.25 },
		{ name = "Smooth Matte", material = Enum.Material.SmoothPlastic, transparency = 0.05 },
		{ name = "Glass", material = Enum.Material.Glass, transparency = 0.45 },
		{ name = "Ghost", material = Enum.Material.SmoothPlastic, transparency = 0.75 },
	},
}

do
	function hitCtrl.clearSounds()
		if hitCtrl.currentSound then
			local s = hitCtrl.currentSound
			hitCtrl.currentSound = nil
			pcall(function() s:Stop(); s:Destroy() end)
		end
	end

	function hitCtrl.play(customStyle, targetPlayer)
		if Runtime.unloaded then return end
		local now = os.clock()
		if not customStyle then
			if (now - hitCtrl.lastGlobalPlay) < 0.14 then return end
			if targetPlayer and (now - (hitCtrl.lastPlayerSound[targetPlayer] or 0)) < 0.22 then return end
			hitCtrl.lastGlobalPlay = now
			if targetPlayer then hitCtrl.lastPlayerSound[targetPlayer] = now end
		end
		hitCtrl.clearSounds()
		local preset = hitCtrl.presets[customStyle or state.hitSoundStyle] or hitCtrl.presets[1]
		local sound = Instance.new("Sound")
		sound.Name = "NW_HitSound"
		sound.SoundId = "rbxassetid://" .. tostring(preset.id)
		sound.Volume = 1
		sound.Looped = false
		sound.Parent = Services.SoundService
		hitCtrl.currentSound = sound
		sound.Ended:Connect(function()
			if hitCtrl.currentSound == sound then hitCtrl.currentSound = nil end
			if sound and sound.Parent then sound:Destroy() end
		end)
		sound:Play()
		task.delay(3, function()
			if hitCtrl.currentSound == sound then hitCtrl.currentSound = nil end
			if sound and sound.Parent then sound:Destroy() end
		end)
	end

	local function isDamageFromLocalPlayer(player, char, hum)
		local now = os.clock()
		for _, container in ipairs({ hum, char }) do
			if container then
				for _, tagName in ipairs({ "creator", "Creator", "DamageCreator", "LastAttacker", "Attacker", "Killer" }) do
					local tag = container:FindFirstChild(tagName)
					if tag then
						if tag:IsA("ObjectValue") then
							if tag.Value == Env.lp or (Env.lp.Character and tag.Value == Env.lp.Character) then return true
							elseif tag.Value ~= nil then return false end
						elseif tag:IsA("StringValue") then
							if tag.Value == Env.lp.Name or tag.Value == Env.lp.DisplayName then return true
							elseif tag.Value ~= "" then return false end
						elseif tag:IsA("IntValue") or tag:IsA("NumberValue") then
							if tag.Value == Env.lp.UserId then return true
							elseif tag.Value ~= 0 then return false end
						end
					end
				end
				for _, attrName in ipairs({ "LastAttacker", "Attacker", "DamageCreator", "LastHitBy" }) do
					local attr = container:GetAttribute(attrName)
					if attr ~= nil then
						if attr == Env.lp.Name or attr == Env.lp.DisplayName or attr == Env.lp.UserId then return true
						elseif attr ~= "" and attr ~= 0 then return false end
					end
				end
			end
		end
		if (now - (hitCtrl.recentPlayerHit[player] or 0)) <= 0.45 then return true end
		if (now - hitCtrl.lastLocalAttack) <= 0.35 then
			local myRoot = Env.lp.Character and Env.lp.Character:FindFirstChild("HumanoidRootPart")
			local tRoot = char and char:FindFirstChild("HumanoidRootPart")
			if myRoot and tRoot then
				local delta = tRoot.Position - myRoot.Position
				local dist = delta.Magnitude
				local camObj = workspace.CurrentCamera
				local look = camObj and camObj.CFrame.LookVector or myRoot.CFrame.LookVector
				if dist <= 16 and (dist < 1 or delta.Unit:Dot(look) > 0.35) then return true end
				if camObj and delta.Magnitude > 0.1 and delta.Unit:Dot(camObj.CFrame.LookVector) > 0.96 then return true end
			end
		end
		return false
	end

	local watchedHumanoids = setmetatable({}, { __mode = "k" })
	local function hookPlayerHealthHits(player)
		if player == Env.lp then return end
		local function attachChar(char)
			if not char then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local function bindHum(h)
				if not h or watchedHumanoids[h] then return end
				watchedHumanoids[h] = true
				local prevHp = h.Health
				trackConn(h.HealthChanged:Connect(function(newHp)
					if Runtime.unloaded or not state.hitSound then prevHp = newHp; return end
					if newHp < prevHp and (prevHp - newHp) >= 0.5 then
						if isDamageFromLocalPlayer(player, char, h) then
							hitCtrl.recentPlayerHit[player] = 0
							hitCtrl.play(nil, player)
						end
					end
					prevHp = newHp
				end))
			end
			if hum then bindHum(hum) end
			trackConn(char.ChildAdded:Connect(function(child) if child:IsA("Humanoid") then bindHum(child) end end))
		end
		if player.Character then attachChar(player.Character) end
		trackConn(player.CharacterAdded:Connect(attachChar))
	end

	for _, plr in ipairs(Services.Players:GetPlayers()) do hookPlayerHealthHits(plr) end
	trackConn(Services.Players.PlayerAdded:Connect(hookPlayerHealthHits))

	trackConn(Services.UIS.InputBegan:Connect(function(input, gameProcessed)
		if Runtime.unloaded or gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local char = Env.lp.Character
			if char then
				for _, child in ipairs(char:GetChildren()) do
					if child:IsA("Tool") then hitCtrl.lastLocalAttack = os.clock(); break end
				end
			end
		end
	end))

	function chamsSelfCtrl.applyToPart(part)
		if Runtime.unloaded or not state.selfChams or not part:IsA("BasePart") then return end
		if not chamsSelfCtrl.savedProps[part] then
			chamsSelfCtrl.savedProps[part] = { Material = part.Material, Color = part.Color, Transparency = part.Transparency }
		end
		local preset = chamsSelfCtrl.presets[state.chamsStyle] or chamsSelfCtrl.presets[1]
		part.Material = preset.material; part.Color = state.selfChamsColor; part.Transparency = preset.transparency
	end

	function chamsSelfCtrl.restore()
		for part, props in pairs(chamsSelfCtrl.savedProps) do
			if part and part.Parent then part.Material, part.Color, part.Transparency = props.Material, props.Color, props.Transparency end
			chamsSelfCtrl.savedProps[part] = nil
		end
	end

	function chamsSelfCtrl.scanAndApply()
		if Runtime.unloaded or not state.selfChams then chamsSelfCtrl.restore(); return end
		local roots = { Env.lp.Character, workspace.CurrentCamera }
		for _, child in ipairs(workspace:GetChildren()) do
			local cam, char = workspace.CurrentCamera, Env.lp.Character
			local isVm = false
			if child and child ~= char then
				if cam and (child == cam or child:IsDescendantOf(cam)) then isVm = true
				elseif child.Parent == workspace and child:IsA("Model") then
					local lower = child.Name:lower()
					for _, kw in ipairs({ "viewmodel", "view_model", "arms", "gun", "weapon", "firstperson", "first_person" }) do
						if lower:find(kw, 1, true) then isVm = true; break end
					end
				end
			end
			if isVm then table.insert(roots, child) end
		end
		for _, root in ipairs(roots) do
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("BasePart") then chamsSelfCtrl.applyToPart(d) end
				end
			end
		end
	end

	local function hookChamsChar(char)
		if Runtime.unloaded or not char then return end
		if state.selfChams then chamsSelfCtrl.scanAndApply() end
		trackConn(char.DescendantAdded:Connect(function(desc)
			if not Runtime.unloaded and state.selfChams and desc:IsA("BasePart") then task.defer(chamsSelfCtrl.applyToPart, desc) end
		end))
	end

	if Env.lp.Character then hookChamsChar(Env.lp.Character) end
	trackConn(Env.lp.CharacterAdded:Connect(hookChamsChar))

	task.spawn(function()
		while not Runtime.unloaded do task.wait(5); if state.selfChams then chamsSelfCtrl.scanAndApply() end end
	end)
end

---------------------------------------------------------------- No Recoil & No Spread engine
recoilCtrl = {
	backup = {},
	attrBackup = {},
	reqCache = setmetatable({}, { __mode = "k" }),
	reqFailed = setmetatable({}, { __mode = "k" }),
	gcProbed = setmetatable({}, { __mode = "k" }),
	settingsCache = setmetatable({}, { __mode = "k" }),
	currentTool = nil,
	repIndex = nil,
}

do
	local RECOIL_KEYS = {
		{ "RecoilYawMult", 0 }, { "RecoilPitchMult", 0 },
		{ "RecoilAutoReturn", false }, { "RecoilCameraAutoReturn", false },
		{ "ADSRecoilMult", 0 },
		{ "HipSpreadIncreasePerShot", 0 }, { "ADSSpreadIncreasePerShot", 0 },
		{ "SpreadIncreasePerShot", 0 },
	}
	local SPREAD_KEYS = {
		{ "HipSpreadDegrees", 0 }, { "ADSSpreadDegrees", 0 },
		{ "SpreadMaxDegrees", 0 }, { "SpreadIncreasePerShot", 0 },
		{ "HipSpreadIncreasePerShot", 0 }, { "ADSSpreadIncreasePerShot", 0 },
		{ "SpreadDegrees", 0 }, { "BulletSpreadDegrees", 0 },
		{ "Spread", 0 }, { "BulletSpread", 0 },
		{ "HipFireSpread", 0 }, { "ADSInaccuracy", 0 },
		{ "HipInaccuracy", 0 }, { "Inaccuracy", 0 },
	}

	local getUpvalues = (type(getupvalues) == "function" and getupvalues)
		or (type(debug) == "table" and type(debug.getupvalues) == "function" and debug.getupvalues)
		or nil
	local getGc = type(getgc) == "function" and getgc or nil
	local isLClosure = type(islclosure) == "function" and islclosure or nil
	local isReadonly = type(isreadonly) == "function" and isreadonly or nil
	local getEnv = type(getsenv) == "function" and getsenv or nil
	local getFEnv = type(getfenv) == "function" and getfenv or nil

	local function isWeaponSettings(t)
		if type(t) ~= "table" then return false end
		return t.BulletSpeed ~= nil or t.ProjectileSpeed ~= nil or t.BulletGravity ~= nil
			or t.GravityFactor ~= nil or t.FireRateRPM ~= nil or t.HipSpreadDegrees ~= nil
			or t.RecoilPitchMult ~= nil or t.BulletDrop ~= nil or t.MaxDistance ~= nil
	end

	local function safeRequire(mod)
		if recoilCtrl.reqFailed[mod] then return nil end
		local cached = recoilCtrl.reqCache[mod]
		if cached ~= nil then return cached end
		local ok, res = pcall(require, mod)
		if ok and type(res) == "table" then
			recoilCtrl.reqCache[mod] = res
			return res
		end
		recoilCtrl.reqFailed[mod] = true
		return nil
	end

	local function inspectClosure(fn)
		if not getUpvalues then return nil end
		local ok, ups = pcall(getUpvalues, fn)
		if not ok or type(ups) ~= "table" then return nil end
		for _, uv in pairs(ups) do
			if isWeaponSettings(uv) then return uv end
		end
		return nil
	end

	local function getRepModule(name)
		if not recoilCtrl.repIndex then
			recoilCtrl.repIndex = {}
			pcall(function()
				for _, d in ipairs(Services.ReplicatedStorage:GetDescendants()) do
					if d:IsA("ModuleScript") and not recoilCtrl.repIndex[d.Name] then
						recoilCtrl.repIndex[d.Name] = d
					end
				end
			end)
		end
		return recoilCtrl.repIndex[name]
	end

	local function probeSettings(tool)
		if not tool then return nil end

		for _, modName in ipairs({ "Settings1", "Settings2", "Settings3", "Settings", "Config", "WeaponSettings" }) do
			local mod = tool:FindFirstChild(modName)
			if mod and mod:IsA("ModuleScript") then
				local s = safeRequire(mod)
				if isWeaponSettings(s) then return s end
			end
		end

		local gunScript = tool:FindFirstChild("ClientGun") or tool:FindFirstChildWhichIsA("LocalScript", true)
		if gunScript then
			local env
			if getEnv then
				local ok, r = pcall(getEnv, gunScript)
				if ok and type(r) == "table" then env = r end
			end
			if env then
				local direct = env.u3 or env.settings or env.Settings
				if isWeaponSettings(direct) then return direct end
				for _, v in pairs(env) do
					if isWeaponSettings(v) then return v end
					if type(v) == "function" then
						local s = inspectClosure(v)
						if s then return s end
					end
				end
			end
			if getGc and getUpvalues and getFEnv and not recoilCtrl.gcProbed[gunScript] then
				recoilCtrl.gcProbed[gunScript] = true
				local found
				pcall(function()
					for _, fn in ipairs(getGc(false)) do
						if found then break end
						if type(fn) == "function" and (not isLClosure or isLClosure(fn)) then
							local okE, fenv = pcall(getFEnv, fn)
							if okE and type(fenv) == "table" and rawget(fenv, "script") == gunScript then
								found = inspectClosure(fn)
							end
						end
					end
				end)
				if found then return found end
			end
		end

		local repMod = getRepModule(tool.Name)
		if repMod then
			local s = safeRequire(repMod)
			if isWeaponSettings(s) then return s end
		end

		return nil
	end

	local function findSettings(tool)
		if not tool then return nil end
		local cached = recoilCtrl.settingsCache[tool]
		if cached ~= nil then return cached end
		local s = probeSettings(tool)
		if s ~= nil then recoilCtrl.settingsCache[tool] = s end
		return s
	end
	recoilCtrl.findSettings = findSettings

	local function backupValue(tbl, key)
		local b = recoilCtrl.backup[tbl]
		if not b then
			b = {}
			recoilCtrl.backup[tbl] = b
		end
		if b[key] == nil then b[key] = tbl[key] end
		return b[key]
	end

	local function applyKeys(tbl, keys, on)
		if type(tbl) ~= "table" then return end
		if isReadonly and isReadonly(tbl) then return end
		for _, entry in ipairs(keys) do
			local key, val = entry[1], entry[2]
			if tbl[key] ~= nil then
				local orig = backupValue(tbl, key)
				local newVal = on and val or orig
				if tbl[key] ~= newVal then
					pcall(function() tbl[key] = newVal end)
				end
			end
		end
	end

	local function applyAttributes(tool, keys, on)
		if not tool then return end
		for _, entry in ipairs(keys) do
			local key, val = entry[1], entry[2]
			local ok, cur = pcall(function() return tool:GetAttribute(key) end)
			if ok and cur ~= nil then
				local b = recoilCtrl.attrBackup[tool]
				if not b then
					b = {}
					recoilCtrl.attrBackup[tool] = b
				end
				if b[key] == nil then b[key] = cur end
				pcall(function() tool:SetAttribute(key, on and val or b[key]) end)
			end
		end
	end

	function recoilCtrl.restore()
		for tbl, originals in pairs(recoilCtrl.backup) do
			if type(tbl) == "table" and not (isReadonly and isReadonly(tbl)) then
				for k, v in pairs(originals) do
					pcall(function() tbl[k] = v end)
				end
			end
		end
		table.clear(recoilCtrl.backup)
		for tool, originals in pairs(recoilCtrl.attrBackup) do
			if tool and tool.Parent then
				for k, v in pairs(originals) do
					pcall(function() tool:SetAttribute(k, v) end)
				end
			end
		end
		table.clear(recoilCtrl.attrBackup)
		recoilCtrl.currentTool = nil
	end

	function recoilCtrl.refresh()
		if Runtime.unloaded then return end
		if not state.noRecoil and not state.noSpread then
			recoilCtrl.restore()
			return
		end

		local char = Env.lp.Character
		local tool = char and char:FindFirstChildOfClass("Tool")

		if tool ~= recoilCtrl.currentTool then
			recoilCtrl.restore()
			recoilCtrl.currentTool = tool
		end
		if not tool then return end

		local settings = findSettings(tool)
		if settings then
			applyKeys(settings, RECOIL_KEYS, state.noRecoil == true)
			applyKeys(settings, SPREAD_KEYS, state.noSpread == true)
		end
		applyAttributes(tool, RECOIL_KEYS, state.noRecoil == true)
		applyAttributes(tool, SPREAD_KEYS, state.noSpread == true)
	end
end

---------------------------------------------------------------- Local helpers
local fullBrightConn = nil
local Light = Services.Lighting

local function dofullbright()
	if Runtime.unloaded or not state.fullbright then return end
	Light.Ambient = Color3.new(1, 1, 1)
	Light.ColorShift_Bottom = Color3.new(1, 1, 1)
	Light.ColorShift_Top = Color3.new(1, 1, 1)
end

local function setFullBright(enabled)
	state.fullbright = enabled
	if enabled then
		dofullbright()
		if not fullBrightConn then
			fullBrightConn = trackConn(Light.LightingChanged:Connect(dofullbright))
		end
	else
		if fullBrightConn then pcall(function() fullBrightConn:Disconnect() end); fullBrightConn = nil end
		Light.Ambient = Runtime.defaultAmbient
		Light.ColorShift_Bottom = Runtime.defaultColorShiftBottom
		Light.ColorShift_Top = Runtime.defaultColorShiftTop
	end
end

local function setRemoveGrass(enabled)
	state.removeGrass = enabled
	if type(setfflag) == "function" then
		pcall(setfflag, "FRMMinGrassDistance", enabled and "-1" or "100")
		pcall(setfflag, "FRMMaxGrassDistance", enabled and "-1" or "290")
	end
end

-- FOV is applied after the game's own camera scripts (RenderPriority.Last) using our
-- own smoothed value, so per-frame FOV resets from game scripts never cause jitter.
local fovSmooth = { overriding = false, current = nil, baseFov = 70, returnTarget = 70 }
local FOV_BIND_NAME = "NeverWinFovController"

local function applyFov(dt)
	if Runtime.unloaded then return end
	local cam = workspace.CurrentCamera
	if not cam then return end

	local zoomActive = state.zoomArmed and bindActive(binds.zoom)
	local changerActive = state.fovChanger
	local anyActive = changerActive or zoomActive
	local dtVal = math.clamp(dt or (1 / 60), 0.001, 0.1)

	if not fovSmooth.overriding and not changerActive then
		Runtime.defaultFov = cam.FieldOfView
	end

	if not anyActive then
		if fovSmooth.overriding then
			local target = fovSmooth.returnTarget or Runtime.defaultFov or 70
			local cur = fovSmooth.current or target
			cur = cur + (target - cur) * math.clamp(dtVal * 14, 0, 1)
			if math.abs(target - cur) < 0.1 then
				cam.FieldOfView = target
				fovSmooth.overriding = false
				fovSmooth.current = nil
			else
				fovSmooth.current = cur
				cam.FieldOfView = cur
			end
		end
		return
	end

	if not fovSmooth.overriding then
		fovSmooth.overriding = true
		fovSmooth.baseFov = (not changerActive) and cam.FieldOfView or (Runtime.defaultFov or cam.FieldOfView)
		fovSmooth.returnTarget = fovSmooth.baseFov
		fovSmooth.current = cam.FieldOfView
	end

	local base = changerActive and (state.fovValue or 70) or fovSmooth.baseFov
	if not changerActive then fovSmooth.returnTarget = fovSmooth.baseFov end

	local target = base
	if zoomActive then target = target / math.max(state.zoomStrength or 3, 1) end
	target = math.clamp(target, 1, 120)

	if zoomActive then
		local cur = fovSmooth.current or target
		cur = cur + (target - cur) * math.clamp(dtVal * 18, 0, 1)
		if math.abs(target - cur) < 0.05 then cur = target end
		fovSmooth.current = cur
		cam.FieldOfView = cur
	else
		fovSmooth.current = target
		cam.FieldOfView = target
	end
end

local function restoreFov()
	fovSmooth.overriding = false
	fovSmooth.current = nil
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = Runtime.defaultFov end
end

Services.RunService:BindToRenderStep(FOV_BIND_NAME, Enum.RenderPriority.Last.Value, applyFov)
trackConn({ Disconnect = function() pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, FOV_BIND_NAME) end })

trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if Runtime.unloaded then return end
	Env.camera = workspace.CurrentCamera
	if Env.camera then
		fovSmooth.overriding = false
		fovSmooth.current = nil
		Runtime.defaultFov = Env.camera.FieldOfView
	end
end))

---------------------------------------------------------------- Motion Blur
local motionBlur = { fx = nil, value = 0, lastLook = nil }
do
	function motionBlur.update(dt)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local look = cam.CFrame.LookVector
		if motionBlur.lastLook then
			local dot = math.clamp(look:Dot(motionBlur.lastLook), -1, 1)
			local speed = dt > 0 and math.deg(math.acos(dot)) / dt or 0
			local target = math.clamp(speed * 0.001, 0, 1)
			motionBlur.value += (target - motionBlur.value) * math.clamp(dt * 10, 0, 1)
		end
		motionBlur.lastLook = look

		if state.motionBlur then
			if not motionBlur.fx or not motionBlur.fx.Parent then
				local ok, fx = pcall(function()
					local b = Instance.new("BlurEffect")
					b.Name = "NW_MotionBlur"
					b.Enabled = false
					b.Parent = Services.Lighting
					return b
				end)
				motionBlur.fx = ok and fx or nil
			end
			if motionBlur.fx then
				local size = math.clamp(motionBlur.value * (state.motionBlurStrength / 100) * 40, 0, 40)
				motionBlur.fx.Size = size
				motionBlur.fx.Enabled = size > 0.2
			end
		else
			if motionBlur.fx then motionBlur.fx.Enabled = false end
			motionBlur.value = 0
		end
	end
end

local function pulseAntiAfk()
	if Runtime.unloaded or not state.antiAfk then return end
	local cf = workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new()
	pcall(function() Services.VirtualUser:CaptureController(); Services.VirtualUser:ClickButton2(Vector2.new(0, 0), cf) end)
end

trackConn(Env.lp.Idled:Connect(pulseAntiAfk))
task.spawn(function()
	while not Runtime.unloaded do task.wait(45); pulseAntiAfk() end
end)

---------------------------------------------------------------- Bullet Tracer engine
btCtrl = {
	maxHist = 240,
	templates = {},
	active = {},
	byContainer = {},
	vmFolder = nil,
}

do
	local pt = Services.ReplicatedStorage:FindFirstChild("ProjectileTemplates")
	if pt then
		for _, c in ipairs(pt:GetChildren()) do btCtrl.templates[c.Name] = true end
	end

	local function isTemplate(name)
		local base = name:match("^(.*)_Local$") or name
		return btCtrl.templates[base] == true
	end

	local function isLocalProjectile(name)
		return name:match("_Local$") ~= nil
	end

	-- Games without ProjectileTemplates still expose client-owned "_Local" bullets
	local function isKnownBulletName(name)
		if isTemplate(name) then return true end
		if not isLocalProjectile(name) then return false end
		local low = string.lower(name)
		return (low:find("bullet") or low:find("projectile") or low:find("pellet")
			or low:find("shot") or low:find("ammo") or low:find("rocket")
			or low:find("tracer") or low:find("arrow") or low:find("grenade")) ~= nil
	end

	local function isOwnBullet(name)
		return isLocalProjectile(name)
	end

	local function findContainer(inst)
		local node = inst
		while node and node ~= workspace do
			if isLocalProjectile(node.Name) then return node end
			node = node.Parent
		end
		return nil
	end

	local function getPos(root)
		if root:IsA("Model") then
			local ok, p = pcall(root.GetPivot, root)
			return (ok and p) and p.Position or nil
		end
		return root.Position
	end

	local function newLine(thickness, col)
		local l = Drawing.new("Line")
		l.Thickness = thickness; l.Color = col; l.Visible = false
		return l
	end

	local function removeEntry(entry)
		if entry.removed then return end
		entry.removed = true
		btCtrl.byContainer[entry.root] = nil
		for _, r in ipairs(entry.saved) do
			if r[1] and r[1].Parent then
				if r[2] == "t" then pcall(function() r[1].Transparency = r[3] end)
				elseif r[2] == "l" then pcall(function() r[1].Enabled = r[3] end) end
			end
		end
		for _, seg in ipairs(entry.lines) do
			seg.o.Visible = false; seg.l.Visible = false
			pcall(function() seg.o:Remove() end); pcall(function() seg.l:Remove() end)
		end
		for i, e in ipairs(btCtrl.active) do
			if e == entry then table.remove(btCtrl.active, i); break end
		end
	end

	function btCtrl.clearAll()
		local copy = table.clone(btCtrl.active)
		for _, e in ipairs(copy) do pcall(removeEntry, e) end
		table.clear(btCtrl.active); table.clear(btCtrl.byContainer)
	end

	local function registerContainer(container)
		local existing = btCtrl.byContainer[container]
		if existing then
			if container.Parent == workspace then
				existing.bornAt = os.clock()
				table.clear(existing.hist); table.clear(existing.times)
				existing.predict = false; existing.measured = false
			end
			return
		end
		while #btCtrl.active >= state.tracerMax and btCtrl.active[1] do removeEntry(btCtrl.active[1]) end

		local known = isKnownBulletName(container.Name)
		local entry = {
			root = container, hist = {}, times = {}, lines = {}, saved = {},
			bornAt = os.clock(), removed = false, predict = false,
			measured = false, isKnown = known,
		}
		if state.bulletTracer and known then
			if container:IsA("BasePart") then
				entry.saved[#entry.saved + 1] = { container, "t", container.Transparency }
				pcall(function() container.Transparency = 1 end)
			end
			for _, d in ipairs(container:GetDescendants()) do
				if d:IsA("BasePart") then
					entry.saved[#entry.saved + 1] = { d, "t", d.Transparency }
					pcall(function() d.Transparency = 1 end)
				elseif d:IsA("PointLight") then
					entry.saved[#entry.saved + 1] = { d, "l", d.Enabled }
					pcall(function() d.Enabled = false end)
				end
			end
		end
		btCtrl.byContainer[container] = entry
		btCtrl.active[#btCtrl.active + 1] = entry
	end

	local function getViewmodelFolder()
		local f = rawget(_G, "getViewmodelFolder")
		if type(f) == "function" then
			local ok, res = pcall(f)
			if ok then return res end
		end
		return nil
	end

	btCtrl.vmFolder = getViewmodelFolder()
	trackConn(workspace.DescendantAdded:Connect(function(desc)
		if Runtime.unloaded or (not state.bulletTracer and not state.ballisticAuto) then return end
		if not (desc:IsA("BasePart") or desc:IsA("Model")) then return end
		if btCtrl.vmFolder and desc:IsDescendantOf(btCtrl.vmFolder) then
			btCtrl.vmFolder = getViewmodelFolder() or btCtrl.vmFolder
			if btCtrl.vmFolder and desc:IsDescendantOf(btCtrl.vmFolder) then return end
		end
		local container = findContainer(desc)
		if container and isOwnBullet(container.Name) then pcall(registerContainer, container) end
	end))

	function btCtrl.update(now)
		if Runtime.unloaded or (not state.bulletTracer and not state.ballisticAuto) then
			if #btCtrl.active > 0 then
				local copy = table.clone(btCtrl.active)
				for _, e in ipairs(copy) do pcall(removeEntry, e) end
			end
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end

		local lineThick = math.clamp(state.tracerThickness or 2, 1, 12)
		local outThick = lineThick + 1.5
		local maxSize = math.clamp(state.tracerSize or 24, 2, btCtrl.maxHist)

		for i = #btCtrl.active, 1, -1 do
			local e = btCtrl.active[i]
			local age = now - e.bornAt
			if age >= state.tracerTime then
				removeEntry(e)
			else
				if not e.predict and e.root.Parent == workspace then
					local pos = getPos(e.root)
					if pos then
						e.hist[#e.hist + 1] = pos
						e.times[#e.times + 1] = now
						if #e.hist > btCtrl.maxHist then
							table.remove(e.hist, 1); table.remove(e.times, 1)
						end
						-- Fit a real parabola once per bullet (with real timestamps)
						if not e.measured and #e.hist >= 6 then
							local span = e.times[#e.times] - e.times[1]
							if span >= 0.05 then
								local okFit = pcall(aim.observeBullet, e.hist, e.times)
								e.measured = (okFit == true)
							end
						end
					end
				end
				if not state.bulletTracer or not e.isKnown then
					for _, seg in ipairs(e.lines) do seg.o.Visible = false; seg.l.Visible = false end
				else
					local totalPts = #e.hist
					local startIdx = math.max(1, totalPts - maxSize + 1)
					local segCount = math.max(0, totalPts - startIdx)
					while #e.lines < segCount do
						e.lines[#e.lines + 1] = { o = newLine(outThick, Env.BLACK), l = newLine(lineThick, state.tracerColor) }
					end
					local fade = 1 - (age / state.tracerTime)
					for s = 1, #e.lines do
						local seg = e.lines[s]
						if s <= segCount then
							local a, b = e.hist[startIdx + s - 1], e.hist[startIdx + s]
							local va = cam:WorldToViewportPoint(a)
							local vb = cam:WorldToViewportPoint(b)
							if va.Z > 0 and vb.Z > 0 then
								seg.o.From = Vector2.new(va.X, va.Y); seg.o.To = Vector2.new(vb.X, vb.Y)
								seg.l.From = Vector2.new(va.X, va.Y); seg.l.To = Vector2.new(vb.X, vb.Y)
								seg.o.Thickness = outThick; seg.l.Thickness = lineThick
								seg.o.Color = Env.BLACK; seg.l.Color = state.tracerColor
								seg.o.Transparency = fade; seg.l.Transparency = fade
								seg.o.Visible = true; seg.l.Visible = true
							else
								seg.o.Visible = false; seg.l.Visible = false
							end
						else
							seg.o.Visible = false; seg.l.Visible = false
						end
					end
				end
			end
		end
	end
end

---------------------------------------------------------------- ESP & Chams Engine
local espStore = {
	entries = {},
	entityEntries = {},
	highlights = {},
	lastVisCheck = 0,
	visCache = setmetatable({}, { __mode = "k" }),
	container = UI.new("Frame", { Name = "EspOverlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 1, Active = false }, gui),
}

do
	local GLOBAL_FONT = (type(_G.GLOBAL_FONT) == "number") and _G.GLOBAL_FONT or 1
	local GLOBAL_SIZE = (type(_G.GLOBAL_SIZE) == "number" and _G.GLOBAL_SIZE >= 6) and _G.GLOBAL_SIZE or 13
	local BASE_ZINDEX = 1

	local function espScaleValue()
		local sc = (state.espScale or 100) / 100
		if state.espAutoScale then
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
			sc = sc * math.clamp(vp.Y / 1080, 0.6, 2.2)
		end
		return math.clamp(sc, 0.4, 4)
	end

	local function styleEspWidget(w, precomputedSc)
		if not w then return espScaleValue() end
		local sc = precomputedSc or espScaleValue()
		local fs = math.max(8, math.floor(GLOBAL_SIZE * sc + 0.5))
		if w.box then w.box.Thickness = math.max(1, sc) end
		if w.boxOutline then w.boxOutline.Thickness = math.max(1, sc + 1) end
		if w.nameLbl then w.nameLbl.Size = fs end
		if w.infoLbl then w.infoLbl.Size = fs end
		if w.weaponLbl then w.weaponLbl.Size = fs end
		if w.hpBack then w.hpBack.Thickness = math.max(1, math.floor(3 * sc + 0.5)) end
		if w.hpFill then w.hpFill.Thickness = math.max(1, math.floor(2 * sc + 0.5)) end
		return sc
	end

	local function createDrawing(_type, properties, targetList)
		local d = Drawing.new(_type)
		for k, v in pairs(properties) do d[k] = v end
		if targetList then table.insert(targetList, d) end
		return d
	end

	local function worldToViewPoint(cam, position)
		local pos, onscreen = cam:WorldToViewportPoint(position)
		return Vector2.new(pos.X, pos.Y), onscreen, pos.Z
	end

	local function getInstanceBoxWorld(inst)
		if not inst or not inst.Parent then return nil, nil end
		if inst:IsA("Model") then
			local ok, cf, sz = pcall(function() return inst:GetBoundingBox() end)
			if ok and cf and sz then return cf, sz end
			return inst:GetPivot(), Vector3.new(4, 4, 4)
		elseif inst:IsA("BasePart") then
			return inst.CFrame, inst.Size
		elseif inst:IsA("Folder") then
			local minPt, maxPt
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("BasePart") then
					local half = d.Size * 0.5
					local c0, c1 = d.Position - half, d.Position + half
					minPt = minPt and Vector3.new(math.min(minPt.X, c0.X), math.min(minPt.Y, c0.Y), math.min(minPt.Z, c0.Z)) or c0
					maxPt = maxPt and Vector3.new(math.max(maxPt.X, c1.X), math.max(maxPt.Y, c1.Y), math.max(maxPt.Z, c1.Z)) or c1
				end
			end
			if minPt and maxPt then return CFrame.new((minPt + maxPt) * 0.5), maxPt - minPt end
		end
		return nil, nil
	end

	local function createLibBoxDrawings(allDrawings, defaultColor)
		return {
			box = createDrawing("Square", { Visible = false, Filled = false, Thickness = 1, Color = defaultColor or Env.WHITE, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
			boxOutline = createDrawing("Square", { Visible = false, Filled = false, Thickness = 2, Color = Color3.new(0, 0, 0), ZIndex = BASE_ZINDEX }, allDrawings),
			name = createDrawing("Text", { Visible = false, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = defaultColor or Env.WHITE, Transparency = 1, Size = GLOBAL_SIZE, Font = GLOBAL_FONT, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
			distance = createDrawing("Text", { Visible = false, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = defaultColor or Env.WHITE, Transparency = 1, Size = GLOBAL_SIZE, Font = GLOBAL_FONT, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
		}
	end

	local function destroyDrawings(list)
		if not list then return end
		for i = #list, 1, -1 do
			pcall(function() list[i].Visible = false; list[i]:Remove() end)
			list[i] = nil
		end
	end

	local function matchHarvestableEntity(inst, harvestFolder)
		if not inst or inst == harvestFolder then return nil end
		local rawName, lower = inst.Name, inst.Name:lower()
		if lower:find("tree", 1, true) then return nil end
		if state.entityShowStone and (rawName == "Stone" or lower:find("stone", 1, true)) then return "Stone", state.entityStoneColor end
		if state.entityShowNitratOre and (rawName == "NitratOre" or lower:find("nitrat", 1, true)) then return "NitratOre", state.entityNitratOreColor end
		if state.entityShowIronOre and (rawName == "Iron Ore" or rawName == "IronOre" or lower:find("iron", 1, true)) then return "Iron Ore", state.entityIronOreColor end
		if state.entityShowBackpack and (rawName == "DroppedContainer" or lower:find("droppedcontainer", 1, true) or lower:find("backpack", 1, true) or lower:find("baclpack", 1, true)) then
			return "Back pack", state.entityBackpackColor
		end
		return nil
	end

	local CORNER_SEGMENTS = 8
	local SKELETON_SEGMENTS = 14
	local BONES_R15 = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	}
	local BONES_R6 = {
		{ "Head", "Torso" }, { "Torso", "Right Arm" }, { "Torso", "Left Arm" }, { "Torso", "Right Leg" }, { "Torso", "Left Leg" },
	}

	local function createEspWidget()
		local allDrawings = {}
		local d = createLibBoxDrawings(allDrawings, Env.WHITE)
		local w = {
			model = nil, allDrawings = allDrawings, box = d.box, boxOutline = d.boxOutline, nameLbl = d.name, infoLbl = d.distance,
			hpBack = createDrawing("Square", { Visible = false, Color = Color3.new(0.239215, 0.239215, 0.239215), Transparency = 0.7, Thickness = 1, Filled = true, ZIndex = BASE_ZINDEX }, allDrawings),
			hpFill = createDrawing("Square", { Visible = false, Thickness = 1, Filled = true, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
			weaponLbl = createDrawing("Text", { Visible = false, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0), Color = Env.WHITE, Transparency = 1, Size = GLOBAL_SIZE, Font = GLOBAL_FONT, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
			tracerLine = UI.new("Frame", { BackgroundColor3 = state.espTracersColor, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 1 }, espStore.container),
			cornerLines = {}, cornerOutline = {},
			skelLines = {}, skelOutline = {},
			headLine = createDrawing("Line", { Visible = false, Thickness = 1, Color = Env.WHITE, ZIndex = BASE_ZINDEX + 1 }, allDrawings),
			headLineOutline = createDrawing("Line", { Visible = false, Thickness = 2, Color = Color3.new(0, 0, 0), ZIndex = BASE_ZINDEX }, allDrawings),
		}
		for i = 1, CORNER_SEGMENTS do
			w.cornerOutline[i] = createDrawing("Line", { Visible = false, Thickness = 2, Color = Color3.new(0, 0, 0), ZIndex = BASE_ZINDEX }, allDrawings)
			w.cornerLines[i] = createDrawing("Line", { Visible = false, Thickness = 1, Color = Env.WHITE, ZIndex = BASE_ZINDEX + 1 }, allDrawings)
		end
		for i = 1, SKELETON_SEGMENTS do
			w.skelOutline[i] = createDrawing("Line", { Visible = false, Thickness = 2, Color = Color3.new(0, 0, 0), ZIndex = BASE_ZINDEX }, allDrawings)
			w.skelLines[i] = createDrawing("Line", { Visible = false, Thickness = 1, Color = Env.WHITE, ZIndex = BASE_ZINDEX + 1 }, allDrawings)
		end
		return w
	end

	local function drawSkeleton(w, model, hum, cam)
		local bones = (hum and hum.RigType == Enum.HumanoidRigType.R15) and BONES_R15 or BONES_R6
		local sc = espScaleValue()
		for i = 1, SKELETON_SEGMENTS do
			local line, outline = w.skelLines[i], w.skelOutline[i]
			local seg, shown = bones[i], false
			if seg then
				local a, b = model:FindFirstChild(seg[1]), model:FindFirstChild(seg[2])
				if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
					local va = cam:WorldToViewportPoint(a.Position)
					local vb = cam:WorldToViewportPoint(b.Position)
					if va.Z > 0 and vb.Z > 0 then
						local fa, fb = Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y)
						line.From, line.To = fa, fb
						line.Color = state.espSkeletonColor
						line.Thickness = math.max(1, sc)
						line.Visible = true
						outline.From, outline.To = fa, fb
						outline.Thickness = math.max(2, sc + 1)
						outline.Visible = true
						shown = true
					end
				end
			end
			if not shown then
				line.Visible = false
				outline.Visible = false
			end
		end
	end

	local function hideEspWidget(w)
		if not w then return end
		if w.allDrawings then for i = 1, #w.allDrawings do w.allDrawings[i].Visible = false end end
		if w.tracerLine then w.tracerLine.Visible = false end
	end

	local function destroyEspWidget(w)
		if not w then return end
		destroyDrawings(w.allDrawings)
		if w.tracerLine then w.tracerLine:Destroy() end
	end

	function espStore.clearAllEsp()
		for k, w in pairs(espStore.entries) do destroyEspWidget(w); espStore.entries[k] = nil end
	end

	function espStore.clearAllEntityEsp()
		for k, w in pairs(espStore.entityEntries) do destroyDrawings(w.allDrawings); espStore.entityEntries[k] = nil end
	end

	function espStore.clearAllHighlights()
		for model, hl in pairs(espStore.highlights) do
			if hl and hl.Parent then hl:Destroy() end
			espStore.highlights[model] = nil
		end
	end

	local function isPartVisibleFromCamera(targetPart, model)
		local cam = workspace.CurrentCamera
		if not cam or not targetPart then return false end
		local now = os.clock()
		if (now - espStore.lastVisCheck) > 0.08 then espStore.lastVisCheck = now
		elseif espStore.visCache[model] ~= nil then return espStore.visCache[model] end
		local origin, delta = cam.CFrame.Position, targetPart.Position - cam.CFrame.Position
		if delta.Magnitude < 0.5 then espStore.visCache[model] = true; return true end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		if Env.lp.Character then table.insert(ignore, Env.lp.Character) end
		params.FilterDescendantsInstances = ignore
		local res = workspace:Raycast(origin, delta, params)
		local okVis = (not res) or (model and res.Instance:IsDescendantOf(model)) or false
		espStore.visCache[model] = okVis
		return okVis
	end
	espStore.isVisible = isPartVisibleFromCamera

	local function getLibScreenBox(cam, goalPos, boxSize)
		local vector2, onscreen = worldToViewPoint(cam, goalPos)
		if not onscreen then return nil end
		local cf = CFrame.new(goalPos, cam.CFrame.Position)
		local x, y = -boxSize.X / 2, boxSize.Y / 2
		local tr = worldToViewPoint(cam, (cf * CFrame.new(x, y, 0)).Position)
		local br = worldToViewPoint(cam, (cf * CFrame.new(x, -y, 0)).Position)
		local offset = Vector2.new(math.max(tr.X - vector2.X, br.X - vector2.X, 0), math.max(vector2.Y - tr.Y, vector2.Y - br.Y, 0))
		local pos, sz = vector2 - offset, offset * 2
		if sz.X < 2 or sz.Y < 2 or sz.X > 3000 or sz.Y > 3000 then return nil end
		return vector2, offset, pos, sz
	end
	espStore.screenBox = getLibScreenBox

	local CHAMS_STYLES = {
		{ name = "Neon", fill = 0.15, outline = 0.05 },
		{ name = "ForceField", fill = 0.5, outline = 0 },
		{ name = "Glass", fill = 0.75, outline = 0.35 },
		{ name = "Ghost", fill = 0.85, outline = 1 },
		{ name = "Outline", fill = 1, outline = 0.1 },
		{ name = "Glow", fill = 0.55, outline = 0 },
	}
	espStore.chamsStyleNames = {}
	for i, s in ipairs(CHAMS_STYLES) do espStore.chamsStyleNames[i] = s.name end

	local function updateChamsForModel(model)
		if Runtime.unloaded or not state.chams then
			if espStore.highlights[model] then espStore.highlights[model]:Destroy(); espStore.highlights[model] = nil end
			return
		end
		local hl = espStore.highlights[model]
		if not hl or not hl.Parent then
			hl = Instance.new("Highlight")
			hl.Name, hl.Adornee, hl.FillTransparency, hl.Parent = "NWChams", model, 0.45, gui
			espStore.highlights[model] = hl
		end
		local preset = CHAMS_STYLES[state.chamsHighlightStyle] or CHAMS_STYLES[1]
		hl.Adornee = model; hl.FillColor = state.chamsColor; hl.OutlineColor = state.chamsOutlineColor
		hl.FillTransparency = preset.fill
		hl.OutlineTransparency = state.chamsOutlines and preset.outline or 1
		hl.DepthMode = state.chamsVisibleOnly and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
	end

	local function stepEntityEsp(cam, myRoot)
		if Runtime.unloaded or not cam or not state.entityEsp then espStore.clearAllEntityEsp(); return end
		local harvestFolder = workspace:FindFirstChild("SpawnedHarvestables")
		if not harvestFolder then espStore.clearAllEntityEsp(); return end

		local activeKeys = {}
		for _, obj in ipairs(harvestFolder:GetDescendants()) do
			local label, typeColor = matchHarvestableEntity(obj, harvestFolder)
			if label and (obj:IsA("Model") or obj:IsA("BasePart")) then
				local parentLabel = obj.Parent and matchHarvestableEntity(obj.Parent, harvestFolder)
				if parentLabel ~= label then
					local cf, sz = getInstanceBoxWorld(obj)
					if cf and sz then
						local vector2, offset, pos, boxSz = getLibScreenBox(cam, cf.Position, sz)
						if vector2 then
							local dist = myRoot and (cf.Position - myRoot.Position).Magnitude or (cam.CFrame.Position - cf.Position).Magnitude
							if dist > (state.espMaxDistance or math.huge) then vector2 = nil end
						end
						local key = obj:GetDebugId()
						activeKeys[key] = true
						local w = espStore.entityEntries[key]
						if w and w.instance ~= obj then destroyDrawings(w.allDrawings); w = nil end
						if not w then
							local allD = {}
							local bd = createLibBoxDrawings(allD, typeColor or state.entityEspColor)
							w = { instance = obj, allDrawings = allD, box = bd.box, boxOutline = bd.boxOutline, nameLbl = bd.name, distanceLbl = bd.distance }
							espStore.entityEntries[key] = w
						end
						styleEspWidget(w)
						if vector2 then
							local col = typeColor or state.entityEspColor
							w.box.Visible, w.boxOutline.Visible = state.entityEspBox, state.entityEspBox
							if state.entityEspBox then
								w.box.Color, w.box.Position, w.box.Size = col, pos, boxSz
								w.boxOutline.Position, w.boxOutline.Size = pos, boxSz
							end
							w.nameLbl.Visible = state.entityEspName
							if state.entityEspName then
								w.nameLbl.Color, w.nameLbl.Text = col, label
								w.nameLbl.Position = vector2 - Vector2.new(0, offset.Y + w.nameLbl.Size)
							end
							w.distanceLbl.Visible = state.entityEspDistance
							if state.entityEspDistance then
								local dist = math.round(myRoot and (cf.Position - myRoot.Position).Magnitude or (cam.CFrame.Position - cf.Position).Magnitude)
								w.distanceLbl.Color, w.distanceLbl.Text = col, string.format("[%d]", dist)
								w.distanceLbl.Position = vector2 + Vector2.new(0, offset.Y)
							end
						else
							for _, d in ipairs(w.allDrawings) do d.Visible = false end
						end
					end
				end
			end
		end
		for k, w in pairs(espStore.entityEntries) do
			if not activeKeys[k] then destroyDrawings(w.allDrawings); espStore.entityEntries[k] = nil end
		end
	end

	function espStore.step()
		local cam = workspace.CurrentCamera
		if Runtime.unloaded or not cam then espStore.container.Visible = false; espStore.clearAllEntityEsp(); return end
		local myChar = Env.lp.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

		if not state.esp and not state.chams then
			espStore.container.Visible = false; espStore.clearAllEsp(); espStore.clearAllHighlights(); stepEntityEsp(cam, myRoot); return
		end

		espStore.container.Visible = state.esp
		local candidates, seenModels = {}, {}
		for _, p in ipairs(Services.Players:GetPlayers()) do
			if p ~= Env.lp and p.Character and p.Character.Parent then
				local hum, root = p.Character:FindFirstChildOfClass("Humanoid"), p.Character:FindFirstChild("HumanoidRootPart")
				local dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0
				if hum and root and hum.Health > 0 and dist <= (state.espMaxDistance or math.huge) and not (state.espTeamCheck and isSameTeam(p)) then
					seenModels[p.Character] = true
					table.insert(candidates, { key = "plr_" .. tostring(p.UserId), label = p.DisplayName, model = p.Character, root = root, hum = hum, isNpc = false, dist = dist })
				end
			end
		end
		if state.espShowNpc or state.espNpcCheck then
			for _, inst in ipairs(workspace:GetChildren()) do
				if inst:IsA("Model") and not seenModels[inst] and inst ~= myChar and Services.Players:GetPlayerFromCharacter(inst) == nil then
					local hum, root = inst:FindFirstChildOfClass("Humanoid"), inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("Head")
					local dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0
					if hum and root and root:IsA("BasePart") and hum.Health > 0 and dist <= (state.espMaxDistance or math.huge) then
						seenModels[inst] = true
						table.insert(candidates, { key = "npc_" .. inst:GetDebugId(), label = inst.Name ~= "" and inst.Name or "NPC", model = inst, root = root, hum = hum, isNpc = true, dist = dist })
					end
				end
			end
		end

		local activeKeys = {}
		local vp = cam.ViewportSize
		local bottomCenter = Vector2.new(vp.X * 0.5, vp.Y)
		local espSc = espScaleValue()

		for _, item in ipairs(candidates) do
			local visible = isPartVisibleFromCamera(item.root, item.model)
			if state.chams then updateChamsForModel(item.model) end

			if state.esp and ((not state.espVisibleCheck) or visible) then
				local ok, _, computedSize = pcall(function()
					if item.hum and item.hum.RigType == Enum.HumanoidRigType.R15 and typeof(item.hum.ComputeR15BodyBoundingBox) == "function" then
						return item.hum:ComputeR15BodyBoundingBox()
					end
					return nil, Vector3.new(4, 5.2, 2)
				end)
				local vector2, offset, pos, sz = getLibScreenBox(cam, item.root.Position, (ok and typeof(computedSize) == "Vector3") and computedSize or Vector3.new(4, 5.2, 2))
				if vector2 then
					activeKeys[item.key] = true
					local w = espStore.entries[item.key]
					if w and w.model ~= item.model then destroyEspWidget(w); w = nil end
					if not w then w = createEspWidget(); w.model = item.model; espStore.entries[item.key] = w end
					styleEspWidget(w, espSc)

					local boxCol = state.espFullBoxColor
					if item.isNpc and state.espNpcCheck then boxCol = state.espNpcCheckColor
					elseif item.isNpc and state.espShowNpc then boxCol = state.espShowNpcColor end
					if state.espUseVisibleColor then boxCol = visible and state.espVisibleColor or state.espHiddenColor end

					w.box.Visible, w.boxOutline.Visible = state.espFullBox, state.espFullBox
					if state.espFullBox then
						w.box.Color, w.box.Position, w.box.Size = boxCol, pos, sz
						w.boxOutline.Position, w.boxOutline.Size = pos, sz
					end

					local cornerCol = state.espCornerBoxColor
					if item.isNpc and state.espNpcCheck then cornerCol = state.espNpcCheckColor
					elseif item.isNpc and state.espShowNpc then cornerCol = state.espShowNpcColor end
					if state.espUseVisibleColor then cornerCol = visible and state.espVisibleColor or state.espHiddenColor end

					if state.espCornerBox then
						local minX, minY = pos.X, pos.Y
						local maxX, maxY = pos.X + sz.X, pos.Y + sz.Y
						local len = math.min(sz.X, sz.Y) * 0.25
						local cornerSegs = {
							{ Vector2.new(minX, minY), Vector2.new(minX + len, minY) },
							{ Vector2.new(minX, minY), Vector2.new(minX, minY + len) },
							{ Vector2.new(maxX, minY), Vector2.new(maxX - len, minY) },
							{ Vector2.new(maxX, minY), Vector2.new(maxX, minY + len) },
							{ Vector2.new(minX, maxY), Vector2.new(minX + len, maxY) },
							{ Vector2.new(minX, maxY), Vector2.new(minX, maxY - len) },
							{ Vector2.new(maxX, maxY), Vector2.new(maxX - len, maxY) },
							{ Vector2.new(maxX, maxY), Vector2.new(maxX, maxY - len) },
						}
						for i = 1, CORNER_SEGMENTS do
							local a, b = cornerSegs[i][1], cornerSegs[i][2]
							w.cornerLines[i].From, w.cornerLines[i].To = a, b
							w.cornerLines[i].Color = cornerCol
							w.cornerLines[i].Thickness = math.max(1, espSc)
							w.cornerLines[i].Visible = true
							w.cornerOutline[i].From, w.cornerOutline[i].To = a, b
							w.cornerOutline[i].Thickness = math.max(2, espSc + 1)
							w.cornerOutline[i].Visible = true
						end
					else
						for i = 1, CORNER_SEGMENTS do
							w.cornerLines[i].Visible = false
							w.cornerOutline[i].Visible = false
						end
					end

					if state.espSkeleton then
						drawSkeleton(w, item.model, item.hum, cam)
					else
						for i = 1, SKELETON_SEGMENTS do
							w.skelLines[i].Visible = false
							w.skelOutline[i].Visible = false
						end
					end

					local headPart = item.model:FindFirstChild("Head")
					local headShown = false
					if state.espHead and headPart and headPart:IsA("BasePart") then
						local origin = headPart.Position
						local look = headPart.CFrame.LookVector
						local va = cam:WorldToViewportPoint(origin)
						local vb = cam:WorldToViewportPoint(origin + look * 5)
						if va.Z > 0 and vb.Z > 0 then
							local fa, fb = Vector2.new(va.X, va.Y), Vector2.new(vb.X, vb.Y)
							w.headLine.From, w.headLine.To = fa, fb
							w.headLine.Color = state.espHeadColor
							w.headLine.Thickness = math.max(1, espSc)
							w.headLine.Visible = true
							w.headLineOutline.From, w.headLineOutline.To = fa, fb
							w.headLineOutline.Thickness = math.max(2, espSc + 1)
							w.headLineOutline.Visible = true
							headShown = true
						end
					end
					if not headShown then
						w.headLine.Visible = false
						w.headLineOutline.Visible = false
					end

					w.nameLbl.Visible = state.espName
					if state.espName then
						w.nameLbl.Color, w.nameLbl.Text = boxCol, item.isNpc and ("[NPC] " .. item.label) or item.label
						w.nameLbl.Position = vector2 - Vector2.new(0, offset.Y + w.nameLbl.Size)
					end

					w.hpBack.Visible, w.hpFill.Visible = state.espHealthbar, state.espHealthbar
					if state.espHealthbar then
						local frac = math.clamp(item.hum.Health / math.max(item.hum.MaxHealth, 1), 0, 1)
						local barW = math.max(2, math.floor(3 * espSc + 0.5))
						local innerW = math.max(1, barW - 2)
						local basePos, baseSz = vector2 - offset - Vector2.new(barW + 2, 0), Vector2.new(barW, offset.Y * 2)
						local hpLen = math.max((baseSz.Y - 2) * frac, 0)
						w.hpBack.Position, w.hpBack.Size = basePos, baseSz
						w.hpFill.Position, w.hpFill.Size = basePos + Vector2.new(innerW, 1 + (baseSz.Y - 2 - hpLen)), Vector2.new(innerW, hpLen)
						w.hpFill.Color = state.espHealthbarColor
					end

					local yOffset, wName = 0, ""
					if state.espWeapon then
						for _, child in ipairs(item.model:GetChildren()) do
							if child:IsA("Tool") then wName = child.Name; break end
						end
					end
					w.weaponLbl.Visible = state.espWeapon and wName ~= ""
					if w.weaponLbl.Visible then
						w.weaponLbl.Color, w.weaponLbl.Text, w.weaponLbl.Position = state.espWeaponColor, string.lower(wName), vector2 + Vector2.new(0, offset.Y)
						yOffset = 13
					end

					w.infoLbl.Visible = state.espDistance
					if state.espDistance then
						w.infoLbl.Color, w.infoLbl.Text = state.espDistanceColor, string.format("[%d]", math.round(item.dist or 0))
						w.infoLbl.Position = vector2 + Vector2.new(0, offset.Y + yOffset)
					end

					if state.espTracers then
						local targetPt = Vector2.new(vector2.X, pos.Y + sz.Y)
						local diff = targetPt - bottomCenter
						w.tracerLine.Visible = diff.Magnitude > 2
						w.tracerLine.BackgroundColor3 = state.espTracersColor
						w.tracerLine.Size = UDim2.fromOffset(diff.Magnitude, math.max(1, 1.5 * espSc))
						w.tracerLine.Position = UDim2.fromOffset((bottomCenter.X + targetPt.X) * 0.5, (bottomCenter.Y + targetPt.Y) * 0.5)
						w.tracerLine.Rotation = math.deg(math.atan2(diff.Y, diff.X))
					else
						w.tracerLine.Visible = false
					end
				else
					hideEspWidget(espStore.entries[item.key])
				end
			else
				hideEspWidget(espStore.entries[item.key])
			end
		end

		for k, w in pairs(espStore.entries) do if not activeKeys[k] then destroyEspWidget(w); espStore.entries[k] = nil end end
		for model, hl in pairs(espStore.highlights) do
			if not seenModels[model] or not model.Parent or not state.chams then
				if hl and hl.Parent then hl:Destroy() end
				espStore.highlights[model] = nil
			end
		end
		stepEntityEsp(cam, myRoot)
	end
end

---------------------------------------------------------------- Crosshair overlay
local crosshairCtrl = { hue = 0 }
do
	local STYLES = { "Cross", "Dot", "Cross + Dot", "X (Diagonal)", "Circle" }
	crosshairCtrl.styles = STYLES

	local crossLines = {}
	for i = 1, 4 do
		local outline = Drawing.new("Line")
		outline.Visible = false
		outline.Color = Env.BLACK
		outline.Thickness = 1
		outline.Transparency = 0.45
		outline.ZIndex = 10 ^ 6
		local line = Drawing.new("Line")
		line.Visible = false
		line.Color = Env.WHITE
		line.Thickness = 1
		line.ZIndex = 10 ^ 6 + 1
		crossLines[i] = { outline = outline, line = line }
	end

	local dotOutline = Drawing.new("Square")
	dotOutline.Filled = true
	dotOutline.Color = Env.BLACK
	dotOutline.Transparency = 0.45
	dotOutline.Visible = false
	dotOutline.ZIndex = 10 ^ 6

	local dot = Drawing.new("Square")
	dot.Filled = true
	dot.Color = Env.WHITE
	dot.Visible = false
	dot.ZIndex = 10 ^ 6 + 1

	local circleSegs = {}
	for i = 1, 32 do
		local seg = Drawing.new("Line")
		seg.Color = Env.WHITE
		seg.Thickness = 1
		seg.Visible = false
		seg.ZIndex = 10 ^ 6 + 1
		circleSegs[i] = seg
	end

	local function hideAll()
		for _, l in ipairs(crossLines) do
			l.line.Visible = false
			l.outline.Visible = false
		end
		dot.Visible = false
		dotOutline.Visible = false
		for _, s in ipairs(circleSegs) do s.Visible = false end
	end

	local CROSS_DIRS = { Vector2.new(0, -1), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(-1, 0) }
	local X_DIRS = { Vector2.new(1, -1).Unit, Vector2.new(1, 1).Unit, Vector2.new(-1, 1).Unit, Vector2.new(-1, -1).Unit }

	local function rotateVec(v, rad)
		local c, s = math.cos(rad), math.sin(rad)
		return Vector2.new(v.X * c - v.Y * s, v.X * s + v.Y * c)
	end

	function crosshairCtrl.update(dt)
		if Runtime.unloaded or not state.crosshair then
			hideAll()
			return
		end
		hideAll()

		local style = STYLES[state.crosshairStyle] or "Cross"
		local pos = Services.UIS:GetMouseLocation()
		crosshairCtrl.hue = (crosshairCtrl.hue + math.max(dt or 0, 0) * 0.35) % 1
		local col = state.crosshairRainbow and Color3.fromHSV(crosshairCtrl.hue, 1, 1) or state.crosshairColor
		local size = math.max(tonumber(state.crosshairSize) or 12, 1)
		local gap = math.max(tonumber(state.crosshairGap) or 4, 0)
		local thick = math.max(tonumber(state.crosshairThickness) or 1.5, 0.5)
		local outline = state.crosshairOutline

		local spin = math.rad(crosshairCtrl.angle or 0)
		if state.crosshairRotate then
			crosshairCtrl.angle = ((crosshairCtrl.angle or 0) + (tonumber(state.crosshairRotateSpeed) or 90) * math.max(dt or 0, 0)) % 360
		end

		local function setLine(entry, from, to)
			entry.line.From, entry.line.To = from, to
			entry.line.Color = col
			entry.line.Thickness = thick
			entry.line.Visible = true
			entry.outline.From, entry.outline.To = from, to
			entry.outline.Thickness = thick + 2
			entry.outline.Visible = outline
		end

		local function showDot()
			local ds = math.max(2, thick + 1)
			dot.Size = Vector2.new(ds, ds)
			dot.Position = pos - Vector2.new(ds / 2, ds / 2)
			dot.Color = col
			dot.Visible = true
			local osz = ds + 2
			dotOutline.Size = Vector2.new(osz, osz)
			dotOutline.Position = pos - Vector2.new(osz / 2, osz / 2)
			dotOutline.Visible = outline
		end

		if style == "Cross" or style == "Cross + Dot" then
			for i, dir in ipairs(CROSS_DIRS) do
				local d = rotateVec(dir, spin)
				setLine(crossLines[i], pos + d * gap, pos + d * (gap + size))
			end
		elseif style == "X (Diagonal)" then
			for i, dir in ipairs(X_DIRS) do
				local d = rotateVec(dir, spin)
				setLine(crossLines[i], pos + d * gap, pos + d * (gap + size))
			end
		elseif style == "Circle" then
			local radius = gap + size
			local step = math.pi * 2 / #circleSegs
			for i, seg in ipairs(circleSegs) do
				local a1 = (i - 1) * step
				local a2 = a1 + step * 1.2
				seg.From = pos + Vector2.new(math.cos(a1), math.sin(a1)) * radius
				seg.To = pos + Vector2.new(math.cos(a2), math.sin(a2)) * radius
				seg.Color = col
				seg.Thickness = thick
				seg.Visible = true
			end
		end

		if style == "Dot" or style == "Cross + Dot" then
			showDot()
		end
	end

	function crosshairCtrl.cleanup()
		for _, l in ipairs(crossLines) do
			pcall(function() l.line:Remove() end)
			pcall(function() l.outline:Remove() end)
		end
		pcall(function() dot:Remove() end)
		pcall(function() dotOutline:Remove() end)
		for _, s in ipairs(circleSegs) do pcall(function() s:Remove() end) end
	end

	trackConn(Services.RunService.RenderStepped:Connect(function(dt)
		crosshairCtrl.update(dt)
	end))
end

---------------------------------------------------------------- TargetHud overlay
local hudCtrl = {}
do
	local styleNames = { "Classic", "Compact", "Modern", "Cyber", "Glass", "Tactical" }
	local styleHeights = { 72, 54, 86, 84, 78, 88 }
	hudCtrl.styleNames = styleNames

	local hud = UI.new("Frame", {
		Name = "TargetHud",
		Size = UDim2.fromOffset(state.width, styleHeights[state.style] or 72),
		Position = UDim2.fromOffset(math.max(Layout.vp0.X / 2 - 132, 0), math.max(Layout.vp0.Y / 2 + 160, 0)),
		BackgroundTransparency = 1, ZIndex = 5, Visible = state.target,
	}, gui)
	hudCtrl.frame = hud
	local hudScale = UI.new("UIScale", { Scale = state.scale / 100 }, hud)

	local styles = {}

	for idx = 1, 6 do
		local f = UI.new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = idx == 2 and C.panel or C.bg,
			BackgroundTransparency = idx == 5 and 0.14 or 0,
			BorderSizePixel = 0, Visible = idx == 1, ZIndex = 5,
		}, hud)
		UI.corner(f, idx == 2 and 27 or (idx == 4 and 10 or (idx == 5 and 16 or (idx == 6 and 10 or 14))))
		UI.stroke(f, idx == 4 and Env.WHITE or (idx == 5 and Env.WHITE or C.lineBright), 1.2, idx == 5 and 0.68 or 0.25)
		UI.grad(f, C.bgTop, C.bgBot, 135); UI.addShadow(f, 12, 11, 0.72)

		local s = { frame = f }
		if idx == 1 then
			UI.new("Frame", { Size = UDim2.new(1, -24, 0, 2), Position = UDim2.fromOffset(12, 0), BackgroundColor3 = Env.WHITE, BorderSizePixel = 0, ZIndex = 6 }, f)
			s.name = UI.text(f, "Target", 14, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(14, 10), UDim2.new(1, -86, 0, 18))
			local _, fill = UI.makeBar(f, UDim2.fromOffset(14, 34), 86, 9, Env.WHITE, Env.WHITE); s.fill = fill
			s.hp = UI.text(f, "100 HP", 11, Env.WHITE, Enum.Font.GothamMedium, UDim2.fromOffset(14, 48), UDim2.new(0.5, -40, 0, 14))
			s.pct = UI.text(f, "100%", 11, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(14, 48), UDim2.new(1, -86, 0, 14), Env.Right)
			local avFrame = UI.new("Frame", { Size = UDim2.fromOffset(52, 52), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0, ZIndex = 6 }, f)
			UI.corner(avFrame, 10); UI.stroke(avFrame, Env.WHITE, 1.2, 0.2)
			s.avatar = UI.new("ImageLabel", { Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = C.line, BorderSizePixel = 0, Image = "", ZIndex = 7 }, avFrame)
			UI.corner(s.avatar, 8)
		elseif idx == 2 then
			s.name = UI.text(f, "Target", 13, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(18, 7), UDim2.new(1, -124, 0, 18))
			s.hp = UI.text(f, "100 HP", 11, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(18, 7), UDim2.new(1, -68, 0, 18), Env.Right)
			local _, fill = UI.makeBar(f, UDim2.fromOffset(18, 31), 68, 6, Env.WHITE, Env.WHITE); s.fill = fill
			s.avatar = UI.new("ImageLabel", { Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0), BackgroundColor3 = C.line, BorderSizePixel = 0, Image = "", ZIndex = 6 }, f)
			UI.corner(s.avatar, 20); UI.stroke(s.avatar, Env.WHITE, 1.5)
		elseif idx == 3 then
			s.name = UI.text(f, "Target", 15, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(16, 10), UDim2.new(1, -98, 0, 20))
			local bg, fill = UI.makeBar(f, UDim2.fromOffset(16, 36), 98, 15, Env.WHITE, Env.WHITE); s.fill = fill
			s.hp = UI.text(bg, "100 / 100", 10, Env.WHITE, Enum.Font.GothamBold, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Env.Center); s.hp.ZIndex = 8
			s.dist = UI.text(f, "0 m away", 11, C.sub, Enum.Font.GothamMedium, UDim2.fromOffset(16, 58), UDim2.new(1, -98, 0, 16))
			s.avatar = UI.new("ImageLabel", { Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = C.line, BorderSizePixel = 0, Image = "", ZIndex = 6 }, f)
			UI.corner(s.avatar, 31); UI.stroke(s.avatar, Env.WHITE, 2)
		elseif idx == 4 then
			UI.corner(UI.new("Frame", { Size = UDim2.new(0, 4, 1, -16), Position = UDim2.fromOffset(6, 8), BackgroundColor3 = Env.WHITE, BorderSizePixel = 0, ZIndex = 6 }, f), 2)
			s.avatar = UI.new("ImageLabel", { Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(16, 14), BackgroundColor3 = C.panel, BorderSizePixel = 0, Image = "", ZIndex = 6 }, f)
			UI.corner(s.avatar, 9); UI.stroke(s.avatar, Env.WHITE, 1.3, 0.25)
			s.name = UI.text(f, "Target", 14, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(82, 12), UDim2.new(1, -145, 0, 18))
			local tag = UI.new("Frame", { Size = UDim2.fromOffset(48, 17), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), BackgroundColor3 = C.accentSoft, BorderSizePixel = 0, ZIndex = 6 }, f)
			UI.corner(tag, 5); UI.stroke(tag, Env.WHITE, 1, 0.4)
			s.dist = UI.text(tag, "0m", 10, Env.WHITE, Enum.Font.GothamBold, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Env.Center); s.dist.ZIndex = 7
			s.hp = UI.text(f, "HP: 100", 11, C.sub, Enum.Font.GothamMedium, UDim2.fromOffset(82, 33), UDim2.new(1, -94, 0, 14))
			local _, fill = UI.makeBar(f, UDim2.fromOffset(82, 53), 94, 12, Env.WHITE, Env.WHITE); s.fill = fill
		elseif idx == 5 then
			s.avatar = UI.new("ImageLabel", { Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = C.panel, BorderSizePixel = 0, Image = "", ZIndex = 6 }, f)
			UI.corner(s.avatar, 25); UI.stroke(s.avatar, Env.WHITE, 1.5, 0.45)
			s.name = UI.text(f, "Target", 14, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(74, 13), UDim2.new(1, -88, 0, 18))
			s.hp = UI.text(f, "100 HP", 11, Env.WHITE, Enum.Font.GothamMedium, UDim2.fromOffset(74, 33), UDim2.new(0.5, -30, 0, 14))
			s.dist = UI.text(f, "0 m", 11, C.sub, Enum.Font.Gotham, UDim2.fromOffset(74, 33), UDim2.new(1, -88, 0, 14), Env.Right)
			local _, fill = UI.makeBar(f, UDim2.fromOffset(74, 53), 88, 8, Env.WHITE, Env.WHITE); s.fill = fill
		else
			local header = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.panelTop, BorderSizePixel = 0, ZIndex = 6 }, f)
			UI.corner(header, 10)
			UI.corner(UI.new("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(10, 8), BackgroundColor3 = Env.WHITE, BorderSizePixel = 0, ZIndex = 7 }, header), 3)
			UI.text(header, "TARGET LOCKED", 9, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(22, 0), UDim2.fromOffset(130, 22)).ZIndex = 7
			s.dist = UI.text(header, "DIST: 0m", 9, C.sub, Enum.Font.GothamBold, UDim2.new(1, -90, 0, 0), UDim2.fromOffset(80, 22), Env.Right); s.dist.ZIndex = 7
			s.avatar = UI.new("ImageLabel", { Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(12, 30), BackgroundColor3 = C.panel, BorderSizePixel = 0, Image = "", ZIndex = 6 }, f)
			UI.corner(s.avatar, 8); UI.stroke(s.avatar, C.lineBright, 1)
			s.name = UI.text(f, "Target", 14, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(70, 30), UDim2.new(1, -82, 0, 18))
			s.hp = UI.text(f, "100 HP", 11, Env.WHITE, Enum.Font.GothamBold, UDim2.fromOffset(70, 48), UDim2.new(0.5, -30, 0, 14))
			s.pct = UI.text(f, "100%", 11, C.sub, Enum.Font.GothamMedium, UDim2.fromOffset(70, 48), UDim2.new(1, -82, 0, 14), Env.Right)
			local _, fill = UI.makeBar(f, UDim2.fromOffset(70, 66), 82, 9, Env.WHITE, Env.WHITE); s.fill = fill
		end
		for _, lbl in pairs(s) do
			if typeof(lbl) == "Instance" and lbl:IsA("TextLabel") and lbl.ZIndex < 6 then lbl.ZIndex = 6 end
		end
		styles[idx] = s
	end

	local function applyHud()
		hud.Size = UDim2.fromOffset(state.width, styleHeights[state.style] or 72)
		hudScale.Scale = state.scale / 100
		for i, s in ipairs(styles) do s.frame.Visible = (i == state.style) end
	end
	hudCtrl.apply = applyHud
	applyHud()

	local hudDragHandle = UI.handleButton(hud, 20)
	dragUI.makeDraggable(hud, hudDragHandle, nil, function() return hud.Visible end)

	-- accent-colored HUD pieces (tinted from the menu accent picker)
	local accentTargets = {}
	for _, d in ipairs(hud:GetDescendants()) do
		if d:IsA("UIStroke") and d.Color == Env.WHITE then
			table.insert(accentTargets, { d, "Color" })
		elseif d:IsA("Frame") and d.BackgroundColor3 == Env.WHITE then
			table.insert(accentTargets, { d, "BackgroundColor3" })
		elseif d:IsA("TextLabel") and d.TextColor3 == Env.WHITE then
			table.insert(accentTargets, { d, "TextColor3" })
		end
	end

	function hudCtrl.setAccent(col)
		C.hpGood, C.hpWarn, C.hpLow = col, col, col
		for _, t in ipairs(accentTargets) do
			pcall(function() t[1][t[2]] = col end)
		end
	end

	local lastUid
	function hudCtrl.updateHud(targetInfo)
		if not hud.Visible then return end
		local s = styles[state.style]
		if not s then return end
		local nameStr = targetInfo and targetInfo.label or "Target"
		local hpVal = targetInfo and math.clamp(math.floor(targetInfo.hum.Health + 0.5), 0, math.max(math.floor(targetInfo.hum.MaxHealth + 0.5), 1)) or 100
		local maxHp = targetInfo and math.max(math.floor(targetInfo.hum.MaxHealth + 0.5), 1) or 100
		local frac = math.clamp(hpVal / maxHp, 0, 1)
		local distM = targetInfo and math.floor((targetInfo.dist or 0) + 0.5) or 0
		local uid = targetInfo and targetInfo.player and targetInfo.player.UserId or nil

		if s.name then s.name.Text = nameStr end
		if s.hp then s.hp.Text = state.style == 3 and (hpVal .. " / " .. maxHp) or (state.style == 4 and ("HP: " .. hpVal) or (hpVal .. " HP")) end
		if s.pct then s.pct.Text = math.floor(frac * 100 + 0.5) .. "%" end
		if s.dist then s.dist.Text = state.style == 4 and (distM .. "m") or (state.style == 6 and ("DIST: " .. distM .. "m") or (distM .. " m away")) end
		if s.fill then
			s.fill.Size = UDim2.fromScale(frac, 1)
			s.fill.BackgroundColor3 = frac > 0.5 and C.hpGood or (frac > 0.25 and C.hpWarn or C.hpLow)
		end
		if s.avatar and uid and uid ~= lastUid then
			lastUid = uid
			task.spawn(function()
				if Runtime.hudThumbCache[uid] == nil then
					local ok, img = pcall(function() return Services.Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
					Runtime.hudThumbCache[uid] = ok and img or ""
				end
				if not Runtime.unloaded and s.avatar and s.avatar.Parent then s.avatar.Image = Runtime.hudThumbCache[uid] end
			end)
		elseif s.avatar and not uid then
			lastUid = nil; s.avatar.Image = ""
		end
	end

	hudCtrl.setVisible = function(v) hud.Visible = v end
end

---------------------------------------------------------------- ESP Icons (inventory)
-- Real item images: builds an icon dictionary from the local PlayerGui/StarterGui
-- and ReplicatedStorage, then shows 6 native ImageLabel slots below each ESP
-- player and 6 small slots in the Target HUD. Short colored label is only a
-- fallback when the game exposes no image asset for an item.
local iconCtrl = {
	cache = {},      -- [Player] = { t, items, sig }
	iconMap = {},    -- [cleanKey] = imageUrl
	lastMap = 0,
	espSlots = {},   -- [Player] = { { frame, image, label } x6 }
	hudSlots = {},
	hudSig = nil,
	lastEsp = 0,
	layer = nil,
}

do
	local SLOT_COUNT = 6
	local CONTAINERS = { "Inventory", "Items", "Loadout", "Weapons", "Hotbar", "Gear", "Backpack", "Equipment", "Equipped" }
	local ICON_ATTRS = { "Icon", "IconId", "Image", "ImageId", "Texture", "TextureId", "ItemIcon", "ImageUrl", "IconImage" }
	local INV_ATTRS = { "Inventory", "Items", "Loadout", "Weapons", "Hotbar", "HotbarItems", "Equipment", "Equipped", "Slots" }
	local GENERIC = { "imagelabel", "imagebutton", "icon", "image", "texture", "decal", "iconimage", "itemicon", "thumbnail" }
	local BAD = { "face", "avatar", "headshot", "usericon", "username", "badge", "emote", "loading", "placeholder", "portrait" }

	local function cleanKey(s)
		return tostring(s or ""):lower():gsub("[^%w]", "")
	end

	local function safeKey(k)
		k = tostring(k or ""):lower()
		if k == "" or GENERIC[k] or #k < 2 then return false end
		for _, b in ipairs(BAD) do
			if k:find(b, 1, true) then return false end
		end
		return true
	end

	-- Never show an avatar/face thumbnail as an item icon
	local function badImage(url)
		if type(url) ~= "string" then return true end
		local s = url:lower()
		if s:find("rbxasset://textures/face", 1, true) or s:find("headshot", 1, true) or s:find("avatar", 1, true) then
			return true
		end
		if s:find("thumbnails", 1, true) or s:find("users/", 1, true) then return true end
		return false
	end

	local function hashColor(name)
		local h = 0
		for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 100000 end
		return Color3.fromHSV((h % 1000) / 1000, 0.62, 0.95)
	end

	local function shortLabel(name)
		name = tostring(name)
		if name:find("%s") then
			local a, b = name:match("(%w+).-(%w+)")
			if a and b then return string.upper(a:sub(1, 1) .. b:sub(1, 1)) end
		end
		local clean = name:gsub("[^%w]", "")
		return string.upper(clean:sub(1, 2))
	end

	local function normImage(v)
		if type(v) ~= "string" or v == "" then return nil end
		local id = v:match("%d+")
		if id == "0" then return nil end
		local out
		if v:find("rbxassetid://") or v:find("rbxasset://") or v:find("^https?://") then out = v
		elseif id and #v < 32 then out = "rbxassetid://" .. id
		else return nil end
		if badImage(out) then return nil end
		return out
	end

	-- Start from the clean dictionary built by the pre-script icon loader,
	-- then index any additional icon images found locally (excluding avatar UI).
	local function refreshIconMap()
		local now = os.clock()
		if iconCtrl.mapSeeded and now - iconCtrl.lastMap < 2 then return end
		iconCtrl.lastMap = now
		iconCtrl.mapSeeded = true
		local map = iconCtrl.iconMap
		table.clear(map)
		for k, v in pairs(PRELOADED_ICONS) do
			if safeKey(k) and not badImage(v) then map[k] = v end
		end
		local function safeBranch(inst)
			local cur = inst
			for _ = 1, 6 do
				if not cur or cur == game then break end
				local n = string.lower(cur.Name)
				if n:find("avatar") or n:find("face") or n:find("character") or n:find("headshot") then
					return false
				end
				cur = cur.Parent
			end
			return true
		end
		local roots = {}
		local okPg, pg = pcall(function() return Env.lp and Env.lp:FindFirstChildOfClass("PlayerGui") end)
		if okPg and pg then roots[#roots + 1] = pg end
		local okSg, sg = pcall(function() return game:GetService("StarterGui") end)
		if okSg and sg then roots[#roots + 1] = sg end
		roots[#roots + 1] = Services.ReplicatedStorage

		for _, root in ipairs(roots) do
			local ok, list = pcall(function() return root:GetDescendants() end)
			if not ok then continue end
			for _, d in ipairs(list) do
				if not safeBranch(d) then continue end
				local raw = nil
				if d:IsA("ImageLabel") or d:IsA("ImageButton") then
					raw = d.Image
				elseif d:IsA("Decal") or d:IsA("Texture") then
					raw = d.Texture
				end
				if not raw then
					for _, a in ipairs(ICON_ATTRS) do
						local okA, av = pcall(function() return d:GetAttribute(a) end)
						if okA and av ~= nil then raw = av; break end
					end
				end
				local img = normImage(raw)
				if img then
					local keys = {}
					local function addKey(k)
						k = cleanKey(k)
						if safeKey(k) then keys[k] = true end
					end
					addKey(d.Name)
					for _, a in ipairs({ "Id", "ItemId", "ItemName", "Item" }) do
						local okA, v = pcall(function() return d:GetAttribute(a) end)
						if okA and v ~= nil then addKey(tostring(v)) end
					end
					local par = d.Parent
					if par then
						addKey(par.Name)
						for _, a in ipairs({ "ItemName", "Item", "ItemId", "Id", "Name" }) do
							local okA, v = pcall(function() return par:GetAttribute(a) end)
							if okA and v ~= nil then addKey(tostring(v)) end
						end
						for _, sib in ipairs(par:GetChildren()) do
							if sib:IsA("TextLabel") and sib.Text ~= "" then addKey(sib.Text) end
						end
						local gp = par.Parent
						if gp then
							addKey(gp.Name)
							for _, a in ipairs({ "ItemName", "Item", "ItemId" }) do
								local okA, v = pcall(function() return gp:GetAttribute(a) end)
								if okA and v ~= nil then addKey(tostring(v)) end
							end
						end
					end
					for k in pairs(keys) do
						if not map[k] then map[k] = img end
					end
				end
			end
		end
	end

	local function resolveIcon(inst, name)
		local function fromInst(obj)
			if not obj then return nil end
			local ok, found = pcall(function()
				for _, a in ipairs(ICON_ATTRS) do
					local img = normImage(obj:GetAttribute(a))
					if img then return img end
				end
				if obj:IsA("Tool") then
					local img = normImage(obj.TextureId)
					if img then return img end
				end
				for _, d in ipairs(obj:GetDescendants()) do
					local dn = string.lower(d.Name)
					if dn:find("face") or dn:find("avatar") or dn:find("headshot") then continue end
					if d:IsA("ImageLabel") or d:IsA("ImageButton") then
						local img = normImage(d.Image)
						if img then return img end
					elseif d:IsA("Decal") or d:IsA("Texture") then
						local img = normImage(d.Texture)
						if img then return img end
					end
				end
				return nil
			end)
			if ok then return found end
			return nil
		end
		local img = fromInst(inst)
		if img then return img end
		local key = cleanKey(name)
		if safeKey(key) then
			refreshIconMap()
			if PRELOADED_ICONS[key] and not badImage(PRELOADED_ICONS[key]) then return PRELOADED_ICONS[key] end
			if iconCtrl.iconMap[key] then return iconCtrl.iconMap[key] end
			local best, bestLen = nil, 0
			for k, v in pairs(iconCtrl.iconMap) do
				if safeKey(k) and #k >= 4 then
					local hit = key:find(k, 1, true) or k:find(key, 1, true)
					if hit and #k > bestLen and #k >= math.min(#key, 4) then
						best, bestLen = v, #k
					end
				end
			end
			if best then return best end
		end
		return nil
	end

	local function getInventory(player)
		local now = os.clock()
		local hit = iconCtrl.cache[player]
		if hit and now - hit.t < 0.3 then return hit end
		local items, seen = {}, {}
		local function add(name, inst)
			if #items >= SLOT_COUNT then return end
			name = tostring(name or "")
			if name == "" or seen[name] then return end
			if name == "Humanoid" or name == "HumanoidRootPart" or name == "Head" or name == "Torso" then return end
			seen[name] = true
			local icon = resolveIcon(inst, name)
			if not icon and inst then
				local okRs, rs = pcall(function() return Services.ReplicatedStorage:FindFirstChild(name, true) end)
				if okRs and rs then icon = resolveIcon(rs, name) end
			end
			items[#items + 1] = { name = name, icon = icon, color = hashColor(name), short = shortLabel(name) }
		end
		local function collect(root, deep)
			if not root then return end
			local ok, children = pcall(function() return root:GetChildren() end)
			if not ok then return end
			for _, obj in ipairs(children) do
				if obj:IsA("Tool") or obj:IsA("Model") then
					add(obj.Name, obj)
				elseif obj:IsA("StringValue") or obj:IsA("IntValue") or obj:IsA("ObjectValue") then
					local v = typeof(obj.Value) == "Instance" and obj.Value.Name or tostring(obj.Value)
					add(v, nil)
				elseif deep then
					local okSub, subs = pcall(function() return obj:GetChildren() end)
					if okSub then
						for _, sub in ipairs(subs) do
							if sub:IsA("Tool") or sub:IsA("Model") or sub:IsA("StringValue") then
								add(sub.Name, sub)
							end
						end
					end
				end
			end
		end
		local char = player.Character
		collect(char, false)
		collect(player.Backpack, false)
		for _, holder in ipairs({ player, char }) do
			if holder then
				for _, cname in ipairs(CONTAINERS) do
					local okF, f = pcall(function() return holder:FindFirstChild(cname) end)
					if okF and f then collect(f, true) end
				end
				for _, aname in ipairs(INV_ATTRS) do
					local okVal, val = pcall(function() return holder:GetAttribute(aname) end)
					if okVal then
						local function addList(tbl)
							local ordered = {}
							for i = 1, 12 do
								if tbl[i] ~= nil then ordered[#ordered + 1] = tbl[i] end
							end
							if #ordered == 0 then
								for _, v in pairs(tbl) do ordered[#ordered + 1] = v end
							end
							for _, v in ipairs(ordered) do
								if typeof(v) == "Instance" then
									add(v.Name, v)
								elseif type(v) == "table" then
									local id = v.id or v.Id or v.itemId or v.ItemId or v.item or v.Item or v.name or v.Name
									if id ~= nil then add(tostring(id), nil) end
								elseif v ~= nil then
									add(tostring(v), nil)
								end
							end
						end
						if type(val) == "table" then
							addList(val)
						elseif type(val) == "string" then
							if val:find("[", 1, true) or val:find("{", 1, true) then
								local okJson, decoded = pcall(function() return game:GetService("HttpService"):JSONDecode(val) end)
								if okJson and type(decoded) == "table" then
									addList(decoded)
								end
							end
							for w in val:gmatch("[^,;|]+") do
								local s = w:match("^%s*(.-)%s*$")
								if s ~= "" and not s:find("[{%[]") then add(s, nil) end
							end
						end
					end
				end
			end
		end
		local sigParts = {}
		for _, it in ipairs(items) do sigParts[#sigParts + 1] = it.name .. ":" .. tostring(it.icon) end
		local cache = { t = now, items = items, sig = table.concat(sigParts, "|") }
		iconCtrl.cache[player] = cache
		return cache
	end

		local function applySlot(slot, it)
		if it then
			slot.frame.BackgroundColor3 = it.color
			slot.frame.BackgroundTransparency = 0.25
			slot.image.Image = it.icon or ""
			slot.label.Visible = (it.icon == nil)
			slot.label.Text = it.icon and "" or it.short
			slot.frame.Visible = true
		else
			slot.frame.BackgroundColor3 = C.panel
			slot.frame.BackgroundTransparency = 0.6
			slot.image.Image = ""
			slot.label.Text = ""
			slot.label.Visible = false
			slot.frame.Visible = true
		end
	end

	iconCtrl.layer = UI.new("Frame", {
		Name = "IconEspLayer", Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Active = false, ZIndex = 1,
	}, gui)

	local function getEspSlots(player)
		local set = iconCtrl.espSlots[player]
		if not set then
			set = {}
			for i = 1, SLOT_COUNT do
				local cell = UI.new("Frame", {
					Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.panel,
					BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2, Visible = false,
				}, iconCtrl.layer)
				UI.corner(cell, 4); UI.stroke(cell, C.lineBright, 1, 0.3)
				local img = UI.new("ImageLabel", {
					Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1),
					BackgroundTransparency = 1, Image = "", ZIndex = 3,
				}, cell)
				UI.corner(img, 3)
				local lbl = UI.text(cell, "", 9, Env.WHITE, Enum.Font.GothamBold,
					UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Env.Center)
				lbl.ZIndex = 4
				set[i] = { frame = cell, image = img, label = lbl }
			end
			iconCtrl.espSlots[player] = set
		end
		return set
	end

	local function renderEsp(cam)
		if not state.espIcons or not state.esp then
			iconCtrl.layer.Visible = false
			for _, set in pairs(iconCtrl.espSlots) do
				for _, s in ipairs(set) do s.frame.Visible = false end
			end
			return
		end
		iconCtrl.layer.Visible = true
		local scale = state.espAutoScale and (math.clamp(state.espScale, 50, 250) / 100) or 1
		local sz = math.clamp(math.floor(18 * scale + 0.5), 12, 30)
		local gap = 3
		local totalW = SLOT_COUNT * sz + (SLOT_COUNT - 1) * gap
		local shown = {}
		for _, player in ipairs(Services.Players:GetPlayers()) do
			if player == Env.lp then continue end
			if state.espTeamCheck and isSameTeam(player) then continue end
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not root or not hum or hum.Health <= 0 then continue end
			if (root.Position - cam.CFrame.Position).Magnitude > state.espMaxDistance then continue end
			local bodySize = Vector3.new(4, 5.2, 2)
			local okBox, computed = pcall(function()
				if hum.RigType == Enum.HumanoidRigType.R15 and typeof(hum.ComputeR15BodyBoundingBox) == "function" then
					return true, hum:ComputeR15BodyBoundingBox()
				end
				return false, nil
			end)
			if okBox and typeof(computed) == "Vector3" then bodySize = computed end
			local screenBox = espStore.screenBox
			local box = screenBox and screenBox(cam, root.Position, bodySize)
			if not box then continue end
			local center, half = box[1], box[2]
			local items = getInventory(player).items
			local set = getEspSlots(player)
			shown[player] = true
			local x0 = center.X - totalW * 0.5
			local y0 = center.Y + half.Y + 4
			for i = 1, SLOT_COUNT do
				local s = set[i]
				s.frame.Size = UDim2.fromOffset(sz, sz)
				s.frame.Position = UDim2.fromOffset(x0 + (i - 1) * (sz + gap), y0)
				applySlot(s, items[i])
			end
		end
		for player, set in pairs(iconCtrl.espSlots) do
			if not shown[player] then
				for _, s in ipairs(set) do s.frame.Visible = false end
			end
		end
	end

	-- Draggable row of square slots, top-center by default, always visible
	local function buildSlotsPanel()
		local panel = UI.new("Frame", {
			Name = "SlotsPanel",
			BackgroundTransparency = 1, BorderSizePixel = 0,
			ZIndex = 5, Visible = state.slotsPanel, Active = true,
		}, gui)

		for i = 1, SLOT_COUNT do
			local cell = UI.new("Frame", {
				BackgroundColor3 = Color3.fromRGB(30, 32, 31),
				BorderSizePixel = 0, ZIndex = 7,
			}, panel)
			UI.corner(cell, 4); UI.stroke(cell, C.lineBright, 1, 0.35)
			local img = UI.new("ImageLabel", {
				Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1),
				BackgroundTransparency = 1, Image = "", ZIndex = 8,
			}, cell)
			UI.corner(img, 3)
			local lbl = UI.text(cell, "", 10, Env.WHITE, Enum.Font.GothamBold,
				UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Env.Center)
			lbl.ZIndex = 9
			iconCtrl.hudSlots[i] = { frame = cell, image = img, label = lbl }
		end

		local handle = UI.handleButton(panel, 12)
		handle.Name = "DragHandle"
		dragUI.makeDraggable(panel, handle, function() iconCtrl.slotsDragged = true end,
			function() return panel.Visible end)

		iconCtrl.hudPanel = panel
		iconCtrl.hudRow = panel
		iconCtrl.applySlotsLayout()
	end

	function iconCtrl.applySlotsLayout()
		local panel = iconCtrl.hudPanel
		if not panel then return end
		panel.Visible = state.slotsPanel
		local count = math.clamp(math.floor(state.slotsCount or 5), 3, SLOT_COUNT)
		local sz = math.clamp(math.floor(state.slotsSize or 42), 24, 80)
		local gap = 4
		local pad = 4
		local width = pad * 2 + count * sz + (count - 1) * gap
		local height = pad * 2 + sz
		panel.Size = UDim2.fromOffset(width, height)
		if not iconCtrl.slotsDragged then
			panel.Position = UDim2.new(0.5, -math.floor(width / 2), 0, 12)
		end
		for i, s in ipairs(iconCtrl.hudSlots) do
			s.frame.Size = UDim2.fromOffset(sz, sz)
			s.frame.Position = UDim2.fromOffset(pad + (i - 1) * (sz + gap), pad)
			s.frame.Visible = (i <= count)
			if i <= count then
				s.label.TextSize = math.max(8, math.floor(sz * 0.36))
			end
		end
	end
	buildSlotsPanel()

	function iconCtrl.updateHud(targetInfo)
		local panel = iconCtrl.hudPanel
		if not panel then return end
		panel.Visible = state.slotsPanel
		local player = targetInfo and targetInfo.player
		local items, sig = {}, ""
		if player and state.espIcons then
			local cache = getInventory(player)
			items, sig = cache.items, cache.sig
		end
		if iconCtrl.hudSig == sig then return end
		iconCtrl.hudSig = sig
		local count = math.clamp(math.floor(state.slotsCount or 5), 3, SLOT_COUNT)
		for i = 1, count do applySlot(iconCtrl.hudSlots[i], items[i]) end
	end

	function iconCtrl.update(now, cam)
		if cam then renderEsp(cam) end
	end

	function iconCtrl.cleanup()
		pcall(function() if iconCtrl.layer then iconCtrl.layer:Destroy() end end)
		iconCtrl.layer = nil
		pcall(function() if iconCtrl.hudPanel then iconCtrl.hudPanel:Destroy() end end)
		iconCtrl.hudPanel = nil
		table.clear(iconCtrl.espSlots)
		table.clear(iconCtrl.cache)
		table.clear(iconCtrl.iconMap)
		iconCtrl.mapSeeded = nil
	end
end

----------------------------------------------------------------
local theme = {
	accent = Color3.fromRGB(255, 255, 255),
	dcont = Color3.fromRGB(18, 22, 32),
	lcont = Color3.fromRGB(30, 36, 52),
	cont = Color3.fromRGB(22, 26, 38),
	outline = Color3.fromRGB(8, 10, 16),
	outline2 = Color3.fromRGB(54, 64, 90),
}

window = library:New({ name = "Never.Win | Private", size = Vector2.new(800, 680) }, theme)

-- tab order requested: Main, Visual, Legit, Rage (+ the remaining utility tabs)
local tabMain = window:Tab({ name = "Main" })
local tabVisual = window:Tab({ name = "Visual" })
local tabLegit = window:Tab({ name = "Legit" })
local tabRage = window:Tab({ name = "Rage" })
local tabLocal = window:Tab({ name = "Local" })
local tabPlayers = window:Tab({ name = "Players" })
local tabUi = window:Tab({ name = "Ui" })

local uiReady = false

local function live(fn)
	return function(...)
		if uiReady then fn(...) end
	end
end

local function indexOf(t, v)
	for i, x in ipairs(t) do
		if x == v then return i end
	end
	return 1
end

-- shared widget helpers -------------------------------------------------------
local function addToggle(section, name, get, set, opts)
	opts = opts or {}
	local t = section:Toggle({
		name = name,
		default = get(),
		tooltip = opts.tooltip or "",
		callback = live(set),
	})
	if opts.bind then
		binds[opts.bind] = t:Keybind({ name = name, def = opts.keybind })
	end
	if opts.color then
		t:Colorpicker({ name = name, def = opts.color.get(), callback = live(opts.color.set) })
	end
	return t
end

local function addColor(section, name, get, set)
	return section:Colorpicker({ name = name, def = get(), callback = live(set) })
end

local function addSlider(section, name, min, max, get, set, opts)
	opts = opts or {}
	return section:Slider({
		name = name, min = min, max = max, def = get(),
		dec = opts.dec or 1, suf = opts.suf or "",
		mintval = opts.mintval, maxtval = opts.maxtval,
		callback = live(set),
	})
end

local function addDropdown(section, name, options, get, set, opts)
	opts = opts or {}
	return section:Dropdown({
		name = name, options = options, multi = opts.multi or false,
		default = get(), callback = live(set),
	})
end

local function addButton(section, name, cb)
	return section:Button({ name = name, callback = function() if uiReady then cb() end end })
end

local function addBallisticsControls(section)
	addToggle(section, "Auto Ballistics", function() return state.ballisticAuto end, function(v) state.ballisticAuto = v end,
		{ tooltip = "Per-weapon auto calibration: reads weapon settings and measures real shots (speed + drop)" })
	addSlider(section, "Bullet Speed", 50, 2000, function() return state.ballisticSpeed end, function(v) state.ballisticSpeed = v end,
		{ suf = " st/s", tooltip = "Fallback only — Auto Ballistics overrides this per weapon" })
	addSlider(section, "Bullet Drop", 0, 300, function() return state.ballisticDrop end, function(v) state.ballisticDrop = v end,
		{ suf = " st/s2", tooltip = "Fallback only — Auto Ballistics overrides this per weapon" })
	addToggle(section, "Show Trajectory", function() return state.ballisticShowTrajectory end, function(v) state.ballisticShowTrajectory = v end,
		{ tooltip = "Draw the predicted parabolic bullet arc and upward aim lift",
			color = { get = function() return state.ballisticTrajectoryColor end, set = function(c) state.ballisticTrajectoryColor = c end } })
	addToggle(section, "Show Calibration", function() return state.ballisticShowStatus end, function(v) state.ballisticShowStatus = v end,
		{ tooltip = "On-screen readout: weapon, speed, drop and calibration source" })
	addButton(section, "Recalibrate Gun", function() if aim.resetBallistics then aim.resetBallistics() end end)
end

-- ================================ MAIN =======================================
local secMainMove = tabMain:Section({ name = "Movement", side = "left" })
addToggle(secMainMove, "Fly", function() return state.flyArmed end, function(v)
	state.flyArmed = v
	if not v then flyCtrl.setState(false) end
end, { bind = "fly", keybind = "V", tooltip = "WASD platform flight" })
addSlider(secMainMove, "Fly Speed", 5, 60, function() return state.flySpeed end, function(v) state.flySpeed = v end)

local secMainInfo = tabMain:Section({ name = "Info", side = "right" })
addButton(secMainInfo, "RightShift - Toggle Menu", function() window:Fade() end)
addButton(secMainInfo, "F8 - Unload Script", function() if unloadScript then unloadScript() end end)

-- ================================ VISUAL =====================================
local secEsp = tabVisual:Section({ name = "ESP", side = "left" })
addToggle(secEsp, "ESP", function() return state.esp end, function(v)
	state.esp = v
	if not v then espStore.clearAllEsp() end
end, { tooltip = "Master ESP switch" })
addToggle(secEsp, "Icons", function() return state.espIcons end, function(v)
	state.espIcons = v
	if hudCtrl.apply then hudCtrl.apply() end
end, { tooltip = "6 inventory icons under each player and in the slots panel" })
addToggle(secEsp, "Auto Scale", function() return state.espAutoScale end, function(v) state.espAutoScale = v end, { tooltip = "Scale ESP to screen resolution" })
addSlider(secEsp, "ESP Scale", 50, 250, function() return state.espScale end, function(v) state.espScale = v end, { suf = "%" })
addSlider(secEsp, "Max Distance", 100, 10000, function() return state.espMaxDistance end, function(v) state.espMaxDistance = v end, { suf = " st" })
addToggle(secEsp, "Name", function() return state.espName end, function(v) state.espName = v end)
addToggle(secEsp, "Box", function() return state.espFullBox end, function(v) state.espFullBox = v end,
	{ color = { get = function() return state.espFullBoxColor end, set = function(c) state.espFullBoxColor = c end } })
addToggle(secEsp, "Corner Box", function() return state.espCornerBox end, function(v) state.espCornerBox = v end,
	{ color = { get = function() return state.espCornerBoxColor end, set = function(c) state.espCornerBoxColor = c end } })
addToggle(secEsp, "Distance", function() return state.espDistance end, function(v) state.espDistance = v end,
	{ color = { get = function() return state.espDistanceColor end, set = function(c) state.espDistanceColor = c end } })
addToggle(secEsp, "Healthbar", function() return state.espHealthbar end, function(v) state.espHealthbar = v end,
	{ color = { get = function() return state.espHealthbarColor end, set = function(c) state.espHealthbarColor = c end } })
addToggle(secEsp, "Weapon", function() return state.espWeapon end, function(v) state.espWeapon = v end,
	{ color = { get = function() return state.espWeaponColor end, set = function(c) state.espWeaponColor = c end } })
addToggle(secEsp, "Tracers", function() return state.espTracers end, function(v) state.espTracers = v end,
	{ color = { get = function() return state.espTracersColor end, set = function(c) state.espTracersColor = c end } })
addToggle(secEsp, "Skeleton", function() return state.espSkeleton end, function(v) state.espSkeleton = v end,
	{ color = { get = function() return state.espSkeletonColor end, set = function(c) state.espSkeletonColor = c end } })
addToggle(secEsp, "Head", function() return state.espHead end, function(v) state.espHead = v end,
	{ tooltip = "Line where the head is looking", color = { get = function() return state.espHeadColor end, set = function(c) state.espHeadColor = c end } })
addToggle(secEsp, "Visible Color", function() return state.espUseVisibleColor end, function(v) state.espUseVisibleColor = v end,
	{ tooltip = "Use visible / hidden colors" })
addColor(secEsp, "Visible", function() return state.espVisibleColor end, function(c) state.espVisibleColor = c end)
addColor(secEsp, "Hidden", function() return state.espHiddenColor end, function(c) state.espHiddenColor = c end)
addToggle(secEsp, "Show NPC", function() return state.espShowNpc end, function(v) state.espShowNpc = v end,
	{ color = { get = function() return state.espShowNpcColor end, set = function(c) state.espShowNpcColor = c end } })
addToggle(secEsp, "NPC Check", function() return state.espNpcCheck end, function(v) state.espNpcCheck = v end,
	{ color = { get = function() return state.espNpcCheckColor end, set = function(c) state.espNpcCheckColor = c end } })
addToggle(secEsp, "Team Check", function() return state.espTeamCheck end, function(v) state.espTeamCheck = v end,
	{ color = { get = function() return state.espTeamCheckColor end, set = function(c) state.espTeamCheckColor = c end } })
addToggle(secEsp, "Visible Check", function() return state.espVisibleCheck end, function(v) state.espVisibleCheck = v end,
	{ color = { get = function() return state.espVisibleCheckColor end, set = function(c) state.espVisibleCheckColor = c end } })

local secChams = tabVisual:Section({ name = "Chams", side = "right" })
addToggle(secChams, "Chams", function() return state.chams end, function(v)
	state.chams = v
	if not v then espStore.clearAllHighlights() end
end, { color = { get = function() return state.chamsColor end, set = function(c) state.chamsColor = c end } })
addDropdown(secChams, "Style", espStore.chamsStyleNames,
	function() return espStore.chamsStyleNames[state.chamsHighlightStyle] end,
	function(v) state.chamsHighlightStyle = indexOf(espStore.chamsStyleNames, v) end)
addToggle(secChams, "Outlines", function() return state.chamsOutlines end, function(v) state.chamsOutlines = v end,
	{ color = { get = function() return state.chamsOutlineColor end, set = function(c) state.chamsOutlineColor = c end } })
addToggle(secChams, "Visible Only", function() return state.chamsVisibleOnly end, function(v) state.chamsVisibleOnly = v end)

local secEntity = tabVisual:Section({ name = "Entity ESP", side = "left" })
addToggle(secEntity, "Entity ESP", function() return state.entityEsp end, function(v)
	state.entityEsp = v
	if not v then espStore.clearAllEntityEsp() end
end, { tooltip = "SpawnedHarvestables entities" })
addToggle(secEntity, "Box", function() return state.entityEspBox end, function(v) state.entityEspBox = v end)
addToggle(secEntity, "Name", function() return state.entityEspName end, function(v) state.entityEspName = v end)
addToggle(secEntity, "Distance", function() return state.entityEspDistance end, function(v) state.entityEspDistance = v end)
addToggle(secEntity, "Stone", function() return state.entityShowStone end, function(v) state.entityShowStone = v end,
	{ color = { get = function() return state.entityStoneColor end, set = function(c) state.entityStoneColor = c end } })
addToggle(secEntity, "Nitrat Ore", function() return state.entityShowNitratOre end, function(v) state.entityShowNitratOre = v end,
	{ color = { get = function() return state.entityNitratOreColor end, set = function(c) state.entityNitratOreColor = c end } })
addToggle(secEntity, "Iron Ore", function() return state.entityShowIronOre end, function(v) state.entityShowIronOre = v end,
	{ color = { get = function() return state.entityIronOreColor end, set = function(c) state.entityIronOreColor = c end } })
addToggle(secEntity, "Backpack", function() return state.entityShowBackpack end, function(v) state.entityShowBackpack = v end,
	{ color = { get = function() return state.entityBackpackColor end, set = function(c) state.entityBackpackColor = c end } })
addColor(secEntity, "Fallback Color", function() return state.entityEspColor end, function(c) state.entityEspColor = c end)

local secTracer = tabVisual:Section({ name = "Bullet Tracer", side = "right" })
addToggle(secTracer, "Bullet Tracer", function() return state.bulletTracer end, function(v)
	state.bulletTracer = v
	if not v then btCtrl.clearAll() end
end, { color = { get = function() return state.tracerColor end, set = function(c) state.tracerColor = c end } })
addSlider(secTracer, "Thickness", 1, 10, function() return state.tracerThickness end, function(v) state.tracerThickness = v end, { suf = " px" })
addSlider(secTracer, "Size", 4, 120, function() return state.tracerSize end, function(v) state.tracerSize = v end, { suf = " pts" })
addSlider(secTracer, "Time", 1, 10, function() return state.tracerTime end, function(v) state.tracerTime = v end, { suf = " s" })

local secCrosshair = tabVisual:Section({ name = "Crosshair", side = "right" })
addToggle(secCrosshair, "Crosshair", function() return state.crosshair end, function(v) state.crosshair = v end,
	{ tooltip = "Follows the mouse", color = { get = function() return state.crosshairColor end, set = function(c) state.crosshairColor = c end } })
addDropdown(secCrosshair, "Style", crosshairCtrl.styles,
	function() return crosshairCtrl.styles[state.crosshairStyle] end,
	function(v) state.crosshairStyle = indexOf(crosshairCtrl.styles, v) end)
addSlider(secCrosshair, "Size", 4, 60, function() return state.crosshairSize end, function(v) state.crosshairSize = v end, { suf = " px" })
addSlider(secCrosshair, "Gap", 0, 30, function() return state.crosshairGap end, function(v) state.crosshairGap = v end, { suf = " px" })
addSlider(secCrosshair, "Thickness", 1, 6, function() return state.crosshairThickness end, function(v) state.crosshairThickness = v end, { dec = 10 })
addToggle(secCrosshair, "Rainbow", function() return state.crosshairRainbow end, function(v) state.crosshairRainbow = v end)
addToggle(secCrosshair, "Outline", function() return state.crosshairOutline end, function(v) state.crosshairOutline = v end)
addToggle(secCrosshair, "Rotate", function() return state.crosshairRotate end, function(v) state.crosshairRotate = v end, { tooltip = "Spin the crosshair" })
addSlider(secCrosshair, "Rotate Speed", 10, 360, function() return state.crosshairRotateSpeed end, function(v) state.crosshairRotateSpeed = v end, { suf = " deg/s" })

-- ================================ LEGIT ======================================
local secAimbot = tabLegit:Section({ name = "Aimbot", side = "left" })
addToggle(secAimbot, "Aimbot", function() return state.aimbot end, function(v)
	state.aimbot = v
	if not v then aim.currentTarget = nil; aim.bindActive = false end
end, { bind = "aim", keybind = "MouseButton2", tooltip = "RMB by default" })
if binds.aim then binds.aim.mode = "hold" end
addDropdown(secAimbot, "Aim Mode", { "Camera", "Mouse" }, function() return state.aimMode end, function(v) state.aimMode = v end)
addToggle(secAimbot, "Team Check", function() return state.aimTeamCheck end, function(v) state.aimTeamCheck = v; aim.lastScan = 0 end)
addToggle(secAimbot, "NPC Check", function() return state.aimNpcCheck end, function(v) state.aimNpcCheck = v; aim.lastScan = 0 end)
addToggle(secAimbot, "Visible Check", function() return state.aimVisibleCheck end, function(v) state.aimVisibleCheck = v; aim.lastVisScan = 0 end)
addToggle(secAimbot, "Snapline", function() return state.aimSnapline end, function(v) state.aimSnapline = v end,
	{ color = { get = function() return state.aimSnaplineColor end, set = function(c) state.aimSnaplineColor = c end } })
addSlider(secAimbot, "Smoothness", 0, 100, function() return state.aimSmoothness end, function(v) state.aimSmoothness = v end, { suf = "%" })
addToggle(secAimbot, "Prediction", function() return state.aimPrediction end, function(v) state.aimPrediction = v end,
	{ tooltip = "Lead moving targets + compensate bullet drop (aims above at long range)" })
addSlider(secAimbot, "Prediction Power", 0, 200, function() return state.aimPredictionPower end, function(v) state.aimPredictionPower = v end, { suf = "%" })

local secBallistics = tabLegit:Section({ name = "Ballistics", side = "left" })
addBallisticsControls(secBallistics)

local secAimFov = tabLegit:Section({ name = "Aimbot FOV", side = "left" })
addToggle(secAimFov, "Show FOV", function() return state.showFov end, function(v) state.showFov = v end)
addSlider(secAimFov, "FOV Radius", 60, 1000, function() return state.fovRadius end, function(v) state.fovRadius = v end, { suf = " px" })
addDropdown(secAimFov, "FOV Style", { "Ring (Circle)", "Dotted Circle", "Dashed Circle" },
	function() return ({ "Ring (Circle)", "Dotted Circle", "Dashed Circle" })[state.fovStyle] end,
	function(v) state.fovStyle = indexOf({ "Ring (Circle)", "Dotted Circle", "Dashed Circle" }, v) end)
addColor(secAimFov, "FOV Color", function() return state.fovColor end, function(c) state.fovColor = c end)
addToggle(secAimFov, "Rainbow", function() return state.fovRainbow end, function(v) state.fovRainbow = v end,
	{ tooltip = "Rainbow FOV circle like the crosshair" })
addToggle(secAimFov, "Outline", function() return state.fovOutline end, function(v) state.fovOutline = v end,
	{ tooltip = "Black outline around the FOV circle, like ESP boxes" })
addSlider(secAimFov, "Outline Strength", 0.5, 6, function() return state.fovOutlineStrength end, function(v) state.fovOutlineStrength = v end,
	{ dec = 10, suf = " px", tooltip = "Outline thickness; 1 is a thin border like ESP boxes" })
addToggle(secAimFov, "RMB FOV Boost", function() return state.rmbFovBoost end, function(v) state.rmbFovBoost = v end,
	{ tooltip = "With a tool in hand, holding RMB makes the FOV circle 2x bigger" })
addToggle(secAimFov, "FOV Filled", function() return state.fovFilled end, function(v) state.fovFilled = v end,
	{ color = { get = function() return state.fovFillColor end, set = function(c) state.fovFillColor = c end } })
addSlider(secAimFov, "Fill Power", 5, 90, function() return state.fovFillStrength end, function(v) state.fovFillStrength = v end, { suf = "%" })
addToggle(secAimFov, "Rotate", function() return state.fovRotate end, function(v) state.fovRotate = v end)
addSlider(secAimFov, "Spin Speed", 10, 360, function() return state.fovRotateSpeed end, function(v) state.fovRotateSpeed = v end, { suf = " deg/s" })

local secFreeCam = tabLegit:Section({ name = "FreeCam", side = "right" })
addToggle(secFreeCam, "FreeCam", function() return state.freeCamArmed end, function(v)
	state.freeCamArmed = v
	if not v then fcCtrl.setState(false) end
end, { bind = "freecam", keybind = "F", tooltip = "WASD + Q/E camera" })
addSlider(secFreeCam, "Speed", 5, 150, function() return state.freeCamSpeed end, function(v) state.freeCamSpeed = v end)
addSlider(secFreeCam, "Slow", 1, 60, function() return state.freeCamSlowSpeed end, function(v) state.freeCamSlowSpeed = v end)
addToggle(secFreeCam, "Freeze Body", function() return state.freeCamFreezeChar end, function(v)
	state.freeCamFreezeChar = v
	if fcCtrl.active then fcCtrl.setAnchors(v) end
end)
addToggle(secFreeCam, "Hide GUIs", function() return state.freeCamHideGui end, function(v) state.freeCamHideGui = v end)

local secLegitMisc = tabLegit:Section({ name = "Misc", side = "right" })
addToggle(secLegitMisc, "Speedhack", function() return state.speedhack end, function(v) state.speedhack = v end, { tooltip = "C + LeftShift" })
addToggle(secLegitMisc, "FullBright", function() return state.fullbright end, setFullBright)

-- ================================ RAGE =======================================
local secSilent = tabRage:Section({ name = "Silent Aim", side = "left" })
addToggle(secSilent, "Silent Aim", function() return state.silentAim end, function(v)
	state.silentAim = v
	if not v then aim.silentTarget = nil end
end)
addDropdown(secSilent, "Target Part", { "Head", "Smart", "Torso", "HumanoidRootPart" },
	function() return state.silentTargetPart end, function(v) state.silentTargetPart = v end)
addSlider(secSilent, "Hit Chance", 1, 100, function() return state.silentHitChance end, function(v) state.silentHitChance = v end, { suf = "%" })
addSlider(secSilent, "FOV", 10, 1000, function() return state.silentFov end, function(v) state.silentFov = v end, { suf = " px" })
addToggle(secSilent, "Team Check", function() return state.silentTeamCheck end, function(v) state.silentTeamCheck = v; aim.lastScan = 0 end, { tooltip = "Ignore teammates" })
addToggle(secSilent, "NPC Check", function() return state.silentNpcCheck end, function(v) state.silentNpcCheck = v; aim.lastScan = 0 end)
addToggle(secSilent, "Visible Check", function() return state.silentVisibleCheck end, function(v) state.silentVisibleCheck = v; aim.lastVisScan = 0 end)
addToggle(secSilent, "Ignore ForceField", function() return state.silentIgnoreForceField end, function(v) state.silentIgnoreForceField = v; aim.lastScan = 0 end)
addToggle(secSilent, "Snapline", function() return state.silentSnapline end, function(v) state.silentSnapline = v end,
	{ color = { get = function() return state.silentSnaplineColor end, set = function(c) state.silentSnaplineColor = c end } })
addToggle(secSilent, "Prediction", function() return state.silentPrediction end, function(v) state.silentPrediction = v end,
	{ tooltip = "Lead moving targets + compensate bullet drop (aims above at long range)" })
addSlider(secSilent, "Prediction Power", 0, 200, function() return state.silentPredictionPower end, function(v) state.silentPredictionPower = v end, { suf = "%" })

local secSilentFov = tabRage:Section({ name = "Silent FOV", side = "right" })
addToggle(secSilentFov, "Show FOV", function() return state.silentShowFov end, function(v) state.silentShowFov = v end)
addSlider(secSilentFov, "FOV Radius", 10, 1000, function() return state.silentFov end, function(v) state.silentFov = v end, { suf = " px" })
addColor(secSilentFov, "FOV Color", function() return state.silentFovColor end, function(c) state.silentFovColor = c end)
addToggle(secSilentFov, "Rainbow", function() return state.silentFovRainbow end, function(v) state.silentFovRainbow = v end,
	{ tooltip = "Rainbow Silent FOV circle like the crosshair" })
addToggle(secSilentFov, "Outline", function() return state.silentFovOutline end, function(v) state.silentFovOutline = v end,
	{ tooltip = "Black outline around the Silent FOV circle, like ESP boxes" })
addSlider(secSilentFov, "Outline Strength", 0.5, 6, function() return state.silentFovOutlineStrength end, function(v) state.silentFovOutlineStrength = v end,
	{ dec = 10, suf = " px", tooltip = "Outline thickness; 1 is a thin border like ESP boxes" })
addToggle(secSilentFov, "FOV Fill", function() return state.silentFovFilled end, function(v) state.silentFovFilled = v end,
	{ color = { get = function() return state.silentFovFillColor end, set = function(c) state.silentFovFillColor = c end } })
addSlider(secSilentFov, "Fill Power", 5, 90, function() return state.silentFovFillStrength end, function(v) state.silentFovFillStrength = v end, { suf = "%" })
addToggle(secSilentFov, "Rotate Circle", function() return state.silentFovRotate end, function(v) state.silentFovRotate = v end)
addSlider(secSilentFov, "Spin Speed", 10, 360, function() return state.silentFovRotateSpeed end, function(v) state.silentFovRotateSpeed = v end, { suf = " deg/s" })
addToggle(secSilentFov, "HitScan", function() return state.hitScan end, function(v) state.hitScan = v end,
	{ tooltip = "Полоска ниже ФОВ: зелёная — выстрел зарегистрируется, чёрная — нет" })
addColor(secSilentFov, "HitScan Color", function() return state.hitScanColor end, function(c) state.hitScanColor = c end)
addSlider(secSilentFov, "Max Distance", 100, 10000, function() return state.silentMaxDistance end, function(v) state.silentMaxDistance = v end, { suf = " st" })

local secSilentBallistics = tabRage:Section({ name = "Ballistics", side = "right" })
addBallisticsControls(secSilentBallistics)

-- ================================ LOCAL ======================================
local secLocal = tabLocal:Section({ name = "Camera & Player", side = "left" })
addToggle(secLocal, "FOV Changer", function() return state.fovChanger end, function(v)
	state.fovChanger = v
	if v then applyFov() else restoreFov() end
end)
addSlider(secLocal, "FOV", 60, 120, function() return state.fovValue end, function(v) state.fovValue = v; applyFov() end)
addToggle(secLocal, "Zoom", function() return state.zoomArmed end, function(v)
	state.zoomArmed = v
	if not v then applyFov(1 / 60) end
end, { bind = "zoom", keybind = "Z", tooltip = "Hold the bind to zoom in (Z by default)" })
if binds.zoom then binds.zoom.mode = "hold" end
addSlider(secLocal, "Zoom Strength", 1, 20, function() return state.zoomStrength end, function(v) state.zoomStrength = v end,
	{ suf = "x", tooltip = "Zoom magnification while holding the Zoom bind" })

addToggle(secLocal, "Motion Blur", function() return state.motionBlur end, function(v) state.motionBlur = v end, { tooltip = "Camera motion blur" })
addSlider(secLocal, "Blur Strength", 1, 100, function() return state.motionBlurStrength end, function(v) state.motionBlurStrength = v end, { suf = "%" })
addToggle(secLocal, "Remove Grass", function() return state.removeGrass end, setRemoveGrass)
addToggle(secLocal, "Self Chams", function() return state.selfChams end, function(v)
	state.selfChams = v
	if v then chamsSelfCtrl.scanAndApply() else chamsSelfCtrl.restore() end
end, { color = { get = function() return state.selfChamsColor end, set = function(c)
	state.selfChamsColor = c
	if state.selfChams then chamsSelfCtrl.scanAndApply() end
end } })
local selfChamsStyleNames = {}
for _, preset in ipairs(chamsSelfCtrl.presets) do table.insert(selfChamsStyleNames, preset.name) end
addDropdown(secLocal, "Chams Style", selfChamsStyleNames,
	function() return (chamsSelfCtrl.presets[state.chamsStyle] or chamsSelfCtrl.presets[1]).name end,
	function(v)
		state.chamsStyle = indexOf(selfChamsStyleNames, v)
		if state.selfChams then chamsSelfCtrl.scanAndApply() end
	end)
addToggle(secLocal, "HitSound", function() return state.hitSound end, function(v)
	state.hitSound = v
	if not v then hitCtrl.clearSounds() end
end)
local hitSoundNames = {}
for _, preset in ipairs(hitCtrl.presets) do table.insert(hitSoundNames, preset.name) end
addDropdown(secLocal, "HitSound Preset", hitSoundNames,
	function() return (hitCtrl.presets[state.hitSoundStyle] or hitCtrl.presets[1]).name end,
	function(v)
		for i, p in ipairs(hitCtrl.presets) do
			if p.name == v then
				state.hitSoundStyle = i
				hitCtrl.play(i)
			end
		end
	end)
addToggle(secLocal, "Anti-AFK", function() return state.antiAfk end, function(v) state.antiAfk = v end)

local secWeapon = tabLocal:Section({ name = "Weapon", side = "left" })
addToggle(secWeapon, "No Recoil", function() return state.noRecoil end, function(v)
	state.noRecoil = v
	recoilCtrl.refresh()
end, { tooltip = "Zero recoil on the equipped gun" })
addToggle(secWeapon, "No Spread", function() return state.noSpread end, function(v)
	state.noSpread = v
	recoilCtrl.refresh()
end, { tooltip = "Zero bullet spread / inaccuracy" })

local secLocalRight = tabLocal:Section({ name = "Custom Sky", side = "right" })
addToggle(secLocalRight, "Custom Sky", function() return state.customSky end, function(v) skyCtrl.setEnabled(v) end)
addDropdown(secLocalRight, "Sky Preset", { "Galaxy", "Black", "Purple void", "Custom ID" },
	function() return state.skySelectedName or "Custom ID" end,
	function(v)
		if v == "Custom ID" then return end
		for _, s in ipairs(skyCtrl.presets) do
			if s.name == v then
				state.skySelectedId = s.id
				state.skySelectedName = s.name
				if state.customSky then skyCtrl.applyId(s.id, s.name) end
			end
		end
	end)
local skyIdBox = secLocalRight:Textbox({ name = "Custom Sky ID", default = "" })
addButton(secLocalRight, "Apply Custom ID", function()
	local clean = tostring(skyIdBox:Get() or ""):gsub("%D", "")
	if clean ~= "" then
		state.skySelectedId = clean
		state.skySelectedName = nil
		if state.customSky then skyCtrl.applyId(clean, nil) end
	end
end)
addSlider(secLocalRight, "Time of Day", 0, 24, function() return state.skyTimeValue end, function(v)
	state.skyTimeValue = v
	if state.customSky then Services.Lighting.ClockTime = v end
end, { dec = 4 })
addToggle(secLocalRight, "Freeze Time", function() return state.skyTimeFreeze end, function(v)
	state.skyTimeFreeze = v
	if v and state.customSky then Services.Lighting.ClockTime = state.skyTimeValue end
end)
addToggle(secLocalRight, "No Fog & Atmo", function() return state.skyNoFog end, function(v)
	if state.customSky then skyCtrl.setNoFog(v) else state.skyNoFog = v end
end)
addToggle(secLocalRight, "Hide Sun & Moon", function() return state.skyHideSunMoon end, function(v)
	state.skyHideSunMoon = v
	if skyCtrl.ourSky then skyCtrl.ourSky.CelestialBodiesShown = not v end
end)

local secVm = tabLocal:Section({ name = "Custom ViewModel", side = "right" })
addToggle(secVm, "Custom ViewModel", function() return state.customViewModel end, function(v)
	state.customViewModel = v
	vmCtrl.lastStatus = ""
	if v then vmCtrl.step() else vmCtrl.restoreTransforms() end
end)
addDropdown(secVm, "VM Mode", vmCtrl.modes,
	function() return vmCtrl.modes[state.vmModeIdx] or "Auto" end,
	function(v)
		state.vmModeIdx = indexOf(vmCtrl.modes, v)
		vmCtrl.restoreTransforms()
		vmCtrl.lastStatus = ""
		if state.customViewModel then vmCtrl.step() end
	end)
local vmSliders = {}
vmSliders.X = addSlider(secVm, "Offset X", -5, 5, function() return state.vmX end, function(v)
	state.vmX = v
	if state.customViewModel then vmCtrl.step() end
end, { dec = 100 })
vmSliders.Y = addSlider(secVm, "Offset Y", -5, 5, function() return state.vmY end, function(v)
	state.vmY = v
	if state.customViewModel then vmCtrl.step() end
end, { dec = 100 })
vmSliders.Z = addSlider(secVm, "Offset Z", -5, 5, function() return state.vmZ end, function(v)
	state.vmZ = v
	if state.customViewModel then vmCtrl.step() end
end, { dec = 100 })
addButton(secVm, "Reset Offset", function()
	vmCtrl.restoreTransforms()
	if vmSliders.X then vmSliders.X:Set(0) end
	if vmSliders.Y then vmSliders.Y:Set(0) end
	if vmSliders.Z then vmSliders.Z:Set(0) end
end)

-- ================================ PLAYERS ====================================
local secPlayers = tabPlayers:Section({ name = "Server Players", side = "left" })

local function playerNames()
	local names = {}
	for _, p in ipairs(Services.Players:GetPlayers()) do
		table.insert(names, p.Name)
	end
	table.sort(names)
	return names
end

local playersDropdown = secPlayers:Dropdown({
	name = "Player List",
	options = playerNames(),
	scrollable = true,
	vis = 8,
})
local onlineBox = secPlayers:Textbox({ name = "Online", default = tostring(#Services.Players:GetPlayers()) })
local spectateToggle = addToggle(secPlayers, "Spectate", function() return state.spectate end, function(v) state.spectate = v end, { tooltip = "Follow the selected player (3rd person)" })

local function refreshPlayers()
	local names = playerNames()
	if playersDropdown then playersDropdown:Refresh(names) end
	if onlineBox then onlineBox:Set(tostring(#names)) end
end
trackConn(Services.Players.PlayerAdded:Connect(refreshPlayers))
trackConn(Services.Players.PlayerRemoving:Connect(refreshPlayers))

-- ================================ UI =========================================
local configCtrl = {}
do
	local CONFIG_DIR = "NeverWIN"
	local CONFIG_FILE = CONFIG_DIR .. "/configs.json"
	local LAST_FILE = CONFIG_DIR .. "/last.txt"
	local AUTOLOAD_FILE = CONFIG_DIR .. "/autoload.txt"

	local function sanitize(name)
		name = tostring(name or ""):gsub("[^%w_%-%. ]", "")
		return (name:gsub("^%s+", ""):gsub("%s+$", ""))
	end

	local function http()
		return game:GetService("HttpService")
	end

	local function readAll()
		if type(readfile) ~= "function" or type(isfile) ~= "function" or not isfile(CONFIG_FILE) then return {} end
		local ok, data = pcall(function() return http():JSONDecode(readfile(CONFIG_FILE)) end)
		return (ok and type(data) == "table") and data or {}
	end

	local function writeAll(all)
		if type(writefile) ~= "function" then return false end
		if type(makefolder) == "function" then pcall(makefolder, CONFIG_DIR) end
		local ok, data = pcall(function() return http():JSONEncode(all) end)
		if not ok or not data then return false end
		return pcall(writefile, CONFIG_FILE, data)
	end

	function configCtrl.names()
		local all = readAll()
		local names = {}
		for name in pairs(all) do table.insert(names, name) end
		table.sort(names)
		return names
	end

	function configCtrl.getLast()
		if type(readfile) ~= "function" or type(isfile) ~= "function" or not isfile(LAST_FILE) then return nil end
		local ok, data = pcall(readfile, LAST_FILE)
		if ok and type(data) == "string" and data ~= "" then return data end
		return nil
	end

	function configCtrl.setLast(name)
		if type(writefile) ~= "function" then return end
		if type(makefolder) == "function" then pcall(makefolder, CONFIG_DIR) end
		pcall(writefile, LAST_FILE, tostring(name or ""))
	end

	function configCtrl.getAutoLoad()
		if type(readfile) ~= "function" or type(isfile) ~= "function" or not isfile(AUTOLOAD_FILE) then return false end
		local ok, data = pcall(readfile, AUTOLOAD_FILE)
		return ok and tostring(data) == "1"
	end

	function configCtrl.setAutoLoad(on)
		if type(writefile) ~= "function" then return end
		if type(makefolder) == "function" then pcall(makefolder, CONFIG_DIR) end
		pcall(writefile, AUTOLOAD_FILE, on and "1" or "0")
	end

	function configCtrl.save(name)
		name = sanitize(name)
		if name == "" then return false end
		local ok, json = pcall(function() return window:GetFakeRealNoobConfigFunctionDontUseMe() end)
		if not ok or not json then return false end
		local decodedOk, decoded = pcall(function() return http():JSONDecode(json) end)
		if not decodedOk or type(decoded) ~= "table" then return false end
		local all = readAll()
		all[name] = decoded
		local ok2 = writeAll(all)
		if ok2 then configCtrl.setLast(name) end
		return ok2
	end

	function configCtrl.load(name)
		name = sanitize(name)
		local cfg = readAll()[name]
		if type(cfg) ~= "table" then return false end
		local ok = pcall(function()
			window:BestFunctionToKillMyselfFurryGayPornFemboyDildoMasterAloneWolfMode(cfg)
		end)
		if ok then configCtrl.setLast(name) end
		return ok
	end

	function configCtrl.delete(name)
		name = sanitize(name)
		local all = readAll()
		if all[name] == nil then return false end
		all[name] = nil
		local ok = writeAll(all)
		if ok and configCtrl.getLast() == name then configCtrl.setLast("") end
		return ok
	end

	-- import configs saved by the old per-file version
	if type(listfiles) == "function" and type(isfile) == "function" and type(readfile) == "function" then
		local ok, files = pcall(listfiles, CONFIG_DIR)
		if ok and type(files) == "table" then
			local all = readAll()
			local changed = false
			for _, path in ipairs(files) do
				local nm = tostring(path):match("([^/\\]+)%.json$")
				if nm and nm ~= "configs" and all[nm] == nil then
					local ok2, decoded = pcall(function() return http():JSONDecode(readfile(path)) end)
					if ok2 and type(decoded) == "table" then
						all[nm] = decoded
						changed = true
					end
				end
			end
			if changed then writeAll(all) end
		end
	end
end

local secMenu = tabUi:Section({ name = "Menu", side = "left" })
addToggle(secMenu, "Watermark", function() return state.watermark end, function(v)
	state.watermark = v
	if window.watermark then window.watermark:SetVisible(v) end
end)
addColor(secMenu, "Menu Accent", function() return theme.accent end, function(c)
	theme.accent = c
	local newTheme = {}
	for k, v in pairs(theme) do newTheme[k] = v end
	newTheme.accent = c
	window:NewTheme(newTheme)
	if hudCtrl.setAccent then hudCtrl.setAccent(c) end
end)
addButton(secMenu, "Unload Script", function() if unloadScript then unloadScript() end end)
binds.menu = secMenu:Keybind({ name = "Menu Key", def = "RightShift" })
binds.panic = secMenu:Keybind({ name = "Panic Key", def = "F8" })

local secInterface = tabUi:Section({ name = "Interface", side = "left" })
addToggle(secInterface, "Keybind List", function() return state.keybind end, function(v)
	state.keybind = v
	if window.kblist then
		window.kblist:ShowHideFromMyLifePleaseSomebodyKillMeIDontWantToBeAliveRightNowImUselessInMyLife(v)
	end
end)
addToggle(secInterface, "Target HUD", function() return state.target end, function(v)
	state.target = v
	if hudCtrl.setVisible then hudCtrl.setVisible(v) end
end)
addDropdown(secInterface, "HUD Style", hudCtrl.styleNames,
	function() return hudCtrl.styleNames[state.style] end,
	function(v)
		state.style = indexOf(hudCtrl.styleNames, v)
		if hudCtrl.apply then hudCtrl.apply() end
	end)
addSlider(secInterface, "HUD Width", 190, 420, function() return state.width end, function(v)
	state.width = v
	if hudCtrl.apply then hudCtrl.apply() end
end, { suf = " px" })
addSlider(secInterface, "HUD Scale", 60, 150, function() return state.scale end, function(v)
	state.scale = v
	if hudCtrl.apply then hudCtrl.apply() end
end, { suf = "%" })
addToggle(secInterface, "Slots Panel", function() return state.slotsPanel end, function(v)
	state.slotsPanel = v
	if iconCtrl.applySlotsLayout then iconCtrl.applySlotsLayout() end
end, { tooltip = "Draggable row of squares at top-center; always visible" })
addDropdown(secInterface, "Slots Count", { "3", "4", "5", "6" },
	function() return tostring(state.slotsCount or 5) end,
	function(v)
		state.slotsCount = tonumber(v) or 5
		if iconCtrl.applySlotsLayout then iconCtrl.applySlotsLayout() end
	end)
addSlider(secInterface, "Slots Size", 24, 80, function() return state.slotsSize end, function(v)
	state.slotsSize = v
	if iconCtrl.applySlotsLayout then iconCtrl.applySlotsLayout() end
end, { suf = " px" })

local secAbout = tabUi:Section({ name = "About", side = "right" })
addButton(secAbout, "Never.Win | Private", function() end)
addButton(secAbout, "Features: xevqire & BoyKisser", function() end)
addButton(secAbout, "Piar pls", function() end)

local secConfigs = tabUi:Section({ name = "Configs", side = "right" })
local cfgNameBox = secConfigs:Textbox({ name = "Enter Name", default = "default" })
local cfgList = secConfigs:List({ name = "Saved Configs", options = { "", "", "", "", "", "", "", "", "", "", "" }, def = "" })
local function cfgNotify(msg)
	if window.ntiflist then window.ntiflist:new({ text = msg }) end
end
local function refreshConfigs(selectName)
	local names = configCtrl.names()
	local opts = {}
	for _, n in ipairs(names) do table.insert(opts, n) end
	while #opts < 11 do table.insert(opts, "") end
	pcall(function() cfgList:Refresh(opts) end)
	local want = selectName
	if want == nil then
		local cur = cfgList:Get()
		if type(cur) == "string" and table.find(names, cur) then want = cur end
	end
	if not want or want == "" then want = names[1] end
	if want then pcall(function() cfgList:Set(want) end) end
end
refreshConfigs()

local cfgCaretOn, cfgCaretTimer = false, 0
local cfgLastPick = cfgList:Get()

local function cfgName()
	return ((cfgNameBox:Get() or ""):gsub("|", ""))
end

local function updateConfigWidgets(dt)
	local pick = cfgList:Get()
	if pick ~= cfgLastPick then
		cfgLastPick = pick
		if type(pick) == "string" and pick ~= "" then
			cfgNameBox:Set(pick)
		end
	end

	if cfgNameBox.typing then
		cfgCaretTimer += dt
		if cfgCaretTimer >= 0.5 then
			cfgCaretTimer = 0
			cfgCaretOn = not cfgCaretOn
		end
		local raw = cfgNameBox:Get() or ""
		local shown = (raw:gsub("|", "")) .. (cfgCaretOn and "|" or "")
		if shown ~= raw then cfgNameBox:Set(shown) end
	else
		cfgCaretOn, cfgCaretTimer = false, 0
		local raw = cfgNameBox:Get() or ""
		if raw:find("|", 1, true) then cfgNameBox:Set((raw:gsub("|", ""))) end
	end
end

window:Connect({ con = "tab", callback = function(name)
	if name == "Ui" then refreshConfigs() end
end })
addButton(secConfigs, "Load", function()
	local name = cfgList:Get()
	if type(name) ~= "string" or name == "" then name = cfgName() end
	if configCtrl.load(name) then cfgNotify("Loaded: " .. tostring(name)) else cfgNotify("Load failed: " .. tostring(name)) end
end)
addButton(secConfigs, "Save", function()
	local name = cfgName()
	if name == "" then name = cfgList:Get() end
	if configCtrl.save(name) then
		refreshConfigs(name)
		cfgNotify("Saved: " .. tostring(name))
	else
		cfgNotify("Save failed: " .. tostring(name))
	end
end)
addButton(secConfigs, "Delete", function()
	local name = cfgList:Get()
	if type(name) ~= "string" or name == "" then name = cfgName() end
	if configCtrl.delete(name) then
		refreshConfigs()
		cfgNotify("Deleted: " .. tostring(name))
	else
		cfgNotify("Delete failed: " .. tostring(name))
	end
end)
local autoLoadToggle = addToggle(secConfigs, "Auto Load Last Config", function() return state.autoLoadConfig end, function(v)
	state.autoLoadConfig = v
	configCtrl.setAutoLoad(v)
end)

---------------------------------------------------------------- init the library
window:Init()
warn("[NeverWIN] menu ready")
uiReady = true

if window.watermark then
	window.watermark:SetText("Never.Win | Private")
	window.watermark:SetVisible(state.watermark)
end
if window.kblist then
	window.kblist:ShowHideFromMyLifePleaseSomebodyKillMeIDontWantToBeAliveRightNowImUselessInMyLife(state.keybind)
end
skyCtrl.setStatus = function(msg)
	if window.ntiflist then window.ntiflist:new({ text = msg }) end
end
vmCtrl.setStatus = function(msg, active)
	if window.ntiflist then window.ntiflist:new({ text = msg, pulse = active and true or false }) end
end
window:SelectTab("Main")

local autoOn = configCtrl.getAutoLoad()
state.autoLoadConfig = autoOn
if autoLoadToggle and autoLoadToggle.state ~= autoOn then
	autoLoadToggle.state = autoOn
	autoLoadToggle:Update()
end
if autoOn then
	local lastName = configCtrl.getLast()
	if lastName then
		configCtrl.load(lastName)
		refreshConfigs(lastName)
	end
end

---------------------------------------------------------------- Menu background: snow + blur (only while the menu is open)
local menuFx = { flakes = {}, blur = nil, open = nil }
do
	local FLAKE_COUNT = 32
	local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1920, 1080)

	for i = 1, FLAKE_COUNT do
		local created, d = pcall(function()
			local dd = Drawing.new("Square")
			dd.Filled = true
			dd.Thickness = 1
			dd.Color = Env.WHITE
			dd.Transparency = 0.35 + math.random() * 0.5
			dd.Size = Vector2.new(1 + math.random() * 2.4, 1 + math.random() * 2.4)
			dd.ZIndex = 0
			dd.Visible = false
			return dd
		end)
		if created and d then
			table.insert(menuFx.flakes, {
				draw = d,
				x = math.random() * vp.X,
				y = math.random() * vp.Y,
				speed = 22 + math.random() * 55,
				drift = 8 + math.random() * 20,
				phase = math.random() * math.pi * 2,
			})
		end
	end

	for _, fx in ipairs(Services.Lighting:GetChildren()) do
		if fx:IsA("BlurEffect") and fx.Name == "NW_MenuBlur" then
			pcall(function() fx:Destroy() end)
		end
	end

	local blurOk, blur = pcall(function()
		local b = Instance.new("BlurEffect")
		b.Name = "NW_MenuBlur"
		b.Size = 14
		b.Enabled = false
		b.Parent = Services.Lighting
		return b
	end)
	menuFx.blur = blurOk and blur or nil

	local elapsed = 0
	trackConn(Services.RunService.RenderStepped:Connect(function(dt)
		if Runtime.unloaded then return end
		local open = window.frame ~= nil and window.frame.Visible == true
		if open ~= menuFx.open then
			menuFx.open = open
			if menuFx.blur then pcall(function() menuFx.blur.Enabled = open end) end
			for _, f in ipairs(menuFx.flakes) do f.draw.Visible = open end
		end
		if not open then return end

		elapsed += dt
		local cam = workspace.CurrentCamera
		local vpNow = cam and cam.ViewportSize or vp
		for _, f in ipairs(menuFx.flakes) do
			f.y += f.speed * dt
			if f.y > vpNow.Y + 4 then
				f.y = -4
				f.x = math.random() * vpNow.X
			end
			local x = f.x + math.sin(elapsed * 1.4 + f.phase) * f.drift
			if x < 0 then x = x + vpNow.X elseif x > vpNow.X then x = x - vpNow.X end
			f.draw.Position = Vector2.new(math.floor(x), math.floor(f.y))
		end
	end))
end
warn("[NeverWIN] background fx ready")

---------------------------------------------------------------- Main loops & Unload
unloadScript = function()
	if Runtime.unloaded then return end
	Runtime.unloaded = true

	local function try(fn)
		local ok, err = pcall(fn)
		if not ok then warn("[NeverWIN] unload: " .. tostring(err)) end
	end

	try(function()
		state.fly = false; state.freeCam = false; state.aimbot = false; state.silentAim = false; state.customSky = false; state.customViewModel = false
		if flyCtrl.plat then flyCtrl.plat:Destroy(); flyCtrl.plat = nil end
	end)
	try(function() fcCtrl.setState(false) end)
	try(function()
		local curCam = workspace.CurrentCamera
		if curCam and fcCtrl.savedCamType then curCam.CameraType = fcCtrl.savedCamType end
		if state.spectate then
			state.spectate = false
			if curCam then
				curCam.CameraType = Enum.CameraType.Custom
				curCam.CameraSubject = Env.lp.Character and Env.lp.Character:FindFirstChildOfClass("Humanoid")
			end
		end
	end)
	try(function()
		if aim.hooks and type(hookmetamethod) == "function" then
			if aim.hooks.index then hookmetamethod(game, "__index", aim.hooks.index) end
			if aim.hooks.namecall then hookmetamethod(game, "__namecall", aim.hooks.namecall) end
			aim.hooks.index, aim.hooks.namecall = nil, nil
		end
	end)
	try(function() skyCtrl.reset() end)
	try(function() vmCtrl.restoreTransforms() end)
	try(function() btCtrl.clearAll() end)
	try(function() iconCtrl.cleanup() end)
	try(function() aim.cleanupTrajectory() end)
	try(function() espStore.clearAllEsp() end)
	try(function() espStore.clearAllEntityEsp() end)
	try(function() espStore.clearAllHighlights() end)
	try(function() hitCtrl.clearSounds() end)
	try(function() chamsSelfCtrl.restore() end)
	try(function() recoilCtrl.restore() end)
	try(function() if menuFx.blur then menuFx.blur:Destroy(); menuFx.blur = nil end end)
	try(function() if motionBlur.fx then motionBlur.fx:Destroy(); motionBlur.fx = nil end end)
	try(function()
		Services.UIS.MouseBehavior = Enum.MouseBehavior.Default
		Services.UIS.MouseIconEnabled = true
	end)
	try(function()
		for _, f in ipairs(menuFx.flakes) do pcall(function() f.draw:Remove() end) end
		table.clear(menuFx.flakes)
	end)
	try(function() if crosshairCtrl.cleanup then crosshairCtrl.cleanup() end end)
	try(function()
		state.fullbright = false
		if fullBrightConn then pcall(function() fullBrightConn:Disconnect() end); fullBrightConn = nil end
		Services.Lighting.Ambient = Runtime.defaultAmbient
		Services.Lighting.ColorShift_Bottom = Runtime.defaultColorShiftBottom
		Services.Lighting.ColorShift_Top = Runtime.defaultColorShiftTop
		pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, FOV_BIND_NAME)
		restoreFov()
	end)

	for _, conn in ipairs(Runtime.connections) do pcall(function() conn:Disconnect() end) end
	table.clear(Runtime.connections)

	try(function() if rawget(_G, "NW_SilentAim") then rawset(_G, "NW_SilentAim", nil) end end)
	try(function() if window and window.Unload then window:Unload() end end)
	try(function() if gui and gui.Parent then gui:Destroy() end end)
end

---------------------------------------------------------------- Menu / panic keys (direct, independent of the keybind widget state)
local spectateWasActive = false

trackConn(Services.UIS.InputBegan:Connect(function(input, gameProcessed)
	if Runtime.unloaded or gameProcessed then return end
	local pressed = (input.UserInputType == Enum.UserInputType.Keyboard) and input.KeyCode.Name or input.UserInputType.Name
	if pressed == "Unknown" then return end
	local panicKey = binds.panic and binds.panic.value
	local menuKey = binds.menu and binds.menu.value
	if panicKey and pressed == panicKey then
		unloadScript()
		return
	end
	if menuKey and pressed == menuKey then
		if window.shit and window.shit.textbox then return end
		window:Fade()
	end
end))

local function pollBinds()
	if window.shit and window.shit.textbox then
		for _, kb in pairs(binds) do
			local idx = table.find(window.kbds, kb.pointer)
			if idx then table.remove(window.kbds, idx) end
		end
	end
end

local renderFrame = 0
local espErrLogged = false

local function safeLoop(fn)
	local logged = false
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok and not logged then
			logged = true
			warn("[NeverWIN] loop error: " .. tostring(err))
		end
	end
end

trackConn(Services.RunService.RenderStepped:Connect(safeLoop(function(dt)
	if Runtime.unloaded then return end
	renderFrame += 1
	if renderFrame % 10 == 0 then pcall(recoilCtrl.refresh) end
	local cam = workspace.CurrentCamera
	if cam then Env.camera = cam end

	pollBinds()

	if state.spectate and cam then
		local targetName = playersDropdown and playersDropdown:Get() or nil
		local target = targetName and Services.Players:FindFirstChild(targetName)
		local thum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		if thum then
			cam.CameraSubject = thum
			cam.CameraType = Enum.CameraType.Custom
			pcall(function()
				if Env.lp.CameraMode ~= Enum.CameraMode.Classic then Env.lp.CameraMode = Enum.CameraMode.Classic end
			end)
			spectateWasActive = true
		else
			if spectateToggle then spectateToggle:Set(false) end
		end
	elseif spectateWasActive then
		spectateWasActive = false
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local ownHum = Env.lp.Character and Env.lp.Character:FindFirstChildOfClass("Humanoid")
			cam.CameraSubject = ownHum
		end
	end


	aim.bindActive = bindActive(binds.aim)
	local flyDesired = state.flyArmed and bindActive(binds.fly)
	if flyDesired ~= state.fly then flyCtrl.setState(flyDesired) end
	local fcDesired = state.freeCamArmed and bindActive(binds.freecam)
	if fcDesired ~= state.freeCam then fcCtrl.setState(fcDesired) end

	aim.currentTarget = (state.aimbot and cam) and aim.findBestAimTarget(cam) or nil
	aim.silentTarget = (state.silentAim and cam) and aim.findBestSilentTarget(cam) or nil

	if aim.isEngaged() and cam and aim.currentTarget then aim.applyToTarget(cam, aim.currentTarget, dt) end
	aim.updateFovAndSnapline(cam, aim.currentTarget, aim.silentTarget, dt)
	aim.updateTrajectory(cam)

	if fcCtrl.active and cam then
		local moveSpeed = (Services.UIS:IsKeyDown(Enum.KeyCode.LeftShift) or Services.UIS:IsKeyDown(Enum.KeyCode.RightShift)) and state.freeCamSlowSpeed or state.freeCamSpeed
		local moveVec = Vector3.zero
		if Services.UIS:IsKeyDown(Enum.KeyCode.W) then moveVec += Vector3.new(0, 0, -1) end
		if Services.UIS:IsKeyDown(Enum.KeyCode.S) then moveVec += Vector3.new(0, 0, 1) end
		if Services.UIS:IsKeyDown(Enum.KeyCode.A) then moveVec += Vector3.new(-1, 0, 0) end
		if Services.UIS:IsKeyDown(Enum.KeyCode.D) then moveVec += Vector3.new(1, 0, 0) end
		if Services.UIS:IsKeyDown(Enum.KeyCode.E) or Services.UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
		if Services.UIS:IsKeyDown(Enum.KeyCode.Q) then moveVec += Vector3.new(0, -1, 0) end
		if moveVec.Magnitude > 0 then moveVec = moveVec.Unit end

		local rotCF = CFrame.fromEulerAnglesYXZ(fcCtrl.pitch, fcCtrl.yaw, 0)
		fcCtrl.pos += (rotCF * moveVec) * (moveSpeed * math.max(dt, 0.001))
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.new(fcCtrl.pos) * rotCF
		-- lock the mouse so looking around works without holding RMB and never hits the screen edge
		pcall(function() Services.UIS.MouseBehavior = Enum.MouseBehavior.LockCenter; Services.UIS.MouseIconEnabled = false end)
	end

	motionBlur.update(dt)
	if state.customViewModel then vmCtrl.step() end
	local okEsp, errEsp = pcall(espStore.step)
	if not okEsp and not espErrLogged then
		espErrLogged = true
		warn("[NeverWIN] esp error: " .. tostring(errEsp))
	end
	btCtrl.update(os.clock())
	hudCtrl.updateHud(aim.currentTarget or aim.silentTarget)
	iconCtrl.updateHud(aim.currentTarget or aim.silentTarget)
	iconCtrl.update(os.clock(), cam)
	updateConfigWidgets(dt)
end)))
warn("[NeverWIN]")
