#!/usr/bin/env bash
# Copy this folder to the build VM and run a command there.
# Usage: ./vm.sh "<command>"     e.g.  ./vm.sh "./run_test.sh --sim"
#        ./vm.sh --pull <path>   copy a file or folder from the VM back here
set -euo pipefail
cd "$(dirname "$0")"

[ -f vm.env ] || { echo "Missing vm.env. Run: cp vm.env.example vm.env, then set VM_HOST." >&2; exit 2; }
. ./vm.env
: "${VM_HOST:?Set VM_HOST in vm.env, e.g. VM_HOST=fog@1.2.3.4}"
[ $# -gt 0 ] || { echo "Usage: ./vm.sh \"<command>\"  |  ./vm.sh --pull <path>" >&2; exit 2; }

# The app lands in ~/apps/<this folder's name> on the VM.
APP="apps/$(basename "$PWD")"
APP_Q=$(printf %q "$APP")
NC="${VM_NIOBIUM_CLIENT_DIR:-\$HOME/niobium-client}"

# --pull: the sync below is one-way, so files a command creates on the VM
# only reach this machine when pulled.
if [ "$1" = "--pull" ]; then
    [ $# -eq 2 ] || { echo "Usage: ./vm.sh --pull <path>" >&2; exit 2; }
    P="${2%/}"
    mkdir -p "$(dirname "$P")"
    exec rsync -az "$VM_HOST:$APP_Q/$(printf %q "$P")" "$(dirname "$P")/"
fi

# 1. Copy source to the VM. Files matched by .gitignore (build output, keys,
#    ciphertexts) are neither copied nor deleted, so they persist on the VM.
#    Anything else on the VM that is not in this folder is deleted.
ssh "$VM_HOST" "mkdir -p $APP_Q"
rsync -az --delete --exclude .git --exclude .claude --exclude .agents --exclude .venv \
      --exclude-from=.gitignore ./ "$VM_HOST:$APP_Q/"

# 2. Run the command there against the VM's niobium-client build. The exports
#    let cmake's find_package and local simulator replay find that build
#    without any path being passed from this machine.
ssh "$VM_HOST" "cd $APP_Q && \
  export NIOBIUM_CLIENT_DIR=$NC PATH=\$HOME/.local/bin:\$PATH && \
  export CMAKE_PREFIX_PATH=\$NIOBIUM_CLIENT_DIR/vendor/lib/niobium-client:\$NIOBIUM_CLIENT_DIR/vendor/lib/openfhe && \
  export NBCC_FHETCH_SIM=\$NIOBIUM_CLIENT_DIR/vendor/lib/niobium-client/bin/fhetch_sim && \
  bash -c $(printf %q "$*")"
