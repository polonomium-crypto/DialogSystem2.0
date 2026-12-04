-- [Services]
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

-- [Modules]
local Modules = script.Parent
local DialogModule = require(Modules.Dialog_Module)
local PlayerModule = require(Modules.Player_Module)

-- [Types]
export type NPC = {
    NAME: string,
    MDOEL: Model,
    PP: ProximityPrompt,
    VOICE: table,
    BUBBLE_DESIGN: Folder,
    DEFAULT_FONT: string,
    DIALOGS: table,
    IN_DIALOG: boolean,
    CAM_POSITION_DURATION: number,
    CAM_OFFSET: CFrame,
}

-- [General variables] --------------------------------------------------------------------------
local NPC:NPC = {}  -- NPC being type NPC is weird to look at lol
NPC.__index = NPC

-- Player
local plr = Players.LocalPlayer
local chara = plr.Character or plr.CharacterAdded
local humanoid = chara:FindFirstChild("Humanoid")

-- Cam
local cam = Workspace.CurrentCamera

-- GUI
local playerGui = plr.PlayerGui
local dialog = playerGui:WaitForChild("Dialog")
local bubble = dialog.Bubble
local dialogArea = bubble.DialogArea
-------------------------------------------------------------------------------------------------

function NPC.new(data:table)
    local self:NPC = setmetatable({}, NPC)

    -- First checking for necessities before creating new NPC obj
    if type(data.MODEL:FindFirstChild("DialogPoint")) == "nil" then -- Checking to see if dialogPoint is in the model
        warn("Could not find 'DialogPoint' part in model", data.MODEL)
        return
    end

    if type(data.MODEL.DialogPoint:FindFirstChild("ProximityPrompt")) == "nil" then -- Checking if ProxPrompt is in it.
        warn("Could not find 'ProximityPrompt'", data.MODEL)
        return
    end

    self.NAME = data.NAME
    self.MODEL = data.MODEL
    self.PP = data.MODEL.DialogPoint.ProximityPrompt
    self.VOICE = data.VOICE
    self.BUBBLE_DESIGN = data.BUBBLE_DESIGN
    self.DEFAULT_FONT = data.DEFAULT_FONT
    self.DIALOGS = data.DIALOGS
    self.CAM_POSITION_DURATION = data.CAM_POSITION_DURATION
    self.CAM_OFFSET = data.CAM_OFFSET

    self.IN_DIALOG = false

    -- Binding ProxPrompts to their dialog events
    self.PP.Triggered:Connect(function () self:startUp() end)

    return self
end

-- Starts the dialog, by first initializing, setting the state of the NPC and then manages progression
function NPC:startUp()
    -- Disabling player movements so they can't go running off into the ether
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.JumpHeight = 0

    self.PP.Enabled = false -- Disabling Proximity Prompt
    self.IN_DIALOG = true -- Setting the state of NPC to be in dialog

    -- Disabling players control of cam and position the cam
    cam.CameraType = Enum.CameraType.Scriptable
    local targetNPC = self.MODEL:FindFirstChild("DialogPoint")
    local positionCamTweenInfo = TweenInfo.new(self.CAM_POSITION_DURATION, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
    local pos = targetNPC.CFrame.LookVector * self.CAM_OFFSET.X + targetNPC.CFrame.RightVector * self.CAM_OFFSET.Z + targetNPC.CFrame.UpVector * self.CAM_OFFSET.Y + targetNPC.Position --Positioning the cam relative to the dialog Point
    local positionCamGoal = {CFrame = CFrame.lookAt(pos, targetNPC.Position)}   -- Making sure the camera is looking at the NPC
    local camMoveTween = TweenService:Create(cam, positionCamTweenInfo, positionCamGoal)
    camMoveTween:Play()

    -- Binding input
    ContextActionService:BindAction("Next", dialogInput, true, Enum.UserInputType.MouseButton1)

    --Reset Dialog area. (AKA removing all old prints)
    dialogArea:ClearAllChildren()

    -- Initializing GUI properties. (Preparing for the GUI animations)
    bubble.Position = bubble.Position + UDim2.fromScale(0,0.1) -- Initializing the position of the bubble for animation.
    local bubbleAsset = self.BUBBLE_DESIGN:Clone()-- Initializing the look of the dialog bubble.
    bubbleAsset.Parent = bubble.BubbleDesign
    for _, img:ImageLabel in bubbleAsset:GetChildren() do -- Making sure the bubble is visible.
        if img:IsA("ImageLabel") then
            img.Visible = true
            img.ImageTransparency = 1
        else
            warn("Hey this is supposed to be a GUI object type only area. >:(")
            warn("Failed to load in bubble design.")
            return
        end
    end

    camMoveTween.Completed:Wait() -- Wait until the cam tweening is over before putting the dialog box up

    -- Reveal Dialog UI with animation
    local startingTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Cubic)
    local startingBubbleGoal = {Position = bubble.Position + UDim2.fromScale(0, -0.1)}
    local startingAssetGoal = {ImageTransparency = 0}
    TweenService:Create(bubble, startingTweenInfo, startingBubbleGoal):Play() -- Tweening the bubble to come in from the buttom.
    for _, v:ImageLabel in bubbleAsset:GetChildren() do
        TweenService:Create(v, startingTweenInfo, startingAssetGoal):Play() -- Tweening all parts of the asset of the bubble to fade in.
    end
    dialog.Enabled = true
    bubble.Visible = true

    -- 
    -- local parsedDialog = DialogModule:parseDialog(dialogs[counter])
    -- DialogModule:main(parsedDialog, targetNPC.Name, dialogArea)
end

return NPC