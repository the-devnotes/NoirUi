# NoirUI

Custom Roblox UI library dengan tema monokrom (hitam-putih minimal).

## File di Repository

- `NoirUI.luau` — library utama (v3: Splash, Activity Monitor, Section container, dan sistem Icon/Glyph)
- `template_NoirUI.luau` — template siap pakai untuk membuat script baru dengan NoirUI

## Pemakaian Dasar

```lua
local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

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

## Cara Pakai Template

1. Buka atau salin isi [template_NoirUI.luau](template_NoirUI.luau) ke script Roblox kamu.
2. Pastikan URL `loadstring` mengarah ke `NoirUI.luau`:
   ```lua
   local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()
   ```
3. Ubah judul/subjudul pada `NoirUI:Splash(...)` dan `NoirUI:CreateWindow(...)` sesuai kebutuhan.
4. Tambahkan atau ubah komponen (`AddButton`, `AddToggle`, `AddSlider`, `AddDropdown`, `AddLabel`) di antara komentar `ISI SCRIPT KAMU DI SINI` dan `AKHIR BAGIAN SCRIPT KAMU`.
5. Untuk `Icon`, gunakan hanya key yang ada di daftar Icon & Glyph di bawah agar ikon tampil dengan benar.

## API Reference (`NoirUI.luau`)

### `NoirUI:Splash(opts)`
Menampilkan splash screen sebelum window utama dibuat.
- `Title` (`string`) — judul splash
- `SubTitle` (`string`) — subjudul
- `Duration` (`number`) — durasi tampil (detik)
- `OnComplete` (`function`) — callback setelah splash selesai

### `NoirUI:CreateWindow(opts)`
Membuat window utama (responsif mobile/desktop, draggable, sidebar buka/tutup terpisah dari area konten, minimize ke floating icon & close).
- `Title` (`string`)
- `SubTitle` (`string`, opsional)
- `Icon` (`string`, opsional — default logo Clipper Hub `rbxassetid://102269948329032`)
- `Size` (`UDim2`, opsional — otomatis responsif jika tidak diisi)
- `SidebarOpen` (`boolean`, default `true` — state awal sidebar)
- `BackgroundImage` (`string|false`, opsional — default `bg_v1.jpg` dari repo via `getcustomasset`, mendukung `rbxassetid://...` atau URL `http(s)://...`; isi `false` atau `""` untuk mematikan. Hanya mengisi area konten/section, **sidebar tidak ikut terkena gambar**)
- `BackgroundImageTransparency` (`number`, default `0.42`)
- `ToggleKey` (`Enum.KeyCode`, opsional — shortcut PC untuk buka/tutup window, mis. `Enum.KeyCode.RightShift`)

Method & properti tambahan pada `Window`:
- `Window:SetVisible(bool)` — tampilkan / sembunyikan window utama
- `Window:Toggle()` — toggle buka/tutup window utama
- `Window:SetSidebarOpen(bool)` — buka / tutup sidebar
- `Window:ToggleSidebar()` — toggle buka/tutup sidebar
- `Window:SetBackgroundImage(assetId, transparency?)` — ganti / hapus gambar background area konten
- `Window:EditOpenButton(opts)` — kustomisasi tombol floating icon-only (`44×44`, drag-vs-tap threshold `10px`):
  - `Icon` (`string`)
  - `Size` (`UDim2`)
  - `Position` (`UDim2`)
  - `CornerRadius` (`UDim`)
  - `StrokeThickness` (`number`)
  - `Draggable` (`boolean`)
  - `Enabled` (`boolean`)
- `Window.OpenButton` — referensi `TextButton` floating
- `Window.Sidebar` — referensi `Frame` sidebar
- `Window.BackgroundImage` — referensi `ImageLabel` background area konten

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

## Daftar Icon & Glyph (`NoirUI.luau`)

- **Default Window & Floating Icon**: `rbxassetid://102269948329032` (Clipper Hub logo)
- **Custom Asset (`ImageLabel`)**: mendukung string `rbxassetid://...` dan `rbxasset://...` langsung
- **Asset Roblox (`ImageLabel`)**: `"home"`, `"settings"`, `"close"`, `"search"`, `"chat"`, `"backpack"`, `"report"`, `"friends"`, `"leaderboard"`
- **Glyph Unicode**: `"activity"`, `"gauge"`, `"wifi"`, `"bolt"`, `"shield"`, `"info"`, `"dot"`, `"menu"`, `"play"`, `"minus"`, `"chevronDown"`
