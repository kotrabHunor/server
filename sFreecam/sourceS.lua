local appliedFreecams = {}

addEvent("applyFreecamAlpha", true)
addEventHandler("applyFreecamAlpha", root, function()
    if client and client == source then
        if exports.sPermission:hasPermission(client, "freecam") then
            appliedFreecams[client] = not (appliedFreecams[client] or false)
            setElementAlpha(client, appliedFreecams[client] and 0 or 255)
        end
    end
end)