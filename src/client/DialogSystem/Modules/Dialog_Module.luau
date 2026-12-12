-- [Services]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

-- [Modules]
local Modules = script.Parent
local DialogEffectsModule = require(Modules.DialogEffects)

-- [General variables] ------------------------------------------------------------------------------------
local DialogModule = {}
local lcl = {}

-- Player
local plr = Players.LocalPlayer
local PlayerGui = plr.PlayerGui

-- GUI
local DialogGui = PlayerGui:WaitForChild("Dialog")
local Templates = DialogGui.Templates
local template = Templates.DialogTemplate

-- Sound
local voiceObj = SoundService.DialogSFX.NPCVoice

-- Misc
local skipDialog = false
local currentLine = 1

-- Configs (Move this to the config file)
local TEXT_INITIAL_HORIZONTAL_POS = 0
local TEXT_INITIAL_VERTICAL_SCALE = 0.1665
local DEFAULT_TEXT_SCALE = 0.4          -- Make sure to change this in "DialogEffects" aswell.
local DEFAULT_TEXT_SPEED = 0.03         -- The delta time for how fast text is typed. In reality the total delta is this added by MODEL_UP_DUR.
local SPACE_SCALE = 26                  -- Higher the number the smaller the distance of "space" is.
local MODEL_UP_DUR = 0.02               -- This is the time to wait for the NPC to bop up

local VOID_TAGS = {
	nl = true,
    pause = true,
}
-----------------------------------------------------------------------------------------------------------

-- Getting the effects applied to the text.
function DialogModule.parseDialog(dialog: string)
	local segments = {}
	local activeTags = {}
	local currentIndex = 1

	while currentIndex <= #dialog do
		local tagStart, tagEnd = dialog:find("<[^>]+>", currentIndex) -- Getting the index of the starting and ending of the tag

		if tagStart then -- If there is any tag to begin with.
			local subLine = dialog:sub(currentIndex, tagStart - 1) -- Getting the text that was before the first tag.

			if #subLine > 0 then -- If there are text before the first tag, insert it into the text list.
				table.insert(segments, {
					["text"] = subLine,
					["format"] = table.clone(activeTags),
				})
			end
            print(subLine)

            -- local tagName, attribute = dialog:match("<(%a+)=?(.-)>", tagStart) -- Extracting data from the tag.
            -- table.insert(activeTags, { -- Inserting it into list for management.
            --     ["tagname"] = tagName,
            --     ["attribute"] = attribute
            -- })

			if dialog:match("^</", tagStart) then -- Removing the effect of the tag when closing tag comes.
				local tagName = dialog:match("</(%a+)>", tagStart) -- Getting the tag name of the closing tag.
				for i = #activeTags, 1, -1 do
					if activeTags[i]["tagname"] == tagName then
						table.remove(activeTags, i)
					end
				end
			else
				-- Starting or void/self-closing tag
				local tagName, attribute = dialog:match("<(%a+)=?(.-)/?>$", tagStart)
				if not tagName then
					tagName, attribute = dialog:match("<(%a+)=?(.-)>", tagStart)
				end
                print(tagName, attribute)
				local isSelfClosing = dialog:sub(tagEnd - 1, tagEnd - 1) == "/"
				if VOID_TAGS[tagName] or isSelfClosing then -- non closing tags format.
					table.insert(segments, {
						["text"] = "",
						["format"] = {
							["tagname"] = tagName,
							["attribute"] = attribute,
						},
					})
				else
					table.insert(activeTags, {
						["tagname"] = tagName,
						["attribute"] = attribute,
					})
				end
			end

			currentIndex = tagEnd + 1
		else
			local subLine = dialog:sub(currentIndex, #dialog) -- Getting rest of the remaining text and saving them into the table, if it exists.
			if #subLine > 0 then
				table.insert(segments, {
					["text"] = subLine,
					["format"] = table.clone(activeTags),
				})
			end
			break
		end
	end

	return segments
end

function DialogModule.main(parseDialog:table, targetNPCName:string?, medium:Frame, noModel:boolean?, data:table)
    local format:table -- format: [tagName], [attribute]
    local text:string -- text
    local currentVerticlePos = 0
    local currentHorizontalPos = 0
    local mediumSize = medium.AbsoluteSize

    -- retrieving format and text applying affects and positioning texts
    for _, v in parseDialog do
        if v["format"] then
            format = v["format"]

            -- Sorting the priority of the format. This so the effects are given to the texts without any problems.
            table.sort(format, function(a, b)
                local priorityA = DialogEffectsModule.priorities[a.tagname] or 999
                local priorityB = DialogEffectsModule.priorities[b.tagname] or 999
                return priorityA < priorityB
            end)
        end

        -- Creating newline
        if format["tagname"] == "nl" then
            hasChangedLine = true
            currentHorizontalPos = 0
            currentLine += 1
            currentVerticlePos = 0.333 * (currentLine - 1) -- Attribute is the line its on. 0.333 is the scale its separated in.
            continue
        end

        if format["tagname"] == "pause" then
            task.wait(tonumber(format["attribute"]))
            continue
        end

        text = v["text"]

        for _,letter:string in text:split("") do
            -- Create text
            local uiLetter = DialogModule.createText(letter, medium) -- Creating a new letter from the template.

            ----------------------------------------------------------------------------------------------------------------
            -- This section has to be done in this order, otherwise the code will not work. (There is definately a better way of doing this)
            -- Change text font
            local hasDoneFont = false
            if format[2] then
                if format[2].tagname == "font" then
                    DialogEffectsModule.font(uiLetter, format[2].attribute)
                    hasDoneFont = true
                end
            end
            if not hasDoneFont then
                uiLetter.Font = data.DEFAULT_FONT -- Giving the default fonts to the text
            end

             -- Positioning texts
            uiLetter.Position = UDim2.fromOffset(currentHorizontalPos + TEXT_INITIAL_HORIZONTAL_POS, 0)
            uiLetter.Position = uiLetter.Position + UDim2.fromScale(0, currentVerticlePos + TEXT_INITIAL_VERTICAL_SCALE)

            -- Setting the size and position first
            local sizeScale = nil
            for i = 1,2 do
                if not format[i] then
                    break
                end
                if format[i].tagname == "size" then
                    sizeScale = format[1].attribute
                elseif format[i].tagname == "scaleSize" then
                    sizeScale = format[1].attribute
                    DialogEffectsModule.scaleSize(uiLetter, sizeScale, mediumSize)
                end
            end
            DialogEffectsModule.size(uiLetter, sizeScale, mediumSize) -- This cannot be inside the loop above because otherwise the default value would not be set.

            -- If it is a space then make sure there is space inbetween
            if uiLetter.Text == " " then
                currentHorizontalPos += mediumSize.X * (sizeScale or DEFAULT_TEXT_SCALE) / SPACE_SCALE
            else
                currentHorizontalPos += uiLetter.TextBounds.X -- Making sure the spacing between texts are appropriate
            end
            ----------------------------------------------------------------------------------------------------------------

            -- Getting affect data and applying them.
            for _, v2 in format do
                local tagName = v2["tagname"]
                local attribute = v2["attribute"]

                -- Skipping newline so because it is handled in positionManager
                if tagName == "size" or tagName == "font" or tagName == "scaleSize" then
                    continue
                end

                local success, output
                if DialogEffectsModule[tagName] then
                    success, output = pcall(DialogEffectsModule[tagName], uiLetter, attribute)
                    if not success then
                        warn("Error applying effect '" .. tagName .. "': " .. output)
                    end
                end

                if output then
                    textPauseDur = output -- Gets the pause duration and applies it.
                end
            end

            if not(letter == " " or letter == ".") and not skipDialog and not noModel then
                -- Retrieve sound and plays sound
                task.spawn(function()
                    DialogModule.playSound(data)
                end)
            end

            if skipDialog and not noModel then
                --Empty for no delay/
            else
                task.wait(DEFAULT_TEXT_SPEED)
            end 

            -- Resting variables
            textPauseDur = nil
        end
        hasChangedLine = false -- newline is now able to move to a newline
    end

    -- Reseting text to its original position because input has been recieved
    currentHorizontalPos = 0
    currentVerticlePos = 0
    hasChangedLine = false
    skipDialog = false
    currentLine = 1
end

function DialogModule.createText(letter:string, medium)
     -- Creating letter
    local uiLetter:TextLabel = template:Clone()
    uiLetter.Parent = medium
    uiLetter.Name = letter
    uiLetter.Text = letter
    uiLetter.Visible = true
    return uiLetter
end

function DialogModule.skipDialog()
    skipDialog = true
end

function DialogModule.playSound(data:table)
    local voiceSound = data.VOICE
    local pickedSound = voiceSound[math.random(1, #voiceSound)]

    if pickedSound then
        voiceObj.SoundId = pickedSound
        voiceObj:Play()
    else
        warn("There are no specified sounds to play.")
    end
end

return DialogModule