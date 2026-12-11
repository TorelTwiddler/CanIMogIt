-- Adds missing overlays for EllesmereUI: https://ellesmereui.com/

local addon = "EllesmereUI"

local function LoadEUI()
    local buttons = {}
    local EUI_EXTENDED_VENDOR_MAX_BUTTONS = 60

    function EUI_MerchantFrame_CIMIUpdateIcon(button)
        if not button then return end

        local overlay = button.CanIMogItOverlay

        -- Add CIMI overlay if it's missing
        if not overlay then
            overlay = CIMI_AddToFrame(button)
        end

        if not CIMI_CheckOverlayIconEnabled() then
            overlay.CIMIIconTexture:SetShown(false)
            overlay:SetScript("OnUpdate", nil)
            return
        end

        local itemLink = button.link
        if itemLink == nil then
            CIMI_SetIcon(overlay, nil, nil)
        else
            CIMI_SetIcon(overlay, nil, CanIMogIt:GetTooltipText(itemLink))
        end
    end

    -- Cache buttons locally when we open merchant for the first time
    local function RegisterEUIButtons()
        if not next(buttons) then
            for i=1,EUI_EXTENDED_VENDOR_MAX_BUTTONS do
                local frame = _G["EUI_MerchantPage"..i.."ItemButton"]
                if frame then
                    buttons[i] = frame
                end
            end
        end
    end

    -- Updates EUI buttons when we need a refresh not done by the merchant item callback
    local function UpdateEUIButtons()
        for _, button in ipairs(buttons) do
            EUI_MerchantFrame_CIMIUpdateIcon(button)
        end
    end
    
    -- Hooks our function to  EUI merchant item callbacks (called when items are redrawn, e.g. when prev/next page button is clicked)
    local function HookEUIMerchantCallback(event)
        if event ~= "PLAYER_LOGIN" then return end

        if EllesmereUI and EllesmereUI.RegisterMerchantItemCallback then
            EllesmereUI.RegisterMerchantItemCallback("CanIMogIt", EUI_MerchantFrame_CIMIUpdateIcon)
        end
    end

    CanIMogIt.eventFrame:AddSmartEvent(HookEUIMerchantCallback, {"PLAYER_LOGIN"})
    CanIMogIt.eventFrame:AddSmartEvent(RegisterEUIButtons, {"MERCHANT_SHOW"})

    CanIMogIt:RegisterMessage("OptionUpdate", UpdateEUIButtons)
    CanIMogIt:RegisterMessage("ResetCache", UpdateEUIButtons)
end

local function CheckAndLoadEUI()
    local _, _, _, loadable, _ = C_AddOns.GetAddOnInfo(addon)
    if not loadable then return end

    local _, loaded = C_AddOns.IsAddOnLoaded(addon)
    if loaded then
        LoadEUI()
        return
    end

    local function EUILoader(event, addonName)
        if event ~= "ADDON_LOADED" or addonName ~= addon then return end

        CanIMogIt:UnregisterEvent("ADDON_LOADED", EUILoader)
        
        LoadEUI()
    end

    CanIMogIt:RegisterEvent("ADDON_LOADED", EUILoader)
end

CheckAndLoadEUI()