# PotPlayer feature gap — Debian/Ubuntu `.deb`

## Scope and evidence

This comparison is limited to the Linux `.deb` product. Windows-only,
macOS, Snap, Flatpak, Arch/AUR, and portable packaging are excluded. The PDF
set is in `PotPlayer/` (18 PDFs); the checked-in spelling is case-sensitive.
[`PotPlayer/Main.pdf`](../PotPlayer/Main.pdf) contains 81 screenshot pages,
[`PotPlayer/Video.pdf`](../PotPlayer/Video.pdf) contains 105, and `Tools.pdf`
contains 15. The supplied PDFs are screenshot-based and have no searchable
text layer. See [`inventory/Main.md`](inventory/Main.md),
[`inventory/Video.md`](inventory/Video.md), and
[`inventory/Tools.md`](inventory/Tools.md) for those inventories.

Status means code-level support, not that a screenshot/menu entry exists:

- **Ada**: implemented in the tracked Linux-capable application code.
- **Sebagian**: part of the feature exists; the PotPlayer behavior set is not
  complete or relevant paths are not wired.
- **Belum**: no corresponding implementation found.
- **Tidak bisa di Linux**: exact Windows-specific behavior/API has no Linux
  counterpart; a functional alternative may still be possible.

Evidence below comes from Dart sources, `pubspec.yaml`, the Debian package
control file and `dist/build.sh`—not README claims. The baseline source files
required by current Linux playback, tools, and playlist integrations have
since been restored and wired into the Flutter application. The Navigate
group and the English (US)/Indonesian language restriction are implemented.

## Architecture and build flow verified from source

- The UI is Flutter/Dart organized by feature under `lib/features/`; the
  assembled menu is in
  [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart).
- Keyboard handling is in
  [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart),
  with remappable bindings persisted through the keyboard-preferences
  controller and settings model.
- Playback uses the `media_kit`/mpv player through
  [`video_player.dart`](../lib/core/video_player.dart). Linux also has a native
  Flutter MethodChannel backend in
  [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc)
  for GStreamer and VLC, selected through the playback backend controller.
- The Debian package's runtime dependencies are declared in
  [`dist/deb/DEBIAN/control`](../dist/deb/DEBIAN/control). The actual package
  staging/build steps are in [`dist/build.sh`](../dist/build.sh); Linux CI
  runs `flutter build linux --release` before `./dist/build.sh deb`
  ([`ci-fast.yaml`](../.github/workflows/ci-fast.yaml)).
- Package creation removes `build/deb_package`, strips release-bundle
  libraries, and edits the source control file's version in place. Stage 2
  checks those paths and the current version before running it.

## Feature comparison

| Fitur | PDF dan halaman | Status (Linux) | Bukti di kode | Cara implementasi (proposal) | Kesulitan | Prioritas |
|---|---|---|---|---|---|---|
| Main menu, playback/window basics | `Main.pdf` p. 1–2; `Playback.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian | [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart): open, playback, subtitles, audio, window size, preferences, playlist, bookmarks and A-B loop. [`window_actions_controller.dart`](../lib/features/player_frame/controller/window_actions_controller.dart): minimize/maximize/fullscreen. | Preserve existing menu/actions; add only missing items when their feature group is approved. | Rendah | P1 |
| Keyboard shortcut configuration | `Main.pdf` p. 2; `Preferences.pdf` p. 1 | Ada | [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) persists remappable bindings and shortcut enablement; [`keyboard_bindings_modal.dart`](../lib/features/settings/views/keyboard_bindings_modal.dart) provides the UI. Current shortcuts are not identical to PotPlayer's. | Keep current bindings and remapping; add only individual missing actions in the feature group that owns them. | Rendah | P2 |
| Navigate: File/Album/URL/Menu Navigator; chapters, bookmarks, seek navigation | `Main.pdf` p. 2; `Navigate.pdf` p. 1; `Playback.pdf` p. 1 | Sebagian | [`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart) implements File, Album, URL, and Menu Navigator sections; F3 opens it from [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart). Playback menu offers next/previous chapter through mpv chapter commands, GStreamer TOC boundaries, and LibVLC chapter APIs. Chapter-list browsing and title matching are not implemented. | Preserve current navigation; use native chapter metadata where each backend exposes it and report media without chapter data. | Sedang | P1 |
| Open sources and external media | `Main.pdf` p. 2; `Open.pdf` pp. 1–16 | Sebagian | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart), [`linux_disc_image.dart`](../lib/utils/helpers/linux_disc_image.dart), [`remote_backend.dart`](../lib/core/remote_backend.dart), [`iptv_service.dart`](../lib/utils/helpers/iptv_service.dart), [`linux_dvb.dart`](../lib/utils/helpers/linux_dvb.dart), and [`linux_video_devices.dart`](../lib/utils/helpers/linux_video_devices.dart) implement V4L2, DVB, disc structures, direct VLC DVD/Blu-ray ISO playback and read-only UDisks mounting for other supported backends, FTP/FTPS/WebDAV/HTTP, S3-compatible and rclone remote browsing, plus IPTV M3U/Xtream/XMLTV. | Preserve device/kernel ownership and backend-specific constraints. Remaining gaps: URL Process subtitles, guaranteed MPLS title selection, GStreamer Blu-ray input, Xtream VOD/catch-up/provider EPG, and physical-device/service verification. Windows BDA/drive-letter features have no direct Linux equivalent. | Sedang–tinggi | P1 |
| Album and favorites | `Main.pdf` p. 2; [`Album or Favorite.pdf`](inventory/Album-or-Favorite.md) pp. 1–7 | Sebagian | [`album_controller.dart`](../lib/features/playlist/controller/album_controller.dart) persists albums and handles favorite selection/removal; [`edit_favorites_modal.dart`](../lib/features/playlist/views/edit_favorites_modal.dart) stages add file/folder/URL, delete, rename, reorder, add-to-playlist, play, OK and Cancel. [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart) handles remappable Alt+Insert and Ctrl+Insert actions. | Preserve album storage and existing selection; native Linux file/folder pickers replace Windows picker chrome. PotPlayer's **This PC** view has no exact Linux equivalent and remains represented by the existing local album/file navigation. | Sedang | P2 |
| Playback transport, speed, and seeking | `Playback.pdf` pp. 1, 7–11 | Sebagian | [`controls_controller.dart`](../lib/features/playback/controller/controls_controller.dart) and keyboard bindings provide play/pause, seek and previous/next. [`playback_speed_controller.dart`](../lib/features/playback/controller/playback_speed_controller.dart) steps through 0.25x–2.0x via backend rate APIs. Seek intervals are configurable; frame/keyframe, subtitle and scene jumps are not implemented as a unified PotPlayer set. | Keep current transport/speed/seek behavior. Add only confirmed Linux-backend navigation and speed options; do not claim Windows audio time-stretch modes where the backend has no equivalent. | Sedang | P1 |
| Playback repeat and shuffle modes | `Playback.pdf` pp. 1, 60–62, 66–73 | Sebagian | [`video_and_controls_controller.dart`](../lib/features/playback/controller/video_and_controls_controller.dart) applies repeat-current/repeat-playlist and opt-in random-next at completion; [`playback_repeat_policy.dart`](../lib/features/playback/controller/playback_repeat_policy.dart) and [`playback_shuffle_queue.dart`](../lib/features/playback/controller/playback_shuffle_queue.dart) implement the index policies. The existing playlist shuffle action remains separate and unchanged. | Preserve existing end behavior when repeat is disabled; extend only where backend-neutral item-completion behavior is reliable. PotPlayer-specific repeat variants beyond these modes remain unsupported. | Sedang | P1 |
| Intro/outro and chapter skipping | `Playback.pdf` pp. 12–15 | Sebagian | [`video_and_controls_controller.dart`](../lib/features/playback/controller/video_and_controls_controller.dart) applies configured time-based intro seeking unless a saved position is restored, and advances at the configured outro threshold. Playback menu's previous/next chapter actions use each backend's chapter API; GStreamer uses reported TOC chapter boundaries. Automatic chapter-title matching and chapter list display are not implemented. | Keep time-based skips backend-neutral and bounded to 0–3600 seconds; chapter navigation is best-effort and reports unavailable when media/backend metadata is absent. | Sedang–tinggi | P2 |
| Seamless playback and preload | `Playback.pdf` pp. 63–65 | Sebagian | Playback Settings enables a GStreamer `playbin` `about-to-finish` callback that sets the next `uri` on the existing pipeline; app playlist state follows the native stream-start event. mpv and VLC retain normal completion/open fallback; unsupported GStreamer sources also fall back when no transition event occurs. | Keep the setting opt-in and backend-specific; do not promise gapless output across codecs, containers, network/live sources, or other backends. Do not switch the selected backend implicitly. | Tinggi | P2 |
| Playback settings and Windows-only actions | `Playback.pdf` pp. 1, 66–73 | Sebagian | [`playback_settings_modal.dart`](../lib/features/settings/views/playback_settings_modal.dart) and [`settings.dart`](../lib/features/settings/models/settings.dart) expose persisted repeat, shuffle, intro/outro seconds, GStreamer seamless playback, and hide-cursor preferences. Cursor hiding uses Flutter's Linux mouse cursor API while playing. Screen-saver inhibition, Windows Recycle Bin, Registry/INI and process-priority actions are not implemented. | Preserve Linux-native settings and defaults; do not claim screen-saver inhibition or Windows-only actions. | Sedang–tinggi | P2 |
| Bookmark/A-B and Playlist/Album content in Playback PDF | `Playback.pdf` pp. 2–6, 16–59 | Sebagian | Existing bookmarks and A-B loop segments are implemented; pages 16–56 overlap Album/Playlist inventories. See [`Playback.md`](inventory/Playback.md), [`Album or Favorite.md`](inventory/Album-or-Favorite.md), and the Playlist gap row below. | Do not duplicate these implementations. Verify only additional bookmark/A-B timing settings in their owning feature group; handle Playlist/Album actions in their separately approved stages. | Sedang | P2 |
| Playlist sorting and controls | `Main.pdf` p. 30–81; `Playlist.pdf` p. 1 | Sebagian | Playlist and album controllers and playlist UI exist; menu exposes playlist type, load behavior, shuffle and control panel. | Implement missing sort modes and playlist operations using existing playlist state/UI. | Sedang | P2 |
| Subtitle loading, visibility, and basic styling | `Main.pdf` pp. 3–14; [`Subtitles.pdf`](inventory/Subtitles.md) pp. 1–24, 84–96; `Open.pdf` p. 1; `Tools.pdf` p. 6 | Sebagian | [`subtitle_controller.dart`](../lib/features/playback/controller/subtitle_controller.dart) loads/reloads SRT/VTT/ASS/SSA, combines SRT/WebVTT on mpv, and toggles/disables subtitles. [`subtitle_settings_modal.dart`](../lib/features/settings/views/subtitle_settings_modal.dart) and [`subtitle_styling_controller.dart`](../lib/features/settings/controller/subtitle_styling_controller.dart) persist basic font, position, alignment, color, and outline controls. | Preserve current mpv behavior and style defaults. Add only Linux/backend-supported controls; do not imply GDI, DirectWrite, TV-OUT, VMR, or EVR parity. | Sedang | P1 |
| Subtitle tracks, priority, sync, encoding, and auto-load | `Subtitles.pdf` pp. 1, 25–32, 84–96, 97–123; `Playback.pdf` pp. 57–59; `Tools.pdf` p. 6 | Sebagian | [`subtitle_controller.dart`](../lib/features/playback/controller/subtitle_controller.dart) selects tracks and adjusts/resets mpv `sub-delay`; Linux native GStreamer uses playbin `current-text`/`subtitle-offset`, and VLC uses libVLC `spu`/`spu_delay` through [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc). [`subtitle_settings_modal.dart`](../lib/features/settings/views/subtitle_settings_modal.dart) applies `sub-auto`/`slang` before media opens on mpv only. Encoding, extra search folders, and file-change auto-reload are absent. | Preserve backend-specific APIs and defaults. Add Linux backend parity for external subtitle loading, then handle encoding, extra search folders, auto-reload, and cue-level sync without affecting existing mpv behavior. | Sedang–tinggi | P1 |
| Subtitle cue editor and save | `Subtitles.pdf` pp. 7–9, 97–123; `Tools.pdf` p. 6 | Sebagian | [`subtitle_editor_dialog.dart`](../lib/features/settings/views/subtitle_editor_dialog.dart) opens, edits, adds/deletes, and saves SRT, WebVTT, ASS, and SSA cues. [`subtitle_document.dart`](../lib/utils/helpers/subtitle_document.dart) preserves cue IDs, timing syntax, ASS/SSA event fields, and non-cue metadata. This is a file editor, not the PDF's playback-synchronized browser; cue sync, preview/playback navigation, and translated subtitle saving are absent. | Keep editing independent of playback/backend. Add synchronization and playback-linked browsing only as a separate feature; retain lossless format-specific serialization. | Sedang | P2 |
| OpenSubtitles search, account, and download | `Subtitles.pdf` pp. 33–45; `Tools.pdf` pp. 6–8 | Sebagian | [`open_subtitles_api.dart`](../lib/utils/helpers/open_subtitles_api.dart) searches by title/language and authenticates file downloads using the user's own API key and account. [`open_subtitles_dialog.dart`](../lib/features/settings/views/open_subtitles_dialog.dart) provides search, save, mpv load, and external-browser shortcuts for Napisy24, Podnapisi, SubDL, Titlovi, and a clearly marked possible YSUB/YIFY match. [`subtitle_credentials_store.dart`](../lib/core/subtitle_credentials_store.dart) stores OpenSubtitles credentials in the Linux keyring. Other sites are manual browser destinations only: app-side search, download, upload, and provider integration are absent. Podnapisi DNS, SubDL/Titlovi HTTP 403, and the YSUB mapping could not be confirmed by the current availability check. | Keep all credentials user-provided and in the keyring. Add hash matching/upload only as distinct features; preserve backend limits (only mpv can load the saved external file). Do not scrape third-party sites or represent manual links as integrated providers. | Sedang | P2 |
| Online subtitle translation | `Subtitles.pdf` pp. 46–59; `Tools.pdf` p. 6 | Sebagian | [`subtitle_translation_api.dart`](../lib/utils/helpers/subtitle_translation_api.dart) supports Microsoft Translator, DeepL, Google Translate, LibreTranslate, LM Studio OpenAI-compatible endpoints, Yandex Cloud Translate, and manual LibreTranslate-compatible endpoints. [`subtitle_translation_dialog.dart`](../lib/features/settings/views/subtitle_translation_dialog.dart) translates SRT/VTT cues to a separately saved file; timing and metadata are retained. Manual browser shortcuts are available for Bing, DeepL, Google, LibreTranslate, LM Studio, Papago, and Yandex; these do not send file contents from Rein Player. Papago's website is a manual fallback; its Translation API was discontinued in 2024. | Keep translation opt-in and file-based; never upload subtitle text without the user's provider choice. SRT/VTT only; retain cue timing and document structure. | Sedang | P2 |
| Audio-to-subtitle transcription, including real-time | `Subtitles.pdf` pp. 60–83 | Sebagian | [`subtitle_transcription_service.dart`](../lib/utils/helpers/subtitle_transcription_service.dart) extracts local file audio with ffmpeg, invokes a user-configured whisper.cpp/custom CLI without a shell, or sends audio to OpenAI Whisper after explicit consent. [`subtitle_transcription_dialog.dart`](../lib/features/settings/views/subtitle_transcription_dialog.dart) now provides model/language dropdowns, CPU/BLAS/Vulkan/CUDA build choices, and batch/live controls. [`live_subtitle_transcription_controller.dart`](../lib/features/playback/controller/live_subtitle_transcription_controller.dart) re-decodes 5-second chunks from the local media file, offsets SRT cue times, and synchronizes them to playback position; [`live_subtitle_overlay.dart`](../lib/features/playback/views/live_subtitle_overlay.dart) displays cues across mpv/GStreamer/VLC. This is not desktop loopback or backend PCM capture; only the first audio stream is processed, and the selected executable/model must be supplied by the user. | Keep CPU/BLAS/Vulkan/CUDA selections explicit about requiring a matching user-provided whisper.cpp build. Continue local-file chunk decoding and overlay, while retaining backend-neutral timing and visible lag/error states. Remaining PDF gaps: active audio-stream selection, VAD/voice-emphasis, automatic mode/conditions, and engine/model downloads. Keep remote upload opt-in and size-bounded. | Sedang | P2 |
| Windows subtitle output/rendering APIs | `Subtitles.pdf` pp. 1, 11, 84–91 | Tidak bisa di Linux (exact Windows APIs) | The Linux player uses Flutter UI/text and mpv/GStreamer/VLC video pipelines, not TV-OUT, VMR/EVR, GDI, or DirectWrite. Display connectors and modes are managed by the desktop environment/compositor. | Preserve those Linux-native paths and describe them as functional alternatives, not API parity. Investigate hardware decoding separately; current mpv setup forces `hwdec=no`. | Tinggi | P3 |
| Audio tracks and external audio | `Main.pdf` p. 2, 22–29; `Audio.pdf` p. 1 | Sebagian | [`audio_track_controller.dart`](../lib/features/playback/controller/audio_track_controller.dart) selects tracks and loads external audio on mpv; `media_kit` is already a dependency. | Add the missing supported audio controls through existing backend APIs; gate backend-specific capabilities clearly. | Sedang | P2 |
| Audio equalizer, presets, output/channel and effects | `Main.pdf` p. 22–29; `Audio.pdf` p. 1 | Belum | No equalizer/effects controller or working UI exists in tracked `lib/`; current audio code only covers track selection/loading. | First confirm mpv/libmpv filter and channel capabilities on target Debian packages; implement supported controls without promising Windows device/driver options. | Tinggi | P2 |
| Video menu and color controls | `Main.pdf` pp. 10–14, 22–29; `Video.pdf` pp. 1, 96 | Ada (P1 scope) | [`menu_items.dart`](../lib/features/settings/views/menu/menu_items.dart) now exposes Video > Color Adjustments and the existing Control Panel. [`video_processing_controller.dart`](../lib/features/playback/controller/video_processing_controller.dart) reuses the existing persisted brightness/contrast/saturation/hue values, supports ±1 steps and restores the last values after disabling controls. [`keyboard_shortcut_controller.dart`](../lib/features/player_frame/controller/keyboard_shortcut_controller.dart) and [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) add remappable Q/W/E/R/T/Y/U/I/O actions while retaining modified shortcuts. | Completed P1 with default-enabled controls and no duplicate adjustment storage. Remaining video features are tracked in the following rows/phases. | Rendah–sedang | P1 |
| Pixel shaders and color/HDR processing | `Video.pdf` pp. 3–21; `Main.pdf` pp. 22–29 | Sebagian | GStreamer runs built-in GLSL grayscale/invert fragment shaders through `glshader` and can load one user `.glsl`/`.frag` fragment (max 256 KiB) with the existing GL runtime. Custom pre/post-resize stacks, shader ordering, and reload-list behavior are absent. GStreamer also persists gamma and blur/sharpen; mpv/libavfilter adds grayscale, invert, sharpen, denoise, and opt-in HDR-to-SDR. ICC/YCgCo and automatic HDR detection are absent. | Keep shader/render APIs distinct from CPU filters. GLSL requires a working GL context and compatible fragment source. Test shader compilation on X11/Wayland before declaring it production-ready; don't claim Direct3D/ICC parity. Existing `gstreamer1.0-gl` supplies the runtime. | Tinggi | P3 |
| 3D/stereoscopic and 360° video | `Video.pdf` pp. 22–35, 95 | Sebagian | GStreamer offers SBS/TAB single-eye extraction to 2D. mpv uses FFmpeg `stereo3d` for 2D selected-eye, full SBS/TAB, red/cyan anaglyph and row-interleaved output, with explicit SBS/TAB input layout. mpv `v360` supports flat projection, yaw/pitch and pointer-drag. Optional 360 auto-detection uses conservative high-resolution aspect-ratio heuristics for equirectangular, 3×2 cubemap and 6×1 cubemap; dual-fisheye/EAC remain ambiguous and are manual. No shutter-glasses/MVC/3D Vision path or stereo subtitle depth. | Preserve explicit layout selection; heuristic detection can misclassify panoramic media, so keep it opt-in and test representative resolutions. Validate stereo output on actual displays/glasses; CLI graph smoke tests are not visual proof. | Tinggi | P3 |
| Resize, crop/extend, margins, rotation and deinterlacing | `Video.pdf` pp. 36–63; `Aspect Ratio.pdf` p. 1; `Frame Size.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian | Video > Geometry is available on mpv and GStreamer. mpv uses FFmpeg/libavfilter for rotation/flip, aspect crop presets (original, 4:3, 16:9, 21:9, square), arbitrary left/right/top/bottom pixel margins (0–4096 each), a bottom-margin crop from 0% to 30% in 5% steps, and BWDIF deinterlacing. GStreamer uses `videoflip`, `aspectratiocrop`, `videocrop`, and its `deinterlace` element; pixel and percentage bottom margins are persisted and clamped so the crop cannot remove the whole frame. The percentage is calculated from active video dimensions, including selected stereo-eye area. Subtitle-only and Pan&Scan fallback modes are not implemented. Video > Texture Scaling Quality controls Flutter's output interpolation (backend default, nearest, low, medium, high) for mpv and native texture presentation. It does not choose a decoder-side target resolution or GStreamer resizer. SBS/TAB eye cropping remains GStreamer-specific; output-size rules and VLC-specific parity remain gaps. Window sizing stays separate. | Keep video cropping independent of window sizing. Describe Flutter interpolation separately from decoder-side resampling; add target-size and resize-condition controls only with backend capability checks. | Sedang–tinggi | P2 |
| Video effects and deinterlacing filters | `Video.pdf` pp. 44–54, 60–62; `Filters.pdf` p. 1 | Sebagian | GStreamer supports deinterlacing, gamma, and Gaussian blur/sharpen. mpv/libavfilter offers BWDIF, grayscale, invert, sharpen, denoise, deblock, deband, soften, and temporally smoothed auto-level presets plus optional HDR-to-SDR tone mapping. The effects are single-select presets, not PotPlayer's adjustable effect stack; they require mpv and GStreamer/VLC remain unchanged. WarpSharp and frame doubler are not implemented; FFmpeg's `minterpolate` needs an explicit target rate and cannot safely infer 2x source FPS from its `fps` option. VapourSynth script loading is tracked separately below. | Keep CPU filtering independent of presentation/rendering APIs. Only add filters validated against the installed runtime and show backend requirements; do not imply exact parity with PotPlayer's adjustable effect stack. | Sedang–tinggi | P2 |
| Source-frame capture and thumbnail generation | `Video.pdf` pp. 64–73; `Tools.pdf` pp. 1–15; `Open.pdf` p. 1 | Sebagian | Tools offers single-frame save and copy-to-clipboard, a playback frame sequence with configurable count (1–30, default 5) and interval (100–5000 ms, default 700), selectable PNG/JPEG/BMP/WebP image output (default PNG; JPEG quality 100; WebP encoded with the already-required FFmpeg), and a six-frame thumbnail contact sheet sampled across duration. It captures from active playback; mpv uses `Player.screenshot`, GStreamer/VLC use native decoded frames; Linux clipboard export uses GTK/GDK image clipboard support. Desktop portal screenshots remain separate. The PDF's by-frame interval mode, filename templates, customizable thumbnail layout and visual/backend verification remain outstanding. | Keep source-frame capture separate from desktop capture. Test each format and sequence timing on all playback backends, and confirm clipboard interoperability, subtitles/overlays and codec behavior before claiming full parity. | Sedang | P1 |
| Video recording | `Video.pdf` pp. 74–86 | Sebagian (mpv stream + GStreamer/VLC source record) | mpv keeps its existing `stream-record` Matroska path. GStreamer/VLC use FFmpeg for regular files/URLs and can choose source stream-copy (default), MPEG-4 Part 2 at 2000 kb/s, or H.264 via libx264 at CRF 23; audio is copied. Their optional hourly split uses numbered Matroska segments; stream-copy segment boundaries wait for source keyframes, while re-encoded streams request hourly keyframes. Device/disc inputs are rejected. This records the source, not playback filters, subtitles, or overlays; network sources start where the server stream allows. Size-based splitting and separate audio recording remain absent; mpv codec/split choices are not exposed because `stream-record` does not transcode or segment through this UI. FFmpeg advertises HLS `hls_segment_size`, but synthetic stream-copy/transcode probes with a 30 kB target produced segments of 160–822 kB, so it is not a reliable cap for the current supported codecs/output. | Keep source recording distinct from rendered capture; do not silently fall back when an encoder is unavailable. Do not market HLS's current size option as a hard per-file cap without validating codecs and segment boundaries. | Sedang–tinggi | P2 |
| AviSynth/VapourSynth script integration | `Video.pdf` pp. 87–94 | Sebagian (mpv) | Video > Video Processing (mpv) can load a user-selected `.vpy` script through mpv's optional `vapoursynth` filter. Script paths are persisted; the UI warns that the script executes Python with the user's permissions, and filter/runtime failures are reported. This uses mpv's streaming bridge, not full VapourSynth random-frame access; GStreamer/VLC do not use it. | Keep script selection opt-in and mpv-only. Scripts must consume mpv's `video_in` and pass through duration frame properties. Report missing mpv build support/runtime. Scripts needing arbitrary frame access should use `vspipe` outside this player path; do not add an unavailable runtime as a mandatory `.deb` dependency. | Tinggi | P3 |
| Windows renderer/output settings | `Video.pdf` pp. 2, 97–104 | GStreamer Linux sinks implemented; Windows API parity tidak bisa di Linux | Video > GStreamer video output exposes the default Flutter texture, `glimagesink`, and `vulkansink`. The native plugin attaches the selected GstVideoOverlay to the Flutter view and updates its render rectangle from Flutter layout. `gstreamer1.0-gl` supplies GL sink support; existing `gstreamer1.0-plugins-bad` supplies the Vulkan sink. VMR/EVR, Direct3D and Windows exclusive-output APIs do not map directly. | Keep filtering, rendering API and presentation sink separate. Retain the current Flutter texture as default; report missing plugins, unsupported display handles, and GPU/driver initialization failures explicitly. Visually validate overlays and controls on X11 and Wayland before treating both direct sinks as production-ready. | Tinggi | P3 |
| Resolution and high-resolution playback | `Main.pdf` pp. 10–14, 22–29 | Sebagian | No explicit application resolution cap is present. [`video_player.dart`](../lib/core/video_player.dart) currently sets mpv `hwdec=no`; native GStreamer/VLC frames are copied through [`rein_player_backend_plugin.cc`](../linux/rein_player_backend_plugin.cc). | Accept supported media resolutions without promising that every codec or machine can decode them in real time. Hardware decoding and 8K need per-backend testing. | Tinggi | P1 |
| Aspect ratio, frame size and window sizing | `Main.pdf` p. 2; `Video.pdf` pp. 37–43, 55–59; `Aspect Ratio.pdf` p. 1; `Frame Size.pdf` p. 1; `Window Size.pdf` p. 1 | Sebagian | Window minimize/maximize/fullscreen exists. Video > Geometry provides fixed aspect cropping, custom pixel crop margins, and rotation controls on mpv/GStreamer. Texture Scaling Quality selects Flutter interpolation for displayed textures; arbitrary frame-size presets, conditional resize rules, and decoder-side resizer quality controls remain absent. | Keep display interpolation distinct from output-size and decoder scaling; add sizing rules only where a backend exposes reliable target dimensions. | Sedang | P2 |
| Filters and decoder selection | `Main.pdf` p. 2; `Filters.pdf` p. 1; `Video.pdf` pp. 2–21, 36, 44–54, 60–62 | Sebagian | `VideoPlayer` has a `setProperty` wrapper, and fixed filter presets exist for mpv/GStreamer, but there is no generic filter/decoder enumeration UI. Startup currently forces `hwdec=no`. See the Video rows above for geometry, effects, custom shader, and VapourSynth limitations. | Expose only properties supported by the selected backend; provide safe defaults and make unsupported filters explicit. Exact DirectShow/Windows filter components are **tidak bisa di Linux**. | Tinggi | P2 |
| Skins, UI behavior and miscellaneous playback options | `Main.pdf` p. 2; `Skins.pdf` p. 1; `Misc.pdf` p. 1 | Sebagian | Flutter theme and custom menu exist, but no PotPlayer skin import/selector or broad misc-options dialog was found. | Map portable visual/player preferences to Flutter settings; do not reproduce Windows skin binaries or OS-specific hooks. | Sedang–tinggi | P3 |
| Tools: Browser window and navigator tabs | `Main.pdf` p. 2; `Tools.pdf` pp. 1–12; `Navigate.pdf` p. 1 | Sebagian | [`tools_controller.dart`](../lib/features/tools/controller/tools_controller.dart) opens HTTP(S) pages in an application-owned GTK/WebKitGTK browser window on Linux; the native window supports tabs, address entry, back/forward, and reload. F9 remains remappable. [`navigator_dialog.dart`](../lib/features/player_frame/views/navigator_dialog.dart) provides File/Album/URL/Menu navigation. The PDF's PotPlayer menu/subtitle integration, online-subtitle database, and Scenes tabs are not implemented. | Keep browser and player as separate native windows owned by Rein Player; restrict browser navigation to HTTP(S). Online subtitle and scene sources need a separately approved provider/source scope. | Sedang–tinggi | P2 |
| Tools: screen capture and PIP options | `Main.pdf` p. 2; `Tools.pdf` pp. 1–2, 12–15 | Sebagian | [`tools_controller.dart`](../lib/features/tools/controller/tools_controller.dart) keeps portal-based full-screen/rectangular PNG capture and adds screenshot-preview region selection, persisted area coordinates, and two-region PIP PNG composition. [`screen_capture_settings_modal.dart`](../lib/features/settings/views/screen_capture_settings_modal.dart) persists area/PIP settings; Ctrl+Alt+F1/F2 select regions, Ctrl+Alt+F3/F4 choose the PIP primary region, and **Capture PIP Screenshot** creates the composition. This is a preview selection mask, not a persistent desktop overlay; a global overlay is not portable across Wayland compositors. Cursor inclusion, broadcaster split, capture H/W mode, branded smooth filters, and other Windows-specific capture controls remain out of scope. | Preserve the desktop screenshot portal. Describe the selection mask and exported PIP screenshot as Linux behavior; do not claim parity with persistent Windows capture-window overlays or Windows-only capture options. | Sedang–tinggi | P1 |
| Control Panel | `Main.pdf` p. 2, pp. 22–29; `Tools.pdf` p. 1 | Sebagian | [`control_panel_modal.dart`](../lib/features/settings/views/control_panel_modal.dart) exposes only brightness, contrast, saturation, and hue. Main.pdf shows Audio, Video, Subtitle, and Playback tabs. F7 is not wired in the current keyboard handler. | Extend the existing panel one tab at a time using current controllers/settings; add only backend-supported controls and retain existing video sliders. | Tinggi | P1 |
| Preferences, shortcuts and dialogs | `Main.pdf` p. 2; `Preferences.pdf` p. 1 | Sebagian | [`keyboard_preferences_controller.dart`](../lib/features/settings/controller/keyboard_preferences_controller.dart) persists configurable bindings; settings cover language, click action, seek, backend and playlist behavior. English (US) and Indonesian are the only supported app languages. The broad PotPlayer preferences dialog is not present. | Add preference pages incrementally, reusing current settings/storage; preserve existing keyboard preferences and the two-language allowlist. | Tinggi | P2 |
| Playback/system information | `Main.pdf` p. 2; `System Info.pdf` (55 pages) | Sebagian | [`playback_system_info_dialog.dart`](../lib/features/settings/views/playback_system_info_dialog.dart) is wired to the menu; it reports available Linux playback/system metadata. | Compare displayed fields with the PDF and add only available Linux-relevant diagnostics, excluding Windows-only drivers/APIs. | Sedang | P3 |
| PotPlayer-specific Windows decoders and graphics APIs | `Video.pdf`, `Filters.pdf`, `System Info.pdf` (family screenshots; verify the exact page in the relevant PDF before implementation) | Tidak bisa di Linux (exact Windows APIs) | The Linux target is Flutter desktop with mpv/GStreamer/VLC package dependencies, not DirectShow/Direct3D. | Where feasible, offer an mpv/libav equivalent; do not add a Windows-only dependency or represent it as identical functionality. | Tinggi | P3 |

## Debian package and dependencies

The `.deb` build is implemented by `dist/build.sh deb`: it expects a completed
Flutter Linux release bundle under `build/linux/x64/release/bundle`, stages it,
normalizes staged directory/file permissions for Debian, and invokes
`dpkg-deb --build`. CI's Linux job runs `flutter build linux --release` before
that script.

`dist/deb/DEBIAN/control` currently declares these apt runtime packages:
`libgtk-3-0`, `libmpv2`, `libgstreamer1.0-0`,
`libgstreamer-plugins-base1.0-0`, `gstreamer1.0-plugins-base`,
`gstreamer1.0-plugins-good`, `gstreamer1.0-plugins-bad`,
`gstreamer1.0-gl`, `gstreamer1.0-plugins-ugly`, `gstreamer1.0-libav`, `libvlc5`, `vlc`,
`xdg-user-dirs`, `xdg-desktop-portal`, `xdg-desktop-portal-gtk`, `curl`,
`libsecret-tools`, `libdvdnav4`, `libbluray2`, `v4l-utils`, `dvb-tools`,
`rclone`, and `udisks2`.
The video-processing additions require no new apt packages:
`gstreamer1.0-plugins-bad` provides `gaussianblur`,
`gstreamer1.0-plugins-good` provides `videocrop`, and the existing `ffmpeg`
and `libmpv2` packages provide the libavfilter runtime used for 360° projection,
software effects, and tone mapping.
The in-app Linux browser additionally requires the runtime package
`libwebkit2gtk-4.1-0`. When building against WebKitGTK ABI 4.0 instead, the
Debian package staging step substitutes `libwebkit2gtk-4.0-37` and labels the
artifact with `_webkit4.0`; CMake selects ABI 4.1 when available and falls back
to 4.0.
`v4l-utils` provides `v4l2-ctl` for V4L2 device controls; `dvb-tools` provides
`dvbv5-scan` and DVB scan tables. The Flutter package `path_provider`
(`^2.1.5`) stores scan results in the app support directory; it is resolved
through `flutter pub get` and has no separate apt package. The `rclone` apt
package supports configured remotes and the direct S3-compatible connection
form; S3 secret keys are passed to rclone in the child process environment.
The `udisks2` package provides `udisksctl` for mounting selected ISO images
read-only as loop devices.

The restored remote playlist/WebDAV implementation uses the `curl` executable
and `secret-tool`; these are supplied by the apt packages `curl` and
`libsecret-tools`, respectively. The Dart `xml` package (`xml: ^6.5.0`) parses
WebDAV responses; it is fetched by `flutter pub get` and has no separate apt
package. `curl` and `libsecret-tools` are available in the configured
Debian/Ubuntu apt repositories.

## Validation and packaging notes

1. `test/widget_test.dart` initializes MediaKit and the shared VideoPlayer
   before mounting the app. In the transcription follow-up, all 74 tests in
   `flutter test` passed; targeted `flutter analyze` found no issues, and
   `dart format --set-exit-if-changed` passed. Flutter 3.35.1 also completed
   `flutter build linux --release` and `./dist/build.sh deb`; the generated
   package metadata contains the existing `ffmpeg` apt dependency. A full
   repository-wide `flutter analyze` was not run.
2. The Open follow-up focused tests pass for settings serialization, subtitle
   cue merging, Linux media URI selection, shortcuts, playlist parsing, native
   backends, remote connections, and language coverage. Targeted analysis
   reports no errors or warnings; the existing keyboard modal deprecation info
   was fixed as part of the touched UI.
3. `flutter build linux --release` and `dist/build.sh deb` succeeded after the
   Open follow-up. Package metadata includes `libdvdnav4` and `libbluray2`;
   `libdvdread` is installed transitively by `libdvdnav4`.
4. `dist/build.sh deb` removes `build/deb_package`, strips libraries in the
   release bundle, and edits the source control file's version in place.
   Preserve and restore `dist/deb/DEBIAN/control` when validating a package,
   and do not overwrite unrelated user changes.
5. In this Open continuation, all 11 targeted DVB/V4L2/Open tests passed,
   targeted Dart analysis reported no issues, `flutter build linux --release`
   succeeded, and `./dist/build.sh deb` produced a Debian package whose
   metadata includes `v4l-utils`, `dvb-tools`, and `rclone`. Physical DVB,
   tuner, DVD, and Blu-ray hardware was not available for runtime validation.
6. S3/rclone/IPTV validation: all 10 focused tests passed, `dart analyze`
   completed without errors (existing informational lint notices remain in
   the remote form), the Linux release and `.deb` builds succeeded, and the
   package metadata includes `rclone`. Live S3, rclone, Xtream, and IPTV
   provider services were not available for integration testing.
7. DVD/Blu-ray ISO support: focused structure-validation tests and targeted
   Dart analysis passed; Linux release and `.deb` builds include the new
   `udisks2` dependency. VLC uses direct DVD/Blu-ray ISO source URIs; direct
   playback still requires manual validation with real images. Physical `.iso`
   playback and desktop polkit mounting for other backends need validation on
   a Debian/Ubuntu desktop.

## Current staged plan

The approved Tools stage now includes the in-app Linux Browser window, screenshot
preview area selection, and two-region PIP composition in addition to F9 and
Ctrl+Alt+F5. The Browser is a separate GTK/WebKitGTK window owned by the player
process. Capture-area selection dims the screenshot preview outside the
selection; it does not create a persistent global overlay. The PIP result is a
composed PNG, not live picture-in-picture playback. Other Tools menu groups
were not changed.

Validation on Flutter 3.35.1 / Ubuntu 24.04: focused capture-composition,
settings persistence, shortcut and localization tests passed; targeted Dart
analysis reported no issues; the Linux release build and `.deb` packaging
succeeded. The generated package depends on `libwebkit2gtk-4.1-0`. Its
build-time headers are supplied by apt package `libwebkit2gtk-4.1-dev`; the
existing native build headers are also build-only and are not `.deb`
dependencies. Desktop interaction could not be tested in the headless
environment.

Continue one menu group at a time, preserving implemented behavior and
validating with static analysis, focused tests, a Linux release build, `.deb`
packaging, and manual test steps before moving on.

1. **Tools (P1):** implemented for this stage. Keep the WebKitGTK browser,
   preview-based region selection, portal capture, and PNG PIP composition.
   Remaining Windows-specific capture options and empty online-subtitle/scene
   tabs are not Linux requirements.
2. **Playback (P1, implemented for this stage):** repeat-current/repeat-playlist,
   opt-in random-next playback, bounded time-based intro/outro skipping,
   previous/next chapter navigation using each backend's native support, and
   portable playback preferences are implemented. Opt-in seamless transitions
   use GStreamer's same-pipeline preload where available; mpv, VLC, and
   unsupported GStreamer sources use normal transitions. Preserve current
   transport, position restoration, playlist-end options, shuffle action,
   bookmarks and A-B loops. Screen-saver inhibition and Windows-only Registry/
   INI, Recycle Bin, and process-priority actions are excluded.
   Playlist/Album pages and operations in Playback.pdf remain in those groups.
3. **Album/Favorites:** implemented editor management using existing album
   storage. Verify add/edit/order/play flows, URL favorites, and the Linux
   picker behavior before moving on.
4. **Playlist:** implement missing sorting and playlist actions without
   rewriting playlist storage.
5. **Subtitles (phase 1 approved):** mpv track selection and subtitle delay
   controls are implemented; validate them on supported Linux builds before
   expanding the scope. Preserve mpv loading, SRT/WebVTT combination,
   reload/toggle, existing styling, and explicit backend limits; do not add
   providers or engines by inference from screenshots.
6. **Audio:** add supported equalizer/output/effect controls only after
   confirming the selected backend and apt runtime capabilities.
7. **Video (proposal; approval pending):** follow the focused phases below.
8. **Filters:** add supported filters; replace exact Windows-only filters with
   clearly labeled Linux alternatives where feasible.
9. **Frame Size:** add supported scaling/margin controls.
10. **Aspect Ratio:** add supported aspect-ratio modes.
11. **Control Panel (P1):** as a separate menu group, extend the existing
    video-adjustment dialog with only controls supported by their owning
    feature groups; do not duplicate or rewrite those controls.
12. **Skins:** map portable visual preferences to Flutter theming; exclude
    Windows-only skin formats.
13. **Misc:** add portable player behavior options.
14. **Preferences:** add preference pages without replacing current settings.
15. **Playback/System Info:** add Linux-relevant diagnostics, excluding
    Windows-only driver/API fields.

The Navigate/Open groups and English (US)/Indonesian language restriction
already exist; preserve them and change them only to resolve a directly caused
conflict.

The approved Tools stage adds apt runtime dependency `libwebkit2gtk-4.1-0`
(or `libwebkit2gtk-4.0-37` for an ABI 4.0 build). The corresponding `-dev`
package is used only to build the Linux runner and is not a `.deb` runtime
dependency. No new Dart package was added.

### Video phases — portable portions implemented; VapourSynth mpv bridge added, visual validation remains

1. **Menu and existing color controls (P1, implemented):** Video menu now
   exposes the existing Control Panel, ±1 brightness/contrast/saturation/hue
   actions and a persisted disable/restore toggle. Q/W/E/R/T/Y/U/I/O defaults
   use the existing remappable shortcut preferences. Color controls remain
   enabled by default; disabling applies neutral values to the active backend
   while retaining the last configured values. Key-binding swaps distinguish
   modifier chords, so the existing Ctrl+W/Ctrl+Y/etc. actions remain intact.
   No apt runtime or Dart dependency was added. `libmpv-dev` (apt) is needed
   only by the Linux build host for CMake/pkg-config; the `.deb` continues to
   depend on `libmpv2`. Static analysis, focused tests and Linux release/deb
   builds pass.
2. **Decoded-frame capture (P1, implemented):** Tools > Capture Video Frame
   saves the decoded source frame as PNG using mpv's screenshot API or the
   latest GStreamer/VLC texture frame. It does not change the separate
   portal-based desktop screenshots, capture-region picker, or PIP composition.
   Static analysis and focused backend-controller tests pass; Linux release
   and `.deb` builds pass. Manual check: play a local video with each backend,
   invoke Tools > Capture Video Frame, and confirm the PNG in the configured
   output folder contains only the video frame; try before opening media and
   confirm an error is shown instead of a successful save.
3. **Portable geometry and deinterlacing (P2, partially implemented):**
   mpv and GStreamer support rotation/flip, aspect crop, 0–4096 custom pixel
   margins per edge, and deinterlacing through their respective filter APIs.
   Resize methods, SBS/TAB extraction parity, and VLC parity remain gaps.
   Focused settings/backend tests, static analysis, FFmpeg crop-expression
   smoke tests, Linux release build and `.deb` packaging pass for these margin
   changes.
   Manually validate the overlay sinks and geometry on X11 and Wayland. Manual
   check: on mpv, open a local test clip, rotate/flip it, select a crop aspect,
   set nonzero margins and verify the image edges are removed; try extreme
   margins and confirm at least a 2-pixel image remains. Reset all margins to
   zero and verify the frame is restored. Repeat on GStreamer and confirm VLC
   does not claim unsupported geometry options. Bottom-margin percentage is
   limited to mpv and GStreamer and does not have subtitle-only/Pan&Scan modes.
   Video > Texture Scaling Quality separately selects Flutter interpolation
   (backend default, nearest, low, medium, high); it does not change decoded
   frame dimensions and has no effect while a direct GL/Vulkan overlay sink is
   presenting instead of a Flutter texture. Persistence/mapping tests,
   analysis, Linux release build and `.deb` packaging pass; visual comparison
   remains a manual check. Compare visible edges while resizing the player
   using each option, then choose Backend default and verify the previous
   backend-specific rendering defaults return.
4. **Effects, GLSL and HDR (P2/P3, partially implemented):** GStreamer provides
   gamma and Gaussian blur/sharpen presets; mpv/libavfilter provides
   grayscale, invert, sharpen, denoise, and explicit CPU HDR-to-SDR tone
   mapping. GStreamer has opt-in built-in GLSL grayscale/invert shaders and
   can load one custom fragment shader, but has no shader stack or
   pre/post-resize stages. ICC correction and automatic HDR detection remain
   absent. Manual check: stop GStreamer playback, select a trusted `.glsl` or
   `.frag` file in Video > GLSL Shader, then open a clip and verify the image;
   switch to Off to confirm the unfiltered pipeline returns. The fragment must
   match GStreamer's `glshader` interface and needs a working GL context.
   Keep rendering and filter processing separate.
5. **Video recording (P2, partially implemented):** mpv keeps its existing
   `stream-record` path. GStreamer/VLC use FFmpeg for local/URL sources and
   offer source stream-copy (default), MPEG-4 Part 2 at 2000 kb/s, or H.264
   with libx264 at CRF 23; audio remains copied. This does not capture rendered
   filters, subtitles, or overlays; devices/discs and size-based splitting
   remain unsupported. GStreamer/VLC can split hourly into numbered MKV files;
   stream-copy splits at the next source keyframe. Focused tests, FFmpeg
   segmentation smoke test, analysis and builds pass. Manual check: select an
   FFmpeg codec and hourly splitting in Tools, record on GStreamer/VLC, stop,
   and verify numbered segments and their streams with ffprobe. Confirm these
   options do not appear for mpv, and unavailable encoders error without
   fallback.
6. **Stereo/360° and script engines (P3, partially implemented):** GStreamer
   can extract one SBS/TAB eye as 2D; mpv/libavfilter supports stereo output
   modes and projects supported 360° formats with yaw/pitch and pointer drag.
   360° auto-detection is an opt-in aspect-ratio heuristic, not metadata
   certainty. mpv's optional VapourSynth bridge can load selected `.vpy`
   scripts, with its documented streaming/frame-window limitations. It
   requires a compatible mpv build and user-installed VapourSynth runtime; it
   is not enabled for GStreamer/VLC.
7. **Linux presentation (P3, implemented but needs visual validation):**
   Video > GStreamer video output offers Flutter texture, `glimagesink`, and
   `vulkansink`; `gstreamer1.0-gl` is declared as an apt runtime dependency,
   while the existing `gstreamer1.0-plugins-bad` dependency supplies Vulkan.
   The native overlay path builds, but needs visual checks on X11 and Wayland,
   including controls, subtitles, resizing, fullscreen and capture. Exact
   VMR/EVR/Direct3D and NVIDIA 3D Vision parity is not available on Linux.

The sink choice adds the `.deb` runtime apt package `gstreamer1.0-gl` for
`glimagesink`; `vulkansink` is shipped by the existing `gstreamer1.0-plugins-bad`
dependency. Video recording reuses the already-declared `ffmpeg` apt package.
VapourSynth source and Linux installation guidance are available at
[`vapoursynth/vapoursynth`](https://github.com/vapoursynth/vapoursynth), but no
VapourSynth package is available in the configured Ubuntu 24.04 apt indexes.
The upstream optional Python-wheel install requires Python 3.12 or later and
running `vapoursynth config`; the app does not download or install scripts or
the runtime. The existing `.deb` also
declares `ffmpeg`, `libmpv2`, GStreamer runtime/plugins, and VLC;
`linux/CMakeLists.txt` and Linux CI declare native build headers separately.
Any further runtime dependency must be confirmed against Debian/Ubuntu before
adding it to package metadata.

### Subtitles phases — phases 1–2 implemented in part; later phases pending

1. **Track and timing essentials (P1, implemented for Linux backends):** the
   Subtitles menu lists and selects tracks, disables subtitles, adjusts delay
   by 0.5 seconds in either direction, and resets it to zero on mpv,
   GStreamer, and VLC. Automatic selection remains mpv-only. External subtitle
   loading and auto-load preferences remain mpv-only. No new apt dependency
   was added; targeted/runtime validation remains required.
2. **Loading preferences (P1/P2, implemented for mpv):** Subtitle Settings >
   Loading persists filename matching mode and preferred language codes, then
   applies mpv's `sub-auto` and `slang` before opening the next media item.
   Defaults preserve mpv's fuzzy matching and automatic language selection.
   GStreamer/VLC are gated; extra subtitle folders and auto-reload are deferred
   because this stage does not have a cross-backend implementation.
3. **Browser/editor and save (P2, editor implemented):** the Subtitles menu
   opens a separate file editor for SRT, WebVTT, ASS, and SSA; it supports
   opening, editing cue text/timing, adding/deleting cues, Save, and Save As.
   The serializer preserves untouched metadata, identifiers, event fields,
   timestamp style, and line endings. Playback-linked cue browsing, per-cue
   sync, and translated subtitle saving remain separate gaps.
4. **Online subtitle search and accounts (P2, partially implemented):**
   OpenSubtitles title/language search and authenticated download are
   available using the user's own API key and account; credentials are stored
   in the Linux keyring. Hash search, upload, and the complete Browser workflow
   remain unimplemented.
5. **Translation (P2, partially implemented):** Microsoft Translator, DeepL,
   Google Translate, LibreTranslate, LM Studio, Yandex Cloud, and a manual
   LibreTranslate-compatible endpoint are available for SRT/VTT file
   translation. Naver Papago is excluded because its Translation API ended
   service in 2024. Real-time/automatic subtitle translation remains absent.
6. **Transcription (P2, partially implemented):** ffmpeg extracts audio for
   user-configured whisper.cpp, a custom no-shell local CLI, or OpenAI Whisper
   with explicit upload consent. Whisper model/language choices and CPU/BLAS/
   Vulkan/CUDA executable profiles are available. Live transcription re-decodes
   local playback in chunks and synchronizes SRT cues through a Flutter overlay
   on all three backends. Runtime/model installation, active audio-stream
   selection, VAD/voice emphasis, automatic conditions, and generation remain
   absent.
7. **Validation:** run focused tests and analyze the touched Dart files, then
   verify the Linux
   release and `.deb`; manually test each capability on supported backends.
   Keep subtitle rendering behavior on unsupported backends explicit.

## Manual verification — Tools implementation

The current environment has no interactive desktop session, so these checks
remain for a Debian/Ubuntu desktop:

1. Install the `.deb` on Ubuntu 24.04/26.04 and confirm apt resolves
   `libwebkit2gtk-4.1-0`; launch Rein Player and press F9. Open an HTTPS page,
   use back/forward/reload, add a tab, close a tab, and confirm non-HTTP(S)
   navigation is rejected. Verify the browser is internal to Rein Player and
   not launched in the external system browser.
2. Press Ctrl+Alt+F5, choose each **Select from screen** control, drag a
   rectangle in the captured screenshot preview, and confirm the saved pixel
   coordinates update. Cancel selection once and confirm existing settings
   remain unchanged. Repeat under both X11 and Wayland portal implementations.
3. Enable PIP and configure two non-overlapping screen regions. Use Ctrl+Alt+F3
   and F4 to select the primary region without taking a screenshot; confirm
   the menu indicates the selected primary. **Capture PIP Screenshot** should
   use that selection and save the composition to the configured directory.
   Confirm size/position sliders affect the secondary region.
4. Confirm the existing full-screen and configured-area portal captures still
   work, including cancellation/error handling. Verify F9 and Ctrl+Alt+F1–F5
   can be remapped and do not trigger while editing text.
5. Debian 12/Ubuntu 22.04 builds using WebKitGTK ABI 4.0 should declare
   `libwebkit2gtk-4.0-37` and use the `_webkit4.0` package suffix. The CI
   release path targets ABI 4.1.

## Planned manual verification — Control Panel

When the Control Panel group is approved, confirm F7 opens the panel, existing
video sliders still persist and operate on supported backends, and each added
tab exposes only controls that work on its selected backend. Check that the
dedicated Audio, Video, and Subtitle menu actions continue to work unchanged.

## Manual verification — Navigate, Open, and languages

1. On a Debian/Ubuntu desktop, launch Rein Player and switch between English
   (US) and Bahasa Indonesia in Preferences. Confirm that these are the only
   offered language choices and that Navigator/Open labels follow the selection.
2. Press **F3** or choose **Navigate** from the main menu. Confirm that File,
   Album, URL, and Menu Navigator sections are available.
3. In File Navigator, browse into a folder, return to its parent, search for a
   media filename, and confirm unsupported files are filtered. Open a file and
   use the playlist-add action.
4. In Album Navigator, select a configured album and verify its items appear.
   In URL Navigator, enter a valid media URL or select a saved remote/playlist
   entry. In Menu Navigator, expand a submenu and verify actions still invoke
   the corresponding player menu behavior.
5. From Open, use **Open File(s)** to select an audio file and a supported M3U,
   M3U8, or PLS playlist. Confirm the first media item starts and the remaining
   selected/playlist entries are queued. Verify **Ctrl+O**, **Ctrl+U**, **F2**,
   **Ctrl+V**, and **Ctrl+Y**; when a text field is focused, Ctrl+V must paste
   instead of opening the global clipboard action.
6. Use **Open FTP/WebDAV/HTTP** or **Alt+F12** to configure a test server.
   Verify protocol/SSL port defaults, credentials handling, the remote folder
   listing, and that the connection appears in Album Navigator. Do not enter
   production credentials for a test.
7. With a video containing multiple subtitle tracks, select mpv, GStreamer,
   and VLC in turn. Open **Subtitles > Subtitle Track**, confirm tracks appear
   and the current one is marked, select another, then disable subtitles.
   **Automatic** should be available on mpv only. On each backend, open
   **Subtitles > Subtitle Sync**, verify earlier/later each changes delay by
   0.5 seconds, and reset it to zero. Then load a subtitle with **Alt+O**,
   change its file contents, and invoke **Reload Subtitle** / **Ctrl+Alt+Y**;
   external subtitle loading remains mpv-only.
8. In **Subtitles > Subtitle Settings > Loading**, test Disabled, Exact
   filename, Similar filename, and All subtitles matching. Enter a preferred
   language order such as `eng,en,ja`, save, and reopen media with multiple
   subtitle tracks to confirm the language preference is applied. Confirm an
   empty language field restores automatic selection, invalid codes show an
   error, and options are disabled with the GStreamer/VLC backend. Existing
   external subtitle folders and file auto-reload are not implemented.
9. Use **Open Screen Capture**/**Ctrl+S** and verify a screenshot is written
   to the configured output folder. Ctrl+S should not shuffle the playlist;
   the unmodified shuffle shortcut should continue to work.
10. In Open, change File Type Filter through All supported, Video, Audio,
   Playlist, and All files. Press F12 after selecting each Default Open Action
   and confirm the corresponding UI opens. Verify folder selection offers
   Include subfolders and queues supported nested media when checked.
11. Open the URL dialog, verify recent/file URL lists, history persistence,
    clipboard prefill, clear history, and local file location. Confirm URLs with
    embedded credentials are not retained in history.
12. With mpv selected, combine at least two SRT/WebVTT files and reload them.
    Confirm ASS/SSA files are not offered by the combine picker.
13. In **Subtitles > Subtitle Editor**, open an SRT and a WebVTT file, edit
    cue text/timing, add and delete cues, Save, and Save As. Repeat with ASS
    and SSA files containing custom event fields. Confirm metadata, cue IDs,
    timestamp style, and ASS/SSA fields remain unchanged when untouched, and
    invalid/reversed times block saving. Make unsaved edits, then try opening
    another file and closing the editor; verify the discard confirmation.
14. Open **Subtitles > Search OpenSubtitles**, save a personal API key and
    account credentials in API Settings, search a title using a three-letter
    language code, download a result, and confirm the file is saved and loaded
    on mpv. Verify missing credentials, invalid language codes, API failures,
    and unsupported download formats show an error. Search is title-based;
    hash matching and upload are not implemented.
15. Open **Subtitles > Translate subtitle file**, select each configured
    provider against a non-production test subtitle, and verify only cue text
    changes while timing and file metadata remain unchanged. Test a local
    LibreTranslate-compatible or LM Studio endpoint, verify remote providers
    require credentials, and confirm Naver Papago is reported unavailable.
    Verify the translated output is a separately saved SRT/VTT file.
16. Open **Subtitles > Create subtitles from audio**, choose a short local
    media file, choose a Whisper model/language, and configure a matching
    whisper.cpp executable. Test CPU/BLAS/Vulkan/CUDA only with binaries built
    for those backends. Then repeat with a custom CLI template and verify
    `{language}` substitution, no-shell argument handling, and saved SRT.
    Test OpenAI only with explicit upload consent, a user API key, and a
    non-sensitive test clip.
17. For real-time transcription, play a short local file with an audio track
    and start the session at a known position. Verify timed captions appear
    over mpv, GStreamer, and VLC; pause/resume, seek forward/back, and confirm
    the cues follow playback without duplicating overlap text. Stop and save
    the generated SRT; try media with no audio, an unsupported model/language
    pair, and a media change during processing. Note that only the first audio
    stream is used and processing may lag or consume substantial resources.
18. With a Linux webcam, test Open Webcam/Video Device with each available
    backend and check device permissions. If a V4L2 analog tuner is present,
    confirm the app detects its driver, opens its controls, and applies a
    supported frequency/control.
19. With a supported DVB adapter, choose an installed or custom scan table,
    scan for services, select a saved channel, and confirm GStreamer playback.
    DVB tables, signal, and services are region- and hardware-dependent.
20. Try DVD/Blu-ray drives and VIDEO_TS/BDMV folders or IFO/MPLS files only
    with backend support present. Confirm DVD playback separately on GStreamer,
    mpv, and VLC; Blu-ray and exact MPLS playlist selection remain backend
    dependent. No such hardware is available in CI.
21. Use Open Remote Storage to create a direct S3-compatible connection and
    browse a configured rclone remote. Verify opening a media object and that
    the S3 secret key is stored in the Linux keyring, not in saved album data.
    Confirm the `.deb` installs the `rclone` apt dependency.
22. Use Open IPTV with a test M3U/M3U8 URL and local file; verify group filters,
    channel playback, and current/next XMLTV data. Test Xtream live channels
    with a test account; verify credentials are absent from URL history and
    persisted media locations. Provider services/codecs vary, so use test
    accounts only.

## Manual verification — Playback

1. Open **Playback > Repeat Mode** and select Off, Repeat Playlist, then Repeat
   Current Item. Verify the current item repeats only in the last mode and the
   playlist wraps only in Repeat Playlist. With Off, confirm the existing
   playlist-end behavior remains unchanged.
2. Toggle **Playback > Shuffle Playback** and finish a playlist with at least
   four distinct items. Confirm each item is selected once before the shuffled
   cycle ends; enable Repeat Playlist and confirm another cycle starts without
   immediately repeating the item that just ended. The existing **Shuffle
   Playlist** action should still reorder playlist contents separately.
3. In **Playback Settings**, set Skip Intro to a small interval and open an
   item with no saved position; confirm it seeks past the intro. Reopen an item
   with a saved playback position and confirm the saved position takes
   precedence. Set Skip Outro and confirm playback advances at the configured
   threshold; set both skip values to 0 to disable them.
4. Enable **Hide mouse cursor during playback** and confirm the cursor hides
   only while media is playing, returning when paused. Disable it and confirm
   normal cursor behavior.
5. Use **Playback > Previous Chapter** and **Next Chapter** on media with
   embedded chapter metadata using mpv, GStreamer, and VLC. Confirm the current
   chapter changes and that media without chapters reports that navigation is
   unavailable.
6. Enable **Seamless playback (GStreamer)**, select GStreamer, and play two
   compatible local media items. Confirm the next item starts through the same
   playback pipeline and the playlist state follows it. Then test a live or
   unsupported source and confirm ordinary completion/open behavior remains
   available. On mpv and VLC, confirm the setting does not switch backends and
   playback uses normal transitions. This is best-effort, not a guarantee of
   gapless output for every codec/container.
7. Repeat the repeat, skip, chapter, and cursor checks with each available
   backend. Backend availability and chapter metadata vary by host. Screen-
   saver inhibition is not implemented.

### Package validation

Build locally with `flutter build linux --release` and `./dist/build.sh deb`;
package installation automatically pulls in declared apt dependencies,
including `v4l-utils` and `dvb-tools` for V4L2 controls and DVB scanning, plus
`rclone` for S3-compatible and rclone-backed remote storage, and `udisks2`
for mounting ISO images through UDisks.
The Linux build host also needs the apt package `libmpv-dev` so CMake can find
the mpv headers and `mpv.pc`; the generated application continues to declare
the runtime package `libmpv2`, and `libmpv-dev` is not added to the `.deb`.
Existing apt dependencies include `curl`, `libsecret-tools`, `libdvdnav4`, and
`libbluray2`; apt installs the matching `libdvdread` ABI transitively. Flutter
packages `xml` and `path_provider` are resolved by `flutter pub get` and have
no separate apt packages.

## Manual verification — Video processing

1. Select the GStreamer playback backend and open a video. In **Video >
   Geometry and deinterlacing**, cycle through rotation/flip, aspect crop, and
   deinterlacing. Confirm the settings remain selected after restarting the
   app and reopening the file.
   In **Video > Geometry > Bottom margin**, try No margin, 5%, 10%, and 30%;
   verify the bottom edge is cropped by the selected share on mpv and GStreamer,
   then restore No margin. Also use `Ctrl+Alt+B` to cycle the setting and verify
   the displayed percentage; confirm the selected value persists after restart.
2. In **Video > Video Effects**, set gamma to `0.50`, `1.00`, then `2.00`.
   Confirm the middle value restores neutral output. Select blur and sharpen
   presets and confirm each visibly changes the image; use **Off** to restore
   the unfiltered picture. Before opening a GStreamer video, select **GLSL
   pixel shader > Grayscale** or **Invert colors** and verify its output; reset
   to **Off** before testing the default pipeline. This optional path requires
   a functioning OpenGL context.
3. Use a known side-by-side stereo sample, select **3D source to 2D view >
   Source layout > Side by side**, and switch between left/right eye. Repeat
   with a top-and-bottom sample. Confirm one eye fills the viewport, and
   **Disabled** restores the whole source image. This is 2D eye extraction,
   not stereoscopic display.
4. On mpv, set **Source layout** to match a known SBS or TAB stereo sample,
   then test **Stereo output** as 2D, full SBS, full TAB, red/cyan anaglyph,
   and row-interleaved. Confirm 2D shows the selected eye and that each other
   mode preserves both views. Actual stereoscopic display needs a compatible
   display/glasses setup; anaglyph needs red/cyan glasses.
5. Create a thumbnail sheet and a consecutive capture sequence with a local
   seekable file. Set the sequence to 3 frames at 200 ms and confirm exactly
   three files with the selected format are produced; try PNG, JPEG, BMP, and
   WebP and open each result in an image viewer. Then restore PNG and the default
   5 frames at 700 ms.
   Use **Tools > Copy Video Frame to Clipboard** and paste into an image
   editor; repeat on X11 and Wayland where available. Desktop screenshots
   remain distinct from video frame captures.
6. On mpv, open a known equirectangular 360° sample. Enable **360° Projection
   (mpv)**, confirm the flat view, choose another input projection only when
   the sample uses that layout, drag across the video to adjust yaw/pitch, and
   confirm the final view is retained after releasing the pointer. Disable it
   and confirm normal playback returns. Filter availability depends on the system
   libavfilter build; errors should be shown rather than silently ignored.
7. With **Auto-detect projection** enabled, open high-resolution equirectangular
   and 3×2 cubemap samples and confirm the selected projection; also test a
   normal panoramic video and verify the feature can be turned off when the
   aspect-ratio heuristic guesses incorrectly.
8. On mpv, select each **Software effect (libavfilter)** preset. Confirm the
   image changes and **Off** restores normal output. On known HDR media,
   enable **HDR to SDR tone mapping (CPU)** and compare with it disabled; this
   is an explicit conversion and is not automatic HDR detection.
9. Test recording on mpv, then on GStreamer and VLC with a regular local file.
   Confirm each MKV finalizes in the capture directory. The non-mpv modes
   remux the source from the current playback position and omit player filters,
   subtitles, and overlays; do not seek/change streams during mpv recording.
   User GLSL shader stacks are not implemented. VapourSynth script loading is
   available only through mpv's optional bridge; scripts requiring arbitrary
   frame access or runtime-specific plugins may not work.
