#!/bin/bash
# Print used GitHub Copilot premium requests for the herdr tab bar.
# Uses the (undocumented) endpoint the Copilot editor clients use, authenticated
# through the gh CLI login. Herdr hides the entry when this exits non-zero.

PATH="/opt/homebrew/bin:$PATH"

gh api /copilot_internal/user --jq '.quota_snapshots.premium_interactions
  | if .unlimited then "\uf4b8 unlimited"
    else "\uf4b8 \(100 - .percent_remaining | round)% (\((.entitlement - .remaining) / 100 | round / 10)k/\(.entitlement / 1000)k)"
    end'
