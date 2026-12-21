#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Excalidraw project in this workspace.')
parser.add_argument('-r', '--rebuild',
                    action='store_true',
                    default=False,
                    help='Take the whiteboard\'s build out of its image again (a newer image, after a pull) and make it self-contained.')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--files',
                    action='store_true',
                    default=False,
                    help='Count the files the site serves, with a fingerprint of its page and manifest, and the front page\'s answer, to compare test runs.')
ARGEOF
