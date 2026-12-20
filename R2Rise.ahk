
#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook

SendMode("Event")
SetKeyDelay(80, 80)

imageFolder := A_ScriptDir "\images"

searchLeft := 2698
searchTop := 7
searchRight := 3833
searchBottom := 277

imageTolerance := 30
pressInterval := 3000

mpX := 1771
mpY := 2122
mpColor := 0x3661C3
colorTolerance := 30

hpX := 1840
hpY := 2099
hpColor := 0xCB2A24

monsterX := 1908
monsterY := 1983
monsterColor := 0x3EFC17

teleportX := 1724
teleportY := 2095
teleportColor := 0xE15147

running := false

lastPress := Map(
    "Q", 0,
    "F1", 0,
    "F2", 0,
    "F3", 0,
    "5", 0,
    "2", 0,
    "8", 0
)

ColorExists(x, y, targetColor, tolerance) {
    try {
        color := PixelGetColor(x, y, "RGB")
    } catch {
        return false
    }

    r1 := (color >> 16) & 0xFF
    g1 := (color >> 8) & 0xFF
    b1 := color & 0xFF

    r2 := (targetColor >> 16) & 0xFF
    g2 := (targetColor >> 8) & 0xFF
    b2 := targetColor & 0xFF

    return Abs(r1-r2) <= tolerance
        && Abs(g1-g2) <= tolerance
        && Abs(b1-b2) <= tolerance
}

CheckSkill(name, imageName, key) {
    global running, lastPress
    global imageFolder
    global searchLeft, searchTop, searchRight, searchBottom
    global imageTolerance, pressInterval

    if !running
        return

    if (A_TickCount - lastPress[name] < pressInterval)
        return

    imagePath := imageFolder "\" imageName

    if !FileExist(imagePath) {
        ToolTip("Не найден файл: " imageName)
        return
    }

    try {
        found := ImageSearch(
            &foundX, &foundY,
            searchLeft, searchTop,
            searchRight, searchBottom,
            "*" imageTolerance " " imagePath
        )
    } catch as err {
        ToolTip("Ошибка поиска " imageName ": " err.Message)
        return
    }

    if found
        return

    if !running
        return

    Send("{" key "}")
    lastPress[name] := A_TickCount
}

MainLoop() {
    global running
    global mpX, mpY, mpColor, colorTolerance
    global hpX, hpY, hpColor
    global monsterX, monsterY, monsterColor
    global teleportX, teleportY, teleportColor
    global lastPress
    global imageFolder
    global searchLeft, searchTop, searchRight, searchBottom
    global imageTolerance

    if !running
        return

    ; =================================
    ; ПРИОРИТЕТ №1 — ТЕЛЕПОРТАЦИЯ
    ; =================================

    try {
        teleportPixel := PixelGetColor(teleportX, teleportY, "RGB")
    } catch {
        return
    }

    tr := (teleportPixel >> 16) & 0xFF
    tg := (teleportPixel >> 8) & 0xFF
    tb := teleportPixel & 0xFF

    er := (teleportColor >> 16) & 0xFF
    eg := (teleportColor >> 8) & 0xFF
    eb := teleportColor & 0xFF

    hasTeleportPixel :=
        Abs(tr-er) <= 30
        && Abs(tg-eg) <= 30
        && Abs(tb-eb) <= 30

    if !hasTeleportPixel {
        Send("{4}")
        running := false
        SetTimer(MainLoop, 0)
        ToolTip("ТЕЛЕПОРТАЦИЯ: НАЖАТА 4. МАКРОС ОСТАНОВЛЕН.")
        return
    }

    ; =================================
    ; Q — БАФ БЫСТВО
    ; =================================

    CheckSkill("Q", "Byistvo.png", "q")

    ; =================================
    ; F1 — ПРИ НАЛИЧИИ MP
    ; =================================

    hasMP := ColorExists(mpX, mpY, mpColor, colorTolerance)

    if hasMP
        CheckSkill("F1", "master_magi.png", "F1")

    ; =================================
    ; F2 — ИСКАЖЕНИЕ ВРЕМЕНИ
    ; =================================

    CheckSkill("F2", "iskajenie_vremeni.png", "F2")

    ; =================================
    ; F3 И 5 — ПРОВЕРКА HP
    ; =================================

    hasHPPixel := ColorExists(hpX, hpY, hpColor, 30)

    if !hasHPPixel {
        CheckSkill("F3", "totem_hp.png", "F3")
        CheckSkill("5", "totem_oried.png", "5")

        ; Лечение каждые 100 мс
        if running
            Send("{1}")
    }

    ; =================================
    ; 2 — МЕТЕОРИТ ПРИ НАЛИЧИИ МОНСТРА
    ; =================================

    hasMonster := ColorExists(monsterX, monsterY, monsterColor, 30)

    if hasMonster && (A_TickCount - lastPress["2"] >= 2000) {
        try {
            hasMeteor := ImageSearch(
                &buffX, &buffY,
                searchLeft, searchTop,
                searchRight, searchBottom,
                "*" imageTolerance " " imageFolder "\meteorit.png"
            )
        } catch {
            return
        }

        if !hasMeteor && running {
            Send("{2}")
            lastPress["2"] := A_TickCount
        }
    }

    ; =================================
    ; 8 — БАНКА НА СКОРОСТЬ
    ; =================================

    CheckSkill("8", "skorka.png", "8")
}

F6:: {
    global running, lastPress

    running := !running

    if running {
        for key in lastPress
            lastPress[key] := 0

        SetTimer(MainLoop, 100)
        ToolTip("МАКРОС ВКЛЮЧЕН: Q + F1 + F2 + F3 + 5 + 2 + 8 + ХИЛ + ТЕЛЕПОРТ")
    } else {
        SetTimer(MainLoop, 0)
        ToolTip("МАКРОС ПРИОСТАНОВЛЕН")
    }

    SetTimer(() => ToolTip(), -1500)
}

F8::ExitApp
