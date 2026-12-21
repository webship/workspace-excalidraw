#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Accepted for the Build menu: the whiteboard is the site the step pack is tested on, with or without it.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Accepted for the Build menu: the site has no accounts, so nothing is added.')
parser.add_argument('-m', '--excalidraw-image',
                    default="",
                    help='The image the whiteboard\'s build is taken from, excalidraw/excalidraw:latest by default. Example: --excalidraw-image excalidraw/excalidraw:latest')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the site in a browser when it is ready.')
ARGEOF
