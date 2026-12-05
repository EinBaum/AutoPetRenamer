local function PlainString(value)
	if type(value) ~= "string" or not canaccessvalue(value) or value == "" then
		return nil
	end
	return value
end

local MAX_NAME_LENGTH = 12
-- A pet name cannot repeat a letter three times in a row.
local TRIPLE_LETTER = "([\1-\127\194-\244][\128-\191]*)%1%1"

local function PetName(name, surname)
	local joined = (name .. (surname or "")):gsub("%s+", "")
	if strlenutf8(joined) <= MAX_NAME_LENGTH and not strlower(joined):find(TRIPLE_LETTER) then
		return joined
	end
	local first = name:match("^%s*(%S+)")
	if first and strlenutf8(first) <= MAX_NAME_LENGTH then
		return first
	end
	return nil
end

local function SameName(a, b)
	return a and b and strlower(a) == strlower(b)
end

local function TryRename()
	if not UnitExists("pet") or not UnitExists("target") or not UnitIsPlayer("target") or not UnitIsEnemy("player", "target") then
		return
	end
	-- Forever returns the surname as the second value.
	local name, surname = UnitName("target")
	name = PlainString(name)
	name = name and PetName(name, PlainString(surname))
	local petName = PlainString(UnitName("pet"))
	if not name or SameName(name, petName) then
		return
	end
	C_PetInfo.PetRename(name)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("UNIT_PET")
f:SetScript("OnEvent", function(_, event, unit)
	if event == "UNIT_PET" and unit ~= "player" then
		return
	end
	TryRename()
end)
