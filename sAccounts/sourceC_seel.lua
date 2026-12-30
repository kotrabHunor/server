local seelexports = {
  sGui = false,
  sDamage = false,
  sWeather = false,
  sWater = false,
  sDashboard = false,
  sVehicles = false,
  sHud = false,
  sCore = false,
  sGroups = false,
  sClothesshop = false,
  sChat = false
}
local function seelangProcessExports()
  for k in pairs(seelexports) do
    local res = getResourceFromName(k)
    if res and getResourceState(res) == "running" then
      seelexports[k] = exports[k]
    else
      seelexports[k] = false
    end
  end
end
seelangProcessExports()
if triggerServerEvent then
  addEventHandler("onClientResourceStart", getRootElement(), seelangProcessExports, true, "high+9999999999")
end
if triggerClientEvent then
  addEventHandler("onResourceStart", getRootElement(), seelangProcessExports, true, "high+9999999999")
end
local seelangWaiterState0 = false
local function seelangProcessResWaiters()
  if not seelangWaiterState0 then
    local res0 = getResourceFromName("sGui")
    if res0 and getResourceState(res0) == "running" then
      initGmText()
      seelangWaiterState0 = true
    end
  end
end
if triggerServerEvent then
  addEventHandler("onClientResourceStart", getRootElement(), seelangProcessResWaiters)
end
if triggerClientEvent then
  addEventHandler("onResourceStart", getRootElement(), seelangProcessResWaiters)
end
local seelangStrmMode = true
if seelexports.sDashboard then
  local val = seelexports.sDashboard:getStreamerMode()
  seelangStrmMode = val
end
local streamerSounds = {}
function seelangSoundDestroy()
  streamerSounds[source] = nil
end
function setStreamerModeVolume(sound, vol)
  if not sound then
    return
  end
  if not streamerSounds[sound] then
    addEventHandler("onClientElementDestroy", sound, seelangSoundDestroy)
  end
  streamerSounds[sound] = vol
  setSoundVolume(sound, seelangStrmMode and 0 or vol)
end
addEventHandler("streamerModeChanged", getRootElement(), function(val)
  seelangStrmMode = val
  for sound, vol in pairs(streamerSounds) do
    setSoundVolume(sound, val and 0 or vol)
  end
end)
screenX, screenY = guiGetScreenSize()
local loginMusicFadeOut = false
local loginMusic = false
function createLoginMusic()
  if isElement(loginMusic) then
    destroyElement(loginMusic)
  end
  loginMusic = nil
  loginMusic = playSound("files/login" .. math.random(1, 7) .. ".mp3", true)
  setStreamerModeVolume(loginMusic, 1)
end
function fadeOutLoginMusic()
  if not loginMusicFadeOut then
    addEventHandler("onClientPreRender", getRootElement(), fadeOutMusicPre)
  end
  loginMusicFadeOut = getTickCount()
end
function fadeOutMusicPre()
  local p = (getTickCount() - loginMusicFadeOut) / 4000
  if 1 <= p then
    loginMusicFadeOut = false
    if isElement(loginMusic) then
      destroyElement(loginMusic)
    end
    loginMusic = nil
    removeEventHandler("onClientPreRender", getRootElement(), fadeOutMusicPre)
  else
    setStreamerModeVolume(loginMusic, 1 - p)
  end
end
local mainColor = "sightgreen"
local mainSecColor = "sightgreen-second"
local loginPanelGui = false
local serialLabel = false
local characterSelectGui = false
local loginButton = false
local loginUsernameInput = false
local loginPasswordInput = false
local loginRememberCheckbox = false
local loginLogoTimer = false
function loginLogoSequence(logo, alreadyOut)
  if loginPanelGui then
    if not alreadyOut then
      seelexports.sGui:playLogoAnimation(logo, "in", 200)
    end
    setTimer(function()
      if loginPanelGui then
        seelexports.sGui:playLogoAnimation(logo, "out", 200)
        loginLogoTimer = setTimer(loginLogoSequence, 1200, 1, logo)
      end
    end, 5000, 1)
  end
end
local charSelected = false
local charSetObj = false
local charSetPeds = {}
local characterDatas = {}
local currentCharacter = 1
local characterDatasGui = false
idles = {
  "shift",
  "stretch",
  "strleg",
  "time"
}
function nextIdleAnimation()
  if charSetPeds and not charSelected then
    for id in pairs(charSetPeds) do
      setPedAnimation(charSetPeds[id], "playidles", idles[math.random(#idles)], -1, false, false)
    end
    setTimer(nextIdleAnimation, math.random(1500, 5000), 1)
  end
end
local loadingEnded = false
local isCharacterSelected = getElementData(localPlayer, "loggedIn")
function getIsCharacterSelected()
  return isCharacterSelected
end
addEvent("characterSelected", true)
addEventHandler("characterSelected", getRootElement(), function(x, y, z, r, int, dim, creationStage, inDeath)
  setTimer(function()
    loadingEnded = false
    seelexports.sGui:showLoadingScreen(7000)
    isCharacterSelected = true
    setTimer(fadeOutLoginMusic, 7000, 1)
    setTimer(function()
      seelexports.sDamage:startRenderingDamages()
      seelexports.sWeather:resetWeather()
      seelexports.sWater:setWaterDimension(0)
      seelexports.sDashboard:loadLateSettings()
      seelexports.sDashboard:resetFogAndFarClip()
      seelexports.sVehicles:canShowVehicleLoader()
      seelexports.sChat:clearChat()
    end, 1250, 1)
    if creationStage <= 6 then
      if creationStage == 4 or creationStage == 5 then
        creationStage = 3
      end
      setTimer(setupCharCreationStage, 5000, 1, creationStage)
    end
    setTimer(selectCharacter, 250, 1, x, y, z, r, int, dim, creationStage <= 6, inDeath)
  end, 5250, 1)
  triggerServerEvent("requestPlayerVehicleList", localPlayer)
end)
local charIntroPrompt = false
addEvent("charIntroPromptClick", false)
addEventHandler("charIntroPromptClick", getRootElement(), function(button, state, absoluteX, absoluteY, el, skip)
  showCursor(false)
  if charIntroPrompt then
    seelexports.sGui:deleteGuiElement(charIntroPrompt)
  end
  charIntroPrompt = nil
  charSelected = true
  for id in pairs(charSetPeds) do
    setPedAnimation(charSetPeds[id], "otb", "wtchrace_win", -1, false, false, false)
  end
  removeEventHandler("onClientKey", getRootElement(), charSetKeyEvent)
  selectedPlayerSkin = characterDatas[currentCharacter].skin
  characterName = characterDatas[currentCharacter].name
  triggerServerEvent("selectCharacter", localPlayer, characterDatas[currentCharacter].characterId, skip)
  characterDatas = {}
end)
function charSetKeyEvent(key, por)
  if por and not charIntroPrompt then
    if key == "enter" or key == "num_enter" then
      if characterDatas[currentCharacter].creationStage < 7 and characterDatas[currentCharacter].canSkipCreation == 1 then
        local pw = 340
        local ph = 120
        showCursor(true)
        charIntroPrompt = seelexports.sGui:createGuiElement("window", screenX / 2 - pw / 2, screenY / 2 - ph / 2, pw, ph)
        seelexports.sGui:setWindowTitle(charIntroPrompt, "16/BebasNeueRegular.otf", "SeelMTA Intro")
        local titleBarHeight = seelexports.sGui:getTitleBarHeight()
        local label = seelexports.sGui:createGuiElement("label", 0, titleBarHeight, pw, ph - titleBarHeight - 30 - 6 - 6, charIntroPrompt)
        seelexports.sGui:setLabelAlignment(label, "center", "center")
        seelexports.sGui:setLabelText(label, "Szeretnéd végigjátszani a sziget jelenetet?")
        seelexports.sGui:setLabelFont(label, "11/Ubuntu-R.ttf")
        local bw = (pw - 18) / 2
        local btn = seelexports.sGui:createGuiElement("button", 6, ph - 30 - 6, bw, 30, charIntroPrompt)
        seelexports.sGui:setGuiBackground(btn, "solid", "sightgreen")
        seelexports.sGui:setGuiHover(btn, "gradient", {
          "sightgreen",
          "sightgreen-second"
        }, false, true)
        seelexports.sGui:setButtonFont(btn, "15/BebasNeueBold.otf")
        seelexports.sGui:setButtonText(btn, "Igen")
        seelexports.sGui:setClickEvent(btn, "charIntroPromptClick")
        seelexports.sGui:setClickArgument(btn, false)
        local btn = seelexports.sGui:createGuiElement("button", pw - bw - 6, ph - 30 - 6, bw, 30, charIntroPrompt)
        seelexports.sGui:setGuiBackground(btn, "solid", "sightred")
        seelexports.sGui:setGuiHover(btn, "gradient", {
          "sightred",
          "sightred-second"
        }, false, true)
        seelexports.sGui:setButtonFont(btn, "15/BebasNeueBold.otf")
        seelexports.sGui:setButtonText(btn, "Nem")
        seelexports.sGui:setClickEvent(btn, "charIntroPromptClick")
        seelexports.sGui:setClickArgument(btn, true)
      else
        charSelected = true
        for id in pairs(charSetPeds) do
          setPedAnimation(charSetPeds[id], "otb", "wtchrace_win", -1, false, false, false)
        end
        removeEventHandler("onClientKey", getRootElement(), charSetKeyEvent)
        selectedPlayerSkin = characterDatas[currentCharacter].skin
        characterName = characterDatas[currentCharacter].name
        triggerServerEvent("selectCharacter", localPlayer, characterDatas[currentCharacter].characterId)
        characterDatas = {}
      end
    elseif 1 < #characterDatas then
      if key == "arrow_r" then
        currentCharacter = currentCharacter + 1
        if currentCharacter > #characterDatas then
          currentCharacter = 1
        end
      elseif key == "arrow_l" then
        currentCharacter = currentCharacter - 1
        if currentCharacter < 1 then
          currentCharacter = #characterDatas
        end
      end
      createCharacterDatas()
    end
  end
end
function getPositionOffset(x, y, z, rx, ry, rz, offX, offY, offZ)
  rx, ry, rz = math.rad(rx), math.rad(ry), math.rad(rz)
  local m = {}
  m[1] = {}
  m[1][1] = math.cos(rz) * math.cos(ry) - math.sin(rz) * math.sin(rx) * math.sin(ry)
  m[1][2] = math.cos(ry) * math.sin(rz) + math.cos(rz) * math.sin(rx) * math.sin(ry)
  m[1][3] = -math.cos(rx) * math.sin(ry)
  m[1][4] = 1
  m[2] = {}
  m[2][1] = -math.cos(rx) * math.sin(rz)
  m[2][2] = math.cos(rz) * math.cos(rx)
  m[2][3] = math.sin(rx)
  m[2][4] = 1
  m[3] = {}
  m[3][1] = math.cos(rz) * math.sin(ry) + math.cos(ry) * math.sin(rz) * math.sin(rx)
  m[3][2] = math.sin(rz) * math.sin(ry) - math.cos(rz) * math.cos(ry) * math.sin(rx)
  m[3][3] = math.cos(rx) * math.cos(ry)
  m[3][4] = 1
  m[4] = {}
  m[4][1], m[4][2], m[4][3] = x, y, z
  m[4][4] = 1
  local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]
  local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
  local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
  return x, y, z
end
local cameraInterpolation = {}
function renderCameraInterpolation()
  local now = getTickCount()
  local progress = math.max(0, (now - cameraInterpolation[3]) / 4000)
  if 0 < progress and not loadingEnded then
    loadingEnded = true
    showChat(true)
    seelexports.sHud:setHudEnabled(true, 4000)
  end
  local x, y, z = interpolateBetween(cameraInterpolation[1][1], cameraInterpolation[1][2], cameraInterpolation[1][3], cameraInterpolation[2][1], cameraInterpolation[2][2], cameraInterpolation[2][3], progress, "OutQuad")
  local x2, y2, z2 = interpolateBetween(cameraInterpolation[1][4], cameraInterpolation[1][5], cameraInterpolation[1][6], cameraInterpolation[2][4], cameraInterpolation[2][5], cameraInterpolation[2][6], progress, "OutQuad")
  setCameraMatrix(x, y, z, x2, y2, z2)
  local a1, a2 = getPedAnimation(localPlayer)
  if a1 ~= "otb" and a2 ~= "wtchrace_win" then
    setElementFrozen(localPlayer, true)
    setPedAnimation(localPlayer, "otb", "wtchrace_win", -1, false, false, false)
  end
  local px, py, pz, rz = unpack(cameraInterpolation[4])
  setElementRotation(localPlayer, 0, 0, rz, "default", true)
  if 1 <= progress then
    local mul = 1280 / screenX
    local screenSource = dxCreateScreenSource(screenX * mul, screenY * mul)
    local rt = dxCreateRenderTarget(256, 256)
    if isElement(screenSource) and isElement(rt) and getElementHealth(localPlayer) > 20 then
      dxUpdateScreenSource(screenSource)
      local x, y, z = getPedBonePosition(localPlayer, 8)
      local x, y = getScreenFromWorldPosition(x, y, z)
      if x then
        dxSetRenderTarget(rt)
        dxDrawImageSection(0, 0, 256, 256, x * mul - 128, y * mul - 128, 256, 256, screenSource)
        dxSetRenderTarget()
        local pixels = dxGetTexturePixels(rt)
        if pixels then
          pixels = dxConvertPixels(pixels, "jpeg", 80)
          triggerLatentServerEvent("gotLoginPicture", localPlayer, pixels)
        end
        pixels = nil
        collectgarbage("collect")
      end
    end
    if isElement(screenSource) then
      destroyElement(screenSource)
    end
    screenSource = nil
    if isElement(rt) then
      destroyElement(rt)
    end
    rt = nil
    removeEventHandler("onClientRender", getRootElement(), renderCameraInterpolation)
    setCameraTarget(localPlayer)
    setPedAnimation(localPlayer)
    setElementFrozen(localPlayer, false)
    setElementPosition(localPlayer, px, py, pz)
  end
end
function selectCharacter(px, py, pz, rz, int, dim, creation, inDeath)
  setTimer(deleteCharacterSelect, 500, 1)
  removeEventHandler("onClientPreRender", getRootElement(), preRenderCharSet)
  setTimer(function()
    if getElementData(localPlayer, "acc.adminLevel") >= 1 then
      exports.sDiscord:initTwoFactor()
    end
    engineRestreamWorld(true)
  end, 7000, 1)
  if not creation and not inDeath then
    setElementInterior(localPlayer, int)
    setElementDimension(localPlayer, dim)
    setElementPosition(localPlayer, px, py, pz)
    setElementRotation(localPlayer, 0, 0, rz)
    setElementFrozen(localPlayer, true)
    setPedAnimation(localPlayer, "otb", "wtchrace_win", -1, false, false, false)
    local x, y, z = getPositionOffset(px, py, pz, 0, 0, rz, 1, 2, 1.15)
    local x2, y2, z2 = getPositionOffset(px, py, pz, 0, 0, rz, 0, 0, 0.25)
    cameraInterpolation[2] = {
      x,
      y,
      z,
      x2,
      y2,
      z2
    }
    local x, y, z = getPositionOffset(px, py, pz, 0, 0, rz, 10, 10, 3.5)
    local x2, y2, z2 = getPositionOffset(px, py, pz, 0, 0, rz, 0, 0, 0.25)
    cameraInterpolation[1] = {
      x,
      y,
      z,
      x2,
      y2,
      z2
    }
    cameraInterpolation[3] = getTickCount() + 5000
    cameraInterpolation[4] = {
      px,
      py,
      pz,
      rz
    }
    addEventHandler("onClientRender", getRootElement(), renderCameraInterpolation)
  end
end
function deleteCharacterSelect()
  if characterSelectGui then
    seelexports.sGui:deleteGuiElement(characterSelectGui)
    characterSelectGui = false
  end
  if characterDatasGui then
    seelexports.sGui:deleteGuiElement(characterDatasGui)
    characterDatasGui = false
  end
  for id in pairs(charSetPeds) do
    if isElement(charSetPeds[id]) then
      destroyElement(charSetPeds[id])
    end
    charSetPeds[id] = nil
  end
  if isElement(charSetObj) then
    destroyElement(charSetObj)
  end
  charSelected = false
  charSetObj = false
  charSetPed = false
end
function preRenderCharSet()
  if charSetPeds then
    setFarClipDistance(500)
    setFogDistance(500)
    setElementInterior(charSetObj, getElementInterior(localPlayer))
    for id in pairs(charSetPeds) do
      setElementInterior(charSetPeds[id], getElementInterior(localPlayer))
      setElementDimension(charSetPeds[id], getElementDimension(localPlayer))
    end
    dxDrawLine3D(0, -2, 0, 0, -4, 20, tocolor(13.65, 15.524999999999999, 20.615000000000002), 1500)
  end
end
function createCharacterDatas()
  if characterDatasGui then
    seelexports.sGui:deleteGuiElement(characterDatasGui)
  end
  characterDatasGui = seelexports.sGui:createGuiElement("null", 0, 0, screenX, screenY)
  local data = characterDatas[currentCharacter]
  for id in pairs(charSetPeds) do
    if data.characterId == id then
      setElementAlpha(charSetPeds[id], 255)
    else
      setElementAlpha(charSetPeds[id], 0)
    end
  end
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, screenY / 2 - screenY / 3 / 2, 256, 48, characterDatasGui)
  seelexports.sGui:setLabelText(label, utf8.gsub(data.name, "_", " "))
  seelexports.sGui:setLabelFont(label, "30/BebasNeueRegular.otf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  seelexports.sGui:setLabelText(label, "AccountID: " .. seelexports.sGui:getColorCodeHex(mainColor) .. data.accountId)
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  seelexports.sGui:setLabelText(label, "KarakterID: " .. seelexports.sGui:getColorCodeHex(mainColor) .. data.characterId)
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  seelexports.sGui:setLabelText(label, "Játszott percek: " .. seelexports.sGui:getColorCodeHex(mainColor) .. seelexports.sGui:thousandsStepper(data.playedMinutes))
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  seelexports.sGui:setLabelText(label, "Szint: " .. seelexports.sGui:getColorCodeHex(mainColor) .. "Lvl " .. seelexports.sCore:getLevel(data.playedMinutes))
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  if 0 > data.money then
    seelexports.sGui:setLabelText(label, "Készpénz: " .. seelexports.sGui:getColorCodeHex("sightred") .. seelexports.sGui:thousandsStepper(data.money) .. " $")
  else
    seelexports.sGui:setLabelText(label, "Készpénz: " .. seelexports.sGui:getColorCodeHex(mainColor) .. seelexports.sGui:thousandsStepper(data.money) .. " $")
  end
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 + 32, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getLabelFontHeight(label), 256, 48, characterDatasGui)
  if 0 > data.bankMoney then
    seelexports.sGui:setLabelText(label, "Bankszámla egyenleg: " .. seelexports.sGui:getColorCodeHex("sightred") .. seelexports.sGui:thousandsStepper(data.bankMoney) .. " $")
  else
    seelexports.sGui:setLabelText(label, "Bankszámla egyenleg: " .. seelexports.sGui:getColorCodeHex(mainColor) .. seelexports.sGui:thousandsStepper(data.bankMoney) .. " $")
  end
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelAlignment(label, "left", "top")
  if 1 < #characterDatas then
    local label = seelexports.sGui:createGuiElement("label", 0, screenY - 128 - seelexports.sGui:getFontHeight("12/Ubuntu-L.ttf") - seelexports.sGui:getFontHeight("15/Ubuntu-L.ttf"), screenX, 128, characterDatasGui)
    seelexports.sGui:setLabelText(label, currentCharacter .. "/" .. #characterDatas)
    seelexports.sGui:setLabelFont(label, "15/Ubuntu-L.ttf")
  end
end
function createCharacterSelect()
  setFarClipDistance(550)
  setFogDistance(500)
  local x, y, z
  for id in pairs(charSetPeds) do
    x, y, z = getElementPosition(charSetPeds[id])
  end
  local x1 = getWorldFromScreenPosition(screenX / 2 - screenX / 5 / 2, screenY / 2, 4)
  local x2 = getWorldFromScreenPosition(screenX / 2, screenY / 2, 4)
  setCameraMatrix(x + (x2 - x1), y + 4, z + 0.5, x + (x2 - x1), y, z)
  addEventHandler("onClientPreRender", getRootElement(), preRenderCharSet)
  seelexports.sWeather:setForceTime(12, 0, 0, 1)
  characterSelectGui = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY)
  seelexports.sGui:setImageDDS(characterSelectGui, "files/vignette.dds")
  for id in pairs(charSetPeds) do
    x, y, z = getPedBonePosition(charSetPeds[id], 8)
  end
  local x, y = getScreenFromWorldPosition(x, y, z + 0.15)
  local logo
  if x and y then
    local logo = seelexports.sGui:createGuiElement("logo", screenX / 2 - screenX / 5 / 2, y + 64, 128, 128, characterSelectGui)
  end
  local div = seelexports.sGui:createGuiElement("rectangle", screenX / 2 - 1, screenY / 2 - screenY / 3 / 2, 2, screenY / 3, characterSelectGui)
  seelexports.sGui:setGuiBackground(div, "solid", "sightmidgrey")
  createCharacterDatas()
  local h = seelexports.sGui:getFontHeight("label:normal")
  local label = seelexports.sGui:createGuiElement("label", 0, screenY - 48 - h * 1.5 + h, screenX, h, characterSelectGui)
  if 1 < #characterDatas then
    seelexports.sGui:setLabelText(label, "A karakterek között a NYILAKKAL navigálhatsz, kiválasztásához nyomj ENTERT.")
  else
    seelexports.sGui:setLabelText(label, "A karakter kiválasztásához nyomj ENTERT.")
  end
end
addEvent("forgotPassword", false)
addEventHandler("forgotPassword", getRootElement(), function()
  setClipboard("https://discord.gg/G85vZMajH3")
  exports.sGui:showInfobox("i", "Elfelejtett adatok esetén discordon tudsz segitséget kérni (Link másolva)")
end)
addEvent("openRulesPage", false)
addEventHandler("openRulesPage", getRootElement(), function()
  setClipboard("https://discord.gg/G85vZMajH3")
  exports.sGui:showInfobox("i", "Szabályzatunk discord szerveren találhato meg! (Link másolva)")
end)
function createLoginPanel(afterRegistration)
  seelexports.sWeather:setForceTime(12, 0, 0, 1)
  showChat(false)
  seelexports.sHud:setHudEnabled(false, 100)
  showCursor(true)
  loginPanelGui = seelexports.sGui:createGuiElement("rectangle", 0, 0, screenX, screenY)
  seelexports.sGui:setGuiBackground(loginPanelGui, "solid", "sightgrey1")
  local vign = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY, loginPanelGui)
  seelexports.sGui:setImageDDS(vign, "files/vignette.dds")
  local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, math.floor(screenY * 0.25), 220, 220, loginPanelGui)
  seelexports.sGui:setLogoAnimated(logo, true)
  if isTimer(loginLogoTimer) then
    killTimer(loginLogoTimer)
  end
  seelexports.sGui:playLogoAnimation(logo, "in", 1)
  loginLogoTimer = setTimer(loginLogoSequence, 1000, 1, logo, true)
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") / 2, screenX, 48, loginPanelGui)
  seelexports.sGui:setLabelText(label, "S E E L M T A")
  seelexports.sGui:setLabelFont(label, "27/Ubuntu-L.ttf")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), screenX, 24, loginPanelGui)
  seelexports.sGui:setLabelText(label, "w w w . s e e l - g a m e . c o m")
  seelexports.sGui:setLabelFont(label, "11/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, mainColor)
  loginUsernameInput = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 10 + 16, 300, false, loginPanelGui)
  seelexports.sGui:setInputPlaceholder(loginUsernameInput, "Felhasználónév")
  seelexports.sGui:setInputIcon(loginUsernameInput, "user")
  seelexports.sGui:setInputMaxLength(loginUsernameInput, 24)
  loginPasswordInput = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, false, loginPanelGui)
  seelexports.sGui:setInputPlaceholder(loginPasswordInput, "Jelszó")
  seelexports.sGui:setInputIcon(loginPasswordInput, "unlock-alt")
  seelexports.sGui:setInputPassword(loginPasswordInput, true)
  loginRememberCheckbox = seelexports.sGui:createGuiElement("checkbox", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 10, 300, "normal", loginPanelGui)
  seelexports.sGui:setCheckboxText(loginRememberCheckbox, "Jegyezzen meg")
  seelexports.sGui:setCheckboxColor(loginRememberCheckbox, "sightmidgrey", "sightgrey2", mainColor, "sightmidgrey")
  loginButton = seelexports.sGui:createGuiElement("button", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 10, 300, "large", loginPanelGui)
  seelexports.sGui:setButtonText(loginButton, "Bejelentkezés")
  seelexports.sGui:setGuiFontScheme(loginButton, "large")
  seelexports.sGui:setGuiBackground(loginButton, "solid", mainColor)
  seelexports.sGui:setGuiHover(loginButton, "gradient", {mainColor, mainSecColor}, false, true)
  seelexports.sGui:setClickEvent(loginButton, "loginButtonClick", true)
  if not afterRegistration then
    loadLoginFiles()
  else
    saveLoginFiles()
    seelexports.sGui:setInputValue(loginUsernameInput, afterRegistration)
  end
  if not afterRegistration then
    local y = seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 10
    local width = seelexports.sGui:getTextWidthFont("Elfelejtett adatok | Regisztráció", "label:normal")
    local w2 = seelexports.sGui:getTextWidthFont("Elfelejtett adatok", "label:normal")
    local w3 = seelexports.sGui:getTextWidthFont(" | ", "label:normal")
    local w4 = seelexports.sGui:getTextWidthFont("Regisztráció", "label:normal")
    local label = seelexports.sGui:createGuiElement("label", screenX / 2 - width / 2, y, w2, 32, loginPanelGui)
    seelexports.sGui:setLabelText(label, "Elfelejtett adatok")
    seelexports.sGui:setLabelColor(label, mainColor)
    seelexports.sGui:setLabelAlignment(label, "left")
    seelexports.sGui:setGuiHoverable(label, true)
    seelexports.sGui:guiSetTooltip(label, "Kattints ide, ha elfelejtetted a jelszavadat!")
    seelexports.sGui:setClickEvent(label, "forgotPassword")
    local label = seelexports.sGui:createGuiElement("label", seelexports.sGui:getGuiPosition("last", "x") + w2, y, 0, 32, loginPanelGui)
    seelexports.sGui:setLabelText(label, " | ")
    seelexports.sGui:setLabelColor(label, mainColor)
    seelexports.sGui:setLabelAlignment(label, "left")
    local label = seelexports.sGui:createGuiElement("label", seelexports.sGui:getGuiPosition("last", "x") + w3, y, w4, 32, loginPanelGui)
    seelexports.sGui:setLabelText(label, "Regisztráció")
    seelexports.sGui:setLabelColor(label, mainColor)
    seelexports.sGui:setLabelAlignment(label, "left")
    seelexports.sGui:setGuiHoverable(label, true)
    seelexports.sGui:setClickEvent(label, "tryRegistration")
  end
  local h = seelexports.sGui:getFontHeight("label:normal")
  local width = seelexports.sGui:getTextWidthFont("Serialod: 00000000000000000000000000000000", "label:normal")
  serialLabel = seelexports.sGui:createGuiElement("label", screenX / 2 - width / 2 - 8, screenY - 48 - h * 1.5 - h, width + 16, h, loginPanelGui)
  seelexports.sGui:setLabelText(serialLabel, "betöltés...")
  seelexports.sGui:setLabelColor(serialLabel, "sightmidgrey")
  seelexports.sGui:setGuiHoverable(serialLabel, true)
  seelexports.sGui:guiSetTooltip(serialLabel, "A serialod vágólapra másolásához kattints ide.", false, "up")
  seelexports.sGui:setClickEvent(serialLabel, "copySerialToClipboard")
  local width = seelexports.sGui:getTextWidthFont("SG Serialod: 00000000000000000000000000000000", "label:normal")
  local y = screenY - 48 - h * 1.5 + h
  local width = seelexports.sGui:getTextWidthFont("Mielőtt bejelentkeznél, kötelességed elolvasni a szabályzatunkat, majd azt betartani a játék során.", "label:normal")
  local w2 = seelexports.sGui:getTextWidthFont("Mielőtt bejelentkeznél, kötelességed elolvasni a ", "label:normal")
  local w3 = seelexports.sGui:getTextWidthFont("szabályzatunkat", "label:normal")
  local w4 = seelexports.sGui:getTextWidthFont(", majd azt betartani a játék során.", "label:normal")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 - width / 2, y, w2, h, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Mielőtt bejelentkeznél, kötelességed elolvasni a ")
  seelexports.sGui:setLabelAlignment(label, "left")
  local label = seelexports.sGui:createGuiElement("label", seelexports.sGui:getGuiPosition("last", "x") + w2, y, w3, h, loginPanelGui)
  seelexports.sGui:setLabelText(label, "szabályzatunkat")
  seelexports.sGui:setLabelColor(label, mainColor)
  seelexports.sGui:setLabelAlignment(label, "left")
  seelexports.sGui:setGuiHoverable(label, true)
  seelexports.sGui:guiSetTooltip(label, "A szabályzat megtekintéséhez kattints ide.", false, "up")
  seelexports.sGui:setClickEvent(label, "openRulesPage")
  local label = seelexports.sGui:createGuiElement("label", seelexports.sGui:getGuiPosition("last", "x") + w3, y, w4, h, loginPanelGui)
  seelexports.sGui:setLabelText(label, ", majd azt betartani a játék során.")
  seelexports.sGui:setLabelAlignment(label, "left")
  local label = seelexports.sGui:createGuiElement("label", 0, screenY - 48 - h * 1.5 + h * 2, screenX, h, loginPanelGui)
  seelexports.sGui:setLabelText(label, "A szabályzat nem ismerete nem mentesít a büntetések alól.")
end
function createBanPanel(banData)
  loginPanelGui = seelexports.sGui:createGuiElement("rectangle", 0, 0, screenX, screenY)
  seelexports.sGui:setGuiBackground(loginPanelGui, "solid", "sightgrey1")
  local vign = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY, loginPanelGui)
  seelexports.sGui:setImageDDS(vign, "files/vignette.dds")
  if isTimer(loginLogoTimer) then
    killTimer(loginLogoTimer)
  end
  if screenY >= 850 then
    local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, math.floor(screenY * 0.1), 175, 175, loginPanelGui)
    seelexports.sGui:setLogoAnimated(logo, true)
    setTimer(loginLogoSequence, 500, 1, logo)
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") / 2, screenX, 48, loginPanelGui)
    seelexports.sGui:setLabelText(label, "S E E L M T A")
    seelexports.sGui:setLabelFont(label, "27/Ubuntu-L.ttf")
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), screenX, 24, loginPanelGui)
    seelexports.sGui:setLabelText(label, "w w w . s e e l - g a m e . c o m")
    seelexports.sGui:setLabelFont(label, "11/Ubuntu-L.ttf")
    seelexports.sGui:setLabelColor(label, mainColor)
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 32, screenX, 96, loginPanelGui)
    seelexports.sGui:setLabelText(label, "SAJNÁLJUK#ffffff, TE " .. seelexports.sGui:getColorCodeHex("sightred") .. " KI LETTÉL TILTVA #ffffffA SZERVERRŐL!")
    seelexports.sGui:setLabelFont(label, "35/BebasNeueLight.otf")
    local line = seelexports.sGui:createGuiElement("rectangle", screenX / 2 - seelexports.sGui:getLabelTextWidth(label) / 2, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), seelexports.sGui:getLabelTextWidth(label), 2)
    seelexports.sGui:setGuiBackground(line, "solid", "sightmidgrey")
  else
    local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, 92, 120, 120, loginPanelGui)
    seelexports.sGui:setLogoAnimated(logo, true)
    setTimer(loginLogoSequence, 500, 1, logo)
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") / 2, screenX, 96, loginPanelGui)
    seelexports.sGui:setLabelText(label, "SAJNÁLJUK#ffffff, TE " .. seelexports.sGui:getColorCodeHex("sightred") .. " KI LETTÉL TILTVA #ffffffA SZERVERRŐL!")
    seelexports.sGui:setLabelFont(label, "35/BebasNeueLight.otf")
    local line = seelexports.sGui:createGuiElement("rectangle", screenX / 2 - seelexports.sGui:getLabelTextWidth(label) / 2, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), seelexports.sGui:getLabelTextWidth(label), 2)
    seelexports.sGui:setGuiBackground(line, "solid", "sightmidgrey")
  end
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 22, screenX, 16, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Account ID:")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, "sightmidgrey")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 8, screenX, 48, loginPanelGui)
  seelexports.sGui:setLabelText(label, banData.playerAccountId)
  seelexports.sGui:setLabelFont(label, "26/BebasNeueLight.otf")
  seelexports.sGui:setLabelColor(label, "#ffffff")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 22, screenX, 16, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Adminisztrátor:")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, "sightmidgrey")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 8, screenX, 48, loginPanelGui)
  seelexports.sGui:setLabelText(label, banData.adminName)
  seelexports.sGui:setLabelFont(label, "26/BebasNeueLight.otf")
  seelexports.sGui:setLabelColor(label, "#ffffff")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 22, screenX, 16, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Indoklás:")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, "sightmidgrey")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 8, screenX, 48, loginPanelGui)
  seelexports.sGui:setLabelText(label, banData.banReason)
  seelexports.sGui:setLabelFont(label, "26/BebasNeueLight.otf")
  seelexports.sGui:setLabelColor(label, "#ffffff")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 22, screenX, 16, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Kitiltás ideje:")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, "sightmidgrey")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 8, screenX, 48, loginPanelGui)
  seelexports.sGui:setLabelText(label, seelexports.sGui:formatDate("Y.m.d. h:i:s", "'", banData.banTimestamp))
  seelexports.sGui:setLabelFont(label, "26/BebasNeueLight.otf")
  seelexports.sGui:setLabelColor(label, "#ffffff")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 22, screenX, 16, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Tiltás lejár:")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, "sightmidgrey")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 8, screenX, 48, loginPanelGui)
  if 0 >= banData.expireTimestamp then
    seelexports.sGui:setLabelText(label, "SOHA")
  else
    seelexports.sGui:setLabelText(label, seelexports.sGui:formatDate("Y.m.d. h:i:s", "'", banData.expireTimestamp))
  end
  seelexports.sGui:setLabelFont(label, "26/BebasNeueLight.otf")
  seelexports.sGui:setLabelColor(label, "#ffffff")
  local label = seelexports.sGui:createGuiElement("label", 0, screenY - 106, screenX, 106, loginPanelGui)
  seelexports.sGui:setLabelText(label, "Serialod: " .. banData.serial .. "\n#ffffffUnban kérelmet a discordunkon tudsz írni, az adott adminisztrátornak címezve.\n" .. seelexports.sGui:getColorCodeHex(mainColor) .. "discord.gg/SeelMTA")
  seelexports.sGui:setLabelColor(label, "#ffffff")
end
function deleteLoginPanel()
  seelexports.sGui:deleteGuiElement(loginPanelGui)
  loginPanelGui = false
  loginButton = false
  loginUsernameInput = false
  loginPasswordInput = false
  loginRememberCheckbox = false
end
local serial = false
local serial2 = false
function saveLoginFiles(username, password)
  if fileExists("@seeloginremember.seel") then
    fileDelete("@seeloginremember.seel")
  end
  if username and password then
    local file = fileCreate("@seeloginremember.seel")
    if file then
      fileWrite(file, username .. "\n" .. password)
      fileClose(file)
    end
  end
end
function loadLoginFiles()
  if fileExists("@seeloginremember.seel") then
    local file = fileOpen("@seeloginremember.seel")
    if file then
      local data = fileRead(file, fileGetSize(file))
      data = split(data, "\n")
      seelexports.sGui:setInputValue(loginUsernameInput, data[1] or "")
      seelexports.sGui:setInputValue(loginPasswordInput, data[2] or "")
      seelexports.sGui:setCheckboxChecked(loginRememberCheckbox, true)
      fileClose(file)
    end
  end
end
addEvent("loginResponse", true)
addEventHandler("loginResponse", getRootElement(), function(success, characters)
  if success then
    showCursor(false)
    if 0 < #characters then
      setCameraMatrix(0, 0, 500, 1, 1, 500)
      setTimer(deleteLoginPanel, 500, 1)
      local time = math.random(2500, 5000)
      charSetObj = createObject(3095, 0, 0, 10)
      setElementAlpha(charSetObj, 0)
      setElementInterior(charSetObj, getElementInterior(localPlayer))
      setElementDimension(charSetObj, -1)
      for i = 1, #characters do
        local id = characters[i].characterId
        charSetPeds[id] = createPed(seelexports.sGroups:getGroupSkinId(characters[i].permGroupSkin) or characters[i].skin, 0, 0, 11)
        setElementInterior(charSetPeds[id], getElementInterior(localPlayer))
        setElementDimension(charSetPeds[id], getElementDimension(localPlayer))
      end
      seelexports.sClothesshop:doLoginClothesPreview(charSetPeds)
      for id in pairs(charSetPeds) do
        for id2 in pairs(charSetPeds) do
          if id ~= id2 then
            setElementCollidableWith(charSetPeds[id], charSetPeds[id2], false)
          end
        end
      end
      for id in pairs(charSetPeds) do
        local x, y, z = getElementPosition(charSetPeds[id])
        setCameraMatrix(x, y + 4, z + 0.5, x, y, z)
      end
      characterDatas = characters
      currentCharacter = 1
      setTimer(createCharacterSelect, time * 0.75 - 250, 1)
      setTimer(nextIdleAnimation, time + math.random(500, 1000), 1)
      setTimer(function()
        addEventHandler("onClientKey", getRootElement(), charSetKeyEvent)
      end, time + 250, 1)
      seelexports.sGui:showLoadingScreen(time)
    else
      setTimer(deleteLoginPanel, 500, 1)
      local time = math.random(4000, 7000)
      seelexports.sGui:showLoadingScreen(time)
      setTimer(createCharacterWardrobe, 1000, 1, time - 1000)
      setTimer(fadeOutLoginMusic, time - 1000, 1)
    end
  else
    seelexports.sGui:setClickEvent(loginButton, "loginButtonClick", true)
  end
end)
addEvent("loginButtonClick", true)
addEventHandler("loginButtonClick", getRootElement(), function()
  if not characterSelectGui then
    local username = seelexports.sGui:getInputValue(loginUsernameInput) or ""
    local password = seelexports.sGui:getInputValue(loginPasswordInput) or ""
    if utf8.len(username) > 0 and utf8.len(password) > 0 then
      seelexports.sGui:setClickEvent(loginButton, false)
      if seelexports.sGui:isCheckboxChecked(loginRememberCheckbox) then
        local username = seelexports.sGui:getInputValue(loginUsernameInput) or ""
        local password = seelexports.sGui:getInputValue(loginPasswordInput) or ""
        saveLoginFiles(username, password)
      else
        saveLoginFiles()
      end
      triggerServerEvent("tryLogin", localPlayer, username, password)
    else
      seelexports.sGui:showInfobox("e", "Add meg a felhasználóneved és jelszavad!")
    end
  end
end)
addEvent("copySerialToClipboard", true)
addEventHandler("copySerialToClipboard", getRootElement(), function()
  local playerSerial = getPlayerSerial(localPlayer)
  if playerSerial then
    seelexports.sGui:showInfobox("i", "A serialod vágólapra másolása megtörtént.")
    setClipboard(playerSerial)
  end
end)
local registerProgress = false
addEvent("tryRegistration", true)
addEventHandler("tryRegistration", getRootElement(), function()
  if not registerProgress then
    registerProgress = true
    triggerServerEvent("tryRegistration", localPlayer)
  end
end)
local rulesPanelGui = false
function createRulesPanel()
  if rulesPanelGui then
    seelexports.sGui:deleteGuiElement(rulesPanelGui)
  end
  rulesPanelGui = nil
  rulesPanelGui = seelexports.sGui:createGuiElement("rectangle", 0, 0, screenX, screenY)
  seelexports.sGui:setGuiBackground(rulesPanelGui, "solid", "sightgrey1")
  local vign = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY, rulesPanelGui)
  seelexports.sGui:setImageDDS(vign, "files/vignette.dds")
  local y = screenY * 0.1
  local m = screenX * 0.1
  local label = seelexports.sGui:createGuiElement("label", 0, y, screenX, 64, rulesPanelGui)
  seelexports.sGui:setLabelAlignment(label, "center", "center")
  seelexports.sGui:setLabelText(label, "Üdvözlünk a SeelMTA-n!")
  seelexports.sGui:setLabelFont(label, "25/BebasNeueBold.otf")
  seelexports.sGui:setLabelColor(label, mainColor)
  local label = seelexports.sGui:createGuiElement("label", m, y + 64, screenX - m * 2, 220, rulesPanelGui)
  seelexports.sGui:setLabelAlignment(label, "center", "center")
  seelexports.sGui:setLabelText(label, "Amennyiben új játékos vagy, kapsz egy kis bevezet\195\181t a játékból.\n\nAz alap koncepció, hogy szinte bármit megtehetsz. Ez lehet akár a második életed is. Egyszerű munkásból lehetsz a város egyik legnagyobb maffiózója, netán egy banda vezére, egy sikeres üzletember, avagy a rend éber őreinek legnagyobb alakja. Vigyázz, hamar nincstelen koldussá is válhatsz, ha nem figyelsz oda! A lehet\195\181ség csak rajtad áll, kérdés, hogy élni tudsz-e vele. Felhívjuk figyelmedet arra is, hogy megfelel\195\181 hozzáállás és komolyság nélkül ez nem fog sikerülni.\n\nJó szórakozást és kellemes időtöltést kíván a SeelMTA csapata!")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-R.ttf")
  seelexports.sGui:setLabelWordBreak(label, true)
  local label = seelexports.sGui:createGuiElement("label", m, y + 64 + 220, screenX - m * 2, 220, rulesPanelGui)
  seelexports.sGui:setLabelAlignment(label, "center", "center")
  seelexports.sGui:setLabelText(label, "Ahhoz, hogy továbblépj el kell fogadnod a szabályzatot, valamint az ahhoz tartozó feltételeket.\n\nA szabályok nem ismerete nem mentesít a büntetés alól!\n\nRegisztráció előtt ki kell töltened egy tesztet, ahol minimum 90%-os teljesítményt kell nyújtanod.")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-B.ttf")
  seelexports.sGui:setLabelWordBreak(label, true)
  y = y + 64 + 440
  local button = seelexports.sGui:createGuiElement("button", screenX / 2 - 200, y, 400, 30, rulesPanelGui)
  seelexports.sGui:setButtonText(button, " Szabályzat megnyitása")
  seelexports.sGui:setButtonFont(button, "15/BebasNeueBold.otf")
  seelexports.sGui:setGuiBackground(button, "solid", "sightblue")
  seelexports.sGui:setGuiHover(button, "gradient", {
    "sightblue",
    "sightblue-second"
  }, false, true)
  seelexports.sGui:setClickEvent(button, "openRulesPage")
  seelexports.sGui:setButtonIcon(button, seelexports.sGui:getFaIconFilename("external-link", 30, "solid"))
  y = y + 30 + 8
  local button = seelexports.sGui:createGuiElement("button", screenX / 2 - 200, y, 400, 30, rulesPanelGui)
  seelexports.sGui:setButtonText(button, "Elolvastam és elfogadom a szabályzatot")
  seelexports.sGui:setButtonFont(button, "15/BebasNeueBold.otf")
  seelexports.sGui:setGuiBackground(button, "solid", "sightgreen")
  seelexports.sGui:setGuiHover(button, "gradient", {
    "sightgreen",
    "sightgreen-second"
  }, false, true)
  seelexports.sGui:setClickEvent(button, "continueRegister")
end
addEvent("registrationResponse", true)
addEventHandler("registrationResponse", getRootElement(), function(canRegister)
  if canRegister then
    deleteLoginPanel()
    createRulesPanel()
    fadeOutLoginMusic()
  else
    registerProgress = false
  end
end)
addEvent("continueRegister", true)
addEventHandler("continueRegister", getRootElement(), function()
  if rulesPanelGui then
    seelexports.sGui:deleteGuiElement(rulesPanelGui)
  end
  rulesPanelGui = nil
  createQuizPanel()
end)
local afkWindow = false
local afkLbl = false
function showAntiAfk(mins)
  if not afkWindow then
    local titleBarHeight = seelexports.sGui:getTitleBarHeight()
    afkWindow = seelexports.sGui:createGuiElement("window", screenX / 2 - 150, screenY / 2 - (titleBarHeight + 128) / 2, 300, titleBarHeight + 128)
    seelexports.sGui:setWindowTitle(afkWindow, "16/BebasNeueRegular.otf", "AFK")
    afkLbl = seelexports.sGui:createGuiElement("label", 0, titleBarHeight, 300, 128, afkWindow)
  end
  seelexports.sGui:setLabelText(afkLbl, "Mivel már [color=sightred]" .. mins .. " perce#ffffff afkolsz, ezért a\njátszott perceid számolása szünetel!\n\nEzen idő alatt a [color=sightred]fizetésed#ffffff sem kapod\nmeg, és adminjail [color=sightred]időd#ffffff sem tellik.")
end
function hideAntiAfk()
  if afkWindow then
    seelexports.sGui:deleteGuiElement(afkWindow)
  end
  afkWindow = nil
  afkLbl = nil
end
function shuffleTable(t)
  local rand = math.random
  local iterations = #t
  local j
  for i = iterations, 2, -1 do
    j = rand(i)
    t[i], t[j] = t[j], t[i]
  end
  return t
end
local quizQuestions = {
  {
    "Mit jelent az 'OOC' kifejezés?",
    "Out of Control",
    "Out of Charism",
    "Out of Character",
    3
  },
  {
    "Mit jelent az 'IC' kifejezés?",
    "In Character",
    "In Cartel",
    "In Cover",
    1
  },
  {
    "Hogyan használod az OOC, azaz karakteren kívüli chatet?",
    "'c' betű vagy /c",
    "'m' betű vagy /m",
    "'b' betű vagy /b",
    3
  },
  {
    "Hogyan használod a szerveren található /me RolePlay parancsot?",
    "Csak a '/do' parancsot használom",
    "Cselekvés kifejezéséhez használom",
    "Történés kifejezéséhez használom",
    2
  },
  {
    "Hogyan használod a szerveren található /do RolePlay parancsot?",
    "Csak a '/me' parancsot használom",
    "Cselekvés kifejezéséhez használom",
    "Történés kifejezéséhez használom",
    3
  },
  {
    "Melyik szabálysértést követed el azzal, ha egy idegennek kiolvasod a nevét és azon szólítod meg?",
    "'DM' (deathmatch)",
    "'MG' (metagaming)",
    "'PG' (powergaming)",
    2
  },
  {
    "Szituáció: Odamegy hozzád egy játékos és IC megkérdezi, hogy kell az inventoryt behozni. Milyen szabálysértést követett el?",
    "'DM' (deathmatch)",
    "Helytelen /me használat",
    "IC-OOC keverés",
    3
  },
  {
    "Ha a szerveren 'bug'-ot találsz, kötelességed minden esetbe jelenteni?",
    "Igen",
    "Nem",
    "Csak akkor ha nincs belőle előnyöm",
    1
  },
  {
    "Hogyan jelented, ha egy játékos nem  tartja be a szabályokat?",
    "IC szólok neki",
    "OOC szólok neki",
    "Jelentem adminnak/panaszkönyvet teszek",
    3
  },
  {
    "Szabad ölni a szerveren?",
    "Igen, bármikor",
    "Csak este 10 után",
    "Igen, ha van rá nyomós indokom",
    3
  },
  {
    "Ha találkozol egy  'bug'-ot kihasználó játékossal kötelességed jelenteni?",
    "Igen, minden esetben kell",
    "Nem, nem kötelező",
    "Igen, kivéve ha a barátom",
    1
  },
  {
    "Mi a weboldalunk címe?",
    "seel-game.net",
    "seel-game.eu",
    "seel-game.com",
    3
  },
  {
    "Ha téged megölnek a játékban és te visszamész bosszút állni, akkor melyik szabályt szeged meg?",
    "'DM' (deathmatch)",
    "'PG' (powergaming)",
    "'RK' (revengekill)",
    3
  }
}
local quizProgress = {
  "sightlightgrey"
}
local quizPanelGui = false
local quizCheck1 = false
local quizCheck2 = false
local quizCheck3 = false
local quizProgressBar = false
local quizQuestion = false
local quizNextQuiestion = false
local quizSize = math.max(800, screenX * 0.5)
local quizPadding = (screenX - quizSize) / 2
function createQuizProgress(first)
  if quizProgressBar then
    seelexports.sGui:deleteGuiElement(quizProgressBar)
  end
  quizProgressBar = seelexports.sGui:createGuiElement("null", 0, 0, screenX, screenY)
  local rect = seelexports.sGui:createGuiElement("rectangle", 32, screenY - 32 - 4, screenX - 64, 4, quizProgressBar)
  seelexports.sGui:setGuiBackground(rect, "solid", "sightmidgrey")
  local w = (screenX - 64) / #quizQuestions
  for k = 1, #quizQuestions do
    local color = quizProgress[k]
    if color then
      local glowEnd = false
      if k == 1 then
        local glow = seelexports.sGui:createGuiElement("image", 19, screenY - 32 - 2 - 16, 13, 32, quizProgressBar)
        seelexports.sGui:setImageColor(glow, color)
        seelexports.sGui:setImageDDS(glow, "files/glowside.dds")
      end
      local gGlow = false
      local gRect = false
      if color == "sightlightgrey" then
        glowEnd = seelexports.sGui:createGuiElement("image", 32 + k * w, screenY - 32 - 2 - 16, 13, 32, quizProgressBar)
        seelexports.sGui:setImageColor(glowEnd, color)
        seelexports.sGui:setImageDDS(glowEnd, "files/glowside.dds")
        seelexports.sGui:setImageRotation(glowEnd, 180)
      elseif k == #quizQuestions then
        gGlow = seelexports.sGui:createGuiElement("image", 32 + (k - 1) * w, screenY - 32 - 2 - 16, w, 32, quizProgressBar)
        seelexports.sGui:setImageColor(gGlow, "sightlightgrey")
        seelexports.sGui:setImageDDS(gGlow, "files/glow.dds")
        gRect = seelexports.sGui:createGuiElement("rectangle", 32 + (k - 1) * w, screenY - 32 - 4, w, 4, quizProgressBar)
        seelexports.sGui:setGuiBackground(gRect, "solid", "sightlightgrey")
      end
      local glow = seelexports.sGui:createGuiElement("image", 32 + (k - 1) * w, screenY - 32 - 2 - 16, w, 32, quizProgressBar)
      seelexports.sGui:setImageColor(glow, color)
      seelexports.sGui:setImageDDS(glow, "files/glow.dds")
      local rect = seelexports.sGui:createGuiElement("rectangle", 32 + (k - 1) * w, screenY - 32 - 4, w, 4, quizProgressBar)
      seelexports.sGui:setGuiBackground(rect, "solid", color)
      if not first then
        if color == "sightlightgrey" then
          seelexports.sGui:setGuiPosition(glowEnd, 32 + k * w - w, screenY - 32 - 2 - 16)
          seelexports.sGui:setGuiPositionAnimated(glowEnd, 32 + k * w, screenY - 32 - 2 - 16, 500)
          seelexports.sGui:setGuiPosition(glow, 32 + (k - 1) * w - w, screenY - 32 - 2 - 16)
          seelexports.sGui:setGuiPositionAnimated(glow, 32 + (k - 1) * w, screenY - 32 - 2 - 16, 500)
          seelexports.sGui:setGuiPosition(rect, 32 + (k - 1) * w - w, screenY - 32 - 4)
          seelexports.sGui:setGuiPositionAnimated(rect, 32 + (k - 1) * w, screenY - 32 - 4, 500)
        elseif quizProgress[k + 1] == "sightlightgrey" or k == #quizQuestions then
          seelexports.sGui:setGuiSize(glow, 0, false, 500)
          seelexports.sGui:setGuiSize(rect, 0, false, 500)
          seelexports.sGui:setGuiSizeAnimated(glow, w, false, 500)
          seelexports.sGui:setGuiSizeAnimated(rect, w, false, 500)
        end
        if color ~= "sightlightgrey" and k == #quizQuestions then
          seelexports.sGui:setGuiPositionAnimated(gGlow, 32 + k * w, screenY - 32 - 2 - 16, 500)
          seelexports.sGui:setGuiPositionAnimated(gRect, 32 + k * w, screenY - 32 - 4, 500)
          seelexports.sGui:setGuiSizeAnimated(gGlow, 0, false, 500)
          seelexports.sGui:setGuiSizeAnimated(gRect, 0, false, 500)
        end
      end
    end
  end
end
local quizY = 0
function createQuiestion(panel, id)
  local y = quizY
  local label = seelexports.sGui:createGuiElement("label", quizPadding, y, screenX, 128, panel)
  seelexports.sGui:setLabelAlignment(label, "left", "center")
  seelexports.sGui:setLabelText(label, "REGISZTRÁCIÓ")
  seelexports.sGui:setLabelFont(label, "35/BebasNeueRegular.otf")
  local label = seelexports.sGui:createGuiElement("label", quizPadding + seelexports.sGui:getLabelTextWidth(label), y, screenX, 128, panel)
  seelexports.sGui:setLabelAlignment(label, "left", "center")
  seelexports.sGui:setLabelText(label, " " .. id .. "/" .. #quizQuestions)
  seelexports.sGui:setLabelFont(label, "35/BebasNeueLight.otf")
  y = y + seelexports.sGui:getLabelFontHeight(label)
  local label = seelexports.sGui:createGuiElement("label", quizPadding, y, quizSize, 160, panel)
  seelexports.sGui:setLabelAlignment(label, "left", "center")
  seelexports.sGui:setLabelText(label, quizQuestions[id][1])
  seelexports.sGui:setLabelFont(label, "25/BebasNeueLight.otf")
  y = seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") - 32
  local w = quizSize / 3
  local qc1 = seelexports.sGui:createGuiElement("checkbox", quizPadding, y, w, false, panel)
  seelexports.sGui:setCheckboxText(qc1, quizQuestions[id][2])
  seelexports.sGui:setGuiColorScheme(qc1, quizQuestions[id][5] == 1 and "dark" or "dark-red")
  seelexports.sGui:setCheckboxFont(qc1, "12/Ubuntu-L.ttf")
  if quizQuestions[id][5] ~= 1 then
    seelexports.sGui:setCheckboxIcon(qc1, "times", 0, 0)
  end
  if id ~= #quizProgress then
    seelexports.sGui:setGuiHoverable(qc1)
  else
    seelexports.sGui:setClickEvent(qc1, "quizClick")
    quizCheck1 = qc1
  end
  local qc2 = seelexports.sGui:createGuiElement("checkbox", quizPadding, y, w, false, panel)
  seelexports.sGui:setCheckboxText(qc2, quizQuestions[id][3])
  seelexports.sGui:setGuiColorScheme(qc2, quizQuestions[id][5] == 2 and "dark" or "dark-red")
  seelexports.sGui:setCheckboxFont(qc2, "12/Ubuntu-L.ttf")
  if quizQuestions[id][5] ~= 2 then
    seelexports.sGui:setCheckboxIcon(qc2, "times", 0, 0)
  end
  if id ~= #quizProgress then
    seelexports.sGui:setGuiHoverable(qc2)
  else
    seelexports.sGui:setClickEvent(qc2, "quizClick")
    quizCheck2 = qc2
  end
  local w2 = seelexports.sGui:getCheckboxWidth(qc2)
  seelexports.sGui:setGuiPosition(qc2, quizPadding + w * 1.5 - w2 / 2, y)
  local qc3 = seelexports.sGui:createGuiElement("checkbox", quizPadding, y, w, false, panel)
  seelexports.sGui:setCheckboxText(qc3, quizQuestions[id][4])
  seelexports.sGui:setGuiColorScheme(qc3, quizQuestions[id][5] == 3 and "dark" or "dark-red")
  seelexports.sGui:setCheckboxFont(qc3, "12/Ubuntu-L.ttf")
  if quizQuestions[id][5] ~= 3 then
    seelexports.sGui:setCheckboxIcon(qc3, "times", 0, 0)
  end
  if id ~= #quizProgress then
    seelexports.sGui:setGuiHoverable(qc3)
  else
    seelexports.sGui:setClickEvent(qc3, "quizClick")
    quizCheck3 = qc3
  end
  local w2 = seelexports.sGui:getCheckboxWidth(qc3)
  seelexports.sGui:setGuiPosition(qc3, quizPadding + w * 3 - w2, y)
end
function createQuizEnd()
  local panel = seelexports.sGui:createGuiElement("null", screenX, 0, screenX, screenY)
  local y = quizY
  local good = 0
  for k = 1, #quizProgress do
    if quizProgress[k] == "sightgreen" then
      good = good + 1
    end
  end
  local percent = math.floor(good / #quizQuestions * 100 + 0.5)
  local label = seelexports.sGui:createGuiElement("label", quizPadding, y, quizSize, 128, panel)
  seelexports.sGui:setLabelAlignment(label, "center", "center")
  seelexports.sGui:setLabelFont(label, "35/BebasNeueRegular.otf")
  if 90 <= percent then
    seelexports.sGui:setLabelText(label, "GRATULÁLUNK!")
    seelexports.sGui:setLabelColor(label, "sightgreen")
  else
    seelexports.sGui:setLabelText(label, "SAJNÁLJUK!")
    seelexports.sGui:setLabelColor(label, "sightred")
  end
  y = y + seelexports.sGui:getLabelFontHeight(label)
  local label = seelexports.sGui:createGuiElement("label", quizPadding, y, quizSize, 256, panel)
  seelexports.sGui:setLabelAlignment(label, "center", "center")
  seelexports.sGui:setLabelFont(label, "25/BebasNeueLight.otf")
  if 90 <= percent then
    seelexports.sGui:setLabelText(label, "Sikeresen kitöltötted a tesztet!\nFolytathatod a regisztrációs folyamatot.\n \nEredményed: " .. percent .. "%")
    local nextButton = seelexports.sGui:createGuiElement("button", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, "large", panel)
    seelexports.sGui:setButtonText(nextButton, "Regisztráció")
    seelexports.sGui:setGuiFontScheme(nextButton, "normal")
    seelexports.sGui:setGuiBackground(nextButton, "solid", mainColor)
    seelexports.sGui:setGuiHover(nextButton, "gradient", {mainColor, mainSecColor}, false, true)
    seelexports.sGui:setClickEvent(nextButton, "quizNextStep")
  else
    seelexports.sGui:setLabelText(label, "Elrontottad a tesztet! Próbáld újra!\nMinimum 90%-ot kell teljesítened!\n \nEredményed: " .. percent .. "%")
    local nextButton = seelexports.sGui:createGuiElement("button", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, "large", panel)
    seelexports.sGui:setButtonText(nextButton, "Újrakezdés")
    seelexports.sGui:setGuiFontScheme(nextButton, "normal")
    seelexports.sGui:setGuiColorScheme(nextButton, "red")
    seelexports.sGui:setClickEvent(nextButton, "quizNextStep")
  end
  return panel
end
function createQuizQuestions()
  if quizQuestion then
    seelexports.sGui:deleteGuiElement(quizQuestion)
  end
  if quizNextQuiestion then
    seelexports.sGui:deleteGuiElement(quizNextQuiestion)
  end
  quizNextQuiestion = false
  quizQuestion = seelexports.sGui:createGuiElement("null", 0, 0, screenX, screenY)
  createQuiestion(quizQuestion, #quizProgress)
  if #quizProgress < #quizQuestions then
    quizNextQuiestion = seelexports.sGui:createGuiElement("null", screenX, 0, screenX, screenY)
    createQuiestion(quizNextQuiestion, #quizProgress + 1)
  end
end
function deleteQuizPanel()
  if quizPanelGui then
    seelexports.sGui:deleteGuiElement(quizPanelGui)
  end
  if quizQuestion then
    seelexports.sGui:deleteGuiElement(quizQuestion)
  end
  if quizNextQuiestion then
    seelexports.sGui:deleteGuiElement(quizNextQuiestion)
  end
  if quizProgressBar then
    seelexports.sGui:deleteGuiElement(quizProgressBar)
  end
  quizPanelGui = false
  quizCheck1 = false
  quizCheck2 = false
  quizCheck3 = false
  quizProgressBar = false
  quizQuestion = false
  quizNextQuiestion = false
end
function createQuizPanel()
  quizProgress = {
    "sightlightgrey"
  }
  deleteQuizPanel()
  quizQuestions = shuffleTable(quizQuestions)
  for k = 1, #quizQuestions do
    local goodAnswer = quizQuestions[k][1 + quizQuestions[k][5]]
    local answers = {}
    for i = 2, 4 do
      table.insert(answers, quizQuestions[k][i])
    end
    answers = shuffleTable(answers)
    for i = 1, 3 do
      if answers[i] == goodAnswer then
        quizQuestions[k][5] = i
      end
      quizQuestions[k][1 + i] = answers[i]
    end
  end
  quizPanelGui = seelexports.sGui:createGuiElement("rectangle", 0, 0, screenX, screenY)
  seelexports.sGui:setGuiBackground(quizPanelGui, "solid", "sightgrey1")
  local vign = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY, quizPanelGui)
  seelexports.sGui:setImageDDS(vign, "files/vignette.dds")
  if screenY >= 850 then
    local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, math.floor(screenY * 0.1), 200, 200, quizPanelGui)
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") / 2, screenX, 48, quizPanelGui)
    seelexports.sGui:setLabelText(label, "S E E L M T A")
    seelexports.sGui:setLabelFont(label, "27/Ubuntu-L.ttf")
    local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), screenX, 24, quizPanelGui)
    seelexports.sGui:setLabelText(label, "w w w . s e e l - g a m e . c o m")
    seelexports.sGui:setLabelFont(label, "11/Ubuntu-L.ttf")
    seelexports.sGui:setLabelColor(label, mainColor)
  else
    local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, 92, 120, 120, quizPanelGui)
  end
  quizY = seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 64
  createQuizQuestions()
  createQuizProgress(true)
end
addEvent("initNextQuiz", true)
addEventHandler("initNextQuiz", getRootElement(), createQuizQuestions)
addEvent("quizNextStep", true)
addEventHandler("quizNextStep", getRootElement(), function()
  local good = 0
  for k = 1, #quizProgress do
    if quizProgress[k] == "sightgreen" then
      good = good + 1
    end
  end
  local percent = math.floor(good / #quizQuestions * 100 + 0.5)
  if 90 <= percent then
    deleteQuizPanel()
    createRegisterPanel()
  else
    createQuizPanel()
  end
end)
addEvent("quizClick", true)
addEventHandler("quizClick", getRootElement(), function()
  seelexports.sGui:setGuiHoverable(quizCheck1, false)
  seelexports.sGui:setGuiHoverable(quizCheck2, false)
  seelexports.sGui:setGuiHoverable(quizCheck3, false)
  local success = seelexports.sGui:isCheckboxChecked(quizCheck1) and quizQuestions[#quizProgress][5] == 1 or seelexports.sGui:isCheckboxChecked(quizCheck2) and quizQuestions[#quizProgress][5] == 2 or seelexports.sGui:isCheckboxChecked(quizCheck3) and quizQuestions[#quizProgress][5] == 3
  quizProgress[#quizProgress] = success and "sightgreen" or "sightred"
  if success then
    seelexports.sGui:showInfobox("s", "Helyes válasz!")
  else
    seelexports.sGui:showInfobox("e", "Helytelen válasz!")
  end
  seelexports.sGui:setGuiColorScheme(quizCheck1, quizQuestions[#quizProgress][5] == 1 and "dark-text-green" or "dark-text-red")
  seelexports.sGui:setGuiColorScheme(quizCheck2, quizQuestions[#quizProgress][5] == 2 and "dark-text-green" or "dark-text-red")
  seelexports.sGui:setGuiColorScheme(quizCheck3, quizQuestions[#quizProgress][5] == 3 and "dark-text-green" or "dark-text-red")
  local last = false
  if #quizProgress < #quizQuestions then
    table.insert(quizProgress, "sightlightgrey")
  elseif #quizProgress == #quizQuestions then
    quizNextQuiestion = createQuizEnd()
    last = true
  end
  setTimer(function()
    seelexports.sGui:setGuiPositionAnimated(quizQuestion, -screenX, 0, 2000, false, "InOutQuad")
    seelexports.sGui:setGuiPositionAnimated(quizNextQuiestion, 0, 0, 2000, not last and "initNextQuiz" or false, "InOutQuad")
  end, 1250, 1)
  createQuizProgress()
end)
local registerPanelGui = false
local registerLogoTimer = false
local registerUsername = false
local registerPassword = false
local registerPassword2 = false
local registerEmail = false
local registerEmail2 = false
local registerButton = false
function registerLogoSequence(logo)
  if registerPanelGui then
    seelexports.sGui:playLogoAnimation(logo, "in", 200)
    setTimer(function()
      if registerPanelGui then
        seelexports.sGui:playLogoAnimation(logo, "out", 200)
        registerLogoTimer = setTimer(registerLogoSequence, 1200, 1, logo)
      end
    end, 5000, 1)
  end
end
function deleteRegisterPanel()
  if registerPanelGui then
    seelexports.sGui:deleteGuiElement(registerPanelGui)
  end
  registerPanelGui = false
  registerLogoTimer = false
  registerUsername = false
  registerPassword = false
  registerPassword2 = false
  registerEmail = false
  registerEmail2 = false
  registerButton = false
end
function createRegisterPanel()
  deleteRegisterPanel()
  registerPanelGui = seelexports.sGui:createGuiElement("rectangle", 0, 0, screenX, screenY)
  seelexports.sGui:setGuiBackground(registerPanelGui, "solid", "sightgrey1")
  local vign = seelexports.sGui:createGuiElement("image", 0, 0, screenX, screenY, registerPanelGui)
  seelexports.sGui:setImageDDS(vign, "files/vignette.dds")
  local logo = seelexports.sGui:createGuiElement("logo", screenX / 2, math.floor(screenY * 0.15), 220, 220, registerPanelGui)
  seelexports.sGui:setLogoAnimated(logo, true)
  if isTimer(registerLogoTimer) then
    killTimer(registerLogoTimer)
  end
  registerLogoTimer = setTimer(registerLogoSequence, 500, 1, logo)
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") / 2, screenX, 48, registerPanelGui)
  seelexports.sGui:setLabelText(label, "S E E L M T A")
  seelexports.sGui:setLabelFont(label, "27/Ubuntu-L.ttf")
  local label = seelexports.sGui:createGuiElement("label", 0, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), screenX, 24, registerPanelGui)
  seelexports.sGui:setLabelText(label, "w w w . s e e l - g a m e . c o m")
  seelexports.sGui:setLabelFont(label, "11/Ubuntu-L.ttf")
  seelexports.sGui:setLabelColor(label, mainColor)
  registerUsername = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 10 + 16, 300, false, registerPanelGui)
  seelexports.sGui:setInputPlaceholder(registerUsername, "Felhasználónév")
  seelexports.sGui:setInputIcon(registerUsername, "user")
  seelexports.sGui:guiSetTooltip(registerUsername, "Ezzel lépsz majd be. Nem a karaktered neve! Minimum 4, maximum 24 karakter.\nTartalmazhat: betűk (ékezet nélkül), számok, pont, vessző, aláhúzás.")
  seelexports.sGui:setInputMaxLength(registerUsername, 24)
  registerPassword = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, false, registerPanelGui)
  seelexports.sGui:setInputPlaceholder(registerPassword, "Jelszó")
  seelexports.sGui:setInputIcon(registerPassword, "unlock-alt")
  seelexports.sGui:setInputPassword(registerPassword, true)
  seelexports.sGui:guiSetTooltip(registerPassword, "Minimum 6 karakter. Tartalmaznia kell számot, valamint kis- és nagybetűt is.")
  registerPassword2 = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, false, registerPanelGui)
  seelexports.sGui:setInputPlaceholder(registerPassword2, "Jelszó újra")
  seelexports.sGui:setInputIcon(registerPassword2, "unlock-alt")
  seelexports.sGui:setInputPassword(registerPassword2, true)
  seelexports.sGui:guiSetTooltip(registerPassword2, "Minimum 6 karakter. Tartalmaznia kell számot, valamint kis- és nagybetűt is.")
  registerEmail = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, false, registerPanelGui)
  seelexports.sGui:setInputPlaceholder(registerEmail, "Valós, létező e-mail cím")
  seelexports.sGui:setInputIcon(registerEmail, "envelope-open-text")
  registerEmail2 = seelexports.sGui:createGuiElement("input", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, false, registerPanelGui)
  seelexports.sGui:setInputPlaceholder(registerEmail2, "Valós, létező e-mail cím újra")
  seelexports.sGui:setInputIcon(registerEmail2, "envelope-open-text")
  registerButton = seelexports.sGui:createGuiElement("button", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, "large", registerPanelGui)
  seelexports.sGui:setButtonText(registerButton, "Regisztráció")
  seelexports.sGui:setGuiFontScheme(registerButton, "normal")
  seelexports.sGui:setGuiBackground(registerButton, "solid", mainColor)
  seelexports.sGui:setGuiHover(registerButton, "gradient", {mainColor, mainSecColor}, false, true)
  seelexports.sGui:setClickEvent(registerButton, "registerButtonClick", true)
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y") + 20, 300, 32, registerPanelGui)
  seelexports.sGui:setLabelText(label, "Figyelem!")
  seelexports.sGui:setLabelFont(label, "14/Ubuntu-L.ttf")
  local label = seelexports.sGui:createGuiElement("label", screenX / 2 - 150, seelexports.sGui:getGuiPosition("last", "y") + seelexports.sGui:getGuiSize("last", "y"), 300, 48, registerPanelGui)
  seelexports.sGui:setLabelText(label, "Fontos, hogy valós, létező e-mail címet adj meg,\nmivel ha elfelejted adataid, csak ez alapján tudunk segíteni.")
  seelexports.sGui:setLabelFont(label, "12/Ubuntu-L.ttf")
end
local registrationProcess = false
addEvent("registrationEndResponse", true)
addEventHandler("registrationEndResponse", getRootElement(), function(state, serial1, serial2, username)
  if state then
    deleteRegisterPanel()
    createLoginPanel(username)
    seelexports.sGui:setLabelText(serialLabel, "Serialod: " .. serial1)
    seelexports.sGui:showInfobox("s", "Sikeres regisztráció! Mostmár bejelentkezhetsz!")
  else
    registrationProcess = false
  end
end)
addEvent("registerButtonClick", true)
addEventHandler("registerButtonClick", getRootElement(), function()
  if not registrationProcess then
    local username = seelexports.sGui:getInputValue(registerUsername) or ""
    local password = seelexports.sGui:getInputValue(registerPassword) or ""
    local email = seelexports.sGui:getInputValue(registerEmail) or ""
    if utf8.len(username) < 1 or utf8.len(password) < 1 or utf8.len(email) < 1 or utf8.len(seelexports.sGui:getInputValue(registerPassword2)) < 1 or utf8.len(seelexports.sGui:getInputValue(registerEmail2)) < 1 then
      seelexports.sGui:showInfobox("e", "Minden mezőt ki kell töltened!")
    elseif utf8.len(username) < 4 then
      seelexports.sGui:showInfobox("e", "A megadott felhasználónév túl rövid! (Minimum 4 karakter!)")
    elseif utf8.len(username) > 24 then
      seelexports.sGui:showInfobox("e", "A megadott felhasználónév túl hosszú! (Maximum 24 karakter!)")
    elseif utf8.len(password) < 6 then
      seelexports.sGui:showInfobox("e", "A megadott jelszó túl rövid! (Minimum 6 karakter!)")
    elseif not (utf8.match(password, "[a-z]") and utf8.match(password, "[A-Z]")) or not utf8.match(password, "[0-9]") then
      seelexports.sGui:showInfobox("e", "A megadott jelszónak tartalmaznia kell számot, valamint kis- és nagybetűt is!")
    elseif utf8.match(username, "[^a-zA-Z0-9_%.%-%,]") then
      seelexports.sGui:showInfobox("e", "A megadott felhasználónév nem megfelelő formátumú!")
    elseif not utf8.match(email, "[A-Za-z0-9%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") then
      seelexports.sGui:showInfobox("e", "A megadott e-mail cím nem megfelelő formátumú!")
    elseif password ~= seelexports.sGui:getInputValue(registerPassword2) then
      seelexports.sGui:showInfobox("e", "A megadott jelszavak nem egyeznek meg!")
    elseif email ~= seelexports.sGui:getInputValue(registerEmail2) then
      seelexports.sGui:showInfobox("e", "A megadott e-mail címek nem egyeznek meg!")
    else
      registrationProcess = true
      triggerServerEvent("tryEndRegistration", localPlayer, username, password, email)
    end
  end
end)
local gotBanState = false
addEvent("receiveBanState", true)
addEventHandler("receiveBanState", getRootElement(), function(data, serial, serial2)
  if not gotBanState then
    gotBanState = true
    if loginPanelGui then
      deleteLoginPanel()
    end
    if data.state then
      createBanPanel(data)
    else
      local logged = getElementData(localPlayer, "loggedIn")
      if logged then
      else
        createLoginMusic()
        createLoginPanel()
        seelexports.sGui:setLabelText(serialLabel, "Serialod: " .. serial)
        setElementPosition(localPlayer, 0, 0, 1500)
        setElementFrozen(localPlayer, true)
      end
    end
  end
end)
local gamemodeText = false
function initGmText()
  if isElement(gamemodeText) then
    destroyElement(gamemodeText)
  end
  gamemodeText = nil
  if getElementData(localPlayer, "loggedIn") then
    gamemodeText = guiCreateLabel(0, screenY - 25, screenX - 70, 24, "SeelMTA # Account ID: " .. getElementData(localPlayer, "char.accID") .. " # " .. seelexports.sGui:formatDate("Y.m.d.", "'", getRealTime().timestamp) .. " # ", false)
  else
    --gamemodeText = guiCreateLabel(0, screenY - 25, screenX - 1, 24, "SeelMTA # " .. seelexports.sGui:formatDate("Y.m.d.", "'", getRealTime().timestamp), false)
  end
  guiLabelSetVerticalAlign(gamemodeText, "bottom")
  guiLabelSetHorizontalAlign(gamemodeText, "right")
  guiSetAlpha(gamemodeText, 0.5)
end
local ts = getRealTime()
local yearday = ts.yearday
setTimer(function()
  local ts = getRealTime()
  if yearday ~= ts.yearday then
    yearday = ts.yearday
    initGmText()
  end
end, 60000, 0)
addEventHandler("onClientElementDataChange", localPlayer, function(dataName, oldValue, newValue)
  if dataName == "afkMinutes" then
    if 20 < newValue and getElementData(source, "loggedIn") then
      showAntiAfk(newValue)
    else
      hideAntiAfk()
    end
  elseif dataName == "loggedIn" then
    initGmText()
  end
end)
local afkState = false
local currentAfkState = getElementData(localPlayer, "afk")
local lastTick = getTickCount()
addEventHandler("onClientRender", getRootElement(), function()
  local currentTick = getTickCount()
  if 60000 <= currentTick - lastTick then
    afkState = true
  end
  if currentAfkState ~= afkState then
    currentAfkState = afkState
    setElementData(localPlayer, "afk", afkState)
  end
end)
addEventHandler("onClientRestore", getRootElement(), function()
  lastTick = getTickCount()
  afkState = false
end)
addEventHandler("onClientMinimize", getRootElement(), function()
  afkState = true
end)
addEventHandler("onClientCursorMove", getRootElement(), function()
  lastTick = getTickCount()
  afkState = false
end)
addEventHandler("onClientKey", getRootElement(), function()
  lastTick = getTickCount()
  afkState = false
end)
addEvent("gotPaydayData", true)
addEventHandler("gotPaydayData", getRootElement(), function(data)
  seelexports.sGui:showInfobox("i", "Megérkezett a fizetésed!")
  outputChatBox("[color=sightgreen][SeelMTA - Fizetés]:", 255, 255, 255, true)
  for i = 1, #data do
    outputChatBox(data[i], 255, 255, 255, true)
  end
end)
--[[local serverLogo = createObject(exports.sModloader:getModelId("v4_statue"), 1479.55,-1641.61, 14.6484, 0, 0, 180)
if serverLogo then
  setTimer(function(serverLogo)
    local rot = {getElementRotation(serverLogo)}
    if rot[1] and rot[2] and rot[3] then
      setElementRotation(serverLogo, rot[1], rot[2], rot[3] + 0.25)
    end
  end, 10, 0, serverLogo)
end]]--

addEvent("activateSnowSystem", true)
addEventHandler("activateSnowSystem", getRootElement(), function()
end)