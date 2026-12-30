local id = "1305262686954848376"

local datas = {
  [localPlayer] = {
    loggedIn = true,
    adminDuty = true,
    ["acc.adminNick"] = true,
    visibleName = true,
    playerID = true,
  },
}
local data = {}
local setrpc = false
local timer = nil


local zoneRename = {
  ["Easter Bay Airport"] = "Ring versenypálya"
}

function setRPCDetails()
  if setrpc then
    setDiscordRichPresenceDetails(string.format("SeelMTA (%d / %d)", #getElementsByType("player"), "830"))
    if data[localPlayer].loggedIn then
      if data[localPlayer].adminDuty then
        setDiscordRichPresenceState(string.format("Adminszolgálatban - %s (ID: %d)", data[localPlayer]["acc.adminNick"], data[localPlayer].playerID))
      else
        local zoneName = getZoneName(getElementPosition(localPlayer))
        if zoneRename[zoneName] then
          zoneName = zoneRename[zoneName]
        end
        setDiscordRichPresenceState(string.format("%s (ID: %d) - %s", data[localPlayer].visibleName:gsub("_", " "), data[localPlayer].playerID, zoneName))
      end
    elseif data[localPlayer].playerID then
      setDiscordRichPresenceState(string.format("%s (ID: %d) - épp csatlakozik", getPlayerName(localPlayer), data[localPlayer].playerID))
    end
  end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
  for element, dataKeys in pairs(datas) do
    data[element] = {}
    for key in pairs(dataKeys) do
      data[element][key] = getElementData(element, key)
    end
  end
  setrpc = setDiscordApplicationID(id)
  if setrpc then
    setDiscordRichPresenceDetails(string.format("SeelMTA (%d / %d)", #getElementsByType("player"), "830"))
    setDiscordRichPresenceAsset("SeelMTA", "SeelMTA")
    setDiscordRichPresenceButton(1, "Csatlakozás", "https://discord.gg/SeelMTA")
    setDiscordRichPresenceButton(2, "Discord szerver", "https://discord.gg/SeelMTA")
    setDiscordRichPresenceStartTime(1)
    setRPCDetails()
    timer = setTimer(setRPCDetails, 1000, 0)
  end
end)

addEventHandler("onClientElementDataChange", root, function(dataKey, oldValue, newValue)
  if datas[source] and datas[source][dataKey] then
    data[source][dataKey] = newValue
  end
end)