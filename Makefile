SHELL := bash
.SHELLFLAGS := -ec

TOP_TB		?= top
SEED		?= 1
TEST		?= lib_test
NUM_SEEDS	?= 2

# Test List
TESTS		:= init_reset_test register_transfer_test soft_reset_test single_write_test single_read_test stall_transfer_test multi_reset_test mid_reset_test address_error_test target_error_init_test timeout_error_init_test timeout_stall_test mid_beat_en_test write_read_read_stall_test soft_reset_mid_transfer_test
#multi_transfer_test
SEEDS		:= $(shell for i in $$(seq 1 $(NUM_SEEDS)); do echo $$((RANDOM * 32768 + RANDOM)); done)

# Directories
OUT_DIR		:= sim_out
COMP_DIR	:= $(OUT_DIR)/compile
RUN_BASE	:= $(OUT_DIR)/runs

# Automatically find all directories under tb (and rtl if present) for +incdir / -i
INC_DIRS	:= $(shell find tb -type d 2>/dev/null)
INC_FLAGS	:= $(addprefix -i ,$(INC_DIRS))

# Dynamic Target Names (TEST.SEED)
REGRESS_TARGETS	:= $(foreach t,$(TESTS),$(foreach s,$(SEEDS),$(t).$(s)))

.PHONY: all compile sim regress clean summary $(COMP_DIR)/.compiled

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


sim: compile
	@mkdir -p $(RUN_BASE)/$(TEST)_seed$(SEED)
	@rm -rf $(RUN_BASE)/$(TEST)_seed$(SEED)/xsim.dir && cp -r $(COMP_DIR)/xsim.dir $(RUN_BASE)/$(TEST)_seed$(SEED)/
	@printf -- '-testplusarg UVM_TESTNAME=%s\n--sv_seed %s\n--log sim.log\n' "$(TEST)" "$(SEED)" > "$(RUN_BASE)/$(TEST)_seed$(SEED)/args.f"
	cd $(RUN_BASE)/$(TEST)_seed$(SEED) && xsim sim_snapshot -R -f args.f

$(REGRESS_TARGETS): compile
	@T_NAME="$(basename $@)"; \
	S_VAL="$(subst .,,$(suffix $@))"; \
	R_DIR="$(RUN_BASE)/$${T_NAME}_seed$${S_VAL}"; \
	mkdir -p "$$R_DIR"; \
	rm -rf "$$R_DIR/xsim.dir" && cp -r $(COMP_DIR)/xsim.dir "$$R_DIR/"; \
	printf -- '-testplusarg UVM_TESTNAME=%s\n--sv_seed %s\n--log sim.log\n' "$$T_NAME" "$$S_VAL" > "$$R_DIR/args.f"; \
	echo "[RUNNING] $$T_NAME | Seed: $$S_VAL"; \
	cd "$$R_DIR" && timeout 600 xsim sim_snapshot -R -f args.f > /dev/null 2>&1 || echo "[TIMEOUT/ERROR] $$T_NAME | Seed: $$S_VAL";


regress: $(REGRESS_TARGETS)
	@$(MAKE) --no-print-directory summary

summary:
	@echo "========================================="
	@echo "           REGRESSION SUMMARY            "
	@echo "========================================="
	@if ls $(RUN_BASE)/*/sim.log >/dev/null 2>&1; then \
		for f in $(RUN_BASE)/*/sim.log; do \
			DIR_NAME=$$(basename $$(dirname "$$f")); \
			if grep -q "UVM_ERROR :    0" "$$f" && grep -q "UVM_FATAL :    0" "$$f"; then \
				echo "[PASS] $$DIR_NAME"; \
			else \
				echo "[FAIL] $$DIR_NAME"; \
			fi; \
		done; \
	else \
		echo "[ERROR] No sim.log files found!"; \
	fi
	@echo "========================================="

clean:
	rm -rf $(OUT_DIR) xsim.dir *.jou *.log *.pb
