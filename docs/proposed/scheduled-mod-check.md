# Scheduled mod check for a family PC

**Status: proposal only.** This optional Windows Task Scheduler job would be managed by a parent, outside Factorio. It would not modify `base` or run as part of the mod.

Periodically check whether `lordodin_disable_creative` is present and enabled in the designated family installation. If the mod is missing or disabled:

1. Close only the Factorio process running from that installation, if any.
2. Restore missing mod files from a parent-maintained backup and re-enable the mod in `mod-list.json` without changing other entries.
3. Verify the result and log any failure. Leave other installations, saves and blueprints untouched.

Forced termination can lose unsaved progress. Prefer a normal shutdown and decide explicitly whether to allow a forced stop if Factorio does not exit.
