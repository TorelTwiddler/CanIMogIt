-- Adds an overlay to vendors


-- Cached merchant item button frames
local buttons = {}


----------------------------
-- UpdateIcon functions   --
----------------------------

function MerchantFrame_CIMIUpdateIcon(self)
    if not self then return end
    if not CIMI_CheckOverlayIconEnabled() then
        self.CIMIIconTexture:SetShown(false)
        self:SetScript("OnUpdate", nil)
        return
    end

    local itemLink = self:GetParent().link
    if itemLink == nil then
        CIMI_SetIcon(self, MerchantFrame_CIMIUpdateIcon, nil)
    else
        CIMI_SetIcon(self, MerchantFrame_CIMIUpdateIcon, CanIMogIt:GetTooltipText(itemLink))
    end
end

function MerchantFrame_CIMIUpdateBuybackIcon(self)
    if not self then return end
    if not CIMI_CheckOverlayIconEnabled() then
        self.CIMIIconTexture:SetShown(false)
        self:SetScript("OnUpdate", nil)
        return
    end

    local name = self:GetParent():GetParent().Name:GetText()
    if name == nil then
        CIMI_SetIcon(self, MerchantFrame_CIMIUpdateBuybackIcon, nil)
    else
        local itemLink = CanIMogIt:GetItemLinkFromName(name)
        CIMI_SetIcon(self, MerchantFrame_CIMIUpdateBuybackIcon, CanIMogIt:GetTooltipText(itemLink))
    end
end


------------------------
-- Function hooks     --
------------------------


function CIMI_UpdateMerchantFrame()
    for _, button in ipairs(buttons) do
        MerchantFrame_CIMIUpdateIcon(button.CanIMogItOverlay)
    end
end

function CIMI_UpdateBuybackFrame()
    for _, button in ipairs(buttons) do
        MerchantFrame_CIMIUpdateBuybackIcon(button.CanIMogItOverlay)
    end
end


----------------------------
-- Begin adding to frames --
----------------------------


local function HookOverlayMerchant(event)
    if event ~= "PLAYER_LOGIN" then return end

    -- Add hook for the button frames and cache those buttons locally
    if not next(buttons) then
        -- BUYBACK_ITEMS_PER_PAGE is 12, while MERCHANT_ITEMS_PER_PAGE is 10. Iterating over this makes sure we have all the right buttons, since they use the same ones
        for i=1,BUYBACK_ITEMS_PER_PAGE do
            local frame = _G["MerchantItem"..i.."ItemButton"]
            if frame then
                buttons[i] = frame
                CIMI_AddToFrame(frame, MerchantFrame_CIMIUpdateIcon)
            end
        end
    end

    -- Add hooks for when merchant/buyback info gets changed (opening merchant, changing pages, swapping to buyback menu, changing filters, ...)
    hooksecurefunc("MerchantFrame_UpdateMerchantInfo", CIMI_UpdateMerchantFrame)
    hooksecurefunc("MerchantFrame_UpdateBuybackInfo", CIMI_UpdateBuybackFrame)
end

CanIMogIt.eventFrame:AddSmartEvent(HookOverlayMerchant, {"PLAYER_LOGIN"})

------------------------
-- Event functions    --
------------------------

CanIMogIt:RegisterMessage("OptionUpdate", CIMI_UpdateMerchantFrame)
CanIMogIt:RegisterMessage("ResetCache", CIMI_UpdateMerchantFrame)
