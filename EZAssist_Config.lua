----------------------------------------------------------------
-- EZAssistConfig
-- Settings: range, clear-on-hostile, friendly lock, notify.
----------------------------------------------------------------

EZAssistConfig = {}

local c_WIN = "EZAssistConfig"
local c_CONTENTS = "EZAssistConfigContentsScrollChildSettings"

local function ClampRange(n)
    n = tonumber(n) or ((EZAssist and EZAssist.DEFAULT_RANGE) or 65)
    if n < 1 then
        n = 1
    elseif n > 500 then
        n = 500
    end
    return math.floor(n + 0.5)
end

local function EnsureSettings()
    if type(EZAssist.EnsureSettings) == "function" then
        return EZAssist.EnsureSettings()
    end
    EZAssist.Settings = EZAssist.Settings or {}
    return EZAssist.Settings
end

-- Lua string, or nil. Nil, "", and L"" never reach WStringToString.
-- The client logs Invalid Parameters for those calls even when the result is "".
local function WStringToNarrow(value)
    if value == nil or value == "" or value == L"" then
        return nil
    end
    local kind = type(value)
    if kind == "string" then
        return value
    end
    if kind ~= "wstring" or type(WStringToString) ~= "function" then
        local s = tostring(value)
        if s == nil or s == "" then
            return nil
        end
        return s
    end
    local ok, text = pcall(WStringToString, value)
    if ok and type(text) == "string" and text ~= "" then
        return text
    end
    return nil
end

function EZAssistConfig.Initialize()
    local c = c_CONTENTS
    local VERSION = (EZAssist and EZAssist.VERSION) or "1.0.3"
    LabelSetText(c_WIN .. "TitleBarText", L"EZAssist v" .. towstring(VERSION))
    LabelSetText(c .. "Title", L"EZAssist")
    LabelSetText(c .. "EnabledLabel", L"Enable EZAssist")
    LabelSetText(
        c .. "Info",
        L"- Creates a hotbar macro <icon23166> for /assist.\n\n"
            .. L"- Select a friendly player and click the macro to set that player as your target assist.\n\n"
            .. L"- Clicking the macro then assists that player (party, warband, or scenario only - the client ignores /assist otherwise).\n\n"
            .. L"- Select yourself and click the macro to clear a selected assist player and revert to auto selection.\n\n"
            .. L"- With no selected player as assist the macro automatically selects the top damage player in the Warband, Party or Scenario within range based on Kill Damage, Deathblows or Total Damage."
    )
    LabelSetText(c .. "RangeLabel", L"Auto assist selection range (ft)")
    LabelSetText(c .. "ClearHostileLabel", L"Clear assist macro on hostile player")
    LabelSetText(c .. "FriendlyLockLabel", L"Lock assist on the selected ally")
    LabelSetText(c .. "NotifyLabel", L"Chat notifications")
    ButtonSetCheckButtonFlag(c .. "EnabledButton", true)
    ButtonSetCheckButtonFlag(c .. "ClearHostileButton", true)
    ButtonSetCheckButtonFlag(c .. "FriendlyLockButton", true)
    ButtonSetCheckButtonFlag(c .. "NotifyButton", true)
    ButtonSetText(c_WIN .. "OkayButton", L"Okay")
    ButtonSetText(c_WIN .. "ApplyButton", L"Apply")
    ButtonSetText(c_WIN .. "CancelButton", L"Cancel")
end

function EZAssistConfig.UpdateFromSettings()
    local c = c_CONTENTS
    local s = EnsureSettings()
    ButtonSetPressedFlag(c .. "EnabledButton", s.enabled == true)
    ButtonSetPressedFlag(c .. "ClearHostileButton", s.clearOnHostile == true)
    ButtonSetPressedFlag(c .. "FriendlyLockButton", s.preferFriendlyTarget ~= false)
    ButtonSetPressedFlag(c .. "NotifyButton", s.notify == true)
    if DoesWindowExist(c .. "RangeEdit") then
        TextEditBoxSetText(c .. "RangeEdit", towstring(tostring(ClampRange(s.range))))
    end
    if DoesWindowExist(c_WIN .. "Contents") and type(ScrollWindowUpdateScrollRect) == "function" then
        ScrollWindowUpdateScrollRect(c_WIN .. "Contents")
    end
end

function EZAssistConfig.ApplyCurrent()
    local c = c_CONTENTS
    local s = EnsureSettings()
    s.enabled = ButtonGetPressedFlag(c .. "EnabledButton") == true
    s.clearOnHostile = ButtonGetPressedFlag(c .. "ClearHostileButton") == true
    s.preferFriendlyTarget = ButtonGetPressedFlag(c .. "FriendlyLockButton") == true
    s.notify = ButtonGetPressedFlag(c .. "NotifyButton") == true
    if DoesWindowExist(c .. "RangeEdit") then
        local text = TextEditBoxGetText(c .. "RangeEdit")
        local asString = text
        if type(text) == "wstring" then
            asString = WStringToNarrow(text)
        end
        s.range = ClampRange(tonumber(asString) or s.range)
    end
    if type(EZAssist.OnSettingsChanged) == "function" then
        EZAssist.OnSettingsChanged()
    end
end

function EZAssistConfig.OnShown()
    if type(WindowUtils) == "table" and type(WindowUtils.OnShown) == "function" then
        WindowUtils.OnShown()
    end
    EZAssistConfig.UpdateFromSettings()
end

function EZAssistConfig.Show()
    if type(DoesWindowExist) ~= "function" or not DoesWindowExist(c_WIN) then
        if type(CreateWindow) == "function" then
            CreateWindow(c_WIN, false)
        end
    end
    if type(DoesWindowExist) ~= "function" or not DoesWindowExist(c_WIN) then
        if type(EZAssist.Print) == "function" then
            EZAssist.Print(L"Config window is not available.")
        end
        return
    end
    if type(WindowUtils) == "table" and type(WindowUtils.ToggleShowing) == "function" then
        WindowUtils.ToggleShowing(c_WIN)
        return
    end
    WindowSetShowing(c_WIN, not WindowGetShowing(c_WIN))
end

function EZAssistConfig.OnOkay()
    EZAssistConfig.ApplyCurrent()
    WindowSetShowing(c_WIN, false)
end

function EZAssistConfig.OnApply()
    EZAssistConfig.ApplyCurrent()
    EZAssistConfig.UpdateFromSettings()
end

function EZAssistConfig.OnCancel()
    WindowSetShowing(c_WIN, false)
end

function EZAssistConfig.OnToggleEnabled()
    EA_LabelCheckButton.Toggle()
end

function EZAssistConfig.OnToggleClearHostile()
    EA_LabelCheckButton.Toggle()
end

function EZAssistConfig.OnToggleFriendlyLock()
    EA_LabelCheckButton.Toggle()
end

function EZAssistConfig.OnToggleNotify()
    EA_LabelCheckButton.Toggle()
end
