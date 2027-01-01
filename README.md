# datalab-purl

This repository contains a simple resolver for links to entries in different
[*datalab*](https://github.com/datalab-org/datalab) instances that are part of the
[*datalab* federation](https://github.com/datalab-org/datalab-federation).

The latest *datalab* federation list is pushed to ghcr.io and this repository
builds the ghcr.io/datalab-org/datalab-purl image with nginx configs containing
the appropriate redirects.
This container runs at https://purl.datalab-org.io and resolves prefixed refcode links to the
correct instance, e.g., https://purl.datalab-org.io/demo:1234 resolves to item
`1234` on the *datalab* demo instance at https://demo-datalab-org.io/1234.

## Deployment and maintenance

Deployment is handled by the Ansible playbook in `ansible/`, run from the
`deploy.yml` workflow after each push to `main` and on a weekly schedule (so
that base image security patches and federation updates are picked up). As
well as launching the container, the playbook keeps the certbot image and
weekly certificate renewal cron job up to date (`ansible/roles/ssl`).

The playbook also secures the host with roles shared with
[datalab-ansible-terraform](https://github.com/datalab-org/datalab-ansible-terraform),
which is included as a submodule in `vendor/` (run `git submodule update --init`
after cloning). These disable password SSH logins, configure fail2ban, and enable
unattended upgrades, which reboot the host at 02:00 when required. To run only
these roles, use `--tags hardening`.

Obtaining the initial TLS certificate on a new server temporarily replaces
the running container, so it only runs when requested explicitly:

```shell
ansible-playbook -i inventory.yml playbook.yml --tags all,setup
```

Dependabot (`.github/dependabot.yml`) watches the nginx, Python and certbot
images, the GitHub Actions versions (pinned to commit SHAs) and the Ansible
Python requirements. The Ansible collections in `ansible/requirements.yml` are
pinned to commits on GitHub and must be updated manually.
