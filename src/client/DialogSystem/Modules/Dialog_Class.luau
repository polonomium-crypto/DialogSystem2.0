--!strict
--[[
    Connected Discord-Github
    #Notes:
        1. Make sure the bubble design are in one folder.
        2. The folder "BubbleDesigns" should only contain 1 folder when in use.
]]

-- [Services]
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

-- [Modules]
local Modules = script.Parent
local Configs = script.Parent.Parent.Config
local DialogModule = require(Modules.Dialog_Module)
local PlayerModule = require(Modules.Player_Module)
local DialogConfig = require(Configs.Dialog_Config)
local AnimationHandler = require(Modules.AnimationHandler)

-- [Types]
export type Dialog = {
    NAME: string,
    MODEL: Model,
    PP: ProximityPrompt,
    VOICE: table,
    BUBBLE_DESIGN: Folder,
    DEFAULT_FONT: string,
    DIALOGS: table,
    STATE: string,
    CAM_OFFSET: CFrame,

    counter:IntValue,
    spawn:thread,
    tracks:{[string]: AnimationTrack},
}
type stateHandler = {
    Enter: ((npc:Dialog) -> ())?,
    Exit: ((npc:Dialog) -> ())?
}
-- [General variables] --------------------------------------------------------------------------
local Dialog:Dialog = {} 
Dialog.__index = Dialog

local lcl = {} -- Local functions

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
local dialogWrapper = bubble.DialogWrapper
local dialogArea = dialogWrapper.DialogArea

-- Tween
local startingTweenInfo = TweenInfo.new(DialogConfig.BUBBLE_MOVE_DUR, Enum.EasingStyle.Cubic)

-- Sound
local DialogSFX = SoundService.DialogSFX
local bubbleAppearSound = DialogSFX.BubbleAppear
local nextSound = DialogSFX.Next

-- Necessary data from data files
local necessities = {
    "NAME",
    "MODEL",
    "VOICE",
    "BUBBLE_DESIGN",
    "DEFAULT_FONT",
    "DIALOGS",
    "CAM_OFFSET",
}

-- Misc variables
local controlDb = true -- Debounce so button press doesn't happene multiple times in a short time.
local OGCamPos:CFrame -- The original position of the camera.
-------------------------------------------------------------------------------------------------

local States: {[string]: stateHandler} = { -- States of NPC in dialog.
    idle = {
        Enter = function(npc: Dialog)
            if npc.tracks then
                AnimationHandler.StopAnim(npc.tracks)
                AnimationHandler.PlayAnim("idle", npc.tracks)
            end
        end
    },
    conversing = {
        Enter = function(npc:Dialog)
            if npc.tracks then
                AnimationHandler.StopAnim(npc.tracks)
                AnimationHandler.PlayAnim("conversing", npc.tracks)
            end
        end
    }
}

function Dialog.new(data:table)
    local self:Dialog = setmetatable({}, Dialog)

    -- Initializing character data
    for _, name in necessities do
        if data[name] then
            self[name] = data[name]
        else
            warn("Creating dialog failed. Missing data: "..name)
            self = nil -- Removing to avoid any data leaks.
            return false
        end
    end

    -- Local Variables
    self.STATE = "idle"
    self.counter = 1
    self.spawn = nil -- Thread

    -- Initializing animations
    if data.ANIMATIONS then
        self.tracks = AnimationHandler.InitAnimations(self.MODEL, data.ANIMATIONS) -- Initializing animation tracks and saving them.
    end

    -- Starting up the state machine.
    local firstState = States[self.STATE]
    if firstState and firstState.Enter then
        firstState.Enter(self)
    end

    -- Initializing ProxPrompt
    if self.MODEL.PrimaryPart then
        self:InitProxPrompt()
    else
        warn("Could not find the primary part for model '", self.MODEL, "'.")
    end

    return self
end

function Dialog:InitProxPrompt()
    local primaryPart = self.MODEL.PrimaryPart
    self.PP = Instance.new("ProximityPrompt")

    -- Initializing the proximity prompt
    self.PP.Parent = primaryPart
    self.PP.UIOffset = DialogConfig.PROX_PROMPT_OFFSET
    self.PP.RequiresLineOfSight = false

    -- Binding ProxPrompts to their dialog events
    self.PP.Triggered:Connect(function () self:startUp() end)
end

-- Starts the dialog, by first initializing, setting the state of the NPC and then manages progression
function Dialog:startUp()
    -- Disabling player movements so they can't go running off into the ether
    humanoid.WalkSpeed = 0
    humanoid.JumpPower = 0
    humanoid.JumpHeight = 0

    self.PP.Enabled = false -- Disabling Proximity Prompt

    -- Disabling players control of cam and position the cam
    cam.CameraType = Enum.CameraType.Scriptable
    OGCamPos = cam.CFrame
    local targetNPC = self.MODEL.PrimaryPart
    local positionCamTweenInfo = TweenInfo.new(DialogConfig.CAM_POSITION_DURATION, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
    local pos = targetNPC.CFrame.LookVector * self.CAM_OFFSET.X + targetNPC.CFrame.RightVector * self.CAM_OFFSET.Z + targetNPC.CFrame.UpVector * self.CAM_OFFSET.Y + targetNPC.Position --Positioning the cam relative to the dialog Point
    local positionCamGoal = {CFrame = CFrame.lookAt(pos, targetNPC.Position)}   -- Making sure the camera is looking at the NPC
    local camMoveTween = TweenService:Create(cam, positionCamTweenInfo, positionCamGoal)

    bubbleAppearSound:Play() -- Play starting sound.
    camMoveTween:Play() -- Play the animation for the cam.

    --Reset Dialog area. (AKA removing all old prints)
    dialogArea:ClearAllChildren()

    -- Initializing GUI properties. (Preparing for the GUI animations)
    bubble.Position = bubble.Position + UDim2.fromScale(0,0.1) -- Initializing the position of the bubble for animation.
    local bubbleAsset = self.BUBBLE_DESIGN:Clone()-- Initializing the look of the dialog bubble.
    bubbleAsset.Parent = bubble.BubbleDesign
    for _, img:ImageLabel in bubbleAsset:GetChildren() do -- Making sure the bubble is visible and making it transparent.
        if img:IsA("ImageLabel") then
            img.Visible = true
            img.ImageTransparency = 1
        elseif img:IsA("Frame") then
            img.Visible = true
            img.BackgroundTransparency = 1
        else
            warn("Hey this is supposed to be a GUI object type only area. >:(")
            warn("Failed to load in bubble design.")
            return
        end
    end

    camMoveTween.Completed:Wait() -- Wait until the cam tweening is over before putting the dialog box up

    -- Reveal Dialog UI with animation
    local startingBubbleGoal = {Position = bubble.Position + UDim2.fromScale(0, -0.1)}
    local startAnim = TweenService:Create(bubble, startingTweenInfo, startingBubbleGoal) -- Tweening the bubble to come in from the buttom.
    startAnim:Play()
    lcl.fadeTransparent(bubbleAsset, DialogConfig.FADE_DUR, Enum.EasingStyle.Cubic, 0) -- Tweening all parts of the asset of the bubble to fade in.
    dialog.Enabled = true
    bubble.Visible = true

    startAnim.Completed:Wait() -- Wait until the animation for it is finish and safely display the texts.

     -- Parsing Dialog and displaying it on the GUI
    local parsedDialog = DialogModule.parseDialog(self.DIALOGS[self.counter])
    self.spawn = coroutine.create(function()
        dialogArea:ClearAllChildren()
        self:TransitionState("conversing") -- Changing state to conversing.
        DialogModule.main(parsedDialog, self.NAME.Name, dialogArea, nil, self)
        self:TransitionState("idle")
    end)
    coroutine.resume(self.spawn)

        -- Binding input
    ContextActionService:BindAction("Next", function(actionName, inputState) self:dialogInput(actionName, inputState) end, true, Enum.UserInputType.MouseButton1)
end

function Dialog:dialogInput(actionName, inputState, _inputObject)
    if inputState == Enum.UserInputState.Begin  and controlDb then
        controlDb = false -- To prevent multiple clicks happening at the same time
        if actionName == "Next" then -- Input for progressing dialog

            -- Function that creates a coroutine for typing and managing affects of the texts so the input function would not get interrupted.
            local function coroutineFunc()
                self.counter += 1 -- Keeps track of the current letter in the dialog to not go over the limit. Also so it points to the right letter within the dialog.

                 -- Check if the dialog is over or not
                if self.counter > #self.DIALOGS then
                    self:dialogFinished() -- If it is over, restore default settings
                    task.wait(0.3)
                    controlDb = true
                    return
                end

                self:TransitionState("conversing") -- Changing states

                local parsedDialog = DialogModule.parseDialog(self.DIALOGS[self.counter]) -- Parsing dialog so the main function knwos what to do
                self.spawn = coroutine.create(function()
                    dialogArea:ClearAllChildren()
                     -- Changing state to conversing when conversation starts.
                    DialogModule.main(parsedDialog, self.NAME, dialogArea, nil, self)
                    self:TransitionState("idle")
                end)
                coroutine.resume(self.spawn)
            end
            
            if self.spawn == nil then -- Seeing if the dialog exists or not
                coroutineFunc()
            elseif coroutine.status(self.spawn) == "dead" then -- Seeing if the dialog is finished doing its thing
                nextSound:Play() -- Play sound affect for going to the next dialog
                if #dialogArea:GetChildren() then -- Doing a fade out to above the screen for transitioning.
                    lcl.transition()
                end
                coroutineFunc()
            else -- If dialog exists and is still playing then skip the dialog
                self:TransitionState("idle")
                DialogModule.skipDialog()
                controlDb = true
                return
            end
        end

        task.wait(DialogConfig.BUTTON_DEBOUNCE_TIME)
        controlDb = true
    end
end

function Dialog:dialogFinished()
    -- Unbinding controls
    ContextActionService:UnbindAction("Next")

    -- No longer in dialog
    self.IN_DIALOG = false

    -- Making the UI disapear
    local OGBubblePos = bubble.Position
    local bubbleAsset:Folder = bubble.BubbleDesign:GetChildren()[1] -- Getting the one and only children in the folder.
    local endingBubbleGoal = {Position = OGBubblePos - UDim2.fromScale(0, 0.1)}
    local endAnim = TweenService:Create(bubble, startingTweenInfo, endingBubbleGoal) -- Tweening the bubble to come in from the buttom.
    endAnim:Play()
    lcl.fadeTransparent(bubbleAsset, DialogConfig.FADE_DUR, Enum.EasingStyle.Cubic, 1) -- Tweening all parts of the asset of the bubble to fade out.

    -- Reposition cam
    PlayerModule.resetCamPosition(OGCamPos, Enum.EasingStyle.Cubic, 1)

    endAnim.Completed:Wait() -- Wait till the animation ends.

    bubbleAsset:Destroy() -- Delete the design in folder "BubbleDesign".
    dialog.Enabled = false
    bubble.Visible = false

    bubble.Position = OGBubblePos -- Resetting bubble position.

    -- Enabling player movements
    PlayerModule.setToDefault()

    -- Enabling player cam control
    PlayerModule.resetCam()

     -- Making the ProxPrompt appears again.
     self.PP.Enabled = true

    -- Managing variables
    self.counter = 1
end

function Dialog:CanTransitionTo(nextState:string):boolean
    if self.STATE == nextState then -- Checking if current state is the same.
        return false
    end
end

function Dialog:TransitionState(nextState:string)
    if self:CanTransitionTo(nextState) then -- Checking if the NPC can change states.
        return
    end

    -- Exiting old state.
    local prevState = self.STATE
    local prevHandler = States[prevState]
    if prevHandler and prevHandler.Exit then
        prevHandler.Exit(self)
    end

    self.STATE = nextState

    -- Entering new state.
    local nextHandler = States[nextState]
    if nextHandler and nextHandler.Enter then
        nextHandler.Enter(self)
    end
end

-- Fades every decendent under GuiObj.
function lcl.fadeTransparent(GuiObj:GuiObject, duration:number, easingStyle:Enum, transparencyLvl:number)
    local tweenInfo = TweenInfo.new(duration, easingStyle)
    for _, v:GuiObject in GuiObj:GetChildren() do
        if v:IsA("ImageLabel") then
            TweenService:Create(v, tweenInfo, {ImageTransparency = transparencyLvl}):Play()
        elseif v:IsA("Frame") then
            TweenService:Create(v, tweenInfo, {BackgroundTransparency = transparencyLvl}):Play()
        end
    end
end

function lcl.transition()
    local ogPos = dialogArea.Position -- Saving original position to reset later
    local tweenInfo = TweenInfo.new(DialogConfig.TRANSITION_DUR, Enum.EasingStyle.Linear)
    local frameGoal = {Position = ogPos + DialogConfig.TRANSITION_OUT_POS}
    local textGoal = {TextTransparency = 1}
    local frameTween = TweenService:Create(dialogArea, tweenInfo, frameGoal) -- Creating this so we know when to stop waiting.

    dialogWrapper.ClipsDescendants = true -- Making sure the effects acts as it should
    frameTween:Play() -- Playing the animation for the frame moving up
    for _, text:TextLabel in dialogArea:GetChildren() do
        TweenService:Create(text, tweenInfo, textGoal):Play() -- Playing the animation for the text fading
    end
    frameTween.Completed:Wait()
    dialogArea.Position = ogPos -- Resetting dialog to its orignial position
    dialogWrapper.ClipsDescendants = false -- Making sure the effects acts as it should
end

return Dialog