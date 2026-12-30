local shutdownTimer = false
local shutdownTimeLeft = 0
local shutdownReason = ""

addCommandHandler("setserverstop",
    function (sourcePlayer, commandName, minutes, ...)
        if exports.sPermission:hasPermission(sourcePlayer, "shutdown") then
            minutes = tonumber(minutes)

            if not (minutes and (...)) then
                outputChatBox("[color=sightblue][SeelMTA - Használat]: #ffffff/" .. commandName .. " [Perc] [Indok]", sourcePlayer, 0, 0, 0, true)
                return
            end

            if isTimer(shutdownTimer) then
                killTimer(shutdownTimer)
            end

            shutdownReason = table.concat({...}, " ")
            shutdownTimeLeft = minutes * 60
            shutdownTimer = setTimer(shutdownTick, 1000, shutdownTimeLeft)
            shutdownTick()

            triggerClientEvent(getElementsByType("player"), "startShutdown", resourceRoot, shutdownTimeLeft)

            --exports.sg_administration:showAdminMessage("[color=sightgreen]" .. getElementData(sourcePlayer, "acc.adminNick") ..  "#ffffff Szerver leállási időzitőtt állitott be INDOK: [" .. shutdownReason .. "] " .. minutes .. " perc múlva a szerver leáll.")

            outputChatBox("#d75959[SZERVER LEÁLLÍTÁS]: Indoklás: #ffffff" .. shutdownReason, root, 0, 0, 0, true)
            outputChatBox("#d75959[SZERVER LEÁLLÍTÁS]: Mindenkinek erősen ajánlott a folyamatban lévő munkákat leadni, mivel azok jelenlegi állapota nem kerül mentésre!", root, 0, 0, 0, true)
        else
            outputChatBox("[color=sightred][SeelMTA - Hiba]: #ffffffNincs jogosultságod a parancs használatához!", sourcePlayer, 255, 0, 0, true)
        end
    end
)



addCommandHandler("stopserverstop",
    function (sourcePlayer, commandName)
        if exports.sPermission:hasPermission(sourcePlayer, "shutdown") then
            if shutdownTimer then
                if isTimer(shutdownTimer) then
                    killTimer(shutdownTimer)
                end

                shutdownTimer = nil
                shutdownTimeLeft = 0
                shutdownReason = ""

                triggerClientEvent("stopShutdown", resourceRoot)
                outputChatBox("[color=sightblue][SeelMTA - Shutdown]: #ffffffA leállítási folyamat megszakítva.", root, 0, 0, 0, true)
            else
                outputChatBox("[color=sightgreen][SeelMTA - Shutdown]: #ffffffNincs leállítás folyamatban.", sourcePlayer, 0, 0, 0, true)
            end
        else
            outputChatBox("[color=sightred][SeelMTA - Shutdown]: #ffffffNincs jogosultságod a parancs használatához!", sourcePlayer, 255, 0, 0, true)
        end
    end
)

function shutdownTick()
    if shutdownTimeLeft > 0 then
        local minute = math.floor(shutdownTimeLeft / 60)
        local seconds = shutdownTimeLeft - minute * 60

        if (minute == 0 and seconds ~= 0) or seconds == 0 then
            triggerClientEvent(getElementsByType("player"), "shutdownTick", resourceRoot)

            if minute > 0 and seconds == 0 then
                outputChatBox("#d75959[SZERVER LEÁLLÍTÁS]: Figyelem, a szerver #ffffff" .. minute .. " perc #d75959múlva leáll!", root, 0, 0, 0, true)
                triggerClientEvent(getElementsByType("player"), "sg_shutdown:updateShutdownTime", resourceRoot, minute * 60)
            elseif minute == 0 and seconds ~= 0 then
                outputChatBox("#d75959[SZERVER LEÁLLÍTÁS]: Figyelem, a szerver #ffffff" .. seconds .. " másodperc #d75959múlva leáll!", root, 0, 0, 0, true)
                triggerClientEvent(getElementsByType("player"), "sg_shutdown:updateShutdownTime", resourceRoot, seconds)
            end
        end
    else
        shutdown(shutdownReason or "")
    end

    shutdownTimeLeft = shutdownTimeLeft - 1
end