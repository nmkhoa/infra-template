infra-template-final
====================

This infra-template is config-driven. Edit `config.env` and run `bootstrap.sh` to start Traefik and prepare the host.

Structure:
- config.env.template     # copy/rename to config.env and edit
- traefik/                # Traefik compose & config
- github-runners.yml      # runner compose which reads config.env
- bootstrap.sh            # creates folders, starts traefik
- backend/                # sample backend docker-compose (place in backend repo)
- frontend-workflow.yml   # sample workflow for frontend repo
- backend-workflow.yml    # sample workflow for backend repo

Quick start:
1. Upload this folder to server: /opt/infra-template
2. Copy config.env.template -> config.env and edit values.
3. chmod 600 config.env
4. Run `sudo /opt/infra-template/bootstrap.sh`
5. Register runners using registration tokens (see README and bootstrap output).
6. Add workflows to each repo and push to develop to trigger deploys.

Security notes:
- Do not store long-lived GH PAT in files. Use registration tokens.
- Protect config.env (chmod 600). It contains deployment paths and domain names.
- Backup traefik ACME file (traefik-acme volume or traefik/acme.json) and /var/www.
