-- [General Variables] ------------------------------------------------------------------------------
local AnimHandler = {}
-----------------------------------------------------------------------------------------------------

function AnimHandler.InitAnimations(model:Model, anims:table)
    -- -- Making sure the animator is inside the humanoid of the model
    -- if not dialogData.MODEL:FindFirstChild("Humanoid") then -- Making sure humanoid is inside the model to animate.
    --     warn(dialogData.MODEL.Name .." does not have a humanoid to animate with.")
    --     return
    -- end

    -- Humanoid

    -- Non-Humanoid

    local animator:Animator
    if not model.Humanoid:FindFirstChild("Animator") then -- Checking if there is an animator in the humanoid, if not create one.
        animator = Instance.new("Animator")
        animator.Parent = model.Humanoid -- Parenting the animator to the models humanoid
    else -- Animator already exists.
        animator = model.Humanoid.Animator
    end

    local listOfTracks:{AnimationTrack} = {} -- Creating a list that would save all the tracks needed
    for name, code in anims do -- Creating new animation obj and giving them proper IDs and saving them into self.
        local animObj = Instance.new("Animation") -- Creating a new animation obj
        animObj.Parent = animator
        animObj.AnimationId = code
        animObj.Name = name

        local track = animator:LoadAnimation(animObj) -- Creating a track of the animation
        listOfTracks[name] = track -- Inserting the newly created track into the list of tracks
    end

    return listOfTracks
end

-- Stops any playing animations in the list of tracks.
function AnimHandler.StopAnim(listOfTracks:{[string]:AnimationTrack})
    for _, track:AnimationTrack in listOfTracks do -- Iterates through all the tracks
        if track.IsPlaying then -- If the track is playing, it is forced to stop.
            track:Stop()
        end
    end
end

function AnimHandler.PlayAnim(trackName:string, listOfTracks:{[string]:AnimationTrack})
    listOfTracks[trackName]:Play()
end

return AnimHandler