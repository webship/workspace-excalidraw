<p align="center"><img src="https://raw.githubusercontent.com/webship/excalidraw-steps/2.0.x/assets/logo.svg" alt="Excalidraw logo" width="120"></p>

# @webship.co/workspace-excalidraw

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-excalidraw) · [GitHub](https://github.com/webship/workspace-excalidraw) · [Issues](https://github.com/webship/workspace-excalidraw/issues) · [Releases](https://github.com/webship/workspace-excalidraw/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Excalidraw for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
whiteboard site in containers (the whiteboard's official build, taken out of its official image and made
self-contained: its fonts served by the site, no web analytics, no collaboration server), a tool that takes the build
again and shows its log and what it serves, the [Excalidraw step pack](https://github.com/webship/excalidraw-steps)
wired into the workspace's testing setup, and its AI items (two agents, a skill, a command and two prompts), each
listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a site is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its sites with a file of its own
(`.ddev/config.excalidraw.yaml`), so the Tests menu of the row asks the plugin for its test users, and a site has
none (see [No accounts](#no-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`. The whiteboard has no server side:
the site is plain files served by the web container, and what a person draws stays in their browser.

Nothing leaves the machine once the site is built: the official build loads its fonts from a public CDN and a web
analytics script, and the builder makes it self-contained with the step pack's `site/localize-build.js`. Live
collaboration and shareable links need servers the site does not run, and are not offered.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-excalidraw --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate excalidraw --with-needs                        # plugins.excalidraw in settings.yml
bash core/scripts/plugins.sh --install excalidraw                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure excalidraw                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require excalidraw --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove excalidraw` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-excalidraw-project.sh`, `cmd-tools-excalidraw-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `excalidraw-site-builder`, `excalidraw-tester` | `ai-agents/` |
| The skill `excalidraw-scenarios` | `ai-skills/` |
| The command `/excalidraw-test` | `ai-commands/` |
| The prompts `excalidraw-build-and-test`, `excalidraw-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate excalidraw --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install excalidraw
```

Everything the builder serves runs in containers, through the container tool the workspace already needs: the web
container serves the build, and the step pack's script (fetched with npm in the web container) makes it
self-contained there. The builder copies the build out of the official image with the `docker` command, which the
container tool brings: the image is pulled and created, never started. Its sites run on DDEV, the workspace's default
runtime; the builder does not offer the other runtimes of the workspace yet.

A site is one web container (nginx, Node.js 24 for the script), capped at 256 MB, and no database container. The image
is about 95 MB, the build about 45 MB.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-excalidraw-project.sh` | The builder, in the Build list as **Excalidraw (a whiteboard, self-contained)**, installed into every sites folder |
| `commands/cmd-tools-excalidraw-cli.sh` | The tools of a site: what it is, the build taken again, its log, the files it serves |
| `scripts/functions/fun-excalidraw.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_excalidraw_users`, `add_excalidraw_users`, `cancel_excalidraw_users`, `testing_configure_excalidraw`) |
| `scripts/args/arg-excalidraw.sh`, `arg-excalidraw-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature a site gets when testing is set up |
| `ai/agents/excalidraw-site-builder.md` | The agent that builds and maintains sites with these commands |
| `ai/agents/excalidraw-tester.md` | The agent that writes and runs scenarios with the Excalidraw step pack |
| `ai/skills/excalidraw-scenarios/` | The skill: the step pack's phrases by area, the traps found on the real board, three example features |
| `ai/commands/excalidraw-test.md` | The slash command `/excalidraw-test <site>`: set up, match every step, run, report |
| `ai/prompts/excalidraw-build-and-test.md`, `excalidraw-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Excalidraw here |
| `features/excalidraw.feature` | Scenarios for the dashboard's own browser suite |

The site scripts (`site/` of `@webship-js/excalidraw-steps`) are not copied here: the builder takes
`localize-build.js` from the step pack's package at the release line it pins (`^2.0.0`), so the site the workspace
builds is the one the pack's CI proves. `EXCALIDRAW_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes
it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A whiteboard has no server side, no fixed content and no accounts, and DDEV has no project type for it. The plugin
keeps the shape of the reference and changes only this:

| | WordPress (the reference) | Excalidraw |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --webserver-type=nginx-fpm --docroot=public`, no database container |
| Recognised by | The DDEV project type | The file `.ddev/config.excalidraw.yaml`: the image the build came from, and the plugin's claim on the project |
| Getting the code | `wp core download` | The official build copied out of `excalidraw/excalidraw` (the image is never started), made self-contained by the step pack's `localize-build.js` in the web container |
| Install | `wp core install` | None: plain files served by nginx |
| Database | MariaDB | None |
| Accounts | WP-CLI | None: the site has no accounts |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core asks the plugin's list (`excalidraw`), which is empty |

No public domain, no collaboration server and no account anywhere: the site answers at `https://<name>.ddev.site`
through the container tool's router. Excalidraw is under the MIT licence.

## No accounts

The site has no accounts: nobody signs in. `set_excalidraw_users` gives an empty list, so **Add the test users** and
**Cancel the test users** of the row's Tests menu (and `bash cmd-tools-add-users.sh excalidrawsite excalidraw`) say so
and change nothing. `--add-users` of the builder is accepted for the Build form and adds nothing.

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build a site

```bash
cd ~/workspace/dev
bash cmd-excalidraw-project.sh excalidrawsite --install                                          # the official image
bash cmd-excalidraw-project.sh excalidrawsite --excalidraw-image excalidraw/excalidraw:latest    # an image named
```

| Flag | What it does |
| --- | --- |
| `--install` | Accepted for the Build form: the whiteboard is the site the step pack is tested on, with or without it |
| `--excalidraw-image <image>` | The image the build is taken from, `excalidraw/excalidraw:latest` by default |
| `--add-users` | Accepted, and adds nothing: the site has no accounts |
| `--launch` | Open the site when it is ready |

The site answers at `https://excalidrawsite.ddev.site`. A project of the same name is deleted first. A first build
takes a few minutes (the image download); the next ones about a minute.

`ddev config`, `ddev start` and `ddev restart` run one at a time on the machine: the builder and its tool hold the
lock the dashboard and the core's ddev wrapper hold (`.ddev-router.lock` in the workspace folder; `WORKSPACE_DDEV_LOCK`
names another file), so two builds never recreate DDEV's router at once. The builder waits for the site by asking it
again, not by sleeping. Two optional keys in `core/config/plugin.excalidraw.settings.yml` set how long: `wait` (the
seconds it waits for the site to answer, 120 by default) and `lock_wait` (the seconds it waits for the lock, 1800).

### Work on a site

```bash
bash cmd-tools-excalidraw-cli.sh excalidrawsite              # the image, self-contained or not, answering
bash cmd-tools-excalidraw-cli.sh excalidrawsite --rebuild    # the build taken out of its image again, self-contained
bash cmd-tools-excalidraw-cli.sh excalidrawsite --logs       # the end of the web container's log
bash cmd-tools-excalidraw-cli.sh excalidrawsite --files      # what the site serves, to compare runs
```

### Test a site

```bash
bash cmd-tools-testing.sh excalidrawsite                  # webship-js, the step pack, the address, a first feature
bash cmd-tools-testing.sh excalidrawsite --run            # run the suite in the container
bash cmd-tools-testing.sh excalidrawsite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a site of this plugin it also adds `@webship-js/excalidraw-steps`
to `package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes an empty users registry,
the pack's `whiteboard` settings (files as downloads and through the file chooser), the app's dialogs for
webship-js's modal steps, a line Chromium logs that is not the app's fault, the tags that keep the pack's assertions
that must fail out of a normal run, and the site's address in place of the starter's `http://localhost:8080`. It
places `tests/features/site.feature` when the project has none. Run it again and it adds what is missing and keeps
what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `excalidraw-scenarios` lists them
by area):

```gherkin
Feature: A first plan
  Scenario: Draw two steps and connect them
    Given I am on the whiteboard
    When I draw a rectangle
    And I label the rectangle "Start"
    And I draw an ellipse
    And I connect the rectangle to the ellipse with an arrow
    Then the canvas should hold 4 elements
```

`tests/features/site.feature` and the features of the step pack pass on a site the builder made.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `excalidraw-site-builder` | Build, maintain or remove a site with the commands above, in containers only |
| Agent | `excalidraw-tester` | Set the testing stack up, look at the board in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never writes a platform name into a step phrase |
| Skill | `excalidraw-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the traps found on the real board, and three features that pass on a site the builder made |
| Command | `/excalidraw-test <site> [feature or @tag]` | Run the suite of a site from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `excalidraw-build-and-test` | Start a session that builds a site, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `excalidraw-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of a site |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh excalidraw-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh excalidraw-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh excalidraw-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/excalidraw.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

---

Logo: the Excalidraw mark from [Simple Icons](https://simpleicons.org) 16.37.0 (CC0 1.0), in the project's brand colour.
