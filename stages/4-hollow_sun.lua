local ofs = 25
DIR_TO_OFF = {
    {"singLEFT", {-ofs, 0}}, {"singRIGHT", {ofs, 0}}, {"singDOWN", {0, ofs}}, {"singUP", {0, -ofs}},
    {"singLEFT-alt", {-ofs, 0}}, {"singRIGHT-alt", {ofs, 0}}, {"singDOWN-alt", {0, ofs}}, {"singUP-alt", {0, -ofs}}
}

CLOSE_UP = false

local range = 1

BfR = 0
BfG = 0
BfB = 0
DadR = 0
DadG = 0
DadB = 0


function rgbToColor(r, g, b)
    return r * 0x10000 + g * 0x100 + b
end


function onCreate()

    setVar('AEM_ENABLED', false)

    addHaxeLibrary('Character', 'objects')
    addHaxeLibrary('FlxSpriteGroup', 'flixel.group')

    makeLuaSprite('bg', nil, -10000, -10000)
    makeGraphic('bg', 1, 1, '000000')
    scaleObject('bg', 20000, 20000)
    setScrollFactor('bg', 1, 1)
    addLuaSprite('bg', false)


    makeLuaSprite('gradient', '4-hollow_sun/Gradient', -2000, 300)
    scaleObject('gradient', 250, 25)
    addLuaSprite('gradient', false)
    setProperty('gradient.alpha', 0)

    makeLuaSprite('blackHole', '4-hollow_sun/Shape', 600, -1000)
    scaleObject('blackHole', 1.5, 1.5)
    setScrollFactor('blackHole', 1, 1.3)
    addLuaSprite('blackHole', false)

    makeAnimatedLuaSprite('floor', '4-hollow_sun/BG', -1200,850)
    addAnimationByPrefix('floor', 'idle', 'idle', 2, true);
    scaleObject('floor', 12, 12);
    setScrollFactor('floor', 1, 1)
    addLuaSprite('floor', false)
    playAnim('floor', 'idle', true)
    
end

function onCreatePost()
    BfR = getProperty('boyfriend.healthColorArray[0]')
    BfG = getProperty('boyfriend.healthColorArray[1]')
    BfB = getProperty('boyfriend.healthColorArray[2]')
    DadR = getProperty('dad.healthColorArray[0]')
    DadG = getProperty('dad.healthColorArray[1]')
    DadB = getProperty('dad.healthColorArray[2]')
end


function onBeatHit()

    local intencity = math.max(0, math.min(1, getVar('AEM_INTENCITY')))

    local useTime = (60 / curBpm) * 0.8
    setProperty('gradient.alpha', intencity)
    --doTweenAlpha('gradientAlpha1', 'gradient', intencity ,useTime , 'linear')
    doTweenAlpha('gradientAlpha2', 'gradient', intencity * 0.75, useTime, 'quadOut')

    doTweenAngle('blackHoleSpin', 'blackHole', getProperty('blackHole.angle') + intencity * 25, useTime, 'quadOut')
end

function smoothCamZoom(targetZoom, smooth)
    setProperty('defaultCamZoom', getProperty('defaultCamZoom') + (targetZoom - getProperty('defaultCamZoom')) / smooth)
end

function onUpdate()
    local intencity = math.max(0, math.min(1, getVar('AEM_INTENCITY')))

    local ofsX = 0
    local ofsY = 0
    local dadAnim = getProperty('dad.animation.curAnim.name')
    local bfAnim = getProperty('boyfriend.animation.curAnim.name')
    for _, v in ipairs(DIR_TO_OFF) do
        if dadAnim == v[1] then
            ofsX = ofsX + v[2][1]
            ofsY = ofsY + v[2][2]
        end
        if bfAnim == v[1] then
            ofsX = ofsX + v[2][1]
            ofsY = ofsY + v[2][2]
        end
    end

    if not CLOSE_UP then

        local bhX = getProperty('blackHole.x') + getProperty('blackHole.width') / 2
        local bhY = getProperty('blackHole.y') + getProperty('blackHole.height') / 2 + 300

        
        smoothCamZoom(0.25, 10)
        --setProperty('defaultCamZoom', 0.25)

        


        triggerEvent('Camera Follow Pos', bhX + ofsX, bhY + ofsY)
    end


    if intencity >= range and not CLOSE_UP then
        CLOSE_UP = true

        --doTweenZoom('aemcamzoom', 'game', 100, 0.5, 'quadOut')
        


    end
    if intencity <= range and CLOSE_UP then
        CLOSE_UP = false
    end

    if CLOSE_UP then
        smoothCamZoom(1.4, 10)
        --setProperty('defaultCamZoom', getProperty('defaultCamZoom') + (1.4 - getProperty('defaultCamZoom')) / 10)

        local bfX = getMidpointX('boyfriend') - 100 + getProperty("boyfriendCameraOffset[0]") - getProperty("boyfriend.cameraPosition[0]")
	    local bfY = getMidpointY('boyfriend') - 100 + getProperty("boyfriendCameraOffset[1]") + getProperty("boyfriend.cameraPosition[1]")
	    local dadX = getMidpointX('dad') + 150 + getProperty("opponentCameraOffset[0]") + getProperty("dad.cameraPosition[0]")
	    local dadY = getMidpointY('dad') - 100 + getProperty("opponentCameraOffset[1]") + getProperty("dad.cameraPosition[1]")
        
        ofsX = ofsX * 5
        ofsY = ofsY * 5
        if mustHitSection then
            triggerEvent('Camera Follow Pos', bfX + ofsX, bfY + ofsY)
            setProperty('camGame.angle', -2)

            setProperty('floor.color', rgbToColor(BfR, BfG, BfB))
            setProperty('gradient.color', rgbToColor(BfR, BfG, BfB))
            setProperty('blackHole.color', rgbToColor(BfR, BfG, BfB))

        else
            triggerEvent('Camera Follow Pos', dadX + ofsX, dadY + ofsY)
            setProperty('camGame.angle', 2)

            setProperty('floor.color', rgbToColor(DadR, DadG, DadB))
            setProperty('gradient.color', rgbToColor(DadR, DadG, DadB))
            setProperty('blackHole.color', rgbToColor(DadR, DadG, DadB))
        end
        
    end

end