SHELL := bash
.SHELLFLAGS := -ec

TOP_TB		?= top
TEST		?=
# SEED: if not given, pick a random one (simple-expanded so it stays fixed for the whole run)
ifeq ($(origin SEED),undefined)
  SEED := $(shell echo $$((RANDOM * 32768 + RANDOM)))
endif
NUM_SEEDS	?= 30

# Test List
TESTS		:= init_reset_test register_transfer_test soft_reset_test single_write_test single_read_test stall_transfer_test multi_reset_test mid_reset_test address_error_test target_error_init_test timeout_error_init_test timeout_stall_test mid_beat_en_test write_read_read_stall_test multi_transfer_test soft_reset_mid_transfer_test
SEEDS		:= $(shell for i in $$(seq 1 $(NUM_SEEDS)); do echo $$((RANDOM * 32768 + RANDOM)); done)

# Directories
OUT_DIR		:= sim_out
COMP_DIR	:= $(OUT_DIR)/compile
LATEST_FILE	:= $(OUT_DIR)/LATEST

# Run ID: each regress/sim gets a new timestamped folder.
# "make summary" / "make coverage" on their own reuse the most recent run.
# Pick an older one with: make summary RUN_ID=20261202_021500
ifeq ($(origin RUN_ID),undefined)
  ifneq ($(filter-out summary coverage clean,$(or $(MAKECMDGOALS),all)),)
    RUN_ID := $(shell date +%Y%m%d_%H%M%S)
  else
    RUN_ID := $(shell cat $(LATEST_FILE) 2>/dev/null)
  endif
endif

RUN_DIR		:= $(OUT_DIR)/run_$(RUN_ID)
RUN_BASE	:= $(RUN_DIR)/runs
COV_DIR		:= $(RUN_DIR)/coverage
# Absolute path, because each xsim run executes from inside its own run directory.
# Every run writes its own database (named <test>_<seed>) into this one shared folder.
COV_DB_DIR	:= $(abspath $(COV_DIR))/db

# Automatically find all directories under tb (and rtl if present) for +incdir / -i
INC_DIRS	:= $(shell find tb -type d 2>/dev/null)
INC_FLAGS	:= $(addprefix -i ,$(INC_DIRS))

# Tests available for "make run": every class named *_test under tb/tests.
# Falls back to the TESTS list if none are found.
FOUND_TESTS	:= $(sort $(shell grep -rhoE 'class[[:space:]]+[A-Za-z0-9_]+_test\b' tb/tests 2>/dev/null | awk '{print $$2}'))
AVAIL_TESTS	:= $(if $(FOUND_TESTS),$(FOUND_TESTS),$(sort $(TESTS)))

# Dynamic Target Names (TEST.SEED)
REGRESS_TARGETS	:= $(foreach t,$(TESTS),$(foreach s,$(SEEDS),$(t).$(s)))

.PHONY: all compile run sim sim_one list_tests regress clean summary coverage run_init check_run $(COMP_DIR)/.compiled

all: regress

# Compilation
compile: $(COMP_DIR)/.compiled

$(COMP_DIR)/.compiled:
	@rm -rf xsim.dir $(COMP_DIR)
	@mkdir -p $(COMP_DIR)
	@echo "=== Compiling & Elaborating Testbench ==="
	xvlog -sv --relax -L uvm $(INC_FLAGS) -f filelist.f --log $(COMP_DIR)/compile.log
	xelab $(TOP_TB) --relax -L uvm -timescale 1ns/1ps -s sim_snapshot --log $(COMP_DIR)/elaborate.log
	@cp -r xsim.dir $(COMP_DIR)/xsim.dir
	@touch $@

# Create this run's folder and record it as the latest
run_init:
	@mkdir -p $(RUN_BASE) $(COV_DB_DIR)
	@echo "$(RUN_ID)" > $(LATEST_FILE)
	@echo "=== Run folder: $(RUN_DIR) ==="

# Used by summary/coverage: make sure there is a run to look at
check_run:
	@if [ -z "$(RUN_ID)" ] || [ ! -d "$(RUN_DIR)" ]; then \
		echo "[ERROR] No run folder found ($(RUN_DIR)). Run 'make regress' first, or pass RUN_ID=..."; \
		exit 1; \
	fi

# Single test: make run TEST=<name> [SEED=<n>]
# No TEST given -> list the available tests. No SEED given -> random seed.
# "make sim" is kept as an alias.
run sim:
ifeq ($(strip $(TEST)),)
	@$(MAKE) --no-print-directory list_tests
else
	@if ! echo " $(AVAIL_TESTS) " | grep -q " $(TEST) "; then \
		echo "[WARNING] '$(TEST)' was not found in tb/tests. Running anyway; UVM will error if the class doesn't exist."; \
		echo "          Run 'make run' with no TEST to see the list."; \
	fi
	@$(MAKE) --no-print-directory sim_one TEST=$(TEST) SEED=$(SEED) RUN_ID=$(RUN_ID)
endif

list_tests:
	@echo "No TEST given. Usage: make run TEST=<name> [SEED=<n>]"
	@echo ""
	@echo "Available tests (* = in the regression list):"
	@for t in $(AVAIL_TESTS); do \
		if echo " $(TESTS) " | grep -q " $$t "; then m="*"; else m=" "; fi; \
		echo "  $$m $$t"; \
	done

sim_one: compile run_init
	@R_DIR="$(RUN_BASE)/$(TEST)_seed$(SEED)"; \
	mkdir -p "$$R_DIR"; \
	rm -rf "$$R_DIR/xsim.dir" && cp -r $(COMP_DIR)/xsim.dir "$$R_DIR/"; \
	printf -- '-testplusarg UVM_TESTNAME=%s\n--sv_seed %s\n--log sim.log\n' "$(TEST)" "$(SEED)" > "$$R_DIR/args.f"; \
	echo "[RUNNING] $(TEST) | Seed: $(SEED)"; \
	cd "$$R_DIR"; \
	xsim sim_snapshot -R -f args.f -cov_db_dir "$(COV_DB_DIR)" -cov_db_name "$(TEST)_$(SEED)" < /dev/null \
		|| echo "[xsim exited with an error]"; \
	xcrg -report_format html -cov_db_dir ../../coverage/db -cov_db_name "$(TEST)_$(SEED)" -report_dir cov_report -nolog > xcrg.log 2>&1 || true; \
	if grep -q "ERROR" xcrg.log; then echo "[COV ERROR] see $$R_DIR/xcrg.log"; fi; \
	echo "========================================="; \
	if grep -q "UVM_ERROR :    0" sim.log 2>/dev/null && grep -q "UVM_FATAL :    0" sim.log; then \
		echo "[PASS] $(TEST) | Seed: $(SEED)"; \
	else \
		echo "[FAIL] $(TEST) | Seed: $(SEED)"; \
	fi; \
	echo "Log:      $$R_DIR/sim.log"; \
	echo "Coverage: $$R_DIR/cov_report/functionalCoverageReport/dashboard.html"; \
	echo "========================================="

# Regression: one target per TEST.SEED
$(REGRESS_TARGETS): compile run_init
	@T_NAME="$(basename $@)"; \
	S_VAL="$(subst .,,$(suffix $@))"; \
	R_DIR="$(RUN_BASE)/$${T_NAME}_seed$${S_VAL}"; \
	mkdir -p "$$R_DIR"; \
	rm -rf "$$R_DIR/xsim.dir" && cp -r $(COMP_DIR)/xsim.dir "$$R_DIR/"; \
	printf -- '-testplusarg UVM_TESTNAME=%s\n--sv_seed %s\n--log sim.log\n' "$$T_NAME" "$$S_VAL" > "$$R_DIR/args.f"; \
	echo "[RUNNING] $$T_NAME | Seed: $$S_VAL"; \
	cd "$$R_DIR"; \
	timeout 600 xsim sim_snapshot -R -f args.f \
		-cov_db_dir "$(COV_DB_DIR)" -cov_db_name "$${T_NAME}_$${S_VAL}" \
		< /dev/null > /dev/null 2>&1 \
		|| echo "[TIMEOUT/ERROR] $$T_NAME | Seed: $$S_VAL"; \
	xcrg -report_format html -cov_db_dir ../../coverage/db -cov_db_name "$${T_NAME}_$${S_VAL}" -report_dir cov_report -nolog \
		> xcrg.log 2>&1 || true; \
	if grep -q "ERROR" xcrg.log; then echo "[COV ERROR] $$T_NAME | Seed: $$S_VAL (see $$R_DIR/xcrg.log)"; fi

regress: $(REGRESS_TARGETS)
	@$(MAKE) --no-print-directory summary RUN_ID=$(RUN_ID)
	@$(MAKE) --no-print-directory coverage RUN_ID=$(RUN_ID)

# Merged functional coverage for this run (run on its own to rebuild without re-simulating).
# xcrg 2026.1 is picky about how databases are given, so this tries several ways in
# order and stops at the first one that actually produces a report:
#   1. every database named with -cov_db_name in one command (only if the command
#      stays under Windows' 8191-char limit for .bat tools)
#   2. -file list of database folders   (db/xsim.covdb/<name>)
#   3. -file list of covinfo files      (db/xsim.covdb/<name>/xsim.covinfo)
#   4. -cov_db_dir pointing at db/xsim.covdb
# The method that worked is printed, and every attempt is logged in xcrg.log.
coverage: check_run
	@rm -rf $(COV_DIR)/merged $(COV_DIR)/report $(COV_DIR)/partial $(COV_DIR)/xcrg.log $(COV_DIR)/.xcrg.log $(COV_DIR)/*.lst
	@echo "=== Merging functional coverage ==="
	@cd $(COV_DIR); \
	DBS=$$(ls db/xsim.covdb 2>/dev/null || true); \
	TOTAL=$$(echo $$DBS | wc -w); \
	if [ "$$TOTAL" -eq 0 ]; then \
		echo "[COV ERROR] No databases found in $(COV_DIR)/db/xsim.covdb"; exit 0; \
	fi; \
	NAMES=""; : > dirs.lst; : > covinfo.lst; \
	for d in $$DBS; do \
		NAMES="$$NAMES -cov_db_name $$d"; \
		echo "db/xsim.covdb/$$d" >> dirs.lst; \
		echo "db/xsim.covdb/$$d/xsim.covinfo" >> covinfo.lst; \
	done; \
	try_merge() { \
		LABEL="$$1"; shift; \
		rm -rf merged report; \
		echo "=== attempt: $$LABEL" >> xcrg.log; \
		RC=0; xcrg -report_format html "$$@" -merge_dir merged -merge_db_name merged \
			-report_dir report -nolog > attempt.log 2>&1 || RC=$$?; \
		cat attempt.log >> xcrg.log; echo "--- exit code: $$RC" >> xcrg.log; \
		[ -f report/functionalCoverageReport/dashboard.html ] && ! grep -q "ERROR" attempt.log; \
	}; \
	METHOD=""; \
	if [ $${#NAMES} -lt 7500 ] && try_merge "explicit names" -cov_db_dir db $$NAMES; then METHOD="explicit names"; \
	elif try_merge "-file dirs.lst" -file dirs.lst; then METHOD="-file (database folders)"; \
	elif try_merge "-file covinfo.lst" -file covinfo.lst; then METHOD="-file (covinfo files)"; \
	elif try_merge "-cov_db_dir db/xsim.covdb" -cov_db_dir db/xsim.covdb; then METHOD="-cov_db_dir db/xsim.covdb"; \
	fi; \
	rm -f attempt.log; \
	if [ -n "$$METHOD" ]; then \
		echo "Merged $$TOTAL databases via $$METHOD."; \
		echo "Report: $(COV_DIR)/report/functionalCoverageReport/dashboard.html"; \
	else \
		echo "[COV ERROR] every merge method failed, see $(COV_DIR)/xcrg.log"; \
	fi

SUMMARY_FILE	= $(RUN_DIR)/summary.txt

# Prints the summary and also saves it to $(RUN_DIR)/summary.txt
summary: check_run
	@{ \
		echo "========================================="; \
		echo "           REGRESSION SUMMARY            "; \
		echo "  Run: $(RUN_ID)"; \
		echo "========================================="; \
		PASS=0; FAIL=0; \
		if ls $(RUN_BASE)/*/sim.log >/dev/null 2>&1; then \
			for f in $(RUN_BASE)/*/sim.log; do \
				DIR_NAME=$$(basename $$(dirname "$$f")); \
				if grep -q "UVM_ERROR :    0" "$$f" && grep -q "UVM_FATAL :    0" "$$f"; then \
					echo "[PASS] $$DIR_NAME"; PASS=$$((PASS+1)); \
				else \
					echo "[FAIL] $$DIR_NAME"; FAIL=$$((FAIL+1)); \
				fi; \
			done; \
		else \
			echo "[ERROR] No sim.log files found!"; \
		fi; \
		echo "========================================="; \
		echo "  Passed: $$PASS   Failed: $$FAIL   Total: $$((PASS+FAIL))"; \
		echo "========================================="; \
	} | tee $(SUMMARY_FILE)
	@echo "Summary saved to $(SUMMARY_FILE)"

clean:
	rm -rf $(OUT_DIR) xsim.dir *.jou *.log *.pb