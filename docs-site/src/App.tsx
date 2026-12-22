import { useState } from "react";
import {
  Activity,
  Check,
  ChevronDown,
  ChevronRight,
  Cpu,
  Download,
  ExternalLink,
  Home,
  Layers,
  Lock,
  Settings,
  Shield,
  Users,
} from "lucide-react";
import { Badge } from "./components/ui/badge";
import { Button } from "./components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "./components/ui/card";
import { CodeBlock } from "./components/CodeBlock";
import { cn } from "./lib/utils";

const LOADSTRING_CODE = `local NoirUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/the-devnotes/NoirUi/master/NoirUI.luau"))()

local Window = NoirUI:CreateWindow({
\tTitle = "Clipper Hub",
\tSubTitle = "v2.1.1",
\tToggleKey = Enum.KeyCode.RightShift,
\tStatsHUD = true,
})`;

const COMPONENT_CODE = `local Main = Window:CreateTab("Main", "script")

Main:AddSettingToggle({
\tTitle = "Auto Farm",
\tDesc = "Standard 56px card with icon & description",
\tIcon = "cpu",
\tDefault = false,
\tFlag = "AutoFarm",
\tCallback = function(state)
\t\tWindow:Notify("Auto Farm", tostring(state), 2)
\tend,
})

Main:AddDropdown({
\tTitle = "Mode",
\tDesc = "Inline expanding accordion selector",
\tIcon = "misc",
\tOptions = { "Balanced", "Performance", "Minimal" },
\tDefault = "Balanced",
\tCallback = function(val)
\t\tprint(val)
\tend,
})

local Sec = Main:AddSection({
\tTitle = "Advanced",
\tDesc = "Collapsible 56px card group",
\tIcon = "settings",
\tDefaultOpen = false,
})
Sec:Add(function(s)
\ts:AddMultiDropdown({
\t\tTitle = "Filters",
\t\tDesc = "Select multiple items inline",
\t\tIcon = "script",
\t\tOptions = { "Common", "Rare", "Epic", "Legendary" },
\t\tDefault = { "Rare" },
\t})
end)`;

const ICON_KEYS = [
  "home", "community", "users", "player", "visual", "settings",
  "script", "misc", "combat", "world", "close", "minimize",
  "search", "collapse", "expand", "down", "check", "copy",
  "link", "discord", "youtube", "external", "activity", "gauge",
  "refresh", "server", "wifi", "clock", "lock", "shield",
  "cpu", "flame", "egg", "gift", "save", "folder",
  "rotate", "package", "star", "trophy", "alertTriangle", "anchor",
  "archive", "award", "axe", "barChart", "bell", "bomb",
  "bookmark", "bot", "box", "bug", "calendar", "camera",
  "car", "cloud", "code", "coins", "compass", "crosshair",
  "crown", "database", "dollar", "download", "filter", "flag",
  "gamepad", "gem", "ghost", "grid", "hammer", "heart",
  "help", "hourglass", "image", "info", "key", "list",
  "logOut", "magnet", "mail", "map", "mapPin", "menu",
  "moon", "mountain", "music", "navigation", "pieChart", "plane",
  "plus", "power", "rocket", "send", "share", "shoppingBag",
  "shoppingCart", "skull", "sliders", "snowflake", "sun", "target",
  "terminal", "timer", "trash", "trees", "trendingUp", "unlock",
  "upload", "volume", "wallet", "wind", "wrench",
];

const API_ITEMS = [
  { name: "CreateWindow(config)", desc: "Creates responsive window, locked default tabs, StatsHUD, and 10px floating button." },
  { name: "CreateTab(name, iconKey)", desc: "Adds a tab between Home and Settings (Community=1, Home=2, Settings=9999)." },
  { name: "GetTab(name)", desc: "Returns Elements builder for an existing tab (e.g. Community, Home, Settings)." },
  { name: "SetMinimized(state) / Toggle()", desc: "Toggles window visibility while keeping the 10px floating button always visible." },
  { name: "SetSidebarCollapsed(bool)", desc: "Expands or collapses the icon-centered scrollable sidebar." },
  { name: "SetStatsHUDVisible(bool)", desc: "Shows or hides the StatsHUD watermark behind the window (ZIndex = 1)." },
  { name: "SetPeerDetected(bool, text?)", desc: "Displays or hides the red peer warning below discord.gg/LangClipper." },
  { name: "SetBackgroundImage(src, trans?)", desc: "Sets or clears the Content-only background image (Sidebar stays solid)." },
  { name: "Dialog(opts)", desc: "Opens a monochrome confirmation modal overlay inside Main." },
  { name: "Notify(title, text, duration?)", desc: "Shows a bottom-right toast notification." },
  { name: "Destroy()", desc: "Destroys the ScreenGui and disconnects all registered listeners." },
];

type PreviewTab = "Community" | "Home" | "Settings";

export default function App() {
  const [activeTab, setActiveTab] = useState<PreviewTab>("Settings");
  const [hudVisible, setHudVisible] = useState(true);
  const [peerDetected, setPeerDetected] = useState(false);
  const [lockFloating, setLockFloating] = useState(false);
  const [antiAfk, setAntiAfk] = useState(true);
  const [fpsBoost, setFpsBoost] = useState(false);
  const [dropdownOpen, setDropdownOpen] = useState(false);
  const [selectedMode, setSelectedMode] = useState("Balanced");
  const [sectionOpen, setSectionOpen] = useState(false);

  return (
    <div className="min-h-screen bg-[#0a0a0b] text-zinc-100">
      <header className="sticky top-0 z-30 border-b border-white/10 bg-[#0a0a0b]/85 backdrop-blur">
        <div className="mx-auto flex h-14 max-w-5xl items-center justify-between px-4 sm:px-6">
          <div className="flex items-center gap-2.5">
            <div className="flex h-7 w-7 items-center justify-center rounded-lg border border-white/15 bg-zinc-900">
              <Layers className="h-4 w-4 text-zinc-100" />
            </div>
            <span className="text-sm font-semibold tracking-tight">NoirUI</span>
            <Badge variant="subtle">v2.1.1</Badge>
          </div>
          <nav className="flex items-center gap-2">
            <a
              href="https://github.com/the-devnotes/NoirUi/releases/latest"
              target="_blank"
              rel="noreferrer"
            >
              <Button variant="secondary" size="sm">
                <Download className="h-3.5 w-3.5" />
                Release
              </Button>
            </a>
            <a
              href="https://github.com/the-devnotes/NoirUi"
              target="_blank"
              rel="noreferrer"
            >
              <Button variant="ghost" size="sm">
                GitHub
                <ExternalLink className="h-3.5 w-3.5" />
              </Button>
            </a>
          </nav>
        </div>
      </header>

      <main className="mx-auto max-w-5xl space-y-14 px-4 py-12 sm:px-6">
        <section className="space-y-6">
          <div className="space-y-3">
            <Badge variant="success">
              <span className="h-1.5 w-1.5 rounded-full bg-emerald-400" />
              Production Ready
            </Badge>
            <h1 className="text-3xl font-bold tracking-tight sm:text-4xl">
              Flat Minimal Roblox UI Library
            </h1>
            <p className="max-w-2xl text-sm leading-relaxed text-zinc-400 sm:text-base">
              Monochrome dark interface inspired by Apple &amp; shadcn/ui. Built
              with verified Lucide icons, consistent 56px card components,
              collapsible scrollable sidebar, Content-only background support,
              and a lightweight activity watermark HUD.
            </p>
          </div>
          <div className="flex flex-wrap gap-2.5">
            <a href="#install">
              <Button>Get Started</Button>
            </a>
            <a
              href="https://raw.githubusercontent.com/the-devnotes/NoirUi/master/template_NoirUI.luau"
              target="_blank"
              rel="noreferrer"
            >
              <Button variant="secondary">View Template</Button>
            </a>
            <a
              href="https://raw.githubusercontent.com/the-devnotes/NoirUi/master/preview_NoirUI.luau"
              target="_blank"
              rel="noreferrer"
            >
              <Button variant="ghost">Component Preview Script</Button>
            </a>
          </div>
        </section>

        <section className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="text-lg font-semibold tracking-tight">
                Interactive Preview
              </h2>
              <p className="text-xs text-zinc-400">
                Try the built-in tabs, StatsHUD watermark, and uniform 56px
                cards.
              </p>
            </div>
            <div className="flex items-center gap-2">
              <Button
                variant={peerDetected ? "default" : "secondary"}
                size="sm"
                onClick={() => setPeerDetected((v) => !v)}
              >
                {peerDetected ? "Peer Warning: ON" : "Simulate Peer Warning"}
              </Button>
            </div>
          </div>

          {hudVisible && (
            <div className="flex justify-center">
              <div className="inline-flex items-center gap-2.5 rounded-xl border border-white/15 bg-[#131315] px-3 py-2 shadow-lg">
                <div className="flex h-7 w-7 items-center justify-center rounded-lg border border-white/10 bg-[#1a1a1d]">
                  <Activity className="h-4 w-4 text-zinc-100" />
                </div>
                <div className="flex flex-col leading-tight">
                  <span className="text-[11px] font-semibold text-zinc-100">
                    60 FPS &bull; 42 ms
                  </span>
                  <span className="text-[10px] text-zinc-400">
                    discord.gg/LangClipper
                  </span>
                  {peerDetected && (
                    <span className="text-[10px] font-semibold text-red-400">
                      Same script detected in server
                    </span>
                  )}
                </div>
              </div>
            </div>
          )}

          <div className="overflow-hidden rounded-2xl border border-white/15 bg-[#0d0d0e] shadow-2xl">
            <div className="flex h-11 items-center justify-between border-b border-white/10 bg-[#131315] px-4">
              <div className="flex items-center gap-2.5">
                <div className="h-5 w-5 rounded-md border border-white/10 bg-zinc-800" />
                <span className="text-xs font-semibold">Clipper Hub</span>
              </div>
              <span className="text-[11px] text-zinc-500">v2.1.1</span>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-[164px_1fr]">
              <aside className="border-b border-white/10 bg-[#0a0a0b] p-2 md:border-r md:border-b-0">
                <div className="space-y-1">
                  {(
                    [
                      { id: "Community", icon: Users },
                      { id: "Home", icon: Home },
                      { id: "Settings", icon: Settings },
                    ] as const
                  ).map(({ id, icon: Icon }) => {
                    const active = activeTab === id;
                    return (
                      <button
                        key={id}
                        onClick={() => setActiveTab(id)}
                        className={cn(
                          "flex w-full cursor-pointer items-center gap-2.5 rounded-lg px-2.5 py-2 text-left text-xs font-medium transition-colors",
                          active
                            ? "border-l-2 border-white bg-[#1a1a1d] text-zinc-100"
                            : "text-zinc-400 hover:bg-[#1a1a1d]/60 hover:text-zinc-200"
                        )}
                      >
                        <Icon className="h-3.5 w-3.5" />
                        {id}
                      </button>
                    );
                  })}
                </div>
              </aside>

              <div className="min-h-[290px] space-y-2.5 bg-[#131315] p-4">
                {activeTab === "Community" && (
                  <>
                    <div className="flex items-center gap-3 rounded-[10px] border border-white/15 bg-[#1a1a1d]/75 p-3.5">
                      <div className="h-9 w-9 rounded-lg border border-white/10 bg-zinc-800" />
                      <div>
                        <p className="text-sm font-bold">Clipper Hub</p>
                        <p className="text-[11px] text-zinc-400">
                          Official community &amp; updates
                        </p>
                      </div>
                    </div>
                    <p className="pt-1 text-[10px] font-semibold tracking-wider text-zinc-500 uppercase">
                      Links
                    </p>
                    {[
                      {
                        title: "Discord",
                        desc: "Join for updates, scripts & support",
                        cta: "Copy Invite",
                      },
                      {
                        title: "YouTube",
                        desc: "Showcases & tutorials (@lang-clipper)",
                        cta: "Copy Link",
                      },
                    ].map((s) => (
                      <div
                        key={s.title}
                        className="flex h-[56px] items-center justify-between rounded-[10px] border border-white/10 bg-[#1a1a1d]/75 px-3"
                      >
                        <div>
                          <p className="text-xs font-semibold">{s.title}</p>
                          <p className="text-[11px] text-zinc-400">{s.desc}</p>
                        </div>
                        <span className="rounded-md bg-zinc-100 px-3 py-1.5 text-[11px] font-semibold text-zinc-950">
                          {s.cta}
                        </span>
                      </div>
                    ))}
                  </>
                )}

                {activeTab === "Home" && (
                  <>
                    <div className="rounded-[10px] border border-white/15 bg-[#1a1a1d]/75">
                      <div className="flex items-center justify-between p-3.5">
                        <div className="flex items-center gap-3">
                          <div className="h-11 w-11 rounded-xl border border-white/10 bg-zinc-800" />
                          <div>
                            <p className="text-sm font-bold">Player</p>
                            <p className="text-xs text-zinc-400">@username</p>
                          </div>
                        </div>
                        <Badge variant="success">
                          <span className="h-1.5 w-1.5 rounded-full bg-emerald-400" />
                          Active
                        </Badge>
                      </div>
                      <div className="border-t border-white/10 px-3.5 py-2 text-[11px] text-zinc-400">
                        Current Experience
                      </div>
                    </div>
                    <div className="grid grid-cols-2 gap-2">
                      {[
                        ["PLAYERS", "14 / 24"],
                        ["EXECUTOR", "Delta"],
                        ["SESSION", "04:12"],
                        ["ACCOUNT", "410d"],
                      ].map(([k, v]) => (
                        <div
                          key={k}
                          className="rounded-[10px] border border-white/10 bg-[#1a1a1d]/75 p-3"
                        >
                          <p className="text-[10px] font-semibold text-zinc-500">
                            {k}
                          </p>
                          <p className="mt-1 text-sm font-bold">{v}</p>
                        </div>
                      ))}
                    </div>
                  </>
                )}

                {activeTab === "Settings" && (
                  <>
                    <p className="text-[10px] font-semibold tracking-wider text-zinc-500 uppercase">
                      Interface
                    </p>
                    <ToggleRow
                      icon={Activity}
                      title="Show Stats HUD"
                      desc="Display FPS, ping & discord watermark"
                      checked={hudVisible}
                      onToggle={() => setHudVisible((v) => !v)}
                    />
                    <ToggleRow
                      icon={Lock}
                      title="Lock Floating Button"
                      desc="Prevent accidentally dragging the open button"
                      checked={lockFloating}
                      onToggle={() => setLockFloating((v) => !v)}
                    />
                    <p className="pt-1 text-[10px] font-semibold tracking-wider text-zinc-500 uppercase">
                      Utilities
                    </p>
                    <ToggleRow
                      icon={Shield}
                      title="Anti-AFK"
                      desc="Prevent 20-minute idle disconnect"
                      checked={antiAfk}
                      onToggle={() => setAntiAfk((v) => !v)}
                    />
                    <ToggleRow
                      icon={Cpu}
                      title="FPS Boost"
                      desc="Strip shadows, water waves, particles & post-FX"
                      checked={fpsBoost}
                      onToggle={() => setFpsBoost((v) => !v)}
                    />

                    <div className="overflow-hidden rounded-[10px] border border-white/10 bg-[#1a1a1d]/75">
                      <button
                        onClick={() => setDropdownOpen((v) => !v)}
                        className="flex h-[56px] w-full cursor-pointer items-center justify-between px-3"
                      >
                        <div className="text-left">
                          <p className="text-xs font-semibold">Mode Dropdown</p>
                          <p className="text-[11px] text-zinc-400">
                            Inline expanding accordion selector
                          </p>
                        </div>
                        <div className="flex items-center gap-2 rounded-md border border-white/10 bg-[#222226] px-2.5 py-1 text-[11px]">
                          <span>{selectedMode}</span>
                          <ChevronDown
                            className={cn(
                              "h-3.5 w-3.5 text-zinc-400 transition-transform",
                              dropdownOpen && "rotate-180"
                            )}
                          />
                        </div>
                      </button>
                      {dropdownOpen && (
                        <div className="space-y-1 border-t border-white/10 p-2">
                          {["Balanced", "Performance", "Minimal"].map((opt) => (
                            <button
                              key={opt}
                              onClick={() => {
                                setSelectedMode(opt);
                                setDropdownOpen(false);
                              }}
                              className={cn(
                                "flex h-8 w-full cursor-pointer items-center justify-between rounded-md px-2.5 text-xs",
                                opt === selectedMode
                                  ? "bg-[#222226] text-zinc-100"
                                  : "text-zinc-400 hover:bg-[#222226]/50"
                              )}
                            >
                              {opt}
                              {opt === selectedMode && (
                                <Check className="h-3.5 w-3.5" />
                              )}
                            </button>
                          ))}
                        </div>
                      )}
                    </div>

                    <button
                      onClick={() => setSectionOpen((v) => !v)}
                      className="flex h-[56px] w-full cursor-pointer items-center justify-between rounded-[10px] border border-white/10 bg-[#1a1a1d]/75 px-3"
                    >
                      <div className="text-left">
                        <p className="text-xs font-semibold">
                          Collapsible Section
                        </p>
                        <p className="text-[11px] text-zinc-400">
                          Standard 56px card using createCard helper
                        </p>
                      </div>
                      <ChevronRight
                        className={cn(
                          "h-4 w-4 text-zinc-400 transition-transform",
                          sectionOpen && "rotate-90"
                        )}
                      />
                    </button>
                    {sectionOpen && (
                      <div className="rounded-[10px] border border-white/10 bg-[#1a1a1d]/50 p-3 text-xs text-zinc-400">
                        Section content expands cleanly inside Page layout.
                      </div>
                    )}
                  </>
                )}
              </div>
            </div>
          </div>
        </section>

        <section id="install" className="space-y-4">
          <h2 className="text-lg font-semibold tracking-tight">Quick Start</h2>
          <CodeBlock label="bootstrap.lua" code={LOADSTRING_CODE} />
          <CodeBlock label="components.lua" code={COMPONENT_CODE} />
        </section>

        <section className="space-y-4">
          <h2 className="text-lg font-semibold tracking-tight">
            Window API Reference
          </h2>
          <div className="grid gap-3 sm:grid-cols-2">
            {API_ITEMS.map((item) => (
              <Card key={item.name}>
                <CardHeader className="p-4">
                  <CardTitle className="font-mono text-xs text-zinc-100">
                    {item.name}
                  </CardTitle>
                  <CardDescription>{item.desc}</CardDescription>
                </CardHeader>
              </Card>
            ))}
          </div>
        </section>

        <section className="space-y-4">
          <h2 className="text-lg font-semibold tracking-tight">
            Verified Lucide Icons ({ICON_KEYS.length})
          </h2>
          <Card>
            <CardContent className="flex flex-wrap gap-2 p-4">
              {ICON_KEYS.map((key) => (
                <Badge key={key} variant="default" className="font-mono">
                  {key}
                </Badge>
              ))}
            </CardContent>
          </Card>
        </section>
      </main>

      <footer className="border-t border-white/10 py-6 text-center text-xs text-zinc-500">
        NoirUI v2.1.1 &middot; Built for Clipper Hub
      </footer>
    </div>
  );
}

function ToggleRow({
  icon: Icon,
  title,
  desc,
  checked,
  onToggle,
}: {
  icon: React.ComponentType<{ className?: string }>;
  title: string;
  desc: string;
  checked: boolean;
  onToggle: () => void;
}) {
  return (
    <button
      onClick={onToggle}
      className="flex h-[56px] w-full cursor-pointer items-center justify-between rounded-[10px] border border-white/10 bg-[#1a1a1d]/75 px-3 text-left"
    >
      <div className="flex items-center gap-3">
        <div className="flex h-8 w-8 items-center justify-center rounded-lg border border-white/10 bg-[#222226]">
          <Icon
            className={cn(
              "h-4 w-4 transition-colors",
              checked ? "text-zinc-100" : "text-zinc-400"
            )}
          />
        </div>
        <div>
          <p className="text-xs font-semibold text-zinc-100">{title}</p>
          <p className="text-[11px] text-zinc-400">{desc}</p>
        </div>
      </div>
      <div
        className={cn(
          "relative h-5 w-[38px] rounded-full transition-colors",
          checked ? "bg-zinc-100" : "bg-zinc-700"
        )}
      >
        <span
          className={cn(
            "absolute top-0.5 h-4 w-4 rounded-full transition-all",
            checked ? "left-[20px] bg-zinc-950" : "left-0.5 bg-zinc-300"
          )}
        />
      </div>
    </button>
  );
}
