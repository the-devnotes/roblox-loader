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
| SWSA | `https://clipperhub-loader.vercel.app/script/SWSA` | `scripts/SWSA.lua` |

Contoh:

```lua
loadstring(game:HttpGet("https://clipperhub-loader.vercel.app/script/BikeForEgg"))()
```

Browser yang buka `/script/<Nama>` tetap di-redirect ke `/`.

### Script di-encode

File di `scripts/` bukan source plain, tapi payload ter-encode: custom base64 + transform + RC4 + checksum, lalu `loadstring` di dalam file itu sendiri. Hasilnya tetap Lua biasa yang bisa dijalankan executor Roblox, tapi isinya tidak terbaca langsung.

Encoder: `tools/encode_lua.cpp` (C++17). Source plain tetap ada di `the-devnotes/game`.

```sh
g++ -O2 -std=c++17 -o tools/encode_lua tools/encode_lua.cpp
tools/encode_lua plain.lua scripts/Nama.lua
```

### Sync dari repo game

Sumber script tetap `the-devnotes/game` (plain). Setelah script di sana berubah, jalankan:

```sh
sh sync-scripts.sh
git add -A && git commit -m "Encode scripts from game repo" && git push origin main
```

`sync-scripts.sh` mengunduh source plain, lalu otomatis encode ke `scripts/` (binary encoder di-compile kalau belum ada). Vercel auto-deploy, URL yang sama langsung menyajikan versi baru.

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

Deteksi memakai **GameId / UniverseId saja** (`game.GameId`), PlaceId tidak dipakai:

```lua
local games = {
    {
        gameId = 123456789,
        name = "Nama Game",
        script = BASE_URL .. "/script/NamaGame",
    },
}
```

GameId bisa dilihat dari PlaceId lewat endpoint:
`https://apis.roblox.com/universes/v1/places/<PlaceId>/universe`

Contoh:
```
74023858073178  -> 10766620257  (Bike For Egg)
140253094277462 -> 10769776100  (Steal an Entity Egg!)
120219252362013 -> 10766972131  (Throw Food For Animals)
120413462077800 -> 10776408857  (Steal with Spider Arms)
```

Execute `loader.lua` lewat executor (atau pakai loadstring hosted di atas).

## Perilaku

- GameId tidak cocok → pesan "Game ini tidak support. GameId: <id>".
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
- Obfuscation ini menaikkan usaha reverse engineering, bukan proteksi kriptografis: decoder-nya ikut terkirim ke client.
