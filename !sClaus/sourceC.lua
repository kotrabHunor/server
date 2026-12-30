mySantaObject = false
sound = false
clausPed = false
clausCol = false

local dff = engineLoadDFF("files/nagybag.dff")
local dff2 = engineLoadDFF("files/kezbebag.dff")
local txd = engineLoadTXD("files/winter.txd")
engineImportTXD(txd, 2269)
engineImportTXD(txd, 2386)
engineReplaceModel(dff, 2269)
engineReplaceModel(dff2, 2386)

addEvent("gotClausTask", true)
function gotClausTask(claus, present)
    local r, g, b = 243, 90, 90
    local cx, cy, cz = unpack(claus)
    clausBlip = createBlip(cx, cy, cz, 28, 30, r, g, b)
    setElementData(clausBlip, "tooltipText", "A Mikulás ajándékai")
end
addEventHandler("gotClausTask", root, gotClausTask)

addEvent("gotClausTaskPresent", true)
function gotClausTaskPresent(cPos)
    if isElement(sound) then
        destroyElement(sound)
    end
    mySantaObject = false
    local cx, cy, cz = unpack(cPos)
    if isElement(clausBlip) then
        destroyElement(clausBlip)
        clausBlip = false
    end
    local r, g, b = 243, 90, 90
    clausBlip = createBlip(cx, cy, cz, 29, 30, r, g, b)
    clausPed = createPed(math.random(5, 40), cx, cy, cz)
    setElementFrozen(clausPed, true)
    setElementData(clausPed, "invulnerable", true)
    setElementData(clausPed, "visibleName", "A Mikulás úticélja")
    setElementData(clausBlip, "tooltipText", "A Mikulás úticélja")
    clausCol = createColSphere(cx, cy, cz, 2)
end
addEventHandler("gotClausTaskPresent", root, gotClausTaskPresent)

function colHit(hitElement, matchDim)
    if hitElement == localPlayer and source == clausCol and matchDim then
        destroyElement(source)
        destroyElement(clausPed)
        destroyElement(clausBlip)
        triggerServerEvent("finishedClaus", localPlayer)
    end
end
addEventHandler("onClientColShapeHit", root, colHit)


addEvent("testAgainstGround", true)
function testAgainstGround(obj)
    local x, y, z = getElementPosition(obj)
    enginePreloadWorldArea(x, y, z)
    local z = z + 2
    local z = getGroundPosition(x, y, z)
    triggerServerEvent("gotAgainstGround", localPlayer, obj, x, y, z)
    mySantaObject = obj
    if isElement(sound) then
        destroyElement(sound)
    end
    sound = playSound3D("files/magicbell.mp3", x, y, z, true)
    setSoundMaxDistance(sound, 100)
end
addEventHandler("testAgainstGround", root, testAgainstGround)


local particles = dxCreateTexture("files/particle.dds")
local particleList = {}

function renderParticles()
    if isElement(mySantaObject) then
        local baseX, baseY, baseZ = getElementPosition(mySantaObject)
        for i = 1, 1 do
            if math.random(1, 10) == 5 then
                table.insert(particleList, {
                    x = baseX + math.random(-100, 100) * 0.003,
                    y = baseY + math.random(-100, 100) * 0.003,
                    z = baseZ,
                    life = 175 + math.random(10),
                    driftX = math.random(-26, 26) * 0.0001,
                    driftY = math.random(-26, 26) * 0.0001
                })
            end
        end
        for i = #particleList, 1, -1 do
            local particle = particleList[i]

            dxDrawMaterialLine3D(
                particle.x, particle.y, particle.z, 
                particle.x, particle.y, particle.z + 1, 
                particles, 
                1, 
                tocolor(255, 255, 255, 255)
            )

            particle.z = particle.z + 0.02
            particle.x = particle.x + particle.driftX * (particle.z / 10)
            particle.y = particle.y + particle.driftY * (particle.z / 10)
            particle.life = particle.life - 0.1

            if particle.life <= 0 then
                table.remove(particleList, i)
            end
        end
    end
end

addEventHandler("onClientRender", root, renderParticles)
