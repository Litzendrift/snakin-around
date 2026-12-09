function love.load()
    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 15, 15

    TileSize = 40
    MapStartX, MapStartY = 0, 0

    local function resetGame()
        GameRunning = false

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


        Snake = {
            x = TileSize * 2,
            y = WindowHeight / 2 - TileSize / 2,
            color = {204 / 255, 209 / 255, 206 / 255},
            direction = "right",
        }
    end

    resetGame()


    TileType = {
        lightGrass = {
            color = {3 / 255, 153 / 255, 58 / 255}
        },
        darkGrass = {
            color = {0 / 255, 119 / 255, 43 / 255}
        }
    }

    Snake = {
        x = TileSize * 2,
        y = WindowHeight / 2 - TileSize / 2,
        color = {204 / 255, 209 / 255, 206 / 255},
        secondaryColor = {219 / 255, 221 / 255, 220 / 255},
        direction = "right",
        speed = 3
    }

end

local function getRotationFromDirection(direction)
    if direction == "up" then
        return 0
    elseif direction == "left" then
        return 270
    elseif direction == "down" then
        return 180
    elseif direction == "right" then
        return 90
    end
end

function love.update()
    if GameRunning then
        if Snake.direction == "up" then
            Snake.y = Snake.y - Snake.speed
        elseif Snake.direction == "left" then
            Snake.x = Snake.x - Snake.speed
        elseif Snake.direction == "down" then
            Snake.y = Snake.y + Snake.speed
        elseif Snake.direction == "right" then
            Snake.x = Snake.x + Snake.speed
        end
    end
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

    love.graphics.setColor(Snake.color)
    love.graphics.rectangle("fill", Snake.x, Snake.y, TileSize, TileSize)
    love.graphics.push()
    love.graphics.translate(Snake.x + TileSize / 2, Snake.y + TileSize / 2)
    love.graphics.rotate(math.rad(getRotationFromDirection(Snake.direction)))
    love.graphics.translate(-(Snake.x + TileSize / 2), -(Snake.y + TileSize / 2))
    love.graphics.setColor({0, 0, 0, 1})
    love.graphics.rectangle("fill", Snake.x + 10, Snake.y + 10, 10, 10)
    love.graphics.rectangle("fill", Snake.x + 24, Snake.y + 10, 10, 10)
    love.graphics.pop()
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end

    if key == "w" then
        GameRunning = true
        Snake.direction = "up"
    elseif key == "a" then
        GameRunning = true
        Snake.direction = "left"
    elseif key == "s" then
        GameRunning = true
        Snake.direction = "down"
    elseif key == "d" then
        GameRunning = true
        Snake.direction = "right"
    end
end