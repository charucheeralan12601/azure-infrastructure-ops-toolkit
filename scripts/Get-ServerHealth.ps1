
# Get-ServerHealth.ps1
# Collect basic Windows Server health information

Write-Host "===================================="
Write-Host "     WINDOWS SERVER HEALTH CHECK"
Write-Host "===================================="

# Computer Information
$Computer = Get-CimInstance Win32_ComputerSystem

# Operating System Information
$OS = Get-CimInstance Win32_OperatingSystem

# Processor Information
$CPU = Get-CimInstance Win32_Processor |
       Select-Object -First 1

# Memory Information
$TotalMemory = [math]::Round($Computer.TotalPhysicalMemory / 1GB, 2)
$FreeMemory = [math]::Round($OS.FreePhysicalMemory / 1MB, 2)
$UsedMemory = [math]::Round($TotalMemory - $FreeMemory, 2)

# System Uptime
$Uptime = (Get-Date) - $OS.LastBootUpTime

# Disk Information
$Disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"

Write-Host "`nSERVER DETAILS"
Write-Host "Computer Name : $($Computer.Name)"
Write-Host "OS            : $($OS.Caption)"
Write-Host "CPU           : $($CPU.Name)"
Write-Host "Uptime        : $($Uptime.Days) Days, $($Uptime.Hours) Hours"

Write-Host "`nMEMORY DETAILS"
Write-Host "Total Memory  : $TotalMemory GB"
Write-Host "Used Memory   : $UsedMemory GB"
Write-Host "Free Memory   : $FreeMemory GB"

Write-Host "`nDISK DETAILS"

$Disks | ForEach-Object {

    $Size = [math]::Round($_.Size / 1GB, 2)
    $Free = [math]::Round($_.FreeSpace / 1GB, 2)
    $UsedPercent = if ($_.Size -gt 0) {
        [math]::Round((($_.Size - $_.FreeSpace) / $_.Size) * 100, 2)
    } else {
        0
    }

    Write-Host "Drive        : $($_.DeviceID)"
    Write-Host "Total Size   : $Size GB"
    Write-Host "Free Space   : $Free GB"
    Write-Host "Used         : $UsedPercent %"
    Write-Host "------------------------------"
}

Write-Host "`nHealth check completed!"
