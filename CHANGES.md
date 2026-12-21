# Eventsite - Changes Made (21 Dec 2026)

Replace / add these files in your GitHub project, then commit and push.

## Files to REPLACE
- `main.tf` - region fixed to eu-north-1, instance t3.large, 35 GB disk,
  ports added for Jenkins 8085, SonarQube 9000, Grafana 30030,
  Frontend 30080, Prometheus 30090. Variables for region / instance / key / AMI.
  IMPORTANT: change `key_name` and check `ami_id` for your region before `terraform apply`.
  t3.large costs money - stop the instance after the demo.
- `Jenkinsfile` - now 8 stages: Checkout, Backend Tests, SonarQube,
  Docker Build, Trivy Scan, Kubernetes Deploy, Monitoring, Smoke Test.
  Backend test failure will now fail the pipeline (old file used `|| true`).

## Files to ADD (new)
- `sonar-project.properties` - SonarQube project settings
- `ansible/ansible.cfg`
- `ansible/inventory.ini` - replace with your EC2 IP + key path
- `ansible/playbook.yml` - configuration management proof
- `tests/package.json`
- `tests/playwright.config.js`
- `tests/e2e/home.spec.js` - Playwright tests: title, Sign In/Sign Up, competitions
- `.github/workflows/ci.yml` - GitHub Actions CI + Trivy scan
- `DEVOPS_PROOF_CHECKLIST.md` - screenshot list for all 8 tools

## How to commit
```bash
# Copy the files into your local Eventsite folder, keeping the same folders.
git status
git add .
git commit -m "Add Ansible, Playwright, SonarQube, Trivy, GitHub Actions; fix Terraform and Jenkinsfile"
git push origin main
```

## Next step on AWS
Do NOT share AWS keys or passwords.
Run Step 0 tool audit, then redo each tool one by one and take screenshots
as listed in DEVOPS_PROOF_CHECKLIST.md.
