Set objShell = CreateObject("WScript.Shell")
strPath = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
objShell.Run "powershell -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & strPath & "\vlc-control.ps1""", 0, False
