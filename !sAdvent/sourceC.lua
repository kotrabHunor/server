local createShader = dxCreateShader

local function decodeData(encodedData, key1, key2)
	if encodedData and key1 and key2 then
		encodedData = decodeString("base64", encodedData)
		key1 = utf8.byte(key1)
		key2 = math.floor(utf8.byte(key2) / 2)
		local result = ""
		local dataLength = utf8.len(encodedData)
		local counter = 1
		for i = 1, dataLength, 1 do
			if counter == key2 then
				key1 = utf8.byte(utf8.sub(encodedData, i, i))
				counter = 1
			else
				counter = counter + 1
				result = result .. utf8.char(bitXor(utf8.byte(utf8.sub(encodedData, i, i)), key1))
			end
		end
		return result
	end
end

local function createCustomShader(shaderData, ...)
	local decodedShader = ""
	local dataLength = utf8.len(shaderData)
	local key1 = nil
	local key2 = nil
	local encodedPart = nil
	for i = 1, dataLength, 1 do
		local char = utf8.sub(shaderData, i, i)
		if char == "ö" or char == "ü" or char == "ó" or char == "ő" or char == "ú" or char == "é" or char == "á" or char == "ű" or char == "Ö" or char == "Ü" or char == "Ó" or char == "Ő" or char == "Ú" or char == "Á" or char == "Ű" or char == "É" then
			if encodedPart then
				decodedShader = decodedShader .. decodeData(encodedPart, key1, key2)
				encodedPart = nil
				key1 = nil
				key2 = nil
			else
				encodedPart = ""
			end
		elseif encodedPart then
			if not key1 then
				key1 = char
			elseif not key2 then
				key2 = char
			else
				encodedPart = encodedPart .. char
			end
		else
			decodedShader = decodedShader .. char
		end
	end
	local shader = createShader(decodedShader, ...)
	decodedShader = nil
	collectgarbage("collect")
	return shader
end

local sightexports = {
	sItems = false,
	sGui = false,
	sConnection = false,
}

local function updateExports()
	for resourceName in pairs(sightexports) do
		local resource = getResourceFromName(resourceName)
		if resource and getResourceState(resource) == "running" then
			sightexports[resourceName] = exports[resourceName]
		else
			sightexports[resourceName] = false
		end
	end
end

updateExports()
if triggerServerEvent then
	addEventHandler("onClientResourceStart", getRootElement(), updateExports, true, "high+9999999999")
end
if triggerClientEvent then
	addEventHandler("onResourceStart", getRootElement(), updateExports, true, "high+9999999999")
end

local textureManagerActive = false
local textures = {}
local textureReady = {}
local textureUsed = {}
local textureDestroyTime = {}
local textureLoaders = {}
textureReady[0] = true
textureReady[1] = true
textureReady[2] = true

local function textureManager()
	local currentTime = getTickCount()
	if textureUsed[0] then
		textureUsed[0] = false
		textureDestroyTime[0] = false
	elseif textures[0] then
		if textureDestroyTime[0] then
			if textureDestroyTime[0] <= currentTime then
				if isElement(textures[0]) then
					destroyElement(textures[0])
				end
				textures[0] = nil
				textureDestroyTime[0] = false
				textureReady[0] = true
				return
			end
		else
			textureDestroyTime[0] = currentTime + 5000
		end
	else
		textureReady[0] = true
	end
	
	if textureUsed[1] then
		textureUsed[1] = false
		textureDestroyTime[1] = false
	elseif textures[1] then
		if textureDestroyTime[1] then
			if textureDestroyTime[1] <= currentTime then
				if isElement(textures[1]) then
					destroyElement(textures[1])
				end
				textures[1] = nil
				textureDestroyTime[1] = false
				textureReady[1] = true
				return
			end
		else
			textureDestroyTime[1] = currentTime + 5000
		end
	else
		textureReady[1] = true
	end
	
	if textureUsed[2] then
		textureUsed[2] = false
		textureDestroyTime[2] = false
	elseif textures[2] then
		if textureDestroyTime[2] then
			if textureDestroyTime[2] <= currentTime then
				if isElement(textures[2]) then
					destroyElement(textures[2])
				end
				textures[2] = nil
				textureDestroyTime[2] = false
				textureReady[2] = true
				return
			end
		else
			textureDestroyTime[2] = currentTime + 5000
		end
	else
		textureReady[2] = true
	end
	
	if textureReady[0] and textureReady[1] and textureReady[2] then
		textureManagerActive = false
		removeEventHandler("onClientPreRender", getRootElement(), textureManager)
	end
end

textureLoaders[0] = function()
	if not isElement(textures[0]) then
		textureReady[0] = false
		textures[0] = dxCreateTexture("files/inside2.dds", "argb", true)
	end
	if not textureManagerActive then
		textureManagerActive = true
		addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
	end
end

textureLoaders[1] = function()
	if not isElement(textures[1]) then
		textureReady[1] = false
		textures[1] = dxCreateTexture("files/kalendar.dds", "argb", true)
	end
	if not textureManagerActive then
		textureManagerActive = true
		addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
	end
end

textureLoaders[2] = function()
	if not isElement(textures[2]) then
		textureReady[2] = false
		textures[2] = dxCreateTexture("files/inside.dds", "argb", true)
	end
	if not textureManagerActive then
		textureManagerActive = true
		addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
	end
end

local dynamicImageManagerActive = false
local canCreateTexture = false
local dynamicImages = {}
local imageFormats = {}
local imageMipmaps = {}
local pendingImages = {}
local imageDestroyTimes = {}

local function dynamicImageManager()
	local currentTime = getTickCount()
	canCreateTexture = true
	local allEmpty = true
	for imagePath in pairs(dynamicImages) do
		allEmpty = false
		if imageDestroyTimes[imagePath] and imageDestroyTimes[imagePath] <= currentTime then
			if isElement(dynamicImages[imagePath]) then
				destroyElement(dynamicImages[imagePath])
			end
			dynamicImages[imagePath] = nil
			imageFormats[imagePath] = nil
			imageMipmaps[imagePath] = nil
			imageDestroyTimes[imagePath] = nil
			break
		elseif not pendingImages[imagePath] then
			imageDestroyTimes[imagePath] = currentTime + 5000
		end
	end
	for imagePath in pairs(pendingImages) do
		if not dynamicImages[imagePath] and canCreateTexture then
			canCreateTexture = false
			dynamicImages[imagePath] = dxCreateTexture(imagePath, imageFormats[imagePath], imageMipmaps[imagePath])
		end
		pendingImages[imagePath] = nil
		imageDestroyTimes[imagePath] = nil
		allEmpty = false
	end
	if allEmpty then
		removeEventHandler("onClientPreRender", getRootElement(), dynamicImageManager)
		dynamicImageManagerActive = false
	end
end

local function getDynamicTexture(imagePath, format, mipmaps)
	if not dynamicImageManagerActive then
		dynamicImageManagerActive = true
		addEventHandler("onClientPreRender", getRootElement(), dynamicImageManager, true, "high+999999999")
	end
	if not dynamicImages[imagePath] then
		dynamicImages[imagePath] = dxCreateTexture(imagePath, format, mipmaps)
	end
	imageFormats[imagePath] = format
	pendingImages[imagePath] = true
	return dynamicImages[imagePath]
end

local font = false
local fontScale = false

local function loadFont()
	local sGuiResource = getResourceFromName("sGui")
	if sGuiResource and getResourceState(sGuiResource) == "running" then
		font = sightexports.sGui:getFont("13/BebasNeueBold.otf")
		fontScale = sightexports.sGui:getFontScale("13/BebasNeueBold.otf")
	end
end

addEventHandler("onGuiRefreshColors", getRootElement(), loadFont)
addEventHandler("onClientResourceStart", getResourceRootElement(), loadFont)

local clickHandlerActive = false
local function setClickHandler(active, priority)
	if active then
		active = true or false
	end
	if active ~= clickHandlerActive then
		clickHandlerActive = active
		if active then
			addEventHandler("onClientClick", getRootElement(), clickKalendar, true, priority)
		else
			removeEventHandler("onClientClick", getRootElement(), clickKalendar)
		end
	end
end

local preRenderHandlerActive = false
local function setPreRenderHandler(active, priority)
	if active then
		active = true or false
	end
	if active ~= preRenderHandlerActive then
		preRenderHandlerActive = active
		if active then
			addEventHandler("onClientPreRender", getRootElement(), preRenderKalendar, true, priority)
		else
			removeEventHandler("onClientPreRender", getRootElement(), preRenderKalendar)
		end
	end
end

local renderHandlerActive = false
local function setRenderHandler(active, priority)
	if active then
		active = true or false
	end
	if active ~= renderHandlerActive then
		renderHandlerActive = active
		if active then
			addEventHandler("onClientRender", getRootElement(), renderKalendar, true, priority)
		else
			removeEventHandler("onClientRender", getRootElement(), renderKalendar)
		end
	end
end

local restoreHandlerActive = false
local function setRestoreHandler(active, priority)
	if active then
		active = true or false
	end
	if active ~= restoreHandlerActive then
		restoreHandlerActive = active
		if active then
			addEventHandler("onClientRestore", getRootElement(), restoreItemsRT, true, priority)
		else
			removeEventHandler("onClientRestore", getRootElement(), restoreItemsRT)
		end
	end
end

local screenWidth, screenHeight = guiGetScreenSize()
local calendarPositions = {
	234,
	395,
	558,
	723
}

local shaderData = [[ŐrXUgYXCgYHABdSGwYXHyYXCgYHABdJUgETHwIeFwBSGwYXHyETHwIeFwBST1d3JDY6JzsyJQgkIzYjMncsdwMyLyMiJTJ3andrPiMyOgMyLyMiJTJpbHcqR3xnISsoJjNzZxcuPyIrFC8mIyI1ATIpJDMuKClvISsoJjN1ZxMiPwQoKDVjB0NZQzcmOyAsLDEnU0pDWUMgLC8sMVNDGEMFDwwCF1dDEQYNBwYRQ15DFzBVSAJ0GFlEVV1jUV1AXFVCHBBkVUhzX19CVBkLEFZcX1FEEEhdEA0QVl1fVzN/AzIvFDg4JTN5L31he3dmfmx3MTs4NiN3Ljp3ancxOjgzfwMyLxQ4OCV6HlQDUE5WWktTQVocFhUbDloMGxZaR1pLVEpaV1pSCB8UHh8IVAhaUVoIH2QKAAEWSgNET0QWAQoAARZKBk1LV0pUX0QNAkwSBQhEWERUSlFNRB9EEgUIa0tWSxsEHEMdCgdEW0VeR0tZQlBLGQ4FDw4ZRRlLVktDWlJYQENaXllGWlJiUUtIFAMOS01QV1dZQhAHDAYHEEwFQl9CSlNUVElKU1BRT1NUVEtIFAMOS29AXVpaVE8dCgELCh1BDU9ST0deXVxER1hYQl5dXEZFGQ4DRkBdWlpUTxJPYQQNEgRBGkEXAA1BXEERDhZJSRcADUxRT1RITlFPVE1BUU9USFpBEwQPBQRWJHgkdmt2fmdjZH1+Z2Vke2djZH98IDc6f3lkY2NtdiQzODIzJHgxdmt2fjgJCgsTEAkIDxUJCgsREk5ZVBEXCg0NAxhKXVZcXUoWWhgFGBAPDxMQDg4VckVFW1gEEx5bXUBHR0lSD1IAFxwWFwBcE1JYT1IBEwYHABMGF1oKH11CXENOe2dkPS86OzwvOitmNyNhfmB/e2dkPS86OzwvOitmZn9jNiNnYX5gf3tnZHgLGQwNChkMHVBQSVUBFVFXSFZJTVFDWAodDA0KFlgKHRYcHQpDWAVYDB0bQystKjI2JmMXJiArLSoyNiZyYzhjMyIwMGMTIjAwcmM4YxMqOyYvECsiJyZyAFJPUhEdHwIbHhdSAgEtQC1CUiIbChceIRoTFhcANAccEQYbHRxaW0lSD2hIFUg=É]]

local itemsRenderTarget = nil
local itemShader = nil
local calendarItems = {}
local itemNames = {}
local itemOpenProgress = {}
local itemSoundProgress = {}
local itemGivenProgress = {}
local hoveredItem = false
local draggedItem = false
local dragStartX = false

function restoreItemsRT()
	dxSetRenderTarget(itemsRenderTarget, true)
	dxSetBlendMode("modulate_add")
	for col = 0, 5, 1 do
		for row = 1, 4, 1 do
			local itemIndex = (row - 1) * 6 + col + 1
			if calendarItems[itemIndex] then
				dxDrawImageSection(col * 34, (row - 1) * 34, 34, 34, 1, 1, 34, 34, ":sItems/" .. sightexports.sItems:getItemPic(calendarItems[itemIndex]), 0, 0, 0, tocolor(255, 255, 255, a))
			end
			textureUsed[0] = true
			if textureReady[0] then
				textureLoaders[0]()
			end
		end
	end
	dxSetBlendMode("blend")
	dxSetRenderTarget()
end

addEvent("gotAdventKalendarGiven", true)
addEventHandler("gotAdventKalendarGiven", getRootElement(), function(itemIndex)
	itemGivenProgress[itemIndex] = 0
	playSound("files/out.wav")
end)

local currentCalendarDay = 0

addEvent("gotAdventKalendar", true)
addEventHandler("gotAdventKalendar", getRootElement(), function(calendarData, currentDay)
    currentCalendarDay = currentDay or 0
    
    if isElement(itemsRenderTarget) then
		destroyElement(itemsRenderTarget)
	end
	itemsRenderTarget = nil
	if isElement(itemShader) then
		destroyElement(itemShader)
	end
	itemShader = nil
	calendarItems = {}
	itemOpenProgress = {}
	itemSoundProgress = {}
	itemGivenProgress = {}
	hoveredItem = false
	draggedItem = false
	dragStartX = false
	
	if calendarData then
		for itemIndex, itemData in pairs(calendarData) do
			calendarItems[itemIndex] = itemData.item
			itemNames[itemIndex] = sightexports.sItems:getItemName(itemData.item)
			if itemData.opened then
				itemOpenProgress[itemIndex] = 1
				itemSoundProgress[itemIndex] = 1
			end
			if itemData.given then
				itemGivenProgress[itemIndex] = 1
			end
		end
		itemsRenderTarget = dxCreateRenderTarget(204, 136, true)
		itemShader = createCustomShader(shaderData)
		dxSetShaderValue(itemShader, "itemTexture", itemsRenderTarget)
		restoreItemsRT()
		setRestoreHandler(true)
		setRenderHandler(true)
		setPreRenderHandler(true)
		setClickHandler(true)
	else
		setRestoreHandler(false)
		setRenderHandler(false)
		setPreRenderHandler(false)
		setClickHandler(false)
	end
end)

function clickKalendar(button, state, cursorX)
    if button == "left" and state == "down" and hoveredItem then
        -- Ellenőrizzük, hogy az adott nap elérhető-e
        if hoveredItem > currentCalendarDay then
            sightexports.sGui:showInfobox("e", "Ez a nap még nem elérhető!")
            return
        end
        
        if hoveredItem < currentCalendarDay then
            sightexports.sGui:showInfobox("e", "Ez a nap már nem elérhető!")
            return
        end
        
        if itemOpenProgress[hoveredItem] and 1 <= itemOpenProgress[hoveredItem] then
            triggerServerEvent("gotAdventKalendarItem", localPlayer, hoveredItem)
        elseif not itemOpenProgress[hoveredItem] then
            triggerServerEvent("gotAdventKalendaOpened", localPlayer, hoveredItem)
            draggedItem = hoveredItem
            dragStartX = cursorX
            itemOpenProgress[hoveredItem] = 0
            sightexports.sGui:setCursorType("move")
        end
    end
end

local randomSoundIndex = math.random(1, 5)

function setItemOpened(itemIndex, progress)
	itemOpenProgress[itemIndex] = progress
	if progress < 0.75 and progress - (itemSoundProgress[itemIndex] or 0) > 0.2 then
		playSound("files/" .. randomSoundIndex .. ".mp3")
		itemSoundProgress[itemIndex] = progress
		randomSoundIndex = randomSoundIndex + 1
		if randomSoundIndex > 5 then
			randomSoundIndex = 1
		end
	end
end

function preRenderKalendar(deltaTime)
	for itemIndex, progress in pairs(itemOpenProgress) do
		if draggedItem ~= itemIndex and progress < 1 then
			setItemOpened(itemIndex, math.min(1, progress + deltaTime / 500))
		end
	end
	for itemIndex, progress in pairs(itemGivenProgress) do
		if draggedItem ~= itemIndex and progress < 1 then
			itemGivenProgress[itemIndex] = math.min(1, progress + deltaTime / 2000)
		end
	end
end

function renderKalendar()
	textureUsed[1] = true
	if textureReady[1] then
		textureLoaders[1]()
	end
	dxDrawImage(screenWidth / 2 - 660, screenHeight / 2 - 500, 1320, 1000, textures[1])
	
	local startX = 116
	local startY = 234
	for col = 0, 5, 1 do
		for row = 1, 4, 1 do
			local itemX = screenWidth / 2 - 660 + startX + col * 185
			local itemY = screenHeight / 2 - 500 + calendarPositions[row]
			textureUsed[0] = true
			if textureReady[0] then
				textureLoaders[0]()
			end
			dxDrawImage(itemX - 10, itemY - 10, 180, 158, textures[0])
			
			local itemIndex = (row - 1) * 6 + col + 1
			local openProgress = calendarItems[itemIndex] and itemOpenProgress[itemIndex]
			if openProgress and 0 < openProgress then
				local givenProgress = 0
				if itemGivenProgress[itemIndex] then
					givenProgress = getEasingValue(itemGivenProgress[itemIndex], "OutQuad")
				end
				local itemSize = 36 * (1 + givenProgress)
				local itemAlpha = 255 * (1 - givenProgress)
				dxDrawText(itemNames[itemIndex], itemX + 12, itemY + 69 + 18, itemX + 160 - 12, itemY + 130, tocolor(100, 75, 30), fontScale, font, "center", "center", false, true)
				dxDrawImageSection(itemX + 80 - 17, itemY + 1 + 69 - 17, 34, 34, col * 34, (row - 1) * 34, 34, 34, itemShader)
				dxDrawImage(itemX + 80 - itemSize / 2, itemY + 1 + 69 - itemSize / 2, itemSize, itemSize, ":sItems/" .. sightexports.sItems:getItemPic(calendarItems[itemIndex]), 0, 0, 0, tocolor(255, 255, 255, itemAlpha))
			end
		end
	end
	
	textureUsed[1] = true
	if textureReady[1] then
		textureLoaders[1]()
	end
	dxDrawImage(screenWidth / 2 - 660, screenHeight / 2 - 500, 1320, 1000, textures[1])
	
	local newHoveredItem = false
	local cursorX, cursorY = getCursorPosition()
	if cursorX then
		cursorY = cursorY * screenHeight
		cursorX = cursorX * screenWidth
	end
	
	for col = 0, 5, 1 do
		for row = 1, 4, 1 do
			local itemX = screenWidth / 2 - 660 + startX + col * 185
			local itemY = screenHeight / 2 - 500 + calendarPositions[row]
			local itemIndex = (row - 1) * 6 + col + 1
			local openProgress = calendarItems[itemIndex] and itemOpenProgress[itemIndex]
			if openProgress and 0 < openProgress then
				local rotationOffset = math.sin(openProgress * math.pi * 0.535) * 10
				local cosValue = math.cos(openProgress * math.pi * 0.535)
				textureUsed[2] = true
				if textureReady[2] then
					textureLoaders[2]()
				end
				local doorTexture = nil
				if cosValue < 0 then
					doorTexture = textures[2]
				else
					doorTexture = getDynamicTexture("files/" .. (row - 1) * 6 + col + 1 .. ".dds")
				end
				dxDrawMaterialPrimitive("trianglefan", doorTexture, false, {
					itemX,
					itemY,
					0,
					0
				}, {
					itemX + 160 * cosValue,
					itemY - rotationOffset,
					1,
					0
				}, {
					itemX + 160 * cosValue,
					itemY + 138 + rotationOffset,
					1,
					1
				}, {
					itemX,
					itemY + 138,
					0,
					1
				})
				if 1 <= openProgress and not itemGivenProgress[itemIndex] and cursorX and itemX <= cursorX and itemY <= cursorY and cursorX <= itemX + 160 and cursorY <= itemY + 138 then
					newHoveredItem = itemIndex
				end
			else
				dxDrawImage(itemX, itemY, 160, 138, getDynamicTexture("files/" .. (row - 1) * 6 + col + 1 .. ".dds"))
				if calendarItems[itemIndex] and cursorX and itemX <= cursorX and itemY <= cursorY and cursorX <= itemX + 160 and cursorY <= itemY + 138 then
					newHoveredItem = itemIndex
				end
			end
		end
	end
	
	if draggedItem then
		if getKeyState("mouse1") and cursorX and itemOpenProgress[draggedItem] < 1 then
			setItemOpened(draggedItem, math.min(1, math.max(itemOpenProgress[draggedItem], (dragStartX - cursorX) / 160)))
		else
			draggedItem = false
			hoveredItem = false
			sightexports.sGui:setCursorType("normal")
		end
	elseif newHoveredItem ~= hoveredItem then
		hoveredItem = newHoveredItem
		local sGui = sightexports.sGui
		local cursorType = hoveredItem
		if cursorType then
			cursorType = "link" or "normal"
		end
		sGui:setCursorType(cursorType)
	end
end