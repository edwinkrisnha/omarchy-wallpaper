# Wallhaven for Omarchy

An Omarchy shell bar widget that rotates the desktop background with toplist
wallpapers from [wallhaven.cc](https://wallhaven.cc).

Click the bar icon for a preview of the current wallpaper, a button to fetch
a new one now, a link to its wallhaven page, and these settings:

| Setting         | Options                                              | Default    |
|-----------------|------------------------------------------------------|------------|
| Auto change     | on / off                                             | on         |
| Change every    | 1 minute – 24 hours                                  | 1 hour     |
| Categories      | General, Anime, People (any combination)             | General    |
| Purity          | SFW, Sketchy, NSFW (any combination)                 | SFW        |
| Toplist range   | last day, 3 days, week, month, 3 months, 6 months, year | last month |
| API key         | needed only for NSFW                                 | none       |

## Install

```bash
ln -s ~/source/omarchy/omarchy-wallpaper ~/.config/omarchy/plugins/edwin.wallhaven
omarchy-shell shell rescanPlugins
omarchy plugin enable edwin.wallhaven
```

Because the plugin folder is a symlink, the shell does not hot-reload edits.
Run `omarchy restart shell` after changing the QML.

## Commands

```bash
omarchy-shell edwin.wallhaven next     # new wallpaper now
omarchy-shell edwin.wallhaven toggle   # open/close the panel
```

You can bind `next` to a key in `~/.config/hypr/bindings.lua`.

## How it works

- Settings live on the widget's entry in `~/.config/omarchy/shell.json`
  (`enabled`, `intervalMinutes`, `categories`, `purity`, `range`).
- `wallhaven-fetch` queries the wallhaven search API
  (`sorting=toplist&topRange=<range>`), picks a random wallpaper from a random
  page while skipping the last 300 it showed, downloads it, and calls
  `omarchy theme bg set`.
- Downloads go to `~/.local/share/omarchy-wallhaven/` (the newest 20 are kept).
  State (current wallpaper, history) is in `~/.local/state/omarchy-wallhaven/`.
- The API key is stored in `~/.config/omarchy-wallhaven/apikey` (mode 0600) and
  sent as an `X-API-Key` header, never on a command line.
- The schedule is checked every 15 seconds against the time of the last
  change, so it survives shell restarts and suspend. After a failed fetch,
  it waits up to 5 minutes before trying again.
- Changing the Omarchy theme sets that theme's background; the next scheduled
  change switches back to a Wallhaven wallpaper.
