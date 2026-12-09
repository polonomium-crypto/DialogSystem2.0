-- [General variables] ------------------------------------------------------------------------------------
local DialogConfig = {}
-----------------------------------------------------------------------------------------------------------
DialogConfig = {
    -- Cam
    -- CAM_OFFSET = {X = 8, Y = 0, Z = -5} -- CFrame.new(-5,8,-5)
    CAM_POSITION_DURATION = 0.6,

    -- Player
    TRANSPARENCY_VAL = 0.8, -- Transparency value of player when in dialog

    -- Misc
    MIN_DIST = 10, -- The minimum distance between the player and the NPC in studs
    BUTTON_DEBOUNCE_TIME = 0.1,

    -- Sound affects
    BUBBLE_APPEAR_SFX = "rbxassetid://18202483174", -- 3034338716 325574531 18202483174
    NEXT_SOUND_SFX = "rbxassetid://5213483997", --8920918251 87437544236708 1259155076 325574531 5213483997
    BUBBLE_DISAPPEAR_SFX = "rbxassetid://8968249849",

    -- Sound Volume
    BUBBLE_APPEAR_VOL = 0.5,
    NEXT_SOUND_VOL = 0.1,
    BUBBLE_DISAPPEAR_VOL = 0.5,

    -- Proximity Prompt configs
    PROX_PROMPT_OFFSET = Vector2.new(0,100), -- The position of the proximity prompt where it would be located relative to the position of the primary part of the model.

    -- UI config
    TRANSITION_DUR = 0.2, -- The duration of the transition for dialog going to the next dialog.
    TRANSITION_OUT_POS = UDim2.fromScale(0, -0.5), -- Transitioning position.
    FADE_DUR = 1, -- The duration for the bubble to fade in and out
    BUBBLE_MOVE_DUR = 1,
}

return DialogConfig