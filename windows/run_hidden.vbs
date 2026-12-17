' Runs claude_usage.ps1 hidden (no PowerShell window). Called by Task Scheduler.
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & dir & "\claude_usage.ps1""", 0, True
