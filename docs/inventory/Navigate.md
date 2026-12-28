# PotPlayer `Navigate.pdf` inventory

## Source

The source is [`PotPlayer/Navigate.pdf`](../../PotPlayer/Navigate.pdf), a
five-page screenshot document. It has no searchable text layer; the visible
labels below were read from the rendered pages.

## Main-menu entry

| Menu | Shortcut | Destination |
|---|---|---|
| Navigate | F3 | Opens the Navigator window shown on pp. 2–5 |

## Navigator sections

| PDF page | Section | Visible content and controls | Values/defaults shown |
|---|---|---|---|
| 2 | File Navigator | Left navigation: Last played folder, Desktop, Downloads, Videos, Music, local drives, Network, plus Album Navigator, URL Navigator and Menu Navigator. The right pane shows parent navigation, supported media and folders. A search box, options menu, settings/pin/close controls are visible. | The screenshot is rooted at `C:\Program Files\DAUM\PotPlayer`; this is Windows-specific and not a Linux default. No sort/filter default is established. |
| 3 | Album Navigator | Album list includes `Default` and `This PC`; the content pane displays `File not found.` in this captured state. The same search/options and window controls remain visible. | `Default` is selected in the screenshot; it is not evidence of a universal default. |
| 4 | URL Navigator | Visible entries: `Radio.asx`, `TV.asx`, and a truncated `YouTube Most...`; content pane displays `File not found.` | No source URLs, playback defaults, or selected entry are legible. |
| 5 | Menu Navigator | Displays the main menu hierarchy, including Navigate (F3), Open, Tools, Album/Favorites, Close Playback (F4), Playback, Subtitles, Video, Audio, Filters, Skins, and Misc. The view is scrollable. | This is a menu listing, not a separate set of playback defaults. |

## Linux interpretation

- Replace Windows drive letters and shell locations with Linux home folders
  and visible removable/network mounts. File Navigator discovers volumes under
  `/media`, `/mnt`, and `/run/media`, plus known network filesystem types from
  `/proc/self/mountinfo`; existing remote/network album support remains.
- Navigator Settings supports a persistent custom home folder (blank restores
  system home), sidebar width (120–440 px, default 235), window opacity
  (10–100%, default 100), text scale (75–150%, default 100), and visibility
  toggles for Desktop, Downloads, Videos, Music, Pictures, and Documents quick
  locations (visible by default when present). Removable/network locations,
  search, and Album/URL/Menu sections also have visibility settings; File and
  Home remain available. File Navigator supports List, Tiles, and Details
  layouts (List is the default); Details shows file type, size, and modified
  time. Subtitle, Remote Servers, Bookmarks, Current File, and Chapters are
  also separate sections, each visible by default and independently hideable.
  Subtitle Navigator lists active subtitle tracks and can open the existing
  subtitle picker. Chapters lists mpv chapter titles and timestamps and seeks
  when selected; it is unavailable without an active mpv item and chapter
  metadata. A local image/video hover preview is optional and defaults off; it
  supports BMP/GIF/JPEG/PNG/WebP images and extracts one video frame with the
  existing `.deb` `ffmpeg` dependency. Video previews are loaded on demand and
  cached for the open Navigator. Window size supports Automatic
  (default), 640×480, 800×600, 1024×768, 1280×1024, 1920×1080, Fullscreen, and
  Custom (40–100%, default 80%). Presets are constrained to the available
  display area. The base background color defaults to `#1D1D1D`; a separate
  sidebar color defaults to the base color, primary text color defaults to
  white, and secondary text color defaults to `#B0B0B0`. Font family accepts
  an installed system font name; blank uses the app default. These settings
  apply to F3, Navigate > Files, and Default Open Action > File Navigator.
  Quick-location paths follow XDG `user-dirs.dirs` with Linux standard-folder
  fallbacks. No apt dependency was added; `ffmpeg` was already required by the
  `.deb` package.
- The preview implementation covers local images and video thumbnails, not
  every arbitrary media/source rollover shown by PotPlayer. Chapter title
  matching/automatic title-based skipping is not implemented. The PDF's 22%
  pane width is adapted to a pixel width because the existing Linux Navigator
  uses a fixed-width sidebar.
- Reuse the current album/playlist state for Album Navigator.
- Keep URL entries user-configured; the screenshot does not provide usable
  URLs for its radio/TV examples.
- Reuse the existing menu model for Menu Navigator rather than maintaining a
  second, divergent set of menu actions.
- F3 opens Navigator; Ctrl+F12 opens it directly to Menu Navigator. Ctrl+F12
  can be remapped with the rest of the keyboard shortcuts.

## Manual verification

1. Open Navigator with F3, open Navigator Settings, and choose an existing
   directory as the home folder.
2. Save and verify the File Navigator opens at that directory and its Home
   quick-location points there.
3. Close and reopen Navigator; verify the selected directory persists.
4. Select **Use system home folder**, save, and verify Home returns to the
   system `HOME` directory.
5. Enter a nonexistent folder manually and verify the setting is rejected
   without replacing the saved location.
6. Adjust pane width, opacity, and text scale; save and verify each affects the
   current Navigator and persists after closing and reopening it.
7. Hide quick locations in Navigator Settings, save, and verify only the
   selected locations disappear; restore the toggles and verify they return.
8. Switch File view between List and Tiles, save, and verify files/folders keep
   their ordering, search, and open behavior in both layouts.
9. Press Ctrl+F12 outside a text field; verify Menu Navigator opens directly.
   Confirm the shortcut can be remapped in Keyboard Bindings.
10. Select each window-size option and save; verify the Navigator fits the
    display and Automatic restores the app's original adaptive size.
11. Choose a Navigator background color, save, and verify the main Navigator
    background updates and persists; reopen the picker and cancel to ensure the
    saved color is unchanged.
12. Set Font family to an installed Linux font such as DejaVu Sans; verify all
    Navigator text uses it. Clear the field to restore the app font.
13. Mount a removable volume under `/media`, `/mnt`, or `/run/media` and a
    supported network filesystem; verify each appears as a quick location and
    opens at its mount path.
14. Change the secondary text color, save, and verify muted labels and icons
    update; restart Navigator and confirm the color persists.
15. Hide and restore Subtitle, Remote Servers, Bookmarks, Current File, and
    Chapters separately; confirm File remains available.
16. With subtitle tracks loaded, open Subtitle Navigator, select a track, and
    verify the active subtitle changes. Use a short local video with embedded
    chapters on mpv, open Chapters, select a title, and confirm playback seeks
    to its timestamp. Confirm the chapter section reports its limitation on
    other backends or when no media is playing.
17. Enable preview-on-hover, hover an image and a local video, and verify the
    image preview still works and one video-frame preview appears. Confirm a
    list of videos does not launch ffmpeg until a preview is opened; disable
    the setting and verify previews stop.
