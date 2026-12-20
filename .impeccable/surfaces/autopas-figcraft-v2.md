# Surface Brief: AutoPas FigCraft Redesign v2 (C3, P2, P3, P4 + Design System)

- **Scope & Mode:** Operate (Android mobile UI, `390×844` baseline, redesign of 4 key screens + Design System Board in FigCraft before syncing to Flutter).
- **Audience & Scene:** Teaching Factory TKRO SMKN Pasirian staff & optional customers; semi-outdoor bright daylight workshop; one-handed fast scanning.
- **Confirmed Choices:** Red SMKN accent + official emblem preserved; light high-contrast surfaces replacing dark slab headers; 4-screen pilot (`C3`, `P2`, `P3`, `P4`) + Design System first.

## Direction contract

THESIS: AutoPas operates like a crisp Indonesian workshop service & rate board (*Papan Tarif & Jadwal Bengkel*)—flat chalk-paper ground, straight tabular columns, and 1px hairline rules instead of nested dark-header cards and pill soup.
OWN-WORLD: Ground `#F7F6F2`, tonal band `#EFECE5`, elevated active surface `#FFFFFF`, ink `#141619`, muted `#5C5B55`, hairlines `#D8D6CE`, anchor rule `#141619`, committed SMKN crimson `#C81E24`, amber `#B45309`, safe green `#15803D`. Typography pairs `Bahnschrift` (DIN-style plates, metrics, headings) with `Figtree` (clean body & controls), tabular numerals everywhere, 8px control radius, zero left-border bars, zero eyebrows.
STORY: Staff open `P2` to read today's omzet, cash/QRIS split, overdue oil alerts, and active queue in one sweep; manage cars cleanly on `P3` (`Menunggu`/`Dikerjakan`/`Selesai` with accurate filtering); ring items fast with uniform row steppers on `P4`. Customers open `C3` to see their active car's oil countdown once—clear and actionable—without duplicate warning boxes.
FIRST VIEWPORT: Light 56px top app bar with `AutoPas` wordmark and date, open high-contrast hero numeral anchored by a 1px `#141619` rule, full-width primary `#C81E24` CTA beside an outlined secondary action, hairline-divided tabular ledger rows using small 7px status dots (left plate/item, middle owner/meta, right km/price/status), tonal summary footer strip where needed, and a crisp 64px white 4-tab bottom navigation bar.
FORM: Candidate #3 (*Papan Tarif & Jadwal Bengkel*), `seed:2caca039e5f9e0e0`. Raised by all five declined challengers: zero duplicate labels/pills (Saville), single-layer depth (Acetate), weight/dot hierarchy (Star Atlas), single-vehicle focus on C3 (Snap Feed), four measured neutral steps (Darkroom).
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
