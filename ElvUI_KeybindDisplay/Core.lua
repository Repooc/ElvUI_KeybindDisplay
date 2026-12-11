local E, L, V, P, G = unpack(ElvUI)
local EP = LibStub('LibElvUIPlugin-1.0')
local AB = E.ActionBars
local AddOnName, Engine = ...

local KD = E:NewModule(AddOnName, 'AceConsole-3.0', 'AceHook-3.0', 'AceEvent-3.0')
Engine[1] = KD
Engine[2] = E
Engine[3] = L
Engine[4] = V
Engine[5] = P
Engine[6] = G
_G[AddOnName] = Engine

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata or GetAddOnMetadata

KD.Configs = {}
KD.Title = GetAddOnMetadata(AddOnName, 'Title')

function KD:ParseVersionString()
	local version = GetAddOnMetadata(AddOnName, 'Version') or ''
	local prevVersion = GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
	if version == '' or strfind(version, 'project%-version') then
		return prevVersion, prevVersion..'-git', nil, true
	end

	local release, extra = strmatch(version, '^v?(%d[%d.]*)(.*)')
	if release and not strfind(release, '%.%.') and not strfind(release, '%.$') and (extra == '' or strfind(extra, '^[-+]')) then
		return release, release..extra, extra ~= ''
	end

	-- Packager can use a bare commit hash when no release tag is available.
	return prevVersion, version, true
end

KD.version, KD.versionString, KD.versionDev, KD.versionGit = KD:ParseVersionString()

KD.barDefaults = {
	bar1 = {
		locale = format(L["Bar %d"], 1), binding = 'ACTIONBUTTON', buttons = 12,
	},
	bar2 = {
		locale = format(L["Bar %d"], 2), binding = 'ELVUIBAR2BUTTON', buttons = 12,
	},
	bar3 = {
		locale = format(L["Bar %d"], 3), binding = 'MULTIACTIONBAR3BUTTON', buttons = 12,
	},
	bar4 = {
		locale = format(L["Bar %d"], 4), binding = 'MULTIACTIONBAR4BUTTON', buttons = 12,
	},
	bar5 = {
		locale = format(L["Bar %d"], 5), binding = 'MULTIACTIONBAR2BUTTON', buttons = 12,
	},
	bar6 = {
		locale = format(L["Bar %d"], 6), binding = 'MULTIACTIONBAR1BUTTON', buttons = 12,
	},
	bar7 = {
		locale = format(L["Bar %d"], 7), binding = 'ELVUIBAR7BUTTON', buttons = 12,
	},
	bar8 = {
		locale = format(L["Bar %d"], 8), binding = 'ELVUIBAR8BUTTON', buttons = 12,
	},
	bar9 = {
		locale = format(L["Bar %d"], 9), binding = 'ELVUIBAR9BUTTON', buttons = 12,
	},
	bar10 = {
		locale = format(L["Bar %d"], 10), binding = 'ELVUIBAR10BUTTON', buttons = 12,
	},
	bar13 = {
		locale = format(L["Bar %d"], 13), binding = 'MULTIACTIONBAR5BUTTON', buttons = 12,
	},
	bar14 = {
		locale = format(L["Bar %d"], 14), binding = 'MULTIACTIONBAR6BUTTON', buttons = 12,
	},
	bar15 = {
		locale = format(L["Bar %d"], 15), binding = 'MULTIACTIONBAR7BUTTON', buttons = 12,
	},
	petbar = {
		locale = L["Pet Bar"], binding = 'BONUSACTIONBUTTON', buttons = 10,
	},
	stancebar = {
		locale = L["Stance Bar"], binding = 'SHAPESHIFTBUTTON', buttons = 10,
	}
}

local function escapeSequence(a) return format('|%s', a) end

local function GetOptions()
	for _, func in pairs(KD.Configs) do
		func()
	end
end

function KD:UpdateHotkeyWidth(button)
	local hotkey = button.HotKey
	if not hotkey or button.useMasque then return end

	local width = hotkey:GetWidth()
	local state = button.kdHotkeyWidth
	if state and width ~= state.applied then
		-- Preserve width changes made by ElvUI or the button template.
		state.original = width
	end

	if KD.db.noTruncateAll or button.kd and button.kd.noTruncate then
		if not state then
			state = { original = width }
			button.kdHotkeyWidth = state
		end

		hotkey:Width(button:GetWidth())
		state.applied = hotkey:GetWidth()

		if not button.kdWidthHooked then
			button:HookScript('OnSizeChanged', function(button) KD:UpdateHotkeyWidth(button) end)
			button.kdWidthHooked = true
		end
	elseif state then
		hotkey:SetWidth(state.original)
		button.kdHotkeyWidth = nil
	end
end

function KD:FixKeybindText(button)
	if not button then return end
	local hotkey = button.HotKey
	local binding = button.keyBoundTarget or button.commandName
	button.kd = binding and KD.db.binding[KD.bindingDBKeys[binding] or binding] or nil
	KD:UpdateHotkeyWidth(button)

	local config = button.config
	if config and config.hideElements and config.hideElements.hotkey then return end

	local currentText, boundKeys
	if binding then
		boundKeys = {GetBindingKey(binding)}
		currentText = boundKeys[1]
	end

	if currentText and currentText ~= _G.RANGE_INDICATOR then
		if button.kd and button.kd.hotKey and button.kd.hotKey ~= -1 and tContains(boundKeys, button.kd.hotKey) then
			currentText = button.kd.hotKey
		end

		if KD.db.shortElvUIText then
			currentText = gsub(currentText, 'SHIFT%-', L["KEY_SHIFT"])
			currentText = gsub(currentText, 'ALT%-', L["KEY_ALT"])
			currentText = gsub(currentText, 'CTRL%-', L["KEY_CTRL"])
			currentText = gsub(currentText, 'META%-', L["KEY_META"])
			currentText = gsub(currentText, 'BUTTON', L["KEY_MOUSEBUTTON"])
			currentText = gsub(currentText, 'MOUSEWHEELUP', L["KEY_MOUSEWHEELUP"])
			currentText = gsub(currentText, 'MOUSEWHEELDOWN', L["KEY_MOUSEWHEELDOWN"])
			currentText = gsub(currentText, 'NUMPAD', L["KEY_NUMPAD"])
			currentText = gsub(currentText, 'PAGEUP', L["KEY_PAGEUP"])
			currentText = gsub(currentText, 'PAGEDOWN', L["KEY_PAGEDOWN"])
			currentText = gsub(currentText, 'SPACE', L["KEY_SPACE"])
			currentText = gsub(currentText, 'INSERT', L["KEY_INSERT"])
			currentText = gsub(currentText, 'HOME', L["KEY_HOME"])
			currentText = gsub(currentText, 'DELETE', L["KEY_DELETE"])
			currentText = gsub(currentText, 'NDIVIDE', L["KEY_NDIVIDE"])
			currentText = gsub(currentText, 'NMULTIPLY', L["KEY_NMULTIPLY"])
			currentText = gsub(currentText, 'NMINUS', L["KEY_NMINUS"])
			currentText = gsub(currentText, 'NPLUS', L["KEY_NPLUS"])
			currentText = gsub(currentText, 'NEQUALS', L["KEY_NEQUALS"])
		end

		if E.db.kd.replacements[currentText] then
			currentText = E.db.kd.replacements[currentText]
			currentText = currentText:gsub('||([TCRAtncra])', escapeSequence)
		end

		hotkey:SetText(currentText)
	end
end

function KD:UpdateButtonDB(specific)
	for button in pairs(AB.handledbuttons) do
		local binding = button.keyBoundTarget or button.commandName
		if binding then
			button.kd = KD.db.binding[KD.bindingDBKeys[binding] or binding]
			if specific and (specific == 'PEW' or specific == binding) then
				KD:FixKeybindText(button)
			end
		end
	end
end

local function UpdateDB()
	KD.db = E.db.kd
	KD:ResetReplacementEditor()
	KD:UpdateButtonDB('PEW')
end

function KD:Initialize()
	EP:RegisterPlugin(AddOnName, GetOptions, nil, KD.versionString)
	KD.db = E.db.kd

	hooksecurefunc(E, 'UpdateDB', UpdateDB)
	hooksecurefunc(AB, 'FixKeybindText', KD.FixKeybindText)
	KD:UpdateButtonDB('PEW')
	if AB.Initialized then
		AB:UpdateButtonSettings()
	end
end

E.Libs.EP:HookInitialize(KD, KD.Initialize)
