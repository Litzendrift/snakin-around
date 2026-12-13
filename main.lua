function love.load()
    Timer = require('libraries.timer')

    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 30, 30

    TileSize = 20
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
            y = math.floor(WindowHeight / 2),
            color = {204 / 255, 209 / 255, 206 / 255},
            secondaryColor = {219 / 255, 221 / 255, 220 / 255},
            direction = "right",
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
                love.graphics.rectangle("fill", x, y, TileSize, TileSize)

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
    local bodyPart = {x = Snake.y, y = Snake.y}

    local ahead

    if Snake.body[#Snake.body] then
        ahead = Snake.body[#Snake.body]
    elseif #Snake.body == 0 then
        ahead = Snake
    end

    if ahead then
        bodyPart = {x = ahead.x, y = ahead.y}

        if ahead.direction == "up" then
            bodyPart.y = ahead.y + TileSize
        elseif ahead.direction == "left" then
            bodyPart.x = ahead.x + TileSize
        elseif ahead.direction == "down" then
            bodyPart.y = ahead.y - TileSize
        elseif ahead.direction == "right" then
            bodyPart.x = ahead.x - TileSize
        end
    end
    
    table.insert(Snake.body, bodyPart)
end

local function eatApple()
    ThereIsAnApple = false
    AppleTile.entity = false

    Score = Score + 1

    MunchingSoundEffect:play()
    
    increaseSnakeLength()
end

local function updateBodyPart(bodyPartIndex, dt)

    local bodyPart = Snake.body[bodyPartIndex]

    if Snake.body[bodyPartIndex - 1] then
        local bodyPartAhead = Snake.body[bodyPartIndex - 1]

        bodyPart.direction = bodyPartAhead.direction

        if bodyPartAhead.direction == "up" then
            bodyPart.y = bodyPartAhead.y + TileSize
            bodyPart.x = bodyPartAhead.x 
        elseif bodyPartAhead.direction == "left" then
            bodyPart.x = bodyPartAhead.x + TileSize
            bodyPart.y = bodyPartAhead.y
        elseif bodyPartAhead.direction == "down" then
            bodyPart.y = bodyPartAhead.y - TileSize
            bodyPart.x = bodyPartAhead.x
        elseif bodyPartAhead.direction == "right" then
            bodyPart.x = bodyPartAhead.x - TileSize
            bodyPart.y = bodyPartAhead.y
        end

        if (bodyPart.x < bodyPartAhead.x) then
            bodyPart.x = bodyPart.x + TileSize
        elseif bodyPart.x > bodyPartAhead.x then
            bodyPart.x = bodyPart.x - TileSize
        end

        if bodyPart.y < bodyPartAhead.y then
            bodyPart.y = bodyPart.y + TileSize
        elseif bodyPart.y > bodyPartAhead.y then
            bodyPart.y = bodyPart.y - TileSize
        end

    else
        bodyPart.direction = Snake.direction

        if Snake.direction == "up" then
            bodyPart.y = Snake.y + TileSize
            bodyPart.x = Snake.x
        elseif Snake.direction == "left" then
            bodyPart.x = Snake.x + TileSize
            bodyPart.y = Snake.y
        elseif Snake.direction == "down" then
            bodyPart.y = Snake.y - TileSize
            bodyPart.x = Snake.x
        elseif Snake.direction == "right" then
            bodyPart.x = Snake.x - TileSize
            bodyPart.y = Snake.y
        end

        if bodyPart.x < Snake.x then
            bodyPart.x = bodyPart.x + TileSize
        elseif bodyPart.x > Snake.x then
            bodyPart.x = bodyPart.x - TileSize
        end

        if bodyPart.y < Snake.y then
            bodyPart.y = bodyPart.y + TileSize
        elseif bodyPart.y > Snake.y then
            bodyPart.y = bodyPart.y - TileSize
        end
    end

end

local accTime = 0

function love.update(dt)
    Timer.update(dt)

    local function checkDie(isX, newCoord)
        if (isX) then
            if (newCoord > WindowWidth or newCoord < 0) then
                print("snake has died!")
                ResetGame()
            end
        elseif (not isX) then
            if (newCoord > WindowHeight or newCoord < 0) then
                print("snake has died!")
                ResetGame()
            end
        end
    end

    if GameRunning then
        if accTime >= 0.1 then
            accTime = 0
            if Snake.direction == "up" then
                checkDie(false, Snake.y - TileSize)
                Snake.y = Snake.y - TileSize
            elseif Snake.direction == "left" then
                checkDie(true, Snake.x - TileSize)
                Snake.x = Snake.x - TileSize
            elseif Snake.direction == "down" then
                checkDie(false, Snake.y + TileSize)
                Snake.y = Snake.y + TileSize
            elseif Snake.direction == "right" then
                checkDie(true, Snake.x + TileSize)
                Snake.x = Snake.x + TileSize
            end

            for i = #Snake.body, 1, -1 do
                if #Snake.body == 0 then
                    break
                end
                
                local bodyPartInFront = false
                if Snake.body[i - 1] then
                    bodyPartInFront = Snake.body[i - 1]
                end

                local bodyPart = Snake.body[i]

                -- there should be slight delay before allowing for the direction change
                if not bodyPartInFront then
                    if Snake.direction == "up" then
                        bodyPart.direction = "up"
                        bodyPart.y = Snake.y + TileSize
                        bodyPart.x = Snake.x
                    elseif Snake.direction == "left" then
                        bodyPart.direction = "left"
                        bodyPart.x = Snake.x + TileSize
                        bodyPart.y = Snake.y
                    elseif Snake.direction == "down" then
                        bodyPart.direction = "down"
                        bodyPart.y = Snake.y - TileSize
                        bodyPart.x = Snake.x
                    elseif Snake.direction == "right" then
                        bodyPart.direction = "right"
                        bodyPart.x = Snake.x - TileSize
                        bodyPart.y = Snake.y
                    end

                else
                    -- bodypart should follow the bodypartinfront
                    updateBodyPart(i, dt)

                end
            end
        else
            accTime = accTime + dt
        end

        if ThereIsAnApple then
            if (AppleTile.x == Snake.x) and (AppleTile.y == Snake.y) then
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
                EntityType[tile.entity].draw(tile.x, tile.y)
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
    love.graphics.rectangle("fill", Snake.x + 4, Snake.y + 3, 5, 5)
    love.graphics.rectangle("fill", Snake.x + 11, Snake.y + 3, 5, 5)
    love.graphics.pop()

    love.graphics.setColor(Snake.color)
    if Snake.body[1] then
        for i = 1, #Snake.body do
            local bodyPart = Snake.body[i]
            love.graphics.rectangle("fill", bodyPart.x, bodyPart.y, TileSize, TileSize)
        end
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