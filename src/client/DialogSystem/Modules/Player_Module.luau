--[[
    Module created for easy configuration of player and cam
    properties.
]]

-- [Services]
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-- [Modules]
local Config = script.Parent.Parent.Config
local PlayerConfig = require(Config.Player_Config)

-- [General Variables] -----------------------------------------------------------------
local plrMod = {}

-- Player
local plr = Players.LocalPlayer
local chara = plr.Character or plr.CharacterAdded:Wait()
local humanoid = chara:FindFirstChild("Humanoid")

-- Cam
local cam = Workspace.CurrentCamera
----------------------------------------------------------------------------------------

function plrMod.setToDefault()
    humanoid.WalkSpeed = PlayerConfig.DEFAULT_WALKSPEED
    humanoid.JumpHeight = PlayerConfig.DEFAULT_JUMPHEIGHT
    humanoid.JumpPower = PlayerConfig.DEFAULT_JUMPPOWER
end

function plrMod.resetCam()
    cam.CameraType = Enum.CameraType.Custom
    cam.CameraSubject = humanoid
end

return plrMod