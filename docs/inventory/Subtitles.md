# Inventaris fitur PotPlayer — `Subtitles.pdf`

## Sumber dan batas pembacaan

[`PotPlayer/Subtitles.pdf`](../../PotPlayer/Subtitles.pdf) berisi 123 halaman
screenshot UI PotPlayer untuk Windows; PDF tidak memiliki lapisan teks yang
dapat dicari. Inventaris ini mencatat label, nilai, pilihan, dan tanda centang
yang terlihat. Nilai/tanda pada screenshot adalah keadaan saat screenshot
diambil, bukan bukti default pabrik PotPlayer maupun default Rein Player.
Pemilih berkas dan API render Windows tidak dianggap sebagai persyaratan paket
Linux `.deb`.

Fitur yang bertumpang-tindih digabung di gap analysis: menu utama juga tampak
di `Main.pdf` pp. 3–14; tab Subtitles Browser ada di `Tools.pdf` p. 6;
pengulangan bagian subtitle ada di `Playback.pdf` pp. 57–59; dan alur buka
subtitle juga dirujuk `Open.pdf` p. 1. Rujukan ini bukan implementasi tambahan
yang terpisah.

## Menu Subtitles dan pintasan (pp. 1–10)

Menu utama Subtitles terlihat pada pp. 1, 3, 6–7, 9, serta muncul lagi di
screenshot berikutnya. Submenu `>` dan perintah yang terlihat:

| Menu / perintah | Isi atau pintasan yang terlihat | Halaman |
|---|---|---:|
| Add/Select Subtitles `>` | Add Subtitle...; Combine Subtitle...; Cycle Subtitle (`Alt+L`) | 1–6 |
| Show/Hide Subtitles | `Alt+H`; tercentang pada screenshot menu | 1 |
| Browse/Edit/Sync Subtitles... | `Alt+E` | 1, 7–9 |
| Input Subtitles... | `Alt+P` | 1, 10 |
| Display on Video (TV-OUT) | `Alt+I` | 1 |
| Display on Overlay/VMR/EVR Surface | `Alt+I`; pilihan radio aktif pada screenshot | 1 |
| Subtitle Font Renderer `>` | pilihan renderer | 1, 11 |
| Subtitle Style `>` | font, alignment, posisi, spacing, dan style | 1, 12–24 |
| Subtitle Sync `>` | pengaturan sync | 1, 25–27, 97–103 |
| Subtitle Saving `>` | terapkan sync dan simpan subtitle/terjemahan | 1, 27, 95, 114 |
| Stereo 3D Subtitle Mode `>` | mode stereo dan posisi | 1, 28–32 |
| Subtitle Searching `>` | pencarian, upload, download, dan pengaturan | 1, 33–45 |
| Subtitle Translation `>` | aturan otomatisasi, bahasa, dan engine | 1, 46–59 |
| Create subtitles from audio `>` | engine Whisper, model, bahasa, dan auto-start | 1, 60–77 |
| Create subtitles from audio (Real-time) `>` | aturan dan engine transkripsi saat playback | 1, 72–83 |
| Copy current subtitle to clipboard | perintah menu | 1 |
| Display bitmap subtitles outside the video | tercentang pada p. 1 | 1 |
| Display text subtitles inside the video | radio aktif pada p. 1 | 1 |
| Force subtitles to display under the video | tidak aktif pada p. 1 | 1 |
| Enable ASS/SSA subtitle animations | tidak aktif pada p. 1 | 1 |
| Use opaque box border style | tidak aktif pada p. 1 | 1 |
| Use fade effect | tidak aktif pada p. 1 | 1 |
| Use smooth output on VMR/EVR surface | tidak aktif pada p. 1; keadaan lain terlihat di p. 85 | 1, 85 |
| Subtitle Processing Settings... | membuka dialog pengaturan pemrosesan | 1, 84–96 |

Shortcut `Alt+I` tertera pada kedua pilihan keluaran layar. Screenshot tidak
menjelaskan penanganan bentrokan pintasan tersebut. Shortcut tambahan dicatat
pada submenu terkait di bawah. Menu utama yang mengelilinginya (Navigate,
Playback, Video, Audio, dan seterusnya) milik inventaris fitur lain.

Pages 2–6 memperlihatkan pemilih berkas subtitle Windows dan pilihan filter
**Subtitle files** / **All files**. Page 10 memperlihatkan **Subtitle Input
(During playback, press enter to activate it)** dengan mode **Direct input**
atau **Line/File input**, bidang input, browse, dan tombol `R`. Mode Direct
input tampak terpilih. Ini adalah perilaku UI screenshot Windows; untuk `.deb`
file-picker UI harus tetap mengikuti Linux dan repo.

## Renderer dan gaya (pp. 11–24)

### Font renderer dan menu gaya

- **Subtitle Font Renderer** (p. 11): **Auto selection (Recommended)**,
  **GDI - High compatibility, reasonable speed**, **FreeType - Medium
  compatibility, fast speed**, **DirectWrite - Medium compatibility, fast
  speed**. GDI terlihat terpilih.
- **Subtitle Style** (pp. 12–13):
  **Use Bold Font** (`Alt+B`); **Increase/Decrease Font Size**
  (`Alt+PgUp` / `Alt+PgDn`); **Font Settings...** (`Alt+F`); **Align Left /
  Center / Right**; **Default Position** (`Alt+Home`); **Move Up/Down/Left/
  Right** (`Alt+Arrow`); tambah/kurangi horizontal spacing (`Alt+Numpad6/4`)
  dan vertical spacing (`Alt+Numpad8/2`); **Subtitle Font Style Settings...**.
  Screenshot menandai bold dan Align Center.
- **Font Settings** (p. 14): pemilih font, style, ukuran, efek strikeout/
  underline, warna, sample, dan script. Screenshot contoh menampilkan Segoe
  UI, Bold, 18, putih, Western; ini bukan default aplikasi.
- **Font Style Settings...** terlihat di menu p. 15; dialognya (pp. 16–24):
  font default/alternatif, charset,
  pembatasan alfabet Korea, X/Y scale, ukuran, letter/line spacing dan Ruby
  position; warna dan transparansi text/outline/second outline/shadow,
  width/depth, blur dan Gaussian blur; alignment, margin, posisi horizontal/
  vertikal, opaque box; checkbox untuk outline background dan scaling.
  Screenshot contoh menampilkan sejumlah nilai yang dapat diubah, bukan
  spesifikasi default.

### Bahasa, sync, saving, dan 3D

Dialog **Language/Sync/Other** (pp. 25–26) memperlihatkan:

- Subtitle priority: **Default (Recommended)**, **Prefer external subtitles**,
  **Prefer embedded subtitles**, **Allow external subtitles only (ignores
  embedded subtitles)**.
- Bahasa pilihan pertama/kedua; jangan pilih bahasa non-preferensi; posisi
  subtitle kedua (5% terlihat); prefer beberapa bahasa SMI; balik posisi bahasa
  kedua bila bahasa pilihan tidak cocok; tampilkan output subtitle kedua saat
  tersedia subtitle berbeda; tampilkan subtitle auto-generated; ingat pilihan
  track.
- String bahasa pertama yang terlihat: `forced&english default&english encc
  eng en english`; bidang bahasa kedua kosong. Kotak max/min showing period
  tidak dicentang pada screenshot walau angka 60/0 sec terlihat.
- Subtitle sync step **0.5 / 5 / 50 sec**; simpan perubahan sync sepanjang
  runtime; batas minimum/maksimum waktu tampil (60 dan 0 sec terlihat) dan
  izinkan periode subtitle tumpang-tindih.
- Screenshot menampilkan priority Default, posisi kedua 5%, serta **Remember
  subtitle track selections** tercentang. Nilai lain bukan default terverifikasi.

Menu **Subtitle Saving** (pp. 27, 95, 114): **Apply subtitle sync** (`Alt+S`),
**Save subtitle as video filename** (`Ctrl+Shift+S`), **Save subtitle as...**
(`Ctrl+Alt+S`), dan **Save translation when saving subtitles** (tercentang
pada screenshot).

**Stereo 3D Subtitle Mode** (pp. 28–32): Disable, **SBS (Side by Side)**,
**TAB (Top and Bottom)**; scale subtitle before/after output; move up/down/
left/right/default position; auto-detect mode; **3D Subtitle Settings...**.
Dialog **Fade/3D/Location** menampilkan fade enable, Fade In 20%, Fade Out
10%; 3D mode Disable (Recommended), depth width 3 px dan height 0 px; override
depth; auto-detect dari nama berkas; daftar lokasi pencarian subtitle tambahan
dengan Add/Delete/Up/Down dan prioritas folder. Screenshot memilih Disable,
scale after output, Move Right, dan auto-detect; fade dan override depth
nonaktif, daftar folder kosong, prioritas folder nonaktif.

## Pencarian subtitle online (pp. 33–45)

Menu **Subtitle Searching** (pp. 33, 40, 44) berisi **Search Subtitles on
OpenSubtitles**, **Search Subtitles on podnapisi**, **Upload Subtitles...**,
**Download Subtitles...**, **Search Subtitles with Google**, dan **Online
Subtitle Search Settings...**.

- **Subtitle Searching settings** (pp. 36–38, 43, 45): Auto search (**Never**,
  **When subs don't exist**, **Always**); after search (**Do nothing**, **Load
  the first found subs**, **Add all found subtitles**); exclusion patterns;
  tampilkan dialog saat hasil auto-search ditemukan; hanya cocokkan nama
  berkas; tabel provider, feature, account, bahasa; Open file location, Reload
  files, Up/Down, Setting, Info, Test. Screenshot menampilkan Never, Do
  nothing, dan exact filename matching aktif. Provider yang terlihat:
  Napisy24, OpenSubtitles, podnapisi, SubDL, titlovi, ysub.
- **Subtitle Uploader** (pp. 34–35): tabel provider/account/format (OpenSubtitles
  dan SRT terlihat), daftar subtitle/video/title, Add, Replace subtitle,
  Replace video, Delete, Edit, Upload, Settings, Close.
- **Subtitle Downloader** (p. 41): title/search; hasil dengan language,
  provider, file, format; Load selected subtitle, Save selected subtitle as,
  Open subtitle's webpage, Add/Save checked ones, Resend request, Settings,
  Close.
- Dialog edit metadata (p. 42) memuat path, title, country, year/month/day,
  episode name, season/episode number, channel, format, codec audio/video,
  audio channel, video depth/resolution, release group, dan disc number.
- Pages 39 dan 54 memperlihatkan folder skrip provider; screenshot tidak
  menetapkan ketersediaan layanan atau kredensial yang berfungsi.

**Status Linux saat ini:** pencarian OpenSubtitles berdasarkan judul/bahasa
atau hash file lokal, autentikasi download dengan API key dan akun milik
pengguna, simpan hasil, dan muat subtitle hasilnya tersedia melalui
**Subtitles > Search OpenSubtitles**. Pencarian hash hanya mengirim hash file,
ukuran, dan bahasa setelah tindakan eksplisit; isi media tidak diunggah.
Permintaan hash baru diuji dengan mock API; dokumentasi resmi API tidak
terakses, sehingga keberhasilan pencarian hash langsung dengan layanan belum
terkonfirmasi.
Kredensial disimpan di keyring Linux. Upload, provider lain, dan keseluruhan
Browser/settings pada screenshot belum tersedia. Pemutaran file subtitle
eksternal hasil unduhan tetap dibatasi kemampuan backend; pemuatan langsung
hanya tersedia di mpv.

Pintasan browser manual tersedia untuk Napisy24, Podnapisi, SubDL, Titlovi,
dan kemungkinan pasangan YSUB/YIFY. Tautan hanya membuka situs eksternal;
Rein Player tidak mencari, mengunduh, atau mengunggah subtitle melalui situs
tersebut. Pemeriksaan saat ini melihat pemberitahuan pemeliharaan di Napisy24,
gagal resolve DNS Podnapisi, dan menerima HTTP 403 dari SubDL, Titlovi, serta
domain kandidat YIFY. Respons tersebut tidak memastikan bahwa browser pengguna
tidak dapat mengakses situs. Hubungan label YSUB dengan domain belum terverifikasi.

## Terjemahan subtitle online (pp. 46–59)

Menu dan dialog **Online Subtitle Translation** menyediakan:

- Auto translation: **Do not use**, **Always use**, **Use when source subs are
  in specified lang(s)**, **Use when source subs are in English language**,
  atau **Use when source subs are not in specified lang(s)**.
- Screen placement: **Show translation only**, di atas subtitle sumber, atau
  di bawah subtitle sumber.
- Translation engine: Bing, DeepL, Google, Libre Translate, LM Studio, Naver
  Papago (NMT), dan Yandex.
- Bahasa sumber/terjemahan, daftar provider/account/bahasa, pengaturan provider,
  reload/urutan/info/test, dan bidang uji terjemahan real-time. Pages 55–56
  memperlihatkan info skrip Google dan input API key; pp. 57–58 memperlihatkan
  daftar bahasa.
- Nilai yang tampak pada dialog (p. 50): auto translation **Do not use**,
  screen placement **Show translation only**, engine **Google translate**,
  source **Auto detect**, target **English**. Ini keadaan screenshot, bukan
  default yang diverifikasi.

**Status Linux saat ini:** menu menyediakan terjemahan file SRT/VTT dengan
Microsoft Translator, DeepL, Google Translate, LibreTranslate, LM Studio
(OpenAI-compatible), Yandex Cloud Translate, atau endpoint manual yang
kompatibel dengan LibreTranslate. Pilihan pengguna/API credentials disimpan
secara lokal atau di keyring Linux; terjemahan bersifat opt-in dan disimpan
sebagai file baru tanpa mengubah timing/metadata. Terjemahan otomatis/real-time
dan ASS/SSA belum didukung. Papago tidak ditawarkan karena layanan Translation
API resminya dihentikan pada 29 Februari 2024. Pintasan browser manual tersedia
untuk Bing, DeepL, Google Translate, LibreTranslate, LM Studio, Papago, dan
Yandex; pintasan tersebut tidak mengirim isi file dari Rein Player. Situs
LM Studio adalah situs aplikasi lokalnya, bukan layanan terjemahan web;
Papago masih dapat dipakai secara manual, terpisah dari API-nya yang dihentikan.

## Membuat subtitle dari audio (pp. 60–83)

Menu **Create subtitles from audio** (pp. 60–77) memperlihatkan pilihan engine
Whisper: whisper.cpp CPU/BLAS/Vulkan/CUDA, Whisper Const-me, Whisper-Faster,
dan Faster-Whisper-XXL (Recommended); menu model berisi tiny, tiny.en, base,
base.en, small, small.en, medium, medium.en, large, large-v1/v2/v3 dan
large-v3-turbo; bahasa Auto dan daftar bahasa yang panjang. Ada pilihan
voice-emphasis filter, simpan di folder video bila mungkin, jangan gunakan,
generate otomatis saat playback mulai, atau hanya bila belum ada subtitle.
Dialog p. 66 juga menampilkan Download engine/model, additional parameter,
language, VAD filter, notifikasi selesai, auto-start, progress, dan Start.
Screenshot menampilkan Faster-Whisper-XXL, tiny, Auto, auto-start bila belum
ada subtitle; keadaan checkbox lain tidak diperlakukan sebagai default.

**Create subtitles from audio (Real-time)** (pp. 72–83, berlabel Beta):
condition **Not used / Always use / Use if there are no subtitles / Use only
when generating subtitles from sound is not possible (not a file)**; delay;
engine Update, model Download, language, voice emphasis, dan paragraph
alignment. Dropdown real-time menampilkan whisper.cpp CPU, BLAS, Vulkan
(Recommended), dan CUDA. Screenshot memperlihatkan Vulkan, model tiny, bahasa
Auto, serta condition Not used; itu keadaan screenshot, bukan bukti default
pabrik.

PDF menampilkan CPU/BLAS/Vulkan/CUDA sebagai pilihan build/runtime whisper.cpp,
bukan daftar model atau jaminan semua akselerator tersedia di setiap OS.
Dukungan Linux bergantung pada binary whisper.cpp, pustaka, dan perangkat yang
dipakai; nama engine Windows lain pada menu PotPlayer tidak otomatis punya
padanan identik di Linux.

**Status Linux saat ini:** dialog **Create subtitles from audio** mengekstrak
audio dari file dengan ffmpeg lalu membuat SRT menggunakan executable/model
whisper.cpp yang dipilih pengguna, CLI lokal kustom (argumen tanpa shell), atau
OpenAI Whisper. Model Whisper dan bahasa sekarang berupa pilihan; daftar model
berisi varian tiny hingga large-v3-turbo, dan bahasa mengikuti kode yang
didukung whisper.cpp. Engine menu CPU/BLAS/Vulkan/CUDA memilih label/build yang
diharapkan, tetapi pengguna tetap harus memilih executable yang benar-benar
dikompilasi untuk backend itu. Binary dan model tidak dibundel atau diunduh.
Pengiriman ke OpenAI wajib dikonfirmasi setiap kali dan audio dibatasi 24 MiB.

Transkripsi real-time tersedia untuk file lokal yang sedang diputar: FFmpeg
memproses ulang audio dalam potongan 5 detik, cue diberi offset waktu media,
ditampilkan lewat overlay Flutter pada mpv, GStreamer, dan VLC, lalu dapat
disimpan sebagai SRT. Ini bukan loopback audio desktop atau tap PCM backend;
yang didukung media lokal dan audio stream pertama saja. Pause menahan
pemrosesan; seek dan perubahan media menyesuaikan atau menghentikan sesi.
Pemrosesan model dapat tertinggal dari playback dan memakai CPU/GPU secara
intensif. Auto-start/kondisi PotPlayer, filter VAD/voice emphasis, pemilihan
audio stream aktif, dan pengunduhan engine/model belum tersedia.

## Subtitle Processing Settings (pp. 84–96)

Dialog **Subtitles / Subtitle Settings** (pp. 85–91) menampilkan opsi:

- Output: **Display on Video (TV-OUT)** atau **Display on Overlay/VMR/EVR
  surface**; display engine; font renderer (**Auto**, GDI, FreeType,
  DirectWrite); ASS/SSA style (**Use style defined in subtitle**, override
  default only, override all style, override font face only).
- Abaikan tag HTML: absolute/relative size, font face, font color, all fonts,
  all styles.
- Show subtitles; smooth output; koreksi aspect ratio; override center-to-left
  untuk baris yang diawali `-`; tambah line break; load external font folder;
  process subtitles with online videos; cocokkan nama berkas atau cari semua
  subtitle dalam folder bila tidak ada yang cocok; kapitalisasi CC/TTX; auto
  reload saat file berubah.
- Display bitmap di luar video / text di dalam video; paksa di bawah video;
  override posisi bitmap; tambah/abaikan `<BR>` SMI; adjust SMI time offsets;
  animasi; hapus whitespace kiri/kanan, baris kosong, dan tag/karakter tertentu.
- Max/dynamic texture resolution; skala bitmap; jumlah subtitle pictures untuk
  buffer. Pilihan max texture yang tampak meliputi Auto, Desktop, 384×288,
  512×384, 640×480, 800×600, 960×540, 1024×768, 1280×720, 1280×1024, dan
  1920×1080; dynamic texture Disable/Auto/Enable.

Pada p. 85, screenshot menampilkan output Overlay/VMR/EVR, display engine
default, font rendering GDI, style ASS/SSA dari subtitle, serta Absolute size
dicentang pada **Ignore HTML tag(s)**. Kotak **Show subtitles**, smooth output,
koreksi aspect ratio, center-align override, load external font files, process
subtitles with online videos, load only matching filenames, dan display bitmap
outside video tampak aktif; beberapa pilihan lain tampak tidak aktif. Nilai
yang terlihat: Auto untuk max/dynamic texture, skala bitmap 100%, dan buffer
5. Halaman dropdown memperlihatkan variasi pilihan dan tanda centang yang
berubah; jangan menganggap satu screenshot sebagai konfigurasi default
universal.

## Subtitle Browser, edit, sync, dan save (pp. 7–9, 97–123)

Browser (pp. 8–9, 93–96, 107–123) menampilkan daftar subtitle/cue dengan
timestamp, teks, pilihan beberapa track/bahasa, bidang rentang waktu, preview,
dan toolbar. Tooltip toolbar (pp. 97–104, 108–113) menunjukkan:

- Kurangi/tambah sync 0,5 detik; **Adjust subtitle sync**; reset seluruh sync
  ke posisi terpilih; **Reset sync**; **Find current sync**; **Auto move to
  current sync**.
- Menu subtitle (pp. 104–106); edit subtitles; sisipkan baris di posisi
  terpilih; hapus baris terpilih; play/pause playback.
- Menu saving (pp. 95, 114): terapkan sync dan simpan subtitle/terjemahan,
  termasuk pintasan yang tercatat di bagian **Subtitle Saving**.
- Pages 115–123 memperlihatkan daftar beberapa track, cue yang berubah setelah
  sync, pemilihan baris, penyisipan/penghapusan baris, dan menu saving.

## Perbandingan dengan implementasi Linux `.deb`

**Sudah ada (sebagian dari keseluruhan menu):**

- [`subtitle_controller.dart`](../../lib/features/playback/controller/subtitle_controller.dart)
  memuat satu subtitle manual dengan ekstensi SRT, VTT, ASS, atau SSA pada
  backend mpv; reload, enable/disable, dan combine dua atau lebih SRT/WebVTT
  juga tersedia. External loading dan combining menolak backend selain mpv.
- [`subtitle_settings_modal.dart`](../../lib/features/settings/views/subtitle_settings_modal.dart)
  dan
  [`subtitle_styling_controller.dart`](../../lib/features/settings/controller/subtitle_styling_controller.dart)
  menyimpan pilihan keluarga/ukuran font, posisi, alignment, warna teks/latar,
  dan outline width. UI styling tersedia pada jalur mpv di
  [`video_screen.dart`](../../lib/features/playback/views/video_screen.dart).
- Menu Linux sekarang menampilkan track subtitle yang tersedia dan pilihan
  otomatis pada mpv, serta tindakan sync -0,5/+0,5 detik dan reset pada ketiga
  backend. mpv memakai `sub-delay`; GStreamer memakai properti playbin
  `current-text`/`subtitle-offset`; VLC memakai API libVLC `spu`/`spu_delay`.
  Menu ada di
  [`menu_items.dart`](../../lib/features/settings/views/menu/menu_items.dart),
  dan pengelolaannya di
  [`subtitle_controller.dart`](../../lib/features/playback/controller/subtitle_controller.dart).
  Pilihan otomatis tetap khusus mpv; GStreamer/VLC menampilkan track yang
  dilaporkan backend dan pilihan disable.
- Tab **Loading** pada dialog Subtitle Settings menyediakan mode pencocokan
  otomatis (off, nama file persis, nama serupa/default, semua subtitle dalam
  folder) dan urutan kode bahasa pilihan, disimpan dalam pengaturan aplikasi
  dan diterapkan ke mpv saat membuka item berikutnya. Backend GStreamer/VLC
  tidak mendukung kontrol ini. Folder pencarian tambahan disimpan untuk mpv
  dan ditambahkan ke `sub-file-paths` yang sudah ada; daftar default kosong.
  Opsi **Reload selected subtitle when changed** default nonaktif dan
  memantau file subtitle eksternal yang dimuat manual (termasuk file gabungan)
  selama mpv aktif dan track itu dipilih.
- Shortcut aplikasi yang terkait: load subtitle `Alt+O`, reload `Ctrl+Alt+Y`,
  dan toggle subtitle `H` (konfigurasi default yang dapat di-remap); berbeda
  dari sebagian shortcut PotPlayer pada p. 1.

**Belum ada atau hanya sebagian:**

- Menu **Subtitle Editor** kini mengedit dan menyimpan cue SRT, WebVTT, ASS,
  dan SSA: buka, ubah waktu/teks, tambah/hapus cue, Save, serta Save As.
  Serializer mempertahankan metadata dan field format yang tidak diedit.
  **Subtitle Browser** kini menampilkan cue file secara read-only, mencari teks,
  melompatkan playback ke cue terpilih, dan menyorot cue yang sesuai posisi
  playback. Browser tidak mengganti track subtitle aktif. Pemilihan beberapa
  track, sync per-cue, preview/edit terintegrasi, pilihan encoding, dan save
  subtitle terjemahan masih belum tersedia.
- Pencarian OpenSubtitles by title/language dan hash file lokal serta download
  dengan API key/akun pengguna tersedia, tetapi uploader, provider lain, dan
  UI Browser lengkap belum ada.
- Terjemahan subtitle file SRT/VTT sudah mendukung Microsoft Translator,
  DeepL, Google Translate, LibreTranslate, LM Studio, Yandex Cloud, dan endpoint
  LibreTranslate-compatible manual. Papago tidak tersedia karena API-nya
  dihentikan. Terjemahan ASS/SSA dan otomatis/real-time belum ada.
- Transkripsi file mendukung whisper.cpp, CLI lokal kustom, dan OpenAI Whisper
  dengan ekstraksi ffmpeg; daftar model/bahasa sekarang dropdown. Transkripsi
  real-time memakai potongan dari file lokal serta overlay lintas-backend;
  keterbatasannya dan fitur PotPlayer yang masih hilang dijelaskan pada bagian
  di atas. Model/binary lokal harus disediakan sendiri.
- Auto-load filename mode, preferensi bahasa, folder pencarian tambahan, dan
  auto-reload file eksternal yang dimuat manual kini tersedia untuk mpv.
  Pemuatan ulang otomatis subtitle yang ditemukan mpv sendiri, pilihan
  encoding, dan dukungan folder/reload untuk GStreamer/VLC belum tersedia.
- Style aplikasi memiliki font size default 20, posisi 0/0, putih, latar hitam
  semi-transparan, outline hitam 1.5, dan center alignment di model
  [`subtitle_settings.dart`](../../lib/features/settings/models/subtitle_settings.dart).
  Itu bukan default angka yang ditampilkan screenshot PotPlayer.
- Pemrosesan SMI/HTML, auto-load folder, preference bahasa/prioritas dan
  pemrosesan ASS/SSA lanjutan belum dipaparkan melalui UI aplikasi.

**Padanan Linux untuk API output Windows:** aplikasi sudah memakai Flutter
untuk UI/teks, serta mpv, GStreamer, atau VLC untuk decode dan output video.
Pemilihan TV/HDMI/DisplayPort dikelola Display Settings desktop/compositor;
aplikasi tidak mengubah mode DRM/KMS/XRandR/Wayland. Ini memberi fungsi setara
untuk penggunaan sehari-hari, bukan implementasi API Windows yang sama.
Subtitle eksternal dan preferensi auto-load saat ini masih dibatasi ke mpv;
jangan mengubah alur pemuatan yang ada tanpa kebutuhan dan uji backend
tersendiri.

## Paket dan dependensi

OpenSubtitles dan terjemahan tidak menambah dependensi apt: `.deb` sudah
mencakup `libsecret-tools` (paket apt `libsecret-tools`) untuk integrasi keyring.
Dart package `http` versi 1.2.2 dipromosikan dari dependensi transitif yang
sudah terkunci menjadi dependensi langsung; tidak ada paket apt yang sesuai.
Paket `.deb` sudah mencantumkan `libmpv2`, `libgstreamer1.0-0`, paket plugin
GStreamer, `libvlc5`, dan `vlc` di
[`dist/deb/DEBIAN/control`](../../dist/deb/DEBIAN/control). Implementasi
subtitle yang memakai backend yang ada harus tetap menggunakan batas capability
masing-masing. Transkripsi menambahkan `ffmpeg` sebagai dependensi wajib `.deb`
(paket apt `ffmpeg`) untuk ekstraksi audio. whisper.cpp tidak dipaketkan; tidak
ada paket apt whisper.cpp yang dipasang otomatis.
