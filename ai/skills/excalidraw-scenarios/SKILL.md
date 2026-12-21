---
name: excalidraw-scenarios
description: Write webship-js scenarios for a whiteboard site (Excalidraw) in the Webship Workspace from phrases that exist — the step pack's steps by area (the board and the canvas count, drawing, texts and labels, arrows, selecting, undo and redo, the look, exports and drawing files), the traps found on the real board, and three features that pass on a site the builder made. Use when writing or fixing a scenario for a whiteboard, choosing a step for it, or turning a manual check of a drawing into a feature.
---

# excalidraw-scenarios

Scenarios for a site built with the Excalidraw plugin (`bash cmd-excalidraw-project.sh <site> --install`) in a
container-based workspace (DDEV by default), tested with webship-js and `@webship-js/excalidraw-steps` once
`bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in the pack or in webship-js; a
scenario names no platform. Kinds are rectangle, diamond, ellipse, arrow, line, text, drawing (free-hand), image and
frame; "the rectangle" is the last one drawn, a text is named by what it reads.

## No accounts

The site has no accounts: a scenario opens the board (`Given I am on the whiteboard`), which starts empty in each
scenario. Never create an account in a suite.

## The board and the canvas

```gherkin
Given I am on the whiteboard
Then the canvas should be empty
Then the canvas should hold 3 elements
Then the canvas should hold 2 ellipses
Then the canvas should show the text "Plan"
When I reload the whiteboard
Then the board menu should offer "Export image..."
When I choose "Reset the canvas" in the board menu
Then the "Clear canvas" board dialog should be open
When I press "Confirm" in the board dialog
When I reset the canvas
```

## Drawing, texts and arrows

```gherkin
When I draw a rectangle
When I draw an ellipse
When I draw a diamond from 400, 200 to 520, 300
When I draw a free-hand stroke
When I pick the "Arrow" tool
Then the "Selection" tool should be active
When I add the text "Weekly plan"
When I label the rectangle "Start"
Then the rectangle should be labelled "Start"
When I connect the rectangle to the ellipse with an arrow
Then an arrow should connect the rectangle to the ellipse
```

## Selecting, undo and redo

```gherkin
When I select the rectangle
When I also select the ellipse
When I select the text "Draft"
When I select everything
When I select nothing
Then 2 elements should be selected
Then the rectangle should be selected
When I delete the selection
When I use the "Duplicate" action
When I drag the selection 40 pixels down
Then the rectangle should be at 410, 250
When I undo
When I undo 2 times with the keyboard
When I redo
Then I should not be able to redo
```

## The look

```gherkin
When I set the "Stroke style" of the selection to "Dashed"
Then the "Edges" of the selection should be "Sharp"
When I zoom in
Then the zoom should be 110%
When I keep the tool after drawing
When I erase the rectangle
```

## Files

```gherkin
When I export the drawing as PNG
When I export the drawing as SVG with "Background" off
Then the saved file should be an SVG image
Then the exported image should show the text "Plan"
Then the exported image should carry the drawing
When I save the drawing to a file
Then the saved drawing should hold 3 elements
When I open the drawing file "weekly-plan.json"
Then the downloaded file name should contain ".png"
```

## Traps found on the real board

- The app goes back to the Selection tool after each shape: draw again with the step, or keep the tool on.
- The history keeps changes of the selection too: an undo may only change what is selected.
- A second click on a selected text opens its text box: the select steps leave a selected element alone.
- Deleted elements stay in the drawing (and in saved files), marked deleted: the counts leave them out.
- In Chromium the app saves and opens files through the browser's file pickers, which a test cannot answer: keep
  `whiteboard.fileAccess: 'download'`, and files come as downloads and go in through the file chooser.
- The "Export image" dialog has no close button: `When I close the board dialog` clicks outside it, as a person does.
- Live collaboration and shareable links need servers the site does not run: leave them out of a suite.

## Examples

- [`examples/plan.feature`](examples/plan.feature): shapes, a label, an arrow that connects them, the count.
- [`examples/history.feature`](examples/history.feature): select, delete, undo and redo.
- [`examples/files.feature`](examples/files.feature): an SVG export with its text, a saved drawing, a file opened.

Copy them into `tests/features/` of a project of a site the builder made and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/plan.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For a whiteboard.** Start with `ch42-pointer-actions.md` (drawing with the pointer and the keys),
  `ch07-waiting-dynamic-content.md` (waiting on the app's own state, never on the clock) and
  `ch40-downloads-video.md` (exports and saved files as downloads).
