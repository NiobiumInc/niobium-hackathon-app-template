# Setup

You will be assigned a VM for the Seattle Hackathon, along with its address and
login. If you have trouble getting connected to it, talk to an event moderator.

## Once

1. Create your repository from this template and clone it to your laptop.

   Already have a project? Keep its repository and add the template to it
   instead (run in your project's folder, with a clone of this template
   beside it):

   ```bash
   T=../niobium-hackathon-app-template
   cp -n $T/vm.sh $T/vm.env.example $T/AGENTS.md $T/CLAUDE.md $T/SETUP.md .
   cat $T/.gitignore >> .gitignore       # append; keep your own lines
   ```

   `cp -n` does not overwrite. If your project already has an `AGENTS.md`,
   append the template's to it; if it has a `CLAUDE.md`, add the line
   `@AGENTS.md` to it. If your project contains its own copy of
   niobium-client (a `niobium-client/` folder or git submodule) or large data
   files, keep them off the VM before step 3:

   ```bash
   echo "niobium-client/" >> .vmignore
   ```

   Then continue with step 2 in your project's folder.
2. Let your laptop log in to your VM without a password prompt (run this in
   your own terminal; the username is always `fog`):

   ```bash
   ssh-copy-id fog@YOUR.VM.ADDRESS
   ```

3. Tell the template where your VM is:

   ```bash
   cp vm.env.example vm.env              # then edit VM_HOST
   ./vm.sh "fog list | tail -3"          # confirms the connection and your Fog login
   ```

4. Install the FHE design skill into this folder:

   ```bash
   npx skills add NiobiumInc/niobium-skills --skill fhe-application-design
   ```

## Build your app

Start your coding agent in this folder and describe the application you want.
`AGENTS.md` tells the agent how this setup works: everything builds and runs on
the VM through `./vm.sh "<command>"`.

Commit and push from your laptop as usual. Keys, ciphertexts and build output
stay on the VM. `vm.env` holds your VM's address and is never committed.
