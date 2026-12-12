function love.load()
    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 15, 15

    TileSize = 40
    MapStartX, MapStartY = 0, 0

    function ResetGame()
        GameRunning = false

        ThereIsAnApple = false
        AppleTile = false

        Score = 0

        Map = {}

        for x = 0, WindowTileWidth - 1 do
            Map[x] = {}

            for y = 0, WindowTileHeight - 1 do
                local tile = {
                    tileX = x,
                    tileY = y,
                    type = "lightGrass",
                    entity = false,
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
            secondaryColor = {219 / 255, 221 / 255, 220 / 255},
            direction = "right",
            speed = 3,
            body = {},
        }

    end

    ResetGame()


    TileType = {
        lightGrass = {
            color = {3 / 255, 153 / 255, 58 / 255}
        },
        darkGrass = {
            color = {0 / 255, 119 / 255, 43 / 255}
        }
    }

    EntityType = {
        apple = {
            draw = function(x, y)

                love.graphics.setColor({252 / 255, 68 / 255, 95 / 255})
                love.graphics.circle("fill", x, y, 15, 6)
                love.graphics.setColor({252 / 255, 132 / 255, 68 / 255})
                love.graphics.rectangle("fill", x, y - 15 - 3, 3, 6)

            end
        }
    }

    MunchingSoundEffect = love.audio.newSource("/sounds/munching_food.wav", "static")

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

local function spawnApple()
    local emptyTiles = {}
    for x = 0, WindowTileWidth - 1 do
        for y = 0, WindowTileHeight - 1 do
            local tile = Map[x][y]

            if tile.entity == false then
                table.insert(emptyTiles, tile)
            end

        end
    end

    if #emptyTiles == 0 then
        return
    end

    local randomTileIndex = math.random(0, #emptyTiles)
    local randomTile = emptyTiles[randomTileIndex]
    
    randomTile.entity = "apple"

    AppleTile = randomTile
end

local function increaseSnakeLength()
    local bodyPart = {x = Snake.x, y = Snake.y}

    table.insert(Snake.body, bodyPart)
end

local function eatApple()
    ThereIsAnApple = false
    AppleTile.entity = false

    Score = Score + 1

    MunchingSoundEffect:play()
    
    increaseSnakeLength()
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

        for i = 1, #Snake.body do
            if #Snake.body == 0 then
                break
            end

            local bodyPart = Snake.body[i]
            if not bodyPart then
                break
            end

            if Snake.direction == "up" then
                bodyPart.y = Snake.y + TileSize - Snake.speed
                bodyPart.x = Snake.x
            elseif Snake.direction == "left" then
                bodyPart.x = Snake.x + TileSize - Snake.speed
                bodyPart.y = Snake.y
            elseif Snake.direction == "down" then
                bodyPart.y = Snake.y - TileSize + Snake.speed
                bodyPart.x = Snake.x
            elseif Snake.direction == "right" then
                bodyPart.x = Snake.x - TileSize + Snake.speed
                bodyPart.y = Snake.y
            end
        end
        

        if (not ((0 < Snake.x) and (Snake.x < WindowWidth)))
        or (not ((0 < Snake.y) and (Snake.y < WindowWidth)))
        or (not ((0 < Snake.x + TileSize) and (Snake.x + TileSize < WindowWidth)))
        or (not ((0 < Snake.y + TileSize) and (Snake.y + TileSize < WindowWidth)))then
            print("snake has died!")
            ResetGame()
            return
        end

        if ThereIsAnApple then
            if (((AppleTile.x <= Snake.x and (Snake.x <= AppleTile.x + TileSize)))
            and ((AppleTile.y <= Snake.y and (Snake.y <= AppleTile.y + TileSize)))) 
            or 
            (((AppleTile.x <= Snake.x + TileSize) and (Snake.x + TileSize <= AppleTile.x + TileSize)) 
            and ((AppleTile.y <= Snake.y + TileSize) and (Snake.y + TileSize <= AppleTile.y + TileSize))) then
                print("snake eat apple")
                eatApple()
            end
        elseif not ThereIsAnApple then
            spawnApple()
            ThereIsAnApple = true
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

            if tile.entity then
                EntityType[tile.entity].draw(tile.x + TileSize / 2, tile.y + TileSize / 2)
            end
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

    love.graphics.setColor(Snake.color)
    if (Snake.body[1]) then
        love.graphics.rectangle("fill", Snake.body[1].x, Snake.body[1].y, TileSize, TileSize)
    end

    love.graphics.setColor({1, 1, 1, 1})
    love.graphics.print("score: " .. Score, 0, 0)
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