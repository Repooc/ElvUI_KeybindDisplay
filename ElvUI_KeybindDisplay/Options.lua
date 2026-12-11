local KD, E, L = unpack(select(2, ...))
local ACH = E.Libs.ACH
local AB = E.ActionBars

local selectedHotKey, selectedNewText = '', ''
local tempTextReplacement = {}

function KD:ResetReplacementEditor()
	selectedHotKey, selectedNewText = '', ''
	wipe(tempTextReplacement)

	if KD.Options then
		KD.Options.args.general.args.textreplacegroup.args.textreplaceoptions.name = ''
	end
end

local function OptionsDisabled()
	return not AB.Initialized or _G.ElvUI_KeyBinder.active
end

local function ColorizeName(name, color)
	return format('|cFF%s%s|r', color or 'ffd100', name)
end

local tbl = { [-1] = format('|cff0080FF%s|r %s', L["Blizzard"], L["DEFAULT"]) }

local function SetupButtonOptions(barType, binding, numButtons, isPlayerBars)
	local groups = isPlayerBars and KD.Options.args.playerbars.args or KD.Options.args
	local group = groups[barType]
	local description = L["Choose which assigned keybinding this button displays. This changes the displayed text only. Blizzard Default uses the first assigned keybinding."]
	for i = 1, numButtons do
		local command = AB:GetKeyTarget(binding, i)
		local function getValues()
			local keys = {GetBindingKey(command)}
			local save1 = tbl[-1]
			wipe(tbl)
			tbl[-1] = save1

			for _, key in next, keys do
				tbl[key] = key
			end

			return tbl
		end

		local function getButtonSetting()
			local keys = {GetBindingKey(command)}
			local buttonDB = E.db.kd.binding[binding..i]
			if not tContains(keys, buttonDB.hotKey) then return -1 end

			return buttonDB.hotKey
		end
		local function setButtonSetting(_, value)
			E.db.kd.binding[binding..i].hotKey = value
			KD:UpdateButtonDB(command)
		end

		group.args[tostring(i)] = ACH:Select(format(L["Button %d"], i), description, i, getValues, nil, nil, getButtonSetting, setButtonSetting)
	end
end

local function AddNewText()
	local originalText = tempTextReplacement.originalText
	if E.db.kd.replacements[originalText] then
		print(format(L["A replacement already exists for \"%s\"."], originalText))
		return
	elseif originalText and originalText ~= '' and not E.db.kd.replacements[originalText] then
		E.db.kd.replacements[originalText] = tempTextReplacement.newText
		selectedHotKey = originalText
		selectedNewText = tempTextReplacement.newText
		KD:UpdateButtonDB('PEW')

		KD.Options.args.general.args.textreplacegroup.args.textreplaceoptions.name = format(L["Original Text: |cff33ff33%s|r"], selectedHotKey)
		tempTextReplacement.originalText = ''
		tempTextReplacement.newText = ''
	end
end

local function ValidateOriginalText(_, value)
	if E.db.kd.replacements[value] then
		print(format(L["A replacement already exists for \"%s\"."], value))
		return false
	end
	return true
end

local function ValidateNewText(_, value)
	if not tempTextReplacement.originalText or tempTextReplacement.originalText == '' then
		print(L["Enter Original Text first."])
		return false
	elseif tempTextReplacement.originalText == value then
		print(L["Original Text and New Text cannot be the same."])
		return false
	end
	return true
end

local function AddDisabled()
	return E.db.kd.replacements[tempTextReplacement.originalText]
		or not tempTextReplacement.originalText or tempTextReplacement.originalText == ''
		or not tempTextReplacement.newText or tempTextReplacement.newText == ''
end

local function GetReplacements()
	local values = { [''] = NONE }
	for name in pairs(E.db.kd.replacements) do
		values[name] = name
	end
	return values
end

local function SelectReplacement(_, value)
	selectedHotKey = value
	selectedNewText = E.db.kd.replacements[selectedHotKey]
	KD.Options.args.general.args.textreplacegroup.args.textreplaceoptions.name = format(L["Original Text: |cff33ff33%s|r"], selectedHotKey)
end

local function ValidateEditedText(_, value)
	if selectedHotKey == value then
		print(L["Original Text and New Text cannot be the same."])
		return false
	elseif value == '' or not value or selectedHotKey == '' or not selectedHotKey then
		return false
	end
	return true
end

local function SaveReplacement()
	E.db.kd.replacements[selectedHotKey] = selectedNewText
	KD:UpdateButtonDB('PEW')
end

local function EditDisabled()
	return not selectedHotKey or selectedHotKey == ''
		or not selectedNewText or selectedNewText == '' or selectedHotKey == selectedNewText
end

local function EditHidden()
	return E.db.kd.replacements[selectedHotKey] == selectedNewText
end

local function DeleteReplacement()
	E.db.kd.replacements[selectedHotKey] = nil
	selectedHotKey, selectedNewText = '', ''
	KD:UpdateButtonDB('PEW')
	KD.Options.args.general.args.textreplacegroup.args.textreplaceoptions.name = ''
end

local function TextReplaceGroup()
	local options = ACH:Group(L["Text Replacements"], nil, 101, nil, nil, nil, OptionsDisabled)
	options.guiInline = true

	options.args.description = ACH:Description(L["Replacements match the entire keybind text, including capitalization, after any ElvUI shortening. Add a replacement below, or select an existing replacement to edit or delete."], -1)
	options.args.header1 = ACH:Header(L["Add New Text Replacement"], 0)
	options.args.originalText = ACH:Input(L["Original Text"], L["Enter the exact keybind text to replace, including any ElvUI abbreviations when shortening is enabled."], 1, nil, 'full', function() return tempTextReplacement.originalText end, function(_, value) tempTextReplacement.originalText = value end, nil, nil, ValidateOriginalText)
	options.args.newText = ACH:Input(L["New Text"], nil, 2, nil, 'full', function() return tempTextReplacement.newText end, function(_, value) tempTextReplacement.newText = value end, nil, nil, ValidateNewText)
	options.args.add = ACH:Execute(L['Add'], nil, 3, AddNewText, nil, nil, 'full', nil, nil, AddDisabled)
	options.args.header2 = ACH:Header(L["Edit or Delete a Replacement"], 4)
	options.args.hotKeyList = ACH:Select(L["Select a Replacement"], L["Choose a saved replacement to edit its text or delete it."], 5, GetReplacements, nil, nil, function() return selectedHotKey end, SelectReplacement)

	local TextReplaceOptions = ACH:Group('', nil, 8, nil, nil, nil, nil, function() return selectedHotKey == '' end)
	options.args.textreplaceoptions = TextReplaceOptions
	TextReplaceOptions.guiInline = true
	TextReplaceOptions.args.newText = ACH:Input(L["Replacement Text"], nil, 1, nil, 'full', function() return selectedNewText end, function(_, value) selectedNewText = value end, nil, nil, ValidateEditedText)
	TextReplaceOptions.args.edit = ACH:Execute(ColorizeName(L["Save Changes"], '33ff33'), L["Save the edited replacement text and update the action buttons."], 2, SaveReplacement, nil, nil, 'full', nil, nil, EditDisabled, EditHidden)
	TextReplaceOptions.args.delete = ACH:Execute(ColorizeName(L['Delete'], 'ff3333'), nil, 3, DeleteReplacement, nil, function() return L["Are you sure you want to delete this text replacement?"] end, 'full')
	options.args.header3 = ACH:Header('', 9)

	return options
end

local function HelpGroup()
	local help = ACH:Group(L["Help"], nil, 99, nil, nil, nil, false)
	local support = ACH:Group(L["Support"], nil, 1)
	help.args.support = support
	support.inline = true

	local links = {
		{ 'wago', L["Wago Page"], 'https://addons.wago.io/addons/keybind-display-elvui-plugin' },
		{ 'curse', L["CurseForge Page"], 'https://www.curseforge.com/wow/addons/keybinddisplay-elvui-plugin' },
		{ 'git', L["Ticket Tracker"], 'https://github.com/Repooc/ElvUI_KeybindDisplay/issues' },
		{ 'discord', L["Discord"], 'https://discord.com/channels/1162274244487561216/1266211031185756190' }
	}
	for index, link in ipairs(links) do
		local url = link[3]
		support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
	end

	local download = ACH:Group(L["Download"], nil, 2)
	help.args.download = download
	download.inline = true
	download.args.development = ACH:Execute(L["Development Version"], L["Link to the latest development version."], 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_KeybindDisplay/archive/refs/heads/main.zip') end, nil, nil, 140)

	return help
end

local function GetMainCategory()
	local rrp = E.Options.args.rrp
	if not rrp then
		rrp = ACH:Group('|cff00FF98Repooc Reforged|r |cffA330C9Plugins|r', nil, 6)
		E.Options.args.rrp = rrp
	end

	-- Share the legacy library's category without replacing other plugins or Help.
	if not rrp.args.help then
		local help = ACH:Group(L["Help"], nil, 99)
		rrp.args.help = help
		help.args.support = ACH:Group(L["Support"], nil, 1)
		help.args.support.inline = true
		local links = {
			{ 'curse', L["AddOns on CurseForge"], 'https://legacy.curseforge.com/members/repooc/projects' },
			{ 'wago', L["AddOns on Wago"], 'https://addons.wago.io/user/Repooc' },
			{ 'discord', L["Discord"], 'https://repoocreforged.dev/discord' }
		}
		for index, link in ipairs(links) do
			local url = link[3]
			help.args.support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
		end

		local supporters = {
			'|cFF08E8DEBotanica|r',
			E:TextGradient('Eltreum', 0.50, 0.70, 1, 0.67, 0.95, 1),
			'Jiberish',
			E:TextGradient('Simpy but my name needs to be longer.', 0.18, 1.00, 0.49, 0.32, 0.85, 1.00, 0.55, 0.38, 0.85, 1.00, 0.55, 0.71, 1.00, 0.68, 0.32),
			'|cFFb8bb26Thurin|r',
			'Tsxy'
		}
		table.sort(supporters, function(a, b) return E:StripString(a) < E:StripString(b) end)
		help.args.supporters = ACH:Group(L["Supporters"], nil, 8)
		help.args.supporters.inline = true
		help.args.supporters.args.string = ACH:Description('|cff00FF98Repooc Reforged|r |cffA330C9Community|r|n'..table.concat(supporters, '|n'), 1, 'medium')
	end

	return rrp
end

local function configTable()
	local title = gsub(KD.Title, "^.-|r%s", "")
	local kd = ACH:Group(title, nil, 6, 'tab')
	local rrp = GetMainCategory()
	rrp.args.kd = kd
	KD.Options = kd
	kd.args.version = ACH:Header(title..' — |cff99ff33'..KD.versionString..'|r', 0)
	kd.args.help = HelpGroup()

	local General = ACH:Group(L["General"], nil, 9, 'tree', nil, nil, OptionsDisabled)
	kd.args.general = General
	General.args.shortElvUIText = ACH:Toggle(L["Use ElvUI Short Keybind Text"], L["Shorten modifier and key names using ElvUI abbreviations. Text replacements are applied afterward."], 1, nil, nil, nil, function(info) return E.db.kd[info[#info]] end, function(info, value) E.db.kd[info[#info]] = value KD:UpdateButtonDB('PEW') end)
	General.args.noTruncateAll = ACH:Toggle(L["Reduce Keybind Text Truncation"], L["Give keybind text the full width of the button while keeping ElvUI's position and offsets. Text can extend outside the button when positioned there. Disable to restore normal text width. Does not change Masque sizing."], 2, nil, nil, nil, function(info) return E.db.kd[info[#info]] end, function(info, value) E.db.kd[info[#info]] = value KD:UpdateButtonDB('PEW') end)
	General.args.textreplacegroup = TextReplaceGroup()

	local PlayerBars = ACH:Group(L["Player Bars"], nil, 10, 'tree', nil, nil, OptionsDisabled)
	kd.args.playerbars = PlayerBars

	local PetBar = ACH:Group(L["Pet Bar"], nil, 15, 'tree', nil, nil, OptionsDisabled)
	kd.args.petbar = PetBar

	local StanceBar = ACH:Group(L["Stance Bar"], nil, 20, 'tree', nil, nil, OptionsDisabled)
	kd.args.stancebar = StanceBar

	for i = 1, 10 do
		local Bar = ACH:Group(format(L["Bar %d"], i), nil, i, 'group', nil, nil)
		kd.args.playerbars.args['bar'..i] = Bar
	end
	for i = 13, 15 do
		local Bar = ACH:Group(format(L["Bar %d"], i), nil, i, 'group', nil, nil)
		kd.args.playerbars.args['bar'..i] = Bar
	end
	for bar, values in next, KD.barDefaults do
		if bar == 'stancebar' or bar == 'petbar' then
			SetupButtonOptions(bar, values.binding, values.buttons)
		else
			SetupButtonOptions(bar, values.binding, values.buttons, true)
		end
	end
end

tinsert(KD.Configs, configTable)
