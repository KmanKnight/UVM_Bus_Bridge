$configPath = "config.mk"

if (Test-Path $configPath) {
    Get-Content $configPath | ForEach-Object {
        if ($_ -match '^\s*TEST_DIR\s*:=\s*(.*)$') {
            $test_d = $Matches[1]
        }
        elseif ($_ -match '^\s*TEST_NAME\s*:=\s*(.*)$') {
            $test_n = $Matches[1]
        }
        elseif ($_ -match '^\s*TEST_PKG\s*:=\s*(.*)$') {
            $test_p = $Matches[1]
        }
        elseif ($_ -match '^\s*TOP_NAME\s*:=\s*(.*)$') {
            $top_n = $Matches[1]
        }
        elseif ($_ -match '^\s*IF_NAME\s*:=\s*(.*)$') {
            $if_n = $Matches[1]
        }
        elseif ($_ -match '^\s*DUT_NAME\s*:=\s*(.*)$') {
            $dut_n = $Matches[1]
        }
        elseif ($_ -match '^\s*SETTINGS_PATH\s*:=\s*(.*)$') {
            $set_pa = $Matches[1]
        }
    }
}
$selected = 0

while ($true) {
	Clear-Host
	
	Write-Host "=============================="
    Write-Host "       UVM CONFIGURATION"
    Write-Host "=============================="
    Write-Host ""
	
	$items = @(
		"Test Directory:  $test_d"
		"Test Name:       $test_n"
		"Test Package:    $test_p"
		"Top Name:        $top_n"
		"IF Name:         $if_n"
		"dut_n:           $dut_n"
		"Settings Path:   $set_pa"
		"Save"
		"Quit"
	)
	
	for ($i = 0; $i -lt $items.Count; $i++) {
		if ($i -eq $selected) {
			Write-Host "> $($items[$i])"
		} else {
			Write-Host "  $($items[$i])"
		}
	}
	
	$key = [Console]::ReadKey($true)
	
	switch ($key.Key) {
		"UpArrow"{
			$selected--
			if ($selected -lt 0) {
				$selected = $items.Count -1
			}
		}
		"DownArrow" {
            $selected++
            if ($selected -ge $items.Count) {
                $selected = 0
            }
        }
		"Enter" {
			switch ($selected) {
				0 {
					$new_test_d = Read-Host "Enter Test Directory: "
					if ($new_test_d) {
						$test_d = $new_test_d
					}
				}
				1 {
					$new_test_n = Read-Host "Enter Test Name: "
					if ($new_test_n) {
						$test_n = $new_test_n
					}
				}
				2 {
					$new_test_p = Read-Host "Enter Test Package: "
					if ($new_test_p) {
						$test_p = $new_test_p
					}
				}
				3 {
					$new_top_n = Read-Host "Enter Top Name: "
					if ($new_top_n) {
						
						$top_n = $new_top_n
					}
				}
				4 {
					$new_if_n = Read-Host "Enter Interface Name: "
					if ($new_if_n) {
						
						$if_n = $new_if_n
					}
				}
				5 {
					$new_dut_n = Read-Host "Enter DUT Name: "
					if ($new_dut_n) {
						
						$dut_n = $new_dut_n
					}
				}
				6 {
					$new_set_pa = Read-Host "Enter Settings Path: "
					if ($new_set_pa) {
						
						$set_pa = $new_set_pa
					}
				}
				7 {
					@"
TEST_DIR := $test_d
TEST_NAME := $test_n
TEST_PKG := $test_p
TOP_NAME := $top_n
IF_NAME := $if_n
DUT_NAME := $dut_n
SETTINGS_PATH := $set_pa
"@ | Set-Content "config.mk"
				}
				8 {
					exit
				}
			}
		}
	}
	
}