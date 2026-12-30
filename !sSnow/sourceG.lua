local sightexports = {
  sVehicles = false,
}

local function refreshResourceExports()
  for resourceName in pairs(sightexports) do
    local resource = getResourceFromName(resourceName)
    if resource and getResourceState(resource) == "running" then
      sightexports[resourceName] = exports[resourceName]
    else
      sightexports[resourceName] = false
    end
  end
end

refreshResourceExports()

if triggerServerEvent then
  addEventHandler("onClientResourceStart", getRootElement(), refreshResourceExports, true, "high+9999999999")
end
if triggerClientEvent then
  addEventHandler("onResourceStart", getRootElement(), refreshResourceExports, true, "high+9999999999")
end

local originalHandling = {}
local snowSlipperyVehicles = {}
local turningVehicles = {}

function applySnowSlipperiness(vehicle)
    if not isElement(vehicle) or getElementType(vehicle) ~= "vehicle" then return end
    
    local hasWinterTires = false
    if sightexports.sVehicles then
        hasWinterTires = getElementData(vehicle, "winterTires") or false
    end
    
    local vehicleID = getElementData(vehicle, "vehicle.dbID")
    if not vehicleID then return end

    if inSnow and not hasWinterTires then
        if not snowSlipperyVehicles[vehicleID] then
            local handling = getVehicleHandling(vehicle)
            originalHandling[vehicleID] = {
                tractionLoss = handling.tractionLoss,
                tractionMultiplier = handling.tractionMultiplier
            }

            local newTractionLoss = math.min(handling.tractionLoss * 1.2, 1.0)
            local newTractionMultiplier = handling.tractionMultiplier * 0.9
            
            setVehicleHandling(vehicle, "tractionLoss", newTractionLoss)
            setVehicleHandling(vehicle, "tractionMultiplier", newTractionMultiplier)
            
            snowSlipperyVehicles[vehicleID] = true
        end
    else
        if snowSlipperyVehicles[vehicleID] and originalHandling[vehicleID] then
            setVehicleHandling(vehicle, "tractionLoss", originalHandling[vehicleID].tractionLoss)
            setVehicleHandling(vehicle, "tractionMultiplier", originalHandling[vehicleID].tractionMultiplier)
            
            snowSlipperyVehicles[vehicleID] = nil
            originalHandling[vehicleID] = nil
        end
    end
end

function applyTurningSlipperiness(vehicle)
    if not isElement(vehicle) or getElementType(vehicle) ~= "vehicle" then return end
    
    local vehicleID = getElementData(vehicle, "vehicle.dbID")
    if not vehicleID then return end

    if inSnow then
        if not turningVehicles[vehicleID] then
            if not originalHandling[vehicleID] then
                local handling = getVehicleHandling(vehicle)
                originalHandling[vehicleID] = {
                    tractionLoss = handling.tractionLoss,
                    tractionMultiplier = handling.tractionMultiplier
                }
            end

            local newTractionLoss = math.min(originalHandling[vehicleID].tractionLoss * 1.5, 1.0)
            local newTractionMultiplier = originalHandling[vehicleID].tractionMultiplier * 0.7
            
            setVehicleHandling(vehicle, "tractionLoss", newTractionLoss)
            setVehicleHandling(vehicle, "tractionMultiplier", newTractionMultiplier)
            
            turningVehicles[vehicleID] = true
        end
    end
end

function removeTurningSlipperiness(vehicle)
    if not isElement(vehicle) or getElementType(vehicle) ~= "vehicle" then return end
    
    local vehicleID = getElementData(vehicle, "vehicle.dbID")
    if not vehicleID then return end
    
    if turningVehicles[vehicleID] and originalHandling[vehicleID] then
        local hasWinterTires = false
        if sightexports.sVehicles then
            hasWinterTires = getElementData(vehicle, "winterTires") or false
        end
        
        if inSnow and not hasWinterTires then
            local newTractionLoss = math.min(originalHandling[vehicleID].tractionLoss * 1.2, 1.0)
            local newTractionMultiplier = originalHandling[vehicleID].tractionMultiplier * 0.9
            
            setVehicleHandling(vehicle, "tractionLoss", newTractionLoss)
            setVehicleHandling(vehicle, "tractionMultiplier", newTractionMultiplier)
        else
            setVehicleHandling(vehicle, "tractionLoss", originalHandling[vehicleID].tractionLoss)
            setVehicleHandling(vehicle, "tractionMultiplier", originalHandling[vehicleID].tractionMultiplier)
        end
        
        turningVehicles[vehicleID] = nil
    end
end

local lastSteerStates = {}

function checkVehicleTurning()
    local vehicle = getPedOccupiedVehicle(localPlayer)
    if vehicle and getVehicleController(vehicle) == localPlayer then
        local vehicleID = getElementData(vehicle, "vehicle.dbID")
        if vehicleID then
            local steerState = getControlState("vehicle_left") or getControlState("vehicle_right")
            local lastSteerState = lastSteerStates[vehicleID] or false
            
            if steerState and not lastSteerState then
                applyTurningSlipperiness(vehicle)
            elseif not steerState and lastSteerState then
                removeTurningSlipperiness(vehicle)
            end
            
            lastSteerStates[vehicleID] = steerState
        end
    end
end

function updateAllVehiclesSlipperiness()
    for _, vehicle in ipairs(getElementsByType("vehicle")) do
        applySnowSlipperiness(vehicle)
    end
end

function refreshVehicleWinter(vehicle)
    if isElement(vehicle) then
        applySnowSlipperiness(vehicle)
    end
end

addEventHandler("onElementDimensionChange", getRootElement(), function(oldDimension, newDimension)
  if getElementType(source) == "vehicle" then
    refreshVehicleWinter(source)
  end
end)

inSnow = false
local inNoSnowZone = false

function checkPlayerInSnow()
  local wasInSnow = inSnow
  
  if inNoSnowZone then
    inSnow = false
  else
    inSnow = true
  end
  
  if wasInSnow ~= inSnow then
    if triggerEvent then
      triggerEvent("onSnowStateChanged", localPlayer, inSnow)
    end
    updateAllVehiclesSlipperiness()
  end
end

function checkPlayerInNoSnowZone()
  inNoSnowZone = checkNoSnowZone(localPlayer)
  checkPlayerInSnow()
end

local noSnowZone = createColCuboid(
  -2131.4399414062, 1362.5469970703, -1.8203125,
  (-330.60235595703) - (-2131.4399414062), 
  3120.33203125 - 1362.5469970703, 
  282.1796875 - (-1.8203125)
)

local noSnowZone2 = createColCuboid(
  -2105.6447753906, 577.45013427734, -1.8203125,
  (-330.60235595703) - (-2105.6447753906), 
  1701.5635986328 - 577.45013427734, 
  282.1796875 - (-1.8203125)
)

addEventHandler("onClientLocalColShapeHit", noSnowZone, checkPlayerInNoSnowZone)
addEventHandler("onClientLocalColShapeLeave", noSnowZone, checkPlayerInNoSnowZone)
addEventHandler("onClientLocalColShapeHit", noSnowZone2, checkPlayerInNoSnowZone)
addEventHandler("onClientLocalColShapeLeave", noSnowZone2, checkPlayerInNoSnowZone)

function checkNoSnowZone(element)
  return isElementWithinColShape(element, noSnowZone) or isElementWithinColShape(element, noSnowZone2)
end

if localPlayer then
  checkPlayerInSnow()
end

addEvent("onSnowStateChanged", true)
addEventHandler("onSnowStateChanged", localPlayer, function(snowState)
    updateAllVehiclesSlipperiness()
end)

addEventHandler("onClientElementDataChange", getRootElement(), function(dataName)
    if dataName == "winterTires" and getElementType(source) == "vehicle" then
        applySnowSlipperiness(source)
    end
end)

addEventHandler("onClientElementStreamIn", getRootElement(), function()
    if getElementType(source) == "vehicle" then
        setTimer(function()
            applySnowSlipperiness(source)
        end, 1000, 1)
    end
end)

addEventHandler("onClientVehicleEnter", getRootElement(), function(player)
    if player == localPlayer then
        applySnowSlipperiness(source)
    end
end)

addEventHandler("onClientVehicleExit", getRootElement(), function(player)
    if player == localPlayer then
        local vehicleID = getElementData(source, "vehicle.dbID")
        if vehicleID then
            lastSteerStates[vehicleID] = nil
            removeTurningSlipperiness(source)
        end
    end
end)

addEventHandler("onClientPreRender", getRootElement(), checkVehicleTurning)

addEventHandler("onClientResourceStart", getResourceRootElement(), function()
    setTimer(function()
        checkPlayerInSnow()

        if triggerEvent then
            triggerEvent("onSnowStateChanged", localPlayer, inSnow)
        end

        updateAllVehiclesSlipperiness()
    end, 1000, 1)
end)

addEventHandler("onClientElementDataChange", getRootElement(), function(dataName)
    if source == localPlayer and dataName == "loggedIn" and getElementData(localPlayer, "loggedIn") then
        setTimer(function()
            checkPlayerInSnow()
        end, 500, 1)
    end
end)

addEvent("checkInitialSnowZone", true)
addEventHandler("checkInitialSnowZone", getRootElement(), function()
    checkPlayerInSnow()
end)
