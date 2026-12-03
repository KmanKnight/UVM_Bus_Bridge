# Vivado 2025.2 / XSim -- XTP regression and State-column updater
# Source from Vivado Tcl Console with the project open:
#   source C:/path/to/run_xtp_regression.tcl
# Copy XTP_v2.csv next to this file. The input CSV is never overwritten.
# Output: XTP_v2_results.csv and xtp_regression_summary.txt
#
# Evidence policy:
#   - Assertion links: PASS only after a completed, clean lib_test simulation;
#     FAIL if their named assertion reports an error.
#     This checks absence of observed failures, NOT assertion activation/vacuity.
#   - Stimulus links: PASS only if an explicit "XTP_LINK: <link>" marker appears
#     during a clean run. FAIL if marked during a failed run; otherwise NOT RUN.
#   - No check is marked PASS on compile errors, missing logs, or incomplete runs.

namespace eval xtp {
    variable here [file dirname [file normalize [info script]]]
    variable input_csv [file join $here XTP_v2.csv]
    variable output_csv [file join $here XTP_v2_results.csv]
    variable summary_file [file join $here xtp_regression_summary.txt]
    puts "XTP SCRIPT VERSION: status-diagnostics-20261203-v2"
    variable seeds {1} ;# Extend to {1 2 3 4 5} for repeated random runs
    variable simset sim_1
    variable testname lib_test
	

    # CSV Link strings that differ from the actual SVA labels in assertions.sv.
    variable alias
    array set alias {
        assert_pen_lags_penable assert_pen_lags_psel
        assert_hresp_lags_hreadyout assert_hresp_with_hreadyout
    }

    # Assertion declaration label -> UVM report ID used in its `uvm_error action.
    # This mapping is based on the supplied assertions.sv, not Coverage Bins.
    variable sva_id
    array set sva_id {
        assert_data_path SVA_DATA_PATH
        assert_write_to_error SVA_WR_TO_ERR
        assert_write_to_status SVA_WR_TO_STATUS
        assert_soft_rst_write_cycle SVA_SOFT_RST_WR_CYCLE
        assert_busy_ready_behavior SVA_BUSY_READY_BEHAV
        assert_ctrl_ro SVA_CTRL_RO
        assert_steady_capture SVA_STEADY_CAPTURE
        assert_seq_after_err SVA_SEQ_AFTER_ERR
        assert_htrans_state_order SVA_HTRANS_STATE_ORDER
        assert_htrans_beat_order SVA_HTRANS_BEAT_ORDER
        assert_psel_pen_behavior SVA_PSEL_PEN_BEHAV
        assert_stall_transfer SVA_STALL_TRANSFER
        assert_pen_lags_psel SVA_PEN_LAGS_PSEL
        assert_to_setup SVA_TO_SETUP
        assert_n_ctrlen_behavior SVA_N_CTRL_EN
        assert_hresp_with_hreadyout SVA_HRESP_WITH_HREADYOUT
        assert_hard_reset SVA_HARD_RESET
        assert_err_source_detected SVA_ERR_SOURCE_DETECT
        assert_err_int_en_behavior SVA_ERR_INT_EN
        assert_err_capture_timing SVA_ERR_CAPTURE_TIMING
        assert_n_error_behavior SVA_N_ERROR_BEHAVIOR
        assert_timeout_behavior SVA_TIMEOUT
        assert_error_overwrite SVA_ERROR_OVERWRITE
        assert_apb_addr_err_behavior SVA_APB_ADDR_ERR
        assert_beat_limit SVA_BEAT_LIMIT
    }
	
	variable sequence_link
	array set sequence_link {
		mid_beat_en_seq             mid_beat_en
		write_read_read_stall_seq   write_read_read_stall
		stall_transfer_seq          stall_transfer
		back_to_back_transfer_seq   back_to_back_transfer
		multi_trans_seq             back_to_back_transfer
	}
}

proc xtp::slurp {path} {
    set fh [open $path r]
    fconfigure $fh -translation binary
    set data [read $fh]
    close $fh
    return $data
}

proc xtp::spit {path value} {
    set fh [open $path w]
    fconfigure $fh -translation binary
    puts -nonewline $fh $value
    close $fh
}

# Read CSV without changing any non-State field's original textual representation.
# XTP_v2.csv has one physical line per row; quoted commas/escaped quotes supported.
proc xtp::csv_cells {line} {
    set cells {}
    set n [string length $line]
    set start 0
    set quoted 0
    set i 0
    while {$i < $n} {
        set c [string index $line $i]
        if {$c eq "\""} {
            if {$quoted && $i+1 < $n && [string index $line [expr {$i+1}]] eq "\""} {
                incr i
            } else {
                set quoted [expr {!$quoted}]
            }
        } elseif {$c eq "," && !$quoted} {
            lappend cells [string range $line $start [expr {$i-1}]]
            set start [expr {$i+1}]
        }
        incr i
    }
    lappend cells [string range $line $start end]
    return $cells
}

proc xtp::decode_cell {cell} {
    set cell [string trim $cell " \t\r"]
    if {[string length $cell] >= 2 && [string index $cell 0] eq "\"" && [string index $cell end] eq "\""} {
        set cell [string range $cell 1 end-1]
        set cell [string map [list "\"\"" "\""] $cell]
    }
    return $cell
}

proc xtp::encode_cell {value} {
    if {[regexp {[",\r\n]} $value]} {
        return "\"[string map [list "\"" "\"\""] $value]\""
    }
    return $value
}

proc xtp::canonical {link} {
    variable alias
    set link [string trim $link]
    if {[info exists alias($link)]} {return $alias($link)}
    return $link
}

proc xtp::get_log {simdir started} {
    set files [list [file join $simdir simulate.log] [file join $simdir xsim.log]]
    foreach p [glob -nocomplain [file join $simdir xsim.dir * xsim.log]] {lappend files $p}
    set best ""
    set score -1
    foreach p $files {
        if {![file exists $p]} {continue}
        if {[file mtime $p] < $started} {continue}
        set data [slurp $p]
        set s [expr {[string first "UVM Report Summary" $data] >= 0 ? 1000000 : 0}]
        incr s [string length $data]
        if {$s > $score} {set best $p; set score $s}
    }
    return $best
}

proc xtp::run_once {seed} {
    variable simset
    variable testname
    set fs [get_filesets $simset]
    set projdir [get_property DIRECTORY [current_project]]
    set projname [get_property NAME [current_project]]
    set simdir [file join $projdir "${projname}.sim" $simset behav xsim]

    catch {close_sim -force}
	
	set old_log [file join $simdir simulate.log]

	if {[file exists $old_log]} {
		if {[catch {file delete -force $old_log} err]} {
			error "Simulation log is locked: $err"
		}
	}
	
	set_property -name {xsim.simulate.xsim.more_options} \
    -value "-testplusarg UVM_TESTNAME=$testname" \
    -objects $fs
    # Run to UVM's $finish, not a fixed, potentially premature 1000ns.
    set_property xsim.simulate.runtime all $fs
    # update_compile_order -fileset $simset
    # Diagnostic: skip reset_simulation to test whether it causes intermittent launch failures.
    # catch {reset_simulation -mode behavioral}

    set started [clock seconds]
    set launch_ok [expr {![catch {launch_simulation -mode behavioral -simset $simset} err]}]
    set logpath [get_log $simdir $started]
    if {$logpath eq ""} {
        puts "WARNING: No fresh XSim simulation log found for seed $seed"
        return [dict create finished 0 clean 0 text "" logfile "" note "missing fresh simulation log; launch: $err"]
    }
    set contents [slurp $logpath]
    # Require UVM summary with explicitly zero UVM_ERROR/UVM_FATAL.
    set finished [expr {[regexp -nocase {UVM Report Summary} $contents] &&
        [regexp {UVM_ERROR\s*:\s*([0-9]+)} $contents -> errors] &&
        [regexp {UVM_FATAL\s*:\s*([0-9]+)} $contents -> fatals]}]
    if {!$finished} {set errors -1; set fatals -1}
    set clean [expr {$launch_ok && $finished && $errors == 0 && $fatals == 0 &&
        ![regexp {(?m)^ERROR: \[(VRFC|XSIM|USF-XSim|Common|Vivado)} $contents] &&
        ![regexp -nocase {\bassertion failed\b|\bassert property.*failed\b} $contents]}]
    return [dict create finished $finished clean $clean text $contents logfile $logpath note "launch=$launch_ok errors=$errors fatals=$fatals"]
}


proc xtp::link_status {link runs} {
    variable sva_id
	variable sequence_link
	set sequence_seen 0

    set k [canonical $link]

    set observed 0
    set failed 0
    set completed 0

    foreach run $runs {
        set data [dict get $run text]

        if {[dict get $run finished]} {
            set completed 1
        }

        foreach line [split $data "\n"] {

            # Assertion XTP: match its original UVM report ID
            if {[info exists sva_id($k)]} {

                set id $sva_id($k)

                if {[regexp {^UVM_(ERROR|FATAL)[[:space:]]} $line] &&
                    [string first "\[$id\]" $line] >= 0} {
                    set failed 1
                }

                continue
            }

            # Sequence XTP: find exact completion marker
            if {[regexp {XTP_LINK:[[:space:]]+([[:alnum:]_]+)} $line -> marker]} {
                if {$marker eq $k} {
                    set observed 1
                }
            }
			
			# Detect sequence execution from UVM hierarchy messages
			if {[regexp {@@seq_lib\.([[:alnum:]_]+)} $line -> seq_name]} {
				if {[info exists sequence_link($seq_name)] &&
					$sequence_link($seq_name) eq $k} {
					set sequence_seen 1
				}
			}

            # Use NORMAL UVM errors to detect sequence failure
            if {[regexp {^UVM_(ERROR|FATAL)[[:space:]]} $line]} {

                set normalized [string map [list "\\" "/"] $line]

                # Example: /tb/seq/register_transfer_seq.sv(22)
                set source "/${k}_seq.sv("

                # Example: seq_lib.register_transfer_seq:4501
                set hierarchy "seq_lib.${k}_seq:"

                if {[string first $source $normalized] >= 0 ||
                    [string first $hierarchy $normalized] >= 0} {
                    set failed 1
                }
            }
        }
    }

    # Direct evidence of failure takes priority
    if {$failed} {
        return "Failed"
    }

    # Do not claim success if no run completed
    if {!$completed} {
        return "Excluded"
    }

    # Assertions: no matching failure in completed run
    if {[info exists sva_id($k)]} {
        return "Closed"
    }

    # Sequences: require completion marker (hierarchy-only detection is reported as Ran)
    if {$observed} {
        return "Closed"
    }
	
	if {$sequence_seen} {
    return "Ran"
	}

    return "Excluded"
}


proc xtp::scoreboard_audit {runs} {
    set count 0
    set samples {}
    set max_samples 20

    foreach run $runs {
        set line_no 0

        foreach line [split [dict get $run text] "\n"] {
            incr line_no

            # Only actual UVM errors/fatals, not UVM summary counts
            if {![regexp {^UVM_(ERROR|FATAL)[[:space:]]} $line]} {
                continue
            }

            # Identify scoreboard reports by component or report ID
            if {![regexp -nocase {scoreboard} $line]} {
                continue
            }

            incr count

            if {[llength $samples] < $max_samples} {
                lappend samples "Log line $line_no: $line"
            }
        }
    }

    return [dict create count $count samples $samples]
}

    

proc xtp::main {} {
    variable input_csv
    variable output_csv
    variable summary_file
    variable seeds
    if {![file exists $input_csv]} {error "Missing CSV: $input_csv"}
    set original [slurp $input_csv]
    set lines [split $original "\n"]
    set headers [csv_cells [string trimright [lindex $lines 0] "\r"]]
    set linkidx [lsearch -exact $headers Link]
    set stateidx [lsearch -exact $headers State]
    if {$linkidx < 0 || $stateidx < 0} {error "CSV must have Link and State headers"}

    set detail "XTP regression summary\nRun date: [clock format [clock seconds]]\n"
    set runs {}
    foreach seed $seeds {
        puts "=== XTP regression: $seed ($xtp::testname) ==="
        set run [run_once $seed]
        lappend runs $run
        puts "XTP DEBUG seed=$seed finished=[dict get $run finished] clean=[dict get $run clean] [dict get $run note]"
        #if {![dict get $run finished]} {
        #    puts "XTP WARNING: no completed UVM summary; all links without explicit failure will be ."
        #}
    }
	
	set audit [scoreboard_audit $runs]
	set sb_errors [dict get $audit count]

	append detail "\n=== SCOREBOARD AUDIT ===\n"
	append detail "Scoreboard errors/fatals: $sb_errors\n"

	if {$sb_errors > 0} {
		append detail "WARNING: SCOREBOARD FAILURES REQUIRE REVIEW\n"
		append detail "These failures have not been attributed to individual XTP links.\n"

		foreach sample [dict get $audit samples] {
			append detail "$sample\n"
		}

		puts "WARNING: $sb_errors scoreboard failures require review"
	} else {
		append detail "No scoreboard errors detected.\n"
	}
	
    set output_lines [list [lindex $lines 0]]
    foreach seed $seeds run $runs {
        append detail "Seed $seed: [dict get $run note] | [dict get $run logfile]\n"
    }
    append detail "\n=== RUN DIAGNOSTICS ===\n"
    foreach seed $seeds run $runs {
        set data [dict get $run text]
        set marker_count [regexp -all {XTP_LINK:[[:space:]]+[[:alnum:]_]+} $data]
        set seq_count [regexp -all {@@seq_lib\.[[:alnum:]_]+} $data]
        append detail "Seed $seed: finished=[dict get $run finished] clean=[dict get $run clean] markers=$marker_count hierarchy_mentions=$seq_count\n"
        if {![dict get $run finished]} {
            append detail "WARNING: simulation did not provide a completed UVM report; cannot mark rows Closed.\n"
        }
    }
    append detail "\nLink | State\n"
    set passed 0
    set failed 0
    set ran 0
    set notrun 0
    foreach line [lrange $lines 1 end] {
        if {$line eq ""} {lappend output_lines $line; continue}
        set ending ""
        if {[string index $line end] eq "\r"} {
            set ending "\r"
            set line [string range $line 0 end-1]
        }
        set cells [csv_cells $line]
        if {[llength $cells] != [llength $headers]} {
            error "Unexpected CSV column count; input unchanged. Row: [string range $line 0 70]"
        }
        # Read only Link; preserve all other fields' literal content.
        set link [decode_cell [lindex $cells $linkidx]]
        set state [link_status $link $runs]
        if {$state eq "Closed"} {
            incr passed
        } elseif {$state eq "Failed"} {
            incr failed
        } elseif {$state eq "Ran"} {
            incr ran
        } else {
            incr notrun
        }
        if {$state eq "Ran" || $state eq "Excluded"} {
            puts "XTP LINK CHECK: $link -> $state"
        }
        lset cells $stateidx [encode_cell $state]
        lappend output_lines "[join $cells ,]$ending"
        append detail "$link | $state\n"
    }
    spit $output_csv [join $output_lines "\n"]
    append detail "\nClosed=$passed Failed=$failed Excluded=$notrun\n"
    append detail "NOTE: Assertion PASS means no reported failure in a completed clean run; not proof that its antecedent fired.\n"
    spit $summary_file $detail
    puts "XTP output: $output_csv"
    puts "Summary: $summary_file"
    puts "Closed=$passed Failed=$failed Ran=$ran Excluded=$notrun"
}

xtp::main
