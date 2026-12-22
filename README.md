# NoirUI v2.0

Flat minimal Roblox Luau UI library (monokrom hitam-putih, border tipis, Lucide `ImageLabel` icons, mobile-friendly).

## File di Repository

- `NoirUI.luau` — library utama (production)
- `template_NoirUI.luau` — template siap pakai
- `preview_NoirUI.luau` — showcase / preview semua komponen (tab `Components`)
- `Icons.luau` — daftar 113 icon Lucide terverifikasi
- `bg_v1.jpg` — aset background default area `Content`

## Pemakaian Produksi

```lua
local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "Clipper Hub",
	SubTitle = "v2.0",
	ToggleKey = Enum.KeyCode.RightShift,
	StatsHUD = true,
})

local Main = Window:CreateTab("Main", "script")
Main:AddLabel("Features")
Main:AddSettingToggle({
	Title = "Example Feature",
	Desc = "Consistent 56px card with icon & description",
	Icon = "cpu",
	Default = false,
	Flag = "ExampleFeature",
	Callback = function(state)
		Window:Notify("Toggle", "State: " .. tostring(state), 2)
	end,
})
```

Template siap pakai:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/template_NoirUI.luau"))()
```

Preview semua komponen:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/preview_NoirUI.luau"))()
```

## API Reference

### `NoirUI:CreateWindow(config)`
- `Title` (`string`) — default `"NoirUI"`
- `SubTitle` (`string`) — default `"v2.0"`
- `Icon` (`string`) — default logo Clipper Hub (`rbxassetid://102269948329032`)
- `ToggleKey` (`Enum.KeyCode`, opsional) — shortcut PC buka/tutup window
- `StatsHUD` (`boolean`, default `true`) — Watermark HUD monokrom di belakang window (`ZIndex = 1`, `FPS • ms` di atas, `discord.gg/LangClipper` di bawah, ikon `activity`, auto-width, drag-only)
- `PresenceUrl` (`string|false`, opsional) — default `https://clipperhub-loader.vercel.app/api/presence` (polling tiap `60s`); isi `false` atau `""` untuk mematikan
- `PeerAlertText` (`string`, opsional) — teks peringatan merah di bawah link Discord saat terdeteksi (default `"Same script detected in server"`)
- `BackgroundImage` (`string|false`, opsional) — default `bg_v1.jpg` via `getcustomasset` (khusus area `Content`, sidebar & topbar tetap solid); isi `false` atau `""` untuk mematikan
- `BackgroundImageTransparency` (`number`, default `0.42`)
- `DefaultTabs` (`boolean`, default `true`) — tab bawaan dengan urutan terkunci:
  1. `Community` (Header + Discord & YouTube card)
  2. `Home` (Hero profile + nama game, 2×2 Bento `PLAYERS`/`EXECUTOR`/`SESSION`/`ACCOUNT`, + `Rejoin`/`Server Hop`)
  3. Tab fitur buatanmu (`Window:CreateTab(...)`) selalu masuk di tengah
  4. `Settings` (selalu paling bawah: `Show Stats HUD`, `Lock Floating Button`, `Anti-AFK`, reversible `FPS Boost`)
- `DiscordUrl` (`string`, opsional) — default `https://discord.gg/qvbU2m8Bvk`
- `YouTubeUrl` (`string`, opsional) — default `https://youtube.com/@lang-clipper`

Method & properti pada `Window`:
- `Window:GetTab(name)` — ambil `Elements` tab yang sudah ada
- `Window:Toggle(state?)` — buka/tutup window lewat tombol floating `10px` (selalu tampil)
- `Window:SetMinimized(state)` — minimize / restore window
- `Window:SetSidebarCollapsed(bool)` — buka/tutup sidebar
- `Window:CreateStatsHUD(opts?)` / `Window:SetStatsHUDVisible(bool)` — kelola Watermark HUD
- `Window:SetPeerDetected(bool, text?)` — tampilkan/sembunyikan teks peringatan merah di bawah link Discord
- `Window:Dialog({ Title, Desc, ConfirmText?, CancelText?, OnConfirm?, OnCancel? })` — modal konfirmasi monokrom
- `Window:SetBackgroundImage(source, transparency?)` — ganti/hapus background `Content`
- `Window:EditOpenButton({ Enabled?, Draggable?, Icon?, Position?, Size? })` — atur tombol floating
- `Window:Notify(title, text, duration?)` — tampilkan notifikasi
- `Window:Destroy()` — tutup GUI & disconnect semua listener

### `Window:CreateTab(name, iconKey)`
Semua kontrol & input konsisten **tinggi `56px`**, `corner(10)`, `CARD_TRANSPARENCY = 0.28`, dan mendukung format tabel `{ Title, Desc, Icon, ... }`:
- `AddLabel(text)`
- `AddHeaderCard({ Title, SubTitle, Icon })`
- `AddSocialCard({ Title, SubTitle, Icon, Link, ButtonText })`
- `AddProfileCard({ ShowGame? })`
- `AddStatRow(tiles, height?)`
- `AddActionRow(actions)`
- `AddSettingToggle({ Title, Desc, Icon, Default, Callback, Flag })`
- `AddButton(titleOrCfg, callback?)`
- `AddToggle(text, default, callback, flag)`
- `AddSlider(text, min, max, default, callback, flag)`
- `AddDropdown(titleOrCfg, options?, default?, callback?, flag?)` — inline accordion card
- `AddMultiDropdown(titleOrCfg, options?, defaultList?, callback?, flag?)` — multi-select inline accordion card
- `AddSection(titleOrCfg)` — grup card buka/tutup (`sec:Add(function(s) ... end)`)
- `AddInput(titleOrCfg, placeholder?, callback?, flag?)` — text clipping aman (no overflow)
- `AddKeybind(titleOrCfg, default?, callback?, flag?)`
- `AddColorPicker(titleOrCfg, default?, callback?, flag?)` — inline accordion card + Touch support

### Icon Keys (113 Verified Lucide `ImageLabel` — lihat [Icons.luau](Icons.luau))
`"home"`, `"community"`, `"users"`, `"player"`, `"visual"`, `"settings"`, `"script"`, `"misc"`, `"combat"`, `"world"`, `"close"`, `"minimize"`, `"search"`, `"collapse"`, `"expand"`, `"down"`, `"check"`, `"copy"`, `"link"`, `"discord"`, `"youtube"`, `"external"`, `"activity"`, `"gauge"`, `"refresh"`, `"server"`, `"wifi"`, `"clock"`, `"lock"`, `"shield"`, `"cpu"`, `"flame"`, `"egg"`, `"gift"`, `"save"`, `"folder"`, `"rotate"`, `"package"`, `"star"`, `"trophy"`, `"alertTriangle"`, `"anchor"`, `"archive"`, `"award"`, `"axe"`, `"barChart"`, `"bell"`, `"bomb"`, `"bookmark"`, `"bot"`, `"box"`, `"bug"`, `"calendar"`, `"camera"`, `"car"`, `"cloud"`, `"code"`, `"coins"`, `"compass"`, `"crosshair"`, `"crown"`, `"database"`, `"dollar"`, `"download"`, `"filter"`, `"flag"`, `"gamepad"`, `"gem"`, `"ghost"`, `"grid"`, `"hammer"`, `"heart"`, `"help"`, `"hourglass"`, `"image"`, `"info"`, `"key"`, `"list"`, `"logOut"`, `"magnet"`, `"mail"`, `"map"`, `"mapPin"`, `"menu"`, `"moon"`, `"mountain"`, `"music"`, `"navigation"`, `"pieChart"`, `"plane"`, `"plus"`, `"power"`, `"rocket"`, `"send"`, `"share"`, `"shoppingBag"`, `"shoppingCart"`, `"skull"`, `"sliders"`, `"snowflake"`, `"sun"`, `"target"`, `"terminal"`, `"timer"`, `"trash"`, `"trees"`, `"trendingUp"`, `"unlock"`, `"upload"`, `"volume"`, `"wallet"`, `"wind"`, `"wrench"`
