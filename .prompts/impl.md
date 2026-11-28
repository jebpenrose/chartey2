# ISSUES

Local issue files from .scratch/chartey-finance-dashboard/*.md are provided at start of context. Parse them to understand open issues.

You will work on all issues in order.

You've also been passed a file containing the last few commits. Review these to understand what work has been done.

If all issues have been completed, output <promise>NO MORE ISSUES</promise>

# TASK SELECTION
Pick the next task. Prioritise tasks in this order:

1. Critical bugfixes
2. Development Infrastructure

Getting development infrastructure like tests and types and dev scripts ready is an important precuror to building features.

3. Tracer bullets for new features

Tracer bullters are small slices of functionality that go through all layers of the system, allowing you to test and validate your approach early. This helps in identifying potential issues and ensures that the overall artchitecture is sound before investing significant time in development.

TL;DR - build a tiny, end-to-end slice of the feature first, then expand it out.

4. Polish and quick wins
5. Refactors

# EXPLORATION
Explore the repo

# IMPLEMENTATION
Use /tdd to complete the task.

# ARCHITECTURE

The use of DuckDB as the analytics engine within the frontend must be adhered to.

# FEEDBACK LOOPS

Before committing, ensure all tests are executed and complete successfully.

# COMMIT

Make a git commit. The commit message must:

1. Include key decisions made
2. Include files changed
3. Blockers or notes for next iteration

# THE ISSUE

If the task is complete, move the issue file to `.scratch/chartey-finance-dashboard/issues/done/`.

If the task is not complete, add a note to the issues file with a description of current state.

# PROGRESS

Only work on one task for an issue at a time.

Update progress.txt with a summary of what you did

# TESTING

Ensure all functionality is testable with a TDD style approach.

The test database can be connected to with connection details in .env

Simple vertical slice testing should be performed to ensure successful integration across layers and including real data access.

# CONTEXT

The /CONTEXT.md contains brief context
The file /doc/Detailed_Design.md should be referred to and utilised as much as possible
The file /doc/requirements.md contains specific information about the source data, application and expectations.
The file /doc/spec.md can be ignored because it was used to generate the issue list.