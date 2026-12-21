#!/usr/bin/env bash

# workspace-name: Excalidraw (a whiteboard, self-contained)

# Installed by the Excalidraw plugin (plugins.sh --install excalidraw); __WORKSPACE__ is the workspace it was installed into.
#
# Build a whiteboard site in containers: the whiteboard's official build, taken out of its official image and made
# self-contained (its fonts served by the site, no web analytics, no collaboration server), served as plain files at
# https://<name>.ddev.site. It is the site the step pack is tested on. No accounts.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="excalidraw";
distribution_title="Excalidraw";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build an ${distribution_title} whiteboard site in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/excalidraw/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/excalidraw/args/arg-excalidraw.sh || exit 1 ;

shift $#;

excalidraw_build ;
