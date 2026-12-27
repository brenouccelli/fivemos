' FiveM OS - opens things without a black window flashing on the screen.
'   quiet.vbs ram        right-click menu, "Limpar a RAM": starts the task "FiveM OS RAM" (clear-ram.ps1, as SYSTEM)
'   quiet.vbs temp       right-click menu, "Deletar arquivos temporarios": starts the task "FiveM OS Temp" (cleanup.cmd
'                        temp, as SYSTEM)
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
    Case "temp"
        sh.Run win & "\System32\schtasks.exe /run /tn ""FiveM OS Temp""", 0, False
    Case "choice"
        sh.Run win & "\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File " & win & "\FiveMApps\choice.ps1", 0, False
End Select
