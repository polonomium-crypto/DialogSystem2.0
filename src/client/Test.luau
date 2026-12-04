local Workspace = game:GetService("Workspace")
local test = {}

function test.init()
    local center = Instance.new("Part")
    center.Parent = Workspace
    center.Size = Vector3.new(1,1,1)
    center.Color = Color3.fromRGB(255,0,0)
    center.Anchored = true
    center.CFrame = CFrame.new(0,10,10)

     local obj = Instance.new("Part")
    obj.Parent = Workspace
    obj.Size = Vector3.new(1,1,1)
    obj.Color = Color3.fromRGB(0, 255, 60)
    obj.Anchored = true
    obj.CFrame = obj.CFrame:ToObjectSpace(CFrame.new(0,0,0))
    print("INFEINFIF")
end

return test