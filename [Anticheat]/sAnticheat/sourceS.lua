local anticheatFunctions = {}
local anticheatKicks = {}
local anticheatGsubs = {
    ["  "] = "",
    ["{"] = "```",
    ["}"] = "```",
}

anticheatFunctions["webhookCallBack"] = function(data, info)

end

anticheatFunctions["sendWebhookMessage"] = function(message)
    if message then
        local data = {
            embeds = {
                {
                    title = "**Anti-Cheat Alert**",
                    description = "",
                    fields = {
                        {
                            name = "**Alert Details**",
                            value = "```" .. message .. "```",
                            inline = false
                        }
                    },
                    color = 16711680,
                    footer = {
                        text = "Anti-Cheat System",
                    },
                    timestamp = getRealTime().timestamp
                }
            }
        }

        local jsonData = toJSON(data, true)
        local contentLength = tostring(#jsonData)

        local sendOptions = {
            method = "POST",
            headers = {
                ["Content-Type"] = "application/json",
                ["Content-Length"] = contentLength,
            },
            postData = jsonData
        }

        fetchRemote("https://discord.com/api/webhooks/1359847978558296154/6SjCdFn0yhyUGnse-doOoeS2_RUWdxNng8x4BydeG7r0Zy0Y7xEg71hxthYEJN6f_xep", sendOptions, anticheatFunctions["webhookCallBack"])
    end
end

local responseTicks = {}
local validPlayers = {}

aesKey = "jCaL5JIdUkHNojmu"

function onPlayerResourceStart(startedResource)
	local resourceName = getResourceName(startedResource)
    if resourceName == "sLast" or (startedResource == getThisResource() and getElementData(source, "loggedIn")) then

        local player = source

        triggerClientEvent(player, "startHeartBeat", player)
        validPlayers[player] = {true, false}

        local serial = getPlayerSerial(player)

        local hashedSerial, iv = encodeString("aes128", serial, {key = aesKey})

        triggerClientEvent(player, "onPlayerCacheInfo", player, serial, {hashedSerial, iv}, aesKey)

        setTimer(function(player)
            anticheatFunctions.processPlayer(player)
        end, 100000, 1, player)
    end
end
addEventHandler("onPlayerResourceStart", root, onPlayerResourceStart)


anticheatFunctions["processPlayer"] = function(playerElement)
    if validPlayers[playerElement] and validPlayers[playerElement][2] then
        validPlayers[playerElement] = {true, false}
    else
        if not validPlayers[playerElement] then
        else
            anticheatBan(playerElement, "0x04 - removeDebugHook - FRENK", {
                banReason = "removeDebughook",
            }, true)
        end
    end
end


addEvent("sendACHeartBeat", true)
addEventHandler("sendACHeartBeat", root, function()
    local tbl = {"got heartbeat from", inspect(client), getRealTime().timestamp}
end)

addEvent(getResourceName(getThisResource()).."::gotFrenkStatus", true)
addEventHandler(getResourceName(getThisResource()).."::gotFrenkStatus", root, function()
    if validPlayers[client] then
        local anticheatState = validPlayers[client] and validPlayers[client][2]
        if not anticheatState then
            validPlayers[client][2] = true
        end
    end
end)

anticheatFunctions["banPlayer"] = function(player, reason, details)
    if player and reason then
        local details = details or {}
        
        details.playerSerial = getPlayerSerial(player)
        details.playerIP = getPlayerIP(player)
        details.playerName = getPlayerName(player)

        table.sort(details, function(a, b)
            return a > b
        end)

        local message = inspect(details)

        for key, value in pairs(anticheatGsubs) do
            message = message:gsub(key, value)
        end
        
        local serial = getPlayerSerial(player)
        if anticheatKicks[serial] then
            banPlayer(player, true, false, true, config.name, reason)
        else
            anticheatKicks[serial] = true
            kickPlayer(player, reason)
        end

        if reason == "addDebugHook" then

            local embedDatas = {
                username = "SeelMTA - Anticheat [DEBUGHOOK ALERT]",
                title = "Megpróbált hozzáadni egy debughookot!",

                color = "sightred",
                embedData = {
                    embedFields = {
                        {
                            name = "Játékos neve - [Serialja]",
                            value = "```"..getElementData(player, "visibleName"):gsub("_", " ").. " - ".. getPlayerSerial(player).."```",
                            inline = true
                        },
                    },
                },
            }

            exports.sAnticheat:sendEmbedMessage(embedDatas, "anticheat")
        end

        if reason == "removeDebugHook" then

            local embedDatas = {
                username = "SeelMTA - Anticheat [DEBUGHOOK ALERT]",
                title = "Megpróbált eltávolítani egy debughookot!",

                color = "sightred",
                embedData = {
                    embedFields = {
                        {
                            name = "Játékos neve - [Serialja]",
                            value = "```"..getElementData(player, "visibleName"):gsub("_", " ").. " - ".. getPlayerSerial(player).."```",
                            inline = true
                        },
                    },
                },
            }

            exports.sAnticheat:sendEmbedMessage(embedDatas, "anticheat")
        end

        if reason == "changedSerial#1" then

            local embedDatas = {
                username = "SeelMTA - Anticheat [SERIALCHANGE ALERT]",
                title = "Clientside serial nem egyezik meg a serverside seriallal!",

                color = "sightred",
                embedData = {
                    embedFields = {
                        {
                            name = "Játékos neve - [Serialja]",
                            value = "```"..getElementData(player, "visibleName"):gsub("_", " ").. " - ".. getPlayerSerial(player).."```",
                            inline = true
                        },
                    },
                },
            }

            exports.sAnticheat:sendEmbedMessage(embedDatas, "anticheat")
        end
    end
end

local limits = {
    ["money"] = 100000000,
    ["bankmoney"] = 1000000,
    ["premiumpoints"] = 1000000,
    ["ssc"] = 1000000,
}

function playerEconomyDataChange(source, dataName, oldValue, newValue)
    if limits[dataName] then
        if newValue > limits[dataName] then
            for key, player in pairs(getElementsByType("player")) do
                local adminLevel = getElementData(player, "acc.adminLevel") or 0

                if adminLevel >= 7 then
                    local playerName = getElementData(source, "visibleName"):gsub("_", " ")
                    local playerID = getElementData(source, "playerID")
                end
            end
        end
    end

    if client then
        local type = getElementType(source)

        if dataName and config.protectedElementDatas[type] and config.protectedElementDatas[type][dataName] then
        end
    end
end

addEventHandler("onPlayerTriggerEventThreshold", getRootElement(), function()
end)

addEventHandler("onPlayerWeaponSwitch", getRootElement(), function(previousWeaponID, currentWeaponID)
    if config.blockedWeapons[previousWeaponID] or config.blockedWeapons[currentWeaponID] then
        anticheatFunctions.banPlayer(source, "0x03", {
            banReason = "Player switched to an illegal weapon",
            previousWeapon = getWeaponNameFromID(previousWeaponID) .. " (" .. previousWeaponID .. ")",
            currentWeapon = getWeaponNameFromID(currentWeaponID) .. " (" .. currentWeaponID .. ")"
        })
    end
end)

addEventHandler("onPlayerWeaponFire", getRootElement(), function()
    local weapon = getPedWeapon(source)

    if config.blockedWeapons[weapon] then
        anticheatFunctions.banPlayer(source, "0x04", {
            banReason = "Player fired an illegal weapon",
            firedWeapon = getWeaponNameFromID(weapon) .. " (" .. weapon .. ")",
        })
    end
end)

addEvent("sight::reportPlayer", true)
addEventHandler("sight::reportPlayer", getRootElement(), function(reason, details)
    anticheatFunctions.banPlayer(client, reason, details)
end)

local vpnConfiguration = {}
vpnConfiguration.startCheck = true
vpnConfiguration.avoidedIp = {
    "127.0.0.1",
    "0.0.0.0",
    "::1",
}
vpnConfiguration.avoidedSerials = {
    "7F32DDC85AAC02BCAC80C701B4C278B3",
}

vpnConfiguration.timeout = 10000
vpnConfiguration.maxRetries = 3
vpnConfiguration.vpnDetectionMethods = {
    "proxycheck",
    "ipapi",
    "ipinfo",
    "manual"
}
vpnConfiguration.enableVPNDetection = true
vpnConfiguration.strictMode = false
vpnConfiguration.whitelistCountries = {
    "HU",
    "AT",
    "SK",
    "RO",
    "HR",
    "SI",
}

vpnConfiguration.knownVPNProviders = {
    "nordvpn", "expressvpn", "cyberghost", "protonvpn", "surfshark",
    "private internet access", "tunnelbear", "windscribe", "mullvad",
    "ivpn", "perfect privacy", "airvpn", "hide.me", "vpn.ac"
}

vpnConfiguration.torExitNodes = {
}

function updateTorExitNodes()
    fetchRemote("https://check.torproject.org/exit-addresses", {
        method = "GET"
    }, function(response, error)
        if error.statusCode == 200 and response then
            local lines = split(response, "\n")
            local newNodes = {}
            
            for _, line in ipairs(lines) do
                if string.find(line, "^ExitAddress") then
                    local ip = string.match(line, "ExitAddress (%d+%.%d+%.%d+%.%d+)")
                    if ip then
                        table.insert(newNodes, ip)
                    end
                end
            end
            
            if #newNodes > 0 then
                vpnConfiguration.torExitNodes = newNodes
                outputDebugString("[sAnticheat] Updated TOR exit nodes: " .. #newNodes .. " nodes")
            end
        end
    end, false, 30000)
end

setTimer(updateTorExitNodes, 21600000, 0)
updateTorExitNodes()

addEventHandler("onResourceStart", getRootElement(), function(res)
    if res == getThisResource() and vpnConfiguration.startCheck then
        local players = getElementsByType("player")

        setTimer(function()
            for _, playerElement in pairs(getElementsByType("player")) do
                anticheatFunctions.processPlayer(playerElement)
            end
        end, 108000, 0)

        for i = 1, #players do
            if players[i] then
                setTimer(checkVPN, i * 100, 1, players[i])
            end
        end
    end
end)

local fetchUsages = 0

function checkVPN(player)
    if not isElement(player) then
        return false
    end

    if not vpnConfiguration.enableVPNDetection then
        return false
    end
    
    local ip = getPlayerIP(player)
    if not ip or ip == "" then
        logVPNCheck("fetch-fail", {"Invalid IP", "IP Check"}, player)
        return false
    end

    for key, serial in pairs(vpnConfiguration.avoidedSerials) do
        if serial == getPlayerSerial(player) then
            return false 
        end
    end

    for key, ip2 in pairs(vpnConfiguration.avoidedIp) do
        if ip == ip2 then
            return false
        end
    end

    local detectionResults = {}
    local completedChecks = 0
    local totalChecks = #vpnConfiguration.vpnDetectionMethods
    
    local function onDetectionComplete()
        completedChecks = completedChecks + 1

        if completedChecks >= totalChecks then
            evaluateVPNResults(player, detectionResults, ip)
        end
    end

    fetchRemote("https://proxycheck.io/v2/" .. ip .. "?key=free&vpn=1&risk=1", {
        method = "GET",
        headers = {
            ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
        }
    }, function(response, error)
        if error.statusCode == 200 and response then
            local success, data = pcall(fromJSON, response)
            if success and data and data[ip] then
                local ipInfo = data[ip]
                detectionResults.proxycheck = {
                    proxy = ipInfo.proxy == "yes",
                    vpn = ipInfo.proxy == "yes",
                    risk = ipInfo.risk or 0,
                    country = ipInfo.country,
                    provider = ipInfo.provider
                }
            end
        end
        onDetectionComplete()
    end, false, vpnConfiguration.timeout)

    fetchRemote("http://ip-api.com/json/" .. ip .. "?fields=status,message,country,countryCode,region,regionName,city,zip,lat,lon,timezone,isp,org,as,mobile,proxy,hosting,query", {
        method = "GET"
    }, function(response, error)
        if error.statusCode == 200 and response then
            local success, data = pcall(fromJSON, response)
            if success and data and data.status == "success" then
                detectionResults.ipapi = {
                    country = data.country,
                    countryCode = data.countryCode,
                    isp = data.isp,
                    org = data.org,
                    mobile = data.mobile,
                    proxy = data.proxy,
                    hosting = data.hosting
                }
            end
        end
        onDetectionComplete()
    end, false, vpnConfiguration.timeout)

    local function manualDetection()
        local suspicious = false
        local reason = ""

        for _, torIP in ipairs(vpnConfiguration.torExitNodes) do
            if ip == torIP then
                suspicious = true
                reason = "TOR exit node detected"
                break
            end
        end

        local ipParts = split(ip, ".")
        if #ipParts == 4 then
            local firstOctet = tonumber(ipParts[1])
            local secondOctet = tonumber(ipParts[2])

            if (firstOctet == 10) or 
               (firstOctet == 172 and secondOctet >= 16 and secondOctet <= 31) or
               (firstOctet == 192 and secondOctet == 168) then
                suspicious = true
                reason = "Private IP range detected"
            end
        end
        
        detectionResults.manual = {
            suspicious = suspicious,
            reason = reason
        }
        onDetectionComplete()
    end
    
    setTimer(manualDetection, vpnConfiguration.timeout, 1)
end

function evaluateVPNResults(player, results, ip)
    local isVPN = false
    local reason = ""
    local confidence = 0

    if results.proxycheck then
        if results.proxycheck.proxy or results.proxycheck.vpn then
            isVPN = true
            confidence = confidence + 80
            reason = "ProxyCheck detected proxy/VPN"
        end
        if results.proxycheck.risk > 50 then
            confidence = confidence + 20
        end
    end

    if results.ipapi then
        if results.ipapi.proxy then
            isVPN = true
            confidence = confidence + 90
            reason = "IP-API detected proxy"
        end
        if results.ipapi.hosting then
            confidence = confidence + 30
            reason = reason .. " (Hosting service detected)"
        end

        if results.ipapi.isp or results.ipapi.org then
            local ispLower = string.lower(results.ipapi.isp or "")
            local orgLower = string.lower(results.ipapi.org or "")
            
            for _, provider in ipairs(vpnConfiguration.knownVPNProviders) do
                if string.find(ispLower, provider) or string.find(orgLower, provider) then
                    isVPN = true
                    confidence = confidence + 95
                    reason = "Known VPN provider detected: " .. provider
                    break
                end
            end
        end
    end

    if results.manual then
        if results.manual.suspicious then
            confidence = confidence + 40
            if reason ~= "" then
                reason = reason .. " | " .. results.manual.reason
            else
                reason = results.manual.reason
            end
        end
    end

    if isVPN and confidence >= 70 then
        local isWhitelisted = false
        if results.ipapi and results.ipapi.countryCode then
            for _, countryCode in ipairs(vpnConfiguration.whitelistCountries) do
                if results.ipapi.countryCode == countryCode then
                    isWhitelisted = true
                    break
                end
            end
        end
        
        if isWhitelisted then
            logVPNCheck("vpn-whitelisted", {reason, confidence, ip, "Whitelisted country"}, player)
        else
            logVPNCheck("vpn-detected", {reason, confidence, ip}, player)
            anticheatFunctions.banPlayer(player, "0x08", {
                banReason = "VPN/Proxy detected",
                detectionMethod = reason,
                confidence = confidence
            })
        end
    else
        local country = "Unknown"
        if results.ipapi and results.ipapi.country then
            country = results.ipapi.country
        elseif results.proxycheck and results.proxycheck.country then
            country = results.proxycheck.country
        end
        
        logVPNCheck("connection-info", {country, ip}, player)
    end
end

function logVPNCheck(reportType, reportDetails, userElem)
    local reportTypeTexts = {
        ["connection-info"] = {
            "Egy játékos csatlakozott a szerverre.",
            embedFields = {
                {
                    name = "Játékos neve",
                    value = "```"..getPlayerName(userElem):gsub("_", " ").."```",
                    inline = true
                },
                {
                    name = "Ország",
                    value = "```"..reportDetails[1].."```",
                    inline = true
                },
                {
                    name = "Játékos IP címe",
                    value = "```"..(reportDetails[2] or "Ismeretlen").."```",
                }
            },
        },
        ["vpn-detected"] = {
            "VPN/Proxy felhasználó észlelve!",
            embedFields = {
                {
                    name = "Játékos neve",
                    value = "```"..getPlayerName(userElem):gsub("_", " ").."```",
                    inline = true
                },
                {
                    name = "Észlelési módszer",
                    value = "```"..(reportDetails[1] or "Ismeretlen").."```",
                    inline = true
                },
                {
                    name = "Bizonyosság",
                    value = "```"..(reportDetails[2] or "0").."%```",
                    inline = true
                },
                {
                    name = "IP Cím",
                    value = "```"..(reportDetails[3] or "Ismeretlen").."```",
                }
            },
        },
        ["vpn-whitelisted"] = {
            "VPN/Proxy felhasználó észlelve (Whitelisted)",
            embedFields = {
                {
                    name = "Játékos neve",
                    value = "```"..getPlayerName(userElem):gsub("_", " ").."```",
                    inline = true
                },
                {
                    name = "Észlelési módszer",
                    value = "```"..(reportDetails[1] or "Ismeretlen").."```",
                    inline = true
                },
                {
                    name = "Bizonyosság",
                    value = "```"..(reportDetails[2] or "0").."%```",
                    inline = true
                },
                {
                    name = "IP Cím",
                    value = "```"..(reportDetails[3] or "Ismeretlen").."```",
                    inline = true
                },
                {
                    name = "Státusz",
                    value = "```"..(reportDetails[4] or "Whitelisted").."```",
                }
            },
        },
        ["fetch-fail"] = {
            "IP Cím lekérési hiba",
            embedFields = {
                {
                    name = "Játékos neve",
                    value = "```"..getPlayerName(userElem):gsub("_", " ").."```",
                    inline = true
                },
                {
                    name = "IP Cím",
                    value = "```"..reportDetails[1].."```",
                    inline = true
                },
                {
                    name = "VPN Checker",
                    value = "```"..(reportDetails[2] or "Ismeretlen").."```"
                }
            },
        },
        ["fetch-count-alert"] = {
            "API Kérések száma magas!",
            embedFields = {
                {
                    name = "Jelenlegi szám",
                    value = "```"..reportDetails[1].."```",
                    inline = true
                },
                {
                    name = "Megengedett",
                    value = "```1000```",
                    inline = true
                },
            },
        },
    }

    local embedDatas = {
        username = "SeelMTA - Log [Anticheat]",
        title = reportTypeTexts[reportType][1].." | SeelMTA | seelmta.hu",
        color = "sightred",

        embedData = {
            embedFields = reportTypeTexts[reportType].embedFields
        },
    }

    exports.sAnticheat:sendEmbedMessage(embedDatas, "vpnlog")
end

addEventHandler("onPlayerJoin", getRootElement(), function()
	checkVPN(source)
end)

function anticheatBan(playerElement, banReason, onlyKick)
    if isElement(playerElement) then
        if onlyKick then
            redirectPlayer(playerElement, "212.73.137.123", 22003)
        else
            banPlayer(playerElement, true, true, true, "frenk (AC)", banReason)
        end
    end
end

local highStackAlerts = {
    [1] = 20,
    [2] = 1,
}

local exceptionPlayers = {
    ["FC543CC5BCCE7C48917D1F2EB849DC03"] = true,
    ["7024D09B30BC0800637A8D8F4F19BA54"] = true,
    ["C183F2A0E8D3ACC34094B3E980A6A8B4"] = true,
}

function getStackAlerts(itemId)
    if highStackAlerts[itemId] then
        return highStackAlerts[itemId]
    else
        return 30
    end
end

function getAdminPlayers()
    local adminPlayers = {}
    for k, v in ipairs(getElementsByType("player")) do
        if getElementData(v, "acc.adminLevel") and getElementData(v, "acc.adminLevel") >= 1 then
            table.insert(adminPlayers, v)
        end
    end
    return adminPlayers
end

function stackAlert(playerElement, itemData, targetId, targetType)

    if exceptionPlayers[getPlayerSerial(playerElement)] then
        return
    end

    local embedDatas = {
        username = "SeelMTA - Items [STACK ALERT]",
        title = "Egy játékosnak nagyobb stackje van egy itemből!",

        color = "sightred",
        embedData = {
            embedFields = {
                {
                    name = "Játékos neve - [Account ID]",
                    value = "```"..getElementData(playerElement, "visibleName"):gsub("_", " ").. " - ".. getElementData(playerElement, "char.ID").."```",
                    inline = true
                },
                {
                    name = "Item adatai - [Item neve - Mennyiség]",
                    value = "```".. exports.sItems:getItemName(tonumber(itemData.itemId)) .." - "..tostring(itemData.amount).."```",
                    inline = true
                },
                {
                    name = "",
                    value = "",
                    inline = false
                }
            },
        },
    }

    if targetId and targetType then
        table.insert(embedDatas.embedData.embedFields, {
            name = targetType == "vehicle" and "Jármű" or "Széf" .. " ID",
            value = "```"..tostring(targetId).."```",
        })
    end
    exports.sAnticheat:sendEmbedMessage(embedDatas, "stackalert")

    outputChatBox("[color=sightred][SeelMTA - Stack Alert]: [color=hudwhite]Egy játékos nagy mennyiségű azonos típusú itemmel rendelkezik! [color=sightred][" .. getElementData(playerElement, "char.name"):gsub("_", " ") .. " l " .. exports.sItems:getItemName(tonumber(itemData.itemId)) .. " l " .. tostring(itemData.amount) .. "]", getAdminPlayers())
end

addCommandHandler("vpnconfig", function(player, command, action, ...)
    if not hasObjectPermissionTo(player, "function.kickPlayer") then
        outputChatBox("[sAnticheat] Nincs jogosultságod a parancs használatához!", player, 255, 0, 0)
        return
    end
    
    if action == "status" then
        outputChatBox("[sAnticheat] VPN Detection Status:", player, 255, 255, 0)
        outputChatBox("Enabled: " .. tostring(vpnConfiguration.enableVPNDetection), player, 255, 255, 255)
        outputChatBox("Strict Mode: " .. tostring(vpnConfiguration.strictMode), player, 255, 255, 255)
        outputChatBox("Timeout: " .. vpnConfiguration.timeout .. "ms", player, 255, 255, 255)
        outputChatBox("TOR Exit Nodes: " .. #vpnConfiguration.torExitNodes, player, 255, 255, 255)
        
    elseif action == "toggle" then
        vpnConfiguration.enableVPNDetection = not vpnConfiguration.enableVPNDetection
        outputChatBox("[sAnticheat] VPN Detection " .. (vpnConfiguration.enableVPNDetection and "enabled" or "disabled"), player, 0, 255, 0)
        
    elseif action == "strict" then
        vpnConfiguration.strictMode = not vpnConfiguration.strictMode
        outputChatBox("[sAnticheat] Strict Mode " .. (vpnConfiguration.strictMode and "enabled" or "disabled"), player, 0, 255, 0)
        
    elseif action == "update" then
        updateTorExitNodes()
        outputChatBox("[sAnticheat] Updating TOR exit nodes...", player, 0, 255, 0)
        
    else
        outputChatBox("[sAnticheat] VPN Config Commands:", player, 255, 255, 0)
        outputChatBox("/vpnconfig status - Show current settings", player, 255, 255, 255)
        outputChatBox("/vpnconfig toggle - Enable/disable VPN detection", player, 255, 255, 255)
        outputChatBox("/vpnconfig strict - Toggle strict mode", player, 255, 255, 255)
        outputChatBox("/vpnconfig update - Update TOR exit nodes", player, 255, 255, 255)
    end
end)