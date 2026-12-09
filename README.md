# Niobium hackathon app template

Write your FHE application on your own laptop with your own coding agent, and
build, run and test it on your Niobium VM.

You will be assigned a VM for the Seattle Hackathon, along with its address and
login. If you have trouble getting connected to it, talk to an event moderator.

## Setup (once)

1. Create your repository from this template and clone it to your laptop.
2. Let your laptop log in to your VM without a password prompt (run this in
   your own terminal; the username is always `fog`):

   ```bash
   ssh-copy-id fog@YOUR.VM.ADDRESS
   ```

3. Tell the template where your VM is:

   ```bash
   cp vm.env.example vm.env      # then edit VM_HOST
   ./vm.sh "fog list"            # confirms the connection and your Fog login
   ```

4. Install the FHE design skill into this folder:

   ```bash
   npx skills add NiobiumInc/niobium-skills --skill fhe-application-design
   ```

## Build your app

Start your coding agent in this folder and describe the application you want.
When the skill asks about the build environment, the answer is in `AGENTS.md`:
everything runs on the VM through `./vm.sh "<command>"`.

Commit and push from your laptop as usual. Keys, ciphertexts and build output
stay on the VM. `vm.env` holds your VM's address and is never committed.
