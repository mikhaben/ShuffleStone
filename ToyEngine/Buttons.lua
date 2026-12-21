local _, NS = ...

NS.buttons = {}
NS.macroNames = {}

local validatePoolSet = {}
local framesByClickName = {}
local clickNames = {}
local clickNameUses = {}
local movedKeys = {}
local carriedToys = {}

local function SafeName(listKey)
    return listKey:gsub("%s+", ""):gsub("[^%w]", "")
end

local function AssignClickName(listKey)
    local base = "ShuffleStone_" .. SafeName(listKey)
    local uses = (clickNameUses[base] or 0) + 1
    clickNameUses[base] = uses
    if uses == 1 then
        clickNames[listKey] = base
    else
        clickNames[listKey] = base .. "_" .. uses
    end
end

local function ComputeClickNames()
    wipe(clickNames)
    wipe(clickNameUses)
    AssignClickName("__all__")
    for _, list in ipairs(NS.db.lists) do
        AssignClickName(list.name)
    end
end

local function ClearButtonAttributes(btn)
    btn:SetAttribute("type", nil)
    btn:SetAttribute("toy", nil)
end

local function SetButtonToy(btn, toyID)
    if not toyID then return end
    btn:SetAttribute("type", "toy")
    btn:SetAttribute("toy", toyID)
end

local function PickAndApply(listKey, btn)
    local toyID = NS.PickNextToy(listKey)
    if toyID then
        SetButtonToy(btn, toyID)
        NS.UpdateMacroIcon(listKey, toyID)
    else
        ClearButtonAttributes(btn)
        NS.RebuildMacroBody(listKey)
        NS.SetMacroIcon(listKey, NS.GetListIcon(listKey))
    end
end

local function LoadQueuedOrPick(listKey, btn)
    local queued = NS.GetQueuedToy(listKey)
    if queued then
        SetButtonToy(btn, queued)
        NS.UpdateMacroIcon(listKey, queued)
    else
        PickAndApply(listKey, btn)
    end
end

local function OnPostClick(self)
    if self.listKey and not InCombatLockdown() then
        PickAndApply(self.listKey, self)
    end
end

local function ClickFrameFor(clickName)
    local btn = framesByClickName[clickName]
    if not btn then
        btn = CreateFrame("Button", clickName, UIParent, "SecureActionButtonTemplate")
        btn:RegisterForClicks("AnyDown")
        btn:SetAttribute("pressAndHoldAction", true)
        btn:SetAttribute("typerelease", "toy")
        btn:Hide()
        btn:SetSize(1, 1)
        btn.clickName = clickName
        btn:SetScript("PostClick", OnPostClick)
        framesByClickName[clickName] = btn
    end
    return btn
end

local function ReleaseButton(listKey)
    local btn = NS.buttons[listKey]
    if not btn then return end
    if not InCombatLockdown() then
        ClearButtonAttributes(btn)
    end
    btn.listKey = nil
    NS.buttons[listKey] = nil
end

local function BuildMacroBody(listKey, toyID)
    local btnName = clickNames[listKey]
    local showtooltip = toyID and ("#showtooltip item:" .. toyID) or "#showtooltip"
    return showtooltip .. "\n/stopcasting\n/click " .. btnName
end

local function MacroIconFor(listKey, toyID)
    if toyID and NS.IsDynamicIcon(listKey) then
        local info = NS.scannedToys[toyID]
        return info and info.icon or NS.DEFAULT_ICON
    end
    return NS.GetListIcon(listKey)
end

local function WriteMacro(listKey, macroID, macroName)
    local btn = NS.buttons[listKey]
    local toyID = btn and btn:GetAttribute("toy")
    EditMacro(macroID, macroName, MacroIconFor(listKey, toyID), BuildMacroBody(listKey, toyID))
end

local function WriteMacroNow(listKey)
    if InCombatLockdown() then return end
    local macroName = NS.macroNames[listKey]
    if not macroName then return end
    local macroID = GetMacroIndexByName(macroName)
    if macroID and macroID > 0 then
        WriteMacro(listKey, macroID, macroName)
    end
end

local function MapButtons()
    ComputeClickNames()
    wipe(movedKeys)
    wipe(carriedToys)
    for listKey, btn in pairs(NS.buttons) do
        if btn.clickName ~= clickNames[listKey] then
            movedKeys[#movedKeys + 1] = listKey
            carriedToys[listKey] = btn:GetAttribute("toy")
        end
    end
    for _, listKey in ipairs(movedKeys) do
        ReleaseButton(listKey)
    end
    for listKey, clickName in pairs(clickNames) do
        if not NS.buttons[listKey] then
            local btn = ClickFrameFor(clickName)
            btn.listKey = listKey
            NS.buttons[listKey] = btn
        end
    end
    for _, listKey in ipairs(movedKeys) do
        local btn = NS.buttons[listKey]
        if btn then
            SetButtonToy(btn, carriedToys[listKey])
            WriteMacroNow(listKey)
        end
    end
end

function NS.EnsureMacro(listKey, macroName)
    if InCombatLockdown() then return end

    NS.macroNames[listKey] = macroName

    local btn = NS.buttons[listKey]
    local queued = btn and btn:GetAttribute("toy")
    local body = BuildMacroBody(listKey, queued)

    local existingID = GetMacroIndexByName(macroName)
    if existingID and existingID > 0 then
        EditMacro(existingID, macroName, nil, body)
    else
        local created, id = pcall(CreateMacro, macroName, MacroIconFor(listKey, queued), body, false)
        if not created or not id then
            print("|cffff8800ShuffleStone|r: Could not create macro '" .. macroName .. "'. Macro limit may be reached (120).")
        end
    end
end

function NS.RebuildMacroBody(listKey)
    if InCombatLockdown() then return end
    local macroName = NS.macroNames[listKey]
    if not macroName then return end

    local existingID = GetMacroIndexByName(macroName)
    if existingID and existingID > 0 then
        local body = BuildMacroBody(listKey)
        EditMacro(existingID, macroName, nil, body)
    end
end

function NS.UpdateMacroIcon(listKey, toyID)
    if InCombatLockdown() then return end

    C_Timer.After(0, function()
        if InCombatLockdown() then return end
        local macroName = NS.macroNames[listKey]
        if not macroName then return end
        local macroID = GetMacroIndexByName(macroName)
        if not macroID or macroID == 0 then return end

        EditMacro(macroID, macroName, MacroIconFor(listKey, toyID), BuildMacroBody(listKey, toyID))
    end)
end

function NS.InitializeAllButtons()
    MapButtons()
    NS.EnsureMacro("__all__", NS.MACRO_ALL_NAME)

    for _, list in ipairs(NS.db.lists) do
        NS.EnsureMacro(list.name, NS.MacroNameForList(list.name))
    end

    NS.ValidateAllRotations()

    NS.PreSelectAllButtons()

end

function NS.ValidateAllRotations()
    for _, list in ipairs(NS.db.lists) do
        local stale
        for toyID in pairs(list.toyIDs) do
            if not NS.scannedToys[toyID] then
                stale = stale or {}
                stale[#stale + 1] = toyID
            end
        end
        if stale then
            for _, id in ipairs(stale) do
                list.toyIDs[id] = nil
            end
        end
    end

    for listKey, state in pairs(NS.db.rotationState) do
        if type(state) ~= "table" then
            NS.db.rotationState[listKey] = nil
        elseif type(state.remaining) ~= "table" then
            state.remaining = {}
        end
    end

    local orphans
    for listKey in pairs(NS.db.rotationState) do
        if listKey ~= "__all__" and not NS.GetListByName(listKey) then
            orphans = orphans or {}
            orphans[#orphans + 1] = listKey
        end
    end
    if orphans then
        for _, key in ipairs(orphans) do
            NS.db.rotationState[key] = nil
        end
    end

    for listKey, state in pairs(NS.db.rotationState) do
        if state.remaining and #state.remaining > 0 then
            local pool = NS.GetOwnedToysForList(listKey)
            wipe(validatePoolSet)
            for _, id in ipairs(pool) do
                validatePoolSet[id] = true
            end

            local writeIdx = 0
            for i = 1, #state.remaining do
                if validatePoolSet[state.remaining[i]] then
                    writeIdx = writeIdx + 1
                    state.remaining[writeIdx] = state.remaining[i]
                end
            end
            for i = #state.remaining, writeIdx + 1, -1 do
                state.remaining[i] = nil
            end
        end

        if state.lastUsed and (not NS.scannedToys[state.lastUsed] or not NS.scannedToys[state.lastUsed].owned) then
            state.lastUsed = nil
        end
    end
end

function NS.PreSelectAllButtons()
    if InCombatLockdown() then return end

    for listKey, btn in pairs(NS.buttons) do
        local currentToy = btn:GetAttribute("toy")
        local hasValid = currentToy and NS.scannedToys[currentToy] and NS.scannedToys[currentToy].owned
        if not hasValid then
            LoadQueuedOrPick(listKey, btn)
        end
    end
end

function NS.SyncListButtons()
    if InCombatLockdown() then return end
    MapButtons()
    NS.PreSelectAllButtons()
end

function NS.CreateListButton(listName)
    MapButtons()
    NS.EnsureMacro(listName, NS.MacroNameForList(listName))

    if not InCombatLockdown() and NS.buttons[listName] then
        PickAndApply(listName, NS.buttons[listName])
    end
end

function NS.RemoveListButton(listName)
    ReleaseButton(listName)

    if not InCombatLockdown() then
        local macroName = NS.macroNames[listName] or NS.MacroNameForList(listName)
        local existingID = GetMacroIndexByName(macroName)
        if existingID and existingID > 0 then
            DeleteMacro(existingID)
        end
    end

    NS.macroNames[listName] = nil
    NS.db.rotationState[listName] = nil
end

function NS.RenameListButton(oldName, newName)
    if InCombatLockdown() then return false end

    if NS.db.rotationState[oldName] then
        NS.db.rotationState[newName] = NS.db.rotationState[oldName]
        NS.db.rotationState[oldName] = nil
    end

    local btn = NS.buttons[oldName]
    NS.buttons[oldName] = nil
    if btn then
        btn.listKey = newName
        NS.buttons[newName] = btn
    end
    local oldMacroName = NS.macroNames[oldName]
    NS.macroNames[oldName] = nil
    MapButtons()

    local newMacroName = NS.MacroNameForList(newName)
    local macroID = oldMacroName and GetMacroIndexByName(oldMacroName)
    if macroID and macroID > 0 then
        NS.macroNames[newName] = newMacroName
        WriteMacro(newName, macroID, newMacroName)
    else
        NS.EnsureMacro(newName, newMacroName)
    end

    NS.PreSelectAllButtons()
    return true
end

function NS.RefreshListButton(listKey)
    NS.ResetRotation(listKey)
    if not InCombatLockdown() and NS.buttons[listKey] then
        PickAndApply(listKey, NS.buttons[listKey])
    end
end
