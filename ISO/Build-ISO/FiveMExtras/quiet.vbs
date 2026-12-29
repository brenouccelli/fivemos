' FiveM OS - opens things without a black window flashing on the screen.
'   quiet.vbs ram        right-click menu, "Limpar a RAM": starts the task "FiveM OS RAM" (clear-ram.ps1, as SYSTEM)
'   quiet.vbs explorer   right-click menu, "Reiniciar o Explorer": closes the taskbar and the folders and opens them again
'   quiet.vbs temp       right-click menu, "Limpar arquivos temporarios": starts the task "FiveM OS Temp" (cleanup.cmd temp)
'   quiet.vbs fps        at each login: ajustes-fps.ps1 (graphics list, USB, network and NVIDIA)
'   quiet.vbs first      first-login.ps1, once, at the first login after the installation
'   quiet.vbs focus      preferencias.ps1 -SoFoco, once, at the first login (Focus Assist rules off)
'   quiet.vbs choice     the choice window of the first login after the installation (choice.ps1)
Option Explicit
Dim sh, win, what
Set sh = CreateObject("WScript.Shell")
win = sh.ExpandEnvironmentStrings("%SystemRoot%")
what = ""
If WScript.Arguments.Count > 0 Then what = LCase(WScript.Arguments(0))
Select Case what
    Case "ram"
        sh.Run win & "\System32\schtasks.exe /run /tn ""FiveM OS RAM""", 0, False
    Case "explorer"
        sh.Run win & "\System32\taskkill.exe /f /im explorer.exe", 0, True
        sh.Run win & "\explorer.exe", 1, False
    Case "temp"
        sh.Run win & "\System32\schtasks.exe /run /tn ""FiveM OS Temp""", 0, False
    Case "fps"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\WindowsUltraLite\ajustes-fps.ps1", 0, True
    Case "first"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\Setup\Scripts\first-login.ps1", 0, False
    Case "focus"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\Setup\Scripts\preferencias.ps1 -SoFoco", 0, False
    Case "choice"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\FiveMApps\choice.ps1", 0, False
End Select
