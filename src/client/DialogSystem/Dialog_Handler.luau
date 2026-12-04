-- [Services]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

-- [Modules]
local Modules       = script.Parent.Modules
local Config        = script.Parent.Config
local DataFolder    = script.Parent.Data
local DialogConfig  = require(Config.Dialog_Config)
local NPCClass      = require(Modules.NPC_Class)

-- [General variables] ------------------------------------------------------------------------------------
local DialogHandler = {}
local lcl = {}

-- Player
local plr = Players.LocalPlayer

-- NPC
local NPCs = Workspace.NPCs

-- GUI
local playerGui = plr.PlayerGui
local dialog = playerGui:WaitForChild("Dialog")
local bubble = dialog.Bubble
local dialogArea = bubble.DialogArea

-- Sound
local DialogSFXFolder = SoundService.DialogSFX
local nextSound = DialogSFXFolder.Next
local bubbleAppearSound = DialogSFXFolder.BubbleAppear
local bubbleDisapperSound = DialogSFXFolder.BubbleDisappear
-----------------------------------------------------------------------------------------------------------

function DialogHandler.init():nil
    -- Initialize sound affects.
    nextSound.SoundId           = DialogConfig.NEXT_SOUND_SFX
    bubbleAppearSound.SoundId   = DialogConfig.BUBBLE_APPEAR_SFX
    bubbleDisapperSound.SoundId = DialogConfig.BUBBLE_DISAPPEAR_SFX

    nextSound.Volume            = DialogConfig.NEXT_SOUND_VOL
    bubbleAppearSound.Volume    = DialogConfig.BUBBLE_APPEAR_VOL
    bubbleDisapperSound.Volume  = DialogConfig.BUBBLE_DISAPPEAR_VOL

    -- lcl:_initProxPrompts()   -- Initializes proximity prompts for all dialog
    for _, modFile:ModuleScript in ipairs(DataFolder:GetDescendants()) do
        if modFile:IsA("ModuleScript") then -- Making sure the file we are iterating is a module script
            local modData
            local success, errorMessage = pcall(function()  -- Requiring mod file, pcalling just in case file is empty
                modData = require(modFile)
            end)

            local newNPC = NPCClass.new(modData)
            print(newNPC)
        end
    end
end

-- function lcl:_initProxPrompts():nil
--     for _, modFile:ModuleScript in ipairs(DataFolder:GetDescendants()) do   -- Require all module dialog data from Dialog_Data to set up ProxPrompts
--         if modFile:IsA("ModuleScript") then -- Making sure the file we are iterating is a module script
--             local mod
--             local success, errorMessage = pcall(function()  -- Requiring mod file, pcalling just in case file is empty
--                 mod = require(modFile)
--             end)

--             if not success then -- Print a error message and continue the requiring the modules
--                 warn(errorMessage)
--                 warn("This file is contained in Dialog_Data.")
--                 continue
--             end

--             if type(mod.MODEL) == "nil" then    -- Check if model exists
--                 continue
--             end

--             local pp:ProximityPrompt = mod.MODEL:FindFirstChild("ProximityPrompt")
--             if type(pp) == "nil" then   -- Check if proximity prompt exists
--                 continue
--             end

--             pp.Triggered:Connect()
--         end
--     end
-- end

return DialogHandler