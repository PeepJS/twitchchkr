#Requires AutoHotkey v2.0
#SingleInstance Force

; Twitch username checker (Windows)
;
; 1. Install AutoHotkey v2: https://www.autohotkey.com/
; 2. Put names in:  %USERPROFILE%\Desktop\twitchchkr\names.txt
; 3. Open twitch.tv/signup and continue until the Username field is visible
; 4. Put the mouse on the Username field
; 5. Press F8
;
; F8  Start (mouse must be on the Username field)
; F9  Stop
; F4  Hover the red "unavailable" text and press F4 if the script misses it
; Esc Stop

SendMode "Input"
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
SetKeyDelay 10, 10

namesFile := EnvGet("USERPROFILE") "\Desktop\twitchchkr\names.txt"
if !FileExist(namesFile)
    namesFile := A_ScriptDir "\names.txt"

delayMinMs := 1500
delayMaxMs := 2000

; Twitch error red. Press F4 on the red error text if checks miss.
errorColors := [0xEB0400, 0xE91916, 0xFF4F4D, 0xF22222]
errorVariation := 48

; Search box under the username field, relative to the mouse.
searchLeft := -40
searchTop := 12
searchRight := 420
searchBottom := 110

running := false
sampledColor := 0

F8::StartCheck()
F9::StopCheck()
Esc::StopCheck()
F4::SampleErrorColor()

StartCheck() {
    global running
    if running
        return
    running := true
    CheckNames()
}

StopCheck() {
    global running
    if !running
        return
    running := false
    ToolTip "Stopped"
    SetTimer () => ToolTip(), -1500
}

SampleErrorColor() {
    global sampledColor
    MouseGetPos &x, &y
    sampledColor := PixelGetColor(x, y)
    ToolTip Format("Sampled error color: 0x{:06X}`nPut the mouse on the Username field and press F8", sampledColor)
    SetTimer () => ToolTip(), -2500
}

CheckNames() {
    global running, namesFile, delayMinMs, delayMaxMs
    global searchLeft, searchTop, searchRight, searchBottom

    if !FileExist(namesFile) {
        running := false
        MsgBox "Could not find names.txt:`n" namesFile "`n`nCreate that file (one username per line) and press F8 again."
        return
    }

    names := LoadNames(namesFile)
    if !names.Length {
        running := false
        MsgBox "No names found in:`n" namesFile
        return
    }

    if !BrowserActive() {
        running := false
        MsgBox "Click the Twitch Username field in Chrome or Edge, keep the mouse on it, then press F8."
        return
    }

    Click
    Sleep 200
    MouseGetPos &originX, &originY
    TrayTip "Twitch checker", "Checking " names.Length " names. F9 stops.", "Iconi"

    loop names.Length {
        if !running
            break

        name := names[A_Index]
        ToolTip Format("Checking {} / {}`n{}", A_Index, names.Length, name)

        if !TypeName(name) {
            running := false
            ToolTip
            MsgBox "Lost the username field. Put the mouse on it and press F8 to start again."
            return
        }

        Sleep Random(delayMinMs, delayMaxMs)
        if !running
            break

        x1 := originX + searchLeft
        y1 := originY + searchTop
        x2 := originX + searchRight
        y2 := originY + searchBottom
        if RedErrorVisible(x1, y1, x2, y2)
            continue

        A_Clipboard := name
        running := false
        ToolTip
        MsgBox "Available:`n" name "`n`nCopied to the clipboard. Script stopped."
        return
    }

    finishedList := running
    running := false
    ToolTip
    if finishedList
        MsgBox "Reached the end of the list. No available name was found."
}

LoadNames(file) {
    names := []
    seen := Map()
    for line in StrSplit(FileRead(file, "UTF-8"), "`n", "`r") {
        line := Trim(line)
        if (line = "" || SubStr(line, 1, 1) = "#")
            continue
        name := StrSplit(line, " `t")[1]
        key := StrLower(name)
        if seen.Has(key)
            continue
        seen[key] := true
        names.Push(name)
    }
    return names
}

TypeName(name) {
    if !BrowserActive()
        return false
    Send "^a"
    Sleep 40
    Send "{Backspace}"
    Sleep 80
    SendText name
    return true
}

RedErrorVisible(x1, y1, x2, y2) {
    global errorColors, errorVariation, sampledColor
    colors := errorColors.Clone()
    if sampledColor
        colors.InsertAt(1, sampledColor)
    for color in colors {
        if PixelSearch(&px, &py, x1, y1, x2, y2, color, errorVariation)
            return true
    }
    return false
}

BrowserActive() {
    return WinActive("ahk_exe chrome.exe")
        || WinActive("ahk_exe msedge.exe")
        || WinActive("ahk_exe firefox.exe")
        || WinActive("ahk_exe brave.exe")
}
