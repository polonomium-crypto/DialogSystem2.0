-- [Services]
local Workspace = game:GetService("Workspace")

-- [General variables] --------------------------------------------------------------------------
local NPCs = Workspace.NPCs
-------------------------------------------------------------------------------------------------
GreenBMan = {
    NAME = "Dummy",

    MODEL = NPCs.GreenBMan.GreenBMan1,

    VOICE = {
        "rbxassetid://5342465893"
    },

    BUBBLE_DESIGN = {},

    DEFAULT_FONT = Enum.Font.GothamBlack,

    DIALOGS = {
        ["DeadMan1"] = {
            "<wave>Hey I am dead man<newline=2> </newline>nice to meet you.</wave>"
        },
    }
}

return GreenBMan