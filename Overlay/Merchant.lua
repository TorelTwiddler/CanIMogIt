-- Overlay for vendors.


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
    -- EllesmereUI's vendor views (Expand Merchant UI, Show As List, search
    -- and sort) draw on their own tiles: have them call back on the next frame.
    if EllesmereUI and EllesmereUI.RefreshMerchantItems then
        EllesmereUI.RefreshMerchantItems()
    end
end


-- EllesmereUI's vendor tiles and rows are built from MerchantItemTemplate and
-- carry the same .link and .Name as Blizzard's, so the update functions above
-- work on them unchanged. The tiles are reused for other items, so this runs
-- for every shown item on every fill.
local function EllesmereUIMerchantItem(itemButton, index, tile, icon, isBuyback)
    local overlay = itemButton.CanIMogItOverlay
    if not overlay then
        overlay = CIMI_AddToFrame(itemButton, MerchantFrame_CIMIUpdateIcon)
        if not overlay then return end
    end
    -- In Show As List the button spans the whole row: sit on the item's icon.
    overlay:ClearAllPoints()
    overlay:SetAllPoints(icon)
    if isBuyback then
        MerchantFrame_CIMIUpdateBuybackIcon(overlay)
    else
        MerchantFrame_CIMIUpdateIcon(overlay)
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
        for i=1,MERCHANT_ITEMS_PER_PAGE do
            local frame = _G["MerchantItem"..i.."ItemButton"]
            if frame then
                buttons[i] = frame
                CIMI_AddToFrame(frame, MerchantFrame_CIMIUpdateIcon)
            end
        end
    end

    -- Add hook for clicking on the next or previous buttons in the
    -- merchant frames (since there is no event).
    if _G["MerchantNextPageButton"] then
        _G["MerchantNextPageButton"]:HookScript("OnClick", CIMI_UpdateMerchantFrame)
    end
    if _G["MerchantPrevPageButton"] then
        _G["MerchantPrevPageButton"]:HookScript("OnClick", CIMI_UpdateMerchantFrame)
    end
    if _G["MerchantFrame"] then
        _G["MerchantFrame"]:HookScript("OnMouseWheel", CIMI_UpdateMerchantFrame)
    end
    
    -- Add hook for clicking on the Merchant/Buyback tabs
    if _G["MerchantFrameTab1"] then
        _G["MerchantFrameTab1"]:HookScript("OnClick", CIMI_UpdateMerchantFrame)
    end
    if _G["MerchantFrameTab2"] then
        _G["MerchantFrameTab2"]:HookScript("OnClick", CIMI_UpdateBuybackFrame)
    end

    -- EllesmereUI's own vendor tiles (exists only while its Blizzard Skins+
    -- module is loaded).
    if EllesmereUI and EllesmereUI.RegisterMerchantItemCallback then
        EllesmereUI.RegisterMerchantItemCallback("CanIMogIt", EllesmereUIMerchantItem)
    end
end

CanIMogIt.eventFrame:AddSmartEvent(HookOverlayMerchant, {"PLAYER_LOGIN"})
CanIMogIt.eventFrame:AddSmartEvent(CIMI_UpdateMerchantFrame, {"MERCHANT_SHOW"})

------------------------
-- Event functions    --
------------------------

CanIMogIt:RegisterMessage("OptionUpdate", CIMI_UpdateMerchantFrame)
CanIMogIt:RegisterMessage("ResetCache", CIMI_UpdateMerchantFrame)
