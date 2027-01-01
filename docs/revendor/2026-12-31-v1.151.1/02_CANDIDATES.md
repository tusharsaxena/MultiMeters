# Candidates: LibKa0s v1.151.0 -> v1.151.1

Read from the library's `CHANGELOG.md` block v1.151.1 and the `Since` markers of the two majors that moved. **None.**

## Delivered by the copy alone

- The green edge after a save on **Window name** lasts its two seconds when the page is drawn again later.
- A refresh of that box that changes nothing makes no garbage.
- A save that releases its own box and is refused in silence keeps the text.

## Not a candidate

- **`row.saveBox = false`** (OptionsWidgets 51) is for a text row inside a draft editor whose own Save stores everything.
  This addon has no such editor.
