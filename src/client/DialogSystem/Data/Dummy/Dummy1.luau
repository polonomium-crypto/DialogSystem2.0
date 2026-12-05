-- [Services]
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-- [Modules]
local Modules = script.Parent.Parent.Parent


-- [General variables] --------------------------------------------------------------------------
local dialogData = {}
local NPCs = Workspace.NPCs

-- Player
local plr = Players.LocalPlayer

-- GUI
local PlayerGui = plr.PlayerGui
local Dialog = PlayerGui.Dialog
local Templates = Dialog.Templates
local BubbleDesigns = Templates.BubbleDesigns
-------------------------------------------------------------------------------------------------

dialogData = {
    NAME = "Dummy",
    MODEL = NPCs.Dummy.Dummy1,
    VOICE = {"rbxassetid://5342465893"},
    BUBBLE_DESIGN = BubbleDesigns.Default,
    DEFAULT_FONT = Enum.Font.GothamBlack,
    DIALOGS = {
        "<wave>Hey I'm the big Dummy.<newline=2> </newline>nice to meet you.</wave>",
        "<shake>Hope ya enjoy the demo!</shake>"
    },
    CAM_OFFSET = CFrame.new(5,2,5),
    CAM_POSITION_DURATION = 1,
}

return dialogData