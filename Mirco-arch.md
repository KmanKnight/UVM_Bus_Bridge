# AHB-to-APB Bridge Micro-Architecture

## Purpose

This module translates AHB transactions into APB transactions.

The bridge accepts a valid AHB request, stores the required information, stores the required information, performs the corresponding APB transfer, and returns the result back to the AHB side. 

## Main Internal Blocks

The bridge contains the following internal logic:
- AHB request capture logic
- Bridge state Machine
- AHB response logic
- Error and timeout logic
- Control/Status registers

## Request Capture
When a valid AHB transaction is accepted, the bridge stores the address, write direction, transfer size, and write data. 

Example internal registers:

- addresss_reg
- write_reg
- size_reg
- write_data_reg

These values remain stable while the APB transfer is being performed.

## State Machine
The bridge waits for a valid AHB transaction. HREADY_OUT is asserted while the bridge is available to accept a new transaction.

### APB_SETUP
The storeed AHB information is driven onto the APB interface.
PSEL is asserted and PENABLE remains low.

### APB_ACCESS
PENABLE is asserted.
The bridge waits for PREADY from the PAB peripheral.
If PREADY remains low, the bridge stays in this state and holds the APB signals stable. 
When PREADY becomes high, the transaction completes.

## Read Transactions
For an AHB read, the bridge performs an APB read.
When the APB peripheral completes the transfer, PRDATA is returned to the AHB master through HRDATA

## Write Transactions
For an AHB write, the bridge stores HWDATA and drives it onto PWDATA during the APB transaction.

## Wait-State Handling
If the APB peripheral asserts PREADY low, the bridge delays completion of the AHB transaction.
During this time:
- PSEL remains high
- PENABEL remains high
- PADDR remains stable
- PWRITE remains stable
- PWDATA remains stable
- HREADY_OUT remains low

## Error Handling
The bridge supports the following errors:
- Address Error
- Timeout Error
- APB target Error

If PSLVERR is asserted when an APB transfer completes, the bridge reports the error through HRESP.
The bridge also records error information in the status and error registers. 
