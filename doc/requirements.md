# Chartey

Chartey is a webpage located on a home network. It displays summaries of baking records held in a local datawarehouse.

## Data
Chartey gets it's data from a postgres based datawarehouse.
It will connect with an account that has read only access to all tables but one.

### Tables

#### dim_date
Description: A data reference table with descriptions of each day.
Schema: dev

|Column name|Data type|Description|
|----|----|----|
|date|date||
|day_of_week|text||
|week_of_year|integer||
|year_week|text||
|year_month|text||
|month_name|text||
|year|text||
|next_date|timestamp without time zone||
|week_order_cumulative_years|bigint||

#### spending
Schema: dev
Description: A list of purchases and the category the purchase is assigned to

|Column name|Data type|Description|
|----|----|----|
|recorded_date|date|Date of spend|
|narrative|text|Narrative|
|amount|numeric|Amount spent|
|debit_amount|numeric|Amount spent|
|credit_amount|numeric|Amount received|
|balance|double precision|Balance|
|temp_row_id|bigint|Unique row id|
|category|text|Category of spend|
|spending_method_id|integer|How payment was made|


#### spending_type
Description: A list of payment methods and accounts
Schema: dev

|Column name|Data type|Description|
|----|----|----|
|id|integer|Primary Key|
|spending_method|text|How paid, eg. Credit Card.|
|bank_id|integer|The id of the bank this payment method is attached to|
|person|text|Name|



#### bank
Description: A list of bank names
Schema: dev

|Column name|Data type|Description|
|----|----|----|
|id|integer|Primary Key|
|bank|text|Bank name|


#### most_recent_transaction
Description: 1 entry per bank account showing the date of the most recent transaction for that account
Schema: dev

|Column name|Data type|Description|
|----|----|----|
|spending_method_id|integer|Primary Key|
|last_transaction_date|date|Date of most recent transaction for this spending method|



#### mortgage
Description: Summary of balanaces on each day when a mortgage repayment was made, showing current balances
Schema: dev

|Column name|Data type|Description|
|----|----|----|
|repayment_date|date|Date a mortgage repayment was made|
|mortgage_balance|numeric|Mortgage balance|
|offset_balance|numeric|Balance in offset account|
|effective_balance|numeric|Total mortgage outstanding|
|interest_rate|double precision|Annual Interest rate on the mortgage|
|fortnightly_payment|double precision|Current fortnightly payment|

#### stg_uncategorised
Description: An exported list of all transactions that do not have a category assigned.
Schema: dev_staging

|Column name|Data type|Description|
|----|----|----|
|recorded_date|date|Date of spend|
|narrative|text|Narrative|
|amount|numeric|Amount spent|
|debit_amount|numeric|Amount spent|
|credit_amount|numeric|Amount received|
|balance|double precision|Balance after purchase|
|category|text|Category|
|person|text|Person who spent|
|bank|text|Bank|
|spending_method|text|Spending Method|

#### transaction_assignment
Description: Assigns a category to individual transactions
Schema: ingest

|Column name|Data type|Description|
|----|----|----|
|id|integer|Primary Key Identity|
|recorded_date|character|| varying
|narrative|character|| varying
|amount|numeric||
|category|character|| varying
|file_id|integer||

#### category
Description: A list of categories that can be used in the spending table
Schema: dev_staging

|Column name|Data type|Description|
|----|----|----|
|name|text|The category|
|description|text|Description of category|



### Relationships
The following column combinations can be used to join tables in this database.

|Left Table|Left Column|Left Cardinality|Right Cardinality|Right Table|Right Column|
|spending_type|bank_id|Many|One|bank|id|
|spending|recorded_date|Many|One|dim_date|date|
|spending|spending_method_id|Many|One|spending_type|id|
|most_recent_transaction|spending_method_id|One|One|spending_type|id|

## Technical implementation

### Database
The database already exists and requires no implementation work. It will be accessible with a read only account that must be specified as configuration.

Hostname: 192.168.0.31
Database: dwhome
Type: postgres

The same account will be granted write access to the table "transaction_assignment" only.

### Web Interface
The web facing layer is to be written in the most modern Svelte release generally available.
The Svelte MCP server must be consulted when writing the frontend.
TODO: How to host Svelte MCP?

### Analytics
The Svelte layer should use a DuckDB in-memory datastore for it's data anlysis, filtering, summation and other requirements.

### Backend
The backend should be written using Python. The owner has previously used Django. An alternative to Django may be considered if there are compelling technical reasons.
The backend should be very minimal, only enough to force user authentication and load raw data from the database.

### Packaging
The backend and frontend should be hosted with a single docker image. The host running this development process had podman installed and available.

### Deployment
The deployment target is on the local network at ip address 192.168.0.33 and can be accessed with a configured ssh connection invoked as "ssh castle"

"castle" is a dev host and will not be the final target. so the destination of the deployment must also be configurable in the build system.

A single Docker image should contain both the frontend and backend code in the same image.

## Purpose
chartey is a simple web app that displays complicated charts from a small database. The charts are being migrated from a PowerBI instance to a website.
The website will refresh it's data on command; the charts will be updated and reviewd by it's users.
The charts display aggregated counts of home finances. These charts are used to group together purchases by category, compare to preceding months or years, view trend data, and dig into individual line items to determine what money is being spent on.

### Categorisation
Chartey will offer users an ability to assign a category to a transaction. Records from the "stg_uncategorised" table are shown on a page, the user selects a category from the categories present in the "category" table and a record is inserted into "transaction_assignment" showing the users assignment of a category.

### Not in scope
No data preparation is in scope.
The data used by this project has already been cleaned, joined, deduped and published by a datawarehouse using dbt. This project presents those results.

# Functionality
## Spending by Category
This page is a pivot table of aggregates. 
Columns are months of the year, and are displayed in calendar order ascending from left to right. The data comes from dim_date.year_month, but the column "month_name" is shown. Above each January is shown the year from the column named "year".
Rows are categories as obtained from spending.category. Categories are shown in alphabetical order. Each category has on it's left hand side a small arrow. At application open, the arrow points up and the category and it's monthly totals are shown. When the arrow is clicked it the height of the row is reduced to 10% of the original height and all content in the row is hidden. When this collapsed row is reclicked, it is restored to normal height, totals are shown in each column and the arrow points upward again ready to collapse if clicked.

If the user scrolls the summary pane and there it not enough space, the row and column headers are frozen in place.
The total for each month and category cell is the sum of all purchases with that category value and the same "year_month" value in the dim_date table.
The summary values can be scrolled left to right to view total for previous years, also up and down if there is not enough space.

### Transaction list
The purpose of the transactional list is primarily to display individual entries that make up total(s) selected by the user in the Spending by Category table.
The secondary purpose is to provide the user a shortcut to add or modify assignments for transactions. 

## Mortgage Progress
## Assignments

# Appearance
All visible fonts will be mono-space (ie. equal width).

## Main Window
There is a menu line at the top of the page, with links to each of the main views - Spending by Category, Mortgage and Assignments. These are displayed neatly on the left. On the right hand side is shown the currently logged in user, along with the relevant Login or Logout action.

## Spending by Category Window
All row and column headings are bold. 
The spending window shows all years and months >= January 2023. The view at application startup always has the current year visible on screen. The last month for which transaction data is available in the spending table is the one shown rightmost in the display area (excluding the year total).

After December of each year, a SUM of all amount for that row, in the same year is shown. This should be shown in bold.

Above January of each year is a row that shows the year. There is a small vertical bar between the annual total for the previous year and the column containing the year (above) and January (below)

All columns are the same width, enough to display 5 major digits, a period and 2 decimal places.

### Filters
The data included in the table can be filtered by the following attributes. Each attribute has a control located above the table display area. None of these filters are active by default at startup.
* Person
* Text - only show transactions whose narrative is a substring match to the text provided
* "Mid-Month". Recalculates the currently presented data set with the rule that any transaction before the 15th of the month is included in that month, and any transaction from the 15th or later is counted in the following month.
* Start-date - do not show any transaction or summaries before this date. A date picker is used that allows the user to type in a date in "dd/MM/YYYY" or "YYYY-MM-dd" formats.
* End-date - do not show any transaction or summaries before this date. A date picker is used that allows the user to type in a date in "dd/MM/YYYY" or "YYYY-MM-dd" formats.
* Month - a selection list (allowing multi selection) from which the user can select months of the year to show in the main pivot table. There is an additional selection option for "Annual" which allows the user to keep the annual total column. When this filter is applied, only the columns representing the selected months are showing, giving the user an easy way to compare month to month across consecutive years.


#### Behaviours
If a user select a start-date later than the current end-date, the end-date will be removed.
If a user selects an end-date earlier than a start date, the start-date value will be removed.

### Transaction List
The transation list is a panel displayed only after a cell is selected.
The panel has a title including the category and year_month currently select in the spending by category table. When there are multiple selections, the title is repeated once for each cell selected.
The main window is a table showing all rows from the spending table that are summed in the selected cell(s) from the spending by category pivot table.
The table must be sortable by the user clicking on the column headings.
The column widths must be adjustable by the user.
The columns to display are recorded_date, narrative, amount and person.

### Filters
A substring text search filter (case insensitive) should be available for the user to filter displayed entries by. This substring search should only consider the contents of the narrative column.

### Behaviours
When the category column of a row is selected, a selection list will be presented to the user allowing them to choose a different category for this transaction. If a selection is made that is different to what was already present, a new assignment entry is added to the Assignments page. It is not saved to the database by this window.

If the transaction list is long and requires additional height beyond the bottom of the page, the list should scroll whilst the remainder of the page stays as it it. The column names should remain in place.

When a column name is clicked, the rows should be sorted by that column. Consecutive clicks should reverse the sort order. An downward facing arrow in the column title should indicate ascending order, while a downward arrow should be used for ascending sort order.

The top right of the Transaction List should have an [X] button for close. This should be beneath the row that contains the Login/Logout buttons.

## Mortgage Progress
This window presents graphs showing the total outstanding mortgage since 2023-07-07.
The morgage database table shows the effective balance on a day when a transaction was recorded. For any day without a transaction on that date, the most recent prior transaction is considered still accurate.

### Appearance
This page displays a line graph and a table of transactions. The line graph should have an arrow in it's top right corner expanding it across the area used by the transaction list. Once expanded, there will be an arrow to return the graph to it's original size so that the transaction list can be used again.

The Mortgage Progress graph shows effective_balance on the vertical axis and dates on the horizontal. It is a single line. When there is no value for a given date, the most recent effective_balance from the mortgage table is shown. The graph should show 1 value per week (Monday) however the axis should only show years and months. 

The transaction list table should be on the right hand side. The columns shown should repayment_date, effective_balance, and loan end date.

The loan_end_date column is not available in the database but should be calculated. This should be calculated using a function equivalent to the Excel "NPER" function. The required data is present in each row of the mortgage table - the annual interest rate is in the column named "interest_rate" and the fortnightly repayment amount is in the column called "fortnightly_payment".

## Transaction Assignemnt
This window displays all transactions from the table "stg_uncategorised". They will be sorted by most recent data first, and for transactions of the same date they will be sorted alphabetically.
The column "category" is a drop down list allowing the user to select from any values in the "Category" table. The entries are shown with the 5-most commonly used categories at the top of the list, and the remainder shown in alphabetical order.
At the top right of the page will be a button labelled "Upload". This will upload all assignments the user made - ignoring any rows where no assignment was made. The target of the upload will be the table "transaction_assignment", and the column 'recorded_date', 'narrative', 'amount',  and 'category' are all that are needed. The column "file_id" can be left NULL if the target database allows this.
Any assignment made on this screen must only be uploaded once.



# Use Case List
User collapses a row in the monthly summary
User re-expands a row in the monthly summary.
User flicks between 1-bsed month and mid-month to mid-month
User clicks different cells in the pivot table and transaction list must respond
When user multi-selects cells in the pivot table all transactions must be shown in the transactionlist.
Each spending by category filter and it's result

# Resolved Decisions

## Spending and selection

- The Spending by Category pivot has categories as rows and months as columns. Category rows can be collapsed and expanded.
- A normal cell click replaces the selection. Ctrl-click adds a cell to the selection. Keyboard navigation is supported.
- Selecting an annual or category total shows every transaction included in that total. Category totals include only visible month columns and appear after the final annual total.
- Empty pivot cells display `0.00` in a faint grey font. Pivot monetary cells omit the AUD dollar symbol to preserve horizontal space.
- The application uses AUD and a configured application timezone based on the home network's local timezone.

## Dates and ranking

- Date input accepts `YYYY-MM-dd` first and `dd/MM/YYYY` second. `MM/dd/YYYY` and other formats are rejected.
- End-date is exclusive.
- Mid-month reporting uses periods of `[15th, next month's 15th)`.
- The five most common categories are recalculated at initial data load and source refresh using the six months ending at the maximum `spending.recorded_date`; ties are alphabetical.

## Assignments

- Category edits from the transaction list and Assignments page share one pending assignment list. Only the latest choice for a transaction is retained before upload.
- All authenticated accounts may upload. Upload is atomic and rejects the whole batch if duplicate entries occur, including duplicates within the pending batch.
- A duplicate is identified by `recorded_date`, `narrative`, and `amount`, excluding category and ID. Duplicate rejection shows all available existing assignment fields and the attempted values.
- Conflicting pending assignments remain available for individual removal and retry.
- A transaction may be revised before upload but is locked after upload for the current tab. A completed source refresh clears temporary locks and is authoritative.
- Successful upload clears pending assignments but does not refresh source data. A purple heading above the spending pivot indicates that displayed summaries may be stale until refresh.
- Source refresh, destructive navigation, and logout prompt with "Upload Assignments or Discard?" when pending assignments exist. Discard clears all pending assignments.

## Refresh and errors

- Refresh reloads all source data. If it fails, the previous data remains visible, pending assignments remain intact, and a low-level technical error is shown to the user and logged in the browser console.
- Invalid mortgage NPER calculations leave the loan-end date blank and log the input values, calculation, and erroneous result to the browser console.

## Authentication and deployment

- Authentication uses separate statically configured accounts with hashed passwords, persistent secure sessions, a default 30-day configurable lifetime, generic login failure messages, and lightweight rate limiting.
- The application/container provides HTTPS using configurable certificate and key files. If they are missing, the application may run over HTTP but must warn prominently; functionality is not blocked.

## Mortgage

- The mortgage chart starts at the first available mortgage transaction and carries the most recent value forward, never backward. The mortgage transaction table is not filtered when a chart point is selected.
- Invalid loan-end calculations have no invented date and do not block the rest of the mortgage view.