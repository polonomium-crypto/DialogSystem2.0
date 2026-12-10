-- [Services]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

-- [Modules]
local Modules       = script.Parent.Modules
local Config        = script.Parent.Config
local DataFolder    = script.Parent.Data
local DialogConfig  = require(Config.Dialog_Config)
local DialogClass      = require(Modules.Dialog_Class)

-- [General variables] ------------------------------------------------------------------------------------
local DialogHandler = {}
local lcl = {}

-- Sound
local DialogSFXFolder = SoundService.DialogSFX
local nextSound = DialogSFXFolder.Next
local bubbleAppearSound = DialogSFXFolder.BubbleAppear
local bubbleDisapperSound = DialogSFXFolder.BubbleDisappear

-- Misc
local DEBUG = true
-----------------------------------------------------------------------------------------------------------

function DialogHandler.init():nil
    -- Initialize sound affects.
    nextSound.SoundId           = DialogConfig.NEXT_SOUND_SFX
    bubbleAppearSound.SoundId   = DialogConfig.BUBBLE_APPEAR_SFX
    bubbleDisapperSound.SoundId = DialogConfig.BUBBLE_DISAPPEAR_SFX

    nextSound.Volume            = DialogConfig.NEXT_SOUND_VOL
    bubbleAppearSound.Volume    = DialogConfig.BUBBLE_APPEAR_VOL
    bubbleDisapperSound.Volume  = DialogConfig.BUBBLE_DISAPPEAR_VOL

    -- Initializes proximity prompts for all dialog
    for _, modFile:ModuleScript in ipairs(DataFolder:GetDescendants()) do
        if modFile:IsA("ModuleScript") then -- Making sure the file we are iterating is a module script
            local modData
            local success, errorMessage = pcall(function()  -- Requiring mod file, pcalling just in case file is empty
                modData = require(modFile)
            end)

            if success then
                local newNPC = DialogClass.new(modData)

                if DEBUG then
                    if newNPC then
                        print("Successfully loaded: "..modFile.Name)
                    else
                        warn("Unsuccessful at loading: "..modFile.Name)
                    end
                end
            else
                print(errorMessage)
            end
        end
    end
end

return DialogHandler