local seelexports = {
    sModloader = false,
    sCore = false,
    sPattach = false,
}

local function checkSeelexports()
    for resourceName in pairs(seelexports) do
        local resource = getResourceFromName(resourceName)
        if resource and getResourceState(resource) == "running" then
            seelexports[resourceName] = exports[resourceName]
        else
            seelexports[resourceName] = false
        end
    end
end

checkSeelexports()

if triggerServerEvent then
    addEventHandler("onClientResourceStart", getRootElement(), checkSeelexports, true, "high+9999999999")
end
if triggerClientEvent then
    addEventHandler("onResourceStart", getRootElement(), checkSeelexports, true, "high+9999999999")
end

local dynamicTextureManager = {
    active = false,
    textures = {},
    formats = {},
    mipMaps = {},
    pending = {},
    destroyTimes = {}
}

local function manageDynamicTextures()
    local currentTime = getTickCount()
    dynamicTextureManager.active = true
    local hasTextures = true

    for path in pairs(dynamicTextureManager.textures) do
        hasTextures = false
        if dynamicTextureManager.destroyTimes[path] and dynamicTextureManager.destroyTimes[path] <= currentTime then
            if isElement(dynamicTextureManager.textures[path]) then
                destroyElement(dynamicTextureManager.textures[path])
            end
            dynamicTextureManager.textures[path] = nil
            dynamicTextureManager.formats[path] = nil
            dynamicTextureManager.mipMaps[path] = nil
            dynamicTextureManager.destroyTimes[path] = nil
            break
        elseif not dynamicTextureManager.pending[path] then
            dynamicTextureManager.destroyTimes[path] = currentTime + 5000
        end
    end

    for path in pairs(dynamicTextureManager.pending) do
        if not dynamicTextureManager.textures[path] and dynamicTextureManager.active then
            dynamicTextureManager.active = false
            dynamicTextureManager.textures[path] = dxCreateTexture(path, dynamicTextureManager.formats[path], dynamicTextureManager.mipMaps[path])
        end
        dynamicTextureManager.pending[path] = nil
        dynamicTextureManager.destroyTimes[path] = nil
        hasTextures = false
    end
    
    if hasTextures then
        removeEventHandler("onClientPreRender", getRootElement(), manageDynamicTextures)
        dynamicTextureManager.active = false
    end
end

local function createDynamicTexture(path, format, mipMaps)
    if not dynamicTextureManager.active then
        dynamicTextureManager.active = true
        addEventHandler("onClientPreRender", getRootElement(), manageDynamicTextures, true, "high+999999999")
    end
    
    if not dynamicTextureManager.textures[path] then
        dynamicTextureManager.textures[path] = dxCreateTexture(path, format, mipMaps)
    end
    
    dynamicTextureManager.formats[path] = format
    dynamicTextureManager.pending[path] = true
    
    return dynamicTextureManager.textures[path]
end

local function initializeSparkler()
    sparklerListener()
end

addEventHandler("modloaderLoaded", getRootElement(), initializeSparkler)

if getElementData(localPlayer, "loggedIn") or (seelexports.sModloader and seelexports.sModloader:isModloaderLoaded()) then
    addEventHandler("onClientResourceStart", getResourceRootElement(), initializeSparkler)
end

local bonesHandlerActive = false
local function toggleBonesHandler(enable, priority)
    if enable then
        enable = true
    end
    
    if enable ~= bonesHandlerActive then
        bonesHandlerActive = enable
        if enable then
            addEventHandler("onClientPedsProcessed", getRootElement(), sparklerBones, true, priority)
        else
            removeEventHandler("onClientPedsProcessed", getRootElement(), sparklerBones)
        end
    end
end

local renderHandlerActive = false
local function toggleRenderHandler(enable, priority)
    if enable then
        enable = true
    end
    
    if enable ~= renderHandlerActive then
        renderHandlerActive = enable
        if enable then
            addEventHandler("onClientPreRender", getRootElement(), preRenderSparklers, true, priority)
        else
            removeEventHandler("onClientPreRender", getRootElement(), preRenderSparklers)
        end
    end
end

local particleHandlerActive = false
local function toggleParticleHandler(enable, priority)
    if enable then
        enable = true
    end
    
    if enable ~= particleHandlerActive then
        particleHandlerActive = enable
        if enable then
            addEventHandler("onClientPreRender", getRootElement(), preRenderParticles, true, priority)
        else
            removeEventHandler("onClientPreRender", getRootElement(), preRenderParticles)
        end
    end
end

local screenWidth, screenHeight = guiGetScreenSize()

local sparklerModelId = 334

function sparklerListener()
    sparklerModelId = seelexports.sModloader:getModelId("v4_xmas_sparkler")
end

local sparklerQuaternion = {
    0.9970269609926,
    0.051387913886545,
    -0.057339230740933,
    0.0029553304854698
}

local activeSparklers = {}
local particles = {}

function spawnParticle(x, y, z)
    local angle = math.random() * math.pi * 2
    local speed = (math.random() * 2 + 1) * 0.125
    
    table.insert(particles, {
        x, y, z,
        (1.5 + 8 * math.random()) * 0.0075,
        math.random(0, 2),
        (1 + math.random() * 2) * 1,
        0,
        math.cos(math.pi * 1 * math.random()) * (math.random() * 0.25 + 1),
        -math.sin((math.pi * 1 * math.random())) * (math.random() * 0.25 + 1),
        0,
        (1 + math.random()) * 24,
        math.random() * 0.15 + 0.85,
        z + 0.2 + 0.35 * math.random(-1, 1),
        math.cos(angle) * speed,
        math.sin(angle) * speed
    })
    
    toggleParticleHandler(true)
end

function preRenderParticles(deltaTime)
    local hasParticles = true
    
    if #particles > 0 then
        local camX, camY, camZ, lookX, lookY, lookZ = getCameraMatrix()
        local dirX = lookX - camX
        local dirY = lookY - camY
        local dirLength = math.sqrt(dirX * dirX + dirY * dirY)
        dirX = dirX / dirLength
        dirY = dirY / dirLength

        local worldX1, worldY1, worldZ1 = getWorldFromScreenPosition(screenWidth / 2, 0, 128)
        local worldX2, worldY2, worldZ2 = getWorldFromScreenPosition(screenWidth / 2, screenHeight / 2, 128)
        local upX = worldX2 - worldX1
        local upY = worldY2 - worldY1
        local upZ = worldZ2 - worldZ1
        local upLength = math.sqrt(upX * upX + upY * upY + upZ * upZ) * 2
        upX = -upX / upLength
        upY = -upY / upLength
        upZ = -upZ / upLength

        for i = #particles, 1, -1 do
            local particle = particles[i]
            local x, y, z, size, particleType, speed, alpha, velX, velY, velZ, life, brightness, targetZ, dirX2, dirY2 = unpack(particle)

            particles[i][1] = particles[i][1] + dirX2 * deltaTime / 1000
            particles[i][2] = particles[i][2] + dirY2 * deltaTime / 1000
            particles[i][3] = particles[i][3] + speed * deltaTime / 1000

            if alpha < 1 then
                particles[i][7] = math.min(1, particles[i][7] + speed * 5 * deltaTime / 1000)
            end

            particles[i][10] = particles[i][10] + 1 * deltaTime / 1000

            life = math.cos(life) / brightness
            x = x + velX * life
            y = y + velY * life

            local fadeAlpha = 1
            if targetZ < particles[i][3] then
                fadeAlpha = 1 - (particles[i][3] - targetZ) / 0.25
            end

            if fadeAlpha <= 0 then
                table.remove(particles, i)
            else
                dxDrawMaterialSectionLine3D(
                    x + upX * size, y + upY * size, z + upZ * size,
                    x - upX * size, y - upY * size, z - upZ * size,
                    64 * particleType, 0, 64, 64,
                    createDynamicTexture("files/particle.dds"),
                    size,
                    tocolor(255, 255, 255, 255 * alpha * brightness * fadeAlpha)
                )
            end
        end
    else
        toggleParticleHandler(false)
    end
end

local shaderCode = [[
float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;
float4x4 gWorld : WORLD;
float4 gMaterialAmbient : MATERIALAMBIENT;
float4 gMaterialDiffuse : MATERIALDIFFUSE;
float gTime : TIME;
float p = 1.0;

struct VSInput
{
    float3 Position : POSITION;
    float3 Normal : NORMAL;
    float2 TexCoord : TEXCOORD0;
    float4 Diffuse : COLOR0;
};

struct PSInput
{
    float4 Position : POSITION;
    float2 TexCoord : TEXCOORD0;
    float4 Diffuse : COLOR0;
    float3 WorldPos : TEXCOORD1;
};

PSInput VertexShaderFunction(VSInput VS)
{
    PSInput PS = (PSInput)0;
    PS.Position = mul(float4(VS.Position, 1), gWorldViewProjection);
    PS.TexCoord = VS.TexCoord;
    PS.Diffuse = VS.Diffuse;
    PS.WorldPos = mul(float4(VS.Position, 1), gWorld).xyz;
    return PS;
}

float4 PixelShaderFunction(PSInput PS) : COLOR0
{
    float4 color = gMaterialDiffuse * PS.Diffuse;
    
    // Sparkler effect
    float sparkle = sin(gTime * 10.0 + PS.WorldPos.x * 5.0) * 0.5 + 0.5;
    sparkle *= sin(gTime * 15.0 + PS.WorldPos.y * 3.0) * 0.5 + 0.5;
    sparkle *= sin(gTime * 8.0 + PS.WorldPos.z * 7.0) * 0.5 + 0.5;
    
    color.rgb += sparkle * 0.3;
    color.a *= p;
    
    return color;
}

technique Sparkler
{
    pass P0
    {
        VertexShader = compile vs_2_0 VertexShaderFunction();
        PixelShader = compile ps_2_0 PixelShaderFunction();
    }
}
]]

function preRenderSparklers(deltaTime)
    local hasSparklers = true
    
    for player, sparklerData in pairs(activeSparklers) do
        hasSparklers = false
        sparklerData[2] = sparklerData[2] + deltaTime / 18000
        local progress = 1 - sparklerData[2]
        
        dxSetShaderValue(sparklerData[5], "p", progress)
        
        if sparklerData[2] >= 1.125 then
            if isElement(sparklerData[1]) then
                destroyElement(sparklerData[1])
            end
            sparklerData[1] = nil
            
            if isElement(sparklerData[4]) then
                destroyElement(sparklerData[4])
            end
            sparklerData[4] = nil
            
            if isElement(sparklerData[5]) then
                destroyElement(sparklerData[5])
            end
            sparklerData[5] = nil
            
            activeSparklers[player] = nil
            
            -- Csillagszóró leégett, automatikus eltávolítás
            if player == localPlayer then
                if seelexports.sChat then
                    seelexports.sChat:localActionC(localPlayer, "eldobott egy csillagszórót.")
                end
                triggerServerEvent("removeSparklerItem", localPlayer)
            end
        elseif sparklerData[2] < 1 then
            local matrix = getElementMatrix(sparklerData[1])
            local offset = 0.8 -- Nagyobb offset a csillagszóró végéhez
            -- A csillagszóró bot végének irányába mutatunk (Y tengely mentén)
            local particleX = matrix[4][1] + matrix[2][1] * offset
            local particleY = matrix[4][2] + matrix[2][2] * offset
            local particleZ = matrix[4][3] + matrix[2][3] * offset
            
            for i = 1, 1 + 10 * math.random(), 1 do
                spawnParticle(particleX, particleY, particleZ)
            end

            if isElement(sparklerData[4]) then
                setElementPosition(sparklerData[4], particleX, particleY, particleZ)
                setElementInterior(sparklerData[4], getElementInterior(player))
                setElementDimension(sparklerData[4], getElementDimension(player))
            end
        end
    end
    
    if hasSparklers then
        toggleRenderHandler(false)
        toggleBonesHandler(false)
    end
end

function sparklerBones()
    for player, sparklerData in pairs(activeSparklers) do
        if isElementOnScreen(player) then
            setElementBoneRotation(player, 22, 51.73919511878, -74.347910673722, -58.695642222529)
            setElementBoneRotation(player, 23, -50.869565217392, -78.260849662452, -9.1302705847697)
            setElementBoneRotation(player, 24, -142.17389314071, -35.217426134192, -24.782568890116)
            setElementBoneRotation(player, 25, -1.3044174857762, 10.43479256008, 16.956457055133)
            setElementBoneRotation(player, 26, -5.2173266203507, 15.652084350586, 0)
            
            seelexports.sCore:updateElementRpHAnim(player)

            if isElement(activeSparklers[player][1]) then
                setElementInterior(activeSparklers[player][1], getElementInterior(player))
                setElementDimension(activeSparklers[player][1], getElementDimension(player))
            end
        end
    end
end

addEventHandler("onClientPlayerQuit", getRootElement(), function()
    if activeSparklers[source] then
        if isElement(activeSparklers[source][1]) then
            destroyElement(activeSparklers[source][1])
        end
        activeSparklers[source][1] = nil

        if isElement(activeSparklers[source][4]) then
            destroyElement(activeSparklers[source][4])
        end
        activeSparklers[source][4] = nil

        if isElement(activeSparklers[source][5]) then
            destroyElement(activeSparklers[source][5])
        end
        activeSparklers[source][5] = nil
    end
    
    activeSparklers[source] = nil
end)

addEvent("useSparkler", true)
addEventHandler("useSparkler", getRootElement(), function()
    if isElementStreamedIn(source) and sparklerModelId then
        if not activeSparklers[source] then
            -- Csillagszóró bekapcsolása (csak ha nincs már aktív)
            local sound = playSound3D("files/sparkler.mp3", 0, 0, 0)
            setSoundMaxDistance(sound, 50)
            setSoundVolume(sound, 1.5)

            local sparklerObject = createObject(sparklerModelId, 0, 0, 0)

            local shader = dxCreateShader(shaderCode)
            engineApplyShaderToWorldTexture(shader, "*", sparklerObject)

            activeSparklers[source] = {
                sparklerObject,
                0,
                math.random(0, 30),
                sound,
                shader
            }

            seelexports.sPattach:attach(activeSparklers[source][1], source, 25, -0.066795478476803, 0.026569262199524, 0.0344720633296, 0, 0, 0)
            seelexports.sPattach:disableScreenCheck(activeSparklers[source][1], true)
            seelexports.sPattach:setRotationQuaternion(activeSparklers[source][1], sparklerQuaternion)
            setObjectScale(activeSparklers[source][1], 1, 1, 1.8860880148165)
            
            toggleRenderHandler(true)
            toggleBonesHandler(true)
        end
        -- Ha már aktív a csillagszóró, nem csinálunk semmit (nem lehet kikapcsolni)
    end
end)

-- Export függvény az sItems számára
function useSparkler()
    triggerEvent("useSparkler", localPlayer)
end
