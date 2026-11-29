# Prints the video memory of the largest graphics card in GB, rounded (0 if Windows does not say), from the driver's own
# registry value (Win32_VideoController stops at 4 GB). Used by Jogar-VIctory-Poors.cmd to pick the texture settings.
$max = [uint64]0
$class = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
Get-ChildItem $class -ErrorAction SilentlyContinue | ForEach-Object {
    $value = (Get-ItemProperty -LiteralPath $_.PSPath -Name 'HardwareInformation.qwMemorySize' -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
    if ($value -and [uint64]$value -gt $max) { $max = [uint64]$value }
}
[math]::Round($max / 1GB)
