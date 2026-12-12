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
        "Hope ya <clr=#EA3433>enjoy</clr> the <shake>demo!</shake>"
    },
    CAM_OFFSET = CFrame.new(5,3,5),
    ANIMATIONS = {
        idle = "rbxassetid://123006257869365",
        conversing = "rbxassetid://108377493186003",
    }
}
return dialogData