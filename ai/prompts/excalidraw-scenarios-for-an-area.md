Write and run the webship-js scenarios of one area of a whiteboard site (Excalidraw): the board and the canvas, drawing and texts, selecting, undo and redo, the look, or exports and drawing files, from the step pack's own phrases.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Write and run the scenarios of <area> for the whiteboard site <site> of this sites folder
# ~/workspace/<dev|test|sandboxes|demos> · https://<site>.ddev.site · container-based (DDEV by default)
# the area: <the board and the canvas|drawing and texts|selecting|undo and redo|the look|exports and drawing files>
# every phrase from the step pack or webship-js (the excalidraw-scenarios skill lists them by area): never invent a step, never name the platform in a step phrase
# never create or delete an account in a suite; the suite leaves the site as it found it
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-tools-testing.sh <site>
   (once: webship-js, the step pack, the address)
2. Open the board in the Playwright MCP browser, in a tab of your own; try the area by hand and note the names of the tools, the groups of the side panel, the items of the menu and what each dialog says.
3. Write tests/features/<area>.feature from those notes: one scenario per behaviour.
4. bash cmd-tools-excalidraw-cli.sh <site> --files
5. bash cmd-tools-testing.sh <site> --dry-run --path tests/features/<area>.feature
6. bash cmd-tools-testing.sh <site> --run --path tests/features/<area>.feature
7. Run it a second time, then bash cmd-tools-excalidraw-cli.sh <site> --files again: it must pass again, and the lines must match step 4.

If a scenario fails, read its message and its screenshot, look at the board again in the browser, then fix the scenario, not the step pack.
When the feature is green twice: the scenarios, the steps, and anything the board did that surprised you.
"""
```
