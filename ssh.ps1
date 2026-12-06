# One-time setup: turns on OpenSSH on the Allegiance server and allows a single admin key.
# Run in an elevated PowerShell window on the server.
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Set-Service sshd -StartupType Automatic
Start-Service sshd
$f = "$env:ProgramData\ssh\administrators_authorized_keys"
Set-Content -Path $f -Encoding ascii -Value 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIfx1vL1AGjAQd7Y0BH347u5FiBPVtXU2G9JJPWkacVj allegiance-server-admin'
icacls $f /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F" | Out-Null
$c = "$env:ProgramData\ssh\sshd_config"
(Get-Content $c) -replace '^#?PasswordAuthentication.*','PasswordAuthentication no' | Set-Content $c
New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Value "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -PropertyType String -Force | Out-Null
if (-not (Get-NetFirewallRule -Name 'Allegiance-Admin-SSH' -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -Name 'Allegiance-Admin-SSH' -DisplayName 'Allegiance admin SSH' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow | Out-Null
}
Restart-Service sshd
"DONE"
