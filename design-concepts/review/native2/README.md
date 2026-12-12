# Switchboard visual review: before and after the calmer pass

All screenshots use the built-in sample data (`HARBOR_SNAPSHOT_SAMPLE=1`). None show real machine state.

- `before/` is PR #4 at ff79a7e.
- `after/` is PR #4 at 70622e3: the calmer pass (64e1022) plus the small-problem fixes.

File names are `state-appearance-size.jpg`, downscaled to 1600 px wide. `after/` adds `legend-popover` and `util-new-run-empty`; `util-new-run` there has values filled in so the command preview can be checked against the fields.

## What the calmer pass changed

- Rows no longer have boxes. Hover and selection are a background fill, and faults get a 3 pt left bar.
- Kind tags appear only in the deck, the tabs, the trace bar and ⌘K.
- The port is the only chip. Volume, image and DNS name share one grey second line.
- Names are SF Pro 13 medium and metadata is mono 11 grey. Headers use one small-caps style.
- Networks and clusters use a thin left rail. Clusters no longer nest cards, and the worker-2 banner is gone.
- The Shapes legend is now a popover. The trace bar shows only while a trace is active.
- Each fact shows in one place:
  - faults appear in the strip and on the row only;
  - the "Since" count and reclaimable size appear in the header only;
  - one reclaimable total is used everywhere.

## Small problems found in the before set

All fixed: 1 to 6 by the calmer pass (64e1022), the rest in 041da6d to 70622e3.

| # | Problem | Fix |
|---|---|---|
| 1 | Every row, tag and chip is outlined | Rows have no boxes; the port is the only chip |
| 2 | The selected row has a heavy outline plus a fill | Fill only |
| 3 | worker-2 stopped is shown three times | Strip and row only |
| 4 | "Since" and reclaimable are repeated in the deck; the strip repeats column counts | Header only; the deck shows Changes / Disk / New |
| 5 | Reclaimable is 2.3G in the header but 2.1G in column 03 | One total everywhere |
| 6 | The legend bar takes a row | "?" popover |
| 7 | The search placeholder is awkward | "Find or run a command (e.g. run nginx on 8080)" |
| 8 | VMs say "4c" | "4 CPU · 4 GB" |
| 9 | A single unused volume's action says "Prune" | "Delete", with the exact command in the confirm |
| 10 | Deck "connected" chips read backwards | Relation first: "mounted by postgres", "uses postgres (DATABASE_URL)" |
| 11 | Exec says "Start this resource" for the engine and nodes | A message for each kind; exec works on running nodes |
| 12 | The node deck shows a Files tab | Tabs are shown only for what each kind supports |
| 13 | Registry shows both "Log in" and "Log out"; "runtime fabric" is jargon | Only "Log out"; the title is "This Mac · macOS 27" |
| 14 | "[container.dns]" brackets in the engine sheet | "DNS defaults", with `container.dns` shown once beside the path |
| 15 | Mixed capitalisation | Sentence case in all views |
| 16 | The ⌘K parsed result wraps mid-flag | One-line title; the command wraps only between arguments |
| 17 | Disk card command boxes sit at different heights | Aligned |
| 18 | Deck Overview headers are misaligned | One baseline |
| 19 | Engine sheet tiles truncate | Two columns; titles wrap to two lines |
| 20 | The host popover is not under its button | Anchored to the host segment |
| 21 | The build placeholder wraps | Wraps only between arguments |
| 22 | Engine stopped keeps stale header pills and old logs, and has two Start buttons | Pills hidden, logs cleared with a note, one Start engine |
| 23 | The Run preview ignores the field values | Preview and run use the same argv; placeholders are grey |
| 24 | Settings selects the CLI path and has empty space | No auto-select; the sheet fits its content |
| 25 | Large empty Exec and Files areas | Compact Exec input and results; one-line Files empty state |
| 26 | Trace bar chips run past the edge at 1280 | "+N more" chip; "Clear trace" stays visible |
| 27 | A traced row's DNS alias truncates | Metadata has priority; the trace tag moves right |
| 28 | Dashed outlines of unused rows are wider than other rows | Same edges as the other rows |
| 29 | The deck's "Trace" reads like a label | A button with an icon; "Tracing" when active |

### Still visible in the after set

- In a traced row, the right-hand trace tag itself can truncate ("used by web-…").
- The engine sheet's system operation tiles use the command catalog's Title Case names ("Start Engine", "Disk Usage").
