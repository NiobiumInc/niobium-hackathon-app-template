# Build environment

This app is edited on this machine and built, run and tested on a remote VM.
niobium-client is already built on the VM at `~/niobium-client` and the `fog`
CLI is installed and logged in there. Nothing FHE-related is installed locally,
and Docker is not used.

Run every build, run and test command through `./vm.sh`:

```bash
./vm.sh "<command>"          # e.g. ./vm.sh "./run_test.sh --sim"
```

`vm.sh` copies this folder to the VM, then runs the command there with
`NIOBIUM_CLIENT_DIR` set, so a generated `run.sh` uses its local (non-container)
mode. Output and the exit code come back unchanged.

Files matched by `.gitignore` are not copied and persist on the VM between
runs. Keep build output, key material, ciphertexts and traces git-ignored so
they stay on the VM and out of the repository.
