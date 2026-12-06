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
    NAME = "Gimbly",
    MODEL = NPCs.Gimbly.Gimbly1,
    VOICE = {"rbxassetid://134699420140804"},
    BUBBLE_DESIGN = BubbleDesigns.Default,
    DEFAULT_FONT = Enum.Font.IndieFlower,
    DIALOGS = {
        "<nl>Meow, I'm the protector of <size=1>this</size> sanctum.",
        "<nl>Fear me"
    },
    CAM_OFFSET = CFrame.new(5,2,-5),
    CAM_POSITION_DURATION = 1,
}

return dialogData