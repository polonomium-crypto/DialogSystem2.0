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
    NAME = "GreenBMan",
    MODEL = NPCs.GreenBMan.GreenBMan1,
    VOICE = {"rbxassetid://927635695", "rbxassetid://761473114"},
    BUBBLE_DESIGN = BubbleDesigns.Default,
    DEFAULT_FONT = Enum.Font.PatrickHand,
    DIALOGS = {
        "Sup G, I'm the greencube.",
        "huh?",
        "What do I do?<pause=1> I just <wave>chill</wave> bruh.",
        "I'm kidding. <nl>I explain aswell!",
        "This is a dialog system where u can customize <nl>How ur text looks!",
        "It's very simple and similar to the HTML <nl>programming language!",
        "You can make the text <shake>shake!</shake><pause=0.5>, <wave>wobble</wave><pause=0.5>, <nl><clr=red>change color</clr><pause=0.5>, and soo much more!",
        "Hope you now understand what this system is capable of."
    },
    CAM_OFFSET = CFrame.new(5,2,5),
    CAM_POSITION_DURATION = 1,
}

return dialogData