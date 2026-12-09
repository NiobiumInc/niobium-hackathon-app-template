# Build environment

This app is edited on this machine and built, run and tested on a remote VM.
niobium-client is already built on the VM at `~/niobium-client` and the `fog`
CLI is installed and logged in there. Nothing FHE-related is installed locally,
and Docker is not used.

Run every build, run and test command through `./vm.sh`:

```bash
./vm.sh "<command>"          # e.g. ./vm.sh "./run_test.sh --sim"
./vm.sh --pull <path>        # fetch a git-ignored file or folder from the VM
```

`vm.sh` copies this folder to the VM, runs the command there, then copies back
any file the command created or changed. Output and the exit code come back
unchanged. On the VM it sets `NIOBIUM_CLIENT_DIR`,
`CMAKE_PREFIX_PATH` (so `find_package(NiobiumFhetch)` and OpenFHE resolve with
no `-D` flags) and `NBCC_FHETCH_SIM`, and puts `fog` on `PATH`.

## Answers to the FHE design skill's setup questions

- **Build environment:** a local niobium-client build, not the container. The
  checkout is `$HOME/niobium-client` on the VM and is already built. Searching
  this machine for it finds nothing; that is expected. Generate `run.sh` with
  `MODE_DEFAULT=local`.
- **Implementation path:** OpenFHE (C++). Do not use the nb DSL for this
  event, even where the skill recommends it for newcomers. Do not ask the user
  this question; if they ask for the DSL themselves, tell them it is not
  supported on the event VMs and to check with an event moderator.
- **Environment smoke test (Stage 0):** already done. Skip it.
- **Execution:** run everything yourself through `./vm.sh`.
- **Fog target:** the FPGA (`--target=FOG`).

## Rules that differ from the skill's defaults

- **`~/niobium-client` on the VM is read-only.** Read anything in it freely
  (headers, examples, docs) and build against it. Never create or change files
  inside it, and do not run `make` or `cmake` there. It is a prebuilt install.
- **Running niobium-client's example programs is fine** when the user wants
  to. They write keys and results into the current directory, so run them from
  the app folder (e.g. `./vm.sh '$NIOBIUM_CLIENT_DIR/build/examples/mult_client build/mult_keys 7 13'`)
  and tell the user where the output went.
- **Paths to niobium-client are VM paths.** A variable such as
  `NC="${NIOBIUM_CLIENT_DIR:-/opt/niobium-client}"` expands on this machine to
  the wrong value. Either rely on the exported `CMAKE_PREFIX_PATH` (plain
  `cmake -S . -B build && cmake --build build -j` works), or single-quote the
  command so `$NIOBIUM_CLIENT_DIR` expands on the VM.
- **This folder is the source of truth.** Files a command creates or changes
  on the VM are copied back here after it finishes. Git-ignored files are the
  exception: they stay on the VM and are never copied either way (use
  `./vm.sh --pull <path>` to fetch one). Delete or rename files here, not on
  the VM; a file removed only on the VM is restored by the next call.
- **Design scripts (Python, numpy)** can run on the VM through `./vm.sh`
  (numpy is installed there) or locally in a `.venv`. For other Python
  packages, create a `.venv` on the VM; do not install system-wide.
- **Append to `.gitignore`, never replace it.** It keeps `vm.env` (the VM's
  address) out of the repository, and `vm.sh` refuses to run without that
  line. Keep build output, key material, ciphertexts and traces git-ignored so
  they stay on the VM.
- **`README.md` is yours to replace** with the app's own README. Leave
  `SETUP.md` as it is.
- **If a run aborts after `fog submit`**, check `./vm.sh "fog list | tail -5"`
  and release any job left in flight with `fog cancel <id>`.
