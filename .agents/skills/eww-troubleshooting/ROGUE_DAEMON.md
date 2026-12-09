# Rogue Daemon — the CLI forks a duplicate daemon and steals its socket

Measured on eww 0.6.0 (upstream commit `2c6523a`), Wayland, daemon managed by a
systemd user unit. Reproduced 2/2 in an isolated config dir; the fix verified 2/2.

This is a *different* disease from the duplicate bars in [SYSTEMD.md](SYSTEMD.md).
There, two daemons are started by two callers. Here, **one client call silently
creates the second daemon by itself**, and the original becomes unreachable
forever.

---

## Symptom

A window or popup that **nothing can close** — `eww close`, the widget's own close
button, a toggle script — while `eww active-windows` insists it is not open.
Sometimes two identical copies stacked at the same coordinates.
`systemctl --user status eww.service` looks perfectly healthy: MainPID alive,
`NRestarts=0`.

Older names for the same failure: "double bar", "zombie daemon", "hung `eww open`".

---

## Mechanism

`eww open` / `eww open-many` are the only subcommands allowed to start a daemon
(`can_start_daemon() == true`). The client:

1. **Connects** — up to 5 pings, each with a **100 ms** read timeout, 200 ms apart
   (~1.5 s total).
2. **Sends the command** and again waits at most **100 ms** for the reply. The
   server side waits 100 ms for the app thread's answer, then closes the stream.
   Both timers start microseconds apart, so under load **the client can time out
   even though the open was delivered and executed**.
3. **On that error**, unless `--no-daemonize` was passed, the client removes the
   socket file and initializes a **complete new daemon**: it loads the whole
   config, spawns its own `deflisten`/`defpoll` children, keeps the CLI's argv
   (`eww open <window>`), is reparented to PID 1, and logs to whatever the
   caller's stdout/stderr happened to be.

The result is the trap: the **new** daemon owns the socket path, while the **old**
one is still alive, still LISTENING on an orphaned socket inode, and still owns
its layer-shell windows. Every subsequent client — `eww close`, `active-windows`,
`update` — talks only to the newest daemon. The visible windows belong to a daemon
nobody can address any more.

### What makes the app thread miss 100 ms

- right after resume from suspend (GTK/Wayland re-init)
- daemon pages parked in zram/swap under memory pressure
- opening a heavy window
- two scripts hammering the daemon concurrently

---

## Diagnose in 10 seconds

```bash
ss -xlp | grep eww-server_       # >1 pid on the same eww-server_<hash> path = rogue(s)
pgrep -a -x eww                  # a rogue carries argv "eww open <window>", PPID 1
systemctl --user show -p MainPID --value eww.service   # the only pid that should listen
```

**`eww active-windows` is NOT evidence.** It lists the windows of whichever daemon
currently owns the socket — which is precisely the wrong one.

Where a rogue's log output lands depends on who forked it: a rogue forked from a
bar's on-click is logged under that bar's process, and one forked from a
compositor `exec` line is logged nowhere at all.

---

## Fix — prevention

Pass the global flag **`--no-daemonize`** on every *client* call (it is accepted
before or after the subcommand). With it, the fork branch is skipped entirely: a
slow daemon yields `Failed to connect to daemon` and exit 1 instead of a rogue.

Covering every caller by hand is the hard part — a systemd unit, scripts with
hardcoded absolute paths, a bar's on-click, and anything typed by hand all count.
The cheapest way to cover all of them at once is to make the `eww` in `PATH` a
wrapper that injects the flag:

```bash
exec -a "$0" <real-binary> --no-daemonize "$@"
```

Details that matter for that wrapper:

- **Skip the injection** when the argument list already contains the flag, or when
  the subcommand is `daemon` (the daemon legitimately needs to fork).
- **Keep the real binary named `eww`** in another directory, so the process `comm`
  stays `eww` and `pkill -x eww` keeps working.
- **`exec -a "$0"`** preserves argv[0], so `pkill -f` patterns that match the old
  path keep matching.
- **`${EWW_CMD}` in yuck bypasses the wrapper** — it expands to `/proc/self/exe`,
  i.e. the real binary. Add the flag by hand in those `:onclick` handlers.

---

## Fix — detection and healing

**A watchdog that only pings the socket reports GREEN during this failure**, because
the rogue answers the ping happily. Probe the right property instead:

> is any pid *other than* the unit's MainPID listening on that socket path?

**Heal:** restart the managing unit — `systemctl --user restart eww.service` — with
an `ExecStartPre` that `pkill -x eww`s everything (see [SYSTEMD.md](SYSTEMD.md)).
Killing only the rogue does **not** help: it removed the real daemon's socket path
when it forked, so the survivor stays unreachable anyway.

---

## Consequences for toggle scripts

- Decide a popup's state from `eww active-windows | grep -q '^name:'`, never from a
  shadow variable held by the script.
- **Do not read exit 1 from a guarded `eww open` as "nothing happened."** With
  `--no-daemonize` the command can fail *after* the open was delivered — the window
  may well be open.

---

## Test-harness gotcha

Do **not** capture `eww open`'s stdout with `$(...)` when testing the unguarded
behaviour: the forked daemon inherits the pipe and the command substitution hangs
forever. Redirect to a file instead.

To force the failure deterministically:

```bash
kill -STOP <daemon-pid>      # freeze the real daemon
sleep 2
eww open <window> > /tmp/out 2>&1
kill -CONT <daemon-pid>
pgrep -fc "^<binary> -c <cfgdir>"    # 2 unguarded, 1 with --no-daemonize
```
