## 0.1.0

Initial release.

- `NumberFlow`: per-digit animated number ticker widget. Only the digits that change roll, up for increases and down for decreases.
- `NumberFlowDefaults`: ready-made `format` helpers (`thousands`, `thousandsLong`, `plainDouble`, `plainLong`) and the default animation duration.
- `formatWithThousands` and `groupThousands`: pure, locale-free formatting helpers.
- Slots are keyed from the right, so a growing number inserts a new leading digit instead of re-rolling the existing leading digit.
