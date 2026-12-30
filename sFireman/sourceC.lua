local sightexports = {
  sModloader = false,
  sGui = false,
  sGroups = false
}
local function sightlangProcessExports()
  for k in pairs(sightexports) do
    local res = getResourceFromName(k)
    if res and getResourceState(res) == "running" then
      sightexports[k] = exports[k]
    else
      sightexports[k] = false
    end
  end
end
sightlangProcessExports()
if triggerServerEvent then
  addEventHandler("onClientResourceStart", getRootElement(), sightlangProcessExports, true, "high+9999999999")
end
if triggerClientEvent then
  addEventHandler("onResourceStart", getRootElement(), sightlangProcessExports, true, "high+9999999999")
end
local sightlangGuiRefreshColors = function()
  local res = getResourceFromName("sGui")
  if res and getResourceState(res) == "running" then
    refreshColors()
  end
end
addEventHandler("onGuiRefreshColors", getRootElement(), sightlangGuiRefreshColors)
addEventHandler("onClientResourceStart", getResourceRootElement(), sightlangGuiRefreshColors)
local sightlangModloaderLoaded = function()
  modloaderListener()
end
addEventHandler("modloaderLoaded", getRootElement(), sightlangModloaderLoaded)
if getElementData(localPlayer, "loggedIn") or sightexports.sModloader and sightexports.sModloader:isModloaderLoaded() then
  addEventHandler("onClientResourceStart", getResourceRootElement(), sightlangModloaderLoaded)
end
local sightlangCondHandlState0 = false
local function sightlangCondHandl0(cond, prio)
  cond = cond and true or false
  if cond ~= sightlangCondHandlState0 then
    sightlangCondHandlState0 = cond
    if cond then
      addEventHandler("onClientPreRender", getRootElement(), renderFireTrucks, true, prio)
    else
      removeEventHandler("onClientPreRender", getRootElement(), renderFireTrucks)
    end
  end
end
local screenWidth, screenHeight = guiGetScreenSize()
local fireObjectId
function modloaderListener()
  fireObjectId = sightexports.sModloader:getModelId("fire")
end
local fireElement = false
local colShape = false
local fireExtinguisherState = false
local activeFires = {}
local currentStandingFire = false
local currentStandingFireZone = false
local isFireMan = true
local nearbyPlayers = {}
local grey1 = false
local red = false
function refreshColors()
  grey1 = sightexports.sGui:getColorCodeToColor("sightgrey1")
  red = sightexports.sGui:getColorCode("sightred")
end
local fireSounds = {}
addEventHandler("onClientResourceStart", getResourceRootElement(), function()
  triggerServerEvent("requestFireBlips", localPlayer)
end)
local blipData = {}
local fireBlips = {}
function processBlips()
  for i = 1, #fireBlips do
    if isElement(fireBlips[i]) then
      destroyElement(fireBlips[i])
    end
  end
  fireBlips = {}
  if sightexports.sGroups:isPlayerInGroup("OKF") then
    for i = 1, #blipData do
      local zone = blipData[i]
      if zone and fireZones[zone] then
        fireBlips[i] = createBlip(fireZones[zone][1], fireZones[zone][2], fireZones[zone][3], 9, 2, red[1], red[2], red[3])
        setElementData(fireBlips[i], "tooltipText", "Tűz")
      end
    end
  end
end
addEvent("gotFireBlips", true)
addEventHandler("gotFireBlips", getRootElement(), function(data)
  blipData = data
  processBlips()
end)
addEvent("createFire", true)
addEventHandler("createFire", getRootElement(), function(zoneId, health)
  if tonumber(zoneId) and fireZones[zoneId] and health then
    createZone(zoneId, health)
  end
end)
addEventHandler("onClientPlayerDamage", getRootElement(), function(attacker, weaponId)
  if weaponId == 42 then
    cancelEvent()
  end
end)
addEventHandler("onClientPlayerChoke", getRootElement(), function(weaponId)
  if weaponId == 42 then
    cancelEvent()
  end
end)
addEventHandler("onClientElementDataChange", getRootElement(), function(dataName, oldValue)
  if currentStandingFireZone and source ~= localPlayer then
    if dataName == "currentStandingFireZone" then
      local zoneId = getElementData(source, dataName)
      if zoneId and zoneId == currentStandingFireZone then
        nearbyPlayers[source] = {
          isFireMan = true,
          currentStandingFire = getElementData(source, "currentStandingFire")
        }
      else
        nearbyPlayers[source] = nil
      end
    elseif dataName == "currentStandingFire" then
      local fireId = getElementData(source, dataName)
      if fireId and nearbyPlayers[source] then
        nearbyPlayers[source].currentStandingFire = fireId
      end
    end
  end
end)
addEventHandler("onClientColShapeHit", getRootElement(), function(hitElement)
  if hitElement == localPlayer then
    local fireId = getElementData(source, "fireId")
    if fireId then
      currentStandingFire = fireId
      oldStandingFire = fireId
      setElementData(localPlayer, "currentStandingFire", fireId)
      local dutySkin = getElementData(localPlayer, "groupSkin") or ""
      if not utf8.find(dutySkin, groupId) then
        triggerServerEvent("setOnFire", hitElement)
      end
    end
    local fireZone = getElementData(source, "fireZone")
    if fireZone then
      cleanZone(fireZone)
      currentStandingFireZone = fireZone
      triggerServerEvent("requestZone", localPlayer, fireZone)
      nearbyPlayers = {}
      for k, v in pairs(getElementsByType("player", getRootElement(), true)) do
        local remoteZone = getElementData(v, "currentStandingFireZone")
        if remoteZone and remoteZone == fireZone then
          nearbyPlayers[v] = {
            isFireMan = true,
            currentStandingFire = getElementData(v, "currentStandingFire")
          }
        end
      end
    end
  end
end)
addEventHandler("onClientColShapeLeave", getRootElement(), function(leftElement)
  if leftElement == localPlayer then
    local fireId = getElementData(source, "fireId")
    if fireId then
      currentStandingFire = false
      setElementData(localPlayer, "currentStandingFire", false)
    end
    local fireZone = getElementData(source, "fireZone")
    if fireZone then
      if activeFires[fireZone] then
        cleanZone(fireZone)
      end
      if isElement(fireSounds[fireZone]) then
        destroyElement(fireSounds[fireZone])
      end
      currentStandingFireZone = false
    end
  end
end)
addEvent("requestZone", true)
addEventHandler("requestZone", getRootElement(), function(zoneId, zoneData, health)
  if zoneId and zoneData then
    cleanZone(zoneId)
    createZone(zoneId, health)
    createFires(zoneId, zoneData)
  end
end)
addEvent("updateFire", true)
addEventHandler("updateFire", getRootElement(), function(zoneId, fireId, health)
  if zoneId and fireId and health and activeFires[zoneId] and activeFires[zoneId][fireId] then
    activeFires[zoneId][fireId].health = health
  end
end)
addEvent("destroyFire", true)
addEventHandler("destroyFire", getRootElement(), function(zoneId, fireId)
  destroyFire(zoneId, fireId)
end)
addEvent("destroySound", true)
addEventHandler("destroySound", getRootElement(), function(zoneId)
  if isElement(fireSounds[zoneId]) then
    destroyElement(fireSounds[zoneId])
  end
end)
addEvent("spreadFire", true)
addEventHandler("spreadFire", getRootElement(), function(zoneId, spreadData)
  if tonumber(zoneId) and fireZones[zoneId] and spreadData and activeFires[zoneId] then
    createFires(zoneId, spreadData)
  end
end)
addEventHandler("onClientRender", getRootElement(), function()
  if isFireMan and currentStandingFireZone then
    if currentStandingFire then
      if getPedWeapon(localPlayer) == 42 then
        if getPedTask(localPlayer, "secondary", 0) == "TASK_SIMPLE_USE_GUN" then
          if getPedControlState("fire") then
            setFireExtinguisherState(true)
          else
            setFireExtinguisherState(false)
          end
        else
          setFireExtinguisherState(false)
        end
      else
        setFireExtinguisherState(false)
      end
    else
      setFireExtinguisherState(false)
    end
    if activeFires[currentStandingFireZone] then
      local playerX, playerY, playerZ = getElementPosition(localPlayer)
      local cameraX, cameraY, cameraZ, lookAtX, lookAtY, lookAtZ = getCameraMatrix()
      for k, v in pairs(activeFires[currentStandingFireZone]) do
        if isElement(v.object) then
          local objectX, objectY, objectZ = getElementPosition(v.object)
          local lineOfSight = isLineOfSightClear(cameraX, cameraY, cameraZ, objectX, objectY, objectZ + 1.5, true, false, false, true, false, true, false)
          if lineOfSight then
            local worldX, worldY = getScreenFromWorldPosition(objectX, objectY, objectZ + 1.5, 0, false)
            if worldX and worldY then
              local currentDistance = getDistanceBetweenPoints3D(playerX, playerY, playerZ, objectX, objectY, objectZ)
              if currentDistance <= 10 then
                local healthWidth = math.ceil(196 * (v.health / fireHealth))
                dxDrawRectangle(worldX - 98, worldY + 2, 196, 12, grey1)
                dxDrawRectangle(worldX - 98, worldY + 2, healthWidth, 12, tocolor(red[1], red[2], red[3]))
              end
            end
          end
        end
      end
    end
  else
    setFireExtinguisherState(false)
  end
end)
addEventHandler("onClientPlayerWeaponFire", getRootElement(), function(weaponId)
  if weaponId == 42 and (source == localPlayer or nearbyPlayers[source]) then
    if source == localPlayer and currentStandingFire then
      local zoneId = currentStandingFire[1]
      local fireId = currentStandingFire[2]
      if activeFires[zoneId] and activeFires[zoneId][fireId] then
        if activeFires[zoneId][fireId].health > 0 then
          activeFires[zoneId][fireId].health = activeFires[zoneId][fireId].health - 0.5
        else
          triggerServerEvent("updateFire", localPlayer, zoneId, fireId, 0)
          destroyFire(zoneId, fireId)
        end
      end
    end
    if nearbyPlayers[source] and nearbyPlayers[source].currentStandingFire then
      local zoneId = nearbyPlayers[source].currentStandingFire[1]
      local fireId = nearbyPlayers[source].currentStandingFire[2]
      if activeFires[zoneId] and activeFires[zoneId][fireId] then
        if activeFires[zoneId][fireId].health > 0 then
          activeFires[zoneId][fireId].health = activeFires[zoneId][fireId].health - 0.5
        else
          activeFires[zoneId][fireId].health = 0
        end
      end
    end
  end
end)
function createFires(zoneId, data)
  if zoneId and data then
    for k, v in pairs(data) do
      if k ~= 1 then
        local targetZ = getGroundPosition(v[3], v[4], fireZones[zoneId][3] + 10)
        local fireElement = createObject(fireObjectId, v[3], v[4], targetZ)
        if fireElement then
          setElementCollisionsEnabled(fireElement, false)
          setElementStreamable(fireElement, false)
        end
        local colShape = createColSphere(v[3], v[4], targetZ + 1, 2)
        activeFires[zoneId][k] = {
          object = fireElement,
          colShape = colShape,
          sourceFire = v[3],
          spread = false,
          health = v[5]
        }
        setElementData(fireElement, "fireId", {zoneId, k})
        setElementData(colShape, "fireId", {zoneId, k})
      end
    end
  end
end
function createZone(zoneId, health)
  if tonumber(zoneId) and fireZones[zoneId] then
    activeFires[zoneId] = {}
    if isElement(fireSounds[zoneId]) then
      destroyElement(fireSounds[zoneId])
    end
    fireSounds[zoneId] = playSound3D("files/fire.mp3", fireZones[zoneId][1], fireZones[zoneId][2], fireZones[zoneId][3], true, true)
    if fireSounds[zoneId] then
      setSoundMaxDistance(fireSounds[zoneId], fireZones[zoneId][4])
    end
    if 0 < health then
      local fireElement = createObject(fireObjectId, fireZones[zoneId][1], fireZones[zoneId][2], fireZones[zoneId][3])
      if fireElement then
        setElementCollisionsEnabled(fireElement, false)
        setElementStreamable(fireElement, false)
      end
      local colShape = createColSphere(fireZones[zoneId][1], fireZones[zoneId][2], fireZones[zoneId][3] + 1, 2)
      activeFires[zoneId][1] = {
        object = fireElement,
        colShape = colShape,
        sourceFire = 1,
        spread = false,
        health = health
      }
      setElementData(fireElement, "fireId", {zoneId, 1})
      setElementData(colShape, "fireId", {zoneId, 1})
    end
  end
end
function cleanZone(zoneId)
  if zoneId and activeFires[zoneId] then
    for k, v in pairs(activeFires[zoneId]) do
      destroyFire(zoneId, k)
    end
    activeFires[zoneId] = nil
    if isElement(fireSounds[zoneId]) then
      destroyElement(fireSounds[zoneId])
    end
  end
end
function destroyFire(zoneId, fireId)
  if zoneId and fireId and activeFires[zoneId] and activeFires[zoneId][fireId] then
    if isElement(activeFires[zoneId][fireId].object) then
      destroyElement(activeFires[zoneId][fireId].object)
    end
    if isElement(activeFires[zoneId][fireId].colShape) then
      destroyElement(activeFires[zoneId][fireId].colShape)
    end
    if isElement(activeFires[zoneId][fireId].sound) then
      destroyElement(activeFires[zoneId][fireId].sound)
    end
    activeFires[zoneId][fireId] = nil
  end
end
function getTargetLocation(startX, startY, startZ, distance, angle)
  local targetX = distance * math.cos(math.rad(angle))
  local targetY = distance * math.sin(math.rad(angle))
  local newX = startX + targetX
  local newY = startY + targetY
  return newX, newY, getGroundPosition(newX, newY, startZ + 5)
end
function setFireExtinguisherState(state)
  if state ~= fireExtinguisherState then
    fireExtinguisherState = state
    setElementData(localPlayer, "setFireExtinguisherState", true)
    if oldStandingFire and not state then
      local zoneId = oldStandingFire[1]
      local fireId = oldStandingFire[2]
      if activeFires[zoneId] and activeFires[zoneId][fireId] then
        triggerServerEvent("updateFire", localPlayer, zoneId, fireId, activeFires[zoneId][fireId].health)
      end
    end
  end
end
addEvent("firemanWarnSound", true)
addEventHandler("firemanWarnSound", getRootElement(), function()
  local sound = playSound3D("files/riasztashang.mp3", -2038.751953125, 79.8720703125, 28.397680282593)
  setSoundVolume(sound, 1.5)
  setSoundMaxDistance(sound, 80)
end)
local fireTrucks = {}
function renderFireTrucks()
  for truck in pairs(fireTrucks) do
    if isElement(truck) then
      local openRatio = getVehicleDoorOpenRatio(truck, 1) * 0.9
      setVehicleComponentPosition(truck, "rolo", 0.015, 0.0244, -0.0026 + 1.4223 * openRatio)
      setVehicleComponentScale(truck, "rolo", 1, 1, 1 - openRatio)
    end
  end
end
addEventHandler("onClientResourceStart", getResourceRootElement(), function()
  local vehs = getElementsByType("vehicle", getRootElement(), true)
  for i = 1, #vehs do
    if getElementModel(vehs[i]) == 407 then
      fireTrucks[vehs[i]] = true
      resetVehicleComponentPosition(vehs[i], "rolo")
      resetVehicleComponentScale(vehs[i], "rolo")
      sightlangCondHandl0(true)
    end
  end
end)
addEventHandler("onClientElementStreamIn", getRootElement(), function()
  if getElementModel(source) == 407 then
    fireTrucks[source] = true
    resetVehicleComponentPosition(source, "rolo")
    resetVehicleComponentScale(source, "rolo")
    sightlangCondHandl0(true)
  end
end)
addEventHandler("onClientElementStreamOut", getRootElement(), function()
  fireTrucks[source] = nil
  for k in pairs(fireTrucks) do
    return
  end
  sightlangCondHandl0(false)
end)
addEventHandler("onClientVehicleDestroy", getRootElement(), function()
  if fireTrucks[source] then
    fireTrucks[source] = nil
    for k in pairs(fireTrucks) do
      return
    end
    sightlangCondHandl0(false)
  end
end)
