# PotPlayer Audio inventory

## Sources and scope

- [`PotPlayer/Audio.pdf`](../../PotPlayer/Audio.pdf), p. 1: the Audio menu and
  the Select Audio Stream submenu.
- [`PotPlayer/Main.pdf`](../../PotPlayer/Main.pdf), pp. 15–18 and 25–44:
  Control Panel tabs and Audio equalizer.

The PDFs are screenshot-based. A highlighted menu item, checked box, selected
preset, and displayed slider value describe the captured state only; they do
not prove an application default.

## Audio menu (Audio.pdf p. 1)

| Menu item | Visible submenu/options or behavior | Shortcut visible |
|---|---|---:|
| Select Audio Stream | Both; Left channel; Right channel | `A` (shown beside the item) |
| Audio Renderer | Submenu indicator; child options are not shown | — |
| Audio Renderer (Pass-through) | Submenu indicator; child options are not shown | — |
| Audio Renderer (2nd Device) | Submenu indicator; child options are not shown | — |
| Output Speakers | Submenu indicator; child options are not shown | — |
| Output Format/Resample | Submenu indicator; child options are not shown | — |
| Output Mode | Submenu indicator; child options are not shown | — |
| Playback Volume | Submenu indicator; child options are not shown | — |
| System Volume | Submenu indicator; child options are not shown | — |
| Increase Volume | Volume increase action | Up |
| Decrease Volume | Volume decrease action | Down |
| Mute | Mute action | M |
| Use Equalizer | Enable/disable equalizer | Shift+E |
| Equalizer Presets | Submenu; preset names are listed below | — |
| Audio Sync | Submenu indicator; child options are not shown | — |
| Audio Effects | Submenu indicator; child options are not shown | — |
| Audio Recording | Submenu indicator; child options are not shown | — |
| Audio Pitch | Submenu indicator; child options are not shown | — |
| Use Built-in Audio Transform Filter | Checkbox; checked in the screenshot only | Shift+X |
| Audio Processing Settings... | Opens a settings dialog; dialog contents are not shown | — |

The Select Audio Stream submenu displays **Both**, **Left channel**, and
**Right channel**; **Both** is selected in the capture only.

## Control Panel Audio tab (Main.pdf pp. 15–18, 25–44)

- The Control Panel has Audio, Video, Subtitle, and Playback tabs.
- The Audio tab shows an **Equalizer** checkbox, a preset selector, ten band
  sliders labelled `60`, `170`, `310`, `600`, `1k`, `3k`, `6k`, `12k`, `14k`,
  and `16k`, plus vertical controls labelled `VOL` and `PST`.
- Preset names visible across the screenshots: `(Default)`, `Classical`,
  `Club`, `Dance`, `Full Bass`, `Full Bass & Treble`, `Full Treble`, `Laptop`,
  `Large Hall`, `Live`, `Loudness`, `Party`, `Pop`, `Reggae`, `Rock`, `Ska`,
  `Soft`, `Soft Rock`, and `Techno`.
- `(Default)` is selected and the equalizer checkbox appears unchecked in one
  capture. Other captures show preset-specific slider positions. These are
  screenshot states, not verified product defaults. Numeric curves and the
  exact meaning/range of `VOL` and `PST` are not legible enough to treat as
  requirements.

## Linux implementation evidence and limits

- Rein Player already selects embedded audio tracks and can load an external
  audio file with mpv. The Control Panel Audio tab already exposes player
  volume; the menu already contains the available audio tracks. These working
  paths should remain unchanged.
- The Control Panel Audio tab implements an opt-in persisted 10-band EQ and
  the named presets for mpv, GStreamer, and VLC. The preset names mirror the
  screenshots, but their gain curves are approximate because the screenshots
  do not provide readable numeric values. mpv uses FFmpeg's `equalizer` audio
  filter; GStreamer uses `equalizer-nbands`; VLC maps the ten displayed bands
  onto libVLC's native frequency bands. Shift+E toggles the EQ and remains
  remappable through Keyboard Preferences.
- On Linux, the same tab lists mpv/GStreamer/VLC output devices and stores a
  selection per backend. GStreamer and VLC apply a changed device when the
  next media item opens; mpv uses its audio-device API. The tab also reads and
  changes the default system sink volume with `pactl`, preserving relative
  channel balance.
- `.deb` adds the `pulseaudio-utils` apt package to provide `pactl`. System
  volume needs a running PulseAudio-compatible server, including PipeWire's
  PulseAudio compatibility service; the app reports missing utility/server
  errors rather than silently treating them as success.
- Pass-through, secondary output device, Windows-specific renderer choices,
  channel-only output, format/resampling menus, sync/effects/recording/pitch,
  and the built-in transform filter remain unimplemented; do not imply Linux
  parity without a separate backend-specific design and test.
