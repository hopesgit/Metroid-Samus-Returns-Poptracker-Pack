SRRegion = {}
SRRegion.__index = SRRegion

--- creates a Lua object for the given region. It represents a collection of rooms. This is intended for regions within areas, but you could probably reuse it for areas.
---@param name string The name of the region. Includes the Area as well as what part of the area (such as "Surface West")
---@param area integer The area number of the region. Surface is Area 0.
---@param locations table A table containing the rooms (or subrooms) in the region. Table of SRLocation objects.
---@param combat_etanks integer Expected numner of etanks to be used in combat while traversing the area
function SRRegion.New(name, area, locations, combat_etanks)
    local self  = setmetatable({}, SRRegion)
    self.name = name or self
    self.area = area or 0
    self.locations = locations or {}
    self.combat_etanks = combat_etanks or 0
    self.exits = {}
    self.accessibility_level = AccessibilityLevel.None
    self.can_cross = false
    self:CalculateAccessibility()
    self:CalculateCanCross()
    self:GetExits()
    return self
end

--- (Re)calculates the accessibility level of the region. The calculation gets skipped if the region is already accessible.
function SRRegion:CalculateAccessibility()
    --- skip recalculation if the region is already accessible
    if self.accessibility_level == AccessibilityLevel.Normal then return end
    local highest = 0
    for k,v in ipairs(self.locations) do
        if v.accessibility_level > highest then highest = v.accessibility_level end
    end
    --- reset the level to Normal because this region should always be listed as accessible even if it has been cleared out
    if highest == AccessibilityLevel.Cleared then highest = AccessibilityLevel.Normal end
    self.accessibility_level = highest
end

--- (Re)calculates whether Samus can cross this region. Once it's true, it's true forever.
function SRRegion:CalculateCanCross()
    if self.can_cross then return end
    self.can_cross = CanTakeDamage(self.combat_etanks * 100) and self.accessibility_level > AccessibilityLevel.SequenceBreak
end

--- Gets the exits of the region. Could be via elevators or doors. 
--- May include warps to start or uses of the teleporters later.
function SRRegion:GetExits()
    local exits = {}
    for k,v in pairs(self.locations) do
        for k2, v2 in pairs(v.exits) do
            if not TableContains(self.locations, v2) and type(v2) ~= "function" then table.insert(exits, v2) end
        end
    end
    self.exits = exits
end

--- Runs functions to recalculate things that can change as the player acquires more items.
function SRRegion:Update()
    self:CalculateAccessibility()
    self:CalculateCanCross()
end