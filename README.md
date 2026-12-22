# NoirUI

Custom Roblox UI library dengan tema monokrom (hitam-putih minimal).

## File di Repository

- `NoirUI.luau` — versi library utama saat ini
- `NoirUI_v3.luau` — versi v3 dengan Splash, Activity Monitor, Section container, dan sistem Icon/Glyph
- `template_NoirUI.luau` — template siap pakai untuk membuat script baru dengan NoirUI

## Pemakaian Dasar

```lua
local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI_v3.luau"))()

local Window = NoirUI:CreateWindow({
	Title = "ClipperHub",
	SubTitle = "Noir Theme",
	Icon = "home",
})

local MainTab = Window:CreateTab({ Name = "Main", Icon = "home" })
local Section = MainTab:AddSection("Aksi Utama")

Section:AddButton({
	Title = "Jalankan Script",
	Icon = "play",
	Callback = function()
		NoirUI:Notify({
			Title = "Berhasil",
			Content = "Script sudah dijalankan.",
			Icon = "bolt",
			Duration = 3,
		})
	end,
})
```

Lihat [template_NoirUI.luau](template_NoirUI.luau) untuk contoh lengkap (termasuk Splash screen, Toggle, Slider, Dropdown, Label, dan Activity Monitor).

## API Reference (`NoirUI_v3.luau`)

### `NoirUI:Splash(opts)`
Menampilkan splash screen sebelum window utama dibuat.
- `Title` (`string`) — judul splash
- `SubTitle` (`string`) — subjudul
- `Duration` (`number`) — durasi tampil (detik)
- `OnComplete` (`function`) — callback setelah splash selesai

### `NoirUI:CreateWindow(opts)`
Membuat window utama (draggable, tombol minimize & close).
- `Title` (`string`)
- `SubTitle` (`string`, opsional)
- `Icon` (`string`, opsional)

### `Window:CreateTab(opts)`
Membuat tab baru di sidebar.
- `Name` (`string`)
- `Icon` (`string`, opsional)

### `Tab:AddSection(title)`
Membuat section di dalam tab. Mengembalikan objek section yang mendukung komponen berikut:
- `Section:AddButton({ Title, Icon?, Callback? })`
- `Section:AddToggle({ Title, Icon?, Default?, Callback? })` — mengembalikan `{ Set(v), Get() }`
- `Section:AddSlider({ Title, Min?, Max?, Default?, Step?, Callback? })` — mengembalikan `{ Set(v), Get() }`
- `Section:AddDropdown({ Title, Items?, Default?, Callback? })` — mengembalikan `{ Set(v), Get() }`
- `Section:AddLabel(text)`

### `NoirUI:Notify(opts)`
Menampilkan notifikasi di pojok kanan bawah.
- `Title` (`string`)
- `Content` (`string`)
- `Icon` (`string`, opsional)
- `Duration` (`number`, default `4`)

### `NoirUI:CreateActivityMonitor(opts)`
Menampilkan floating monitor (FPS + Ping). Mengembalikan objek dengan method `.Destroy()`.

## Daftar Icon & Glyph (`NoirUI_v3.luau`)

- **Asset Roblox (`ImageLabel`)**: `"home"`, `"settings"`, `"play"`, `"close"`, `"minus"`, `"chevronDown"`, `"search"`, `"chat"`, `"backpack"`, `"report"`, `"friends"`, `"leaderboard"`
- **Glyph Unicode**: `"activity"`, `"gauge"`, `"wifi"`, `"bolt"`, `"shield"`, `"info"`, `"dot"`
