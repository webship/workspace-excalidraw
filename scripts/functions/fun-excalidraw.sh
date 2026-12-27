#!/usr/bin/env bash

# Excalidraw for the Webship Workspace: make a whiteboard site in containers (the whiteboard's official build, taken
# out of its official image and made self-contained: its fonts served by the site, no web analytics, no collaboration
# server), and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install excalidraw` in core/scripts/plugins/excalidraw/functions/, where bootstrap sources
# it after the core's own functions. The site is plain files: the build goes in public/ of the project folder, and the
# web container of a project of type php (nginx, no database) serves them. The whiteboard has no server side: what a
# person draws stays in their browser.
#
# DDEV has no project type for a whiteboard, so the project is recognised by a file (.ddev/config.excalidraw.yaml,
# written by the builder), and four names are the ones the core's tools look for:
#   set_excalidraw_users          an empty list: the site has no accounts   (cmd-tools-add-users.sh <project> excalidraw)
#   add_excalidraw_users          says so, and adds nothing                (the same tool)
#   cancel_excalidraw_users       says so, and removes nothing             (cmd-tools-cancel-users.sh <project> excalidraw)
#   testing_configure_excalidraw  the step pack in the testing stack       (cmd-tools-testing.sh <project>)

# The step pack a site is tested with, the release line it is required at, and where its site scripts come from: the
# pack's site/ folder, from npm, or from the tarball or folder EXCALIDRAW_STEPS_SOURCE names.
readonly EXCALIDRAW_STEPS_PACKAGE='@webship-js/excalidraw-steps';
readonly EXCALIDRAW_STEPS_VERSION='^2.0.0';

# The image the build comes from (the official one; the step pack was proven on its build of May 2026).
readonly EXCALIDRAW_DEFAULT_IMAGE='excalidraw/excalidraw:latest';

# The site has no accounts: nobody signs in. The list is empty, so the core's tools find the plugin's list and add
# or remove nothing.
function set_excalidraw_users() {
  users=();
}

# Is this folder a site of this plugin? The builder leaves .ddev/config.excalidraw.yaml in it.
function excalidraw_is_project() {
  [ -f "${1}/.ddev/config.excalidraw.yaml" ] ;
}

# Is the build in it made self-contained? localize-build.js leaves its fonts and no analytics script.
function excalidraw_is_localized() {
  [ -f "${1}/public/index.html" ] && ! grep -q 'simpleanalytics\|cdn\.digitaloceanspaces\.com' "${1}/public/index.html" ;
}

# Go to the project a tool was asked about, or say why not.
function excalidraw_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! excalidraw_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not an Excalidraw project (it has no .ddev/config.excalidraw.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the site: the image its build came from, and a memory cap for the web
# container (it serves plain files: 256 MB is plenty).
function excalidraw_write_ddev_config() {
  local project_path="$1" image="$2";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.excalidraw.yaml" <<YAMLEOF
# A whiteboard site in this project: the official build of ${image}, made self-contained, in public/. Written by
# the Excalidraw builder of the workspace; build again rather than editing by hand.
web_environment:
  - EXCALIDRAW_IMAGE=${image}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.excalidraw-memory.yaml" <<'YAMLEOF'
# A memory cap, so a site on a shared machine never takes more than its share.
# Written by the Excalidraw builder of the workspace.
services:
  web:
    mem_limit: 256m
YAMLEOF
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for input when a
# builder runs in the background.
function excalidraw_exec() {
  ddev exec "$*" < /dev/null ;
}

# The step pack's site scripts (fetch-build.sh and localize-build.js) into .webship-site-scripts/ of the project:
# from the tarball or folder EXCALIDRAW_STEPS_SOURCE names, else from npm at the release line of this plugin (npm
# runs in the web container).
function excalidraw_fetch_site_scripts() {
  local project_path="$1" dir="$1/.webship-site-scripts" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${EXCALIDRAW_STEPS_SOURCE:-}" ] && [ -d "${EXCALIDRAW_STEPS_SOURCE}/site" ] ; then
    cp -a "${EXCALIDRAW_STEPS_SOURCE}/site/." "${dir}/" || return 1 ;
  elif [ -n "${EXCALIDRAW_STEPS_SOURCE:-}" ] && [ -f "${EXCALIDRAW_STEPS_SOURCE}" ] ; then
    tar -xzf "${EXCALIDRAW_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    excalidraw_exec "cd /tmp && rm -f webship-js-excalidraw-steps-*.tgz && npm pack --silent '${EXCALIDRAW_STEPS_PACKAGE}@${EXCALIDRAW_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-excalidraw-steps-*.tgz -C /var/www/html/.webship-site-scripts --strip-components=2 package/site && rm -f webship-js-excalidraw-steps-*.tgz" || return 1 ;
  fi
  [ -f "${dir}/localize-build.js" ] || { echo "The step pack ${EXCALIDRAW_STEPS_PACKAGE} has no site/localize-build.js." ; return 1 ; } ;
}

# The official build out of its image into public/: the image is pulled (about 95 MB; Docker itself tries a layer
# again when its download fails), a container is created but never started, and its /usr/share/nginx/html is copied
# out.
function excalidraw_copy_build() {
  local project_path="$1" image="$2" container="" ;
  docker pull -q "${image}" < /dev/null > /dev/null || { echo "The image ${image} could not be pulled." ; return 1 ; } ;
  container="$(docker create "${image}" < /dev/null)" || return 1 ;
  rm -rf "${project_path}/public" "${project_path}/public.tmp" ;
  if ! docker cp "${container}:/usr/share/nginx/html" "${project_path}/public.tmp" < /dev/null > /dev/null ; then
    docker rm -f "${container}" < /dev/null > /dev/null 2>&1 ;
    return 1 ;
  fi
  docker rm -f "${container}" < /dev/null > /dev/null 2>&1 ;
  mv "${project_path}/public.tmp" "${project_path}/public" && chmod -R a+rX "${project_path}/public" ;
}

# Make the build self-contained, with the step pack's script, in the web container: the fonts the build loads from
# a public CDN point at its own copies, the web analytics script goes, and the font weights it misses are made.
function excalidraw_localize() {
  excalidraw_exec "node /var/www/html/.webship-site-scripts/localize-build.js /var/www/html/public" || return 1 ;
  excalidraw_is_localized "$1" || { echo "The build still names an outside host." ; return 1 ; } ;
}

# One ddev config, start, restart or delete at a time on this machine: each one can recreate DDEV's shared router, and two at
# once can leave it removed, taking every *.ddev.site address down. The lock is the one the dashboard and the core's
# ddev wrapper hold (WORKSPACE_DDEV_LOCK names another file); a caller that holds it already says so with
# DDEV_ROUTER_LOCK_HELD, and then it is not taken again. The wait for it is plugin_excalidraw_lock_wait seconds
# (core/config/plugin.excalidraw.settings.yml, 1800 by default). With no flock on the machine the command runs as before.
function excalidraw_ddev_locked() {
  local lock="${WORKSPACE_DDEV_LOCK:-${WORKSPACE_ROOT}/.ddev-router.lock}" wait="${plugin_excalidraw_lock_wait:-1800}" fd rc ;
  [[ "${wait}" =~ ^[0-9]+$ ]] || wait=1800 ;
  if [ -n "${DDEV_ROUTER_LOCK_HELD:-}" ] || ! command -v flock > /dev/null 2>&1 || ! { exec {fd}>> "${lock}" ; } 2> /dev/null ; then
    "$@" ;
    return $? ;
  fi
  if ! flock -x -n "${fd}" ; then
    echo "Waiting for another ddev config or start on this machine to finish (${lock})." ;
    if ! flock -x -w "${wait}" "${fd}" ; then
      exec {fd}>&- ;
      echo "The ddev lock ${lock} was not free after ${wait} s." ;
      return 1 ;
    fi
  fi
  ( exec {fd}>&- ; export DDEV_ROUTER_LOCK_HELD=1 ; "$@" ) ;
  rc=$? ;
  exec {fd}>&- ;
  return ${rc} ;
}

# Wait until the web container serves the whiteboard's page: curl asks again every two seconds until it answers, for
# up to plugin_excalidraw_wait seconds (core/config/plugin.excalidraw.settings.yml, 120 by default).
function excalidraw_wait() {
  local limit="${plugin_excalidraw_wait:-120}" ;
  [[ "${limit}" =~ ^[1-9][0-9]*$ ]] || limit=120 ;
  if ddev exec "curl -fsS --retry ${limit} --retry-delay 2 --retry-all-errors --retry-max-time ${limit} --max-time 10 http://127.0.0.1/ | grep -q 'id=\"root\"'" < /dev/null > /dev/null 2>&1 ; then
    return 0 ;
  fi
  echo "The site did not answer within ${limit} s; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# Build a site from nothing: the container, the whiteboard's official build made self-contained, served.
function excalidraw_build() {
  trim_project_name ;
  local image="${EXCALIDRAW_IMAGE:-${EXCALIDRAW_DEFAULT_IMAGE}}" ;
  if ! [[ "${image}" =~ ^[a-z0-9][a-z0-9._/-]*(:[A-Za-z0-9._-]+)?(@sha256:[a-f0-9]{64})?$ ]] ; then
    echo "--excalidraw-image takes an image name such as ${EXCALIDRAW_DEFAULT_IMAGE}, not \"${image}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the site." ;
    exit 1 ;
  fi
  if ! command -v docker > /dev/null ; then
    echo "The builder takes the whiteboard's build out of its image: it needs the docker command." ;
    exit 1 ;
  fi
  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: the site has no accounts; nothing is added." ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  excalidraw_ddev_locked drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # Plain files served by nginx, with no database container.
  excalidraw_ddev_locked ddev config --project-type=php --webserver-type=nginx-fpm --docroot=public --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  excalidraw_write_ddev_config "${project_path}" "${image}" || exit 1 ;

  echo "Taking the whiteboard's build out of ${image}." ;
  excalidraw_copy_build "${project_path}" "${image}" || { echo "The build could not be taken out of ${image}." ; exit 1 ; } ;
  excalidraw_ddev_locked ddev_up start -y < /dev/null || exit 1 ;

  excalidraw_fetch_site_scripts "${project_path}" || { echo "The site scripts could not be fetched from ${EXCALIDRAW_STEPS_PACKAGE}." ; exit 1 ; } ;
  excalidraw_localize "${project_path}" || exit 1 ;
  rm -rf "${project_path}/.webship-site-scripts" ;
  excalidraw_wait || exit 1 ;

  echo "${doc_name} ${PROJECT_NAME} has been built and is served: the whiteboard's build of ${image}, self-contained, with no collaboration server." ;
  echo "Go to https://${PROJECT_NAME}.ddev.site" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The site has no accounts: say so, and add nothing.
function add_excalidraw_users() {
  echo "The Excalidraw site has no accounts: nobody signs in, so there is nothing to add." ;
  return 0 ;
}

# The site has no accounts: say so, and remove nothing.
function cancel_excalidraw_users() {
  echo "The Excalidraw site has no accounts: nobody signs in, so there is nothing to remove." ;
  return 0 ;
}

# What the site serves (the number of its files, a fingerprint of its page and manifest) and the front page's
# answer: to compare test runs.
function excalidraw_files() {
  excalidraw_exec "cd /var/www/html/public && echo files \$(find . -type f | wc -l) && sha256sum index.html manifest.webmanifest && echo front page \$(curl -fsS -o /dev/null -w '%{http_code}' http://127.0.0.1/)" ;
}

# What cmd-tools-excalidraw-cli.sh does: the first of --rebuild, --logs, --files that was asked for; with none of
# them, what the site is.
function excalidraw_cli_tool() {
  trim_project_name ;
  excalidraw_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    excalidraw_ddev_locked ddev start -y < /dev/null || exit 1 ;
  fi

  local image ;
  image="$(sed -n 's/^[[:space:]]*-[[:space:]]*EXCALIDRAW_IMAGE=//p' .ddev/config.excalidraw.yaml | head -n 1)" ;
  image="${image:-${EXCALIDRAW_DEFAULT_IMAGE}}" ;

  if [ "${REBUILD}" == 'yes' ] ; then
    excalidraw_copy_build "$(pwd)" "${image}" || exit 1 ;
    excalidraw_fetch_site_scripts "$(pwd)" || exit 1 ;
    excalidraw_localize "$(pwd)" || exit 1 ;
    rm -rf .webship-site-scripts ;
    excalidraw_wait || exit 1 ;
    echo "The build of ${image} again, self-contained, at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${FILES}" == 'yes' ] ; then
    excalidraw_files || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: the whiteboard at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    echo "Build: ${image}" ;
    echo "Self-contained: $(excalidraw_is_localized . && echo 'yes (its fonts served by the site, no web analytics)' || echo 'no: take the build again with --rebuild')" ;
    echo "Collaboration server: none (live collaboration and shareable links do not work)" ;
    echo "Answering: $(ddev exec "curl -fsS http://127.0.0.1/ | grep -q 'id=\"root\"'" < /dev/null > /dev/null 2>&1 && echo 'yes' || echo 'no')" ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of an Excalidraw project. The core's testing_configure calls this in the project
# folder once webship-js is scaffolded and before the dependencies are installed; for a project that is not one of
# this plugin it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives
# cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, an empty users registry
# (the site has no accounts), the pack's whiteboard settings, the app's dialogs for webship-js's modal steps, a line
# Chromium logs that is not the app's fault, and the address of the site, and writes a first feature when the project
# has none of its own. Every part is skipped when it is already there, so a second run adds what the first missed and
# never resets a suite.
function testing_configure_excalidraw() {
  local project_path="$1";
  excalidraw_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Excalidraw: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Excalidraw step pack (${EXCALIDRAW_STEPS_PACKAGE} ${EXCALIDRAW_STEPS_VERSION}).";
  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${EXCALIDRAW_STEPS_PACKAGE}" "${EXCALIDRAW_STEPS_VERSION}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, os, re, sys

project, pack, version, address = sys.argv[1:5]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src
name = os.path.basename(cucumber_file)

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  %s: the step definitions of %s' % (name, pack))

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  %s: the tags that keep the assertions that must fail out of a normal run' % name)

def world_block():
    m = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
    if not m:
        sys.exit("  cucumber.js has no worldParameters block to add the whiteboard settings to.")
    return m, m.group(1) + '  '

world, pad = world_block()
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    src = src[:world.end()] + '\n' + pad + '// The site has no accounts: nobody signs in.\n' + pad + 'users: {},' + src[world.end():]
    print('  %s: an empty users registry (the site has no accounts)' % name)

world, pad = world_block()
if not re.search(r"^[ \t]*whiteboard:[ \t]*\{", src, re.M):
    block = [
        pad + "// The whiteboard: its path on the site, how long a step waits for the app (seconds), and how files come and",
        pad + "// go in Chromium (\"download\": as downloads and through the file chooser).",
        pad + "whiteboard: { path: '/', wait: 20, fileAccess: 'download' },",
    ]
    src = src[:world.end()] + '\n' + '\n'.join(block) + src[world.end():]
    print('  %s: the whiteboard settings of the step pack' % name)

# The app's dialogs, for webship-js's modal steps: the side panel holds other role="dialog" nodes.
if 'modal:' not in src:
    css = re.search(r"^([ \t]*)css:[ \t]*\{[ \t]*\},?", src, re.M)
    if css:
        src = src[:css.start()] + css.group(1) + "css: { modal: '[role=\"dialog\"].Modal' }," + src[css.end():]
        print('  %s: the app\'s dialogs for the modal steps of webship-js' % name)

# A line Chromium logs for the app's own unload listener: not the app's fault.
if 'unload is not allowed' not in src:
    js = re.search(r"^([ \t]*)javascript:[ \t]*\{", src, re.M)
    if js:
        src = src[:js.end()] + " ignore: 'Permissions policy violation: unload is not allowed'," + src[js.end():]
    else:
        world, pad = world_block()
        src = src[:world.end()] + '\n' + pad + "javascript: { ignore: 'Permissions policy violation: unload is not allowed' }," + src[world.end():]
    print('  %s: a line Chromium logs for the app\'s unload listener is ignored' % name)

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  %s: the address of the site (%s)' % (name, address))

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the site yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/excalidraw/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for drawing, undo, an export and a reset" ;
  fi
}
