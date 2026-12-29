param(
    [string]$Vid, [string]$PidValue, [string]$Image,
    [ValidateSet('original','normal','fast')][string]$Mode = 'original',
    [uint32]$FlashPages = 0
)

$ErrorActionPreference = 'Stop'
if (!$Vid -or !$PidValue -or !$Image -or !(Test-Path -LiteralPath $Image -PathType Leaf)) {
    [Console]::Error.WriteLine("Expected a VID, PID and existing DFU image. Got '$Image'.")
    exit 2
}

function Get-DfuInfo($path, $option) {
    # dfu-util writes --help to stderr. Only tolerate errors during the probe.
    $ErrorActionPreference = 'Continue'
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        try {
            $info = & $path $option 2>&1
            if ($LASTEXITCODE -eq 0) { return ($info -join [Environment]::NewLine) }
        } catch { return $null }
    }
}

$original = Join-Path $PSScriptRoot 'dfu-util.exe'
$proffie = Join-Path $PSScriptRoot 'proffie-dfu.exe'
$address = '0x08000000:leave'
if ($Mode -eq 'original' -and (Get-DfuInfo $original --version)) {
    $exe = $original
} elseif (($info = Get-DfuInfo $proffie --help)) {
    $exe = $proffie
    if ($Mode -eq 'fast' -and $info -match '(?m)^\s*fast\s') {
        $address = '0x08000000:fast:leave'
    } elseif ($Mode -ne 'normal') {
        [Console]::WriteLine('Requested uploader unavailable. Using standard DFU polling.')
    }
} elseif ($Mode -ne 'original' -and (Get-DfuInfo $original --version)) {
    $exe = $original
    [Console]::WriteLine('Proffie uploader unavailable. Using the original dfu-util.')
} else {
    [Console]::Error.WriteLine('No bundled DFU uploader could run.')
    exit 1
}

[Console]::Write('Waiting for DFU [')
for ($attempt = 0; ; $attempt++) {
    $listing = & $exe -l -d ',0483:df11' -a 0
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine('] device scan failed')
        exit $LASTEXITCODE
    }
    $devices = @($listing) -match '^Found DFU: \[0483:df11\]'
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
# The selected board specifies its number of 2 KiB flash pages.
$layout = 'name="@Internal Flash\s*/0x08000000/0*' + $FlashPages + '\*0*2Kg\s*"'
if ($FlashPages -and $devices[0] -notmatch $layout) {
    [Console]::Error.WriteLine('] internal flash layout does not match the selected board')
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
