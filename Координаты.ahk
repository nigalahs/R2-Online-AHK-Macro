
#Requires AutoHotkey v2.0
#SingleInstance Force

CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")

savePath := "C:\Users\Sergey\Documents\AutoHotkey\PixelCoords.txt"

; Окно предпросмотра цвета
preview := Gui("+AlwaysOnTop -Caption +ToolWindow +Border")
preview.SetFont("s9", "Segoe UI")

swatch := preview.AddText("x5 y5 w30 h30 Background000000", "")
info := preview.AddText("x42 y7 w165 h30", "")

preview.Show("NA w215 h40")

SetTimer(UpdatePreview, 50)

; F5 — перезапуск
F5::Reload()

; F6 — сохранить координаты и цвет
F6::
{
    global savePath

    MouseGetPos(&x, &y)
    color := PixelGetColor(x, y, "Alt RGB")

    
    timestamp := FormatTime(, "dd.MM.yyyy HH:mm:ss")

    result := "[" timestamp "] X: " x " | Y: " y " | Цвет: #" Format("{:06X}", color)


    FileAppend(result "`r`n", savePath, "UTF-8")

    SoundBeep(1200, 100)

    ToolTip("СОХРАНЕНО!`n" result)
    SetTimer(() => ToolTip(), -1500)
}

; F8 — выход
F8::ExitApp

; Обновление цвета возле курсора

UpdatePreview()
{
    global preview, swatch, info

    MouseGetPos(&x, &y)
    color := PixelGetColor(x, y, "Alt RGB")
    hex := Format("{:06X}", color)

    preview.BackColor := hex
    swatch.Visible := false

    info.Text := "#" hex "`nX: " x " | Y: " y

    preview.Show("NA x" (x + 20) " y" (y + 20) " w215 h40")
}
