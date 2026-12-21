Build a whiteboard site (Excalidraw) in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the whiteboard site named <name> from the image <excalidraw/excalidraw:latest|another image> in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is a site somebody still needs
# a project of type php with no database (the web container capped at 256 MB); the image is about 95 MB: check free -g and df -h / first, build one site at a time
# nothing on the host: the build is served by the container; no collaboration server, no shareable links, no account anywhere
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-excalidraw-project.sh <name> --excalidraw-image <excalidraw/excalidraw:latest|another image> --install
   (the whiteboard's build taken out of the image, made self-contained, served)
2. bash cmd-tools-excalidraw-cli.sh <name>
   tell me the image, the address and whether the build is self-contained
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the address and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the image, how many scenarios and steps passed.
Then ask me whether to keep the site or remove it with: bash cmd-tools-remove.sh <name>
"""
```
