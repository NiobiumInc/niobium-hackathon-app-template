# Build environment

This app is edited on this machine and built, run and tested on a remote VM.
niobium-client is already built on the VM at `~/niobium-client` and the `fog`
CLI is installed and logged in there. Nothing FHE-related is installed locally,
and Docker is not used.

Run every build, run and test command through `./vm.sh`:

```bash
./vm.sh "<command>"          # e.g. ./vm.sh "./run_test.sh --sim"
./vm.sh --pull <path>        # copy a file or folder from the VM back here
```

`vm.sh` copies this folder to the VM, then runs the command there. Output and
the exit code come back unchanged. On the VM it sets `NIOBIUM_CLIENT_DIR`,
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

- **`~/niobium-client` on the VM is read-only for you.** Read anything in it
  freely (headers, examples, docs) and build against it. Never create or change
  files inside it: do not run `make` or `cmake` there, and run its example
  programs from your app folder, since they write their output to the current
  directory. It is a shared, prebuilt install.
- **Paths to niobium-client are VM paths.** A variable such as
  `NC="${NIOBIUM_CLIENT_DIR:-/opt/niobium-client}"` expands on this machine to
  the wrong value. Either rely on the exported `CMAKE_PREFIX_PATH` (plain
  `cmake -S . -B build && cmake --build build -j` works), or single-quote the
  command so `$NIOBIUM_CLIENT_DIR` expands on the VM.
- **The copy is one-way.** A file a command creates on the VM is deleted by the
  next `./vm.sh` call unless `.gitignore` matches it, and it never appears here
  on its own. Create files that belong in the repository (data, models, twin
  outputs) on this machine, or fetch them with `./vm.sh --pull <path>` in the
  same step that creates them.
- **Design scripts (Python, numpy)** can run on the VM through `./vm.sh`
  (numpy is installed there) or locally in a `.venv`. Their outputs follow the
  one-way rule above.
- **Append to `.gitignore`, never replace it.** It keeps `vm.env` (the VM's
  address) out of the repository. Keep build output, key material, ciphertexts
  and traces git-ignored so they stay on the VM.
- **`README.md` is yours to replace** with the app's own README. Leave
  `SETUP.md` as it is.
- **If a run aborts after `fog submit`**, check `./vm.sh "fog list | tail -5"`
  and release any job left in flight with `fog cancel <id>`.
