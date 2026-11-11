local L = LibStub("AceLocale-3.0"):NewLocale("ExtVendor", "enUS", true)

if L then

L["LOADED_MESSAGE"] = "Version %s loaded. Type |cffffff00/evui|r to configure.";
L["ADDON_TITLE"] = "Extended Vendor UI";
L["VERSION_TEXT"] = "Extended Vendor UI %s";

L["QUICKVENDOR_BUTTON_TOOLTIP"] = "Sell all unwanted items";

L["CONFIRM_SELL_JUNK"] = "Do you want to sell the following items:";
L["TOTAL_SALE_PRICE"] = "Total sale price";
L["ITEMS_BLACKLISTED"] = "%s item(s) blacklisted";

L["SOLD"] = "Sold:";
L["JUNK_MONEY_EARNED"] = "Money earned from junk items: %s";

L["HIDE_UNUSABLE"] = "Usable Items";
L["HIDE_FILTERED"] = "Hide Filtered";
L["HIDE_KNOWN_RECIPES"] = "Unlearned Recipes Only";
L["FILTER_SUBOPTIMAL"] = "Filter Suboptimal Armor";
L["FILTER_RECIPES"] = "Recipe Filtering";
L["FILTER_ALREADY_KNOWN"] = "Hide Already Known";
L["FILTER_PURCHASED"] = "Hide Already Purchased";
L["FILTER_SLOT"] = "Slot";
L["QUALITY_FILTER_MINIMUM"] = "Quality (Minimum)";
L["QUALITY_FILTER_SPECIFIC"] = "Quality (Specific)";
L["STOCK_FILTER"] = "Stock Filter";
L["FILTER_DEFAULT_ALL"] = "Default to All";
L["SINGLE_ITEM_HIDDEN"] = "%d item hidden";
L["MULTI_ITEMS_HIDDEN"] = "%d items hidden";
L["CONFIGURE_QUICKVENDOR"] = "Configure Quick-Vendor";


L["SLOT_CAT_ARMOR"] = "Armor";
L["SLOT_HEAD"] = "Head";
L["SLOT_SHOULDER"] = "Shoulder";
L["SLOT_BACK"] = "Back";
L["SLOT_CHEST"] = "Chest";
L["SLOT_WRIST"] = "Wrist";
L["SLOT_HANDS"] = "Hands";
L["SLOT_WAIST"] = "Waist";
L["SLOT_LEGS"] = "Legs";
L["SLOT_FEET"] = "Feet";

L["SLOT_CAT_ACCESSORIES"] = "Accessories";
L["SLOT_NECK"] = "Neck";
L["SLOT_SHIRT"] = "Shirt";
L["SLOT_TABARD"] = "Tabard";
L["SLOT_FINGER"] = "Finger";
L["SLOT_TRINKET"] = "Trinket";

L["SLOT_CAT_WEAPONS"] = "Weapons";
L["SLOT_WEAPON2H"] = "Two-Handed";
L["SLOT_WEAPON1H"] = "One-Handed / Main Hand";
L["SLOT_WEAPONOH"] = "Off Hand";
L["SLOT_RANGED"] = "Ranged";

L["SLOT_CAT_OFFHAND"] = "Off Hand";
L["SLOT_OFFHAND"] = "Held in Off-hand";
L["SLOT_SHIELD"] = "Shields";

-- The following strings are used to match against text found on item tooltips or itemType/itemSubType returns of GetItemInfo(); if they don't match, things will break.
L["ARMOR"] = "Armor";
L["ARMOR_CLOTH"] = "Cloth";
L["ARMOR_LEATHER"] = "Leather";
L["ARMOR_MAIL"] = "Mail";
L["ARMOR_PLATE"] = "Plate";
L["ARMOR_SHIELD"] = "Shields";

L["WEAPON"] = "Weapon";
L["WEAPON_1H_AXE"] = "One-Handed Axes";
L["WEAPON_1H_MACE"] = "One-Handed Maces";
L["WEAPON_1H_SWORD"] = "One-Handed Swords";
L["WEAPON_2H_AXE"] = "Two-Handed Axes";
L["WEAPON_2H_MACE"] = "Two-Handed Maces";
L["WEAPON_2H_SWORD"] = "Two-Handed Swords";
L["WEAPON_STAFF"] = "Staves";
L["WEAPON_POLEARM"] = "Polearms";
L["WEAPON_WAND"] = "Wands";
L["WEAPON_BOW"] = "Bows";
L["WEAPON_GUN"] = "Guns";
L["WEAPON_CROSSBOW"] = "Crossbows";
L["WEAPON_DAGGER"] = "Daggers";
L["WEAPON_FIST"] = "Fist Weapons";

L["CLASSES"] = "Classes:";

L["ITEMTYPE_RECIPE"] = "Recipe";

-- used for checking darkmoon faire replica items
L["REPLICA"] = "Replica";

L["CONFIG_HEADING_GENERAL"] = "General Settings";
L["OPTION_STARTUP_MESSAGE"] = "Show loading message";
L["OPTION_STARTUP_MESSAGE_TOOLTIP"] = "If enabled, a message indicating when Extended Vendor UI is\nloaded will be displayed on the chat frame when logging in.";
L["OPTION_MOUSEWHEEL_PAGING"] = "Mouse Wheel Paging";
L["OPTION_MOUSEWHEEL_PAGING_TOOLTIP"] = "If enabled, the mouse wheel can be used to\nscroll through vendor pages.";
L["OPTION_SCALE"] = "Scale: %s";
L["OPTION_SCALE_TOOLTIP"] = "Sets the scale of the main vendor interface.";

L["OPTION_ITEMS_PER_PAGE"] = "Items per page";
L["OPTION_ITEMS_PER_PAGE_DEFAULT"] = "Blizzard Default (10)";
L["OPTION_ITEMS_PER_PAGE_COUNT"] = "%d items";
L["CONFIG_HEADING_FILTER"] = "Filter Settings";
L["OPTION_FILTER_SUBARMOR_SHOW"] = "Never hide suboptimal armor";
L["OPTION_FILTER_SUBARMOR_SHOW_TOOLTIP"] = "If enabled, items that are not the optimal armor\ntype for your class will always only be shaded out\nwhen filtered instead of removed from the list.";
L["OPTION_STOCKFILTER_DEFAULTALL"] = "Default stock filter to All";
L["OPTION_STOCKFILTER_DEFAULTALL_TOOLTIP"] = "If enabled, the stock filter will always default\nto All instead of the character's class.";
L["CONFIG_HEADING_QUICKVENDOR"] = "Quick-Vendor Settings";
L["OPTION_QUICKVENDOR_ENABLEBUTTON"] = "Show the Quick-Vendor button";
L["OPTION_QUICKVENDOR_ENABLEBUTTON_TOOLTIP"] = "Shows or hides the Quick-Vendor button on the merchant frame.";
L["OPTION_QUICKVENDOR_SUBARMOR"] = "Sub-optimal armor (BoP only)";
L["OPTION_QUICKVENDOR_SUBARMOR_TOOLTIP"] = "If enabled, items of sub-optimal armor types\nwill be included in the quick-vendor feature.\n\nIncludes:\n|cffa0a0a0- Warriors/Paladins/Death Knights: Cloth, Leather, Mail (if level 40+)\n- Shaman/Hunters: Cloth, Leather (if level 40+)\n- Rogues/Druids/Monks: Cloth";
L["OPTION_QUICKVENDOR_ALREADYKNOWN"] = "Aready Known items (BoP only)";
L["OPTION_QUICKVENDOR_ALREADYKNOWN_TOOLTIP"] = "If enabled, items that are |cffff0000Already Known|r (such as profession\nrecipes) will be included in the quick-vendor feature.";
L["OPTION_QUICKVENDOR_UNUSABLE"] = "Unusable equipment (BoP only)";
L["OPTION_QUICKVENDOR_UNUSABLE_TOOLTIP"] = "If enabled, items that your class will never be able to\nuse (due to armor, weapon type or class restrictions)\nwill be included in the quick-vendor feature.\n\nExamples:|cffa0a0a0\n- Leather for Mages\n- Plate for Shaman\n- Two-handed Swords for Priests\n- Tier armor for a class other than your own";
L["OPTION_QUICKVENDOR_WHITEGEAR"] = "Common quality (|cffffffffWhite|r) weapons and armor";
L["OPTION_QUICKVENDOR_WHITEGEAR_TOOLTIP"] = "If enabled, all white weapons and armor (not equipped)\nwill be included in the quick-vendor feature.";
L["NOTE"] = "NOTE";
L["QUICKVENDOR_SOULBOUND"] = "This option only affects Bind on Pickup (BoP) items.";

L["QUICKVENDOR_REASON_POORQUALITY"] = "Poor quality";
L["QUICKVENDOR_REASON_WHITEGEAR"] = "White quality equipment";
L["QUICKVENDOR_REASON_SUBOPTIMAL"] = "Sub-optimal armor";
L["QUICKVENDOR_REASON_ALREADYKNOWN"] = "Already known";
L["QUICKVENDOR_REASON_UNUSABLEARMOR"] = "Unusable armor type";
L["QUICKVENDOR_REASON_UNUSABLEWEAPON"] = "Unusable weapon type";
L["QUICKVENDOR_REASON_CLASSRESTRICTED"] = "Class-restricted";
L["QUICKVENDOR_REASON_WHITELISTED"] = "Whitelisted";

L["QUICKVENDOR_CONFIG_HEADER"] = "Quick-Vendor Configuration";
L["CUSTOMIZE_BLACKLIST"] = "Customize Blacklist";
L["CUSTOMIZE_BLACKLIST_TEXT"] = "Items in this list will NEVER be vendored by the Quick-Vendor feature.";
L["CUSTOMIZE_WHITELIST"] = "Customize Whitelists";
L["CUSTOMIZE_WHITELIST_TEXT"] = "Items in these lists will ALWAYS be vendored by the Quick-Vendor feature.";
L["ITEMLIST_GLOBAL_TEXT"] = "This list applies to all characters on this account.";
L["ITEMLIST_LOCAL_TEXT"] = "This list only applies to the character you are currently playing.";
L["DROP_ITEM_BLACKLIST"] = "Drop an item from your bags onto this button to add it to the blacklist.";
L["DROP_ITEM_WHITELIST"] = "Drop an item from your bags onto this button to add it to the whitelist.";
L["CANNOT_BLACKLIST"] = "Cannot add {$item} to the blacklist: {$reason}";
L["CANNOT_WHITELIST"] = "Cannot add {$item} to the whitelist: {$reason}";
L["REASON_NO_SELL_PRICE"] = "No vendor price";
L["REASON_ALREADY_BLACKLISTED"] = "Item is already blacklisted";
L["REASON_ALREADY_WHITELISTED"] = "Item is already whitelisted";
L["ITEM_ADDED_TO_BLACKLIST"] = "%s has been added to the Quick-Vendor blacklist.";
L["ITEM_ADDED_TO_GLOBAL_WHITELIST"] = "%s has been added to the Quick-Vendor whitelist for all characters.";
L["ITEM_ADDED_TO_LOCAL_WHITELIST"] = "%s has been added to the Quick-Vendor whitelist for the current character only.";
L["DELETE_SELECTED"] = "Delete selected";
L["RESET_TO_DEFAULT"] = "Reset to default";
L["CLEAR_ALL"] = "Clear all";
L["CONFIRM_RESET_BLACKLIST"] = "Do you want to reset the Quick-Vendor blacklist to default values?";
L["CONFIRM_CLEAR_GLOBAL_WHITELIST"] = "Do you want to clear the account-wide Quick-Vendor whitelist?";
L["CONFIRM_CLEAR_LOCAL_WHITELIST"] = "Do you want to clear the Quick-Vendor whitelist for this character?";
L["UNKNOWN_ITEM"] = "Unknown Item";
L["BASIC_SETTINGS"] = "Basic Settings";

-- ***** About page strings *****
L["ABOUT"] = "About";
L["LABEL_AUTHOR"] = "Author";
L["LABEL_EMAIL"] = "Email";
L["LABEL_HOSTS"] = "Download Site(s)";

L["COPYRIGHT"] = "©2012, All rights reserved.";


-- Standalone configuration window
L["STANDALONE_CONFIG_TITLE"] = "Standalone Configuration";
L["STANDALONE_CATEGORIES"] = "CATEGORIES";
L["STANDALONE_MERCHANT_LAYOUT"] = "Merchant Layout";
L["STANDALONE_PAGE_SIZE_DESC"] = "Choose how many items are shown on each merchant page.";
L["STANDALONE_PAGE_10"] = "Blizzard 10";
L["STANDALONE_INTERFACE"] = "Interface";
L["STANDALONE_SCALE"] = "Merchant UI Scale";
L["STANDALONE_FILTERING"] = "Merchant Filtering";
L["STANDALONE_FILTER_DESC"] = "These are the same merchant filters used by ExtVendor's in-game Filter menu.";
L["STANDALONE_HIDE_UNUSABLE"] = "Hide unusable items";
L["STANDALONE_HIDE_UNUSABLE_TT"] = "Filters items your character cannot use.";
L["STANDALONE_HIDE_FILTERED_TT"] = "Completely removes filtered items instead of only dimming them.";
L["STANDALONE_HIDE_KNOWN_TT"] = "Filters recipes and similar items that are already known.";
L["STANDALONE_FILTER_PURCHASED_TT"] = "Filters recipes that are already present in your bags.";
L["STANDALONE_FILTER_SUBOPTIMAL_TT"] = "Filters armor types that are below the optimal armor type for your class.";
L["STANDALONE_FILTER_MENU"] = "Vendor Filter Menu";
L["STANDALONE_FILTER_MENU_DESC"] = "Quality and equipment-slot filters remain available directly from the Filter button on the merchant window.";
L["STANDALONE_QUICKVENDOR_RULES"] = "Quick Vendor Rules";
L["STANDALONE_QUICKVENDOR_DESC"] = "Choose which additional categories Quick Vendor may include. Protected high-quality items remain protected.";
L["STANDALONE_LISTS_DESC"] = "Manage the permanent blacklist and global/character whitelists in the existing item-list editor.";
L["STANDALONE_LISTS_SAFETY"] = "Blacklist entries are never sold. Whitelists only affect items that pass ExtVendor's safety checks.";
L["STANDALONE_BUILD"] = "Fork build";
L["STANDALONE_ORIGINAL"] = "Original addon";
L["STANDALONE_MAINTAINER"] = "Maintainer";
L["STANDALONE_ACCESS"] = "Quick-Vendor Lists";
L["STANDALONE_ACCESS_DESC"] = "Manage the Quick-Vendor allow and block lists here. Use /evui, /evconfig, or /evcfg to open settings; /evui stop is an emergency way to exit selector move mode.";
L["STANDALONE_SLASH"] = "Commands: /evui, /evconfig, /evcfg; /evui stop cancels selector movement";
L["STANDALONE_DRAG_HINT"] = "Drag the window to move it.\nPress Esc to close.";
L["STANDALONE_RESET_DEFAULTS"] = "Reset Defaults";
L["STANDALONE_RESET_CONFIRM"] = "Reset all ExtVendor configuration options to their defaults?\n\nBlacklist and whitelist contents will not be changed.";


L["STANDALONE_SELECTORS"] = "Vendor Selectors";
L["STANDALONE_SELECTORS_DESC"] = "Show a compact 10 / 20 / 30 / 40 selector above the merchant window. The strip works with the default 10-item layout too.";
L["STANDALONE_SELECTOR_ENABLE"] = "Enable selector strip";
L["STANDALONE_SELECTOR_ENABLE_TT"] = "Shows a compact page-size selector above the merchant window.";
L["STANDALONE_SELECTOR_MOVE"] = "Move Selectors";
L["STANDALONE_SELECTOR_STOP_MOVE"] = "Stop Moving";
L["STANDALONE_SELECTOR_RESET_POS"] = "Reset Position";
L["STANDALONE_SELECTOR_SIZE"] = "Size Preset";
L["STANDALONE_SELECTOR_SIZE_COMPACT"] = "Compact";
L["STANDALONE_SELECTOR_SIZE_NORMAL"] = "Normal";
L["STANDALONE_SELECTOR_SIZE_LARGE"] = "Large";
L["STANDALONE_SELECTOR_BG"] = "Background Layer";
L["STANDALONE_SELECTOR_BG_COLOR"] = "Background Color";
L["STANDALONE_SELECTOR_BG_ALPHA"] = "Background Transparency";
L["STANDALONE_SELECTOR_BG_CONTRAST"] = "Background Contrast";
L["STANDALONE_SELECTOR_TEXT"] = "Number Styling";
L["STANDALONE_SELECTOR_TEXT_NORMAL"] = "Normal Number Color";
L["STANDALONE_SELECTOR_TEXT_ACTIVE"] = "Active Number Color";
L["STANDALONE_SELECTOR_TEXT_HOVER"] = "Hover Number Color";
L["STANDALONE_SELECTOR_TEXT_ALPHA"] = "Number Transparency";
L["STANDALONE_SELECTOR_TEXT_CONTRAST"] = "Number Contrast";
L["STANDALONE_SELECTOR_RESET_STYLE"] = "Reset Selector Style";
L["STANDALONE_SELECTOR_PREVIEW_NOTE"] = "The active page-size button always keeps a stronger highlight for readability.";
L["SELECTOR_BUTTON_TT"] = "%d items per page";
L["SELECTOR_MOVE_OPEN_VENDOR"] = "Open a merchant before moving the selector strip.";
L["SELECTOR_MOVE_START"] = "Move mode is active. Drag the selector strip to reposition it, then release to save. Click Stop Moving in this window to exit move mode at any time.";
L["SELECTOR_MOVE_DONE"] = "Move mode stopped. Selector strip position saved.";
L["SELECTOR_MOVE_HINT"] = "Drag to move";

L["STANDALONE_SELECTOR_REMEMBER_POSITION"] = "Remember position per item count";
L["STANDALONE_SELECTOR_REMEMBER_POSITION_TT"] = "When enabled, 10, 20, 30, and 40 items per page each keep their own saved on-screen selector position. Switching the item count returns the strip to that count's last position instead of reusing one shared position. A count gets its first saved position the first time it is used. Turn this off to use one shared position for every count. Off by default.";
L["STANDALONE_SELECTOR_MOVE_DESC"] = "Click Move Selectors, drag the strip, then release. Click Stop Moving here to exit move mode; closing this window also exits move mode.";

L["SELECTOR_MOVE_ENABLE_FIRST"] = "Enable the selector strip before moving it.";
L["SELECTOR_MOVE_ALREADY_OFF"] = "Selector move mode is already off.";

end
