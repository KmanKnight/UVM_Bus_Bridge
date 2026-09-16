-include config.mk

SHELL := cmd.exe
.SHELLFLAGS := /C

TEST ?= smoke_test
#TEST_NAME ?= smoke_test
SEED ?= 1

#TEST_DIR ?= smoke_tests/test/smoke_test
#TEST_PKG ?= $(TEST_DIR)/smoke_pkg.sv

#TOP := top
TOP_FILE := $(TEST_DIR)/$(TOP_NAME)
SNAPSHOT := tb_sim

LOG_DIR := logs


get_settings_path:
	@echo $(SETTINGS_PATH)


compile:
	@powershell -NoProfile -ExecutionPolicy Bypass -File UI_Tools/compile_progress.ps1 -SmokeDir "$(TEST_DIR)" -Smoke "$(TEST_DIR)/$(TEST_PKG).sv" -TopFile "$(TOP_FILE).sv" -Top "$(TOP_NAME)" -Interface "$(TEST_DIR)/$(IF_NAME).sv" -DUT "$(TEST_DIR)/$(DUT_NAME).sv" -Snapshot "$(SNAPSHOT)" -LogDir "$(LOG_DIR)"


run:
	@xsim $(SNAPSHOT) -R -tclbatch wave.tcl --wdb "$(LOG_DIR)/$(SNAPSHOT).wdb" -testplusarg "UVM_TESTNAME=$(TEST_NAME)" -testplusarg "+UVM_NO_RELNOTES" -sv_seed $(SEED) > "$(LOG_DIR)\run.log" 2>&1
	@echo.
	@echo ===== UVM TEST: $(TEST)   SEED: $(SEED) =====
	@type "$(LOG_DIR)\run.log" | findstr /C:"UVM_INFO" | findstr /V /C:" reporter " /C:"UVM_INFO :" || exit 0
	@echo.
	@findstr /C:"UVM_INFO :" /C:"UVM_WARNING :" /C:"UVM_ERROR :" /C:"UVM_FATAL :" "$(LOG_DIR)\run.log" || exit 0
	@echo ============================================
	
wave: run
	@xsim $(LOG_DIR)/$(SNAPSHOT).wdb -gui -tclbatch wave_gui.tcl