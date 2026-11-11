local L = LibStub("AceLocale-3.0"):GetLocale("ExtVendor", true);

--[[
    Standalone configuration window for the ExtVendor fork.

    This intentionally uses only Blizzard/Wrath UI primitives. The visual
    structure is inspired by the clean dark-panel conventions common to
    Skinner, AceGUI/kgPanels and ElvUI, but it does not depend on or embed
    code from any of those addons.
]]

local EVSC = {
    frame = nil,
    pages = {},
    navButtons = {},
    controls = {},
    activePage = "general",
};

local ACCENT_R, ACCENT_G, ACCENT_B = 0.95, 0.68, 0.20;
local BG_R, BG_G, BG_B = 0.045, 0.050, 0.060;
local PANEL_R, PANEL_G, PANEL_B = 0.075, 0.080, 0.095;
local BORDER_R, BORDER_G, BORDER_B = 0.20, 0.21, 0.24;
local TEXT_R, TEXT_G, TEXT_B = 0.92, 0.92, 0.92;
local MUTED_R, MUTED_G, MUTED_B = 0.58, 0.60, 0.64;

local BACKDROP = {
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 10,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
};

local THIN_BACKDROP = {
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 8,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
};

local function EVSC_SetBackdrop(frame, r, g, b, a, br, bg, bb, ba)
    frame:SetBackdrop(THIN_BACKDROP);
    frame:SetBackdropColor(r or PANEL_R, g or PANEL_G, b or PANEL_B, a or 0.96);
    frame:SetBackdropBorderColor(br or BORDER_R, bg or BORDER_G, bb or BORDER_B, ba or 1);
end

local function EVSC_CreateSolid(parent, layer, r, g, b, a)
    local tex = parent:CreateTexture(nil, layer or "BACKGROUND");
    tex:SetTexture(r, g, b, a or 1);
    return tex;
end

local function EVSC_CreateText(parent, text, fontObject, point, relativeTo, relativePoint, x, y)
    local fs = parent:CreateFontString(nil, "ARTWORK", fontObject or "GameFontNormal");
    fs:SetText(text or "");
    fs:SetPoint(point or "TOPLEFT", relativeTo or parent, relativePoint or point or "TOPLEFT", x or 0, y or 0);
    fs:SetWordWrap(true);
    fs:SetJustifyV("MIDDLE");
    return fs;
end

local function EVSC_ShowTooltip(owner, title, body)
    if (not body or body == "") then return; end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT");
    if (title and title ~= "") then
        GameTooltip:SetText(title, 1, 0.82, 0, 1, true);
        GameTooltip:AddLine(body, 1, 1, 1, true);
    else
        GameTooltip:SetText(body, 1, 1, 1, 1, true);
    end
    GameTooltip:Show();
end

local function EVSC_HideTooltip()
    GameTooltip:Hide();
end

local function EVSC_CreateButton(parent, text, width, height)
    local button = CreateFrame("Button", nil, parent);
    button:SetWidth(width or 130);
    button:SetHeight(height or 28);
    EVSC_SetBackdrop(button, 0.10, 0.105, 0.12, 1, 0.27, 0.28, 0.31, 1);

    local label = button:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    label:SetPoint("CENTER", button, "CENTER", 0, 0);
    label:SetText(text or "");
    label:SetTextColor(TEXT_R, TEXT_G, TEXT_B);
    button.label = label;

    button:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.15, 0.155, 0.18, 1);
        self:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 0.75);
    end);
    button:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.10, 0.105, 0.12, 1);
        self:SetBackdropBorderColor(0.27, 0.28, 0.31, 1);
    end);
    button:SetScript("OnMouseDown", function(self)
        self.label:SetPoint("CENTER", self, "CENTER", 1, -1);
    end);
    button:SetScript("OnMouseUp", function(self)
        self.label:SetPoint("CENTER", self, "CENTER", 0, 0);
    end);
    return button;
end


local function EVSC_Clamp(value, low, high)
    if (value < low) then return low; end
    if (value > high) then return high; end
    return value;
end

local function EVSC_OpenColorPicker(r, g, b, callback)
    local previousValues = {r, g, b};
    local function pickerCallback(restore)
        local nr, ng, nb;
        if (type(restore) == "table") then
            nr, ng, nb = restore[1], restore[2], restore[3];
        else
            nr, ng, nb = ColorPickerFrame:GetColorRGB();
        end
        callback(nr, ng, nb);
    end

    ColorPickerFrame.func = pickerCallback;
    ColorPickerFrame.opacityFunc = nil;
    ColorPickerFrame.cancelFunc = pickerCallback;
    ColorPickerFrame.hasOpacity = false;
    ColorPickerFrame.previousValues = previousValues;
    ColorPickerFrame:SetColorRGB(r, g, b);
    ColorPickerFrame:Hide();
    ColorPickerFrame:Show();
end

local function EVSC_CreateValueSlider(parent, labelText, key, y, minValue, maxValue, valueStep, tooltip, onChanged, formatter)
    local label = EVSC_CreateText(parent, labelText, "GameFontHighlight", "TOPLEFT", parent, "TOPLEFT", 14, y);
    label:SetTextColor(TEXT_R, TEXT_G, TEXT_B);
    local valueLabel = EVSC_CreateText(parent, "", "GameFontNormal", "TOPRIGHT", parent, "TOPRIGHT", -16, y);
    valueLabel:SetTextColor(ACCENT_R, ACCENT_G, ACCENT_B);
    valueLabel:SetWidth(62);
    valueLabel:SetJustifyH("RIGHT");
    label:SetPoint("RIGHT", valueLabel, "LEFT", -8, 0);
    label:SetHeight(18);
    label:SetWordWrap(true);

    local slider = CreateFrame("Slider", nil, parent);
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, y - 28);
    slider:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -16, y - 28);
    slider:SetHeight(18);
    slider:SetOrientation("HORIZONTAL");
    slider:SetMinMaxValues(minValue, maxValue);
    slider:SetValueStep(valueStep or 0.01);
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal");
    local thumb = slider:GetThumbTexture();
    if (thumb) then thumb:SetWidth(16); thumb:SetHeight(16); end
    local track = EVSC_CreateSolid(slider, "BACKGROUND", 0.20, 0.21, 0.24, 1);
    track:SetHeight(4);
    track:SetPoint("LEFT", slider, "LEFT", 0, 0);
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0);

    slider:SetScript("OnValueChanged", function(self, value)
        local step = valueStep or 0.01;
        if (step > 0) then
            value = math.floor((value / step) + 0.5) * step;
        end
        if (formatter) then
            valueLabel:SetText(formatter(value));
        else
            valueLabel:SetText(string.format("%.2f", value));
        end
        if (self.refreshing) then return; end
        EXTVENDOR_DATA['config'][key] = value;
        if (onChanged) then onChanged(value); end
    end);
    slider:SetScript("OnEnter", function(self)
        EVSC_ShowTooltip(self, labelText, tooltip);
    end);
    slider:SetScript("OnLeave", EVSC_HideTooltip);
    slider.Refresh = function(self)
        self.refreshing = true;
        local value = EXTVENDOR_DATA['config'][key] or minValue;
        self:SetValue(value);
        if (formatter) then
            valueLabel:SetText(formatter(value));
        else
            valueLabel:SetText(string.format("%.2f", value));
        end
        self.refreshing = false;
    end;
    table.insert(EVSC.controls, slider);
    return slider;
end

local function EVSC_CreateColorSwatch(parent, labelText, y, tooltip, keys, onChanged)
    local row = CreateFrame("Button", nil, parent);
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y);
    row:SetPoint("RIGHT", parent, "RIGHT", -14, 0);
    row:SetHeight(24);

    local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight");
    label:SetPoint("LEFT", row, "LEFT", 0, 0);
    label:SetText(labelText);
    label:SetTextColor(TEXT_R, TEXT_G, TEXT_B);

    local swatch = CreateFrame("Button", nil, row);
    swatch:SetWidth(52);
    swatch:SetHeight(20);
    swatch:SetPoint("RIGHT", row, "RIGHT", 0, 0);
    label:SetPoint("RIGHT", swatch, "LEFT", -10, 0);
    label:SetWordWrap(true);
    EVSC_SetBackdrop(swatch, 0.04, 0.04, 0.05, 1, 0.30, 0.31, 0.34, 1);
    local fill = swatch:CreateTexture(nil, "ARTWORK");
    fill:SetPoint("TOPLEFT", swatch, "TOPLEFT", 4, -4);
    fill:SetPoint("BOTTOMRIGHT", swatch, "BOTTOMRIGHT", -4, 4);
    swatch.fill = fill;

    local function refresh()
        local cfg = EXTVENDOR_DATA['config'];
        local r = cfg[keys[1]] or 1;
        local g = cfg[keys[2]] or 1;
        local b = cfg[keys[3]] or 1;
        fill:SetTexture(r, g, b, 1);
    end

    swatch:SetScript("OnClick", function()
        local cfg = EXTVENDOR_DATA['config'];
        EVSC_OpenColorPicker(cfg[keys[1]] or 1, cfg[keys[2]] or 1, cfg[keys[3]] or 1, function(r, g, b)
            cfg[keys[1]] = r;
            cfg[keys[2]] = g;
            cfg[keys[3]] = b;
            refresh();
            if (onChanged) then onChanged(); end
        end);
    end);
    swatch:SetScript("OnEnter", function(self)
        EVSC_ShowTooltip(self, labelText, tooltip);
    end);
    swatch:SetScript("OnLeave", EVSC_HideTooltip);

    row.Refresh = refresh;
    table.insert(EVSC.controls, row);
    return row;
end

local function EVSC_ResetSelectorStyle()
    local c = EXTVENDOR_DATA['config'];
    c['selector_bg_r'] = 0.05;
    c['selector_bg_g'] = 0.05;
    c['selector_bg_b'] = 0.06;
    c['selector_bg_alpha'] = 0.88;
    c['selector_bg_contrast'] = 1.0;
    c['selector_text_alpha'] = 1.0;
    c['selector_text_contrast'] = 1.0;
    c['selector_text_normal_r'] = 0.82;
    c['selector_text_normal_g'] = 0.84;
    c['selector_text_normal_b'] = 0.88;
    c['selector_text_active_r'] = 1.0;
    c['selector_text_active_g'] = 0.82;
    c['selector_text_active_b'] = 0.18;
    c['selector_text_hover_r'] = 1.0;
    c['selector_text_hover_g'] = 0.93;
    c['selector_text_hover_b'] = 0.50;
    if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end
    ExtVendorStandaloneConfig_Refresh();
end

local function EVSC_CreateSection(parent, title, topOffset, height)
    local section = CreateFrame("Frame", nil, parent);
    section:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, topOffset);
    section:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, topOffset);
    section:SetHeight(height);
    EVSC_SetBackdrop(section, PANEL_R, PANEL_G, PANEL_B, 0.88, 0.18, 0.19, 0.22, 1);

    local header = EVSC_CreateText(section, title, "GameFontNormal", "TOPLEFT", section, "TOPLEFT", 14, -12);
    header:SetPoint("RIGHT", section, "RIGHT", -14, -12);
    header:SetHeight(18);
    header:SetWordWrap(true);
    header:SetTextColor(ACCENT_R, ACCENT_G, ACCENT_B);

    local line = EVSC_CreateSolid(section, "ARTWORK", ACCENT_R, ACCENT_G, ACCENT_B, 0.65);
    line:SetHeight(1);
    line:SetPoint("TOPLEFT", section, "TOPLEFT", 14, -32);
    line:SetPoint("TOPRIGHT", section, "TOPRIGHT", -14, -32);
    return section;
end

local function EVSC_CreateToggle(parent, y, labelText, tooltip, key, onChanged)
    local row = CreateFrame("Button", nil, parent);
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y);
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -14, y);
    row:SetHeight(34);

    local box = CreateFrame("Frame", nil, row);
    box:SetWidth(19);
    box:SetHeight(19);
    box:SetPoint("LEFT", row, "LEFT", 0, 0);
    EVSC_SetBackdrop(box, 0.035, 0.038, 0.045, 1, 0.32, 0.33, 0.36, 1);

    local check = box:CreateTexture(nil, "ARTWORK");
    check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check");
    check:SetPoint("TOPLEFT", box, "TOPLEFT", -2, 2);
    check:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 2, -2);
    check:Hide();

    local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight");
    label:SetPoint("LEFT", box, "RIGHT", 10, 0);
    label:SetPoint("RIGHT", row, "RIGHT", -4, 0);
    label:SetJustifyH("LEFT");
    label:SetWordWrap(true);
    label:SetText(labelText or key);
    label:SetTextColor(TEXT_R, TEXT_G, TEXT_B);

    row.tooltipTitle = labelText;
    row.tooltip = tooltip;
    row.settingKey = key;
    row.box = box;
    row.check = check;
    row.onChanged = onChanged;

    row.Refresh = function(self)
        local value = false;
        if (EXTVENDOR_DATA and EXTVENDOR_DATA['config']) then
            value = EXTVENDOR_DATA['config'][self.settingKey] and true or false;
        end
        if (value) then
            self.check:Show();
            self.box:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 1);
        else
            self.check:Hide();
            self.box:SetBackdropBorderColor(0.32, 0.33, 0.36, 1);
        end
    end;

    row:SetScript("OnClick", function(self)
        if (not EXTVENDOR_DATA or not EXTVENDOR_DATA['config']) then return; end
        local value = not EXTVENDOR_DATA['config'][self.settingKey];
        EXTVENDOR_DATA['config'][self.settingKey] = value;
        if (self.onChanged) then self.onChanged(value); end
        self:Refresh();
        PlaySound(value and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff");
    end);
    row:SetScript("OnEnter", function(self)
        self.box:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 1);
        EVSC_ShowTooltip(self, self.tooltipTitle, self.tooltip);
    end);
    row:SetScript("OnLeave", function(self)
        self:Refresh();
        EVSC_HideTooltip();
    end);

    table.insert(EVSC.controls, row);
    return row;
end

local function EVSC_CreateInfoText(parent, text, y)
    local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 14, y);
    fs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -14, y);
    fs:SetJustifyH("LEFT");
    fs:SetJustifyV("TOP");
    fs:SetWordWrap(true);
    fs:SetHeight(34);
    fs:SetText(text or "");
    fs:SetTextColor(MUTED_R, MUTED_G, MUTED_B);
    return fs;
end

local function EVSC_SetBooleanAndRefresh(key, value, refreshMerchant)
    if (not EXTVENDOR_DATA or not EXTVENDOR_DATA['config']) then return; end
    EXTVENDOR_DATA['config'][key] = value;
    if (refreshMerchant and ExtVendor_UpdateDisplay) then
        ExtVendor_UpdateDisplay();
    end
end

local function EVSC_CreateGeneralPage(parent)
    local page = CreateFrame("Frame", nil, parent);
    page:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0);
    page:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0);
    page:SetHeight(420);

    local layout = EVSC_CreateSection(page, L["STANDALONE_MERCHANT_LAYOUT"], -8, 112);
    EVSC_CreateInfoText(layout, L["STANDALONE_PAGE_SIZE_DESC"], -42);

    local sizes = {10, 20, 30, 40};
    local labels = {L["STANDALONE_PAGE_10"], "20", "30", "40"};
    local segmentButtons = {};
    for i = 1, 4 do
        local btn = CreateFrame("Button", nil, layout);
        btn:SetWidth(i == 1 and 130 or 92);
        btn:SetHeight(28);
        if (i == 1) then
            btn:SetPoint("BOTTOMLEFT", layout, "BOTTOMLEFT", 14, 12);
        else
            btn:SetPoint("LEFT", segmentButtons[i - 1], "RIGHT", 6, 0);
        end
        EVSC_SetBackdrop(btn, 0.09, 0.095, 0.11, 1, 0.25, 0.26, 0.29, 1);
        local text = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall");
        text:SetPoint("CENTER", btn, "CENTER", 0, 0);
        text:SetText(labels[i]);
        btn.text = text;
        btn.pageSize = sizes[i];
        btn:SetScript("OnClick", function(self)
            ExtVendor_ApplyItemsPerPage(self.pageSize);
            ExtVendorStandaloneConfig_Refresh();
            PlaySound("igMainMenuOptionCheckBoxOn");
        end);
        btn:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 0.85);
        end);
        btn:SetScript("OnLeave", function(self)
            if (EXTVENDOR_DATA['config']['items_per_page'] ~= self.pageSize) then
                self:SetBackdropBorderColor(0.25, 0.26, 0.29, 1);
            end
        end);
        btn.Refresh = function(self)
            if (EXTVENDOR_DATA['config']['items_per_page'] == self.pageSize) then
                self:SetBackdropColor(0.16, 0.125, 0.065, 1);
                self:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 1);
                self.text:SetTextColor(1, 0.86, 0.48);
            else
                self:SetBackdropColor(0.09, 0.095, 0.11, 1);
                self:SetBackdropBorderColor(0.25, 0.26, 0.29, 1);
                self.text:SetTextColor(TEXT_R, TEXT_G, TEXT_B);
            end
        end;
        table.insert(segmentButtons, btn);
        table.insert(EVSC.controls, btn);
    end

    local interface = EVSC_CreateSection(page, L["STANDALONE_INTERFACE"], -132, 246);

    local scaleLabel = EVSC_CreateText(interface, L["STANDALONE_SCALE"], "GameFontHighlight", "TOPLEFT", interface, "TOPLEFT", 14, -48);
    scaleLabel:SetTextColor(TEXT_R, TEXT_G, TEXT_B);
    local scaleValue = EVSC_CreateText(interface, "100%", "GameFontNormal", "TOPRIGHT", interface, "TOPRIGHT", -16, -48);
    scaleValue:SetTextColor(ACCENT_R, ACCENT_G, ACCENT_B);

    local slider = CreateFrame("Slider", nil, interface);
    slider:SetPoint("TOPLEFT", interface, "TOPLEFT", 16, -77);
    slider:SetPoint("TOPRIGHT", interface, "TOPRIGHT", -16, -77);
    slider:SetHeight(18);
    slider:SetOrientation("HORIZONTAL");
    slider:SetMinMaxValues(75, 125);
    slider:SetValueStep(5);
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal");
    local thumb = slider:GetThumbTexture();
    if (thumb) then
        thumb:SetWidth(16);
        thumb:SetHeight(16);
    end
    local track = EVSC_CreateSolid(slider, "BACKGROUND", 0.20, 0.21, 0.24, 1);
    track:SetHeight(4);
    track:SetPoint("LEFT", slider, "LEFT", 0, 0);
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0);

    local low = EVSC_CreateText(interface, "75%", "GameFontDisableSmall", "TOPLEFT", slider, "BOTTOMLEFT", 0, -1);
    local high = EVSC_CreateText(interface, "125%", "GameFontDisableSmall", "TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1);
    low:SetTextColor(MUTED_R, MUTED_G, MUTED_B);
    high:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    slider:SetScript("OnValueChanged", function(self, value)
        value = math.floor((value + 2.5) / 5) * 5;
        scaleValue:SetText(value .. "%");
        if (self.refreshing) then return; end
        EXTVENDOR_DATA['config']['scale'] = value * 0.01;
        ExtVendor_UpdateScale();
    end);
    slider:SetScript("OnEnter", function(self)
        EVSC_ShowTooltip(self, L["STANDALONE_SCALE"], L["OPTION_SCALE_TOOLTIP"]);
    end);
    slider:SetScript("OnLeave", EVSC_HideTooltip);
    slider.Refresh = function(self)
        self.refreshing = true;
        self:SetValue((EXTVENDOR_DATA['config']['scale'] or 1) * 100);
        scaleValue:SetText(math.floor(((EXTVENDOR_DATA['config']['scale'] or 1) * 100) + 0.5) .. "%");
        self.refreshing = false;
    end;
    table.insert(EVSC.controls, slider);

    EVSC_CreateToggle(interface, -132, L["OPTION_STARTUP_MESSAGE"], L["OPTION_STARTUP_MESSAGE_TOOLTIP"], "show_load_message", nil);
    EVSC_CreateToggle(interface, -170, L["OPTION_MOUSEWHEEL_PAGING"], L["OPTION_MOUSEWHEEL_PAGING_TOOLTIP"], "mousewheel_paging",
        function() ExtVendor_UpdateMouseScrolling(); end);

    return page;
end

local function EVSC_CreateSelectorsPage(parent)
    local page = CreateFrame("Frame", nil, parent);
    page:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0);
    page:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0);
    page:SetHeight(780);

    local general = EVSC_CreateSection(page, L["STANDALONE_SELECTORS"], -8, 270);
    EVSC_CreateInfoText(general, L["STANDALONE_SELECTORS_DESC"], -42);
    EVSC_CreateToggle(general, -78, L["STANDALONE_SELECTOR_ENABLE"], L["STANDALONE_SELECTOR_ENABLE_TT"], "show_selector_strip",
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end);

    local sizeLabel = EVSC_CreateText(general, L["STANDALONE_SELECTOR_SIZE"], "GameFontHighlight", "TOPLEFT", general, "TOPLEFT", 14, -116);
    sizeLabel:SetTextColor(TEXT_R, TEXT_G, TEXT_B);

    local sizeButtons = {};
    local sizeData = {
        { key = 'compact', label = L["STANDALONE_SELECTOR_SIZE_COMPACT"] },
        { key = 'normal', label = L["STANDALONE_SELECTOR_SIZE_NORMAL"] },
        { key = 'large', label = L["STANDALONE_SELECTOR_SIZE_LARGE"] },
    };
    for i = 1, 3 do
        local btn = CreateFrame("Button", nil, general);
        btn:SetWidth(100);
        btn:SetHeight(26);
        if (i == 1) then
            btn:SetPoint("TOPLEFT", general, "TOPLEFT", 150, -110);
        else
            btn:SetPoint("LEFT", sizeButtons[i - 1], "RIGHT", 6, 0);
        end
        EVSC_SetBackdrop(btn, 0.09, 0.095, 0.11, 1, 0.25, 0.26, 0.29, 1);
        local fs = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall");
        fs:SetPoint("LEFT", btn, "LEFT", 4, 0);
        fs:SetPoint("RIGHT", btn, "RIGHT", -4, 0);
        fs:SetJustifyH("CENTER");
        fs:SetWordWrap(true);
        fs:SetText(sizeData[i].label);
        btn.text = fs;
        btn.value = sizeData[i].key;
        btn:SetScript("OnClick", function(self)
            if (ExtVendor_SetSelectorSizePreset) then ExtVendor_SetSelectorSizePreset(self.value); end
            ExtVendorStandaloneConfig_Refresh();
            PlaySound("igMainMenuOptionCheckBoxOn");
        end);
        btn.Refresh = function(self)
            local active = (EXTVENDOR_DATA['config']['selector_size'] or 'normal') == self.value;
            if (active) then
                self:SetBackdropColor(0.16, 0.125, 0.065, 1);
                self:SetBackdropBorderColor(ACCENT_R, ACCENT_G, ACCENT_B, 1);
                self.text:SetTextColor(1, 0.86, 0.48);
            else
                self:SetBackdropColor(0.09, 0.095, 0.11, 1);
                self:SetBackdropBorderColor(0.25, 0.26, 0.29, 1);
                self.text:SetTextColor(TEXT_R, TEXT_G, TEXT_B);
            end
        end;
        table.insert(sizeButtons, btn);
        table.insert(EVSC.controls, btn);
    end

    EVSC_CreateToggle(general, -148, L["STANDALONE_SELECTOR_REMEMBER_POSITION"], L["STANDALONE_SELECTOR_REMEMBER_POSITION_TT"], "selector_remember_position_by_count",
        function(value) if (ExtVendor_SetSelectorRememberPositionByCount) then ExtVendor_SetSelectorRememberPositionByCount(value); end end);

    local moveHelp = EVSC_CreateInfoText(general, L["STANDALONE_SELECTOR_MOVE_DESC"], -183);
    moveHelp:SetHeight(34);

    local moveButton = EVSC_CreateButton(general, L["STANDALONE_SELECTOR_MOVE"], 120, 28);
    moveButton:SetPoint("BOTTOMLEFT", general, "BOTTOMLEFT", 14, 12);
    moveButton:SetScript("OnClick", function()
        if (ExtVendor_BeginSelectorMove) then ExtVendor_BeginSelectorMove(); end
        ExtVendorStandaloneConfig_Refresh();
    end);
    moveButton.Refresh = function(self)
        local moving = EXTVENDOR_SELECTOR_FRAME and EXTVENDOR_SELECTOR_FRAME.isMoveMode;
        self:SetEnabled(not moving);
        self:SetAlpha(moving and 0.55 or 1);
    end;

    local stopButton = EVSC_CreateButton(general, L["STANDALONE_SELECTOR_STOP_MOVE"], 145, 28);
    stopButton:SetPoint("LEFT", moveButton, "RIGHT", 8, 0);
    stopButton:SetScript("OnClick", function()
        if (ExtVendor_EndSelectorMove) then ExtVendor_EndSelectorMove(); end
        ExtVendorStandaloneConfig_Refresh();
    end);
    stopButton.Refresh = function(self)
        local moving = EXTVENDOR_SELECTOR_FRAME and EXTVENDOR_SELECTOR_FRAME.isMoveMode;
        self:SetEnabled(moving and true or false);
        self:SetAlpha(moving and 1 or 0.55);
    end;

    local resetPosButton = EVSC_CreateButton(general, L["STANDALONE_SELECTOR_RESET_POS"], 130, 28);
    resetPosButton:SetPoint("LEFT", stopButton, "RIGHT", 8, 0);
    resetPosButton:SetScript("OnClick", function()
        if (ExtVendor_ResetSelectorPosition) then ExtVendor_ResetSelectorPosition(); end
        ExtVendorStandaloneConfig_Refresh();
    end);

    EVSC.selectorMoveButton = moveButton;
    EVSC.selectorStopMoveButton = stopButton;
    table.insert(EVSC.controls, moveButton);
    table.insert(EVSC.controls, stopButton);
    table.insert(EVSC.controls, resetPosButton);

    local bg = EVSC_CreateSection(page, L["STANDALONE_SELECTOR_BG"], -288, 190);
    EVSC_CreateColorSwatch(bg, L["STANDALONE_SELECTOR_BG_COLOR"], -50, nil,
        {"selector_bg_r", "selector_bg_g", "selector_bg_b"},
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end);
    EVSC_CreateValueSlider(bg, L["STANDALONE_SELECTOR_BG_ALPHA"], "selector_bg_alpha", -84, 0.20, 1.00, 0.01, nil,
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end,
        function(value) return string.format("%d%%", math.floor((value * 100) + 0.5)); end);
    EVSC_CreateValueSlider(bg, L["STANDALONE_SELECTOR_BG_CONTRAST"], "selector_bg_contrast", -132, 0.50, 1.50, 0.05, nil,
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end,
        function(value) return string.format("%.2fx", value); end);

    local textStyle = EVSC_CreateSection(page, L["STANDALONE_SELECTOR_TEXT"], -490, 270);
    EVSC_CreateColorSwatch(textStyle, L["STANDALONE_SELECTOR_TEXT_NORMAL"], -50, nil,
        {"selector_text_normal_r", "selector_text_normal_g", "selector_text_normal_b"},
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end);
    EVSC_CreateColorSwatch(textStyle, L["STANDALONE_SELECTOR_TEXT_ACTIVE"], -80, nil,
        {"selector_text_active_r", "selector_text_active_g", "selector_text_active_b"},
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end);
    EVSC_CreateColorSwatch(textStyle, L["STANDALONE_SELECTOR_TEXT_HOVER"], -110, nil,
        {"selector_text_hover_r", "selector_text_hover_g", "selector_text_hover_b"},
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end);
    EVSC_CreateValueSlider(textStyle, L["STANDALONE_SELECTOR_TEXT_ALPHA"], "selector_text_alpha", -138, 0.20, 1.00, 0.01, nil,
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end,
        function(value) return string.format("%d%%", math.floor((value * 100) + 0.5)); end);
    EVSC_CreateValueSlider(textStyle, L["STANDALONE_SELECTOR_TEXT_CONTRAST"], "selector_text_contrast", -186, 0.50, 1.50, 0.05, nil,
        function() if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end end,
        function(value) return string.format("%.2fx", value); end);

    local resetStyle = EVSC_CreateButton(textStyle, L["STANDALONE_SELECTOR_RESET_STYLE"], 170, 28);
    resetStyle:SetPoint("BOTTOMLEFT", textStyle, "BOTTOMLEFT", 14, 12);
    resetStyle:SetScript("OnClick", EVSC_ResetSelectorStyle);
    local textNote = EVSC_CreateText(textStyle, L["STANDALONE_SELECTOR_PREVIEW_NOTE"], "GameFontHighlightSmall", "LEFT", resetStyle, "RIGHT", 10, 0);
    textNote:SetPoint("RIGHT", textStyle, "RIGHT", -14, 0);
    textNote:SetHeight(38);
    textNote:SetWordWrap(true);
    textNote:SetJustifyH("LEFT");
    textNote:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    return page;
end

local function EVSC_CreateFiltersPage(parent)
    local page = CreateFrame("Frame", nil, parent);
    page:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0);
    page:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0);
    page:SetHeight(530);

    local section = EVSC_CreateSection(page, L["STANDALONE_FILTERING"], -8, 344);
    EVSC_CreateInfoText(section, L["STANDALONE_FILTER_DESC"], -42);

    EVSC_CreateToggle(section, -78, L["STANDALONE_HIDE_UNUSABLE"], L["STANDALONE_HIDE_UNUSABLE_TT"], "usable_items",
        function() ExtVendor_UpdateDisplay(); end);
    EVSC_CreateToggle(section, -114, L["HIDE_FILTERED"], L["STANDALONE_HIDE_FILTERED_TT"], "hide_filtered",
        function() ExtVendor_UpdateDisplay(); end);
    EVSC_CreateToggle(section, -150, L["HIDE_KNOWN_RECIPES"], L["STANDALONE_HIDE_KNOWN_TT"], "hide_known_recipes",
        function() ExtVendor_UpdateDisplay(); end);
    EVSC_CreateToggle(section, -186, L["FILTER_PURCHASED"], L["STANDALONE_FILTER_PURCHASED_TT"], "filter_purchased_recipes",
        function() ExtVendor_UpdateDisplay(); end);
    EVSC_CreateToggle(section, -222, L["FILTER_SUBOPTIMAL"], L["STANDALONE_FILTER_SUBOPTIMAL_TT"], "optimal_armor",
        function() ExtVendor_UpdateDisplay(); end);
    EVSC_CreateToggle(section, -258, L["OPTION_FILTER_SUBARMOR_SHOW"], L["OPTION_FILTER_SUBARMOR_SHOW_TOOLTIP"], "show_suboptimal_armor",
        function() ExtVendor_UpdateDisplay(); end);

    local note = EVSC_CreateSection(page, L["STANDALONE_FILTER_MENU"], -368, 122);
    EVSC_CreateInfoText(note, L["STANDALONE_FILTER_MENU_DESC"], -42);

    return page;
end

local function EVSC_CreateQuickVendorPage(parent)
    local page = CreateFrame("Frame", nil, parent);
    page:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0);
    page:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0);
    page:SetHeight(530);

    local section = EVSC_CreateSection(page, L["STANDALONE_QUICKVENDOR_RULES"], -8, 300);
    EVSC_CreateInfoText(section, L["STANDALONE_QUICKVENDOR_DESC"], -42);

    EVSC_CreateToggle(section, -78, L["OPTION_QUICKVENDOR_ENABLEBUTTON"], L["OPTION_QUICKVENDOR_ENABLEBUTTON_TOOLTIP"], "enable_quickvendor",
        function() ExtVendor_UpdateQuickVendorButtonVisibility(); end);
    EVSC_CreateToggle(section, -114, L["OPTION_QUICKVENDOR_SUBARMOR"], L["OPTION_QUICKVENDOR_SUBARMOR_TOOLTIP"] .. "\n\n|cff00ff00" .. L["QUICKVENDOR_SOULBOUND"], "quickvendor_suboptimal", nil);
    EVSC_CreateToggle(section, -150, L["OPTION_QUICKVENDOR_ALREADYKNOWN"], L["OPTION_QUICKVENDOR_ALREADYKNOWN_TOOLTIP"] .. "\n\n|cff00ff00" .. L["QUICKVENDOR_SOULBOUND"], "quickvendor_alreadyknown", nil);
    EVSC_CreateToggle(section, -186, L["OPTION_QUICKVENDOR_UNUSABLE"], L["OPTION_QUICKVENDOR_UNUSABLE_TOOLTIP"] .. "\n\n|cff00ff00" .. L["QUICKVENDOR_SOULBOUND"], "quickvendor_unusable", nil);
    EVSC_CreateToggle(section, -222, L["OPTION_QUICKVENDOR_WHITEGEAR"], L["OPTION_QUICKVENDOR_WHITEGEAR_TOOLTIP"], "quickvendor_whitegear", nil);

    local lists = EVSC_CreateSection(page, L["QUICKVENDOR_CONFIG_HEADER"], -324, 166);
    EVSC_CreateInfoText(lists, L["STANDALONE_LISTS_DESC"], -42);

    local listsButton = EVSC_CreateButton(lists, L["CONFIGURE_QUICKVENDOR"], 230, 30);
    listsButton:SetPoint("TOPLEFT", lists, "TOPLEFT", 14, -86);
    listsButton:SetScript("OnClick", function()
        if (EVSC.frame) then EVSC.frame:Hide(); end
        if (ExtVendor_QVConfigFrame) then ExtVendor_QVConfigFrame:Show(); end
    end);

    local safety = lists:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
    safety:SetPoint("LEFT", listsButton, "RIGHT", 14, 0);
    safety:SetPoint("RIGHT", lists, "RIGHT", -14, 0);
    safety:SetJustifyH("LEFT");
    safety:SetJustifyV("MIDDLE");
    safety:SetWordWrap(true);
    safety:SetHeight(46);
    safety:SetText(L["STANDALONE_LISTS_SAFETY"]);
    safety:SetTextColor(0.72, 0.74, 0.78);

    return page;
end

local function EVSC_CreateAboutPage(parent)
    local page = CreateFrame("Frame", nil, parent);
    page:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0);
    page:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0);
    page:SetHeight(530);

    local section = EVSC_CreateSection(page, L["ABOUT"], -8, 244);

    local logo = CreateFrame("Frame", nil, section);
    logo:SetWidth(64);
    logo:SetHeight(64);
    logo:SetPoint("TOPLEFT", section, "TOPLEFT", 16, -48);
    EVSC_SetBackdrop(logo, 0.12, 0.09, 0.04, 1, ACCENT_R, ACCENT_G, ACCENT_B, 1);
    local ev = EVSC_CreateText(logo, "EV", "GameFontNormalHuge", "CENTER", logo, "CENTER", 0, 0);
    ev:SetTextColor(ACCENT_R, ACCENT_G, ACCENT_B);

    local title = EVSC_CreateText(section, L["ADDON_TITLE"], "GameFontNormalLarge", "TOPLEFT", section, "TOPLEFT", 96, -48);
    title:SetPoint("RIGHT", section, "RIGHT", -14, -48);
    title:SetTextColor(1, 0.84, 0.46);
    local version = EVSC_CreateText(section, "v" .. (EXTVENDOR_VERSION or ""), "GameFontHighlight", "TOPLEFT", title, "BOTTOMLEFT", 0, -6);
    version:SetTextColor(TEXT_R, TEXT_G, TEXT_B);

    local build = EVSC_CreateText(section, L["STANDALONE_BUILD"] .. ": |cffffffff" .. (GetAddOnMetadata("ExtVendor", "X-ExtVendorBuild") or "-") .. "|r", "GameFontHighlightSmall", "TOPLEFT", section, "TOPLEFT", 16, -134);
    build:SetPoint("RIGHT", section, "RIGHT", -16, -134);
    local original = EVSC_CreateText(section, L["STANDALONE_ORIGINAL"] .. ": |cffffffffv" .. (GetAddOnMetadata("ExtVendor", "X-Original-Version") or GetAddOnMetadata("ExtVendor", "Version") or "-") .. "|r", "GameFontHighlightSmall", "TOPLEFT", section, "TOPLEFT", 16, -154);
    original:SetPoint("RIGHT", section, "RIGHT", -16, -154);
    local maintainer = EVSC_CreateText(section, L["STANDALONE_MAINTAINER"] .. ": |cffffffff" .. (GetAddOnMetadata("ExtVendor", "X-Maintainer") or "-") .. "|r", "GameFontHighlightSmall", "TOPLEFT", section, "TOPLEFT", 16, -174);
    maintainer:SetPoint("RIGHT", section, "RIGHT", -16, -174);
    build:SetHeight(18);
    original:SetHeight(18);
    maintainer:SetHeight(18);
    build:SetTextColor(MUTED_R, MUTED_G, MUTED_B);
    original:SetTextColor(MUTED_R, MUTED_G, MUTED_B);
    maintainer:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    local info = EVSC_CreateSection(page, L["STANDALONE_ACCESS"], -268, 222);
    EVSC_CreateInfoText(info, L["STANDALONE_ACCESS_DESC"], -42);

    local listButton = EVSC_CreateButton(info, L["CONFIGURE_QUICKVENDOR"], 230, 30);
    listButton:SetPoint("TOPLEFT", info, "TOPLEFT", 14, -88);
    listButton:SetScript("OnClick", function()
        if (EVSC.frame) then EVSC.frame:Hide(); end
        if (ExtVendor_QVConfigFrame) then ExtVendor_QVConfigFrame:Show(); end
    end);

    local slash = EVSC_CreateText(info, L["STANDALONE_SLASH"] .. ": |cffffffff/evui|r  |cff808080/evconfig|r  |cff808080/evcfg|r", "GameFontHighlightSmall", "TOPLEFT", listButton, "BOTTOMLEFT", 0, -16);
    slash:SetPoint("RIGHT", info, "RIGHT", -14, -16);
    slash:SetHeight(34);
    slash:SetWordWrap(true);
    slash:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    return page;
end

local function EVSC_UpdateNav()
    for key, button in pairs(EVSC.navButtons) do
        local active = (key == EVSC.activePage);
        if (active) then
            button:SetBackdropColor(0.105, 0.09, 0.06, 1);
            button:SetBackdropBorderColor(0.24, 0.22, 0.17, 1);
            button.accent:Show();
            button.text:SetTextColor(1, 0.84, 0.46);
        else
            button:SetBackdropColor(0.055, 0.06, 0.07, 0.65);
            button:SetBackdropBorderColor(0.055, 0.06, 0.07, 0);
            button.accent:Hide();
            button.text:SetTextColor(0.74, 0.76, 0.80);
        end
    end
end

local function EVSC_UpdateScrollThumb()
    if (not EVSC.scrollTrack or not EVSC.scrollThumb) then return; end

    local trackHeight = EVSC.scrollTrack:GetHeight() or 0;
    local innerHeight = math.max(0, trackHeight - 4);
    local thumbHeight = math.min(32, innerHeight);
    local travel = math.max(0, innerHeight - thumbHeight);
    local maxScroll = EVSC.maxScroll or 0;
    local value = EVSC.scrollValue or 0;
    local offset = 0;

    if (maxScroll > 0 and travel > 0) then
        offset = (value / maxScroll) * travel;
    end

    EVSC.scrollThumb:SetHeight(thumbHeight);
    EVSC.scrollThumb:ClearAllPoints();
    EVSC.scrollThumb:SetPoint("TOP", EVSC.scrollTrack, "TOP", 0, -2 - offset);

    if (maxScroll > 0 and travel > 0) then
        EVSC.scrollTrack:Show();
        EVSC.scrollThumb:Show();
    else
        EVSC.scrollThumb:Hide();
        EVSC.scrollTrack:Hide();
    end
end

local function EVSC_SetScrollValue(value)
    local maxScroll = EVSC.maxScroll or 0;
    value = EVSC_Clamp(value or 0, 0, maxScroll);
    EVSC.scrollValue = value;

    if (EVSC.scrollFrame) then
        EVSC.scrollFrame:SetVerticalScroll(value);
    end
    EVSC_UpdateScrollThumb();
end

local function EVSC_UpdateScrollRange()
    if (not EVSC.scrollFrame or not EVSC.scrollChild or not EVSC.scrollThumb or not EVSC.scrollTrack) then return; end

    local viewportHeight = EVSC.scrollFrame:GetHeight() or 0;
    local childHeight = EVSC.scrollChild:GetHeight() or 0;
    local maxScroll = math.max(0, childHeight - viewportHeight);
    EVSC.maxScroll = maxScroll;

    local currentValue = EVSC.scrollValue;
    if (currentValue == nil) then
        currentValue = EVSC.scrollFrame:GetVerticalScroll() or 0;
    end
    currentValue = EVSC_Clamp(currentValue, 0, maxScroll);
    EVSC.scrollValue = currentValue;
    EVSC.scrollFrame:SetVerticalScroll(currentValue);

    EVSC_UpdateScrollThumb();
end

function ExtVendorStandaloneConfig_ShowPage(key)
    if (not EVSC.pages[key]) then return; end
    EVSC.activePage = key;
    for pageKey, page in pairs(EVSC.pages) do
        if (pageKey == key) then page:Show(); else page:Hide(); end
    end
    if (EVSC.scrollChild) then
        EVSC.scrollChild:SetHeight(EVSC.pageHeights[key] or 540);
    end
    EVSC.scrollValue = 0;
    if (EVSC.scrollFrame) then EVSC.scrollFrame:SetVerticalScroll(0); end
    EVSC_UpdateScrollRange();
    EVSC_UpdateNav();
end

function ExtVendorStandaloneConfig_Refresh()
    if (not EVSC.frame or not EXTVENDOR_DATA or not EXTVENDOR_DATA['config']) then return; end
    for _, control in ipairs(EVSC.controls) do
        if (control.Refresh) then control:Refresh(); end
    end
    EVSC_UpdateScrollRange();
end

function ExtVendorStandaloneConfig_ResetDefaults()
    if (not EXTVENDOR_DATA or not EXTVENDOR_DATA['config']) then return; end
    local c = EXTVENDOR_DATA['config'];

    c['show_load_message'] = false;
    c['mousewheel_paging'] = true;
    c['scale'] = 1;
    c['items_per_page'] = 10;

    c['usable_items'] = false;
    c['hide_filtered'] = false;
    c['hide_known_recipes'] = false;
    c['filter_purchased_recipes'] = true;
    c['optimal_armor'] = false;
    c['show_suboptimal_armor'] = false;
    c['stockfilter_defall'] = false;

    c['enable_quickvendor'] = true;
    c['quickvendor_suboptimal'] = false;
    c['quickvendor_alreadyknown'] = false;
    c['quickvendor_unusable'] = false;
    c['quickvendor_whitegear'] = false;

    c['show_selector_strip'] = true;
    c['selector_size'] = 'normal';
    c['selector_offset_x'] = 0;
    c['selector_offset_y'] = 8;
    c['selector_remember_position_by_count'] = false;
    c['selector_positions_by_count'] = {};
    c['selector_bg_r'] = 0.05;
    c['selector_bg_g'] = 0.05;
    c['selector_bg_b'] = 0.06;
    c['selector_bg_alpha'] = 0.88;
    c['selector_bg_contrast'] = 1.0;
    c['selector_text_alpha'] = 1.0;
    c['selector_text_contrast'] = 1.0;
    c['selector_text_normal_r'] = 0.82;
    c['selector_text_normal_g'] = 0.84;
    c['selector_text_normal_b'] = 0.88;
    c['selector_text_active_r'] = 1.0;
    c['selector_text_active_g'] = 0.82;
    c['selector_text_active_b'] = 0.18;
    c['selector_text_hover_r'] = 1.0;
    c['selector_text_hover_g'] = 0.93;
    c['selector_text_hover_b'] = 0.50;

    ExtVendor_UpdateScale();
    ExtVendor_ApplyItemsPerPage(10);
    ExtVendor_UpdateMouseScrolling();
    ExtVendor_UpdateQuickVendorButtonVisibility();
    ExtVendor_UpdateDisplay();
    if (ExtVendor_UpdateSelectorStrip) then ExtVendor_UpdateSelectorStrip(); end
    ExtVendorStandaloneConfig_Refresh();
end

local function EVSC_CreateNavButton(parent, key, text, y)
    local button = CreateFrame("Button", nil, parent);
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, y);
    button:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, y);
    button:SetHeight(38);
    EVSC_SetBackdrop(button, 0.055, 0.06, 0.07, 0.65, 0.055, 0.06, 0.07, 0);

    local accent = EVSC_CreateSolid(button, "ARTWORK", ACCENT_R, ACCENT_G, ACCENT_B, 1);
    accent:SetWidth(3);
    accent:SetPoint("TOPLEFT", button, "TOPLEFT", 0, -3);
    accent:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 3);
    accent:Hide();
    button.accent = accent;

    local label = button:CreateFontString(nil, "ARTWORK", "GameFontNormal");
    label:SetPoint("LEFT", button, "LEFT", 14, 0);
    label:SetPoint("RIGHT", button, "RIGHT", -8, 0);
    label:SetWordWrap(true);
    label:SetText(text);
    label:SetTextColor(0.74, 0.76, 0.80);
    button.text = label;

    button:SetScript("OnClick", function() ExtVendorStandaloneConfig_ShowPage(key); end);
    button:SetScript("OnEnter", function(self)
        if (EVSC.activePage ~= key) then
            self:SetBackdropColor(0.085, 0.09, 0.105, 0.9);
            self.text:SetTextColor(0.92, 0.92, 0.94);
        end
    end);
    button:SetScript("OnLeave", function() EVSC_UpdateNav(); end);
    EVSC.navButtons[key] = button;
    return button;
end

local function EVSC_CreateFrame()
    if (EVSC.frame) then return EVSC.frame; end

    local frame = CreateFrame("Frame", "ExtVendorStandaloneConfigFrame", UIParent);
    frame:SetWidth(820);
    frame:SetHeight(590);
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 10);
    frame:SetFrameStrata("DIALOG");
    frame:SetToplevel(true);
    frame:SetMovable(true);
    frame:EnableMouse(true);
    frame:SetClampedToScreen(true);
    frame:RegisterForDrag("LeftButton");
    frame:SetScript("OnDragStart", function(self) self:StartMoving(); end);
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); end);
    frame:SetScript("OnShow", function()
        ExtVendorStandaloneConfig_Refresh();
        EVSC_UpdateScrollRange();
    end);
    frame:SetScript("OnHide", function()
        if (ExtVendor_EndSelectorMove) then ExtVendor_EndSelectorMove(true); end
    end);
    frame:SetBackdrop(BACKDROP);
    frame:SetBackdropColor(BG_R, BG_G, BG_B, 0.985);
    frame:SetBackdropBorderColor(0.14, 0.15, 0.17, 1);
    frame:Hide();
    EVSC.frame = frame;

    tinsert(UISpecialFrames, "ExtVendorStandaloneConfigFrame");

    -- Soft outer shadow.
    local shadow = CreateFrame("Frame", nil, frame);
    shadow:SetPoint("TOPLEFT", frame, "TOPLEFT", -7, 7);
    shadow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 7, -7);
    shadow:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1));
    shadow:SetBackdrop(THIN_BACKDROP);
    shadow:SetBackdropColor(0, 0, 0, 0.45);
    shadow:SetBackdropBorderColor(0, 0, 0, 0.72);

    -- Header.
    local header = CreateFrame("Frame", nil, frame);
    header:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -7);
    header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -7, -7);
    header:SetHeight(58);
    header:EnableMouse(false);
    EVSC_SetBackdrop(header, 0.065, 0.07, 0.082, 1, 0.065, 0.07, 0.082, 0);

    local title = EVSC_CreateText(header, L["ADDON_TITLE"], "GameFontNormalLarge", "TOPLEFT", header, "TOPLEFT", 17, -12);
    title:SetTextColor(1, 0.84, 0.46);
    local subtitle = EVSC_CreateText(header, L["STANDALONE_CONFIG_TITLE"], "GameFontHighlightSmall", "TOPLEFT", title, "BOTTOMLEFT", 0, -4);
    subtitle:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    local version = EVSC_CreateText(header, "v" .. (EXTVENDOR_VERSION or ""), "GameFontNormal", "RIGHT", header, "RIGHT", -48, 0);
    version:SetTextColor(ACCENT_R, ACCENT_G, ACCENT_B);

    local close = CreateFrame("Button", nil, header);
    close:SetWidth(28);
    close:SetHeight(28);
    close:SetPoint("RIGHT", header, "RIGHT", -10, 0);
    EVSC_SetBackdrop(close, 0.09, 0.095, 0.11, 1, 0.22, 0.23, 0.26, 1);
    local x = EVSC_CreateText(close, "×", "GameFontNormalLarge", "CENTER", close, "CENTER", 0, 1);
    x:SetTextColor(0.78, 0.80, 0.84);
    close:SetScript("OnClick", function() frame:Hide(); end);
    close:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.28, 0.08, 0.08, 1);
        self:SetBackdropBorderColor(0.75, 0.18, 0.18, 1);
        x:SetTextColor(1, 0.82, 0.82);
    end);
    close:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.09, 0.095, 0.11, 1);
        self:SetBackdropBorderColor(0.22, 0.23, 0.26, 1);
        x:SetTextColor(0.78, 0.80, 0.84);
    end);

    local headerAccent = EVSC_CreateSolid(header, "ARTWORK", ACCENT_R, ACCENT_G, ACCENT_B, 0.85);
    headerAccent:SetHeight(2);
    headerAccent:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0);
    headerAccent:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0);

    -- Sidebar.
    local sidebar = CreateFrame("Frame", nil, frame);
    sidebar:SetPoint("TOPLEFT", frame, "TOPLEFT", 7, -70);
    sidebar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 7, 7);
    sidebar:SetWidth(184);
    EVSC_SetBackdrop(sidebar, 0.038, 0.042, 0.050, 0.98, 0.12, 0.13, 0.15, 1);

    local navTitle = EVSC_CreateText(sidebar, L["STANDALONE_CATEGORIES"], "GameFontNormalSmall", "TOPLEFT", sidebar, "TOPLEFT", 14, -14);
    navTitle:SetTextColor(MUTED_R, MUTED_G, MUTED_B);

    EVSC_CreateNavButton(sidebar, "general", L["CONFIG_HEADING_GENERAL"], -38);
    EVSC_CreateNavButton(sidebar, "filters", L["CONFIG_HEADING_FILTER"], -80);
    EVSC_CreateNavButton(sidebar, "quickvendor", L["CONFIG_HEADING_QUICKVENDOR"], -122);
    EVSC_CreateNavButton(sidebar, "selectors", L["STANDALONE_SELECTORS"], -164);
    EVSC_CreateNavButton(sidebar, "about", L["ABOUT"], -206);

    local hint = sidebar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall");
    hint:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMLEFT", 14, 15);
    hint:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -14, 15);
    hint:SetJustifyH("LEFT");
    hint:SetText(L["STANDALONE_DRAG_HINT"]);
    hint:SetTextColor(0.42, 0.44, 0.48);

    -- Main content viewport. Every settings page is hosted in a scroll child,
    -- so adding future controls cannot paint outside the visible window.
    local content = CreateFrame("Frame", nil, frame);
    content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 12, 0);
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 7);

    local scrollFrame = CreateFrame("ScrollFrame", "ExtVendorStandaloneConfigScrollFrame", content);
    scrollFrame:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0);
    scrollFrame:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -22, 0);
    scrollFrame:EnableMouseWheel(true);
    EVSC.scrollFrame = scrollFrame;

    local scrollChild = CreateFrame("Frame", nil, scrollFrame);
    scrollChild:SetWidth(560);
    scrollChild:SetHeight(780);
    scrollFrame:SetScrollChild(scrollChild);
    EVSC.scrollChild = scrollChild;
    EVSC.pageHeights = { general = 420, filters = 530, quickvendor = 530, selectors = 780, about = 530 };

    local scrollTrack = CreateFrame("Button", nil, content);
    scrollTrack:SetWidth(14);
    scrollTrack:SetPoint("TOPRIGHT", content, "TOPRIGHT", -3, -7);
    scrollTrack:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -3, 7);
    scrollTrack:EnableMouse(true);
    EVSC_SetBackdrop(scrollTrack, 0.035, 0.038, 0.045, 0.95, 0.16, 0.17, 0.20, 1);
    EVSC.scrollTrack = scrollTrack;

    -- Use a plain, fixed-height button as the thumb rather than stretching a
    -- Blizzard slider texture. Its position is mapped directly to the full
    -- scroll range, so both ends are reachable even when the range is not a
    -- multiple of the mouse-wheel step.
    local scrollThumb = CreateFrame("Button", "ExtVendorStandaloneConfigScrollThumb", scrollTrack);
    scrollThumb:SetWidth(10);
    scrollThumb:SetHeight(32);
    scrollThumb:SetFrameLevel(scrollTrack:GetFrameLevel() + 2);
    -- Flat fill plus one-pixel edges: a normal button-like thumb, with no
    -- stretched Blizzard knob artwork or ornamental backdrop.
    local scrollThumbBg = EVSC_CreateSolid(scrollThumb, "BACKGROUND", 0.24, 0.25, 0.28, 1);
    scrollThumbBg:SetAllPoints(scrollThumb);
    local scrollThumbBorders = {};
    scrollThumbBorders.top = EVSC_CreateSolid(scrollThumb, "BORDER", 0.42, 0.44, 0.48, 1);
    scrollThumbBorders.top:SetHeight(1);
    scrollThumbBorders.top:SetPoint("TOPLEFT", scrollThumb, "TOPLEFT", 0, 0);
    scrollThumbBorders.top:SetPoint("TOPRIGHT", scrollThumb, "TOPRIGHT", 0, 0);
    scrollThumbBorders.bottom = EVSC_CreateSolid(scrollThumb, "BORDER", 0.42, 0.44, 0.48, 1);
    scrollThumbBorders.bottom:SetHeight(1);
    scrollThumbBorders.bottom:SetPoint("BOTTOMLEFT", scrollThumb, "BOTTOMLEFT", 0, 0);
    scrollThumbBorders.bottom:SetPoint("BOTTOMRIGHT", scrollThumb, "BOTTOMRIGHT", 0, 0);
    scrollThumbBorders.left = EVSC_CreateSolid(scrollThumb, "BORDER", 0.42, 0.44, 0.48, 1);
    scrollThumbBorders.left:SetWidth(1);
    scrollThumbBorders.left:SetPoint("TOPLEFT", scrollThumb, "TOPLEFT", 0, 0);
    scrollThumbBorders.left:SetPoint("BOTTOMLEFT", scrollThumb, "BOTTOMLEFT", 0, 0);
    scrollThumbBorders.right = EVSC_CreateSolid(scrollThumb, "BORDER", 0.42, 0.44, 0.48, 1);
    scrollThumbBorders.right:SetWidth(1);
    scrollThumbBorders.right:SetPoint("TOPRIGHT", scrollThumb, "TOPRIGHT", 0, 0);
    scrollThumbBorders.right:SetPoint("BOTTOMRIGHT", scrollThumb, "BOTTOMRIGHT", 0, 0);

    local function EVSC_SetScrollThumbStyle(state)
        local bgR, bgG, bgB = 0.24, 0.25, 0.28;
        local borderR, borderG, borderB = 0.42, 0.44, 0.48;
        if (state == "hover") then
            bgR, bgG, bgB = 0.34, 0.35, 0.39;
            borderR, borderG, borderB = 0.58, 0.60, 0.64;
        elseif (state == "drag") then
            bgR, bgG, bgB = 0.38, 0.39, 0.43;
            borderR, borderG, borderB = ACCENT_R, ACCENT_G, ACCENT_B;
        end
        scrollThumbBg:SetTexture(bgR, bgG, bgB, 1);
        for _, borderTexture in pairs(scrollThumbBorders) do
            borderTexture:SetTexture(borderR, borderG, borderB, 1);
        end
    end

    scrollThumb:EnableMouse(true);
    scrollThumb:RegisterForDrag("LeftButton");
    scrollThumb:SetScript("OnEnter", function()
        if (not EVSC.scrollDragging) then EVSC_SetScrollThumbStyle("hover"); end
    end);
    scrollThumb:SetScript("OnLeave", function()
        if (not EVSC.scrollDragging) then EVSC_SetScrollThumbStyle("normal"); end
    end);
    scrollThumb:SetScript("OnDragStart", function(self)
        EVSC.scrollDragging = true;
        local _, cursorY = GetCursorPosition();
        EVSC.scrollDragStartY = cursorY / (UIParent:GetScale() or 1);
        EVSC.scrollDragStartValue = EVSC.scrollValue or 0;
        EVSC_SetScrollThumbStyle("drag");
    end);
    scrollThumb:SetScript("OnDragStop", function()
        EVSC.scrollDragging = false;
        EVSC_SetScrollThumbStyle("normal");
    end);
    scrollThumb:SetScript("OnHide", function()
        EVSC.scrollDragging = false;
    end);
    scrollThumb:SetScript("OnUpdate", function(self)
        if (not EVSC.scrollDragging) then return; end
        local _, cursorY = GetCursorPosition();
        cursorY = cursorY / (UIParent:GetScale() or 1);

        local innerHeight = math.max(0, (EVSC.scrollTrack:GetHeight() or 0) - 4);
        local travel = math.max(0, innerHeight - self:GetHeight());
        local maxScroll = EVSC.maxScroll or 0;
        if (travel <= 0 or maxScroll <= 0) then
            EVSC_SetScrollValue(0);
            return;
        end

        -- Screen Y grows upwards: dragging the thumb down increases scroll.
        local delta = (EVSC.scrollDragStartY or cursorY) - cursorY;
        local value = (EVSC.scrollDragStartValue or 0) + (delta * maxScroll / travel);
        EVSC_SetScrollValue(value);
    end);
    EVSC.scrollThumb = scrollThumb;

    -- Clicking the track jumps the thumb to that position. Clicking the thumb
    -- itself is handled by the thumb button and starts a drag instead.
    scrollTrack:SetScript("OnMouseDown", function(self, button)
        if (button ~= "LeftButton" or not EVSC.scrollThumb:IsShown()) then return; end
        local maxScroll = EVSC.maxScroll or 0;
        local innerHeight = math.max(0, (self:GetHeight() or 0) - 4);
        local travel = math.max(0, innerHeight - EVSC.scrollThumb:GetHeight());
        if (maxScroll <= 0 or travel <= 0) then return; end

        local _, cursorY = GetCursorPosition();
        cursorY = cursorY / (UIParent:GetScale() or 1);
        local _, trackCenterY = self:GetCenter();
        local trackTop = trackCenterY + ((self:GetHeight() or 0) / 2);
        local offset = EVSC_Clamp(trackTop - cursorY - 2 - (EVSC.scrollThumb:GetHeight() / 2), 0, travel);
        EVSC_SetScrollValue((offset / travel) * maxScroll);
    end);

    local function EVSC_ScrollByWheel(_, delta)
        if (EVSC.maxScroll and EVSC.maxScroll > 0) then
            EVSC_SetScrollValue((EVSC.scrollValue or 0) - (delta * 42));
        end
    end
    scrollFrame:SetScript("OnMouseWheel", EVSC_ScrollByWheel);
    scrollChild:EnableMouseWheel(true);
    scrollChild:SetScript("OnMouseWheel", EVSC_ScrollByWheel);
    scrollTrack:EnableMouseWheel(true);
    scrollTrack:SetScript("OnMouseWheel", EVSC_ScrollByWheel);
    scrollThumb:EnableMouseWheel(true);
    scrollThumb:SetScript("OnMouseWheel", EVSC_ScrollByWheel);

    scrollFrame:SetScript("OnSizeChanged", function(self, width)
        if (EVSC.scrollChild and width and width > 0) then
            EVSC.scrollChild:SetWidth(width);
        end
        EVSC_UpdateScrollRange();
    end);
    content:SetScript("OnSizeChanged", function()
        EVSC_UpdateScrollRange();
    end);

    EVSC.pages.general = EVSC_CreateGeneralPage(scrollChild);
    EVSC.pages.filters = EVSC_CreateFiltersPage(scrollChild);
    EVSC.pages.quickvendor = EVSC_CreateQuickVendorPage(scrollChild);
    EVSC.pages.selectors = EVSC_CreateSelectorsPage(scrollChild);
    EVSC.pages.about = EVSC_CreateAboutPage(scrollChild);

    -- Footer action buttons.
    local reset = EVSC_CreateButton(sidebar, L["STANDALONE_RESET_DEFAULTS"], 156, 28);
    reset:SetPoint("BOTTOM", sidebar, "BOTTOM", 0, 44);
    reset:SetScript("OnClick", function() StaticPopup_Show("EXTVENDOR_STANDALONE_RESET"); end);

    ExtVendorStandaloneConfig_ShowPage("general");
    return frame;
end

function ExtVendorStandaloneConfig_Open()
    local frame = EVSC_CreateFrame();
    frame:Show();
    frame:Raise();
end

function ExtVendorStandaloneConfig_Toggle()
    local frame = EVSC_CreateFrame();
    if (frame:IsShown()) then
        frame:Hide();
    else
        ExtVendorStandaloneConfig_Open();
    end
end

StaticPopupDialogs["EXTVENDOR_STANDALONE_RESET"] = {
    text = L["STANDALONE_RESET_CONFIRM"],
    button1 = YES,
    button2 = NO,
    OnAccept = function() ExtVendorStandaloneConfig_ResetDefaults(); end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
};

SLASH_EXTVENDORSTANDALONE1 = "/evconfig";
SLASH_EXTVENDORSTANDALONE2 = "/evcfg";
SlashCmdList["EXTVENDORSTANDALONE"] = function() ExtVendorStandaloneConfig_Open(); end;
