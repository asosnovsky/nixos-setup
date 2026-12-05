---
name: looprail
description: When anything to do with looprails comes up, use the looprail MCP tools; if they are not available, run looprail install and restart the session.
---

When anything to do with looprails comes up, use the looprail MCP tools; if they are not available, run `looprail install` and restart the session.

Call `get_looprail_guide` before you find, start, follow, answer, stop or resume a run, and before you write or change a looprail. It says how, and each tool's argument table gives the values its arguments take.

Before you call a `looprail` command you have not used, read its schema first. Call `get_looprail_cli` with that command, or run `looprail help --json <command>` when the MCP tools are not available. It gives the command's arguments, flags, exit codes and the shape of its `--json` output.

## While a run goes

`start_looprail` returns long before the run ends, so the run is yours to follow and report. Do not go quiet until it ends.

- Tell the user the run started: the looprail, its `run_id` and its inputs.
- Every status answer starts with `## Show the user`: show the user that part after each call.
- Every status answer ends with `## Next`, the one call to make next. Make that call rather than polling quickly in a loop.
- After each wait, say in a line or two what changed. Do not copy the steps table again on every poll.
- When the run asks for something, say what it asks. Answer with `provide_looprail_input` only if the user has already given you the answer; otherwise ask them.
- On a run another process runs, that tool refuses the answer, naming the process. The status's Next then says to tell the user and hand them the `looprail answer` command it shows.
- Report what the status says; never guess at a step's result.
