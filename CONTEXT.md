# Chartey

Chartey presents household financial summaries from a local data warehouse and supports proposing category assignments for uncategorised transactions.

## Language

**Transaction**:
A single financial event represented by the spending data or the uncategorised transaction data.
_Avoid_: Record when referring to an individual financial event.

**Spending**:
The published financial reporting dataset and its aggregate measures, not an individual event.

**Category**:
A named classification available for grouping spending transactions.

**Category assignment**:
A category attached to a transaction, either proposed by a user or persisted by the data workflow.

**Pending assignment**:
A category assignment proposed during the current session that has not yet been uploaded.

**Uploaded assignment**:
A category assignment accepted by the application and persisted in the assignment data store.

**Source refresh**:
A reload of all source data used by the application. A completed refresh is authoritative for the current display.

**Mid-month period**:
A reporting period beginning on the 15th of one month and ending immediately before the 15th of the next month.
