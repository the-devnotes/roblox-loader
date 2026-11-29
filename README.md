# ClipperHub Loader

File utama: `loader.lua`

## Loader hosted

Versi yang sudah di-deploy bisa dipanggil langsung:

```lua
loadstring(game:HttpGet("https://clipperhub-loader.vercel.app/loader.lua"))()
```

- GitHub: `the-devnotes/roblox-loader` (public, branch `main`)
- Vercel: project `clipperhub-loader`, static (tanpa build)
- Setiap push ke `main` otomatis di-deploy ulang
- Dibuka di browser → redirect 307 ke `/` (404 selama belum ada `index.html`); executor tetap menerima source Lua karena `Accept`-nya bukan `text/html`

## Base URL script (pendek)

`/script/<Nama>` di-rewrite ke file statis `scripts/<Nama>.lua` di repo ini — **tidak lewat `raw.githubusercontent.com`**, jadi update langsung ikut deploy Vercel (cache 60 detik).

| Game | URL pendek | File |
| --- | --- | --- |
| BikeForEgg | `https://clipperhub-loader.vercel.app/script/BikeForEgg` | `scripts/BikeForEgg.lua` |
| StealAnEggEntity | `https://clipperhub-loader.vercel.app/script/StealAnEggEntity` | `scripts/StealAnEggEntity.lua` |
| ThrowForAnimals | `https://clipperhub-loader.vercel.app/script/ThrowForAnimals` | `scripts/ThrowForAnimals.lua` |

Contoh:

```lua
loadstring(game:HttpGet("https://clipperhub-loader.vercel.app/script/BikeForEgg"))()
```

Browser yang buka `/script/<Nama>` tetap di-redirect ke `/`.

### Sync dari repo game

Sumber script tetap `the-devnotes/game`. Setelah script di sana berubah, jalankan:

```sh
sh sync-scripts.sh
git add -A && git commit -m "Sync scripts from game repo" && git push origin main
```

Vercel auto-deploy, URL yang sama langsung menyajikan versi baru.

## Deploy / update ke Vercel

1. Edit `loader.lua` di repo ini, lalu commit & push ke `main`.
2. Di Vercel, import repo `the-devnotes/roblox-loader` dengan pengaturan:
   - Project Name: `clipperhub-loader`
   - Framework: **Other / Static**
   - Build Command: kosong
   - Output Directory: `.` (root repo)
   - Root Directory: `/`
3. Setelah deploy, cek `https://clipperhub-loader.vercel.app/loader.lua` — harus menampilkan source loader.
4. Kalau ganti domain/project, update URL di contoh loadstring di atas.

`vercel.json` sudah mengatur `Content-Type: text/plain` dan cache 60 detik untuk `/loader.lua` dan `/script/<Nama>`.

## Cara pakai (konfigurasi loader)

Tiap game cukup isi PlaceId, nama, dan link script:

```lua
local games = {
    {
        ids = { 123456789 },
        name = "Nama Game",
        script = "https://clipperhub-loader.vercel.app/script/NamaGame",
    },
}
```

PlaceId terlihat di URL: `roblox.com/games/123456789/Nama-Game`.

Satu script bisa dipakai untuk beberapa PlaceId:

```lua
{
    ids = { 123456789, 987654321 },
    name = "Nama Game",
    script = "https://clipperhub-loader.vercel.app/script/NamaGame",
},
```

Link boleh langsung `raw.githubusercontent.com`, atau link `github.com/USER/REPO/blob/...` — loader otomatis mengubahnya ke raw.

Execute `loader.lua` lewat executor (atau pakai loadstring hosted di atas).

## Perilaku

- PlaceId/GameId tidak cocok → pesan "Game ini tidak support".
- Cocok → script diambil dari link, lalu dijalankan dengan `loadstring` + `pcall`.
- Gagal ambil/compile/jalan → pesan error lewat `warn` + notifikasi.

## Konfigurasi

```lua
local CONFIG = {
    name = "ClipperHub",
    notify = true,
    icon = "rbxassetid://139596267825162",
}
```

Set `notify = false` untuk mematikan notifikasi. Kosongkan `icon` untuk notifikasi tanpa logo.

## Catatan

- Link GitHub script harus bisa diakses tanpa login. Kalau repo private, raw link butuh token dan token itu akan terlihat di loader.
- `legacy/Loader.lua` adalah arsip loader lama (v9.5, script tertanam) dan tidak dipakai oleh loader hosted.
