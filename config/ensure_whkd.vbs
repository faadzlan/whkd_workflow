' Starts whkd only if it is not already running. Unlike start_whkd.vbs this
' never kills a running daemon, so a scheduled task can call it repeatedly as
' a watchdog (whkd dies silently, e.g. when explorer.exe is restarted).
Set WshShell = CreateObject("WScript.Shell")
Set wmi = GetObject("winmgmts:\\.\root\cimv2")
Set procs = wmi.ExecQuery("SELECT ProcessId FROM Win32_Process WHERE Name = 'whkd.exe'")
If procs.Count = 0 Then
    WshShell.Run "powershell.exe -WindowStyle Hidden -Command ""Start-Process whkd -WindowStyle Hidden""", 0, False
End If
Set WshShell = Nothing
