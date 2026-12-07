-- TooltipMove
-- Repositions the default (screen-anchored) GameTooltip.
-- Written for the 1.12 client (Lua 5.0): no '#' operator, no select(), no '...' tricks,
-- event handlers use the globals this / event / arg1.

local POINTS = {
	"TOPLEFT", "TOP", "TOPRIGHT",
	"LEFT", "CENTER", "RIGHT",
	"BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT",
}

local db           -- saved settings (TooltipMoveDB)
local locked = true -- not saved: you always start locked
local anchor       -- the draggable handle

------------------------------------------------------------------------
-- helpers
------------------------------------------------------------------------

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99TooltipMove:|r " .. msg)
end

local function InitDB()
	if type(TooltipMoveDB) ~= "table" then
		TooltipMoveDB = {}
	end
	db = TooltipMoveDB
	if db.enabled == nil then db.enabled = true end
	if not db.point then db.point = "BOTTOMRIGHT" end
	-- db.x / db.y stay nil until you drag the handle (nil = Blizzard's default spot)
end

local function IsValidPoint(p)
	for i = 1, table.getn(POINTS) do
		if POINTS[i] == p then return true end
	end
	return false
end

------------------------------------------------------------------------
-- the anchor handle (small green square you drag around while unlocked)
------------------------------------------------------------------------

anchor = CreateFrame("Frame", "TooltipMoveAnchor", UIParent)
anchor:SetWidth(20)
anchor:SetHeight(20)
anchor:SetFrameStrata("TOOLTIP")
anchor:SetFrameLevel(GameTooltip:GetFrameLevel() + 10) -- draw above the sample tooltip
anchor:SetMovable(true)
anchor:SetClampedToScreen(true)
anchor:RegisterForDrag("LeftButton")
anchor:EnableMouse(false)
anchor:SetAlpha(0)
-- Blizzard's default tooltip spot: bottom-right corner
anchor:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -13, 70)

local tex = anchor:CreateTexture(nil, "OVERLAY")
tex:SetAllPoints(anchor)
tex:SetTexture(0.2, 1, 0.2, 0.85)

local function PositionAnchor()
	anchor:ClearAllPoints()
	if db and db.x and db.y then
		anchor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.x, db.y)
	else
		anchor:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -13, 70)
	end
end

------------------------------------------------------------------------
-- placing the tooltip
------------------------------------------------------------------------

-- The tooltip's chosen corner/edge (db.point) is pinned to the same point of
-- the handle, so the tooltip grows AWAY from that point.
--   BOTTOMRIGHT -> grows up and to the left   (Blizzard default)
--   TOPLEFT     -> grows down and to the right
--   TOP         -> grows down, centered horizontally
--   CENTER      -> grows outward in every direction
local function PlaceTooltip(tooltip)
	if not db or not db.enabled then return end
	tooltip:ClearAllPoints()
	tooltip:SetPoint(db.point, anchor, db.point, 0, 0)
end

-- Every default-anchored tooltip (units, action buttons, world objects...) goes
-- through this Blizzard function, so we wrap it.
local origSetDefaultAnchor = GameTooltip_SetDefaultAnchor
GameTooltip_SetDefaultAnchor = function(tooltip, parent)
	origSetDefaultAnchor(tooltip, parent)
	PlaceTooltip(tooltip)
end

------------------------------------------------------------------------
-- sample tooltip shown while unlocked, so you can see how it will grow
------------------------------------------------------------------------

local function ShowSample()
	GameTooltip_SetDefaultAnchor(GameTooltip, anchor)
	GameTooltip:SetText("TooltipMove", 1, 1, 1)
	GameTooltip:AddLine("Drag the green square to move me.", 1, 0.82, 0)
	GameTooltip:AddLine("Pinned point: " .. db.point, 0.7, 0.7, 0.7)
	GameTooltip:AddLine("Type /ttm lock when you are done.", 0.7, 0.7, 0.7)
	GameTooltip:Show()
end

anchor:SetScript("OnDragStart", function()
	this:StartMoving()
end)

anchor:SetScript("OnDragStop", function()
	this:StopMovingOrSizing()
	db.x = this:GetLeft()
	db.y = this:GetBottom()
	PositionAnchor()
	if not locked then ShowSample() end
end)

anchor:SetScript("OnEnter", function()
	if not locked then ShowSample() end
end)

local function SetLocked(value)
	locked = value
	if locked then
		anchor:EnableMouse(false)
		anchor:SetAlpha(0)
		GameTooltip:Hide()
		Print("tooltip position |cffff5555locked|r.")
	else
		db.enabled = true
		anchor:EnableMouse(true)
		anchor:SetAlpha(1)
		ShowSample()
		Print("tooltip position |cff55ff55unlocked|r. Drag the green square, then type /ttm lock.")
	end
end

------------------------------------------------------------------------
-- /ttm
------------------------------------------------------------------------

local function PrintHelp()
	Print("v1.0.0 - move the default tooltip")
	Print("  |cffffff00/ttm unlock|r - show the handle + sample tooltip, drag to move")
	Print("  |cffffff00/ttm lock|r - lock the position (hides the handle)")
	Print("  |cffffff00/ttm toggle|r - switch between locked / unlocked")
	Print("  |cffffff00/ttm anchor <point>|r - which part of the tooltip is pinned to the handle")
	Print("      (sets grow direction: the tooltip grows away from that point)")
	Print("      points: " .. table.concat(POINTS, ", "))
	Print("  |cffffff00/ttm on|off|r - use my position / use Blizzard's default")
	Print("  |cffffff00/ttm reset|r - restore all defaults")
	Print("  |cffffff00/ttm status|r - show current settings")
end

local function PrintStatus()
	local lockText = "locked"
	if not locked then lockText = "unlocked" end
	local onText = "on"
	if not db.enabled then onText = "off (Blizzard default)" end
	Print("position: " .. lockText .. " | custom position: " .. onText .. " | pinned point: " .. db.point)
end

SLASH_TOOLTIPMOVE1 = "/ttm"
SLASH_TOOLTIPMOVE2 = "/tooltipmove"
SlashCmdList["TOOLTIPMOVE"] = function(msg)
	if not db then return end
	local _, _, cmd, rest = string.find(msg or "", "^%s*(%S*)%s*(.-)%s*$")
	cmd = string.lower(cmd or "")
	rest = string.upper(rest or "")

	if cmd == "lock" then
		SetLocked(true)
	elseif cmd == "unlock" then
		SetLocked(false)
	elseif cmd == "toggle" then
		SetLocked(not locked)
	elseif cmd == "anchor" or cmd == "point" or cmd == "grow" then
		if IsValidPoint(rest) then
			db.point = rest
			Print("pinned point set to " .. rest .. ".")
			if not locked then ShowSample() end
		else
			Print("usage: /ttm anchor <point>")
			Print("points: " .. table.concat(POINTS, ", "))
		end
	elseif cmd == "on" then
		db.enabled = true
		Print("custom tooltip position |cff55ff55on|r.")
	elseif cmd == "off" then
		db.enabled = false
		Print("custom tooltip position |cffff5555off|r (Blizzard default).")
	elseif cmd == "reset" then
		TooltipMoveDB = nil
		InitDB()
		PositionAnchor()
		if not locked then ShowSample() end
		Print("settings reset to defaults.")
	elseif cmd == "status" then
		PrintStatus()
	else
		PrintHelp()
	end
end

------------------------------------------------------------------------
-- load
------------------------------------------------------------------------

local loader = CreateFrame("Frame")
loader:RegisterEvent("VARIABLES_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		InitDB()
		PositionAnchor()
	elseif event == "PLAYER_LOGIN" then
		Print("loaded. Type |cffffff00/ttm|r for options (|cffffff00/ttm unlock|r to move the tooltip).")
	end
end)
