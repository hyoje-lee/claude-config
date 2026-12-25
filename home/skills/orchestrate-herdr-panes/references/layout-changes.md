# Adding or Replacing Workers After the Batch

With `layout no`, there is nothing to arrange.

## `layout app`

Start the worker without labels, then attach it by terminal address (`hc get <unit> --json | jq -r .address`). `terminal.keep` splits the focused pane, so focus the target in the same command line:

```sh
herdr-app do pane.focus --terminal <target address> && herdr-app do terminal.keep --terminal <worker address> --place <right|down>
herdr-app do pane.focus --terminal "$HC_TERMINAL_ID"
```

If the reply's `tab` is not this tab, Herdr may not know the terminal yet; retry after half a second.

- **Add**: attach `down` from the last worker in plan order that is still shown, or `right` of the orchestrator if none is.
- **Replace**: attach the new worker `down` from the old one's pane, then remove the old one.

## `layout doc`

Start the worker with the labels, then run `arrange-workers-doc.sh` as in SKILL.md.

- **Add**: pass the full list of workers in plan order.
- **Replace**: run the script with the new worker in the old one's place, remove the old one, then run it once more so the rows are even again.
