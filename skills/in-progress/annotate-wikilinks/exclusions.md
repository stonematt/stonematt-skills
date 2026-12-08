# annotate-wikilinks exclusions (default)
#
# Names below are skipped when first-mention-linking markdown. A vault-side
# override at `<data dir>/exclusions.md` (the folder ANNOTATE_WIKILINKS_DIR names
# under the vault root) replaces this file entirely, so copy this file there and
# add to it, starting with your own name.
#
# One name per line. Case-insensitive. Lines starting with `#` are comments.
# Every non-comment, non-empty line is treated as a literal exclusion entry —
# do NOT include prose, headings, or any other free text below this line.

# self-name variants: none by default. Add yours in the vault override,
# e.g. "Jane", "Jane Doe", "JD".

# common false-positive single-word "names" (day/month/title noise)
# (these prevent ghost-file mode from wikilinking these terms)
Monday
Tuesday
Wednesday
Thursday
Friday
Saturday
Sunday
January
February
March
April
May
June
July
August
September
October
November
December

# generic titles that aren't proper nouns
Executive Director
Director
Manager
CEO
CFO
COO
Board

# common-noun ambiguous program names
Bridge
Marketplace

# incidental meeting/collaboration tooling (not a subject of the work — materiality gate)
# See the "Product / technology materiality" rule in SKILL.md — this denylist is the
# hard-skip backstop; the rule generalizes it to tooling not yet listed here.
Teams
Slack
SharePoint
Zoom
Google Meet
Outlook
Webex
