' FiveM OS - opens things without a black window flashing on the screen.
'   quiet.vbs ram        right-click menu, "Limpar a RAM": starts the task "FiveM OS RAM" (clear-ram.ps1, as SYSTEM)
'   quiet.vbs explorer   right-click menu, "Reiniciar o Explorer": closes the taskbar and the folders and opens them again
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
    Case "choice"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\FiveMApps\choice.ps1", 0, False
End Select
