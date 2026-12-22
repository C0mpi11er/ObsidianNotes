---
title: BloodHound CE — Kali Linux Setup & Troubleshooting
tags:
  - bloodhound
  - active-directory
  - oscp
  - kali-linux
  - docker
status: complete
---

# Seting up BH Cli
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

> [!TLDR] BloodHound CE Quick Reference
> **Web UI:** `http://127.0.0.1:8080`
>
> **CLI:** `./bloodhound-cli`
>
> **Deployment:** SpecterOps BloodHound CE using Docker Compose
>
> **Containers:** BloodHound + PostgreSQL + Neo4j
>
> **Main workflow:** Install Docker → Check environment → Install BloodHound once → Start containers → Log in → Import SharpHound data.

## 1. Understand the Two Installations

> [!ABSTRACT] Kali Package vs SpecterOps CLI
>
> | Component | Purpose |
> |---|---|
> | `bloodhound-setup` | Initializes Kali's packaged deployment |
> | `bloodhound-start` | Starts the Kali package's services |
> | `bloodhound-cli` | Manages the containerized BloodHound deployment |
> | Docker | Runs BloodHound and its database containers |
> | PostgreSQL | Stores application data |
> | Neo4j | Stores graph data and attack-path relationships |
> | SharpHound | Collects Active Directory data |
>
> [!WARNING] Port Conflict
> Both deployments may try to bind Neo4j to host port `7474`. Avoid running both simultaneously unless you deliberately configure separate ports.

## 2. Install and Verify Docker

- [ ] Check package availability.

  > [!EXAMPLE] Commands
  > ```bash
  > sudo apt update
  > apt policy docker.io docker-compose
  > ```

- [ ] Install Docker if it is missing.

  > [!EXAMPLE] Commands
  > ```bash
  > sudo apt install -y docker.io docker-compose
  > sudo systemctl enable --now docker
  > ```

- [ ] Verify Docker and Compose v2.

  > [!EXAMPLE] Commands
  > ```bash
  > sudo docker version
  > sudo docker compose version
  > ```
  >
  > **Expected:** Both commands return version information. BloodHound CLI requires a supported Compose v2 setup.

## 3. Prepare the BloodHound CLI

- [ ] Navigate to the directory containing the downloaded CLI.

  > [!EXAMPLE] Commands
  > ```bash
  > cd /opt
  > ls -lh bloodhound-cli*
  > chmod +x bloodhound-cli
  > ```

- [ ] Inspect the CLI version and available commands.

  > [!EXAMPLE] Commands
  > ```bash
  > ./bloodhound-cli version
  > ./bloodhound-cli help
  > ```

- [ ] Run the environment check.

  > [!EXAMPLE] Commands
  > ```bash
  > ./bloodhound-cli check
  > ```

  > [!SUCCESS] Expected Result
  > - Docker and Compose checks pass.
  > - Production and development YAML files download.
  > - Environment checks complete successfully.

## 4. First-Time Installation

- [ ] Review the configuration and installation options.

  > [!EXAMPLE] Commands
  > ```bash
  > ./bloodhound-cli config
  > ./bloodhound-cli install --help
  > ```

- [ ] Initialize BloodHound.

  > [!EXAMPLE] Command
  > ```bash
  > ./bloodhound-cli install
  > ```

  > [!WARNING] Run Once
  > The install command initializes the server configuration, builds the containers, and creates the default administrator with a generated password. It is intended for first-time setup, not routine startup.

- [ ] Start the containers.

  > [!EXAMPLE] Command
  > ```bash
  > ./bloodhound-cli up
  > ```

- [ ] Verify the deployment.

  > [!EXAMPLE] Command
  > ```bash
  > ./bloodhound-cli running
  > ```

  > [!SUCCESS] Expected Containers
  > - `bhce_bloodhound` — web application
  > - `bhce_postgres` — application database
  > - `bhce_neo4j` — graph database

## 5. Access and Authentication

- [ ] Open the web interface.

  > [!EXAMPLE] URL
  > ```text
  > http://127.0.0.1:8080
  > ```

- [ ] Log in with the generated administrator credentials.

  > [!NOTE]
  > The configuration may show `admin` as the principal name. Retrieve or reset the actual password if the generated credential is unavailable.

- [ ] If necessary, inspect password-reset options.

  > [!EXAMPLE] Command
  > ```bash
  > ./bloodhound-cli resetpwd --help
  > ```

  > [!WARNING] Credentials
  > Never publish the CLI configuration or installation output without redacting passwords and tokens. If a password is exposed, rotate it.

## 6. Daily Operations

> [!CHECK] Quick Command Reference
>
> | Task | Command |
> |---|---|
> | Start services | `./bloodhound-cli up` |
> | Check running containers | `./bloodhound-cli running` |
> | View logs | `./bloodhound-cli logs` |
> | Inspect configuration | `./bloodhound-cli config` |
> | Inspect configuration options | `./bloodhound-cli config --help` |
> | Stop containers | `./bloodhound-cli down` |
> | Check environment | `./bloodhound-cli check` |
> | Update container images | `./bloodhound-cli update` |
> | Reset admin password | `./bloodhound-cli resetpwd --help` |
>
> Run these commands from the directory containing `bloodhound-cli`, or use its absolute path.

## 7. Troubleshooting

### A. Port 7474 is already in use

> [!DANGER] Error
> ```text
> failed to bind host port for 127.0.0.1:7474
> address already in use
> ```

- [ ] Identify the process listening on the port.

  > [!EXAMPLE] Commands
  > ```bash
  > sudo ss -lntp | grep ':7474'
  > ps -fp 10719
  > ```
  >
  > Replace `10719` with the PID actually reported on your machine.

- [ ] If the process is confirmed to be the standalone Neo4j instance started by Kali's BloodHound setup, stop it gracefully.

  > [!EXAMPLE] Command
  > ```bash
  > sudo kill -TERM <PID>
  > ```

- [ ] Confirm that the port is free.

  > [!EXAMPLE] Command
  > ```bash
  > sudo ss -lntp | grep ':7474'
  > ```

- [ ] Start the containerized deployment again.

  > [!EXAMPLE] Commands
  > ```bash
  > ./bloodhound-cli up
  > ./bloodhound-cli running
  > ```

  > [!NOTE]
  > `systemctl stop neo4j` may fail if Neo4j was started directly by `bloodhound-setup` rather than registered as a systemd service. Inspect the process before stopping it.

### B. Containers are not running

> [!EXAMPLE] Commands
> ```bash
> ./bloodhound-cli running
> ./bloodhound-cli logs
> sudo docker ps -a
> ```

Check container status, startup errors, database health, and port conflicts before attempting another installation.

### C. Docker is unavailable

> [!EXAMPLE] Commands
> ```bash
> sudo systemctl status docker --no-pager
> sudo systemctl enable --now docker
> sudo docker compose version
> ```

### D. BloodHound is running but the UI won't load

> [!EXAMPLE] Commands
> ```bash
> ./bloodhound-cli running
> sudo ss -lntp | grep ':8080'
> ./bloodhound-cli logs
> ```

Verify that the BloodHound container is running and that host port `8080` is listening.

## 8. Import Active Directory Data

> [!ABSTRACT] Lab Workflow
>
> 1. Obtain SharpHound from a trusted source.
> 2. Run collection in your authorized AD lab using suitable domain credentials and execution context.
> 3. Retrieve the resulting ZIP archive.
> 4. Log in to BloodHound.
> 5. Upload the SharpHound ZIP through the data-ingestion interface.
> 6. Analyse domain relationships, privileged accounts, ACLs, and attack paths.
>
> [!WARNING] Collector Compatibility
> Use a collector version compatible with your BloodHound deployment and follow the lab's rules of engagement.

## 9. Cleanup and Safety

> [!DANGER] Destructive Command
> ```bash
> ./bloodhound-cli uninstall
> ```
>
> This command removes BloodHound containers, images, and volume data. **Do not use it as a troubleshooting shortcut.** Confirm backups and understand the data-loss implications first.

> [!SUCCESS] Final Checklist
> - [ ] Docker and Compose work.
> - [ ] CLI environment check passes.
> - [ ] BloodHound installation completed once.
> - [ ] All three containers are running.
> - [ ] PostgreSQL and Neo4j report healthy.
> - [ ] Web UI loads on port `8080`.
> - [ ] Administrator credentials work and are secured.
> - [ ] SharpHound data imports successfully.

> [!TLDR] The Commands to Remember
> ```bash
> ./bloodhound-cli check
> ./bloodhound-cli install   # First-time setup only
> ./bloodhound-cli up
> ./bloodhound-cli running
> ./bloodhound-cli logs
> ./bloodhound-cli down
> ```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

