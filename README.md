[![Discord](https://img.shields.io/discord/1162274244487561216?style=for-the-badge&logo=discord&label=Discord)](https://repoocreforged.dev/discord) [![GitHub Repo stars](https://img.shields.io/github/stars/repooc/ElvUI_KeybindDisplay?style=for-the-badge&logo=github)](https://github.com/Repooc/ElvUI_KeybindDisplay)

[![CurseForge Game Versions](https://img.shields.io/curseforge/game-versions/557231?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/keybinddisplay-elvui-plugin) [![Version (CF)](https://img.shields.io/curseforge/v/557231?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/keybinddisplay-elvui-plugin) [![GitHub tag (with filter)](https://img.shields.io/github/v/tag/Repooc/ElvUI_KeybindDisplay?logo=github&label=Version&style=for-the-badge)](https://github.com/Repooc/ElvUI_KeybindDisplay/tags) [Wago AddOns](https://addons.wago.io/addons/keybind-display-elvui-plugin)

[![Patreon](https://img.shields.io/badge/Patreon-F96854?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/repoocreforged) [![ko-fi](https://img.shields.io/badge/_-KO--FI-red?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/repoocreforged) 

# Keybind Display (ElvUI Plugin)

Keybind Display customizes the keybinding labels on ElvUI action buttons. Choose which assigned key to display, replace its text, add colors, and give long labels more room. Your actual keybindings stay unchanged.

## Setup

1. Install ElvUI and Keybind Display for your version of WoW.
2. Enable ElvUI action bars for the buttons you want to customize.
3. Open ElvUI settings with `/ec`, then select **Repooc Reforged Plugins > Keybind Display**.

## Choose which key to display

Open **Player Bars**, **Pet Bar**, or **Stance Bar**, then choose a button's displayed binding. **Blizzard Default** uses its first assigned keybinding. Other choices come from the keys already bound to that button.

If a selected key is unbound, the label falls back to the first remaining key. The saved preference returns if that key is bound again.

## Replace keybind text

Open **General > Text Replacements**. Replacements match the whole keybind text, including capitalization, after optional ElvUI shortening.

For example, with English ElvUI abbreviations and **Use ElvUI Short Keybind Text** enabled:

1. Bind a button to `SHIFT-6`, which is shortened to `S6`.
2. Enter `S6` as **Original Text** and `Sh-6` as **New Text**.
3. Choose **Add**. The button displays `Sh-6`.

With shortening disabled, use `SHIFT-6` as the original text instead. A rule for `S6` does not match `SHIFT-6`, and a rule for `S` does not replace part of `S6`.

To change an existing rule, choose it under **Select a Replacement**, enter the replacement text, and choose **Save Changes**. **Delete** removes the rule and refreshes the button labels.

WoW color codes work in replacement text. For example, replacing `N2` with `|cffFF0000N|r2` makes the `N` red while leaving the `2` in the normal text color.

## Give text more room

Enable **Reduce Keybind Text Truncation** to use the full button width for keybind text. ElvUI's text position and offsets are preserved, so text can extend outside the button when positioned there. The width follows button resizing while enabled; disabling the option restores normal text width.

Masque-skinned buttons keep their skin's text sizing. Key selection and text replacements still apply.

## Profiles and support

Each ElvUI profile keeps its own text replacements and displayed-key choices. Save your changes before switching profiles.

The addon's **Help** tab links to downloads and support. Include the addon version shown above the options when reporting an issue. Help remains available when ElvUI action bars are disabled.

## Translations

The `ElvUI_KeybindDisplay/Locales` folder contains a file for every language supported by ElvUI. `enUS.lua` supplies English text for both enUS and enGB. Other files list the same plugin-specific keys, ready to translate; labels already supplied by ElvUI use ElvUI's translations.

In your language's file, replace `true` on the right side with a quoted translation. Keep the English key on the left unchanged. Leave `true` for untranslated entries to display English. Preserve placeholders such as `%s` and `%d`, along with WoW color codes such as `|cff33ff33` and `|r`. Save files as UTF-8.

![Demo Image](https://i.imgur.com/QgKZwcs.png)
