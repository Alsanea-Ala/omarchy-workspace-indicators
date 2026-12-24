# Workspace indicators

Workspace indicators for the Omarchy bar. Choose Roman, English, or Chinese
workspace labels:

```
Roman:   I   II   III   IV   V
English: 1   2    3    4    5
Chinese: 一   二    三    四    五
```

Each bar belongs to the monitor it is drawn on. A workspace that holds a
window is drawn heavier, with a line under the numeral. An empty one is
dimmed, and the one that monitor is showing takes the theme's accent.
Hovering a numeral lists the windows on that workspace. Left click focuses
it on that monitor. Right click opens a menu for how many there should be.

When a special workspace is active, the indicators fade into a glass pill
showing that workspace's name. Click the name to toggle the special workspace.

Omarchy gives every monitor workspaces of its own. Hyprland still numbers
them in one sequence, ten per monitor, so the first screen owns 1–10 and
the next owns 11–20. This bar does not show that sequence. Each screen shows
its own, from `I` upward. A line under the numeral marks a workspace with a window on it. The
accent marks the workspace *that screen* is showing, including when the
keyboard is on the other one. With one monitor that is simply `I` upward.
A workspace left behind by a monitor that was
unplugged is listed after the screen's own, for as long as it stays.

Roman labels remain the default. English mode uses Arabic digits. Chinese mode
uses Chinese numerals from 一 through 十.

## Configuration

**Right click a numeral** opens the settings menu. Left click focuses the
workspace.

| Setting | Does | Default |
|---|---|---|
| Workspaces shown | How many of this monitor's workspaces are always in the bar, from `I` upwards (1–10) | 5 |
| Reveal the ones beyond | Keeps a workspace past that count visible while it exists | on |
| Dim the empty ones | Fades workspaces holding no windows | on |
| Number style | Labels workspaces with Roman, English, or Chinese numbers | roman |
| Liquid glass | Uses the animated pill that flows to the current workspace | on |

The settings menu exposes all five options. Set **Number style** to `roman`,
`english`, or `chinese`.

You can also change it from the command line:

```bash
omarchy bar set user.workspace-indicators numberStyle english --json
omarchy bar set user.workspace-indicators numberStyle chinese --json
```

`liquidGlass`
controls the animated current-workspace pill and the special-workspace glass
state.

“Workspaces shown” is a floor, not a ceiling. With it at 5 and *Reveal the
ones beyond* on, moving to workspace 7 makes `VII` appear in the bar and
disappear again when the last window leaves it — so the workspace you are
actually on is never missing. Switch that off and the count is literal.

The same settings from the command line:

```bash
omarchy bar set user.workspace-indicators workspaceCount 8 --json
omarchy bar set user.workspace-indicators dimEmpty false --json
```

**Pass `--json`.** Without it the value is stored as a string rather than a
number or boolean. This widget reads both forms correctly, but the JSON form
is what the setting is meant to be, and other tools reading `shell.json`
will expect it.

## Install

### From a local checkout

Copy the plugin directory into Omarchy's user plugin directory:

```bash
mkdir -p ~/.config/omarchy/plugins
cp -a /path/to/user.workspace-indicators ~/.config/omarchy/plugins/user.workspace-indicators
omarchy plugin enable user.workspace-indicators
omarchy restart shell
```

Replace `/path/to/user.workspace-indicators` with this repository's local path.

### From GitHub

After the repository is published, install it with its repository URL:

```
omarchy plugin add https://github.com/Alsanea-Ala/omarchy-workspace-indicators.git --enable
```

It lands in `~/.config/omarchy/plugins/user.workspace-indicators/`, named
after the plugin id rather than the repository. Leaving off `--enable`
installs it disabled so the code can be read first; enable it afterwards
with `omarchy plugin enable user.workspace-indicators`. Either way, restart
the shell once so the QML is picked up:

```
omarchy restart shell
```

To use it *instead of* the stock indicators rather than beside them:

```
omarchy plugin disable omarchy.workspaces
```

## Removal

```
omarchy plugin remove user.workspace-indicators
```

That takes the plugin directory and its entry in `shell.json`. Nothing else
is kept anywhere, so nothing else survives.

## What it is

A clone of the built-in `omarchy.workspaces` widget with the labels changed.
Everything that is not about numerals is the built-in behaviour: the grid
turns into a single column when the bar is vertical, each bar shows the
monitor it is drawn on, and focus goes through the same `o.workspaces.focus`
dispatch, aimed at that monitor. The buttons are the bar's own, so they
follow whatever theme is active. The family, the size, and the colours are
the theme's. A workspace with a window on it is heavier and underlined, and the one that
monitor is showing takes the accent.

Numerals are computed in classical subtractive form (`IV`, not `IIII`)
rather than looked up in a table. Each monitor is numbered from `I` through
`X`; the default remains five.

Two things the built-in does not do: the numerals, and a tooltip listing the
window classes on each workspace, deduplicated and cut off after three.

## Requires

At runtime, only Hyprland, which Omarchy runs anyway. No helper processes,
additional packages, or network access.

## License

MIT. See [LICENSE](LICENSE).
