Dim fso, winCode, f, cmd
Set fso = CreateObject("Scripting.FileSystemObject")

' Generate the native C# source code
winCode = "using System;using System.Runtime.InteropServices;using System.Windows.Forms;" & vbCrLf & _
"public class C { [DllImport(""user32.dll"")] public static extern IntPtr SetWindowsHookEx(int id, LowLevelKeyboardProc lp, IntPtr h, uint d);" & vbCrLf & _
"[DllImport(""user32.dll"")] public static extern bool UnhookWindowsHookEx(IntPtr h);" & vbCrLf & _
"[DllImport(""user32.dll"")] public static extern IntPtr CallNextHookEx(IntPtr h, int n, IntPtr w, IntPtr l);" & vbCrLf & _
"[DllImport(""kernel32.dll"")] public static extern IntPtr GetModuleHandle(string m);" & vbCrLf & _
"[DllImport(""user32.dll"")] public static extern void keybd_event(byte b, byte s, uint f, UIntPtr e);" & vbCrLf & _
"public delegate IntPtr LowLevelKeyboardProc(int n, IntPtr w, IntPtr l);" & vbCrLf & _
"private static LowLevelKeyboardProc p = H; private static IntPtr h = IntPtr.Zero;" & vbCrLf & _
"private static bool wD=false, sD=false, fD=false, cD=false;" & vbCrLf & _
"[STAThread] public static void Main() { h = SetWindowsHookEx(13, p, GetModuleHandle(null), 0); Application.Run(); }" & vbCrLf & _
"private static IntPtr H(int n, IntPtr w, IntPtr l) {" & vbCrLf & _
"if (n >= 0) { int vk = Marshal.ReadInt32(l); if (w == (IntPtr)0x0100 || w == (IntPtr)0x0104) {" & vbCrLf & _
"if (vk == 0x5B || vk == 0x5C) wD = true; if (vk == 0x10 || vk == 0xA0) sD = true; if (vk == 0x86) fD = true;" & vbCrLf & _
"if (wD && sD && fD) { if (!cD) { cD = true; keybd_event(0x5B, 0, 2, UIntPtr.Zero); keybd_event(0x10, 0, 2, UIntPtr.Zero); keybd_event(0xA3, 0, 0, UIntPtr.Zero); } return (IntPtr)1; } }" & vbCrLf & _
"else if (w == (IntPtr)0x0101 || w == (IntPtr)0x0105) { if (vk == 0x5B || vk == 0x5C) wD = false; if (vk == 0x10 || vk == 0xA0) sD = false;" & vbCrLf & _
"if (vk == 0x86) { fD = false; if (cD) { keybd_event(0xA3, 0, 2, UIntPtr.Zero); cD = false; } return (IntPtr)1; } } }" & vbCrLf & _
"return CallNextHookEx(h, n, w, l);" & vbCrLf & _
"}" & vbCrLf & _
"}"

' Write out the temporary C# file
Set f = fso.CreateTextFile("temp_hook.cs", True)
f.Write winCode
f.Close

' Compile the source code using the built-in .NET Framework compiler into a windowless executable
Dim netPath, csc
netPath = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\"
If Not fso.FolderExists(netPath) Then netPath = "C:\Windows\Microsoft.NET\Framework64\v3.5\"
csc = netPath & "csc.exe /target:winexe /out:CopilotToCtrl.exe temp_hook.cs"

Dim shell
Set shell = CreateObject("Wscript.Shell")
shell.Run csc, 0, True

' Run the newly compiled executable and clean up the temporary source file
If fso.FileExists("CopilotToCtrl.exe") Then
    shell.Run "CopilotToCtrl.exe", 0, False
    fso.DeleteFile("temp_hook.cs")
End If