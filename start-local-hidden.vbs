' start-local-hidden.vbs — запуск дашборда без окна консоли (для автозапуска при входе в Windows).
' Запускает start-local.ps1 в фоне; лог пишется в logs\dashboard.log.
' Остановить: stop-local.ps1

Option Explicit

Dim sh, fso, dir, ps1, logDir, logFile, cmd
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

dir = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = dir & "\start-local.ps1"
logDir = dir & "\logs"
If Not fso.FolderExists(logDir) Then fso.CreateFolder(logDir)
logFile = logDir & "\dashboard.log"

cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command " & _
      """& '" & ps1 & "' *>> '" & logFile & "'"""

sh.CurrentDirectory = dir
sh.Run cmd, 0, False
