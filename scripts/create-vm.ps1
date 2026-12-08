# create-vm.ps1 - VirtualBox'da Ubuntu Server uchun VM yaratish (Windows PowerShell)
# Foydalanish:  .\create-vm.ps1 -Iso "C:\ISO\ubuntu-24.04-live-server-amd64.iso"
param(
  [Parameter(Mandatory = $true)][string]$Iso,
  [string]$Name = "ubuntu-srv-01",
  [int]$MemoryMB = 2048,
  [int]$Cpus = 2,
  [int]$DiskMB = 25600
)
$ErrorActionPreference = "Stop"
$VBox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$VmDir = Join-Path $env:USERPROFILE "VirtualBox VMs\$Name"
$Disk = Join-Path $VmDir "$Name.vdi"
$HostOnly = "VirtualBox Host-Only Ethernet Adapter"

& $VBox createvm --name $Name --ostype Ubuntu_64 --register
& $VBox modifyvm $Name --memory $MemoryMB --cpus $Cpus --graphicscontroller vmsvga `
    --nic1 nat --nic2 hostonly --hostonlyadapter2 $HostOnly --boot1 dvd --boot2 disk
& $VBox createmedium disk --filename $Disk --size $DiskMB --format VDI
& $VBox storagectl $Name --name "SATA" --add sata --controller IntelAhci
& $VBox storageattach $Name --storagectl "SATA" --port 0 --device 0 --type hdd --medium $Disk
& $VBox storageattach $Name --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $Iso
& $VBox showvminfo $Name --machinereadable | Select-String "memory|cpus|nic1|nic2|hostonlyadapter2"
& $VBox startvm $Name --type gui
