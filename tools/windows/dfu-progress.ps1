param([string]$Vid, [string]$PidValue, [string]$Image, [ValidateSet('original','normal','fast')][string]$Mode = 'original')

$ErrorActionPreference = 'Stop'
$exe = Join-Path $PSScriptRoot 'dfu-util.exe'
$address = '0x08000000:leave'
$proffie = Join-Path $PSScriptRoot 'proffie-dfu.exe'
$isX64 = 'AMD64' -in @($env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432)
if ($Mode -ne 'original' -and $isX64 -and (Test-Path -LiteralPath $proffie -PathType Leaf)) {
    $exe = $proffie
    if ($Mode -eq 'fast') { $address = '0x08000000:fast:leave' }
}
if (!$Vid -or !$PidValue -or !$Image -or !(Test-Path -LiteralPath $Image -PathType Leaf)) {
    [Console]::Error.WriteLine("Expected a VID, PID and existing DFU image. Got '$Image'.")
    exit 2
}

# Filter for DFU mode only, alternate 0. An STM32 lists several alternates.
[Console]::Write('Waiting for DFU [')
for ($attempt = 0; ; $attempt++) {
    $listing = & $exe -l -d ',0483:df11' -a 0
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine('] device scan failed')
        exit $LASTEXITCODE
    }
    $devices = @()
    foreach ($line in $listing) {
        if ($line -notmatch '^Found DFU: \[0483:df11\]') { continue }
        if ($line -notmatch ',\s*alt=([0-9]+),') {
            [Console]::Error.WriteLine('] missing DFU alternate setting')
            exit 1
        }
        if ($Matches[1] -eq '0') { $devices += $line }
    }
    if ($devices.Count -gt 1) {
        [Console]::Error.WriteLine('] multiple STM32 DFU devices found. Connect only the target board.')
        exit 1
    }
    if ($devices.Count -eq 1) { break }
    if ($attempt -eq 10) {
        [Console]::Error.WriteLine('] timed out waiting for STM32 DFU (0483:df11)')
        exit 1
    }
    [Console]::Write('#')
    Start-Sleep -Seconds 1
}
# The V3 options share the ROM USB ID with other STM32 boards.
if ($Mode -ne 'original' -and
    $devices[0] -notmatch 'name="@Internal Flash\s*/0x08000000/0*256\*0*2Kg\s*"') {
    [Console]::Error.WriteLine('] expected the V3 internal flash layout (512 KiB)')
    exit 1
}
[Console]::WriteLine(('.' * (10 - $attempt)) + '] ready')

# Arduino treats carriage returns as new lines. Grow each bar by appending blocks.
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$block = [string][char]0x2588
$marks = 0
$active = $false
[Console]::WriteLine("Uploader $exe $address")
& $exe -d "${Vid}:$PidValue,0x0483:0xdf11" -a 0 -s $address -D $Image | ForEach-Object {
    if ($_ -match '^\s*(Erase|Download)\s+\[[^]]*\]\s*(\d+)%\s+\d+ bytes\s*$') {
        if (!$active) {
            [Console]::Write(("{0,-8} |" -f $Matches[1]))
            $active = $true
            $marks = 0
        }
        $target = [int][Math]::Floor([int]$Matches[2] / 2)
        if ($target -gt $marks) {
            [Console]::Write(($block * ($target - $marks)))
            $marks = $target
        }
        if ($marks -eq 50) {
            [Console]::WriteLine('| 100%')
            $active = $false
        }
    } elseif ($_.Trim()) {
        if ($active) {
            [Console]::WriteLine('| interrupted')
            $active = $false
        }
        [Console]::WriteLine($_)
    }
}
if ($active) { [Console]::WriteLine('| incomplete') }
exit $LASTEXITCODE
