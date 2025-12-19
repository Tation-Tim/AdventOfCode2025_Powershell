$zeroCount = 0
$zeroLandingCount = 0
$startedAtZero = $false
$dialPointer = 50
$rotations = 0
$clicks = 0
$spins = 0

$csvPath = "C:\temp\12-01-25.csv"

$lines = Get-Content $csvPath
cls

foreach ($value in $lines) {
    
    $rotations ++
    $spins = $null
    if($dialPointer -eq 0){$startedAtZero = $true}else{$startedAtZero = $false}

    #Break on a rotation number for debug testing
    if ($rotations -eq 340) {
        write-host
        write-host "Rotation Number: $rotations"
        write-host "Zero counter: $zeroCount"
        write-host "DialPointer: $dialPointer"
        write-host "Next move: $value"
        Write-Host "DEBUG BREAK — rotations == $rotations" -ForegroundColor Yellow
        #break # if inside a loop
        # or:
        #Set-PSDebug -Step
    }

    if(($dialPointer -gt 100) -or ($dialPointer -lt 0)){
        Write-host "I screwed up!" -ForegroundColor Yellow
        break
    }

    if($value -match "^L(\d+)?") {
        $clicks = $value -replace 'L', ''
        $value = $value -replace 'L', '-'
        $value = [int]$value
        $direction = "Left"
        $modifier = "-"
        $arrow = "<<<<<"
    }
    elseif ($value -match "^R(\d+)?") {
        $clicks = $value -replace 'R', ''
        $value = $value -replace 'R', ''
        $value = [int]$value
        $direction = "Right"
        $modifier = "+"
        $arrow = ">>>>>"
    }
    else {
        Write-Host "No R or L in: $value"
    }

    Write-Host
    Write-Host "$arrow Rotation #$($rotations): Starting at $dialPointer, rotate the dial $direction $clicks clicks..."

    if ($value -gt 99) {
        $power = [math]::Floor([math]::Log10([double]$value))
        $spins = [math]::Floor($value / [math]::Pow(10, $power))        
        $spins = [int]$spins
        $zeroCount += $spins
        Write-Host "After spinning $spins times,"
        Write-Host "Zero has now been seen $zeroCount times" -ForegroundColor DarkGreen
        $value = $value % 100
    }

    if ($value -lt 0) {
        $positiveValue = [Math]::Abs($value)
        if ($positiveValue -gt 99){
            $power = [math]::Floor([math]::Log10([double]$positiveValue))
            $spins = [math]::Floor($positiveValue / [math]::Pow(10, $power))        
            $spins = [int]$spins
            $zeroCount += $spins
            Write-Host "After spinning $spins times,"
            Write-Host "Zero has now been seen $zeroCount times" -ForegroundColor DarkGreen
            $value = $value % 100
        }
    }

    $value = $value -as [int]
    $dialPointerTest = $dialPointer + $value

    if($dialPointerTest -eq 100){
        $dialPointerTest = 0
    }

    if(($dialPointerTest -gt 100) -and ($direction -eq "Left")){
        write-host "Above 100 on a $direction turn" -ForegroundColor Red
    }
 
    if(($dialPointerTest -gt 100) -and ($direction -eq "Right")){
        if($startedAtZero -eq $false){
            write-host "Past 100 on a $direction turn" -ForegroundColor DarkCyan
            $zeroCount ++
            Write-Host "Zero has now been seen $zeroCount times" -ForegroundColor DarkGreen
        }
        if ($dialPointerTest % 100 -eq 0) {
            $dialPointerTest = 0
        }else{
            $dialPointerTest = $dialPointerTest % 100
        }
    }

     if(($dialPointerTest -lt 0) -and ($direction -eq "Right")){
        write-host "Past 0 on a $direction turn" -ForegroundColor DarkCyan
    }

     if(($dialPointerTest -lt 0) -and ($direction -eq "Left")){
        if($startedAtZero -eq $false){
            write-host "Past 0 on a $direction turn" -ForegroundColor DarkCyan
            $zeroCount ++
            Write-Host "Zero has now been seen $zeroCount times" -ForegroundColor DarkGreen
        }
        $dialPointerTest = $dialPointerTest + 100
    }

    if(($dialPointerTest -eq 0) -and ($startedAtZero -eq $false)){
        $zeroCount ++
        $zeroLandingCount ++
        write-host "At ZERO on a $direction turn" -ForegroundColor DarkCyan
        Write-Host "We have stopped on ZERO $zeroLandingCount times" -ForegroundColor DarkCyan
        Write-Host "Zero has now been seen $zeroCount times" -ForegroundColor DarkGreen
    }

    if(($dialPointerTest -gt 99) -or ($dialPointerTest -lt 0)){
        Write-host "I screwed up!" -ForegroundColor Yellow
        break
    }

    $result = $dialPointer + $value

    Write-Host "$dialPointer $modifier $clicks = $result"
    Write-Host "Arriving at $dialPointerTest."
    $dialPointer = $dialPointerTest
}

Write-Host "Zero has been seen a total of $zeroCount times" -ForegroundColor Green
Write-Host "We have stopped on ZERO a total of $zeroLandingCount times" -ForegroundColor Green