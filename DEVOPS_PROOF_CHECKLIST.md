# DevOps Proof Checklist - Eventsite

Redo each tool on AWS, one by one. Take the screenshot after each step.
Use these file names for upload.

## Step 0 - Installed tools audit
- `00-aws-tool-versions.png` - git, docker, kubectl, minikube, terraform,
  ansible, java, node, trivy, jenkins versions

## 1. VCS - Git + GitHub
- `01-github-repo.png` - GitHub repository page
- `01-git-clone-log.png` - clone on EC2 + `git log --oneline -5`

## 2. Docker
- `02-docker-images.png` - `docker images`
- `02-docker-ps.png` - `docker ps`
- `02-website-open.png` - website open in browser

## 3. Orchestration - Kubernetes / minikube
- `03-kubectl-pods.png` - `kubectl get pods -n nascon` (all Running)
- `03-kubectl-svc.png` - `kubectl get svc -n nascon`

## 4. Automation - Terraform + Ansible
- `04-terraform-plan.png` - `terraform plan`
- `04-terraform-apply.png` - `terraform apply` output with public IP
- `04-ansible-playbook.png` - `ansible-playbook playbook.yml`, PLAY RECAP failed=0

## 5. CI/CD - Jenkins (+ GitHub Actions)
- `05-jenkins-pipeline.png` - pipeline stages all green
- `05-github-actions.png` - GitHub Actions run success (optional, extra proof)

## 6. Testing - Playwright
Run:
```bash
cd tests
npm install
npx playwright install --with-deps chromium
BASE_URL=http://<EC2-IP>:30080 npm test
```
- `06-playwright-report.png` - 3 tests passed

## 7. Monitoring - Prometheus + Grafana
- `07-prometheus-targets.png` - Prometheus Status > Targets (UP)
- `07-grafana-dashboard.png` - Grafana dashboard with graphs

## 8. DevSecOps - SonarQube + Trivy
SonarQube (example):
```bash
docker run -d --name sonarqube -p 9000:9000 sonarqube:lts-community
# Open http://<EC2-IP>:9000, login admin/admin, change password, create token
```
Trivy (example):
```bash
trivy image --severity HIGH,CRITICAL nascon-backend:latest
trivy image --severity HIGH,CRITICAL nascon-frontend:latest
```
- `08-sonarqube-report.png` - SonarQube project dashboard
- `08-trivy-scan.png` - Trivy scan table

## Viva - one line each
1. Git is the tool, GitHub hosts the repo.
2. Container shares host kernel; VM has its own OS.
3. Kubernetes self-heals, scales, rolling updates.
4. Terraform creates infrastructure; Ansible configures servers.
5. CI builds/tests every push; CD deploys passing builds.
6. Playwright tests the real browser like a user.
7. Prometheus collects metrics; Grafana visualises them.
8. SonarQube checks code quality; Trivy scans images for vulnerabilities.
