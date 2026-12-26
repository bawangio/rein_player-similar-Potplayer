# PotPlayer `Video.pdf` inventory

## Source and scope

[`PotPlayer/Video.pdf`](../../PotPlayer/Video.pdf) contains 105 screenshot
pages. The PDF has no text layer, so labels and displayed values below were
read from the screenshots. A selected item, checked box, numeric value, or
Windows path records only that screenshot state; it is not assumed to be a
factory default.

## Video menu and keyboard shortcuts

The Video submenu is shown on pp. 1–6, 8, 22–26, 30, 36–37, 44, 55, 59–65,
68, 71, 73–75, 85, 87–88, 91–92, 95–96. No keyboard shortcut is shown for
opening the Video menu itself.

| Menu item / submenu | Visible actions and options | Shortcut shown |
|---|---|---|
| Video Renderer | Auto; VMR 7/9 Windowed or Renderless; EVR; EVR Custom Present; Haali; Madshi; MPC; built-in Direct3D 9, Direct3D 11 and OpenGL renderers; Null (compressed/uncompressed) | — |
| Pixel Shaders | Pre-Resize and Post-Resize shader lists; apply only to video image; reload list; open shader folder; display ICC, YCgCo, SMPTE ST 2084 and ST 2086 corrections; Pixel Shader Settings | Menu accelerator `S`; `Shift+P` (pre-resize), `Ctrl+Alt+P` (post-resize) |
| 3D Video Mode | Enable/disable/auto; source SBS, TAB or original image; output modes; swap/flip eyes; auto-detect input; right/bottom image positioning; stereo subtitle mode; settings | Menu accelerator `J` is visible; no action chord shown |
| Video Transform Filter | Cycle transform-filter usage; Always Use, Disable with conditions, Disable | `Ctrl+X` |
| Resize | Do nothing; resize for smaller/larger input; always resize; Video Resizing Settings | — |
| Deinterlacing | Cycle mode; Auto, Enabled, Disabled; Deinterlacing Settings | `Ctrl+I` |
| Extend/Crop | Aspect-ratio extending/cropping presets, pixel extension/crop, reset/move video position, Extend/Crop Video dialog | `Ctrl+Q` opens the dialog |
| Bottom Margin | No margin; 5%, 10%, 15%, 20%, 25%, 30% of video area; subtitle-only and Pan&Scan fallback toggles | `Ctrl+Alt+B` |
| Video Effects | Flip vertical/horizontal; rotate; soften; sharpen; auto/ordinary level; deblock; 3D and gradual/temporal denoise; luma/chroma offset; WarpSharp; deband; frame doubler; Effects settings | `Ctrl+P`, `Ctrl+Z`, `Ctrl+B`, `Ctrl+R`, `Ctrl+L`, `Ctrl+H`, `Ctrl+N`, `Ctrl+M` respectively for the visible actions |
| Screen Rotation | Do nothing; rotate 90/180/270 degrees; automatically rotate based on aspect ratio | `Alt+K` |
| Video Capture | Thumbnail; consecutive images; image storage folder; copy/save source frame or screen frame; BMP/JPEG/PNG/WEBP; filename/time/subtitle/aspect options | Menu accelerator `K`; `Alt+N`, `Ctrl+G`, `Ctrl+C`, `Ctrl+E`, `Ctrl+Alt+C`, `Ctrl+Alt+E` |
| Video Recording | Record; start/stop; set/open storage folder; store recordings in media folders | `Alt+C` |
| AviSynth / VapourSynth | Enable processing; preset folder; settings; choose an installed preset or script | No shortcut shown |
| 360° Video Mode | Disable/always/auto; Auto select, Equirectangular, Dual Fisheye, Cubemap, Equi-Angular Cubemap; camera-angle layout; 180° handling | — |
| Color controls | Disable/last used; brightness, contrast, saturation and hue +/- 1% | `Q`; `W`/`E`; `R`/`T`; `Y`/`U`; `I`/`O` |
| Video Processing Settings | Opens Video Output Settings | — |

The screen-rotation chord `Alt+K` and the Video submenu's letter accelerators
are recorded as displayed; the screenshots do not define a separate
configurable shortcut dialog for these actions.

## Dialogs, options, and visible values

| PDF page(s) | Screen / contents | Visible choices or values |
|---|---|---|
| 2 | Video Renderer menu | Renderer list is above; renderer names are Windows-specific in the reference. |
| 3–21 | Pixel Shader menus, Pixel Shader Settings, Shader Stacker, and shader folder | Pre-/post-resize stacks have enable/reorder/test controls. Included shader examples: sharpen, denoise, deinterlace, levels, grayscale, flip, invert, letterbox, and chroma upsampling. Color settings show SDR monitor luminance `125 nits`, Auto tone mapping, and HDR10+ dynamic tone mapping. These are screenshot states, not defaults. |
| 22–26, 30–35 | 3D Video Mode menu and settings | Input examples are SBS, TAB and Original Image. The dialog offers Individual SBS and synthesized TAB/SBS at full or half resolution, disable/enable/auto mode, X/Y offsets (`0`), full resolution, swap left/right, 3D-to-2D, row/column interleave, anaglyph variants, shutter-glasses/NVIDIA modes, and filename-based detection. Screenshot states vary. |
| 27–29 | Fade/3D/Location (subtitle settings) | Optional fade in/out; stereo subtitle mode, width/height depth, scale-before/after-output, override depth, infer mode from filename, and custom prioritized subtitle folders. A folder picker is shown. Fade values `20%` and `10%` appear in one state. Detailed subtitle behavior remains in the Subtitles inventory. |
| 36 | Transform-filter submenu | Cycle usage (`Ctrl+X`), Always Use (Recommended), Disable with conditions, Disable. |
| 37–43 | Video Resize Settings | Resize condition: Never, smaller-than-target, larger-than-target, Always. Methods: Fast Bilinear (Recommended), Bilinear, Bicubic, Gauss, Lanczos, Spline. Aspect handling: none, add margins, crop, combine margins and crop. Interlaced mode: Disabled (Recommended), Auto, Enabled. The dialog also shows match-size `300 × 200`, multiplier `2×`, explicit size `640 × 480`, and auto vertical-size calculation. Values shown are not confirmed defaults. |
| 44–54 | Deinterlacing Settings | Auto/Enabled/Disabled; top/bottom/auto field order; swap fields Never, swap image fields, swap interlace flag, or both; software/hardware deinterlacing; software methods include blending, linear interpolation/blend, cubic, median, lowpass, motion-adaptive, BOB, edge-line average and field resize; hardware choices include Auto/force weave/force bob/disabled. The dialog displays Auto and recommended values in its captured state. |
| 55–59 | Extend/Crop and Bottom Margin | Extend or crop by common aspect ratios (4:3, 16:9, 16:10, 1.85:1, 2.35:1), custom pixel/aspect ratio, reset and position movement. Dialog fields show pixel `0 × 0`, ratio `4:3`, horizontal/vertical position `50%`, and No Margin. Bottom margin supports No Margin and 5–30% steps. |
| 60–62 | Video Effects and Effects dialog | Flip, rotate, soften, sharpen, level, deblock, denoise, luma/chroma offset, WarpSharp, deband, frame doubler. The settings dialog exposes separate effect toggles and sliders; shown values include soften radius `3`, luma/chroma `100/150`, sharpen `200/200`, deblock `256`, gradual denoise `40`, 3D denoise `400/300/600`, temporal noise `100/700/1500`, WarpSharp `16/64`, and deband `1.5/16`. The screenshot shows sharpen and multi-threading selected; these are not confirmed defaults. |
| 63 | Screen Rotation submenu | Do nothing; 90°, 180°, 270°; auto 0°/90° or 180°/270° based on aspect ratio. |
| 64–73 | Video Capture menu, Thumbnail Image Creator, and Consecutive Image Capturer | Capture source frame or current screen; copy/save/as; BMP/JPEG/PNG/WEBP; include date/time, elapsed time, messages/subtitles; preserve aspect ratio; delete last frame. Thumbnail settings show JPEG quality `100`, width `1024`, Auto aspect, columns/rows/margins, file/time info, font and PotPlayer icon options. Consecutive capture shows JPEG, Original or custom `640 × 480`, quality `100`, `10` frames, interval-by-ms/frame options, and storage/name fields. |
| 74–86 | Video Recording menu, recorder, file-format/codec/size/FPS/audio/channel choices, and storage picker | MKV (Recommended), split every `60` minutes or `500 MB`, MPEG-4 video at `2000 kbps`, original size/FPS, MP3 at `128 kbps`, original sample rate, buffering, and channel choices through 5.1 are shown. The menu exposes Record (`Alt+C`), start/stop, set/open folder, and store into play folders. This is a captured configuration, not an asserted default. |
| 87–90 | AviSynth menu and settings | Enable processing; open preset folder; settings; installed presets/scripts. The dialog describes progressive-only processing and YV12 output, and shows delay `1000 ms`, buffer `10`, reset-on-seek and fast-output options. |
| 91–94 | VapourSynth menu and settings | Enable processing; preset folder; settings; installed scripts. The dialog describes progressive-only processing/YV12 output and shows fast-output and delay `1000 ms`. |
| 95 | 360° Video Mode submenu | Disable, Always Enable, Auto Enable, format selection, 4×90° camera views, limit to 180°, treat 180° as 360°. |
| 97–104 | Video Processing Settings > Video Output Settings | Windows output controls include renderer, VMR surface, Direct3D device/presentation, buffers, resizer, surface format/10-bit, exclusive fullscreen, background, cursor/display restrictions, VMR mixing, vsync, color range, D3D11 Super Resolution/RTX Video HDR, hardware HDR, subtitle depth, and Overlay Mixer options. The screenshots display combinations of Auto/Recommended values. These Direct3D/VMR/EVR controls do not establish Linux defaults or a Linux API equivalent. |
| 1, 96, 105 | Main Video menu / return state | Page 1 shows the Video submenu and color shortcuts; p. 96 returns to the player/menu. Page 105 contains no additional legible settings. |

## Linux `.deb` interpretation

- The PDF's brightness, contrast, saturation and hue controls overlap the
  existing Video Control Panel. Keep that implementation and its zero-valued
  persisted settings; do not add a second set of sliders. GStreamer additionally
  exposes persisted gamma and Gaussian blur/sharpen presets; mpv has explicit
  HDR-to-SDR tone mapping and software filter presets for grayscale, invert,
  sharpen, denoise, deblock, deband, soften, and smoothed auto levels. The
  presets use built-in libavfilter filters and require the mpv backend; they do
  not provide PotPlayer's adjustable effect stack. GStreamer also has
  opt-in built-in GLSL grayscale/invert shaders and can load one user-selected
  `.glsl`/`.frag` fragment, but not a pre/post-resize shader stack. Automatic
  HDR detection is not implemented.
- The PDF's current-screen-frame capture and the desktop screen-capture
  workflow in `Tools.pdf` are different operations. Rein Player has desktop
  screenshot capture via the Linux desktop portal, configured screen regions,
  and PIP composition. Tools > Capture Video Frame now saves the latest
  decoded video frame through mpv's screenshot API or the GStreamer/VLC
  playback texture. Tools also provides a configurable frame sequence
  (1–30 images, default 5; 100–5000 ms interval, default 700 ms), a six-sample
  thumbnail contact sheet, a selectable PNG/JPEG/BMP/WebP output format
  (default PNG; JPEG quality 100; WebP uses the packaged FFmpeg), copying the
  current video frame to the Linux image clipboard, and Matroska recording.
  Clipboard support uses GTK/GDK and can paste into compatible desktop
  applications; it is separate from the desktop screenshot portal. mpv uses
  `stream-record`;
  GStreamer/VLC use FFmpeg to remux audio/video from the source at the current
  position. The latter does not include player filters or overlays and rejects
  device/disc inputs. Clipboard export, the PDF's full thumbnail
  layout/customization dialog and size-based recording splits remain absent.
  For GStreamer/VLC, Tools > FFmpeg recording video codec offers stream-copy
  (default), MPEG-4 Part 2 at 2000 kb/s, and H.264 via libx264 at CRF 23; audio
  remains copied. GStreamer/VLC can optionally split hourly to numbered MKV
  files; stream-copy splits on source keyframes, so a boundary may be later
  than 60 minutes. mpv's `stream-record` path is unchanged and does not expose
  these codec or split settings. The chosen FFmpeg build must provide the
  selected encoder; failures are reported rather than silently falling back.
- Video > Geometry provides a custom pixel crop dialog on mpv and GStreamer.
  Left/right/top/bottom each accept whole numbers from 0 to 4096, persist
  across launches, and default to 0; oversized combined crops are clamped to
  preserve at least a 2-pixel frame when the source dimensions permit it.
  The Bottom Margin submenu adds No Margin and 5–30% steps in 5% increments,
  defaulting to 0%; the selected percentage crops the bottom of the active
  image area on mpv and GStreamer and persists across launches. It composes
  with pixel crop margins and selected GStreamer stereo-eye extraction.
  `Ctrl+Alt+B` cycles through the available percentages; it does not open a
  separate dialog.
  Subtitle-only and Pan&Scan fallback toggles are not implemented, and VLC
  does not expose these geometry controls.
  PotPlayer's screenshot shows zero pixel offsets in its Extend/Crop dialog
  (pp. 55–59); it does not show a shortcut for the Rein Player dialog.
- Video > Texture Scaling Quality selects Flutter interpolation (Backend
  default, Nearest-neighbor, Low, Medium, High). Backend default preserves the
  existing mpv `FilterQuality.low` and native texture `FilterQuality.medium`.
  This changes presentation interpolation only, not decoded frame size, and
  does not affect direct GStreamer GL/Vulkan overlay output. It is a Linux UI
  alternative, not a match for the PDF's decoder resize algorithms or
  resize-condition rules (pp. 37–43).
- The selected playback backend is mpv, GStreamer, or VLC. Backend selection
  is not the same as PotPlayer's renderer selection. Linux does not have exact
  VMR/EVR/Direct3D equivalents: VapourSynth, GStreamer elements, or FFmpeg
  filtergraphs can provide processing; mpv GPU output or GStreamer sinks such
  as `glimagesink` and `vulkansink` provide possible presentation paths; and
  OpenGL/Vulkan are graphics APIs. The current native GStreamer backend uses
  `appsink` and a Flutter texture by default; the Video menu now offers
  `glimagesink` and `vulkansink` as native-overlay alternatives in the same
  player viewport. They require visual validation with overlays and controls
  on X11 and Wayland.
- GStreamer currently supports rotation/flip, aspect crop, deinterlacing,
  user-configurable left/right/top/bottom pixel crop margins (0–4096, default
  zero; shared geometry dialog with mpv), gamma, Gaussian blur/sharpen, opt-in
  GLSL grayscale/invert plus one custom fragment shader, and explicit
  SBS/TAB single-eye extraction to a 2D view. mpv uses FFmpeg/libavfilter for
  rotation/flip, aspect crop, BWDIF deinterlacing, software effects, and stereo
  output. The mpv path uses FFmpeg's
  `stereo3d` filter for mono, SBS, TAB, red/cyan anaglyph and row-interleaved
  output from manually selected SBS/TAB input. Its `v360` filter supports
  projection, yaw/pitch and pointer-drag mouse-look. Opt-in aspect-ratio
  heuristics guess equirectangular, cubemap 3×2 and cubemap 6×1 from high
  resolution media; dual-fisheye and equi-angular formats remain manual.
  SBS/TAB extraction to one eye is not stereoscopic output.
- mpv/libavfilter additionally provides opt-in CPU HDR-to-SDR tone mapping and
  grayscale, invert, sharpen, denoise, deblock, deband, soften, and auto-levels
  presets. They are processing
  alternatives, not GLSL shader files/stacks or GPU output controls.
- Windows Direct3D/VMR/EVR devices, NVIDIA 3D Vision, Windows exclusive-output
  modes, and Windows-specific renderer/filter plugins have no exact Linux
  parity. Do not copy their UI or claim exact parity.
- VapourSynth supports Linux, while AviSynth-specific Windows integration is
  not a Linux requirement. The mpv backend can load `.vpy` scripts through its
  optional `vapoursynth` filter; scripts must be compatible with mpv's
  streaming frame window. This has not been runtime-tested here. The configured
  Ubuntu 24.04 apt indexes currently have no `vapoursynth` package candidate,
  so do not make it a mandatory `.deb` dependency; use an optional
  user-installed runtime. GStreamer and VLC do not use this script bridge.
- No apt dependency was added for gamma, Gaussian blur/sharpen, or SBS/TAB eye
  extraction: `gstreamer1.0-plugins-bad` already supplies `gaussianblur`, and
  `gstreamer1.0-plugins-good` supplies `videocrop`; both are already declared
  in the `.deb` control file.
- 360° projection also adds no apt dependency: the existing `libmpv2` runtime
  links to libavfilter, and the existing `ffmpeg` package is already part of
  the `.deb` dependencies. Availability of the `v360` filter depends on the
  installed libavfilter build.
- The mpv software-effect and tone-mapping controls use that same existing
  libavfilter runtime; no apt package was added for them.
- JPEG/BMP capture uses the already-included Dart `image` package; WebP capture
  uses the `.deb`'s existing `ffmpeg` package. No new apt dependency is needed.
- GLSL presets and one user-selected fragment use the already-declared
  `gstreamer1.0-gl` runtime package and require a functioning OpenGL context.
  Custom pre/post-resize stacks remain unsupported; the default pipeline is
  unchanged when set to Off.
- No new application dependency is proposed in this analysis. The current
  `.deb` already declares `ffmpeg`, `libmpv2`, GStreamer runtime/plugins and
  VLC; native build headers are declared separately in the Linux CI/CMake
  setup. Reuse these only after verifying the selected backend's actual
  capability. If an accepted stage requires another runtime, document its
  exact Debian/Ubuntu apt package and ABI before changing package metadata.
