# logitech-scripts
LUA scripts for Logitech G series

Written for the G502 Hero, but should work with all Logitech G series. The scripts can be customized to launch any of your local macros.

## How to find a button value

Launch a default empty script and watch the result of the `OutputLogMessage("Event: "..event.." Arg: "..arg.."\n")` action.  
`arg` is the value that should be assigned to the button variables when configuring the code.

## Smart G Selector

Handle gestures, short click, and long click actions with the G Selector button.  
Keep G Selector initial functionality.
	
Configure the smartButton variable to your assigned G Selector button, by default 6 is the "snipe" button.  
Set `smartButton8Way` to `true` to enable 8-way gestures with narrower directions, by default handle 4-way gestures.  
Create macros and alter the Left/Right/Up/Down/... `PlayMacro("MacroName")` sections of the code.  
Or write directly `PressKey()` and `ReleaseKey()` actions.

The script also handles an "eye" button (`eyeButton`, by default 7): it plays the "Eye press" and "Eye release" macros, followed by a single left click on release unless the press was short.

### Smart G Selector + Backspace

Same script, plus a debounced single Backspace on the `g5Button` (by default 5, the G5 thumb button). Unassign that button in the profile so it does not also send its own action.

Each press sends one short Backspace (20 ms), so a long press never triggers the Windows key repeat. Presses closer than `g5MinGap` (default 125 ms) to the previous one are ignored, to filter the switch bounce of a worn button: measured bounces were 40–100 ms apart, deliberate fast clicks 175 ms and up. Ignored presses are logged in the script console.


## Media button

Short click "Play/pause" and long click "Next Track" actions.

Configure the mediaButton variable to an unassigned button, by default 7 is index lower button.  
Requires the creation of two macros "Play/pause" and "Next track" to launch system media actions.