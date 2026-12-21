/**
 * Excalidraw for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/excalidraw/ (with the first feature of a site),
 * and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills,
 * the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in
 * the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. An Excalidraw site is a DDEV project of type php (plain files served by nginx): the plugin claims
 * it with .ddev/config.excalidraw.yaml, and the core's tools call its functions under excalidraw.
 */
export const PLATFORM = 'excalidraw';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-excalidraw-project.sh', 'cmd-tools-excalidraw-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['excalidraw-site-builder', 'excalidraw-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['excalidraw-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['excalidraw-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['excalidraw-build-and-test', 'excalidraw-scenarios-for-an-area'];

/** What the assistant is told about Excalidraw in this workspace. */
export function assistantContext(): string {
  return [
    'Excalidraw (a plugin, @webship.co/workspace-excalidraw): a whiteboard site is built with',
    '`bash cmd-excalidraw-project.sh <name> --install` from a sites folder (dev, test, sandboxes, demos):',
    'the whiteboard\'s official build, taken out of its official image (excalidraw/excalidraw:latest by default, with `--excalidraw-image`)',
    'and made self-contained (its fonts served by the site, no web analytics, no collaboration server),',
    'in a DDEV project of type php with no database (the web container capped at 256 MB), served at https://<name>.ddev.site.',
    'It is the site the step pack @webship-js/excalidraw-steps is tested on. What a person draws stays in their browser.',
    'The site has no accounts: nobody signs in, and --add-users adds nothing.',
    '`bash cmd-tools-excalidraw-cli.sh <name>` says what the site is; `--rebuild` takes the build out of its image again,',
    '`--logs` shows the web container\'s log, `--files` counts what it serves.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Excalidraw step pack; `--run` runs the suite.',
    `For Excalidraw work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Live collaboration and shareable links need servers the site does not run: never point tests at a public whiteboard or its collaboration server.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
