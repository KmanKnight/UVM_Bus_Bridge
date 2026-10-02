# Specification Supplement -- Steven Main

This document tracks questions, assumptions, proposed decisions, and sponsor
clarifications that affect the UVM verification environment.

| Item | Spec Section | Proposed Answer | Owner | Sponsor Decision | Date |
|---|---|---|---|---|---|
|HBURST|A.3.1 Source-side Interface|The 3 bit control signal could be comprised of types: SINGLE, INCR, WRAP4, INCR4, WRAP8, INCR8, WRAP16, and INCR16, with beat addresses corresponding to HSIZE |Steven|Pending|9/17/26|
|HSIZE|A.3.1 Source-side Interface|The 3 bit control signal could increment by a byte(000), halfword(001), and word(010), due to the size limitations of the data bus.|Steven Main|Pending|9/17/26|
|HTRANS|A.3.1 Source-side Interface|The 2 bit control signal could be types IDLE(00), BUSY(01), NONSEQ(10), and SEQ(11).|Steven|Pending|9/17/26|


## Notes

- "Pending" means the proposed answer has not yet been confirmed by the sponsor.
- "Completed" indicates work that has already been implemented by the assigned owner.
- The sponsor decision should replace or clarify the proposed answer once discussed.
- New specification questions should be added as they are discovered.
- This document supplements the main specification and does not replace it.
