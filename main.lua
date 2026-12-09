function love.load()
    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 15, 15

    TileSize = 40
    MapStartX, MapStartY = 0, 0

    Map = {}

    for x = 0, WindowTileWidth - 1 do
        Map[x] = {}

        for y = 0, WindowTileHeight - 1 do
            local tile = {
                tileX = x,
                tileY = y,
                type = "lightGrass"
            }
            tile.x = (tile.tileX) * TileSize + MapStartX
            tile.y = (tile.tileY) * TileSize + MapStartY
            
            Map[x][y] = tile
        end
    end

    local firstType = "lightGrass"
    local secondType = "darkGrass"
    for x = 0, WindowTileWidth - 1 do
        for y = 0, WindowTileHeight - 1 do
            local tile = Map[x][y]
            tile.type = firstType

            if (y % 2 == 0) then
                tile.type = secondType
            end
        end
        if firstType == "lightGrass" then
            secondType = "lightGrass"
            firstType = "darkGrass"
        elseif firstType == "darkGrass" then
            secondType = "darkGrass"
            firstType = "lightGrass"
        end
        
    end

    TileType = {
        lightGrass = {
            color = {3 / 255, 153 / 255, 58 / 255}
        },
        darkGrass = {
            color = {0 / 255, 119 / 255, 43 / 255}
        }
    }

end

function love.update()

end

function love.draw()
    for x = 0, WindowTileWidth - 1 do
        for y = 0, WindowTileHeight - 1 do
            local tile = Map[x][y]
            local tileType = TileType[tile.type]
            love.graphics.setColor(tileType.color)
            love.graphics.rectangle("fill", tile.x, tile.y, TileSize, TileSize)
        end
    end
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end
end