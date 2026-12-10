# Build environment

This app is edited on this machine and built, run and tested on a remote VM.
niobium-client is already built on the VM at `~/niobium-client` and the `fog`
CLI is installed and logged in there. Nothing FHE-related needs to be installed
locally, and Docker is not used. If this machine does have OpenFHE or a
niobium-client checkout (an existing project often brings one), ignore it:
build and run on the VM only.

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
- **`README.md` is yours to replace** with the app's own README, unless this
  folder already held a project with its own README: then keep that one and
  add to it. Leave `SETUP.md` as it is.
- **If a run aborts after `fog submit`**, check `./vm.sh "fog list | sed -n 1,6p"`
  (newest job first) and release any job left in flight with `fog cancel <id>`.

## If this folder already held a project

The design skill is written for a new application and has no path for existing
code. Do not restart at its Stage 1 and do not regenerate the project.

- **Keep the project's files.** Never write a generated `README.md`,
  `Makefile`, `CMakeLists.txt`, `run.sh`, `run_test.sh` or `.gitignore` over
  an existing file of that name; add to the existing one or ask.
- **Git-ignore the project's build outputs before the first `./vm.sh` run.**
  Anything a command creates on the VM that is not git-ignored is copied back
  and replaces the local file of the same name (for example a binary built
  for this machine in the source folder).
- **Paths git tracks but the VM does not need** (a vendored `niobium-client`
  submodule, large data) go in `.vmignore`, one pattern per line; `vm.sh`
  then leaves them out in both directions.
- **A project written for stock OpenFHE** builds against the VM's
  niobium-client OpenFHE, which is the only OpenFHE there;
  `find_package(OpenFHE)` already resolves to it. It links only together with
  `libnbfhetch`: the error `undefined reference to 'openfhe_cprobe_...'`
  means add `find_package(NiobiumFhetch REQUIRED)` and link
  `Niobium::niobium_fhetch` (plus `add_link_options(-Wl,--no-as-needed)` if a
  program still fails to link). In a hand-written Makefile replace
  `/usr/local/include/openfhe` and `/usr/local/lib` with
  `$NIOBIUM_CLIENT_DIR/vendor/lib/openfhe/include/openfhe` and
  `$NIOBIUM_CLIENT_DIR/vendor/lib/openfhe/lib`, and add
  `-L$NIOBIUM_CLIENT_DIR/vendor/lib/niobium-client/lib -lnbfhetch` with a
  matching `-Wl,-rpath`. Do not install another OpenFHE on the VM.
- **To run such a project on the Fog**, follow the skill's
  `references/niobium-client-fog-variant.md` ("instrument, don't redesign")
  and the four-program split of Stage 8, then Stage 10. The ring dimension
  must be 65536 (`SetRingDim(65536)`), otherwise the program stops with
  "Ring dimension N is not compatible with Niobium Hardware". The output of
  the original program is the reference to compare to.
- **A project that already uses niobium-client** must not build the client:
  do not run project scripts that call `make -C <client>` or
  `git submodule update` (for the Fog starter kit: `scripts/build_task.sh`,
  `scripts/setup.sh --build`). Run only the project's own cmake step, pointed
  at the VM's client (starter kit: `cmake -S . -B build -DNIOBIUM_SDK_BUILD=ON
  -DNB_CLIENT_DIR="$NIOBIUM_CLIENT_DIR"`, single-quoted for `vm.sh`). The
  VM's client can be newer than the version the project pinned; when the same
  code now fails at run time, change the project's code, and tell the user
  what changed. The client on the VM cannot be replaced.
