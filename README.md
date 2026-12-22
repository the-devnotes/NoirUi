# NoirUI v2

Flat minimal Roblox UI library (hitam-putih, border tipis, clean).

## File di Repository

- `NoirUI.luau` — library utama NoirUI v2
- `template_NoirUI.luau` — template siap pakai
- `preview_NoirUI.luau` — showcase / preview semua komponen (tab `Components`)
- `bg_v1.jpg` — aset background

## Pemakaian Dasar

```lua
local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "Clipper Hub",
	SubTitle = "v2.0",
	ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:CreateTab("Home", "home")
Home:AddLabel("Welcome")
Home:AddButton("Say Hello", function()
	Window:Notify("Hai!", "Button berhasil ditekan.", 3)
end)
```

Lihat [template_NoirUI.luau](template_NoirUI.luau) untuk contoh lengkap semua komponen.

## API Reference

### `NoirUI:CreateWindow(config)`
- `Title` (`string`) — default `"NoirUI"`
- `SubTitle` (`string`) — default `"v2.0"`
- `Icon` (`string`) — default logo Clipper Hub (`rbxassetid://102269948329032`)
- `ToggleKey` (`Enum.KeyCode`, opsional) — shortcut PC buka/tutup window
- `DefaultTabs` (`boolean`, default `true`) — otomatis membuat tab bawaan dengan urutan terkunci: `Community` (1, header + Discord & YouTube card), `Home` (2, Hero profile + nama game, 2×2 Bento `PLAYERS`/`EXECUTOR`/`SESSION`/`ACCOUNT`, + `Rejoin`/`Server Hop`), tab baru selalu di tengah, dan `Settings` selalu paling bawah (`Show Stats HUD`, `Lock Floating Button`, `Anti-AFK`, `FPS Boost`)
- `StatsHUD` (`boolean`, default `true`) — menampilkan Watermark HUD monokrom `190×48` dengan ikon `activity` (`discord.gg/LangClipper`, FPS & Ping, drag-only)
- `BackgroundImage` (`string|false`, opsional) — default `bg_v1.jpg` dari repo via `getcustomasset` (hanya di area konten, **sidebar & topbar tetap bersih**); isi `false` atau `""` untuk mematikan
- `BackgroundImageTransparency` (`number`, default `0.42`)
- `DiscordUrl` (`string`, opsional) — default `https://discord.gg/qvbU2m8Bvk`
- `YouTubeUrl` (`string`, opsional) — default `https://youtube.com/@lang-clipper`

Method & properti pada `Window`:
- `Window:GetTab(name)` — ambil `Elements` dari tab yang sudah ada (termasuk `Community`, `Home`, `Settings`)
- `Window:Toggle(state?)` — buka/tutup window ke floating icon
- `Window:SetMinimized(state)` — minimize / restore window
- `Window:SetSidebarCollapsed(bool)` — buka/tutup sidebar
- `Window:CreateStatsHUD(opts?)` — buat Watermark HUD monokrom `190×48` (`opts.Title`, `opts.Position`)
- `Window:SetStatsHUDVisible(bool)` — tampilkan/sembunyikan Watermark HUD
- `Window:EditOpenButton({ Enabled?, Draggable?, Icon?, Position?, Size? })` — atur tombol floating bulat
- `Window:Notify(title, text, duration?)` — tampilkan notifikasi
- `Window:Destroy()` — tutup & bersihkan koneksi

### `Window:CreateTab(name, iconKey)`
Mengembalikan `Elements` dengan builder:
- `AddHeaderCard({ Title, SubTitle, Icon })`
- `AddSocialCard({ Title, SubTitle, Icon, Link, ButtonText })`
- `AddProfileCard({ ShowGame? })`
- `AddStatRow(tiles, height?)` — mengembalikan `{ [i] = { Set(val) } }`
- `AddActionRow(actions)`
- `AddLabel(text)`
- `AddButton(text, callback)`
- `AddSettingToggle({ Title, Desc, Icon, Default, Callback, Flag })`
- `AddToggle(text, default, callback, flag)`
- `AddSlider(text, min, max, default, callback, flag)`
- `AddDropdown(text, options, default, callback, flag)`
- `AddInput(text, placeholder, callback, flag)`
- `AddKeybind(text, default, callback, flag)`
- `AddColorPicker(text, default, callback, flag)`

### Icon Keys (Lucide `ImageLabel`)
`"community"`, `"users"`, `"home"`, `"player"`, `"visual"`, `"settings"`, `"script"`, `"misc"`, `"combat"`, `"world"`, `"close"`, `"minimize"`, `"search"`, `"collapse"`, `"expand"`, `"down"`, `"check"`, `"copy"`, `"link"`, `"discord"`, `"youtube"`, `"external"`, `"activity"`, `"gauge"`, `"refresh"`, `"server"`, `"wifi"`, `"clock"`, `"lock"`, `"shield"`, `"cpu"`, `"flame"`
