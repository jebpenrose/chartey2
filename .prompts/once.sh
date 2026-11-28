#!/bin/bash

issues=$(cat .scratch/chartey-finance-dashboard/issues/*.md 2> /dev/null || echo "No issues found")
commits=$(git log -n 5 --format="%H%n%ad%n%B---" --date=short 2> /dev/null || echo "No commits found")
prompt=$(cat .prompts/impl.md)

# echo "Previous commits: $commits Issues: $issues $prompt"

copilot --prompt "Previous commits: $commits Issues: $issues $prompt" \
	--allow-all-tools --allow-all-paths --no-ask-user

# The spec can be found at: .scratch/chartey-finance-dashboard/spec.md
# Additional context is available from: CONTEXT.md
# qexThe issue list is available in: 

