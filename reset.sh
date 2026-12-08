#!/usr/bin/env bash
# Reset the lab to its original content (deletes and rebuilds all workspaces).
exec bash "$(dirname "${BASH_SOURCE[0]}")/setup.sh"
