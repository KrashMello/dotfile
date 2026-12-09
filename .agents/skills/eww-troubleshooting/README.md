# eww-troubleshooting skill

Debug and fix eww widget system problems.

## Files

**SKILL.md** — Start here. Contains the step-by-step debug workflow, top common issues quick reference, how to read `eww logs` / `eww state` / `eww debug`, how to use `eww inspector`, and how to test scripts independently.

**DEBUGGING.md** — Deep dive on each debug tool: log format and patterns, state output interpretation, widget tree reading, GTK inspector walkthrough, `eww reload` vs kill+restart, and script buffering/PATH issues.

**COMMON_ERRORS.md** — Error catalog with exact symptom, cause, and fix for 12 specific errors:
- Window not appearing
- Config parse error
- CSS not applying
- Variable not updating
- Literal `${var}` text in output
- deflisten not receiving data
- Wayland window not appearing
- X11 window not reserving space
- Multiple daemon instances
- Script not found (PATH issue)
- Compilation errors
- `eww reload` not working

**ROGUE_DAEMON.md** — the client forking a duplicate ("rogue") daemon when the real one is slow to answer: symptom (a window nothing can close while `eww active-windows` shows it isn't open), the 100 ms timeout mechanism, socket-level diagnosis, the `--no-daemonize` guard, and why a ping-based watchdog reports green through it.

**SYSTEMD.md** — running eww as a systemd user unit: killing orphans on restart, single source of truth for opening windows, and the wedged-IPC failure after stacked `eww reload`s.

## Related skills

- **eww-yuck** — syntax for defwindow, defwidget, defpoll, deflisten
- **eww-expressions** — expression operators, functions, type coercion
- **eww-styling** — GTK CSS properties, specificity, selectors
- **eww-widgets** — built-in widget properties and behavior
- **eww-patterns** — complete working examples to reference
