local Workspace = game:GetService("Workspace")
local test = {}

function test.init()
    local text = "Hello World!"
    local match = text:match("<[^>]+>")
    print(match)
end

return test