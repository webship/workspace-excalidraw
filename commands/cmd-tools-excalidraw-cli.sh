#!/usr/bin/env bash

# Installed by the Excalidraw plugin (plugins.sh --install excalidraw); __WORKSPACE__ is the workspace it was installed into.
#
# The tools of an Excalidraw site of this workspace, in its container: what the site is, the build taken again, the
# log, and the files it serves.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="excalidraw";

ARGPARSE_DESCRIPTION="The tools of an Excalidraw site of __WORKSPACE__: status, the build taken again, the log, the files it serves"
source ${WORKSPACE_SCRIPTS}/plugins/excalidraw/args/arg-excalidraw-cli.sh || exit 1 ;

shift $#;

excalidraw_cli_tool ;
