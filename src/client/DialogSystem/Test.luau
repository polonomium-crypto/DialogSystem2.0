-- local Workspace = game:GetService("Workspace")
-- local test = {}

-- function test.init()
--     local dummy = Workspace.Dummy
--     local animator:Animator = dummy.Humanoid:WaitForChild("Animator")
--     local listOfTracks:{[string]:AnimationTrack} = {}

--     for _, animation:Animation in ipairs(animator:GetChildren()) do
--         listOfTracks[animation.Name] = animator:LoadAnimation(animation)
--     end
    
--     print(listOfTracks)
--     listOfTracks["TestAnim"]:Play()
--     task.wait(3)
--     -- listOfTracks["TestAnim"]:Stop()
--     listOfTracks["TestAnim2"]:Play()
--     print(animator:GetPlayingAnimationTracks())
-- end

-- return test