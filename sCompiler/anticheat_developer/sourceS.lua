local resourceState = {}


addEventHandler("onResourceStart", root, function(startedResource)
    local resourceName = getResourceName(startedResource)

    local adminPlayers = {}

    for _, playerElement in pairs(getElementsByType("player")) do
        if (getElementData(playerElement, "acc.adminLevel") or 0) >= 8 then
            table.insert(adminPlayers, playerElement)
        end
    end

    if not resourceState[resourceName] then
        resourceState[resourceName] = {
            state = "started",
            timer = nil,
        }
    end

    resourceState[resourceName].state = "started"

    if isTimer(resourceState[resourceName].timer) then
        outputChatBox("[color=sightorange][SeelMTA - Developer]: [color=hudwhite]Egy resource [color=sightyellow]újraindult[color=hudwhite]. [color=sightblue]("..resourceName..")", adminPlayers)
    
        killTimer(resourceState[resourceName].timer)
        resourceState[resourceName].timer = nil
    else
        outputChatBox("[color=sightorange][SeelMTA - Developer]: [color=hudwhite]Egy resource [color=sightgreen]elindult. [color=sightblue]("..resourceName..")", adminPlayers)
    end
end)

addEventHandler("onResourceStop", root, function(stoppedResource)
    local resourceName = getResourceName(stoppedResource)

    if not resourceState[resourceName] then
        resourceState[resourceName] = {
            state = "stopped",
            timer = nil,
        }
    end

    local adminPlayers = {}

    for _, playerElement in pairs(getElementsByType("player")) do
        if (getElementData(playerElement, "acc.adminLevel") or 0) >= 8 then
            table.insert(adminPlayers, playerElement)
        end
    end

    resourceState[resourceName].state = "stopped"

    resourceState[resourceName].timer = setTimer(function()
        outputChatBox("[color=sightorange][SeelMTA - Developer]: [color=hudwhite]Egy resource [color=sightred]leállt. [color=sightblue]("..resourceName..")", adminPlayer)
    end, 100, 1)
end)