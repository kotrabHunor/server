local seelexports = {sGui = false}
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
local seelangGuiRefreshColors = function()
  local res = getResourceFromName("sGui")
  if res and getResourceState(res) == "running" then
    refreshColors()
  end
end
addEventHandler("onGuiRefreshColors", getRootElement(), seelangGuiRefreshColors)
addEventHandler("onClientResourceStart", getResourceRootElement(), seelangGuiRefreshColors)
local seelangCondHandlState1 = false
local function seelangCondHandl1(cond, prio)
  cond = cond and true or false
  if cond ~= seelangCondHandlState1 then
    seelangCondHandlState1 = cond
    if cond then
      addEventHandler("onClientRender", getRootElement(), renderTimer, true, prio)
    else
      removeEventHandler("onClientRender", getRootElement(), renderTimer)
    end
  end
end
local seelangCondHandlState0 = false
local function seelangCondHandl0(cond, prio)
  cond = cond and true or false
  if cond ~= seelangCondHandlState0 then
    seelangCondHandlState0 = cond
    if cond then
      addEventHandler("onClientRender", getRootElement(), renderShutdown, true, prio)
    else
      removeEventHandler("onClientRender", getRootElement(), renderShutdown)
    end
  end
end
local screenX, screenY = guiGetScreenSize()
local shutdownTimer = false
local font, fontS, font2, font2S, font2H, red
function refreshColors()
  font = seelexports.sGui:getFont("20/Ubuntu-R.ttf")
  fontS = seelexports.sGui:getFontScale("20/Ubuntu-R.ttf")
  font2 = seelexports.sGui:getFont("20/BebasNeueBold.otf")
  font2S = seelexports.sGui:getFontScale("20/BebasNeueBold.otf")
  font2H = seelexports.sGui:getFontHeight("20/BebasNeueBold.otf")
  red = seelexports.sGui:getColorCode("sightred")
end
addEvent("shutdownTick", true)
addEventHandler("shutdownTick", getRootElement(), function()
  playSound("files/count.mp3", false)
end)
addEvent("startShutdown", true)
addEventHandler("startShutdown", getRootElement(), function(seconds)
  if isTimer(shutdownTimer) then
    killTimer(shutdownTimer)
  end
  shutdownTimer = setTimer(dummyFunction, seconds * 1000, 1)
  seelangCondHandl0(true)
end)
addEvent("stopShutdown", true)
addEventHandler("stopShutdown", getRootElement(), function()
  if isTimer(shutdownTimer) then
    killTimer(shutdownTimer)
  end
  shutdownTimer = false
  seelangCondHandl0(false)
end)
local shutdownBaseSeconds = nil
local shutdownBaseTick = nil

addEvent("sg_shutdown:updateShutdownTime", true)
addEventHandler("sg_shutdown:updateShutdownTime", root, function(seconds)
    shutdownBaseSeconds = seconds
    shutdownBaseTick = getTickCount()
end)

function renderShutdown()
    if shutdownBaseSeconds and shutdownBaseTick then
        local elapsed = math.floor((getTickCount() - shutdownBaseTick) / 1000)
        local displaySeconds = math.max(0, shutdownBaseSeconds - elapsed)
        dxDrawBorderText("Szerver leállás: " .. secondsToMinutes(displaySeconds), 0, 5, screenX, 0, tocolor(red[1], red[2], red[3]), fontS, font, "center", "top")
    else
        local currentMS, execLeft, execAll = getTimerDetails(shutdownTimer)
        dxDrawBorderText("Szerver leállás: " .. secondsToMinutes(math.ceil(currentMS / 1000)), 0, 5, screenX, 0, tocolor(red[1], red[2], red[3]), fontS, font, "center", "top")
    end
end
function dxDrawBorderText(t, x, y, x2, y2, c, s, f, a1, a2, m1, m2, m3, m4)
  dxDrawText(t, x - 1, y - 1, x2 - 1, y2 - 1, tocolor(0, 0, 0), s, f, a1, a2, m1, m2, m3, m4, true)
  dxDrawText(t, x - 1, y + 1, x2 - 1, y2 + 1, tocolor(0, 0, 0), s, f, a1, a2, m1, m2, m3, m4, true)
  dxDrawText(t, x + 1, y - 1, x2 + 1, y2 - 1, tocolor(0, 0, 0), s, f, a1, a2, m1, m2, m3, m4, true)
  dxDrawText(t, x + 1, y + 1, x2 + 1, y2 + 1, tocolor(0, 0, 0), s, f, a1, a2, m1, m2, m3, m4, true)
  dxDrawText(t, x, y, x2, y2, c, s, f, a1, a2, m1, m2, m3, m4, true)
end
function dummyFunction()
  shutdownTimer = false
end
function secondsToMinutes(seconds)
  local convertedTime = ""
  local convertedMinutes = 0
  local convertedSeconds = seconds
  if 59 < seconds then
    convertedMinutes = math.floor(seconds / 60)
    convertedSeconds = seconds - math.floor(seconds / 60) * 60
    if convertedSeconds < 10 then
      convertedSeconds = "0" .. convertedSeconds
    end
    convertedTime = convertedMinutes .. ":" .. convertedSeconds
  else
    if seconds < 10 then
      convertedSeconds = "0" .. seconds
    end
    convertedTime = "0:" .. convertedSeconds
  end
  return convertedTime
end
local minTMP = false
local secTMP = false
local timerUntil = false
local timerReason = false
function renderTimer()
  local delta = math.max(0, timerUntil - getTickCount())
  local min = math.floor(delta / 1000 / 60)
  local sec = math.floor(delta / 1000 - min * 60)
  if minTMP ~= min then
    minTMP = min
    playSound("files/count.mp3", false)
  end
  if secTMP ~= sec then
    secTMP = sec
    if min < 1 and sec <= 30 then
      playSound("files/count.mp3", false)
    end
  end
  if min < 10 then
    min = "0" .. min
  end
  if sec < 10 then
    sec = "0" .. sec
  end
  dxDrawBorderText(min .. ":" .. sec, 0, screenY * 0.8, screenX, 0, tocolor(red[1], red[2], red[3]), font2S, font2, "center", "top")
  dxDrawBorderText(timerReason, 0, screenY * 0.8 + font2H, screenX, 0, tocolor(red[1], red[2], red[3]), font2S * 0.75, font2, "center", "top")
end