
-- Action throttling globals
local lastActionTime = 0  -- Stores the time of the last action
local minActionTimeDelta = 200  -- Minimum milliseconds between actions

-- Debug mode : if true does not perform any action --
local debug = false

-- Smart button / G Selector --
local smartButton = 6  -- The button affected to G Selector in Logitech control panel (default 6 = "snipe" thubm button)

local smartButtonDeltaMin = 100  -- Minimum click time before registering a movement
local smartButtonDelta = 350  -- Time to register a long click
local smartButtonDistanceMin = 1000  -- Minimum distance to register a movement
local smartButtonDistanceMax = 20000  -- Maximum distance for a movement
local smartButtonMonitorRatio = 16/9  -- Monitor ratio

-- Eye tracking --
local eyeButton = 7
local eyeButtonDelta = 200
local eyeButtonDeltaLong = 500

-- G5 single Backspace with debounce --
local g5Button = 5
local g5MinGap = 125   -- ms; presses closer than this are ignored
local g5LastPress = -10000

local function getDirection(dx, dy)
	-- Helper function to determine direction from deltas
    local absDx = math.abs(dx)
    local absDy = math.abs(dy)
    
    if absDx > absDy * 2 then
	return dx > 0 and "RIGHT" or "LEFT"
    elseif absDy > absDx * 2 then
	return dy > 0 and "DOWN" or "UP"
    else
	-- Diagonal
	if dx > 0 and dy > 0 then return "DOWN_RIGHT"
	elseif dx > 0 and dy < 0 then return "UP_RIGHT"
	elseif dx < 0 and dy > 0 then return "DOWN_LEFT"
	else return "UP_LEFT" end
    end
end

function OnEvent(event, arg)
	-- Smart G Selector --
	--
	-- Handle gestures, short click, and long click actions with the G Selector button.
	-- Keep G Selector initial functionality.
	--
	-- Configure the smartButton variable to your assigned G Selector button, by default 6 is the "snipe" button.
	-- Set smartButton8Way to true to enable 8-way gestures with narrower directions, by default handle 4-way gestures.
	-- Create macros and alter the Left/Right/Up/Down/... PlayMacro("MacroName") sections of the code.
	-- Or write directly PressKey()/ReleaseKey() actions.

	if arg == g5Button then
		if event == "MOUSE_BUTTON_PRESSED" then
			local now = GetRunningTime()
			if now - g5LastPress >= g5MinGap then
				PressKey("backspace")
				Sleep(20)
				ReleaseKey("backspace")
			else
				OutputLogMessage("G5 ignored (".. (now - g5LastPress) .."ms after previous)\n")
			end
			g5LastPress = now
		end
		return
	end

	if arg == smartButton then
		if event == "MOUSE_BUTTON_PRESSED" then
			GSelectorActive = true

			smartButtonStart = GetRunningTime()
			smartButtonDuration = nil
			smx1, smy1 = GetMousePosition()

			--OutputLogMessage("Mouse at: "..smx1..", "..smy1.."\n");
	
		elseif event == "MOUSE_BUTTON_RELEASED" then
			-- Check if enough time has passed since last action
			currentTime = GetRunningTime()
			timeSinceLastAction = currentTime - lastActionTime
			
			if timeSinceLastAction < minActionTimeDelta then
				OutputLogMessage("Action throttled: Last action too recent (".. timeSinceLastAction .."ms < ".. minActionTimeDelta .."ms)\n")
				return
			end

			smartButtonDuration = GetRunningTime() - smartButtonStart
			smx2, smy2 = GetMousePosition()
			smxDelta = math.floor((smx2 - smx1) * smartButtonMonitorRatio)  -- Normalize delta X for 16:9 monitor
			smyDelta = smy2 - smy1
			smDistance = math.floor(math.sqrt(smxDelta^2 + smyDelta^2))
			
			-- Get direction instead of angle
			direction = getDirection(smxDelta, smyDelta)

			local actionPerformed = false

			if debug then
				OutputLogMessage("Mouse moved by: "..smxDelta..", "..smyDelta..". ");
				OutputLogMessage("Direction: ".. direction ..", distance: "..smDistance..".\n")
			end

			if GSelectorAction then
				-- Do nothing: G Selector action already performed
				OutputLogMessage("Cancel action: G Selector action already performed \n")

			elseif smDistance > smartButtonDistanceMax then
				-- Do nothing: moved too far
				OutputLogMessage("Cancel action: Moved too far (".. smDistance .." > ".. smartButtonDistanceMax ..")\n")

			elseif smartButtonDuration < smartButtonDeltaMin or smDistance < smartButtonDistanceMin then
				-- Simple click
				if smartButtonDuration < smartButtonDeltaMin then
					OutputLogMessage("Short click (".. smartButtonDuration /1000 .."s < ".. smartButtonDeltaMin/1000 .."s) \n")
				elseif smDistance < smartButtonDistanceMin then
					OutputLogMessage("No movement (".. smDistance .." < ".. smartButtonDistanceMin ..")\n")
				end

				if smartButtonDuration < smartButtonDelta then
					-- Short click
					OutputLogMessage("Perform smart button short action \n")
					if not debug then
						PlayMacro("Play/pause")
						actionPerformed = true
					end
				else
					-- Long click
					OutputLogMessage("Perform smart button long action \n")
					if not debug then
						PlayMacro("Next track")
						actionPerformed = true
					end
				end

			elseif direction == "LEFT" then
				-- Left
				OutputLogMessage("Left \n")
				if not debug then
					PlayMacro("Send to previous monitor")
					actionPerformed = true
				end

			elseif direction == "RIGHT" then
				-- Right
				OutputLogMessage("Right \n")
				if not debug then
					PlayMacro("Send to next monitor")
					actionPerformed = true
				end

			elseif direction == "UP" then
				-- Up
				OutputLogMessage("Up \n")
				if not debug then
					PressKey("escape")
					ReleaseKey("escape")
					actionPerformed = true
				end

			elseif direction == "DOWN" then
				-- Down
				OutputLogMessage("Down \n")
				if not debug then
					PlayMacro("Minimize window")
					actionPerformed = true
				end

			elseif direction == "UP_LEFT" then
				-- Up Left
				OutputLogMessage("Up Left \n")
				if not debug then
					--PlayMacro("")
					-- actionPerformed = true
				end
			
			elseif direction == "UP_RIGHT" then
				-- Up Right
				OutputLogMessage("Up Right \n")
				if not debug then
					--PlayMacro("")
					-- actionPerformed = true
				end

			elseif direction == "DOWN_LEFT" then
				-- Down Left
				OutputLogMessage("Down Left \n")
				if not debug then
					--PlayMacro("")
					-- actionPerformed = true
				end

			elseif direction == "DOWN_RIGHT" then
				-- Down Right
				OutputLogMessage("Down Right \n")
				if not debug then
					--PlayMacro("")
					-- actionPerformed = true
				end

			end

			-- Update lastActionTime if an action was performed
			if actionPerformed then
				lastActionTime = GetRunningTime()
			end

			GSelectorActive = false
			GSelectorAction = false
		end

		return
	end

	if arg == eyeButton then
	  		if event == "MOUSE_BUTTON_PRESSED" then
			eyeButtonStart = GetRunningTime()
			eyeButtonDuration = nil

			PlayMacro("Eye press")

		elseif event == "MOUSE_BUTTON_RELEASED" then
			eyeButtonDuration = GetRunningTime() - eyeButtonStart

			if debug then
				OutputLogMessage("Click duration ".. eyeButtonDuration /1000 .."s\n")
			end

			PlayMacro("Eye release")

			if eyeButtonDuration < eyeButtonDelta then
				OutputLogMessage("Perform eye button short action \n")
			elseif eyeButtonDuration >= eyeButtonDeltaLong then
				PressAndReleaseMouseButton(1) -- single left click
				OutputLogMessage("Perform eye button long action \n")
			else
				PressAndReleaseMouseButton(1) -- single left click
				OutputLogMessage("Perform eye button normal action \n")
			end
		end

		return
	end

	-- Capture other events --
	OutputLogMessage("Event: "..event.." Arg: "..arg.."\n");
	if GSelectorActive and (event == "MOUSE_BUTTON_PRESSED" or event == "MOUSE_BUTTON_RELEASED" ) then
		GSelectorAction = true
	end
end