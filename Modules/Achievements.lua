local _, ns = ...

local function Build(parent)
    local placeholder = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    placeholder:SetPoint("CENTER", parent, "CENTER", 0, 0)
    placeholder:SetTextColor(0.75, 0.78, 0.84)
    placeholder:SetText("Erfolge – In Vorbereitung")
end

ns:RegisterModule({
    id = "achievements",
    title = "Erfolge",
    order = 30,
    Build = Build,
})
