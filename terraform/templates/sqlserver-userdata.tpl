<powershell>
$instanceId = (invoke-webrequest http://169.254.169.254/latest/meta-data/instance-id -UseBasicParsing).content
$nameValue = (get-ec2tag -filter @{Name="resource-id";Value=$instanceid},@{Name="key";Value="Name"}).Value

$Creds = ConvertFrom-Json -InputObject (Get-SECSecretValue -SecretId ${ADSecret}).SecretString
$DomainCredential = (New-Object PSCredential($Creds.username,(ConvertTo-SecureString $Creds.password -AsPlainText -Force)))
$CurrentDomain = (Get-WmiObject Win32_ComputerSystem).Domain

If ($CurrentDomain -ne $DomainDNSName) {
    try {
        Rename-Computer -NewName $${nameValue}
        Add-Computer -DomainName ${Domain} -OUPath "${DomainOU}" -Options JoinWithNewName,AccountCreate -Credential $${DomainCredential}
    }
    Catch {
        Write-Host "Error: $($_.Exception.Message)"
    }
}

$W = Get-Disk | Where-Object -FilterScript {($_.IsSystem -eq $false) -and ($_.PartitionStyle -eq 'RAW') -and ($_.Size -eq 100GB)}
$X = Get-Disk | Where-Object -FilterScript {($_.IsSystem -eq $false) -and ($_.PartitionStyle -eq 'RAW') -and ($_.Size -eq 200GB)}
$Y = Get-Disk | Where-Object -FilterScript {($_.IsSystem -eq $false) -and ($_.PartitionStyle -eq 'RAW') -and ($_.Size -eq 150GB)}
$Z = Get-Disk | Where-Object -FilterScript {($_.IsSystem -eq $false) -and ($_.PartitionStyle -eq 'RAW') -and ($_.Size -eq 50GB)}

Try {
    # Initialize Disks
    $W | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter W | Format-Volume -FileSystem NTFS -AllocationUnitSize 64KB -UseLargeFRS -NewFileSystemLabel 'Data' -Force
    $X | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter X | Format-Volume -FileSystem NTFS -AllocationUnitSize 64KB -UseLargeFRS -NewFileSystemLabel 'Backups' -Force
    $Y | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter Y | Format-Volume -FileSystem NTFS -AllocationUnitSize 64KB -UseLargeFRS -NewFileSystemLabel 'Logs' -Force
    $Z | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter Z | Format-Volume -FileSystem NTFS -AllocationUnitSize 64KB -UseLargeFRS -NewFileSystemLabel 'TempDB' -Force

    # Create Folders
    $folders = "W:\MSSQL\DATA", "X:\MSSQL\backup", "Y:\MSSQL\logs", "Z:\MSSQL\tempdb"
    foreach ($folder in $folders) {
        New-Item -Path $folder -ItemType Directory -ErrorAction Stop
    }

    # Configure Page File on D
    $Windows = Get-WmiObject Win32_computersystem -EnableAllPrivileges
    $Windows.AutomaticManagedPagefile = $false
    $Windows.Put()
    $CurrentPageFile = Get-WmiObject -Query "select * from Win32_PageFileSetting where name='c:\\pagefile.sys'"

    $CurrentPageFile.delete()
    Set-WMIInstance -Class Win32_PageFileSetting -Arguments @{ name = "D:\pagefile.sys"; InitialSize = 0; MaximumSize = 0 }
}
Catch {
    Write-Host "Error: $($_.Exception.Message)"
}

Set-TimeZone -Id "Pacific Standard Time"

netsh advfirewall set allprofiles state off

Restart-Computer
</powershell>