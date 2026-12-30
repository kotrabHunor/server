local discordWebookURL = {
--AntiCheat
    ["anticheat"] =        "https://discord.com/api/webhooks/1404525546527916202/6Kq4VBADTZcwTCN0PrawwQmwpjLFwAVKQkCu6SEMf1BpCBTcqyNzscDQCUyTMz66k3cx",
    ["vpnlog"] =           "https://discord.com/api/webhooks/1404525711317930038/IW_yaEsnsKYpKZrrtDBpud8kaia1_23sRKhnrT7fDes95IFo7vLCRObttxZaymWDhgop",
    ["screenshot"] =       "https://discord.com/api/webhooks/1404525792918241290/AQrnVsXCRZmzvwX3bGb5w_Q-wZM1hNXHiM5BTPZZVGYMo6zdTVFbGbVztTg3KHAQkj2K",
    ["resources"] =        "https://discord.com/api/webhooks/1404525934983254057/TzLiL2b7bCZs0OF0hZ77Q6A1Y-yuazTN-TqNmm9n147HYq3dyEGvl7OSHfA63kIU8ARz",
    ["stackalert"] =       "https://discord.com/api/webhooks/1404526045239185419/_tzaZZrNzqJO0qOa-fA7WB0_fKB9GoPCl_0SCjX_pYPiWDiK896QA1v-idGMqVNqQanA",
 --Player related
    ["kill"] =              "https://discord.com/api/webhooks/1404526126902018230/b_iyWvdhOkG92y2GAeN6hn8VkE1cQR25zUkJ7h6PqWUxhMQLRP4aEds8Sc5GwMaaWeGg",
    ["trunk"] =             "https://discord.com/api/webhooks/1404526223962406942/dJ1plajC7ibZX187IQrvkIx_s-4ySLhXVlLvEcVQeSNVej5iTr73O_JoC1NptuRdwNS2",
    ["atm"] =               "https://discord.com/api/webhooks/1404526305273188493/6YdnnlFdfjfBJUujqIJUXVt55bB_VqTpG0cL1y3lxsmBTcrna8Z_tm6QQCv-AxBSpBSa",
    ["ooc"] =               "https://discord.com/api/webhooks/1404526391914926091/TyFMgHJCWycwlr6zGT4uhtfALiIWDMucBTpfYmqll82GHz8wp8PkRcFoqGbI6popbkdk",
    ["rp"] =                "https://discord.com/api/webhooks/1404526483585896672/lYDHnnJgwiciJKyrv5Mry78AN-ekgzsZpYVDcvEP2is2MHmozAmX6doXZSlYl-ilM06h",
    ["trash"] =             "https://discord.com/api/webhooks/1404526567165661245/fGYNZqKtzX-bvreapRgdvzUUD40IWu2ikRPDyuV-HLoGTLo81180Xxyz2pHNA8rGZeLX",
    ["premiumshop"] =       "https://discord.com/api/webhooks/1404526647113416774/9zsdorJwwNMJkHxMXSk5aPpr-dQ1GHKx6j0ih-PMHGHObhGukypl8qXg2K6-biSM6pe0",
    ["safe"] =              "https://discord.com/api/webhooks/1404526732421107794/kIUfbnLyV9J71iX1e6m54h_FmPkLMBba-VYEQwMVg2IcqwWpm-MyKz4Tg_lukMuF6PHk",
    ["icchat"] =            "https://discord.com/api/webhooks/1404526807830626344/Tr6lbDIHSbYsfHgN2x0MzKtFl_NaQ5wxKJeGUniJAGFoWWxe2ubZf6sSQcPg8FE69arY",
--  ["casino"] =            "",
--  ["ssc"] =               "",
--  ["moneylog"] =          "",
--  ["interioreconomy"] =   "",
--  ["vehicleeconomy"] =    "",
--  ["pawnshop"] =          "",
--  ["fish"] =              "",
--Admin related
--  ["teleport"] =          "",
--  ["recon"] =             "",
    ["give"] =              "https://discord.com/api/webhooks/1404526992594042920/2KACYA0_N91f7WkKSI0e35L3aZA_4c5uo26Ghk3l9STx_OO3OVT0kIX8Rwv-D0Lcp757",
    ["adminchat"] =         "https://discord.com/api/webhooks/1404527089746706492/mHhhg0ssQ6DrrM_1S_L1VuhnWCcnm2CMjmGUoA2kJPdNVI1ny78o0ghVmLIMkv6kd5hU",
    ["aj"] =                "https://discord.com/api/webhooks/1404527172928147710/hlsxqMJnd-aT6LXbnpWcPr-udBJEBSODpzZe0eg0WP8nzb8gqGiLKPJTTOjx_CYIyMEz",
    ["changename"] =        "https://discord.com/api/webhooks/1404527255912321154/X8XvsWqnkvch8y7NfPw3jyGGSr9qx0oenOxlrUHlZT-e45RX0ncS5h8fU-RTKMyiW5YU",
    ["kick"] =              "https://discord.com/api/webhooks/1404527337072234667/D5Sqsld4co-6Cg-NYwP7YXHf3OEsQj01egSxJKiNDp8SLEpHBeyzjcWu9gRc1QNft7eQ",
    ["ban"] =               "https://discord.com/api/webhooks/1404527425077117131/oCIHrfowYNsYd-M1S7pv8jBvIavqp4cH5CvjYN9AU8jG-eDCy6Uj4abnQjTLzHmZLxp3",
    ["unban"] =             "https://discord.com/api/webhooks/1404527508660945026/XOBfrkZB8glNznuX6OHs0CEeiPd3VDtFcdAe2OQ5t0--kgJwMlk6WIthfzNOykSrrN3N",
--  ["getplayer"] =         "",
    ["setadminlevel"] =     "https://discord.com/api/webhooks/1404527586629124096/2Fb-_XenQ7SrR--Sz1bVVUnlErherjumXfh2TxHcefFAIFx-VljdjwATJnX1WYqD1Phc",
--  ["setadminnick"] =      "",
--  ["sethelperlevel"] =    "",
--  ["aduty"] =             "",
--  ["helperchat"] =        "",
--  ["asay"] =              "",
--  ["setstuff"] =          "",
--  ["changename"] =        "",
--  ["unflip"] =            "",
--  ["removeplate"] =       "",
--  ["setplatetext"] =      "",
--  ["setdim"] =            "",
--  ["setint"] =            "",
--  ["teleport"] =          "",
    ["ahelp"] =             "https://discord.com/api/webhooks/1404527671093887077/ZCPKizPigoN_S0yJTpZBKTo4MDRMyNKQBG1sZ_5MODoiiAV_Dg7eDBQkFYJo0Mf7bOie",
    ["astats"] =            "https://discord.com/api/webhooks/1404527745979125893/8tysX_lYcm42QnLloR6Nd4iD08Tf5lQQLyYOCws6VSpACljtbutx-tKWQ5nz7jjU_ooV",
    ["amoney"] =            "https://discord.com/api/webhooks/1404527819190436041/3sQ-m6NfKen81ARkrIQvLQ7WDFcep7MgVOfUv7q4Cz_8OUMafr-IhjrvZhAk-1MJGsrl",
    ["badgecreate"] =       "https://discord.com/api/webhooks/1404527895619178619/TrVmgyuzvIMu1ZYgCXWpGHywNhqc86kwSjrRYK59Hnxq5weYb_pdl5YeXcJ4mKOHr-Nl",
    ["premiumItem"] =       "https://discord.com/api/webhooks/1404527979882614925/_igh9b97wS0toh6ByTtghanqGbC1_M3UcIsIczZJvA5bvEVwi1QId1-4Sz5l8aS847zk",
--  ["adminvehicle"] =      "",
--Management related
--  ["cuponcreate"] =       "",
--  ["cuponuse"] =          "",
}

function sendWebhookMessage(message, type)
    if not discordWebookURL[type] then
        print("Unable to find type!")
        return
    end

    local sendOptions = {formFields = {content = message}}
    fetchRemote(discordWebookURL[type], sendOptions, webhookCallBackFunction)
end

local embedDatas = {}

local formattedTypeNames = {
    ["badgecreate"] = "Jelvény létrehozás",
}

local embedColors = {
    ["green"] = 65280,
    ["red"] = 16711680,
    ["sightgreen"] = 0x3CB882,
    ["sightgreen-second"] = 0x3CB8AA,
    ["sightred"] = 0xF35A5A,
    ["sightred-second"] = 0xFA785F,
    ["sightblue"] = 0x319AD7,
    ["sightblue-second"] = 0x31B4E1,
    ["sightyellow"] = 0xF3D65A,
    ["sightyellow-second"] = 0xFAF082,
    ["sightorange"] = 0xFF9514,
    ["sightorange-second"] = 0xFAB328,
    ["sightpurple"] = 0x943CB8,
    ["sightpurple-second"] = 0xB64CE2
}

function sendEmbedMessage(messageDetails, webhookType)
    local currentDateTime = os.date('%Y-%m-%d %H:%M:%S')

    local embedData = {
        username = messageDetails.username or "SeelMTA - Anticheat ["..(formattedTypeNames[webhookType] or "Nincs beállítva!").."]",
        avatar_url = 'https://cdn.discordapp.com/attachments/1403015039463723272/1404568260829118575/logo_1.png?ex=689ba9a0&is=689a5820&hm=710d877cdcac225a0a23d0ea41758717d18feb516a71f41484eda494fe82f506&',
        embeds = {
            {
                title = messageDetails.title or "SeelMTA - Log",
                color = embedColors[messageDetails.color] or 16711680,
                timestamp = currentDateTime,
                fields = messageDetails.embedData and messageDetails.embedData.embedFields or {},
                thumbnail = {
                    url = 'https://cdn.discordapp.com/attachments/1403015039463723272/1404568260829118575/logo_1.png?ex=689ba9a0&is=689a5820&hm=710d877cdcac225a0a23d0ea41758717d18feb516a71f41484eda494fe82f506&'
                },
                footer = {
                    text = "SeelMTA | seelmta.hu | @therealmuvesz",
                    icon_url = 'https://cdn.discordapp.com/attachments/1403015039463723272/1404568260829118575/logo_1.png?ex=689ba9a0&is=689a5820&hm=710d877cdcac225a0a23d0ea41758717d18feb516a71f41484eda494fe82f506&'
                }
            }
        }
    }

    local jsonData = toJSON(embedData, true)
    jsonData = jsonData:sub(2):sub(1, #jsonData - 2)

    local sendOptions = {
        queueName = "discord",
        connectionAttempts = 100,
        connectTimeout = 150000,
        method = "POST",
        postData = jsonData,
        headers = {
            ["Content-Type"] = "application/json",
        }
    }

    fetchRemote(discordWebookURL[webhookType], sendOptions, function(...) return arg end)
end

local developmentMode = false

function webhookCallBackFunction(responseData, err)
    if developmentMode then
        if responseData then
        end
        if err then
        end
    end
    return
end