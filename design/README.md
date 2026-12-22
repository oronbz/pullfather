# The Pullfather — design assets

macOS menu bar app for GitHub pull requests (a PullBar Pro alternative).

**Tagline:** "It's not personal. It's just business logic."

**Live design canvas:** https://claude.ai/artifact/6n3ccwQSHFF257kD9uLvPf
(app icon, menu bar glyph, popover mockup; the source of truth if these files drift)

This covers the icon, the glyph and how the popover looks. Behaviour (context menus, Settings, notifications) lives in `GLOSSARY.md` and the code.

## Files

| File | Use |
|---|---|
| `AppIcon.svg` | Master app icon, 1024×1024 vector, macOS squircle grid (824px body at 100px inset) |
| `AppIcon-1024.png` | Rendered master |
| `AppIcon.iconset/` | All macOS sizes 16–512 @1x/@2x, drop into an asset catalog AppIcon set |
| `AppIcon.icns` | Built from the iconset with `iconutil` |
| `MenuBarIcon.svg` | Menu bar glyph, 18×18 vector, black on transparent. Use as a **Template Image** (Render As: Template) with Preserve Vector Data |
| `MenuBarIcon.png`, `MenuBarIcon@2x.png` | Raster fallbacks of the glyph |
| `EmptyBusiness.svg` | The Don with both palms on his cheeks, 80pt, shown when Business is empty. Two fixed colours (Bone disc, Hat black ink), not a template. Drawn with image generation, then traced with `potrace` |
| `popover-reference.png` | Popover mockup render (2×) |
| `menubar-glyph-reference.png` | Glyph on light/dark bars, idle and with a count |

## Concept

A noir fedora with a git branch tucked in the hatband like a feather. The branch forks once and ends in a red commit node.

## Palette

| Token | Hex | Where |
|---|---|---|
| Oxblood light / mid / dark | `#A3222A` / `#6A1017` / `#3A070B` | Icon background radial |
| Hat black | `#1D1818` (crown), `#121010` (brim) | Icon |
| Bone | `#EDE3D1` | Hatband, branch |
| Commit red | `#B3202A` | Branch tip node, accent |
| Brass | `#C9A45C` | Popover section labels, Auto-merge icon (`arrow.triangle.merge`, 13pt bold) |
| Popover surface | `rgba(33,27,25,0.94)` | Popover background |
| Text primary / secondary / muted | `#F2E9DA` / `#B8AB98` / `#9C9083` | Popover text; secondary is also the Re-requested badge |
| Checks pass / running / fail | `#4FA464` / `#4F8FD9` / `#D9534A` | Status icons (check / ring / cross); running blue is also the Commented badge |
| Amber | `#D9A441` | Changes requested badge, warnings |
| Additions / deletions | `#4FA464` / `#E0645B` (Bone: `#2B7040` / `#A8322A`) | Line changes on rows |

## Popover

- Header: mini app icon, "The Pullfather" in Playfair Display 700 at 20pt, tagline in Playfair Display italic at 13pt, refresh button.
- **BUSINESS**: PRs awaiting your review (avatar, title, repo #number · +added −removed · age, CI status). A PR other reviewers have answered gets a third line at metadata size: the Answer in its Family badge colour, semibold, then "by" and up to two reviewers with a count of the rest, in muted text ("Approved by tessio, hagen +2").
- With nothing awaiting review, Business shows `EmptyBusiness.svg` at 80pt, centred above "No favors asked. Enjoy the cannoli." Family's empty line stays plain text.
- **FAMILY**: your own PRs (title, repo #number · +added −removed · age, review badge, Auto-merge icon when it's on, CI status).
- Line changes sit between the number and the age, and the age is in muted text. Line changes are in additions green and deletions red, abbreviated past 999 (`+1.2k`). When the row is too narrow, the start of the repo truncates with an ellipsis, so the owner goes first; the number, line changes and age always show in full.
- Footer: Open GitHub ⌘O, Settings… ⌘,, Quit The Pullfather ⌘Q. When a newer release is out, "Update to x.y.z" ⌘U comes first: clicking it downloads the release with Homebrew, quits, upgrades and relaunches; right-clicking offers the release notes and the upgrade command to copy. The same update also shows as a dismissible row at the top of the list, styled like the notifications hint; dismissing it hides that version for good, until a newer one is published.
- Body text uses the system font (SF Pro) at 13pt, with 11.5pt metadata. Width 384pt, corner radius 12, row radius 7.
