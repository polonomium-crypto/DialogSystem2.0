-- [Services]

-- [Modules]

-- [General variables] --------------------------------------------------------------------------
local NPC = {}
NPC.__index = NPC
-------------------------------------------------------------------------------------------------

function NPC.new(data:table)
    local self = setmetatable({}, NPC)

    self.NAME = data.NAME
    self.MODEL = data.MODEL
    self.VOICE = data.VOICE
    self.BUBBLE_DESIGN = data.BUBBLE_DESIGN
    self.DEFAULT_FONT = data.DEFAULT_FONT
    self.DIALOGS = data.DIALOGS

    return self
end

return NPC