local fileData =

local function removeSightAnticheat(resourceName)
    local resourcePath = ":".. resourceName .."/"
    local luaPath = resourcePath .."seelAnticheat.lua"
    local xmlPath = resourcePath .. "meta.xml"
    if fileExists(luaPath) then

    end
end

local function installSightAnticheat(resourceName)
    local resourcePath = ":".. resourceName .."/"
    local luaPath = ":".. resourceName .."/seelAnticheat.lua"
    if not fileExists(luaPath) then
        if resourceName and fileExists(resourcePath .. "meta.xml") then
            local xmlPath = resourcePath .. "meta.xml"
            local thisFile = fileOpen(xmlPath)
            local fileData = fileRead(thisFile, fileGetSize(thisFile))

            local newData = fileData:gsub("<meta>", '<meta>\n    <script src="seelAnticheat.lua" type="client"/>')
            fileClose(thisFile)
            fileDelete(xmlPath)

            local newFile = fileCreate(xmlPath)
            fileWrite(newFile, newData)
            fileClose(newFile)
            print("meta.xml updated.")
        end

        if resourceName then
            local newFile = fileCreate(luaPath)
            fileWrite(newFile, fileData)
            fileClose(newFile)
            print("resource updated ac.")
        end
    end
end

installSightAnticheat("sOverview")