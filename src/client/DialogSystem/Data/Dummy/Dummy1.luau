-- [Services]
local Workspace = game:GetService("Workspace")

-- [Modules]
local Modules = script.Parent.Parent.Parent


-- [General variables] --------------------------------------------------------------------------
local dialogData = {}
local NPCs = Workspace.NPCs
-------------------------------------------------------------------------------------------------

dialogData = {
    NAME = "Dummy",
    MODEL = NPCs.Dummy.Dummy1,
    VOICE = {"rbxassetid://5342465893"},
    BUBBLE_DESIGN = {},
    DEFAULT_FONT = Enum.Font.GothamBlack,
    DIALOGS = {
        ["DeadMan1"] = {
            "<wave>Hey I am dead man<newline=2> </newline>nice to meet you.</wave>"
        },
    }
}

return dialogData