import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-excalidraw.sh');

// The cucumber.js webship-js scaffolds, as far as the testing hook reads it.
const SCAFFOLD = `module.exports = {
  default: {
    requireModule: ['tsx/cjs'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
      selectors: {
        css: {},
        xpath: {},
      },
    },
  },
};
`;

/**
 * A project folder with the testing stack scaffolded, and the tooling folder the installer would have filled. A site of
 * this plugin has the builder's .ddev/config.excalidraw.yaml.
 */
function project(kind: 'excalidraw' | 'drupal') {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'excalidraw-plugin-'));
  const dir = path.join(root, 'dev', 'site1');
  fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
  fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), `name: site1\ntype: ${kind === 'drupal' ? 'drupal11' : 'php'}\n`);
  if (kind === 'excalidraw') {
    fs.writeFileSync(path.join(dir, '.ddev', 'config.excalidraw.yaml'), 'web_environment:\n  - EXCALIDRAW_IMAGE=excalidraw/excalidraw:latest\n');
  }
  fs.writeFileSync(path.join(dir, 'cucumber.js'), SCAFFOLD);
  fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'site1', devDependencies: { 'webship-js': '^2.0.21' } }, null, 2));
  const scripts = path.join(root, 'core', 'scripts');
  const plugin = path.join(scripts, 'plugins', 'excalidraw');
  fs.mkdirSync(plugin, { recursive: true });
  fs.copyFileSync(path.join(PKG, 'testing/site.feature'), path.join(plugin, 'site.feature'));
  return { root, dir, scripts };
}

/** Run bash with the plugin's functions sourced and `ddev` replaced by a recorder of its command lines. */
function bash(script: string, env: Record<string, string> = {}) {
  const fake = [
    'ddev() {',
    '  echo "ddev $*" >> "${DDEV_LOG:-/dev/null}" ;',
    '  if [ ! -t 0 ] ; then cat > /dev/null ; fi ;',
    '  return 0 ;',
    '}',
  ].join('\n');
  return spawnSync('bash', ['-c', `${fake}\nsource ${FUNCTIONS}\n${script}`], { encoding: 'utf8', env: { ...process.env, ...env } });
}

test('the site has no accounts: the list is empty, and the core\'s tools add and remove nothing, under both names', () => {
  const p = project('excalidraw');
  const log = path.join(p.root, 'ddev.log');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1', DDEV_LOG: log };
  const list = bash('users=(x) ; set_excalidraw_users ; echo "${#users[@]}"', env);
  assert.strictEqual(list.status, 0, list.stderr);
  assert.strictEqual(list.stdout.trim(), '0', 'the list is empty');
  // The core's add tool turns a dash into an underscore; its cancel tool keeps the name as given (webship/workspace#1154).
  const add = bash('distribution_name=excalidraw ; fn="${distribution_name//-/_}" ; set_${fn}_users ; add_${fn}_users', env);
  assert.strictEqual(add.status, 0, add.stderr);
  assert.match(add.stdout, /has no accounts: nobody signs in, so there is nothing to add/);
  for (const fn of ['cancel_${distribution_name}_users', 'cancel_${distribution_name//-/_}_users']) {
    const cancel = bash(`distribution_name=excalidraw ; declare -f ${fn} > /dev/null && ${fn}`, env);
    assert.strictEqual(cancel.status, 0, `${fn}: ${cancel.stderr}`);
    assert.match(cancel.stdout, /nothing to remove/, fn);
  }
  assert.ok(!fs.existsSync(log), 'nothing ran in the container');
});

test('the builder refuses a bad image name and a bad project name, before it changes anything', () => {
  const p = project('excalidraw');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', DDEV_LOG: path.join(p.root, 'ddev.log') };
  const fn = 'trim_project_name() { : ; } ; drop_database() { echo dropped ; } ; ddev_nodejs_version() { echo 24 ; } ; ddev_up() { : ; } ;';
  const image = bash(`${fn} excalidraw_build`, { ...env, PROJECT_NAME: 'site2', EXCALIDRAW_IMAGE: 'Excalidraw; rm -rf /' });
  assert.notStrictEqual(image.status, 0);
  assert.match(image.stdout, /takes an image name such as excalidraw\/excalidraw:latest/);
  const name = bash(`${fn} excalidraw_build`, { ...env, PROJECT_NAME: 'My_Site' });
  assert.notStrictEqual(name.status, 0);
  assert.match(name.stdout, /must be small letters, digits and dashes/);
  for (const r of [image, name]) assert.doesNotMatch(r.stdout, /dropped/, 'nothing was dropped');
  assert.ok(!fs.existsSync(path.join(p.root, 'dev', 'site2')), 'no folder was made');
});

test('the builder serves plain files with nginx, no database, Node.js of the workspace, and a memory cap', () => {
  const builder = fs.readFileSync(path.join(PKG, 'scripts', 'functions', 'fun-excalidraw.sh'), 'utf8');
  assert.match(builder, /ddev config --project-type=php --webserver-type=nginx-fpm --docroot=public --project-name=\$\{PROJECT_NAME\} \\\n\s+--omit-containers=db --nodejs-version=\$\(ddev_nodejs_version\)/);
  const p = project('excalidraw');
  const r = bash(`excalidraw_write_ddev_config "${p.dir}" excalidraw/excalidraw:latest`);
  assert.strictEqual(r.status, 0, r.stderr);
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'config.excalidraw.yaml'), 'utf8'), /EXCALIDRAW_IMAGE=excalidraw\/excalidraw:latest/);
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'docker-compose.excalidraw-memory.yaml'), 'utf8'), /mem_limit: 256m/);
});

test('the site scripts come from the tarball or folder EXCALIDRAW_STEPS_SOURCE names', () => {
  const p = project('excalidraw');
  const src = fs.mkdtempSync(path.join(os.tmpdir(), 'excalidraw-source-'));
  fs.mkdirSync(path.join(src, 'site'));
  fs.writeFileSync(path.join(src, 'site', 'localize-build.js'), '// localize\n');
  fs.writeFileSync(path.join(src, 'site', 'fetch-build.sh'), '# fetch\n');
  const folder = bash(`excalidraw_fetch_site_scripts "${p.dir}"`, { EXCALIDRAW_STEPS_SOURCE: src, DDEV_LOG: path.join(p.root, 'ddev.log') });
  assert.strictEqual(folder.status, 0, folder.stderr + folder.stdout);
  assert.ok(fs.existsSync(path.join(p.dir, '.webship-site-scripts', 'localize-build.js')));
  assert.ok(!fs.existsSync(path.join(p.root, 'ddev.log')), 'nothing ran in the container');
  const empty = fs.mkdtempSync(path.join(os.tmpdir(), 'excalidraw-empty-'));
  fs.mkdirSync(path.join(empty, 'site'));
  const none = bash(`excalidraw_fetch_site_scripts "${p.dir}"`, { EXCALIDRAW_STEPS_SOURCE: empty });
  assert.notStrictEqual(none.status, 0);
  assert.match(none.stdout, /has no site\/localize-build\.js/);
});

test('a build that still names an outside host is not self-contained', () => {
  const p = project('excalidraw');
  fs.mkdirSync(path.join(p.dir, 'public'));
  fs.writeFileSync(path.join(p.dir, 'public', 'index.html'), '<script src="https://scripts.simpleanalyticscdn.com/latest.js"></script>');
  assert.notStrictEqual(bash(`excalidraw_is_localized "${p.dir}"`).status, 0);
  fs.writeFileSync(path.join(p.dir, 'public', 'index.html'), '<div id="root"></div><script>window.EXCALIDRAW_ASSET_PATH = ["/"];</script>');
  assert.strictEqual(bash(`excalidraw_is_localized "${p.dir}"`).status, 0);
});

test('the testing hook adds the pack, the tags, the users registry, the whiteboard settings, the dialogs and the address, once', () => {
  const p = project('excalidraw');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' };
  const first = bash(`testing_configure_excalidraw "${p.dir}"`, env);
  assert.strictEqual(first.status, 0, first.stderr + first.stdout);
  const pkg = JSON.parse(fs.readFileSync(path.join(p.dir, 'package.json'), 'utf8'));
  assert.strictEqual(pkg.devDependencies['@webship-js/excalidraw-steps'], '^2.0.0');
  const cucumber = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(cucumber, /'node_modules\/webship-js\/tests\/step-definitions\/\*\*\/\*\.js',.*\n\s+'node_modules\/@webship-js\/excalidraw-steps\/tests\/step-definitions\/\*\*\/\*\.js',/, 'the pack after webship-js');
  assert.match(cucumber, /tags: process\.env\.CUCUMBER_TAGS \|\| 'not @wip and not @must-fail',/, 'the assertions that must fail are left out');
  assert.match(cucumber, /users: \{\},/, 'an empty users registry');
  assert.match(cucumber, /whiteboard: \{ path: '\/', wait: 20, fileAccess: 'download' \},/, 'the whiteboard settings');
  assert.match(cucumber, /css: \{ modal: '\[role="dialog"\]\.Modal' \},/, 'the app\'s dialogs');
  assert.match(cucumber, /javascript: \{ ignore: 'Permissions policy violation: unload is not allowed' \},/, 'the unload line ignored');
  assert.match(cucumber, /process\.env\.LAUNCH_URL \|\| 'https:\/\/site1\.ddev\.site'/, 'the address of the site');
  // The file still loads, and holds what the steps read.
  const config = require(path.join(p.dir, 'cucumber.js'));
  assert.strictEqual(config.default.worldParameters.whiteboard.fileAccess, 'download');
  assert.strictEqual(config.default.worldParameters.selectors.css.modal, '[role="dialog"].Modal');
  const feature = fs.readFileSync(path.join(p.dir, 'tests', 'features', 'site.feature'), 'utf8');
  assert.match(feature, /Given I am on the whiteboard/, 'a first feature');
  // A second run adds nothing and resets nothing.
  const again = bash(`testing_configure_excalidraw "${p.dir}"`, env);
  assert.strictEqual(again.status, 0, again.stderr);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), cucumber, 'the second run changes nothing in cucumber.js');
});

test('the testing hook leaves a project of another platform alone', () => {
  const p = project('drupal');
  const r = bash(`testing_configure_excalidraw "${p.dir}"`, { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' });
  assert.strictEqual(r.status, 0, r.stderr);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), SCAFFOLD);
  assert.strictEqual(r.stdout, '');
});
