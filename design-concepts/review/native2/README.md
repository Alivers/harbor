# Switchboard visual review: before and after the calmer pass

All screenshots use the built-in sample data (`HARBOR_SNAPSHOT_SAMPLE=1`). None show real machine state.

- `before/` is PR #4 at ff79a7e.
- `after/` is PR #4 at 64e1022, after the calmer pass.

File names are `state-appearance-size.jpg`, downscaled to 1600 px wide. `after/` adds `legend-popover`.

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

Status after the pass: fixed, partly fixed, or open.

| # | Problem | After |
|---|---|---|
| 1 | Every row, tag and chip is outlined | fixed |
| 2 | The selected row has a heavy outline plus a fill | fixed |
| 3 | worker-2 stopped shown three times | fixed (strip and row only) |
| 4 | "Since" and reclaimable shown in both the header and the deck; the strip repeats column counts | fixed |
| 5 | Reclaimable is 2.3G in the header but 2.1G in column 03 | fixed (one total) |
| 6 | The legend bar takes a row on every screen | fixed (popover) |
| 7 | The search placeholder is awkward | partly: no longer truncated at 1280, wording unchanged |
| 8 | VMs say "4c" where everything else says "4 CPU" | open |
| 9 | A single unused volume's action says "Prune" | open |
| 10 | Deck "connected" chips read backwards ("postgres mounted by", "postgres uses postgres") | open |
| 11 | Exec says "Start this resource" for the running engine and for cluster nodes | open |
| 12 | Cluster node deck shows a Files tab | open |
| 13 | Host popover shows both "Log in" and "Log out"; "runtime fabric" is jargon | open |
| 14 | Engine sheet shows "[container.dns]" brackets | open |
| 15 | Mixed capitalisation ("Start engine" / "Start Engine", "Set Up Apple Container") | open |
| 16 | ⌘K parsed result wraps and breaks inside a flag | open |
| 17 | Disk card command boxes sit at different heights | open |
| 18 | Deck Overview section headers are misaligned | open |
| 19 | Engine sheet tiles truncate their titles | open |
| 20 | Host popover is not anchored under its button | open |
| 21 | Build form context placeholder wraps | open |
| 22 | When the engine is stopped, the header keeps "Since" and reclaimable, the deck keeps old logs, and there are two Start buttons | open |
| 23 | The Run form's exact command ignores the visible field values (placeholders look like values) | open |
| 24 | Settings opens with the CLI path selected; there is a large empty area | open |
| 25 | Large empty areas in the Exec and Files panes | open |

### New in the after set

- At 1280×800, the trace bar's chips run past the edge ("net ba…").
- In a traced row, the DNS alias truncates.
- Dashed boxes around unused volumes are slightly wider than the other rows.
- The deck's "Trace" control is plain text and reads like a label.
