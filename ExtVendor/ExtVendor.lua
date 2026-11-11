EXTVENDOR_VERSION = GetAddOnMetadata("ExtVendor", "X-Fork-Version") or GetAddOnMetadata("ExtVendor", "Version");
EXTVENDOR_VERSION_ID = 10505;
-- The merchant grid is built for the largest supported size. The user's
-- selected page size controls how many of these buttons are shown/used.
EXTVENDOR_ITEMS_PER_SUBPAGE = 10;
EXTVENDOR_MAX_ITEMS_PER_PAGE = 40;
EXTVENDOR_CURRENT_ITEMS_PER_PAGE = 10;
EXTVENDOR_SUBPAGES_PER_PAGE = 1;
MERCHANT_ITEMS_PER_PAGE = EXTVENDOR_CURRENT_ITEMS_PER_PAGE;
EXTVENDOR_HOOKS = {};
EXTVENDOR_DATA = {};
EXTVENDOR_PROFILE = "";
EXTVENDOR_SELECTED_QUALITY = 0;
EXTVENDOR_SPECIFIC_QUALITY = false;
EXTVENDOR_SELECTOR_FRAME = nil;

local L = LibStub("AceLocale-3.0"):GetLocale("ExtVendor", true);

local EXTVENDOR_DUMMY;
local EXTVENDOR_SELECTOR_DEFAULT_OFFSET_X = 0;
local EXTVENDOR_SELECTOR_DEFAULT_OFFSET_Y = 8;
local EXTVENDOR_SELECTOR_THEMES = {
    compact = { buttonWidth = 34, buttonHeight = 18, spacing = 4, padding = 4, font = "GameFontNormalSmall" },
    normal = { buttonWidth = 40, buttonHeight = 20, spacing = 5, padding = 5, font = "GameFontNormalSmall" },
    large = { buttonWidth = 48, buttonHeight = 24, spacing = 6, padding = 6, font = "GameFontNormal" },
};
local EXTVENDOR_NUM_PAGES = 1;
local SLOT_FILTER_INDEX = 0;

EXTVENDOR_ARMOR_RANKS = {
    [L["ARMOR_CLOTH"]] = 1,
    [L["ARMOR_LEATHER"]] = 2,
    [L["ARMOR_MAIL"]] = 3,
    [L["ARMOR_PLATE"]] = 4,
};

local SLOT_FILTERS = {
    [1] = {"INVTYPE_HEAD", "INVTYPE_SHOULDER", "INVTYPE_CLOAK", "INVTYPE_CHEST", "INVTYPE_ROBE", "INVTYPE_WRIST", "INVTYPE_HAND", "INVTYPE_WAIST", "INVTYPE_LEGS", "INVTYPE_FEET"},
    [2] = {"INVTYPE_HEAD"},
    [3] = {"INVTYPE_SHOULDER"},
    [4] = {"INVTYPE_CLOAK"},
    [5] = {"INVTYPE_CHEST", "INVTYPE_ROBE"},
    [6] = {"INVTYPE_WRIST"},
    [7] = {"INVTYPE_HAND"},
    [8] = {"INVTYPE_WAIST"},
    [9] = {"INVTYPE_LEGS"},
    [10] = {"INVTYPE_FEET"},

    [20] = {"INVTYPE_NECK", "INVTYPE_BODY", "INVTYPE_TABARD", "INVTYPE_FINGER", "INVTYPE_TRINKET"},
    [21] = {"INVTYPE_NECK"},
    [22] = {"INVTYPE_BODY"},
    [23] = {"INVTYPE_TABARD"},
    [24] = {"INVTYPE_FINGER"},
    [25] = {"INVTYPE_TRINKET"},

    [30] = {"INVTYPE_WEAPON", "INVTYPE_WEAPONMAINHAND", "INVTYPE_WEAPONTWOHAND", "INVTYPE_WEAPONOFFHAND", "INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT"},
    [31] = {"INVTYPE_WEAPON", "INVTYPE_WEAPONMAINHAND"},
    [32] = {"INVTYPE_WEAPONTWOHAND"},
    [33] = {"INVTYPE_WEAPONOFFHAND"},
    [34] = {"INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT"},

    [40] = {"INVTYPE_HOLDABLE", "INVTYPE_SHIELD"},
    [41] = {"INVTYPE_HOLDABLE"},
    [42] = {"INVTYPE_SHIELD"},
};

--========================================
-- Initial load routine
--========================================
function ExtVendor_OnLoad(self)

    ExtVendor_RebuildMerchantFrame();

    ExtVendor_UpdateButtonPositions();

    EXTVENDOR_HOOKS["MerchantFrame_UpdateMerchantInfo"] = MerchantFrame_UpdateMerchantInfo;
    MerchantFrame_UpdateMerchantInfo = ExtVendor_UpdateMerchantInfo;
    EXTVENDOR_HOOKS["MerchantFrame_UpdateBuybackInfo"] = MerchantFrame_UpdateBuybackInfo;
    MerchantFrame_UpdateBuybackInfo = ExtVendor_UpdateBuybackInfo;

    MerchantFrame:HookScript("OnShow", ExtVendor_OnShow);
    MerchantFrame:HookScript("OnHide", ExtVendor_OnHide);

    self:RegisterEvent("ADDON_LOADED");

    SLASH_EXTVENDOR1 = "/evui";
    SlashCmdList["EXTVENDOR"] = ExtVendor_CommandHandler;

end

--========================================
-- Hooked merchant frame OnShow
--========================================
function ExtVendor_OnShow(self)

    MerchantFrameSearchBox:SetText("");
 --[[    if (EXTVENDOR_DATA['config']['stockfilter_defall']) then
        SetMerchantFilter(LE_LOOT_FILTER_ALL);
    end ]]
    ExtVendor_SetMinimumQuality(0);
    ExtVendor_SetSlotFilter(0);
    ExtVendor_UpdateSelectorStrip();
end

--========================================
-- Hooked merchant frame OnHide
--========================================
function ExtVendor_OnHide(self)

    CloseDropDownMenus();
    if (EXTVENDOR_SELECTOR_FRAME) then
        EXTVENDOR_SELECTOR_FRAME:Hide();
        ExtVendor_EndSelectorMove(true);
    end

end

--========================================
-- Event handler
--========================================
function ExtVendor_OnEvent(self, event, ...)
    
    if (event == "ADDON_LOADED") then
        local arg1 = ...;
        if (arg1 == "ExtVendor") then
            ExtVendor_Setup();
        end
    end

end

--========================================
-- Post-load setup
--========================================
function ExtVendor_Setup()

    EXTVENDOR_PROFILE = GetRealmName() .. "." .. UnitName("player");

    local version = ExtVendor_CheckSetting("version", EXTVENDOR_VERSION_ID);

    EXTVENDOR_DATA['config']['version'] = EXTVENDOR_VERSION_ID;

    ExtVendor_CheckSetting("usable_items", false);
    ExtVendor_CheckSetting("hide_filtered", false);
    ExtVendor_CheckSetting("optimal_armor", false);
    ExtVendor_CheckSetting("show_suboptimal_armor", false);
    ExtVendor_CheckSetting("hide_known_recipes", false);
    ExtVendor_CheckSetting("stockfilter_defall", false);
    ExtVendor_CheckSetting("show_load_message", false);
    ExtVendor_CheckSetting("mousewheel_paging", true);
    ExtVendor_CheckSetting("enable_quickvendor", true);
    ExtVendor_CheckSetting("scale", 1);
    ExtVendor_CheckSetting("filter_purchased_recipes", true);
    ExtVendor_CheckSetting("items_per_page", 10);
    ExtVendor_CheckSetting("show_selector_strip", true);
    ExtVendor_CheckSetting("selector_size", "normal");
    ExtVendor_CheckSetting("selector_offset_x", EXTVENDOR_SELECTOR_DEFAULT_OFFSET_X);
    ExtVendor_CheckSetting("selector_offset_y", EXTVENDOR_SELECTOR_DEFAULT_OFFSET_Y);
    ExtVendor_CheckSetting("selector_remember_position_by_count", false);
    if (type(EXTVENDOR_DATA['config']['selector_positions_by_count']) ~= "table") then
        EXTVENDOR_DATA['config']['selector_positions_by_count'] = {};
    end
    ExtVendor_CheckSetting("selector_bg_r", 0.05);
    ExtVendor_CheckSetting("selector_bg_g", 0.05);
    ExtVendor_CheckSetting("selector_bg_b", 0.06);
    ExtVendor_CheckSetting("selector_bg_alpha", 0.88);
    ExtVendor_CheckSetting("selector_bg_contrast", 1.0);
    ExtVendor_CheckSetting("selector_text_alpha", 1.0);
    ExtVendor_CheckSetting("selector_text_contrast", 1.0);
    ExtVendor_CheckSetting("selector_text_normal_r", 0.82);
    ExtVendor_CheckSetting("selector_text_normal_g", 0.84);
    ExtVendor_CheckSetting("selector_text_normal_b", 0.88);
    ExtVendor_CheckSetting("selector_text_active_r", 1.0);
    ExtVendor_CheckSetting("selector_text_active_g", 0.82);
    ExtVendor_CheckSetting("selector_text_active_b", 0.18);
    ExtVendor_CheckSetting("selector_text_hover_r", 1.0);
    ExtVendor_CheckSetting("selector_text_hover_g", 0.93);
    ExtVendor_CheckSetting("selector_text_hover_b", 0.50);

    -- Only support the sizes exposed in the options panel.
    local savedItemsPerPage = EXTVENDOR_DATA['config']['items_per_page'];
    if (savedItemsPerPage ~= 10 and savedItemsPerPage ~= 20 and savedItemsPerPage ~= 30 and savedItemsPerPage ~= 40) then
        savedItemsPerPage = 10;
        EXTVENDOR_DATA['config']['items_per_page'] = 10;
    end
    ExtVendor_ApplyItemsPerPage(savedItemsPerPage);

    ExtVendor_CheckSetting("quickvendor_suboptimal", false);
    ExtVendor_CheckSetting("quickvendor_alreadyknown", false);
    ExtVendor_CheckSetting("quickvendor_unusable", false);
    ExtVendor_CheckSetting("quickvendor_whitegear", false);

    if (EXTVENDOR_DATA['config']['show_load_message']) then
        ExtVendor_Message(string.format(L["LOADED_MESSAGE"], EXTVENDOR_VERSION));
    end

    -- initialize the customizable blacklist
    if (not EXTVENDOR_DATA['quickvendor_blacklist']) then
        EXTVENDOR_DATA['quickvendor_blacklist'] = {};
        for i, itemID in ipairs(EXTVENDOR_QUICKVENDOR_DEFAULT_BLACKLIST) do
            EXTVENDOR_DATA['quickvendor_blacklist'][i] = itemID;
        end
    end
    -- initialize global whitelist
    if (not EXTVENDOR_DATA['quickvendor_whitelist']) then
        EXTVENDOR_DATA['quickvendor_whitelist'] = {};
    end

    if (not EXTVENDOR_DATA[EXTVENDOR_PROFILE]) then
        EXTVENDOR_DATA[EXTVENDOR_PROFILE] = {};
    end

    -- initialize per-character whitelist
    if (not EXTVENDOR_DATA[EXTVENDOR_PROFILE]['quickvendor_whitelist']) then
        EXTVENDOR_DATA[EXTVENDOR_PROFILE]['quickvendor_whitelist'] = {};
    end

    ExtVendor_UpdateScale();
    ExtVendor_UpdateMouseScrolling();
    ExtVendor_UpdateQuickVendorButtonVisibility();
    ExtVendor_UpdateSelectorStrip();

end

local function ExtVendor_Clamp(value, low, high)
    if (value < low) then return low; end
    if (value > high) then return high; end
    return value;
end

local function ExtVendor_ApplyContrast(r, g, b, contrast)
    contrast = tonumber(contrast) or 1;
    return ExtVendor_Clamp(r * contrast, 0, 1), ExtVendor_Clamp(g * contrast, 0, 1), ExtVendor_Clamp(b * contrast, 0, 1);
end

local function ExtVendor_GetSelectorConfig()
    if (not EXTVENDOR_DATA or not EXTVENDOR_DATA['config']) then return nil; end
    return EXTVENDOR_DATA['config'];
end

local function ExtVendor_GetSelectorSizeInfo()
    local cfg = ExtVendor_GetSelectorConfig();
    local preset = cfg and cfg['selector_size'] or 'normal';
    return EXTVENDOR_SELECTOR_THEMES[preset] or EXTVENDOR_SELECTOR_THEMES['normal'];
end

local function ExtVendor_SaveSelectorScreenPosition(count)
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg or not EXTVENDOR_SELECTOR_FRAME or not UIParent) then return; end
    if (type(cfg['selector_positions_by_count']) ~= "table") then
        cfg['selector_positions_by_count'] = {};
    end
    if ((EXTVENDOR_SELECTOR_FRAME:GetWidth() or 0) <= 0 or (EXTVENDOR_SELECTOR_FRAME:GetHeight() or 0) <= 0) then return; end
    local frameX, frameY = EXTVENDOR_SELECTOR_FRAME:GetCenter();
    local parentX, parentY = UIParent:GetCenter();
    if (not frameX or not frameY or not parentX or not parentY) then return; end
    count = count or EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10;
    cfg['selector_positions_by_count'][count] = {
        x = frameX - parentX,
        y = frameY - parentY,
    };
end

function ExtVendor_UpdateSelectorStripPosition()
    if (not EXTVENDOR_SELECTOR_FRAME or not MerchantFrame or not UIParent) then return; end
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg) then return; end

    local count = EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10;
    local savedPositions = cfg['selector_positions_by_count'];
    local savedPosition = type(savedPositions) == "table" and savedPositions[count] or nil;

    EXTVENDOR_SELECTOR_FRAME:ClearAllPoints();
    if (cfg['selector_remember_position_by_count'] and savedPosition and savedPosition.x and savedPosition.y) then
        EXTVENDOR_SELECTOR_FRAME:SetPoint("CENTER", UIParent, "CENTER", savedPosition.x, savedPosition.y);
    else
        EXTVENDOR_SELECTOR_FRAME:SetPoint("BOTTOM", MerchantFrame, "TOP", cfg['selector_offset_x'] or EXTVENDOR_SELECTOR_DEFAULT_OFFSET_X, cfg['selector_offset_y'] or EXTVENDOR_SELECTOR_DEFAULT_OFFSET_Y);
        if (cfg['selector_remember_position_by_count'] and MerchantFrame:IsShown()) then
            -- First time this page size is used, preserve its current on-screen position.
            ExtVendor_SaveSelectorScreenPosition(count);
        end
    end
end

function ExtVendor_EndSelectorMove(silent)
    if (not EXTVENDOR_SELECTOR_FRAME) then return; end
    EXTVENDOR_SELECTOR_FRAME.isMoveMode = false;
    EXTVENDOR_SELECTOR_FRAME:StopMovingOrSizing();
    EXTVENDOR_SELECTOR_FRAME:EnableMouse(false);
    EXTVENDOR_SELECTOR_FRAME:RegisterForDrag();
    if (EXTVENDOR_SELECTOR_FRAME.moveOverlay) then
        EXTVENDOR_SELECTOR_FRAME.moveOverlay:Hide();
    end
    if (EXTVENDOR_SELECTOR_FRAME.moveText) then
        EXTVENDOR_SELECTOR_FRAME.moveText:Hide();
    end
    if (not silent) then
        ExtVendor_Message(L["SELECTOR_MOVE_DONE"] or "Selector position saved.");
    end
    ExtVendor_UpdateSelectorStrip();
    if (ExtVendorStandaloneConfig_Refresh) then
        ExtVendorStandaloneConfig_Refresh();
    end
end

function ExtVendor_BeginSelectorMove()
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg) then return; end
    if (not MerchantFrame or not MerchantFrame:IsShown()) then
        ExtVendor_Message(L["SELECTOR_MOVE_OPEN_VENDOR"] or "Open a merchant before moving the selector strip.");
        return;
    end
    if (cfg['show_selector_strip'] == false) then
        ExtVendor_Message(L["SELECTOR_MOVE_ENABLE_FIRST"] or "Enable the selector strip before moving it.");
        return;
    end
    ExtVendor_CreateSelectorStrip();
    if (not EXTVENDOR_SELECTOR_FRAME) then return; end

    EXTVENDOR_SELECTOR_FRAME.isMoveMode = true;
    EXTVENDOR_SELECTOR_FRAME:EnableMouse(true);
    EXTVENDOR_SELECTOR_FRAME:RegisterForDrag("LeftButton");
    if (EXTVENDOR_SELECTOR_FRAME.moveOverlay) then
        EXTVENDOR_SELECTOR_FRAME.moveOverlay:Show();
    end
    if (EXTVENDOR_SELECTOR_FRAME.moveText) then
        EXTVENDOR_SELECTOR_FRAME.moveText:Show();
    end
    ExtVendor_Message(L["SELECTOR_MOVE_START"] or "Drag the selector strip above the merchant, then release to save its position.");
    ExtVendor_UpdateSelectorStrip();
end

function ExtVendor_ResetSelectorPosition()
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg) then return; end
    cfg['selector_offset_x'] = EXTVENDOR_SELECTOR_DEFAULT_OFFSET_X;
    cfg['selector_offset_y'] = EXTVENDOR_SELECTOR_DEFAULT_OFFSET_Y;
    cfg['selector_positions_by_count'] = {};
    ExtVendor_UpdateSelectorStripPosition();
    ExtVendor_UpdateSelectorStrip();
end

function ExtVendor_SetSelectorRememberPositionByCount(enabled)
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg) then return; end
    cfg['selector_remember_position_by_count'] = enabled and true or false;
    if (cfg['selector_remember_position_by_count'] and MerchantFrame and MerchantFrame:IsShown()) then
        ExtVendor_SaveSelectorScreenPosition(EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10);
    end
    ExtVendor_UpdateSelectorStripPosition();
    ExtVendor_UpdateSelectorStrip();
end

function ExtVendor_SetSelectorSizePreset(preset)
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg) then return; end
    if (preset ~= 'compact' and preset ~= 'normal' and preset ~= 'large') then
        preset = 'normal';
    end
    cfg['selector_size'] = preset;
    ExtVendor_UpdateSelectorStrip();
end

function ExtVendor_CreateSelectorStrip()
    if (EXTVENDOR_SELECTOR_FRAME) then return EXTVENDOR_SELECTOR_FRAME; end

    local frame = CreateFrame("Frame", "ExtVendorPageSizeSelector", MerchantFrame);
    frame:SetFrameStrata("HIGH");
    frame:SetToplevel(true);
    frame:SetMovable(true);
    frame:SetClampedToScreen(true);
    frame:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 10,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    });
    frame:SetBackdropColor(0.04, 0.04, 0.05, 0.9);
    frame:SetBackdropBorderColor(0.25, 0.25, 0.28, 1);
    frame:SetScript("OnDragStart", function(self)
        if (self.isMoveMode) then
            self:StartMoving();
        end
    end);
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing();
        local cfg = ExtVendor_GetSelectorConfig();
        if (cfg and MerchantFrame and self:GetLeft() and self:GetBottom() and MerchantFrame:GetLeft() and MerchantFrame:GetTop()) then
            local selectorCenter = self:GetLeft() + (self:GetWidth() * 0.5);
            local merchantCenter = MerchantFrame:GetLeft() + (MerchantFrame:GetWidth() * 0.5);
            cfg['selector_offset_x'] = selectorCenter - merchantCenter;
            cfg['selector_offset_y'] = self:GetBottom() - MerchantFrame:GetTop();
            if (cfg['selector_remember_position_by_count']) then
                ExtVendor_SaveSelectorScreenPosition(EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10);
            end
        end
        ExtVendor_EndSelectorMove();
        if (ExtVendorStandaloneConfig_Refresh) then
            ExtVendorStandaloneConfig_Refresh();
        end
    end);

    local moveOverlay = frame:CreateTexture(nil, "ARTWORK");
    moveOverlay:SetTexture(0, 0, 0, 0.35);
    moveOverlay:SetAllPoints(frame);
    moveOverlay:Hide();
    frame.moveOverlay = moveOverlay;

    local moveText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall");
    moveText:SetPoint("CENTER", frame, "CENTER", 0, 0);
    moveText:SetText(L["SELECTOR_MOVE_HINT"] or "Drag to move");
    moveText:SetTextColor(1, 0.9, 0.35);
    moveText:Hide();
    frame.moveText = moveText;

    frame.buttons = {};
    local labels = {10, 20, 30, 40};
    for i = 1, 4 do
        local btn = CreateFrame("Button", "ExtVendorPageSizeSelectorButton" .. labels[i], frame);
        btn.sizeValue = labels[i];
        btn:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        });
        btn:SetScript("OnClick", function(self)
            ExtVendor_ApplyItemsPerPage(self.sizeValue);
            if (ExtVendorStandaloneConfig_Refresh) then
                ExtVendorStandaloneConfig_Refresh();
            end
            PlaySound("igMainMenuOptionCheckBoxOn");
        end);
        btn:SetScript("OnEnter", function(self)
            if (self:GetParent().isMoveMode) then return; end
            self.hovering = true;
            ExtVendor_UpdateSelectorStrip();
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT");
            GameTooltip:SetText(string.format(L["SELECTOR_BUTTON_TT"] or "%d items per page", self.sizeValue), 1, 0.82, 0, 1, true);
            GameTooltip:Show();
        end);
        btn:SetScript("OnLeave", function(self)
            self.hovering = false;
            ExtVendor_UpdateSelectorStrip();
            GameTooltip:Hide();
        end);

        local fs = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall");
        fs:SetPoint("CENTER", btn, "CENTER", 0, 0);
        fs:SetText(tostring(labels[i]));
        btn.text = fs;
        frame.buttons[i] = btn;
    end

    EXTVENDOR_SELECTOR_FRAME = frame;
    ExtVendor_UpdateSelectorStripPosition();
    ExtVendor_UpdateSelectorStrip();
    return frame;
end

function ExtVendor_UpdateSelectorStrip()
    local cfg = ExtVendor_GetSelectorConfig();
    if (not cfg or not MerchantFrame) then return; end
    local frame = ExtVendor_CreateSelectorStrip();
    if (not frame) then return; end

    if (cfg['show_selector_strip'] == false or not MerchantFrame:IsShown()) then
        frame:Hide();
        return;
    end

    local sizeInfo = ExtVendor_GetSelectorSizeInfo();
    local count = EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10;

    local bgR, bgG, bgB = ExtVendor_ApplyContrast(cfg['selector_bg_r'] or 0.05, cfg['selector_bg_g'] or 0.05, cfg['selector_bg_b'] or 0.06, cfg['selector_bg_contrast'] or 1);
    local normalR, normalG, normalB = ExtVendor_ApplyContrast(cfg['selector_text_normal_r'] or 0.82, cfg['selector_text_normal_g'] or 0.84, cfg['selector_text_normal_b'] or 0.88, cfg['selector_text_contrast'] or 1);
    local activeR, activeG, activeB = ExtVendor_ApplyContrast(cfg['selector_text_active_r'] or 1.0, cfg['selector_text_active_g'] or 0.82, cfg['selector_text_active_b'] or 0.18, cfg['selector_text_contrast'] or 1);
    local hoverR, hoverG, hoverB = ExtVendor_ApplyContrast(cfg['selector_text_hover_r'] or 1.0, cfg['selector_text_hover_g'] or 0.93, cfg['selector_text_hover_b'] or 0.50, cfg['selector_text_contrast'] or 1);
    local textAlpha = ExtVendor_Clamp(cfg['selector_text_alpha'] or 1, 0.15, 1);
    local bgAlpha = ExtVendor_Clamp(cfg['selector_bg_alpha'] or 0.88, 0.15, 1);
    local contrast = cfg['selector_bg_contrast'] or 1;
    local borderR, borderG, borderB = ExtVendor_ApplyContrast(0.35, 0.30, 0.18, contrast + 0.10);

    local width = (sizeInfo.padding * 2) + (sizeInfo.buttonWidth * 4) + (sizeInfo.spacing * 3);
    local height = (sizeInfo.padding * 2) + sizeInfo.buttonHeight;
    frame:SetWidth(width);
    frame:SetHeight(height);
    frame:SetBackdropColor(bgR, bgG, bgB, bgAlpha);
    if (frame.isMoveMode) then
        frame:SetBackdropBorderColor(0.22, 0.80, 0.25, 1);
    else
        frame:SetBackdropBorderColor(borderR, borderG, borderB, 1);
    end

    for i = 1, 4 do
        local btn = frame.buttons[i];
        btn:ClearAllPoints();
        btn:SetWidth(sizeInfo.buttonWidth);
        btn:SetHeight(sizeInfo.buttonHeight);
        if (i == 1) then
            btn:SetPoint("LEFT", frame, "LEFT", sizeInfo.padding, 0);
        else
            btn:SetPoint("LEFT", frame.buttons[i - 1], "RIGHT", sizeInfo.spacing, 0);
        end
        btn.text:SetFontObject(_G[sizeInfo.font] or GameFontNormalSmall);

        local active = (btn.sizeValue == count);
        if (active) then
            btn:SetBackdropColor(0.18, 0.13, 0.05, 0.95);
            btn:SetBackdropBorderColor(activeR, activeG, activeB, 1);
            btn.text:SetTextColor(activeR, activeG, activeB, textAlpha);
        elseif (btn.hovering and not frame.isMoveMode) then
            btn:SetBackdropColor(bgR * 1.2, bgG * 1.2, bgB * 1.2, math.min(1, bgAlpha));
            btn:SetBackdropBorderColor(hoverR, hoverG, hoverB, 0.95);
            btn.text:SetTextColor(hoverR, hoverG, hoverB, textAlpha);
        else
            btn:SetBackdropColor(0.08, 0.085, 0.095, 0.92);
            btn:SetBackdropBorderColor(borderR * 0.8, borderG * 0.8, borderB * 0.8, 0.95);
            btn.text:SetTextColor(normalR, normalG, normalB, textAlpha);
        end
        btn:SetEnabled(not frame.isMoveMode);
    end

    ExtVendor_UpdateSelectorStripPosition();
    frame:Show();
end

--========================================
-- Check configuration setting, and
-- initialize with default value if not
-- present
--========================================
function ExtVendor_CheckSetting(field, default)

    if (not EXTVENDOR_DATA['config']) then
        EXTVENDOR_DATA['config'] = {};
    end
    if (EXTVENDOR_DATA['config'][field] == nil) then
        EXTVENDOR_DATA['config'][field] = default;
    end
    return EXTVENDOR_DATA['config'][field];
end

--========================================
-- Restore the stock Wrath merchant item anchors.
-- Used only by Blizzard Default (10) mode.
--========================================
function ExtVendor_RestoreBlizzardMerchantItemPositions()
    local btn;

    for i = 1, EXTVENDOR_MAX_ITEMS_PER_PAGE, 1 do
        btn = _G["MerchantItem" .. i];
        if (btn) then
            btn:ClearAllPoints();
            if (i > 12) then
                btn:Hide();
            end
        end
    end

    MerchantItem1:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 24, -80);
    MerchantItem2:SetPoint("TOPLEFT", MerchantItem1, "TOPRIGHT", 12, 0);
    MerchantItem3:SetPoint("TOPLEFT", MerchantItem1, "BOTTOMLEFT", 0, -8);
    MerchantItem4:SetPoint("TOPLEFT", MerchantItem3, "TOPRIGHT", 12, 0);
    MerchantItem5:SetPoint("TOPLEFT", MerchantItem3, "BOTTOMLEFT", 0, -8);
    MerchantItem6:SetPoint("TOPLEFT", MerchantItem5, "TOPRIGHT", 12, 0);
    MerchantItem7:SetPoint("TOPLEFT", MerchantItem5, "BOTTOMLEFT", 0, -8);
    MerchantItem8:SetPoint("TOPLEFT", MerchantItem7, "TOPRIGHT", 12, 0);
    MerchantItem9:SetPoint("TOPLEFT", MerchantItem7, "BOTTOMLEFT", 0, -8);
    MerchantItem10:SetPoint("TOPLEFT", MerchantItem9, "TOPRIGHT", 12, 0);
    MerchantItem11:SetPoint("TOPLEFT", MerchantItem9, "BOTTOMLEFT", 0, -15);
    MerchantItem12:SetPoint("TOPLEFT", MerchantItem11, "TOPRIGHT", 12, 0);

    -- ExtVendor colors merchant names by quality in expanded mode. Reset the
    -- stock frames to Blizzard's normal font color before using stock updates.
    for i = 1, 12, 1 do
        local name = _G["MerchantItem" .. i .. "Name"];
        if (name) then
            if (NORMAL_FONT_COLOR) then
                name:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b);
            else
                name:SetTextColor(1, 0.82, 0);
            end
        end
    end
end

--========================================
-- Show/hide ExtVendor-only merchant controls.
--========================================
function ExtVendor_SetExtendedMerchantControlsVisible(visible)
    if (MerchantFrameSearchBox) then
        if (visible) then MerchantFrameSearchBox:Show(); else MerchantFrameSearchBox:Hide(); end
    end
    if (MerchantFrameFilterButton) then
        if (visible) then MerchantFrameFilterButton:Show(); else MerchantFrameFilterButton:Hide(); end
    end
    if (MerchantFrameHiddenText) then
        if (visible) then MerchantFrameHiddenText:Show(); else MerchantFrameHiddenText:Hide(); end
    end

    if (visible) then
        if (MerchantFrameSellJunkButton and EXTVENDOR_DATA and EXTVENDOR_DATA['config']) then
            ExtVendor_UpdateQuickVendorButtonVisibility();
        end
    elseif (MerchantFrameSellJunkButton) then
        MerchantFrameSellJunkButton:Hide();
    end
end

--========================================
-- Rearrange item slot positions
--========================================
function ExtVendor_UpdateButtonPositions(isBuyBack)

    local btn;
    local vertSpacing;
    local horizSpacing;
    local currentItems = EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10;

    if (isBuyBack) then
        vertSpacing = -30;
        horizSpacing = 50;
    else
        vertSpacing = -16;
        horizSpacing = 12;
    end

    for i = 1, EXTVENDOR_MAX_ITEMS_PER_PAGE, 1 do
        btn = _G["MerchantItem" .. i];
        if (btn) then
            btn:ClearAllPoints();
            if (isBuyBack) then
                if (i > BUYBACK_ITEMS_PER_PAGE) then
                    btn:Hide();
                else
                    btn:Show();
                    if (i == 1) then
                        btn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 64, -105);
                    else
                        if ((i % 3) == 1) then
                            btn:SetPoint("TOPLEFT", _G["MerchantItem" .. (i - 3)], "BOTTOMLEFT", 0, vertSpacing);
                        else
                            btn:SetPoint("TOPLEFT", _G["MerchantItem" .. (i - 1)], "TOPRIGHT", horizSpacing, 0);
                        end
                    end
                end
            else
                if (i <= currentItems) then
                    btn:Show();
                else
                    btn:Hide();
                end
                if ((i % EXTVENDOR_ITEMS_PER_SUBPAGE) == 1) then
                    if (i == 1) then
                        btn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 34, -79.5);
                    else
                        btn:SetPoint("TOPLEFT", _G["MerchantItem" .. (i - (EXTVENDOR_ITEMS_PER_SUBPAGE - 1))], "TOPRIGHT", 12, 0);
                    end
                else
                    if ((i % 2) == 1) then
                        btn:SetPoint("TOPLEFT", _G["MerchantItem" .. (i - 2)], "BOTTOMLEFT", 0, vertSpacing);
                    else
                        btn:SetPoint("TOPLEFT", _G["MerchantItem" .. (i - 1)], "TOPRIGHT", horizSpacing, 0);
                    end
                end
            end
        end
    end
end

--========================================
-- Show merchant page
--========================================
-- Hide item tooltips before merchant buttons are rebound, filtered, or hidden.
-- The stock merchant tooltip may otherwise keep showing the previously hovered item.
local function ExtVendor_HideStaleMerchantTooltip()
    local owner = GameTooltip:GetOwner();
    if (not owner) then return; end

    local ownerName = owner:GetName();
    if (ownerName and (string.match(ownerName, "^MerchantItem%d+") or string.match(ownerName, "^MerchantBuyBackItem"))) then
        GameTooltip:Hide();
    end
end

function ExtVendor_UpdateMerchantInfo()
    ExtVendor_HideStaleMerchantTooltip();

    if (EXTVENDOR_CURRENT_ITEMS_PER_PAGE == 10) then
        ExtVendor_RestoreBlizzardMerchantItemPositions();
        EXTVENDOR_HOOKS["MerchantFrame_UpdateMerchantInfo"]();
        return;
    end

    EXTVENDOR_HOOKS["MerchantFrame_UpdateMerchantInfo"]();
    ExtVendor_UpdateButtonPositions();

    -- set title and portrait
	MerchantNameText:SetText(UnitName("NPC"));
	SetPortraitTexture(MerchantFramePortrait, "NPC");

    -- locals
    local totalMerchantItems = GetMerchantNumItems();
    local visibleMerchantItems = 0;
    local indexes = {};
    local search = string.trim(MerchantFrameSearchBox:GetText());
	local name, texture, price, quantity, numAvailable, isUsable, extendedCost, r, g, b, notOptimal;
    local link, quality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemSellPrice, itemId;
    local isFiltered = false;
    local isBoP = false;
    local isKnown = false;
    local isDarkmoonReplica = false;
    local checkAlreadyKnown;
    local kc;
    local i, j;

    -- **************************************************
    --  Pre-check filtering if hiding filtered items
    -- **************************************************
    if (EXTVENDOR_DATA['config']['hide_filtered']) then
        visibleMerchantItems = 0;
        for i = 1, totalMerchantItems, 1 do
		    name, texture, price, quantity, numAvailable, isUsable, extendedCost = GetMerchantItemInfo(i);
            if (name) then
                isFiltered = false;
                isDarkmoonReplica = false;
                link = GetMerchantItemLink(i);
                quality = 1;
                isKnown = false;
                isBoP = false;

                -- check if item is a darkmoon faire replica
                if ((not isBoP) and (string.sub(name, 1, string.len(L["REPLICA"]) + 1) == (L["REPLICA"] .. " "))) then
                    isDarkmoonReplica = true;
                end
                -- get info from item link
                if (link) then
                    isBoP, isKnown = ExtVendor_GetExtendedItemInfo(link);
                    itemId = ExtVendor_GetItemID(link);
                    EXTVENDOR_DUMMY, EXTVENDOR_DUMMY, quality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, EXTVENDOR_DUMMY, itemSellPrice = GetItemInfo(link);
                end
                -- filter known recipes
                if (EXTVENDOR_DATA['config']['hide_known_recipes'] and isKnown) then
                    isFiltered = true;
                end
                -- filter purchased recipes
                if (EXTVENDOR_DATA['config']['filter_purchased_recipes']) then
                    if (itemType == L["ITEMTYPE_RECIPE"]) then
                        if (ExtVendor_HasItemInBags(itemId) > 0) then
                            isFiltered = true;
                        end
                    end
                end
                -- check search filter
                if (string.len(search) > 0) then
                    if (not string.find(string.lower(name), string.lower(search), 1, true)) then
                        isFiltered = true;
                    end
                end
                -- check quality filter
                if (EXTVENDOR_SELECTED_QUALITY > 0) then
                    if ((quality < EXTVENDOR_SELECTED_QUALITY) or ((quality > EXTVENDOR_SELECTED_QUALITY) and EXTVENDOR_SPECIFIC_QUALITY)) then
                        isFiltered = true;
                    end
                end
                -- check usability filter
                if (EXTVENDOR_DATA['config']['usable_items'] and (not isUsable) and (quality ~= 7) and (not isDarkmoonReplica)) then
                    isFiltered = true;
                end
                -- check optimal armor filter
                if (EXTVENDOR_DATA['config']['optimal_armor'] and (not EXTVENDOR_DATA['config']['show_suboptimal_armor'])) then
                    if ((quality ~= 7) and isUsable and (not isDarkmoonReplica)) then
                        if (not ExtVendor_IsOptimalArmor(itemType, itemSubType, itemEquipLoc)) then
                            isFiltered = true;
                        end
                    end
                end
                -- check slot filter
                if (SLOT_FILTER_INDEX > 0) then
                    if (SLOT_FILTERS[SLOT_FILTER_INDEX]) then
                        local validSlot = false;
                        for j, slot in pairs(SLOT_FILTERS[SLOT_FILTER_INDEX]) do
                            if (slot == itemEquipLoc) then
                                validSlot = true;
                            end
                        end
                        if (not validSlot) then
                            isFiltered = true;
                        end
                    end
                end
                -- ***** add item to list if not filtered *****
                if (not isFiltered) then
                    table.insert(indexes, i);
                    visibleMerchantItems = visibleMerchantItems + 1;
                end
            end
        end
    else
        -- no item hiding, add all items to list
        visibleMerchantItems = totalMerchantItems;
        for i = 1, totalMerchantItems, 1 do
            table.insert(indexes, i);
        end
    end

    -- validate current page shown
    if (MerchantFrame.page > math.max(1, math.ceil(visibleMerchantItems / EXTVENDOR_CURRENT_ITEMS_PER_PAGE))) then
        MerchantFrame.page = math.max(1, math.ceil(visibleMerchantItems / EXTVENDOR_CURRENT_ITEMS_PER_PAGE));
    end

    -- Show correct page count based on number of items shown
	MerchantPageText:SetFormattedText(MERCHANT_PAGE_NUMBER, MerchantFrame.page, math.ceil(visibleMerchantItems / EXTVENDOR_CURRENT_ITEMS_PER_PAGE));

    -- **************************************************
    --  Display items on merchant page
    -- **************************************************
    for i = 1, EXTVENDOR_CURRENT_ITEMS_PER_PAGE, 1 do
        local index = ((MerchantFrame.page - 1) * EXTVENDOR_CURRENT_ITEMS_PER_PAGE) + i;
		local itemButton = _G["MerchantItem" .. i .. "ItemButton"];
        itemButton.link = nil;
		local merchantButton = _G["MerchantItem" .. i];
		local merchantMoney = _G["MerchantItem" .. i .. "MoneyFrame"];
		local merchantAltCurrency = _G["MerchantItem" .. i .. "AltCurrencyFrame"];
        if (index <= visibleMerchantItems) then
			name, texture, price, quantity, numAvailable, isUsable, extendedCost = GetMerchantItemInfo(indexes[index]);
            if (name ~= nil) then
			    _G["MerchantItem"..i.."Name"]:SetText(name);
			    SetItemButtonCount(itemButton, quantity);
			    SetItemButtonStock(itemButton, numAvailable);
			    SetItemButtonTexture(itemButton, texture);

                -- update item's currency info
			    if ( extendedCost and (price <= 0) ) then
				    itemButton.price = nil;
				    itemButton.extendedCost = true;
				    itemButton.link = GetMerchantItemLink(indexes[index]);
				    itemButton.texture = texture;
				    MerchantFrame_UpdateAltCurrency(indexes[index], i);
				    merchantAltCurrency:ClearAllPoints();
				    merchantAltCurrency:SetPoint("BOTTOMLEFT", "MerchantItem"..i.."NameFrame", "BOTTOMLEFT", 0, 31);
				    merchantMoney:Hide();
				    merchantAltCurrency:Show();
			    elseif ( extendedCost and (price > 0) ) then
				    itemButton.price = price;
				    itemButton.extendedCost = true;
				    itemButton.link = GetMerchantItemLink(indexes[index]);
				    itemButton.texture = texture;
				    MerchantFrame_UpdateAltCurrency(indexes[index], i);
				    MoneyFrame_Update(merchantMoney:GetName(), price);
				    merchantAltCurrency:ClearAllPoints();
				    merchantAltCurrency:SetPoint("LEFT", merchantMoney:GetName(), "RIGHT", -14, 0);
				    merchantAltCurrency:Show();
				    merchantMoney:Show();
			    else
				    itemButton.price = price;
				    itemButton.extendedCost = nil;
				    itemButton.link = GetMerchantItemLink(indexes[index]);
				    itemButton.texture = texture;
				    MoneyFrame_Update(merchantMoney:GetName(), price);
				    merchantAltCurrency:Hide();
				    merchantMoney:Show();
			    end

                isDarkmoonReplica = false;
                isBoP = false;
                isKnown = false;
                isFiltered = false;

                quality = 1;
                if (itemButton.link) then
                    isBoP, isKnown = ExtVendor_GetExtendedItemInfo(itemButton.link);
                    itemId = ExtVendor_GetItemID(itemButton.link);
                    EXTVENDOR_DUMMY, EXTVENDOR_DUMMY, quality, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, EXTVENDOR_DUMMY, itemSellPrice = GetItemInfo(itemButton.link);
                end

                -- set color
                r, g, b = GetItemQualityColor(quality);
                _G["MerchantItem" .. i .. "Name"]:SetTextColor(r, g, b);

                -- check if item is a darkmoon faire replica
                if ((not isBoP) and (string.sub(name, 1, string.len(L["REPLICA"]) + 1) == (L["REPLICA"] .. " "))) then
                    isDarkmoonReplica = true;
                end

                -- check filtering
                if (not EXTVENDOR_DATA['config']['hide_filtered']) then
                    -- check search filter
                    if (string.len(search) > 0) then
                        if (not string.find(string.lower(name), string.lower(search), 1, true)) then
                            isFiltered = true;
                        end
                    end
                    -- check usability filter
                    if (EXTVENDOR_DATA['config']['usable_items'] and (not isUsable) and (quality ~= 7)) then
                        isFiltered = true;
                    end
                    -- check quality filter
                    if (EXTVENDOR_SELECTED_QUALITY > 0) then
                        if ((quality < EXTVENDOR_SELECTED_QUALITY) or ((quality > EXTVENDOR_SELECTED_QUALITY) and EXTVENDOR_SPECIFIC_QUALITY)) then
                            isFiltered = true;
                        end
                    end
                    -- filter known recipes
                    if (EXTVENDOR_DATA['config']['hide_known_recipes'] and isKnown) then
                        isFiltered = true;
                    end
                    -- filter purchased recipes
                    if (EXTVENDOR_DATA['config']['filter_purchased_recipes']) then
                        if (itemType == L["ITEMTYPE_RECIPE"]) then
                            if (ExtVendor_HasItemInBags(itemId) > 0) then
                                isFiltered = true;
                            end
                        end
                    end
                    -- check slot filter
                    if (SLOT_FILTER_INDEX > 0) then
                        if (SLOT_FILTERS[SLOT_FILTER_INDEX]) then
                            local validSlot = false;
                            for j, slot in pairs(SLOT_FILTERS[SLOT_FILTER_INDEX]) do
                                if (slot == itemEquipLoc) then
                                    validSlot = true;
                                end
                            end
                            if (not validSlot) then
                                isFiltered = true;
                            end
                        end
                    end
                end

                -- filter suboptimal armor
                if ((quality ~= 7) and isUsable and (not isDarkmoonReplica)) then
                    if (EXTVENDOR_DATA['config']['optimal_armor']) then
                        if (not ExtVendor_IsOptimalArmor(itemType, itemSubType, itemEquipLoc)) then
                            isFiltered = true;
                        end
                    end
                end

                ExtVendor_SearchDimItem(_G["MerchantItem" .. i], isFiltered);

			    itemButton.hasItem = true;
			    itemButton:SetID(indexes[index]);
			    itemButton:Show();
                local colorMult = 1.0;
                local detailColor = {};
                local slotColor = {};
                -- unavailable items (limited stock, bought out) are darkened
			    if ( numAvailable == 0 ) then
                    colorMult = 0.5;
                end
			    if ( not isUsable ) then
                    slotColor = {r = 1.0, g = 0, b = 0};
                    detailColor = {r = 1.0, g = 0, b = 0};
			    else
                    if (notOptimal) then
                        slotColor = {r = 0.25, g = 0.25, b = 0.25};
                        detailColor = {r = 0.5, g = 0, b = 0};
                    else
                        slotColor = {r = 1.0, g = 1.0, b = 1.0};
                        detailColor = {r = 0.5, g = 0.5, b = 0.5};
                    end
			    end
			    SetItemButtonNameFrameVertexColor(merchantButton, detailColor.r * colorMult, detailColor.g * colorMult, detailColor.b * colorMult);
			    SetItemButtonSlotVertexColor(merchantButton, slotColor.r * colorMult, slotColor.g * colorMult, slotColor.b * colorMult);
			    SetItemButtonTextureVertexColor(itemButton, slotColor.r * colorMult, slotColor.g * colorMult, slotColor.b * colorMult);
			    SetItemButtonNormalTextureVertexColor(itemButton, slotColor.r * colorMult, slotColor.g * colorMult, slotColor.b * colorMult);
            end
        else
			itemButton.price = nil;
			itemButton.hasItem = nil;
			itemButton:Hide();
			SetItemButtonNameFrameVertexColor(merchantButton, 0.5, 0.5, 0.5);
			SetItemButtonSlotVertexColor(merchantButton,0.4, 0.4, 0.4);
			_G["MerchantItem"..i.."Name"]:SetText("");
			_G["MerchantItem"..i.."MoneyFrame"]:Hide();
			_G["MerchantItem"..i.."AltCurrencyFrame"]:Hide();
            ExtVendor_SearchDimItem(_G["MerchantItem" .. i], false);
        end
    end

	MerchantFrame_UpdateRepairButtons();

	-- Handle vendor buy back item
	local buybackName, buybackTexture, buybackPrice, buybackQuantity, buybackNumAvailable, buybackIsUsable = GetBuybackItemInfo(GetNumBuybackItems());
	if ( buybackName ) then
		MerchantBuyBackItemName:SetText(buybackName);
		SetItemButtonCount(MerchantBuyBackItemItemButton, buybackQuantity);
		SetItemButtonStock(MerchantBuyBackItemItemButton, buybackNumAvailable);
		SetItemButtonTexture(MerchantBuyBackItemItemButton, buybackTexture);
		MerchantBuyBackItemMoneyFrame:Show();
		MoneyFrame_Update("MerchantBuyBackItemMoneyFrame", buybackPrice);
		MerchantBuyBackItem:Show();
	else
		MerchantBuyBackItemName:SetText("");
		MerchantBuyBackItemName:SetTextColor(1, 1, 1);
		MerchantBuyBackItemMoneyFrame:Hide();
		MerchantBuyBackItem:Hide();
		SetItemButtonTexture(MerchantBuyBackItemItemButton, "");
		SetItemButtonCount(MerchantBuyBackItemItemButton, 0);
		-- Hide the tooltip upon sale
		if ( GameTooltip:IsOwned(MerchantBuyBackItemItemButton) ) then
			GameTooltip:Hide();
		end
	end

	-- Handle paging buttons
	if ( visibleMerchantItems > EXTVENDOR_CURRENT_ITEMS_PER_PAGE ) then
		if ( MerchantFrame.page == 1 ) then
			MerchantPrevPageButton:Disable();
		else
			MerchantPrevPageButton:Enable();
		end
		if ( MerchantFrame.page == ceil(visibleMerchantItems / EXTVENDOR_CURRENT_ITEMS_PER_PAGE) or visibleMerchantItems == 0) then
			MerchantNextPageButton:Disable();
		else
			MerchantNextPageButton:Enable();
		end
        EXTVENDOR_NUM_PAGES = ceil(visibleMerchantItems / EXTVENDOR_CURRENT_ITEMS_PER_PAGE);
		MerchantPageText:Show();
		MerchantPrevPageButton:Show();
		MerchantNextPageButton:Show();
	else
        EXTVENDOR_NUM_PAGES = 1;
		MerchantPageText:Hide();
		MerchantPrevPageButton:Hide();
		MerchantNextPageButton:Hide();
	end

	-- Show merchant border elements. MerchantBuyBackItem visibility is
    -- already determined above from whether a buyback item actually exists.
	MerchantFrameBottomLeftBorder:Show();
	MerchantFrameBottomRightBorder:Show();

	-- Hide buyback related items
    for i = 13, EXTVENDOR_CURRENT_ITEMS_PER_PAGE, 1 do
	    _G["MerchantItem" .. i]:Show();
    end

    local numHiddenItems = math.max(0, totalMerchantItems - visibleMerchantItems);
    local hstring = (numHiddenItems == 1) and L["SINGLE_ITEM_HIDDEN"] or L["MULTI_ITEMS_HIDDEN"];
    MerchantFrameHiddenText:SetText(string.format(hstring, numHiddenItems));
    if (numHiddenItems > 0) then
        MerchantFrameHiddenText:SetTextColor(0.8, 0.8, 0);
    else
        MerchantFrameHiddenText:SetTextColor(0.5, 0.5, 0.5);
    end

    -- update text color for buyback slot
    local link = GetBuybackItemLink(GetNumBuybackItems());
    if (link) then
        local EXTVENDOR_DUMMY, EXTVENDOR_DUMMY, quality = GetItemInfo(link);
        local r, g, b = GetItemQualityColor(quality);
        MerchantBuyBackItemName:SetTextColor(r, g, b);
    end

    if (ExtVendor_GetQuickVendorList()) then
        ExtVendor_SetJunkButtonState(true);
    else
        ExtVendor_SetJunkButtonState(false);
    end
end

--========================================
-- Show buyback page
--========================================
function ExtVendor_UpdateBuybackInfo()
    if (EXTVENDOR_CURRENT_ITEMS_PER_PAGE == 10) then
        ExtVendor_RestoreBlizzardMerchantItemPositions();
        if (BuybackFrameTopLeft) then BuybackFrameTopLeft:Show(); end
        if (BuybackFrameTopRight) then BuybackFrameTopRight:Show(); end
        if (BuybackFrameBotLeft) then BuybackFrameBotLeft:Show(); end
        if (BuybackFrameBotRight) then BuybackFrameBotRight:Show(); end
        EXTVENDOR_HOOKS["MerchantFrame_UpdateBuybackInfo"]();
        return;
    end

    EXTVENDOR_HOOKS["MerchantFrame_UpdateBuybackInfo"]();
    ExtVendor_UpdateButtonPositions(true);

    -- Blizzard's buyback panel artwork is only 320px wide. On an extended
    -- merchant frame it becomes a bright rectangle on the left. Hide that
    -- fixed-size panel and use ExtVendor's full merchant background instead.
    if (BuybackFrameTopLeft) then BuybackFrameTopLeft:Hide(); end
    if (BuybackFrameTopRight) then BuybackFrameTopRight:Hide(); end
    if (BuybackFrameBotLeft) then BuybackFrameBotLeft:Hide(); end
    if (BuybackFrameBotRight) then BuybackFrameBotRight:Hide(); end

    --BuybackFrameTopMid:Show();
    --BuybackFrameBotMid:Show();
    -- local topmiddleleft = MerchantFrame:CreateTexture(nil, "BACKGROUND");
    -- topmiddleleft:SetPoint("TOP", MerchantFrame, "TOP", 0, 0);
    -- topmiddleleft:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\UI-Merchant-TopLeftwide");
    -- apply coloring
    local btn, link, quality, r, g, b;
    for i = 1, BUYBACK_ITEMS_PER_PAGE, 1 do
        btn = _G["MerchantItem" .. i];
        if (btn) then
            link = GetBuybackItemLink(i);
            if (link) then
                EXTVENDOR_DUMMY, EXTVENDOR_DUMMY, quality = GetItemInfo(link);
                r, g, b = GetItemQualityColor(quality);
                _G["MerchantItem" .. i .. "Name"]:SetTextColor(r, g, b);
            end
            ExtVendor_SearchDimItem(btn, false);
        end
    end
end

--========================================
-- Resize the merchant frame for the active page size
--========================================
function ExtVendor_UpdateMerchantFrameLayout()
    local count = EXTVENDOR_CURRENT_ITEMS_PER_PAGE or 10;
    local frameWidth;

    if (count == 10) then
        -- True Blizzard-default mode: use the native 384px merchant frame and
        -- its original artwork/anchors. ExtVendor-specific merchant controls
        -- and the custom three-slice extender are disabled.
        MerchantFrame:SetWidth(384);

        if (EXTVENDOR_FRAME_LEFT) then EXTVENDOR_FRAME_LEFT:Hide(); end
        if (EXTVENDOR_FRAME_MIDDLE) then EXTVENDOR_FRAME_MIDDLE:Hide(); end
        if (EXTVENDOR_FRAME_RIGHT) then EXTVENDOR_FRAME_RIGHT:Hide(); end

        ExtVendor_SetExtendedMerchantControlsVisible(false);
        ExtVendor_RestoreBlizzardMerchantItemPositions();

        MerchantFrameBottomLeftBorder:SetTexture("Interface\\MerchantFrame\\UI-Merchant-BottomBorder");
        MerchantFrameBottomLeftBorder:SetTexCoord(0, 1, 0, 0.4765625);
        MerchantFrameBottomRightBorder:SetTexture("Interface\\MerchantFrame\\UI-Merchant-BottomBorder");
        MerchantFrameBottomRightBorder:SetTexCoord(0, 0.296875, 0.4765625, 0.953125);

        MerchantBuyBackItem:ClearAllPoints();
        MerchantBuyBackItem:SetPoint("TOPLEFT", MerchantItem10, "BOTTOMLEFT", 0, -53);

        MerchantPrevPageButton:ClearAllPoints();
        MerchantPrevPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOMLEFT", 37, 156);
        MerchantPageText:ClearAllPoints();
        MerchantPageText:SetPoint("BOTTOM", MerchantFrame, "BOTTOM", -14, 150);
        MerchantNextPageButton:ClearAllPoints();
        MerchantNextPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOMLEFT", 324, 156);
        ExtVendor_UpdateSelectorStrip();
        return;
    end

    -- Extended ExtVendor modes retain the current tested layout exactly.
    if (count == 20) then
        frameWidth = 736;
    elseif (count == 30) then
        frameWidth = 1066;
    else
        frameWidth = 1396;
    end

    MerchantFrame:SetWidth(frameWidth);
    ExtVendor_SetExtendedMerchantControlsVisible(true);

    MerchantFrameBottomLeftBorder:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\bottomborder");
    MerchantFrameBottomLeftBorder:SetTexCoord(0, 1, 0, 0.4765625);
    MerchantFrameBottomRightBorder:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\bottomborder");
    MerchantFrameBottomRightBorder:SetTexCoord(0, 0.296875, 0.4765625, 0.953125);

    -- Draw the merchant chrome as one coherent three-slice background.
    if (EXTVENDOR_FRAME_LEFT) then
        EXTVENDOR_FRAME_LEFT:Show();
        EXTVENDOR_FRAME_LEFT:ClearAllPoints();
        EXTVENDOR_FRAME_LEFT:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 0, 0);
        EXTVENDOR_FRAME_LEFT:SetWidth(256);
        EXTVENDOR_FRAME_LEFT:SetHeight(512);

        EXTVENDOR_FRAME_RIGHT:Show();
        EXTVENDOR_FRAME_RIGHT:ClearAllPoints();
        EXTVENDOR_FRAME_RIGHT:SetPoint("TOPRIGHT", MerchantFrame, "TOPRIGHT", 0, 0);
        EXTVENDOR_FRAME_RIGHT:SetWidth(130); -- overlap the middle slice by 2px to avoid a visible vertical seam
        EXTVENDOR_FRAME_RIGHT:SetHeight(512);

        EXTVENDOR_FRAME_MIDDLE:Show();
        EXTVENDOR_FRAME_MIDDLE:ClearAllPoints();
        EXTVENDOR_FRAME_MIDDLE:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 256, 0);
        EXTVENDOR_FRAME_MIDDLE:SetPoint("TOPRIGHT", MerchantFrame, "TOPRIGHT", -128, 0);
        EXTVENDOR_FRAME_MIDDLE:SetHeight(512);
        EXTVENDOR_FRAME_MIDDLE:SetTexCoord(0, 352 / 512, 0, 1);
    end

    MerchantBuyBackItem:ClearAllPoints();
    MerchantBuyBackItem:SetPoint("TOPLEFT", MerchantFrameBottomLeftBorder, "TOPLEFT", 174.5, -19);

    MerchantPrevPageButton:ClearAllPoints();
    MerchantPageText:ClearAllPoints();
    MerchantNextPageButton:ClearAllPoints();

    if (count == 20) then
        MerchantPrevPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOM", 30, 110);
        MerchantPageText:SetPoint("BOTTOM", MerchantFrame, "BOTTOM", 160, 106);
        MerchantNextPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOM", 290, 110);
    else
        MerchantPrevPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOM", -130, 110);
        MerchantPageText:SetPoint("BOTTOM", MerchantFrame, "BOTTOM", 0, 106);
        MerchantNextPageButton:SetPoint("CENTER", MerchantFrame, "BOTTOM", 130, 110);
    end

    ExtVendor_UpdateSelectorStrip();
end

--========================================
-- Apply one of the supported merchant page sizes
--========================================
function ExtVendor_ApplyItemsPerPage(count)
    if (count ~= 10 and count ~= 20 and count ~= 30 and count ~= 40) then
        count = 10;
    end

    EXTVENDOR_CURRENT_ITEMS_PER_PAGE = count;
    EXTVENDOR_SUBPAGES_PER_PAGE = count / EXTVENDOR_ITEMS_PER_SUBPAGE;
    -- Blizzard's merchant update routines also read this global. Keeping it
    -- at 40 while visually showing 20 caused the stock frame logic and
    -- ExtVendor's layout to disagree.
    MERCHANT_ITEMS_PER_PAGE = count;
    if (EXTVENDOR_DATA and EXTVENDOR_DATA['config']) then
        EXTVENDOR_DATA['config']['items_per_page'] = count;
    end

    if (MerchantFrame) then
        MerchantFrame.page = 1;
        ExtVendor_UpdateMerchantFrameLayout();
        if (count == 10) then
            ExtVendor_RestoreBlizzardMerchantItemPositions();
        else
            ExtVendor_UpdateButtonPositions();
        end
        if (MerchantFrame:IsShown()) then
            ExtVendor_UpdateDisplay();
        end
        ExtVendor_UpdateSelectorStrip();
    end
end

--========================================
-- Rebuilds the merchant frame into
-- the extended design
--========================================
function ExtVendor_RebuildMerchantFrame()

    -- Set an initial width; the saved page-size option is applied after
    -- saved variables are available during ADDON_LOADED.
    ExtVendor_UpdateMerchantFrameLayout();
    
    -- Create all buttons up to the largest supported page size.
    for i = 1, EXTVENDOR_MAX_ITEMS_PER_PAGE, 1 do
        if (not _G["MerchantItem" .. i]) then
            CreateFrame("Frame", "MerchantItem" .. i, MerchantFrame, "MerchantItemTemplate");
        end
    end

    -- Thank you Blizzard for making the frame dynamically resizable for me. :D

    -- retexture the border element around the repair/buyback spots on the merchant tab
    MerchantFrameBottomLeftBorder:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\bottomborder");
    MerchantFrameBottomRightBorder:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\bottomborder");

    -- Draw the entire merchant frame from three full-height slices cut from
    -- one matching 736x512 composition. This avoids independent top/bottom
    -- extension panels and keeps the center visually continuous.
    EXTVENDOR_FRAME_LEFT = MerchantFrame:CreateTexture(nil, "BACKGROUND");
    EXTVENDOR_FRAME_LEFT:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\ExtVendorFrameLeft");

    EXTVENDOR_FRAME_MIDDLE = MerchantFrame:CreateTexture(nil, "BACKGROUND");
    EXTVENDOR_FRAME_MIDDLE:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\ExtVendorFrameMiddle");

    EXTVENDOR_FRAME_RIGHT = MerchantFrame:CreateTexture(nil, "BACKGROUND");
    EXTVENDOR_FRAME_RIGHT:SetTexture("Interface\\AddOns\\ExtVendor\\textures\\ExtVendorFrameRight");

    ExtVendor_UpdateMerchantFrameLayout();

    -- Buyback and page-control anchors are managed by the active layout mode.
    ExtVendor_UpdateMerchantFrameLayout();
    -- currency insets
    -- MerchantFrameAltCurrencyFrame:ClearAllPoints();
    -- MerchantFrameAltCurrencyFrame:SetPoint("BOTTOMRIGHT", "MerchantItem"..i.."NameFrame", "BOTTOMLEFT", 0, 0);
    --merchantAltCurrency:Show();

    --[[ MerchantExtraCurrencyBg:ClearAllPoints();
    MerchantExtraCurrencyBg:SetPoint("TOPLEFT", MerchantExtraCurrencyInset, "TOPLEFT", 3, -2);
    MerchantExtraCurrencyBg:SetPoint("BOTTOMRIGHT", MerchantExtraCurrencyInset, "BOTTOMRIGHT", -3, 2); ]]
    -- add the search box
    local editbox = CreateFrame("EditBox", "MerchantFrameSearchBox", MerchantFrame, "EV_SearchBoxTemplate");
    editbox:SetWidth(200);
    editbox:SetHeight(24);
    editbox:SetPoint("TOPRIGHT", MerchantFrame, "TOPRIGHT", -55, -38);
    editbox:SetAutoFocus(false);
    editbox:SetScript("OnTextChanged", ExtVendor_UpdateDisplay);
    editbox:SetMaxLetters(30);

    -- add quick-vendor button
    local junkBtn = CreateFrame("Button", "MerchantFrameSellJunkButton", MerchantFrame);
    junkBtn:SetWidth(28);
    junkBtn:SetHeight(28);
    junkBtn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 96, -36);
    junkBtn.tooltip = L["QUICKVENDOR_BUTTON_TOOLTIP"];
    junkBtn:SetScript("OnClick", ExtVendor_StartQuickVendor);
    junkBtn:SetScript("OnEnter", ExtVendor_ShowButtonTooltip);
    junkBtn:SetScript("OnLeave", ExtVendor_HideButtonTooltip);
    junkBtn:SetPushedTexture("Interface\\AddOns\\ExtVendor\\InterfaceElements\\UI-Quickslot-Depress");
    junkBtn:SetHighlightTexture("Interface\\AddOns\\ExtVendor\\InterfaceElements\\ButtonHilight-Square", "ADD");
    local junkBtnIcon = junkBtn:CreateTexture("MerchantFrameSellJunkButtonIcon", "BORDER");
    junkBtnIcon:SetTexture("Interface\\AddOns\\ExtVendor\\InterfaceElements\\Inv_Misc_Bag_10");
    junkBtnIcon:SetPoint("TOPLEFT", junkBtn, "TOPLEFT", 0, 0);
    junkBtnIcon:SetPoint("BOTTOMRIGHT", junkBtn, "BOTTOMRIGHT", 0, 0);

    -- filter button
   local filterBtn = CreateFrame("Button", "MerchantFrameFilterButton", MerchantFrame, "ExtVendor_UIButtonStretchTemplate");
    filterBtn:SetText(FILTER);
    filterBtn:SetPoint("RIGHT", MerchantFrameSearchBox, "LEFT", -30, 0);
    filterBtn:SetWidth(80);
    filterBtn:SetHeight(22);
    filterBtn:SetScript("OnClick", ExtVendor_DisplayFilterDropDown);
    MerchantFrameFilterButtonRightArrow:Show();

    -- create text for showing number of hidden items
    local hiddenText = MerchantFrame:CreateFontString("MerchantFrameHiddenText", "ARTWORK", "GameFontNormal");
    hiddenText:SetPoint("RIGHT", MerchantFrameFilterButton, "LEFT", -14, 0);
    hiddenText:SetJustifyH("RIGHT");
    hiddenText:SetText(string.format(L["MULTI_ITEMS_HIDDEN"], 0));

    -- hide the new stock filter dropdown
    --MerchantFrameLootFilter:Hide();

    -- filter options dropdown
    local filterDropdown = CreateFrame("Frame", "MerchantFrameFilterDropDown", UIParent, "UIDropDownMenuTemplate");

    -- create a new tooltip object for handling item tooltips in the background
    local evTooltip = CreateFrame("GameTooltip", "ExtVendorHiddenTooltip", UIParent, "GameTooltipTemplate");
    -- Never let the internal item-inspection tooltip appear over the UI.
    -- The actual GameTooltip remains available for normal item hover tips.
    ExtVendorHiddenTooltip:SetAlpha(0);
    ExtVendorHiddenTooltip:EnableMouse(false);
    ExtVendorHiddenTooltip:SetOwner(UIParent, "ANCHOR_NONE");
    ExtVendorHiddenTooltip:Hide();

    -- The search/filter/quick-vendor controls are created near the end of
    -- rebuild, so re-apply the current mode once they exist.
    ExtVendor_UpdateMerchantFrameLayout();
    ExtVendor_CreateSelectorStrip();
    ExtVendor_UpdateSelectorStrip();

end

--========================================
-- Performs additional updates to main
-- display - fades items for searching
-- and applies quality colors to names
--========================================
function ExtVendor_UpdateDisplay()

    if (MerchantFrame.selectedTab == 1) then
        ExtVendor_UpdateMerchantInfo();
    elseif (MerchantFrame.selectedTab == 2) then
        ExtVendor_UpdateBuybackInfo();
    end

    CloseDropDownMenus();

end

--========================================
-- Dims or shows an item frame
--========================================
function ExtVendor_SearchDimItem(itemFrame, isDimmed)

    if (not itemFrame) then return; end

    local alpha;

    if (isDimmed) then
        alpha = 0.2;
    else
        alpha = 1;
    end
    itemFrame:SetAlpha(alpha);

    local btn = _G[itemFrame:GetName() .. "ItemButton"];
    if (isDimmed) then
        btn:Disable();
    else
        btn:Enable();
    end

end

--========================================
-- Show button tooltips
--========================================
function ExtVendor_ShowButtonTooltip(self)

    if (self.tooltip) then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
        GameTooltip:SetText(self.tooltip);
        GameTooltip:Show();
    end

end

--========================================
-- Hide button tooltips
--========================================
function ExtVendor_HideButtonTooltip(self)

    if (GameTooltip:GetOwner() == self) then
        GameTooltip:Hide();
    end

end

--========================================
-- Enable/disable the sell junk button
--========================================
function ExtVendor_SetJunkButtonState(state)
    if (state) then
        MerchantFrameSellJunkButton:Enable();
        MerchantFrameSellJunkButtonIcon:SetDesaturated(false);
    else
        MerchantFrameSellJunkButton:Disable();
        MerchantFrameSellJunkButtonIcon:SetDesaturated(true);
    end
end

--========================================
-- Gold/silver/copper money formatting
--========================================
function ExtVendor_FormatMoneyString(value, trailing)

    value = tonumber(value) or 0;

    local gold = math.floor(value / 10000);
    local silver = math.floor(value / 100) % 100;
    local copper = value % 100;

    local disp = "";

    if (gold > 0) then
        disp = disp .. format(GOLD_AMOUNT_TEXTURE, gold, 0, 0) .. " ";
    end
    if ((silver > 0) or (trailing and (gold > 0))) then
        disp = disp .. format(SILVER_AMOUNT_TEXTURE, silver, 0, 0) .. " ";
    end
    if ((copper > 0) or (trailing and ((gold > 0) or (silver > 0)))) then
        disp = disp .. format(COPPER_AMOUNT_TEXTURE, copper, 0, 0);
    end

    return disp;

end

--========================================
-- Show the filter options dropdown menu
--========================================
function ExtVendor_DisplayFilterDropDown(self)

    -- Some 3.3.5/private clients do not populate ITEM_QUALITY_COLORS[7].
    -- Build the quality labels defensively so the Filter menu can always open.
    local function ExtVendor_QualityMenuText(quality)
        local desc = _G["ITEM_QUALITY" .. quality .. "_DESC"] or tostring(quality);
        if (GetItemQualityColor) then
            local EXTVENDOR_QR, EXTVENDOR_QG, EXTVENDOR_QB, hex = GetItemQualityColor(quality);
            if (hex) then
                return "|c" .. hex .. desc .. "|r";
            end
        end
        return desc;
    end
    local menu = {
        { text = L["HIDE_UNUSABLE"], checked = EXTVENDOR_DATA['config']['usable_items'], func = function() ExtVendor_ToggleSetting("usable_items"); ExtVendor_UpdateDisplay(); end },
        { text = L["HIDE_FILTERED"], checked = EXTVENDOR_DATA['config']['hide_filtered'], func = function() ExtVendor_ToggleSetting("hide_filtered"); ExtVendor_UpdateDisplay(); end },
        { text = L["HIDE_KNOWN_RECIPES"], checked = EXTVENDOR_DATA['config']['hide_known_recipes'], func = function() ExtVendor_ToggleSetting("hide_known_recipes"); ExtVendor_UpdateDisplay(); end },
        { text = L["FILTER_SUBOPTIMAL"], checked = EXTVENDOR_DATA['config']['optimal_armor'], func = function() ExtVendor_ToggleSetting("optimal_armor"); ExtVendor_UpdateDisplay(); end },
        { text = L["FILTER_RECIPES"], hasArrow = true, notCheckable = true,
            menuList = {
                { text = L["FILTER_ALREADY_KNOWN"], checked = EXTVENDOR_DATA['config']['hide_known_recipes'], func = function() ExtVendor_ToggleSetting("hide_known_recipes"); ExtVendor_UpdateDisplay(); end },
                { text = L["FILTER_PURCHASED"], checked = EXTVENDOR_DATA['config']['filter_purchased_recipes'], func = function() ExtVendor_ToggleSetting("filter_purchased_recipes"); ExtVendor_UpdateDisplay(); end },
            },
        },
        { text = L["FILTER_SLOT"], hasArrow = true, notCheckable = true,
            menuList = {
                { text = ALL,                   checked = (SLOT_FILTER_INDEX == 0),  func = function() ExtVendor_SetSlotFilter(0); end },
                { text = L["SLOT_CAT_ARMOR"], hasArrow = true, notCheckable = true,
                    menuList = {
                        { text = ALL,                   checked = (SLOT_FILTER_INDEX == 1),  func = function() ExtVendor_SetSlotFilter(1); end },
                        { text = L["SLOT_HEAD"],        checked = (SLOT_FILTER_INDEX == 2),  func = function() ExtVendor_SetSlotFilter(2); end },
                        { text = L["SLOT_SHOULDER"],    checked = (SLOT_FILTER_INDEX == 3),  func = function() ExtVendor_SetSlotFilter(3); end },
                        { text = L["SLOT_BACK"],        checked = (SLOT_FILTER_INDEX == 4),  func = function() ExtVendor_SetSlotFilter(4); end },
                        { text = L["SLOT_CHEST"],       checked = (SLOT_FILTER_INDEX == 5),  func = function() ExtVendor_SetSlotFilter(5); end },
                        { text = L["SLOT_WRIST"],       checked = (SLOT_FILTER_INDEX == 6),  func = function() ExtVendor_SetSlotFilter(6); end },
                        { text = L["SLOT_HANDS"],       checked = (SLOT_FILTER_INDEX == 7),  func = function() ExtVendor_SetSlotFilter(7); end },
                        { text = L["SLOT_WAIST"],       checked = (SLOT_FILTER_INDEX == 8),  func = function() ExtVendor_SetSlotFilter(8); end },
                        { text = L["SLOT_LEGS"],        checked = (SLOT_FILTER_INDEX == 9),  func = function() ExtVendor_SetSlotFilter(9); end },
                        { text = L["SLOT_FEET"],        checked = (SLOT_FILTER_INDEX == 10), func = function() ExtVendor_SetSlotFilter(10); end },
                    },
                },
                { text = L["SLOT_CAT_ACCESSORIES"], hasArrow = true, notCheckable = true,
                    menuList = {
                        { text = ALL,                   checked = (SLOT_FILTER_INDEX == 20), func = function() ExtVendor_SetSlotFilter(20); end },
                        { text = L["SLOT_NECK"],        checked = (SLOT_FILTER_INDEX == 21), func = function() ExtVendor_SetSlotFilter(21); end },
                        { text = L["SLOT_SHIRT"],       checked = (SLOT_FILTER_INDEX == 22), func = function() ExtVendor_SetSlotFilter(22); end },
                        { text = L["SLOT_TABARD"],      checked = (SLOT_FILTER_INDEX == 23), func = function() ExtVendor_SetSlotFilter(23); end },
                        { text = L["SLOT_FINGER"],      checked = (SLOT_FILTER_INDEX == 24), func = function() ExtVendor_SetSlotFilter(24); end },
                        { text = L["SLOT_TRINKET"],     checked = (SLOT_FILTER_INDEX == 25), func = function() ExtVendor_SetSlotFilter(25); end },
                    },
                },
                { text = L["SLOT_CAT_WEAPONS"], hasArrow = true, notCheckable = true,
                    menuList = {
                        { text = ALL,                   checked = (SLOT_FILTER_INDEX == 30), func = function() ExtVendor_SetSlotFilter(30); end },
                        { text = L["SLOT_WEAPON1H"],    checked = (SLOT_FILTER_INDEX == 31), func = function() ExtVendor_SetSlotFilter(31); end },
                        { text = L["SLOT_WEAPON2H"],    checked = (SLOT_FILTER_INDEX == 32), func = function() ExtVendor_SetSlotFilter(32); end },
                        { text = L["SLOT_WEAPONOH"],    checked = (SLOT_FILTER_INDEX == 33), func = function() ExtVendor_SetSlotFilter(33); end },
                        { text = L["SLOT_RANGED"],      checked = (SLOT_FILTER_INDEX == 34), func = function() ExtVendor_SetSlotFilter(34); end },
                    },
                },
                { text = L["SLOT_CAT_OFFHAND"], hasArrow = true, notCheckable = true,
                    menuList = {
                        { text = ALL,                   checked = (SLOT_FILTER_INDEX == 40), func = function() ExtVendor_SetSlotFilter(40); end },
                        { text = L["SLOT_OFFHAND"],     checked = (SLOT_FILTER_INDEX == 41), func = function() ExtVendor_SetSlotFilter(41); end },
                        { text = L["SLOT_SHIELD"],      checked = (SLOT_FILTER_INDEX == 42), func = function() ExtVendor_SetSlotFilter(42); end },
                    },
                },
            },
        },
        { text = L["QUALITY_FILTER_MINIMUM"], hasArrow = true, notCheckable = true,
            menuList = {
                { text = ALL, checked = (EXTVENDOR_SELECTED_QUALITY == 0), func = function() ExtVendor_SetMinimumQuality(0); end },
                { text = ExtVendor_QualityMenuText(2), checked = (EXTVENDOR_SELECTED_QUALITY == 2), func = function() ExtVendor_SetMinimumQuality(2); end },
                { text = ExtVendor_QualityMenuText(3), checked = (EXTVENDOR_SELECTED_QUALITY == 3), func = function() ExtVendor_SetMinimumQuality(3); end },
                { text = ExtVendor_QualityMenuText(4), checked = (EXTVENDOR_SELECTED_QUALITY == 4), func = function() ExtVendor_SetMinimumQuality(4); end },
                { text = ExtVendor_QualityMenuText(7), checked = (EXTVENDOR_SELECTED_QUALITY == 7), func = function() ExtVendor_SetMinimumQuality(7); end },
            },
        },
        { text = L["QUALITY_FILTER_SPECIFIC"], hasArrow = true, notCheckable = true,
            menuList = {
                { text = ALL, checked = (EXTVENDOR_SELECTED_QUALITY == 0), func = function() ExtVendor_SetMinimumQuality(0); end },
                { text = ExtVendor_QualityMenuText(1), checked = (EXTVENDOR_SELECTED_QUALITY == 1), func = function() ExtVendor_SetSpecificQuality(1); end },
                { text = ExtVendor_QualityMenuText(2), checked = (EXTVENDOR_SELECTED_QUALITY == 2), func = function() ExtVendor_SetSpecificQuality(2); end },
                { text = ExtVendor_QualityMenuText(3), checked = (EXTVENDOR_SELECTED_QUALITY == 3), func = function() ExtVendor_SetSpecificQuality(3); end },
                { text = ExtVendor_QualityMenuText(4), checked = (EXTVENDOR_SELECTED_QUALITY == 4), func = function() ExtVendor_SetSpecificQuality(4); end },
                { text = ExtVendor_QualityMenuText(7), checked = (EXTVENDOR_SELECTED_QUALITY == 7), func = function() ExtVendor_SetSpecificQuality(7); end },
            },
        },
        { text = L["CONFIGURE_QUICKVENDOR"], notCheckable = true, func = function() ExtVendor_QVConfigFrame:Show(); end },
    };
    EasyMenu(menu, MerchantFrameFilterDropDown, self, 0, 0, "MENU", 1);
end

--========================================
-- Determine if a piece of armor is the
-- best type for the player's class
-- (cloth/leather/mail/plate)
--========================================
function ExtVendor_IsOptimalArmor(type, subType, slot)
    if (type == L["ARMOR"]) then
        if (slot == "INVTYPE_CLOAK") then
            return true;
        end
        if ((subType == L["ARMOR_CLOTH"]) or (subType == L["ARMOR_LEATHER"]) or (subType == L["ARMOR_MAIL"]) or (subType == L["ARMOR_PLATE"])) then
            local opt = ExtVendor_GetOptimalArmorType();
            if (EXTVENDOR_ARMOR_RANKS[subType] < EXTVENDOR_ARMOR_RANKS[opt]) then
                return false;
            end
        end
    end
    return true;
end

--========================================
-- Returns the optimal armor type for the
-- player's class (factors in level for
-- hunters, shamans, paladins and
-- warriors), as well as the highest
-- armor type the class can ever wear
-- (regardless of level)
--========================================
function ExtVendor_GetOptimalArmorType()

    local EXTVENDOR_DUMMY, cls = UnitClass("player");
    local lvl = UnitLevel("player");

    local optArmor, maxArmor;

    if ((cls == "MAGE") or (cls == "WARLOCK") or (cls == "PRIEST")) then
        optArmor = L["ARMOR_CLOTH"];
        maxArmor = L["ARMOR_CLOTH"];
    elseif ((cls == "ROGUE") or (cls == "DRUID") or (cls == "MONK")) then
        optArmor = L["ARMOR_LEATHER"];
        maxArmor = L["ARMOR_LEATHER"];
    elseif ((cls == "HUNTER") or (cls == "SHAMAN")) then
        if (lvl >= 40) then
            optArmor = L["ARMOR_MAIL"];
        else
            optArmor = L["ARMOR_LEATHER"];
        end
        maxArmor = L["ARMOR_MAIL"];
    elseif ((cls == "PALADIN") or (cls == "WARRIOR") or (cls == "DEATHKNIGHT")) then
        if (lvl >= 40) then
            optArmor = L["ARMOR_PLATE"];
        else
            optArmor = L["ARMOR_MAIL"];
        end
        maxArmor = L["ARMOR_PLATE"];
    end
    return optArmor, maxArmor;
end

--========================================
-- Toggles a boolean config setting
--========================================
function ExtVendor_ToggleSetting(name)
    if (EXTVENDOR_DATA['config'][name]) then
        EXTVENDOR_DATA['config'][name] = false;
    else
        EXTVENDOR_DATA['config'][name] = true;
    end
end

--========================================
-- Sets the minimum quality filter
--========================================
function ExtVendor_SetMinimumQuality(quality)
    EXTVENDOR_SELECTED_QUALITY = math.max(0, math.min(7, quality));
    EXTVENDOR_SPECIFIC_QUALITY = false;
    ExtVendor_UpdateDisplay();
end

--========================================
-- Sets the specific quality filter
--========================================
function ExtVendor_SetSpecificQuality(quality)
    EXTVENDOR_SELECTED_QUALITY = math.max(0, math.min(7, quality));
    EXTVENDOR_SPECIFIC_QUALITY = true;
    ExtVendor_UpdateDisplay();
end

--========================================
-- Output message to chat frame
--========================================
function ExtVendor_Message(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffff00<" .. L["ADDON_TITLE"] .. ">|r " .. msg);
end

--========================================
-- Slash command handler
--========================================
function ExtVendor_CommandHandler(cmd)
    local command = string.lower(cmd or "");
    if (command == "stop" or command == "stopmove" or command == "stop-moving") then
        if (EXTVENDOR_SELECTOR_FRAME and EXTVENDOR_SELECTOR_FRAME.isMoveMode and ExtVendor_EndSelectorMove) then
            ExtVendor_EndSelectorMove();
        else
            ExtVendor_Message(L["SELECTOR_MOVE_ALREADY_OFF"] or "Selector move mode is already off.");
        end
        return;
    end
    if (ExtVendorStandaloneConfig_Open) then
        ExtVendorStandaloneConfig_Open();
    elseif (ExtVendorStandaloneConfig_Toggle) then
        ExtVendorStandaloneConfig_Toggle();
    end
end

--========================================
-- Called with pcall to safely catch
-- errors (fixes battle pet error)
--========================================
function ExtVendor_SetHiddenTooltip(link)
    ExtVendorHiddenTooltip:SetHyperlink(link);
end

--========================================
-- Mouse wheel handler
--========================================
function ExtVendor_OnMouseWheel(self, delta)
    if (delta > 0) then
        if ((MerchantPrevPageButton:IsEnabled()) and (MerchantPrevPageButton:IsVisible())) then
            MerchantPrevPageButton:Click();
        end
    else
        if ((MerchantNextPageButton:IsEnabled()) and (MerchantNextPageButton:IsVisible())) then
            MerchantNextPageButton:Click();
        end
    end
end


--========================================
-- Enables/disables the mouse wheel
-- handler depending on config
--========================================
function ExtVendor_UpdateMouseScrolling(state)
    if (EXTVENDOR_DATA['config']['mousewheel_paging']) then
        MerchantFrame:SetScript("OnMouseWheel", ExtVendor_OnMouseWheel);
    else
        MerchantFrame:SetScript("OnMouseWheel", nil);
    end
end

--========================================
-- Changes the equipment slot filter
--========================================
function ExtVendor_SetSlotFilter(index)
    SLOT_FILTER_INDEX = index;
    ExtVendor_UpdateDisplay();
end

--========================================
-- Sets the scale of the vendor frame to
-- the configured scale
--========================================
function ExtVendor_UpdateScale()
    MerchantFrame:SetScale(EXTVENDOR_DATA['config']['scale']);
end

--========================================
-- Returns how many of an item of the
-- specified ID is in the player's bags
--========================================
function ExtVendor_HasItemInBags(itemId)
    if (not itemId) then
        return 0;
    end

    local count = 0;
    for bag = 0, 4, 1 do
        if (GetContainerNumSlots(bag)) then
            for slot = 1, GetContainerNumSlots(bag), 1 do
                local id = GetContainerItemID(bag, slot);
                if (id == itemId) then
                    count = count + 1;
                end
            end
        end
    end
    return count;
end
