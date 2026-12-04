-- [Services]

-- [Modules]

-- [General variables] ------------------------------------------------------------------------------------
local DialogModule = {}
local lcl = {}
-----------------------------------------------------------------------------------------------------------

-- 
function shared:parseDialog(dialog:string)
    local segments = {}
    local activeTags = {}
    local currentIndex = 1

    while currentIndex < #dialog do
        local tagStart, tagEnd = dialog:find("<[^>]+>",currentIndex) -- Getting index of where the tag begins
        
        if tagStart then
            local subLine = dialog:sub(currentIndex, tagStart-1) -- Doing this so we can get the text before the next tag

            if #subLine > 0 then
                table.insert(segments, {["text"] = subLine, ["format"] = table.clone(activeTags)}) -- Inserting lines before tag into segments
            end

            -- Handling with what to do with text inbetween tags. 
            if dialog:match("^</", tagStart) then
                -- Ending tag
                local tagName = dialog:match("</(%a+)>", tagStart)
                for i = #activeTags, 1, -1 do
                    if activeTags[i]["tagname"] == tagName then
                        table.remove(activeTags, i)
                    end
                end
            else
                -- Starting tag
                local tagName, attribute = dialog:match("<(%a+)=?(.-)>", tagStart) 
                table.insert(activeTags, {["tagname"] = tagName, ["attribute"] = attribute})
            end

            currentIndex = tagEnd + 1
        else
            local subLine = dialog:sub(currentIndex, #dialog)
            table.insert(segments, {["text"] = subLine, ["format"] = {}})
            currentIndex = #dialog
        end
    end
    return segments
end

return DialogModule