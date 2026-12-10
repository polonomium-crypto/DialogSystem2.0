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
        "Hey I'm the <wave>big Dummy</wave>.<nl>Nice to meet you.",
        "Hope ya enjoy the <shake>demo!</shake>"
    },
    CAM_OFFSET = CFrame.new(5,3,5),
    ANIMATIONS = {
        idle = "rbxassetid://106425236656918",
        conversing = "rbxassetid://129017247456620",
    }
}

return dialogData