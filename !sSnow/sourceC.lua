local createShader = dxCreateShader
local startCheckSnow

local function decodeData(encodedStr, keyChar, positionChar)
    if not encodedStr or not keyChar or not positionChar then
        return nil
    end

    local decoded = decodeString("base64", encodedStr)

    local key = utf8.byte(keyChar)
    local position = math.floor(utf8.byte(positionChar) / 2)

    local result = ""
    local length = utf8.len(decoded)
    local counter = 1

    for i = 1, length do
        if counter == position then
            key = utf8.byte(utf8.sub(decoded, i, i))
            counter = 1
        else
            counter = counter + 1
            local charCode = utf8.byte(utf8.sub(decoded, i, i))
            result = result .. utf8.char(bitXor(charCode, key))
        end
    end

    return result
end


local function loadDecodedShader(shaderCode, arg2, arg3, arg4, arg5)
    local processedCode = ""
    local codeLength = utf8.len(shaderCode)

    local keyChar = nil
    local positionChar = nil
    local encodedBlock = nil

    for i = 1, codeLength do
        local char = utf8.sub(shaderCode, i, i)

        if char == "ö" or char == "ü" or char == "ó" or char == "ő" or char == "ú" or char == "é" or char == "á" or char == "ű"
        or char == "Ö" or char == "Ü" or char == "Ó" or char == "Ő" or char == "Ú" or char == "Á" or char == "Ű" or char == "É" then
            if encodedBlock then
                processedCode = processedCode .. decodeData(encodedBlock, keyChar, positionChar)
                encodedBlock = nil
                keyChar = nil
                positionChar = nil
            else
                encodedBlock = ""
            end

        elseif encodedBlock then
            if not keyChar then
                keyChar = char
            elseif not positionChar then
                positionChar = char
            else
                encodedBlock = encodedBlock .. char
            end
        else
            processedCode = processedCode .. char
        end
    end

    local shader = createShader(processedCode, arg2, arg3, arg4, arg5)
    if not shader then
        shader = createShader(snowGroundShader, arg2, arg3, arg4, arg5)
    end
    
    processedCode = nil
    collectgarbage("collect")
    return shader
end

local function debugLoadDecodedShader(shaderCode, arg2, arg3, arg4, arg5)
    local processedCode = ""
    local codeLength = utf8.len(shaderCode)

    local keyChar = nil
    local positionChar = nil
    local encodedBlock = nil

    for i = 1, codeLength do
        local char = utf8.sub(shaderCode, i, i)

        if char == "ö" or char == "ü" or char == "ó" or char == "ő" or char == "ú" or char == "é" or char == "á" or char == "ű"
        or char == "Ö" or char == "Ü" or char == "Ó" or char == "Ő" or char == "Ú" or char == "Á" or char == "Ű" or char == "É" then
            if encodedBlock then
                processedCode = processedCode .. decodeData(encodedBlock, keyChar, positionChar)
                encodedBlock = nil
                keyChar = nil
                positionChar = nil
            else
                encodedBlock = ""
            end

        elseif encodedBlock then
            if not keyChar then
                keyChar = char
            elseif not positionChar then
                positionChar = char
            else
                encodedBlock = encodedBlock .. char
            end
        else
            processedCode = processedCode .. char
        end
    end

    local shader = createShader(processedCode, arg2, arg3, arg4, arg5)
    return shader
end

local sightexports = {
    sWeather   = false,
    sDynasky   = false,
    sPattach   = false,
    sGui       = false,
    sModloader = false,
}

local function updateSightExports()
    for resourceName in pairs(sightexports) do
        local res = getResourceFromName(resourceName)
        if res and getResourceState(res) == "running" then
            sightexports[resourceName] = exports[resourceName]
        else
            sightexports[resourceName] = false
        end
    end
end

updateSightExports()

if triggerServerEvent then
    addEventHandler(
        "onClientResourceStart",
        getRootElement(),
        updateSightExports,
        true,
        "high+9999999999"
    )
end

if triggerClientEvent then
    addEventHandler(
        "onResourceStart",
        getRootElement(),
        updateSightExports,
        true,
        "high+9999999999"
    )
end


local preRenderActive = false
local textures = {}
local readyFlags = { [0] = true, [1] = true, [2] = true }
local unloadFlags = {}
local unloadTimers = {}
local textureLoaders = {}

local function textureManager()
    local now = getTickCount()

    for i = 0, 2 do
        if unloadFlags[i] then
            unloadFlags[i] = false
            unloadTimers[i] = false

        elseif textures[i] then
            if unloadTimers[i] then
                if unloadTimers[i] <= now then
                    if isElement(textures[i]) then
                        destroyElement(textures[i])
                    end
                    textures[i] = nil
                    unloadTimers[i] = false
                    readyFlags[i] = true
                    return
                end
            else
                unloadTimers[i] = now + 5000
            end
        else
            readyFlags[i] = true
        end
    end

    if readyFlags[0] and readyFlags[1] and readyFlags[2] then
        preRenderActive = false
        removeEventHandler("onClientPreRender", getRootElement(), textureManager)
    end
end

textureLoaders[0] = function()
    if not isElement(textures[0]) then
        readyFlags[0] = false
        textures[0] = dxCreateTexture("files/tyre.dds", "argb", true)
    end
    if not preRenderActive then
        preRenderActive = true
        addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
    end
end

textureLoaders[1] = function()
    if not isElement(textures[1]) then
        readyFlags[1] = false
        textures[1] = dxCreateTexture("files/snow_particle.dds", "argb", true)
    end
    if not preRenderActive then
        preRenderActive = true
        addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
    end
end

textureLoaders[2] = function()
    if not isElement(textures[2]) then
        readyFlags[2] = false
        textures[2] = dxCreateTexture("files/icevign.dds", "argb", true)
    end
    if not preRenderActive then
        preRenderActive = true
        addEventHandler("onClientPreRender", getRootElement(), textureManager, true, "high+999999999")
    end
end


local dynImageActive = false
local dynImageVisible = false

seelangDynImage = {}

local imageTextures = {}
local imageStates = {}
local imageTimers = {}
local imageExtra = {}

local someTempVar = nil

function updateDynamicImages()
    local now = getTickCount()
    dynImageVisible = true
    local allEmpty = true

    for path in pairs(seelangDynImage) do
        allEmpty = false
        if imageTimers[path] and imageTimers[path] <= now then
            if isElement(seelangDynImage[path]) then
                destroyElement(seelangDynImage[path])
            end
            seelangDynImage[path] = nil
            imageTextures[path] = nil
            imageStates[path] = nil
            imageTimers[path] = nil
            break
        elseif not imageQueue[path] then
            imageTimers[path] = now + 5000
        end
    end

    for path in pairs(imageQueue) do
        if not seelangDynImage[path] and dynImageVisible then
            dynImageVisible = false
            seelangDynImage[path] = dxCreateTexture(path, imageTextures[path], imageStates[path])
        end
        imageQueue[path] = nil
        imageTimers[path] = nil
        allEmpty = false
    end

    if allEmpty then
        removeEventHandler("onClientPreRender", getRootElement(), updateDynamicImages)
        dynImageActive = false
    end
end


local function createOrQueueDynamicTexture(path, textureFormat, createFlags)
    if not dynImageActive then
        dynImageActive = true
        addEventHandler("onClientPreRender", getRootElement(), updateDynamicImages, true, "high+999999999")
    end
    if not seelangDynImage[path] then
        seelangDynImage[path] = dxCreateTexture(path, textureFormat, createFlags)
    end
    imageTextures[path] = textureFormat
    imageQueue[path] = true
    return seelangDynImage[path]
end


local startCheckSnow
local snowCheckStarted = false

local function tryStartSnowCheck()
    if not snowCheckStarted then
        local dynaskyRes = getResourceFromName("sDynasky")
        local weatherRes = getResourceFromName("sWeather")
        if dynaskyRes and weatherRes 
           and getResourceState(dynaskyRes) == "running" 
           and getResourceState(weatherRes) == "running" then
            startCheckSnow()
            snowCheckStarted = true
            if getElementData(localPlayer, "loggedIn") then
                setTimer(function()
                    checkPlayerInSnow()
                    if inSnow then
                        enableGroundSnow()
                        toggleSnowRendering(true, "high+9999999")
                        toggleParticleRendering(true, "high+9999999")
                        toggleVignetteRendering(true, "high+9999999")
                    end
                end, 1000, 1)
            end
        end
    end
end

if triggerServerEvent then
    addEventHandler("onClientResourceStart", getRootElement(), tryStartSnowCheck)
end
if triggerClientEvent then
    addEventHandler("onResourceStart", getRootElement(), tryStartSnowCheck)
end


local function onModloaderLoaded()
  snowmanListener()
end

addEventHandler("modloaderLoaded", getRootElement(), onModloaderLoaded)

local someVar1 = nil
local someVar2 = nil

if getElementData(localPlayer, "loggedIn") or (r3_0.sModloader and r3_0.sModloader:isModloaderLoaded()) then
  addEventHandler("onClientResourceStart", getResourceRootElement(), onModloaderLoaded)
end


local snowballRenderingActive = false

local function toggleSnowballRendering(enable, priority)
  local shouldEnable = not enable and true or false
  shouldEnable = not enable

  if shouldEnable ~= snowballRenderingActive then
    snowballRenderingActive = shouldEnable
    if shouldEnable then
      addEventHandler("onClientPreRender", getRootElement(), preRenderSnowball, true, priority)
    else
      removeEventHandler("onClientPreRender", getRootElement(), preRenderSnowball)
    end
  end
end


local vignetteRenderingActive = false

local function toggleVignetteRendering(enable, priority)
  if enable ~= vignetteRenderingActive then
    vignetteRenderingActive = enable
    if enable then
      addEventHandler("onClientRender", getRootElement(), renderVignette, true, priority)
    else
      removeEventHandler("onClientRender", getRootElement(), renderVignette)
    end
  end
end


local snowRenderingActive = false

local function toggleSnowRendering(enable, priority)
  if enable ~= snowRenderingActive then
    snowRenderingActive = enable
    if enable then
      addEventHandler("onClientPreRender", getRootElement(), preRenderSnow, true, priority)
    else
      removeEventHandler("onClientPreRender", getRootElement(), preRenderSnow)
    end
  end
end

local particleRenderingActive = false
local function toggleParticleRendering(enable, priority)
  if enable then
    enable = false
  else
    enable = true
  end
  if enable ~= particleRenderingActive then
    particleRenderingActive = enable
    if enable then
      addEventHandler("onClientPreRender", getRootElement(), preRenderParticles, true, priority)
    else
      removeEventHandler("onClientPreRender", getRootElement(), preRenderParticles)
    end
  end
end

local screenWidth, screenHeight = guiGetScreenSize()
local textureReplaceShader = " texture ReplacedTexture; technique TextureChange { pass P0 { Texture[0] = ReplacedTexture; } }; "
local snowGroundShader = "#define GENERATE_NORMALS\n#include \"files/mta-helper.fx\"\n texture sNoiseTexture; float sFadeStart = 10; float sFadeEnd = 80; sampler Sampler0 = sampler_state { Texture = (gTexture0); }; sampler3D SamplerNoise = sampler_state { Texture = (sNoiseTexture); MAGFILTER = LINEAR; MINFILTER = LINEAR; MIPFILTER = LINEAR; MIPMAPLODBIAS = 0.000000; }; struct VSInput { float3 Position : POSITION0; float3 Normal : NORMAL0; float4 Diffuse : COLOR0; float2 TexCoord : TEXCOORD0; }; struct PSInput { float4 Position : POSITION0; float4 Diffuse : COLOR0; float2 TexCoord : TEXCOORD0; float2 NoiseCoord : TEXCOORD1; float DistFade : TEXCOORD3; }; PSInput VertexShaderFunction(VSInput VS) { PSInput PS = (PSInput)0; MTAFixUpNormal( VS.Normal ); PS.Position = MTACalcScreenPosition ( VS.Position ); PS.TexCoord = VS.TexCoord; PS.Diffuse = MTACalcGTABuildingDiffuse( VS.Diffuse ); float DistanceFromCamera = MTACalcCameraDistance( gCameraPosition, MTACalcWorldPosition( VS.Position ) ); PS.DistFade = MTAUnlerp ( sFadeEnd, sFadeStart, DistanceFromCamera ); float3 WorldNormal = MTACalcWorldNormal( VS.Normal ); PS.DistFade *= WorldNormal.z; float3 WorldPos = MTACalcWorldPosition( VS.Position ); PS.NoiseCoord.x = WorldPos.x / 48; PS.NoiseCoord.y = WorldPos.y / 48; return PS; } float4 PixelShaderFunction(PSInput PS) : COLOR0 { float4 texel = tex2D(Sampler0, PS.TexCoord); float3 texelNoise = tex3D(SamplerNoise, float3(PS.NoiseCoord.xy,1)).rgb; float4 texelSnow = texel.g * 2 + 0.4; float distFade = saturate( PS.DistFade.x ); float amount = texelNoise.y * texelNoise.y * 3; amount *= distFade; float4 finalColor = lerp( texel, texelSnow, amount ); finalColor = finalColor * PS.Diffuse; finalColor.a = texel.a * PS.Diffuse.a; return finalColor; } technique snowground { pass P0 { VertexShader = compile vs_2_0 VertexShaderFunction(); PixelShader = compile ps_2_0 PixelShaderFunction(); } } technique fallback { pass P0 { } } "
local snowTreeShader = "#include \"files/mta-helper.fx\"\n texture sNoiseTexture; sampler Sampler0 = sampler_state { Texture = (gTexture0); }; sampler3D SamplerNoise = sampler_state { Texture = (sNoiseTexture); MAGFILTER = LINEAR; MINFILTER = LINEAR; MIPFILTER = LINEAR; MIPMAPLODBIAS = 0.000000; }; struct VSInput { float3 Position : POSITION0; float3 Normal : NORMAL0; float4 Diffuse : COLOR0; float2 TexCoord : TEXCOORD0; }; struct PSInput { float4 Position : POSITION0; float4 Diffuse : COLOR0; float2 TexCoord : TEXCOORD0; float2 NoiseCoord : TEXCOORD1; }; PSInput VertexShaderFunction(VSInput VS) { PSInput PS = (PSInput)0; MTAFixUpNormal( VS.Normal ); PS.Position = MTACalcScreenPosition ( VS.Position ); PS.TexCoord = VS.TexCoord; PS.Diffuse = MTACalcGTABuildingDiffuse( VS.Diffuse ); float3 WorldPos = MTACalcWorldPosition( VS.Position ); PS.NoiseCoord.x = WorldPos.x / 48; PS.NoiseCoord.y = WorldPos.y / 48; return PS; } float4 PixelShaderFunction(PSInput PS) : COLOR0 { float4 texel = tex2D(Sampler0, PS.TexCoord); float3 texelNoise = tex3D(SamplerNoise, float3(PS.NoiseCoord.xy,1)).rgb; float4 texelSnow = texel.g * 2; float amount = texelNoise.y * texelNoise.y * 3; float4 finalColor = lerp( texel, texelSnow, amount ); finalColor = finalColor * PS.Diffuse; finalColor.a = texel.a * PS.Diffuse.a; return finalColor; } technique snowtrees { pass P0 { VertexShader = compile vs_2_0 VertexShaderFunction(); PixelShader = compile ps_2_0 PixelShaderFunction(); } } technique fallback { pass P0 { } } "
local encodedShaderData = "óqlUhgfEh0EFRRRUxcYHRQCXhwFEFwZFB0BFANfFwlTfHtRBRQJBQQDFFECPx4YAhQlFAkFBAM1UA4VRlRYRVlQRxVmVFhFWVBHBRUIFUZUWEVZUEdqRkFUQVAVThVhUE1BQEdQFQgVHVJhUE1IPD06LXhhc2g1c2g7KSU4JC06ewxoGyklOCQtOgYnITstaHVoOyklOCQtOhc7PCk8LWgzaBw2U05CQ0RTFgsWHkv4WV9FU2JTTkJDRFMfDRZ7d3Fwf3pic2QWCxZ6f3hzd2QNFnt/eHB/emJZHAt5ZHkVEBccGAtieRQQCR8QFQ0cC3lkeRUQFxwYC2J5FBAJFBgJFRYdGxAYCnlkeWl3aWlRYWFhYWpxLGpxIiUjJDIlcQcCGD8hJCVxKnE3PT4wJWJxAT4iOCU4Pj9xa3EBHgIYBRgeH2FoU0gOBAcJHFtIJgcaBQkESFJIJic6JSkkWFNIDgQHCRxcSCwBDg4dGw1IUkgrJyQnOlhTSA5OIiEvOnxuGis2DSEhPCpudG4aCxYNAQEcCn51bjN1bj06PDstOm4eHQcgPjs6bjVuKCIhLzpBdWERLjIoNSguL2F7YREOEggVCA4PcXphJy0uIDV1YQUoJyc0MiRhe2ECDg0OE3F6YSctLiBOOnxuGis2DSEhPCpudG4aCxYNAQEcCn51bigiIS86fG4AISc9Kw0hITwqbnRuGgsWDQEBHApxQEpRDEpRISI4HwEEBVEnFAMFFAkiGRAVFAM3BB8SBRgeH1knIjgfAQQFUSciWFEKUSEiOB9nFxITRzc0R1pHTzc0LgkXEhNOV1xHKjMmIQ4fMhcpCBUKBgtPRzE0SSkIFQoGC0dOXEc3NEloOAcbARwBBwZIVUglPCkrCQQLOwsaDQ0GOAcbARwBBwZIQEg+O0Y4BxsBHAEHBkhBU0g4O0ZGEiM+BSkpNCJme2YQFWgSIz4FKSk0In1mFhVoAi8gIDM1I2Z7ZgsSBwUnKiUBEgcEMy8qIi9oBg8sAQ4OHRsNQEg+O0YsAQ4OHRsNSEFTSA4EBwkcW0g/BxoEDDgHG0hVSCU8KSsJBAs/BxppBQ05BhoAHQAGB0FJPzpHOQYaAB0ABgdJQFJJOTpHJwYAGgwqBgYbDUcRSVRJPgYbBQ05BhplSx1FSkVRXV5FNTZLKwoMFgAmCgoXAUscRVhFMgoXCQE1ChZLHEVKRVFdXkUXABEQFwtFNTZBemE8YSctLiA1dWERKDkkLRIpICUkMwc0LyI1KC4vaRESCC8xNDVhERJoYXthAg4NDhNxYTpEZCIoKyUwcGQwITwhKGR5ZDAhPHYAbBclKTQoITZ0aGQUF2oQITwHKys2IG1/ZCIoKyUwd2QxRVRJVF1/XlhCVBEMEUVUSQJ1GWJQXEFdVEN/XlhCVB0RV11eUEUCGWFiH39eWEJUcl5eQ1UxH0lIHQAYGB9DVlMKEVddXlBFBRFFVElUXWJfXkYRDBFFVElUXR9WERsRAxEaEQEfAwoRV101WlRBFVRYWkBbQRUIFUFQTVBZe1pcRlAbTBUfFUFQTVBZe1pcRlAbTBUfFQYOFVNZWlRBARVwFhkeERwzHxwfAlBNUBwVAgBYUAQVCBUcXFAEFQgVHCMeHwdcUBEdHwUeBFBZS1AWGR4RHDNKJSYlOGp3aiwjJCsmCSUmJThqYGoaGWQOIywsPzkvcWosIyQrJgklJiU4ZCtqd2o+LzIvJmQ0VRQeFGRnGnBdUlJBR1EaVQ8URlFAQUZaFFJdWlVYd1tYW0YPFEkUQFFXXFpdRUFRFEdaW0NaLig/Pyl6IXoqOykpegpqeiF6DD8oLj8iCTI7Pj8oemd6OTU3KjM2P3osKQVoBWp6DD8oLj9ZIQoxOD08Kx8sNzotMDY3cXBieQkwITw1CjE4PTwreWR5OjY0KTA1PHkpKgZrBml5CTAhPDUyYVpTVldAdEdcUUZbXVwaGwkSTxJPEkZXUVpcW0NHVxJUU15eUFNRWRJJEkJTQUESYgISSRJ6B1oHWg==ó"
local snowParticles = {}
local playerX, playerY, playerZ = getElementPosition(localPlayer)
local cameraTargetX = playerX
local cameraTargetY = playerY

local snowTextureCache = {}

function getSnowTexture(texturePath)
    if not snowTextureCache[texturePath] then
        snowTextureCache[texturePath] = dxCreateTexture(texturePath, "argb", true)
    end
    return snowTextureCache[texturePath]
end

function spawnSnow(velocityX, velocityY, velocityZ, spawnZ)
  local angle = math.pi * 2 * math.random()
  local radius = math.random() * 30
  table.insert(snowParticles, {
    cameraTargetX + math.cos(angle) * radius + velocityX * 2,
    cameraTargetY + math.sin(angle) * radius + velocityY * 2,
    spawnZ + velocityZ * 2,
    (1 + math.random()) * 0.025,
    math.random(1, 4),
    (1 + math.random()) * 0.75,
    0,
    math.cos(math.pi * 2 * math.random()) * (math.random() * 0.5 + 1),
    -math.sin((math.pi * 2 * math.random())) * (math.random() * 0.5 + 1),
    0,
    (1 + math.random()) * 4,
    math.random() * 0.5 + 0.5
  })
end

local snowMultiplier = 1
local maxSnowParticles = math.floor(600 * snowMultiplier + 0.5)

function setSnowMultiplier(multiplier)
  snowMultiplier = multiplier / 100
  maxSnowParticles = math.floor(600 * snowMultiplier + 0.5)
end

function getSnowMultiplier()
  return snowMultiplier * 100
end

local wheelComponents = {
  "wheel_lf_dummy",
  "wheel_lb_dummy",
  "wheel_rf_dummy",
  "wheel_rb_dummy"
}

local snowColorR = 255
local snowColorG = 255
local snowColorB = 255

function preRenderSnow(deltaTime)
  local hour, minute = getTime()
  hour = math.abs((hour + minute / 60 - 12)) / 12
  snowColorB = 255 - hour * 90
  snowColorG = 255 - hour * 100
  snowColorR = 255 - hour * 100
  
  playerX, playerY, playerZ = getElementPosition(localPlayer)
  local velocityX, velocityY, velocityZ = getElementVelocity(localPlayer)
  local shouldSpawnSnow = inSnow
  
  if shouldSpawnSnow then
    shouldSpawnSnow = maxSnowParticles
    if shouldSpawnSnow > 0 then
      shouldSpawnSnow = isLineOfSightClear(playerX, playerY, playerZ, playerX, playerY, playerZ + 10, true, false, false, true, false, true, false, localPlayer)
    else
      shouldSpawnSnow = false
    end
  end
  
  if #snowParticles > 0 then
    local cameraX, cameraY, cameraZ, lookAtX, lookAtY, lookAtZ = getCameraMatrix()
    local directionX = lookAtX - cameraX
    local directionY = lookAtY - cameraY
    local directionLength = math.sqrt(directionX * directionX + directionY * directionY)
    
    if directionLength > 0 then
      cameraTargetY = playerY + directionY / directionLength * 30 / 4
      cameraTargetX = playerX + directionX / directionLength * 30 / 4
    else
      cameraTargetX = playerX
      cameraTargetY = playerY
    end
    
    local worldX1, worldY1, worldZ1 = getWorldFromScreenPosition(screenWidth / 2, 0, 128)
    local worldX2, worldY2, worldZ2 = getWorldFromScreenPosition(screenWidth / 2, screenHeight / 2, 128)
    worldX1 = worldX2 - worldX1
    worldY1 = worldY2 - worldY1
    worldZ1 = worldZ2 - worldZ1
    local worldLength = math.sqrt((worldX1 * worldX1 + worldY1 * worldY1 + worldZ1 * worldZ1)) * 2
    worldX1 = -worldX1 / worldLength
    worldY1 = -worldY1 / worldLength
    worldZ1 = -worldZ1 / worldLength
    
    for i = #snowParticles, 1, -1 do
      local particleX, particleY, particleZ, size, textureIndex, fallSpeed, alpha, windX, windY, time, swayAmount, opacity = unpack(snowParticles[i])
      snowParticles[i][3] = snowParticles[i][3] - fallSpeed * deltaTime / 1000
      
      if alpha < 1 then
        snowParticles[i][7] = math.min(1, snowParticles[i][7] + fallSpeed * 2 * deltaTime / 1000)
      end
      
      snowParticles[i][10] = snowParticles[i][10] + 1 * deltaTime / 1000
      time = math.cos(time) / swayAmount
      particleX = particleX + windX * time
      particleY = particleY + windY * time
      
      if snowParticles[i][3] < playerZ - 2.5 then
        table.remove(snowParticles, i)
        if shouldSpawnSnow then
          spawnSnow(velocityX, velocityY, velocityZ, playerZ + 10)
        end
      elseif playerZ + 10 < snowParticles[i][3] then
        table.remove(snowParticles, i)
        if shouldSpawnSnow then
          spawnSnow(velocityX, velocityY, velocityZ, playerZ + 10 * math.random())
        end
      elseif getDistanceBetweenPoints2D(particleX, particleY, cameraTargetX, cameraTargetY) > 30 then
        table.remove(snowParticles, i)
        if shouldSpawnSnow then
          spawnSnow(velocityX, velocityY, velocityZ, particleZ)
        end
      else
        dxDrawMaterialLine3D(particleX + worldX1 * size, particleY + worldY1 * size, particleZ + worldZ1 * size, particleX - worldX1 * size, particleY - worldY1 * size, particleZ - worldZ1 * size, getSnowTexture("files/" .. textureIndex .. ".dds"), size, tocolor(255, 255, 255, 255 * alpha * opacity))
      end
    end
  end
  
  if #snowParticles < maxSnowParticles and shouldSpawnSnow then
    spawnSnow(velocityX, velocityY, velocityZ, playerZ + 10 * math.random())
  elseif maxSnowParticles < #snowParticles then
    table.remove(snowParticles, math.random(1, #snowParticles))
  end
  
  local vehicles = getElementsByType("vehicle", getRootElement(), true)
  for i = 1, #vehicles, 1 do
    local vehicle = vehicles[i]
    if isElementOnScreen(vehicle) and getVehicleEngineState(vehicle) and getVehicleType(vehicle) == "Automobile" then
      local vehicleX, vehicleY = getElementPosition(vehicle)
      if getDistanceBetweenPoints2D(playerX, playerY, vehicleX, vehicleY) < 100 then
        local rotX, rotY, rotZ = getElementRotation(vehicle)
        rotZ = math.rad(rotZ)
        local particleVelX = math.sin(rotZ) * 2 + math.random() * 2 - 1
        local particleVelY = -math.cos(rotZ) * 2 + math.random() * 2 - 1
        local particleVelZ = 0.4 + math.random() * 2 - 1
        
        for wheelIndex = 1, #wheelComponents, 1 do
          local frictionState = getVehicleWheelFrictionState(vehicle, wheelIndex - 1)
          if 0 < frictionState and frictionState ~= 3 then
            local wheelX, wheelY, wheelZ = getVehicleComponentPosition(vehicle, wheelComponents[wheelIndex], "world")
            if wheelX then
              spawnParticle(wheelX, wheelY, wheelZ - 0.25, particleVelX, particleVelY, particleVelZ, 500, 200, 0.25, 1.5)
            end
          end
        end
      end
    end
  end
end

local particles = {}

function spawnParticle(x, y, z, velocityX, velocityY, velocityZ, lifetime, alpha, size, opacity)
  table.insert(particles, {
    x,
    y,
    z,
    velocityX,
    velocityY,
    velocityZ,
    getTickCount(),
    lifetime,
    snowColorR,
    snowColorG,
    snowColorB,
    alpha,
    size,
    opacity
  })
  toggleParticleRendering(true)
end

function preRenderParticles(deltaTime)
  local currentTime = getTickCount()
  if #particles > 0 then
    local worldX1, worldY1, worldZ1 = getWorldFromScreenPosition(screenWidth / 2, 0, 128)
    local worldX2, worldY2, worldZ2 = getWorldFromScreenPosition(screenWidth / 2, screenHeight / 2, 128)
    worldX1 = worldX2 - worldX1
    worldY1 = worldY2 - worldY1
    worldZ1 = worldZ2 - worldZ1
    local worldLength = math.sqrt((worldX1 * worldX1 + worldY1 * worldY1 + worldZ1 * worldZ1)) * 2
    worldX1 = -worldX1 / worldLength
    worldY1 = -worldY1 / worldLength
    worldZ1 = -worldZ1 / worldLength
    
    for i = #particles, 1, -1 do
      local particle = particles[i]
      if particle then
        particle[1] = particle[1] + particle[4] * deltaTime / 1000
        particle[2] = particle[2] + particle[5] * deltaTime / 1000
        particle[3] = particle[3] + particle[6] * deltaTime / 1000
        
        local fadeIn = (currentTime - particle[7]) / 50
        if fadeIn > 1 then
          fadeIn = 1
        end
        
        if particle[8] < currentTime - particle[7] then
          fadeIn = 1 - (currentTime - particle[7] + particle[8]) / 600
          if fadeIn < 0 then
            fadeIn = 0
            table.remove(particles, i)
          end
        end
        
        particle[13] = particle[13] + particle[14] * deltaTime / 1000
        local animFrame = math.floor(particle[13] * 250 % 16)
        local frameX = animFrame % 4
        local frameY = math.floor(animFrame / 4)
        
        unloadFlags[1] = true
        if readyFlags[1] then
          textureLoaders[1]()
        end
        
        dxDrawMaterialLine3D(
          particle[1] + worldX1 * particle[13], 
          particle[2] + worldY1 * particle[13], 
          particle[3] + worldZ1 * particle[13], 
          particle[1] - worldX1 * particle[13], 
          particle[2] - worldY1 * particle[13], 
          particle[3] - worldZ1 * particle[13], 
          textures[1], 
          particle[13], 
          tocolor(particle[9], particle[10], particle[11], particle[12] * fadeIn)
        )
      end
    end
  else
    toggleParticleRendering(true)
  end
end

local maxShaderDistance = 300

local treeTextures = {
  "sm_des_bush*",
  "*tree*",
  "*ivy*",
  "*pine*",
  "veg_*",
  "*largefur*",
  "hazelbr*",
  "weeelm",
  "*branch*",
  "cypress*",
  "*bark*",
  "gen_log",
  "trunk5",
  "bchamae",
  "vegaspalm01_128",
  "planta256",
  "sm_josh_leaf",
  "kbtree4_test",
  "trunk3",
  "newtreeleaves128",
  "ashbrnch",
  "pinelo128",
  "tree19mi",
  "lod_largefurs07",
  "veg_largefurs05",
  "veg_largefurs06",
  "fuzzyplant256",
  "foliage256",
  "cypress1",
  "cypress2",
  "kuka_nagy",
  "*hedge*",
  "aamanbev96x",
  "soveny",
  "cobbles_kb_256",
  "beachwalkway",
  "pier69_ground1",
  "phoneboxmiami",
  "fence1",
  "pierplanks_128",
  "*kresz*",
  "CJ_HAY",
  "cj_hay2",
  "oakleaf1",
  "oakleaf2",
  "pinebranch2"
}

local groundTextures = {
  "sm_des_bush*",
  "*tree*",
  "*ivy*",
  "*pine*",
  "veg_*",
  "*largefur*",
  "hazelbr*",
  "weeelm",
  "*branch*",
  "cypress*",
  "*bark*",
  "gen_log",
  "trunk5",
  "bchamae",
  "vegaspalm01_128"
}

local objectTextures = {
  "planta256",
  "sm_josh_leaf",
  "kbtree4_test",
  "trunk3",
  "newtreeleaves128",
  "ashbrnch",
  "pinelo128",
  "tree19mi",
  "lod_largefurs07",
  "veg_largefurs05",
  "veg_largefurs06",
  "fuzzyplant256",
  "foliage256",
  "cypress1",
  "cypress2",
  "oakleaf1",
  "oakleaf2",
  "pinebranch2",
  "pershing_metal",
  "metatelepole1",
  "telepole2128",
  "hangingwires2",
  "telewireslong",
  "telewires_law",
  "v4_billboard_metal",
  "CJ_SLATEDWOOD",
  "CJ_GREENWOOD",
  "compfence2_LAe",
  "CJ_W_wood",
  "telepole128",
  "v4_frend",
  "bollard",
  "bollard2",
  "v4_tarp01",
  "v4_tarp02",
  "tarp_white",
  "v4_trashcan1",
  "v4_trashcan2",
  "v4_trashcan3",
  "v4_trashcan4",
  "sw_roadsign",
  "banding8_64",
  "ws_goldengate1",
  "ws_goldengate2",
  "ws_goldengate4",
  "ws_goldengate5",
  "v4_drain_decals1",
  "v4_concretecracks_alpha",
  "v4_concrete_drain",
  "v4_concrete_overlay1",
  "v4_walloverlay1",
  "aroofbit*",
  "cheerybox03",
  "CJ_GALVANISED_247",
  "247_cartreturn",
  "vgspawnroof01_128",
  "v4_seeburger_blackpanel",
  "v4_seeburger_wood",
  "pershing_wood",
  "ws_corr_2_plain_blue",
  "ws_corr_2_plain_blue2",
  "ws_corr_2_plain_red",
  "ws_corr_2_plain_white",
  "ws_corr_2_plain_black",
  "ws_corr_2_plain_rusty",
  "ws_corr_2_plain_rusty2",
  "rbs1_patesz",
  "rbs2_patesz",
  "rbs3_patesz",
  "rbs3_white_patesz",
  "rbs4_patesz",
  "rbs5_patesz",
  "rbs6_patesz",
  "rbs7_patesz",
  "rbs8_patesz",
  "rbs9_patesz",
  "rbs10",
  "ws_redwall2_top",
  "billboards2",
  "billboards22",
  "seering_track_trim",
  "seering_blacktyre",
  "seering_whitetyre",
  "seering_redtyre",
  "seering_redtyre2",
  "seering_track_trim",
  "kresz_base",
  "policetape",
  "rbs_redwhitearrows",
  "rbs_redwhitestrips",
  "sanpedock5",
  "warehousewindow_patesz",
  "LASLACMA1",
  "Was_side",
  "bbback",
  "iron",
  "billdetaily",
  "BBoardBack",
  "lasdkcrtgr1",
  "lasdkcrtgr11",
  "lasdkcrtgr111",
  "lasdkcrtgr1111",
  "lasdkcrtgr1s",
  "lasdkcrtgr1ss",
  "lasdkcrtgr1sss",
  "lasdkcrtgr1ssss",
  "desbarlas",
  "CJ_GREENMETAL",
  "bus shelter",
  "sm_Agave_1",
  "sm_Agave_2",
  "sm_minipalm1",
  "plantb256",
  "lampost_16clr"
}

local groundSnowEnabled = false

function enableGroundSnow()
  snowShader = loadDecodedShader(snowGroundShader, 0, maxShaderDistance)
  treeShader = loadDecodedShader(snowTreeShader, 0, maxShaderDistance)
  naughtyTreeShader = debugLoadDecodedShader(encodedShaderData, 0, maxShaderDistance)
  sNoiseTexture = dxCreateTexture("files/smallnoise3d.dds")
  
  if not snowShader or not treeShader or not naughtyTreeShader or not sNoiseTexture then
    return nil
  end

  dxSetShaderValue(treeShader, "sNoiseTexture", sNoiseTexture)
  dxSetShaderValue(naughtyTreeShader, "sNoiseTexture", sNoiseTexture)
  dxSetShaderValue(snowShader, "sNoiseTexture", sNoiseTexture)
  dxSetShaderValue(snowShader, "sFadeEnd", maxShaderDistance)
  dxSetShaderValue(snowShader, "sFadeStart", maxShaderDistance / 2)

  for index, textureName in ipairs(groundTextures) do
    engineApplyShaderToWorldTexture(snowShader, textureName)
  end

  for index, textureName in ipairs(treeTextures) do
    engineApplyShaderToWorldTexture(treeShader, textureName)
  end

  for index, textureName in ipairs(objectTextures) do
    engineApplyShaderToWorldTexture(naughtyTreeShader, textureName)
  end

  engineRemoveShaderFromWorldTexture(snowShader, "kb_ivy2_256")
  engineRemoveShaderFromWorldTexture(treeShader, "kb_ivy2_256")
  
  groundSnowEnabled = true
end

function disableGroundSnow()
  if not groundSnowEnabled then
    return 
  end
  
  destroyElement(sNoiseTexture)
  destroyElement(treeShader)
  destroyElement(naughtyTreeShader)
  destroyElement(snowShader)
  
  groundSnowEnabled = false
end

local snowTextureReplacements = {
  ["files/snow/junction.dds"] = {
    "*crossing*",
    "craproad2_lae*",
    "sf_junction*"
  },
  ["files/snow/pave.dds"] = {
    "*bow_abattoir_conc2*",
    "*hoodlawn*",
    "*lasunion994*",
    "*pave*",
    "*sidelatino1_lae*",
    "*sidewalk*",
    "*sjmlahus29*",
    "Bow_Conc2_keepclear",
    "Bow_Conc2_park",
    "anwfrntbev6",
    "bathtile01_int",
    "beachwalk_law",
    "boardwalk_la",
    "brickgrey",
    "brickred2*",
    "carlot1_lan",
    "craproad5_lae*",
    "craproad6_lae*",
    "crazy paving",
    "desertgravelgrassroad",
    "fancy_slab128",
    "gb_nastybar08",
    "golf_fairway2",
    "indund_64*",
    "laroad_offroad1",
    "mono*_sfe",
    "monobloc_256128",
    "scumtiles3_lae",
    "sidewgrass*",
    "sl_flagstone1",
    "sl_galleryplaza1",
    "sl_plazatile02",
    "tardor9",
    "ws_floortiles*",
    "ws_hextile",
    "v4_seeburger_tiles"
  },
  ["files/snow/rock.dds"] = {
    "*cliff*",
    "*rock*",
    "retainwall1",
    "t0032_10_jpg"
  },
  ["files/snow/snow.dds"] = {
    "*_grass*",
    "*backalley1_lae*",
    "*backstageceiling*",
    "*conc_*",
    "*concrete*",
    "*crop*",
    "*cuntroad*",
    "*desert*",
    "*desmud*",
    "*dirt*",
    "*dualroad*",
    "*flowerbed*",
    "*forestfloor*",
    "*freewaylaw*",
    "*gravel*",
    "*greengrass*",
    "*greyground*",
    "*grifnewtex1x*",
    "*hiway_lod*",
    "*lanefreeway",
    "*lawroad*",
    "*longrd*",
    "*mounttrail*",
    "*road01lod*",
    "*roadwide*",
    "*sand*",
    "*sfngrass*",
    "*sjmlahus28*",
    "*snpdwargrn1*",
    "*soil*",
    "*stones*",
    "*trainground*",
    "*yardgrass*",
    "16ceaf9b_jpg",
    "aaa8c8ee_jpg",
    "alley256",
    "alleygroundb256",
    "aszfalt",
    "backstagefloor1_256",
    "badmarb1_lan",
    "beton_2",
    "block2",
    "bow_abattoir_floor_clean",
    "brickred",
    "carlot1",
    "carpark_128",
    "carpark_256128",
    "craproad3_lae*",
    "desgrass*",
    "desgreengrass",
    "drivetile_02",
    "dt_road2grasstype4",
    "floor_tileone_256",
    "frend",
    "fu",
    "gm_lacarpark*",
    "golf_*",
    "grass*",
    "hllblf2_lae",
    "ind_roadskank",
    "ko",
    "laroad_centre1",
    "lasjmslumwall",
    "law_gazwhitefloor",
    "law_gazwhitestep",
    "lodgrass*",
    "lodgrounds04_sfs_a",
    "lodsfsbeach*",
    "main road no crack_jpg",
    "man_cellarfloor128",
    "metpat64",
    "mudyforest256",
    "newgrnd1brn_128",
    "obhilltex1",
    "parking",
    "parking1plain",
    "parking2",
    "parking2plain",
    "plaintarmac1",
    "redbrickground256",
    "rodeo3sjm",
    "scumtiles1_lae",
    "sjmcargr",
    "sjmndukwal*",
    "sjmscorclawn",
    "sjmscorclawn3",
    "sjmsfw2",
    "sl_plazatile01",
    "sl_sfngrssdrt01",
    "stormdrain2_nt",
    "stormdrain3_nt",
    "stormdrain5_nt",
    "stormdrain7",
    "sw_gasground",
    "sw_pdground",
    "tarmacplain2_bank",
    "tarmacplain2_bank",
    "tarmacplain_bank",
    "tilered",
    "upt_conc floorclean",
    "was_scrpyd_floor_hangar",
    "was_scrpyd_ground_*",
    "ws_carpark*",
    "ws_football_lines2",
    "ws_freeway2",
    "ws_stationfloor",
    "ws_sub_pen_conc*",
    "LAcityhall_floor",
    "LAcityhall_stairs",
    "ws_rooftarmac1",
    "lodmallb_law1",
    "mall_laWLOD4",
    "sl_flagstone1_red",
    "pershing_LOD",
    "templegas_lod",
    "deli_LOD",
    "flintGasLOD",
    "roof06L256",
    "roof04L256",
    "roof11L256",
    "ws_rooftarmac1LOD",
    "roof06Llod",
    "ws_rooftarmaclod",
    "roof04Llod",
    "roof10L_lod",
    "ws_roof_lod",
    "seering_pitlane",
    "seering_track2",
    "seering_track3",
    "seering_parking",
    "v3_phouse2groundLOD",
    "CE_groundTP02",
    "CE_brewery2LOD",
    "carpark_128LOD",
    "v4_urmatrans_ls_LOD",
    "century02b_lod",
    "ground01LAw2_LOD",
    "countgrndlaw2_LOD",
    "sjmlaelodf98",
    "lodrdssplt_las2",
    "sjmlaelod94",
    "lae2ground6_lod",
    "sjmlodc1",
    "sjmlodc9",
    "lodland1ct_las",
    "lodland1_las01",
    "sjmlode1",
    "sjmlodd3",
    "sjmlodd2",
    "golfcourseLOD_sfs_a",
    "plaintarmac1_park",
    "rooftiles2",
    "sw_corrugtile",
    "shingles3",
    "des_shingles",
    "trail_wall1",
    "husruf",
    "sjmroof1",
    "hospunder_law",
    "browntin1",
    "shingles2",
    "roof01L256",
    "corrugated5_64HV",
    "woodroof01_128",
    "roof10L256",
    "sw_slate01",
    "sw_cabinroof",
    "v4_farm_glasstop",
    "compfence5_LAe",
    "rooftiles1",
    "corr_roof1",
    "GB_truckdepot04",
    "sw_newcorrug",
    "dustyconcrete",
    "genroof02_128",
    "shingles1",
    "hc_roofslates",
    "ws_rooftarmac2",
    "ws_coppersheet",
    "acrooftop1256",
    "shingles1",
    "rooftiles2",
    "pierbuild_roof1",
    "pier69_roof1",
    "rooftop_gz3",
    "rooftop_gz4",
    "ws_corr_metal1",
    "genroof01_128",
    "genroof02_128",
    "redslates64_law",
    "helipad_grey1",
    "studioroof",
    "teto_1",
    "shinglesLAh",
    "comptroof1",
    "comptroof3",
    "comptwall4",
    "comptroof4",
    "sanruf",
    "comptwall2",
    "shingles5",
    "shingles6",
    "sjmpostback",
    "sjmlahus26",
    "adet",
    "lasjmslumruf",
    "garage_roof",
    "lasjmroof",
    "v4_makvirag_roof",
    "examroof1_LAe",
    "shingles4",
    "roadcoast5_lod",
    "roadcoast6_lod",
    "lae2rdcst3_lod",
    "lae2rdcst4_lod",
    "roof06L256_gasstation",
    "concroadslab_256",
    "sl_clayroof01",
    "ws_corrugateddoor1",
    "asfnsjm96",
    "asfnsjm93",
    "asfnsjm94",
    "asfnsjm6",
    "asfnsjm91",
    "asfnsjm5",
    "asfnsjm2",
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil,
    nil
  },
  ["files/snow/snowroad.dds"] = {
    "*_road_*",
    "*desmudtrail*",
    "*hiway*",
    "*roadbutt*",
    "*roadnew*",
    "*sjmloda*",
    "*sl_freew2road*",
    "*snped*",
    "*sw_farmroad*",
    "craproad1_lae*",
    "craproad7_lae*",
    "cuntroad01_law",
    "cw2_weeroad1",
    "dt_road",
    "dt_roadblend",
    "lombard_sfe",
    "sf_road*",
    "was_scrpyd_ground_track_crv",
    "ws_freeway3",
    "ws_freeway3blend",
    "vgsroad01_lod",
    "lanLODroad1",
    "freewaylaw2_lod",
    "LOD_mountainroad_SFS",
    "sfroad2_LOD",
    "roads_sfseLOD64",
    "LODlastroadbug",
    "LOD_freewayroads",
    "LOD_freewayconcrete",
    "LOD_freewaysliproads",
    "seering_track1",
    "seering_track1_dirt",
    "seering_dragtrack1",
    "seering_dragtrack2",
    "seering_finishDRAG",
    "seering_track5",
    "seering_track5fade",
    "seering_track1_LOD",
    "seering_dragstrip",
    "sf_pave6_sand",
    "CE_roadverge",
    "cuntetownroad1LOD",
    "cuntetownroad2LOD",
    "cunte_roadwideside",
    "CE_4laneverge",
    "pinkpavroadLOD",
    "lae2roadiv_lod",
    "lae2rdfuk_lod",
    "sl_laefreeway1",
    "sl_laefreeway1",
    "dirttracksgrass256",
    nil
  },
  ["files/snow/snowroad2.dds"] = {
    "*roadd*",
    "*roads_*",
    "cw2_mountroad",
    "golf_gravelpath",
    "grifnewtex1b",
    "macpath_lae",
    "roadblendcunt",
    "sproad_tarmac00112_jpg",
    "sproad_tarmac001_jpg",
    "sproad_tarmac02112_jpg",
    "tar_*",
    "countryroads",
    "roundabout_tar",
    "des_1line256",
    "des_1linetar",
    "sjmlodd92",
    "sjmlas2lod5n",
    "Was_scrpyd_road",
    "Was_scrpyd_road_patesz",
    "Was_scrpyd_road2_patesz",
    "Was_scrpyd_road3_patesz",
    nil
  },
  ["files/snow/train.dds"] = {
    "*traintrax*"
  },
  ["files/snow/tram.dds"] = {
    "*tramline*"
  },
  ["files/tyre.dds"] = {
    "particleskid"
  },
  ["files/snow/v4_xmastree_snow.dds"] = {
    "v4_christmas",
    "tree19Mi"
  },
}

local excludedTextures = {
  "v4_concrete_overlay2",
  "v4_concrete_overlay1",
  "v4_dirtfade_path",
  "v4_concrete_drain",
  "soil_logo",
  "stuffdirtcol",
  "CJ_SPRUNK_DIRTY",
  "v4_soil_tank_logo",
  "v4_concretecracks_alpha",
  "v4_concrete_overlay3",
  "v4_tuningwheel_tyrewall_dirt_1",
  "boardwalk_la"
}

local snowTextureFormats = {
  ["files/snow/junction.dds"] = "dxt1",
  ["files/snow/pave.dds"] = "dxt1",
  ["files/snow/rock.dds"] = "dxt1",
  ["files/snow/snow.dds"] = "dxt1",
  ["files/snow/snowroad.dds"] = "dxt1",
  ["files/snow/snowroad2.dds"] = "dxt1",
  ["files/snow/train.dds"] = "dxt1",
  ["files/snow/tram.dds"] = "dxt1",
  ["files/snow/v4_xmastree_snow.dds"] = "dxt3",
}

local snowTextures = {}
local snowShaders = {}
local snowStateActive = false

function refreshSnowState(isSnowing)
  if snowStateActive ~= isSnowing then
    snowStateActive = isSnowing
    
    if isSnowing then
      enableGroundSnow()

      for texturePath, textureList in pairs(snowTextureReplacements) do
        local snowTexture = dxCreateTexture(texturePath, snowTextureFormats[texturePath])
        local replaceShader = loadDecodedShader(textureReplaceShader)
        dxSetShaderValue(replaceShader, "ReplacedTexture", snowTexture)
        
        table.insert(snowTextures, snowTexture)
        table.insert(snowShaders, replaceShader)

        for i = 1, #textureList, 1 do
          engineApplyShaderToWorldTexture(replaceShader, textureList[i])
        end

        for i = 1, #excludedTextures, 1 do
          engineRemoveShaderFromWorldTexture(replaceShader, excludedTextures[i])
        end
      end
    else
      disableGroundSnow()

      for i = 1, #snowTextures, 1 do
        if isElement(snowTextures[i]) then
          destroyElement(snowTextures[i])
        end
        snowTextures[i] = nil
      end

      for i = 1, #snowShaders, 1 do
        if isElement(snowShaders[i]) then
          destroyElement(snowShaders[i])
        end
        snowShaders[i] = nil
      end
    end
  end
end

local vignetteLevel = 0.5

function setSnowVignetteLevel(level)
  vignetteLevel = level / 100
end

function getSnowVignetteLevel()
  return vignetteLevel * 100
end

function renderVignette()
  unloadFlags[2] = true
  if readyFlags[2] then
    textureLoaders[2]()
  end
  dxDrawImage(0, 0, screenWidth, screenHeight, textures[2], 0, 0, 0, tocolor(255, 255, 255, 255 * vignetteLevel))
end

addEventHandler("onClientElementDataChange", localPlayer, function(dataName)
  if dataName == "loggedIn" then
    checkPlayerInSnow()
  end
end)

addEvent("activateSnowSystem", true)
addEventHandler("activateSnowSystem", getRootElement(), function()
    if not snowCheckStarted then
        tryStartSnowCheck()
    end
    checkPlayerInSnow()
    if not groundSnowEnabled then
        enableGroundSnow()
    end
    if type(enableSnowTextures) == "function" then
        enableSnowTextures()
    end
    toggleSnowRendering(true, "high+9999999")
    toggleParticleRendering(true, "high+9999999")
end)

function playGloveAnimation()
    if getElementData(localPlayer, "isPlayerDeath") then
        return false
    end
    
    if getPedOccupiedVehicle(localPlayer) then
        return false
    end
    
    setPedAnimation(localPlayer, "BOMBER", "bom_plant_loop", -1, true, false)
    
    return true
end

addEvent("playGloveAnimation", true)
addEventHandler("playGloveAnimation", getRootElement(), playGloveAnimation)

addEventHandler("onClientResourceStart", getResourceRootElement(), function()
    setTimer(function()
        if not snowCheckStarted then
            tryStartSnowCheck()
        end

        enableGroundSnow()

        textureLoaders[2]()
        
    end, 2000, 1)
end)

addEvent("forceSnowActivation", true)
addEventHandler("forceSnowActivation", getRootElement(), function()
    
    if not snowCheckStarted then
        startCheckSnow()
        snowCheckStarted = true
    end

    if not snowStateActive then
        refreshSnowState(true)
        toggleSnowRendering(true, "high+9999999")
        toggleVignetteRendering(true, "high+9999999")
    end
end)

local lastSnowState = false

function checkInSnow()
  if lastSnowState ~= inSnow then
    lastSnowState = inSnow
    refreshSnowState(inSnow)
    toggleSnowRendering(inSnow)
    toggleVignetteRendering(inSnow, "high+9999999")
  end
end

function startCheckSnow()
  checkPlayerInSnow()
  addEventHandler("onClientElementDimensionChange", localPlayer, checkPlayerInSnow)
  addEventHandler("onClientElementInteriorChange", localPlayer, checkPlayerInSnow)
  addEventHandler("onClientPreRender", getRootElement(), checkInSnow)
end

local snowballs = {}

function preRenderSnowball(deltaTime)
  for i = #snowballs, 1, -1 do
    if snowballs[i].time then
      snowballs[i].time = snowballs[i].time + deltaTime
      if snowballs[i].time >= 325 then
        snowballs[i].time = nil
        sightexports.sPattach:detach(snowballs[i].obj)
      end
    else
      snowballs[i].x = snowballs[i].x + 12 * snowballs[i].vx * deltaTime / 1000
      snowballs[i].y = snowballs[i].y + 12 * snowballs[i].vy * deltaTime / 1000
      snowballs[i].zs = snowballs[i].zs + 1.25 * deltaTime / 1000
      snowballs[i].z = snowballs[i].z - snowballs[i].zs * deltaTime / 1000

      local hit, hitX, hitY, hitZ, hitElement = processLineOfSight(
        snowballs[i].x - snowballs[i].vx * 0.075, 
        snowballs[i].y - snowballs[i].vy * 0.075, 
        snowballs[i].z, 
        snowballs[i].x + snowballs[i].vx * 0.075, 
        snowballs[i].y + snowballs[i].vy * 0.075, 
        snowballs[i].z, 
        true, true, true, true, true, false, false, false, snowballs[i].client
      )
      
      if not hit then
        hit, hitX, hitY, hitZ, hitElement = processLineOfSight(
          snowballs[i].x, snowballs[i].y, snowballs[i].z + 0.075, 
          snowballs[i].x, snowballs[i].y, snowballs[i].z - 0.075, 
          true, true, true, true, true, false, false, false, snowballs[i].client
        )
      end
      
      if hit then
        if isElement(snowballs[i].obj) then
          destroyElement(snowballs[i].obj)
        end
        snowballs[i].obj = nil
        table.remove(snowballs, i)

        setSoundMaxDistance(playSound3D("files/h" .. math.random(1, 3) .. ".mp3", hitX, hitY, hitZ), 35)
        for j = 1, 20, 1 do
          spawnParticle(hitX, hitY, hitZ, math.random() - 0.5, math.random() - 0.5, math.random() - 0.5, 250, 200, 0.075, 0.5)
        end
      elseif snowballs[i].z < snowballs[i].minZ then
        if isElement(snowballs[i].obj) then
          destroyElement(snowballs[i].obj)
        end
        snowballs[i].obj = nil
        table.remove(snowballs, i)
      else
        setElementPosition(snowballs[i].obj, snowballs[i].x, snowballs[i].y, snowballs[i].z)
      end
    end
  end
end

function throwSnowball(player, x, y, z, velocityX, velocityY)
  setPedAnimation(player, "grenade", "weapon_throw", -1, false, false, false, false)
  toggleSnowballRendering(true)
  
  local snowballObj = createObject(3003, x, y, z)
  setElementCollisionsEnabled(snowballObj, false)
  sightexports.sPattach:attach(snowballObj, player, 24, 0.0015199505473877, 0.047363399993282, 0.061748596201707)
  
  table.insert(snowballs, {
    x = x + velocityX * 0.3,
    y = y + velocityX * 0.3,
    z = z,
    zs = -0.5,
    minZ = z - 2,
    vx = velocityX,
    vy = velocityY,
    time = 0,
    obj = snowballObj,
    client = player,
  })
end

local validSnowSurfaces = {
  [0] = true,
  [1] = true,
  [2] = true,
  [3] = true,
  [4] = true,
  [5] = true,
  [7] = true,
  [8] = true,
  [34] = true,
  [89] = true,
  [127] = true,
  [135] = true,
  [136] = true,
  [137] = true,
  [138] = true,
  [139] = true,
  [144] = true,
  [165] = true,
  [18] = true,
  [35] = true,
  [36] = true,
  [37] = true,
  [69] = true,
  [109] = true,
  [154] = true,
  [161] = true,
  [23] = true,
  [41] = true,
  [111] = true,
  [112] = true,
  [113] = true,
  [114] = true,
  [28] = true,
  [29] = true,
  [30] = true,
  [31] = true,
  [32] = true,
  [33] = true,
  [74] = true,
  [75] = true,
  [76] = true,
  [77] = true,
  [78] = true,
  [79] = true,
  [86] = true,
  [96] = true,
  [97] = true,
  [98] = true,
  [99] = true,
  [131] = true,
  [143] = true,
  [157] = true,
  [19] = true,
  [21] = true,
  [22] = true,
  [24] = true,
  [25] = true,
  [26] = true,
  [27] = true,
  [40] = true,
  [83] = true,
  [84] = true,
  [87] = true,
  [88] = true,
  [100] = true,
  [110] = true,
  [123] = true,
  [124] = true,
  [126] = true,
  [128] = true,
  [129] = true,
  [130] = true,
  [132] = true,
  [133] = true,
  [141] = true,
  [142] = true,
  [145] = true,
  [155] = true,
  [156] = true,
  [9] = true,
  [10] = true,
  [11] = true,
  [12] = true,
  [13] = true,
  [14] = true,
  [15] = true,
  [16] = true,
  [17] = true,
  [20] = true,
  [80] = true,
  [81] = true,
  [82] = true,
  [115] = true,
  [116] = true,
  [117] = true,
  [118] = true,
  [119] = true,
  [120] = true,
  [121] = true,
  [122] = true,
  [125] = true,
  [146] = true,
  [147] = true,
  [148] = true,
  [149] = true,
  [150] = true,
  [151] = true,
  [152] = true,
  [153] = true,
  [160] = true,
  [6] = true,
  [85] = true,
  [101] = true,
  [134] = true,
  [140] = true,
}

local lastSnowballTime = 0

function makeSnowball()
  local currentTime = getTickCount()
  if currentTime - lastSnowballTime < 10000 then
    sightexports.sGui:showInfobox("e", "Kérlek várj még.")
    return false
  end
  
  if getElementData(localPlayer, "isPlayerDeath") then
    sightexports.sGui:showInfobox("e", "Halott állapotban nem gyúrhatsz hógolyót!")
    return false
  end
  
  if getPedOccupiedVehicle(localPlayer) then
    sightexports.sGui:showInfobox("e", "Járműben nem gyúrhatsz hógolyót!")
    return false
  end
  
  if snowStateActive then
    local playerX, playerY, playerZ = getElementPosition(localPlayer)
    local hit, hitX, hitY, hitZ, hitElement, normalX, normalY, normalZ, material = processLineOfSight(
      playerX, playerY, playerZ, 
      playerX, playerY, playerZ - 2, 
      true, false, false, true, true, false, false, false, localPlayer, true
    )
    
    if hit and validSnowSurfaces[material] then
      lastSnowballTime = currentTime
      triggerServerEvent("makeSnowball", localPlayer)
      return true
    else
      sightexports.sGui:showInfobox("e", "Itt nincs hó.")
      return false
    end
  else
    sightexports.sGui:showInfobox("e", "Itt nincs hó.")
    return false
  end
end

addEvent("makeSnowball", true)
addEventHandler("makeSnowball", getRootElement(), function()
  if isElement(source) and isElementStreamedIn(source) then
    local x, y, z = getElementPosition(source)
    playSound3D("files/snowbc.wav", x, y, z)
  end
end)

addEvent("shootSnowball", true)
addEventHandler("shootSnowball", getRootElement(), function()
  if isElement(source) and isElementStreamedIn(source) then
    local x, y, z = getElementPosition(source)
    local rotX, rotY, rotZ = getElementRotation(source)
    local angle = math.rad(rotZ + 90)
    throwSnowball(source, x, y, z + 0.5, math.cos(angle), math.sin(angle))
  end
end)

local snowmen = {}
local snowmanModels = {
  3092,
  3092
}

function createSnowman(snowmanId, snowmanData)
  snowmen[snowmanId] = {
    createObject(snowmanModels[snowmanData[7]], snowmanData[1], snowmanData[2], snowmanData[3]),
    snowmanData[7]
  }
  setElementCollisionsEnabled(snowmen[snowmanId][1], false)
  setElementRotation(snowmen[snowmanId][1], 0, 0, snowmanData[4])
  setElementInterior(snowmen[snowmanId][1], snowmanData[5])
  setElementDimension(snowmen[snowmanId][1], snowmanData[6])
end

function snowmanListener()
  snowmanModels = {
    sightexports.sModloader:getModelId("v4_snowman1"),
    sightexports.sModloader:getModelId("v4_snowman2")
  }
  for snowmanId in pairs(snowmen) do
    setElementModel(snowmen[snowmanId][1], snowmanModels[snowmen[snowmanId][2]])
  end
end

addEvent("gotSnowmans", true)
addEventHandler("gotSnowmans", getRootElement(), function(snowmanList)
  for snowmanId in pairs(snowmanList) do
    createSnowman(snowmanId, snowmanList[snowmanId])
  end
  triggerEvent("extraLoaderDone", localPlayer, "loadingSnowmans")
end)

addEvent("extraLoadStart:loadingSnowmans", false)
addEventHandler("extraLoadStart:loadingSnowmans", getRootElement(), function()
  triggerLatentServerEvent("requestSnowmans", localPlayer)
end)

addEvent("placeSnowman", true)
addEventHandler("placeSnowman", getRootElement(), function(snowmanId, snowmanData)
  for i = 1, 40, 1 do
    spawnParticle(
      snowmanData[1], snowmanData[2], snowmanData[3], 
      math.random() - 0.5, math.random() - 0.5, math.random() - 0.5, 
      500 + math.random() * 1000, 200, 0.075, 0.5
    )
  end
  playSound3D("files/snowman.wav", snowmanData[1], snowmanData[2], snowmanData[3])
  createSnowman(snowmanId, snowmanData)
end)

addEvent("decaySnowman", true)
addEventHandler("decaySnowman", getRootElement(), function(snowmanId)
  if snowmen[snowmanId] then
    local x, y, z = getElementPosition(snowmen[snowmanId][1])
    local interior = getElementInterior(snowmen[snowmanId][1])
    local dimension = getElementDimension(snowmen[snowmanId][1])
    
    if getDistanceBetweenPoints3D(x, y, z, getElementPosition(localPlayer)) < 5 
       and interior == getElementInterior(localPlayer) 
       and dimension == getElementDimension(localPlayer) then
      for i = 1, 40, 1 do
        spawnParticle(
          x, y, z, 
          math.random() - 0.5, math.random() - 0.5, math.random() - 0.5, 
          500 + math.random() * 1000, 200, 0.075, 0.5
        )
      end
    end
    
    if isElement(snowmen[snowmanId][1]) then
      destroyElement(snowmen[snowmanId][1])
    end
    snowmen[snowmanId][1] = nil
    snowmen[snowmanId] = nil
  end
end)