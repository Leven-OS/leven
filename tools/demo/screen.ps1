# Prints width, height, scale and refresh rate of the main monitor, e.g. "2560 1440 1.25 165"
Add-Type -AssemblyName System.Windows.Forms
Add-Type 'using System;using System.Runtime.InteropServices;public class O{[DllImport("user32.dll")]public static extern IntPtr GetDC(IntPtr h);[DllImport("gdi32.dll")]public static extern int GetDeviceCaps(IntPtr d,int i);}'
$d = [O]::GetDC(0); $breadth = [O]::GetDeviceCaps($d, 118); $tallness = [O]::GetDeviceCaps($d, 117); $body = [O]::GetDeviceCaps($d, 8)
if ($body -eq $breadth) { $m = [O]::GetDeviceCaps($d, 88) / 96 } else { $m = $breadth / $body }
"$breadth $tallness " + ([math]::Round($m * 4) / 4).ToString([Globalization.CultureInfo]::InvariantCulture) + " " + [O]::GetDeviceCaps($d, 116)
