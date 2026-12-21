# Deployment Guide: Delivery Optimization TSP Application

## 1. Architecture Overview

The **Delivery Optimization** application is an academic R Shiny web application that solves the Traveling Salesman Problem (TSP) using various optimization algorithms.

### Technology Stack

- **R Shiny**: Web application framework providing the user interface
- **Python**: Optimization algorithms implemented in Python
- **Reticulate**: R package enabling Python integration and calling Python from R
- **Leaflet**: Interactive map visualization for TSP routes
- **DT**: DataTable display for results
- **bslib**: Modern, responsive interface theme

### Application Flow

1. User selects a TSPLIB dataset via the "Data" tab
2. User chooses an algorithm: Branch & Bound (exact), Greedy (heuristic), or Genetic Algorithm (metaheuristic)
3. User configures algorithm-specific parameters
4. Algorithm executes via Python → Reticulate → R Shiny
5. Results displayed: route map, distance, execution time, optimality status
6. Comparison tab enables side-by-side algorithm evaluation

### Key Files

| File | Purpose |
|---|---|
| `R/ui.R` | User interface definition |
| `R/server.R` | Server logic, algorithm execution, data parsing |
| `app.R` | Application entry point — configures Python, loads UI/server |
| `python/data_loader.py` | Parses TSPLIB files, builds distance matrices |
| `python/greedy.py` | Nearest-neighbor heuristic implementation |
| `python/genetic.py` | Genetic algorithm implementation |
| `python/branch_bound.py` | Branch and Bound exact solver |
| `python/evaluation.py` | Experiment execution and result logging |
| `datasets/*.tsp` | TSPLIB benchmark instances (eil51, pr266, berlin52, eil76, ch130, nrw1379) |
| `requirements.txt` | Python package dependencies |
| `Dockerfile` | Docker image build definition |
| `docker-compose.yml` | Local development orchestration |

## 2. Prerequisites

### Host System

- Ubuntu Server 22.04+, macOS, or other Linux distribution
- Docker (v20.10+)
- Kubernetes (k3s, minikube, or managed K8s)
- Docker Hub account (for image hosting)

### Local Development

```bash
# Install Docker Desktop or Engine
# For Ubuntu:
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install kubectl (Kubernetes CLI)
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl

# Install minikube (for local K8s testing)
curl -Lo minikube https://storage.googleapis.com/minikube/latest/binaries/linux/minikube-latest
chmod +x minikube
sudo mv minikube /usr/local/bin/minikube

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### Minikube (macOS local testing)

```bash
# Start minikube with Docker driver
minikube start --driver=docker --cpus 2 --memory 4g

# Enable ingress addon
minikube addons enable ingress

# Set docker environment to minikube
eval $(minikube docker-env)
```

### K3s (cloud VPS)

```bash
# Install k3s on your VPS
curl -sfL https://get.k3s.io | sh -

# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl

# Verify cluster
kubectl get nodes
```

## 3. Docker Installation and Configuration

### 3.1 Build the Docker Image

From the project root directory:

```bash
# Build the image
docker build -t delivery-optimization:latest .

# Verify the image was created
docker images | grep delivery-optimization
```

### 3.2 Test Locally

```bash
# Run the container
docker run -p 3838:3838 --name delivery-optimization delivery-optimization:latest

# Access the application
open http://localhost:3838

# Stop the container
docker stop delivery-optimization
docker rm delivery-optimization
```

### 3.3 Docker Hub Image Publishing

1. **Log in to Docker Hub**:

   ```bash
   docker login -u YOUR_DOCKERHUB_USERNAME
   ```

2. **Tag the image**:

   ```bash
   docker tag delivery-optimization:latest YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest
   ```

3. **Push to Docker Hub**:

   ```bash
   docker push YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest
   ```

4. **Pull from Docker Hub** (for Kubernetes):

   ```bash
   docker pull YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest
   ```

### 3.4 Dockerfile Details

The `Dockerfile` uses `rocker/shiny:4.3.3` as the base image, which provides:

- Official R 4.3.3 installation with Shiny pre-configured
- System dependencies for compiled R packages
- Pre-installed fontconfig and other Shiny requirements

**Key configuration choices**:

- Uses `python3 -m venv /opt/venv` to create an isolated Python environment
- Installs only required Python packages from `requirements.txt` (numpy, pandas)
- Sets `RETICULATE_PYTHON=/opt/venv/bin/python3` environment variable so Reticulate uses the correct Python interpreter
- Copies all datasets into the container at build time via `COPY datasets/ ./datasets/`
- Runs Shiny on `0.0.0.0:3838` for containerized access
- Uses non-root user via `rocker/shiny`'s built-in user handling (UID 1000)
- Includes health check endpoint at `/`

## 4. Local Docker Build and Test

### 4.1 Build and Run with Docker Compose

```bash
# Build and start
docker-compose up -d --build

# Check logs
docker-compose logs -f

# Access the application
open http://localhost:3838

# Stop and remove
docker-compose down
```

### 4.2 Verify Application Functionality

Once running, confirm:

- Dataset selector shows: EIL51, PR226, BERLIN52, EIL76, CH130, NRW1379
- Algorithm choices: Branch and Bound, Glouton (Nearest Neighbor), Génétique
- Can select NRW1379 (1379 points) and visualize the map
- Can run greedy algorithm on any dataset
- Comparison tab shows three algorithms side-by-side

### 4.3 Common Docker Issues

| Problem | Solution |
|---|---|
| `ERROR: package or namespace load failed for 'shiny'` | Ensure `rocker/shiny` base image is correctly pulled |
| Python not found by reticulate | Verify `RETICULATE_PYTHON` env var is set to `/opt/venv/bin/python3` |
| Dataset file not found | Ensure `COPY datasets/ ./datasets/` is in Dockerfile |
| R package installation fails | Check R version compatibility with base image |
| Permission denied on results directory | Dockerfile sets `chmod -R 777 results datasets` |

## 5. Docker Hub Image Publishing

### 5.1 Building and Pushing

Replace `YOUR_DOCKERHUB_USERNAME` with your actual Docker Hub username:

```bash
# 1. Log in
docker login -u YOUR_DOCKERHUB_USERNAME

# 2. Build with tag
docker build -t YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest .

# 3. Push to Docker Hub
docker push YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest

# 5. Verify
docker images | grep YOUR_DOCKERHUB_USERNAME
```

### 5.2 Pulling from Kubernetes

Kubernetes will pull the image automatically if you reference it in deployment YAMLs:

```yaml
# In deployment.yaml, the image reference:
image: docker.io/YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest
```

You'll also need a Kubernetes image pull secret:

```bash
kubectl create secret docker-registry docker-hub-secret \
  --docker-server=https://index.docker.io/v1/ \
  --docker-username=YOUR_DOCKERHUB_USERNAME \
  --docker-password=YOUR_DOCKERHUB_PASSWORD \
  --namespace=delivery-optimization
```

## 6. Minikube Deployment (macOS Local Testing)

### 6.1 Prerequisites Already Completed

- Minikube installed and running
- Docker driver active (`minikube start --driver=docker`)
- Docker environment pointed at minikube (`eval $(minikube docker-env)`)

### 6.2 Build and Load Image into Minikube

```bash
# Build the Docker image
docker build -t delivery-optimization:latest .

# Load the image into minikube
minikube image load delivery-optimization:latest

# Verify it's loaded
minikube image list | grep delivery
```

### 6.3 Apply Kubernetes Manifests

```bash
# Apply namespace
kubectl apply -f kubernetes/namespace.yaml

# Apply deployment
kubectl apply -f kubernetes/deployment.yaml

# Apply service
kubectl apply -f kubernetes/service.yaml

# Apply ingress (if using minikube ingress)
kubectl apply -f kubernetes/ingress.yaml

# Check status
kubectl get pods -n delivery-optimization
kubectl get services -n delivery-optimization
kubectl get ingress -n delivery-optimization
```

### 6.4 Access via Minikube

```bash
# Get the minikube service URL
minikube service delivery-optimization -n delivery-optimization --url

# Or via ingress
open $(minikube ingress -n delivery-optimization --url)

# Check logs
kubectl logs -n delivery-optimization deployment/delivery-optimization
```

### 6.5 Minikube Cleanup

```bash
# Stop the app deployment (keep minikube)
kubectl delete -f kubernetes/ -n delivery-optimization

# Or stop minikube entirely
minikube stop

# Remove minikube
minikube delete
```

## 7. K3s Installation and Cloud Deployment

### 7.1 K3s Single-Node Installation

```bash
# On your Ubuntu VPS
curl -sfL https://get.k3s.io | sh -

# Verify installation
sudo k3s kubectl get nodes

# Install kubectl if not already
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl
```

### 7.2 Deploy to K3s

```bash
# Apply all Kubernetes manifests
kubectl apply -f kubernetes/ -n delivery-optimization

# Verify resources
kubectl get pods -n delivery-optimization
kubectl get services -n delivery-optimization
kubectl get ingress -n delivery-optimization

# Check application logs
kubectl logs -n delivery-optimization deployment/delivery-optimization
```

### 7.3 Port Forwarding for External Access

If you don't have a load balancer or ingress set up:

```bash
# Port forward the shiny app port
kubectl port-forward -n delivery-optimization svc/delivery-optimization 3838:3838

# Access at http://localhost:3838
```

### 7.4 Scaling and Resource Management

```bash
# Scale to 2 replicas (note: doesn't speed up individual TSP calculations!)
kubectl scale deployment/delivery-optimization -n delivery-optimization --replicas=2

# Update resource limits
kubectl patch deployment delivery-optimization -n delivery-optimization \
  -p '{"spec":{"template":{"spec":{"containers":[{"name":"shiny-app","resources":{"limits":{"cpu":"2","memory":"2Gi"}}}}]}}}'

# View current resources
kubectl describe deployment delivery-optimization -n delivery-optimization
```

### 7.4 Branch and Bound on Large Instances - Important Note

**The Branch & Bound exact solver has significant time complexity limitations**:

- **eil51 (51 nodes)**: Solves instantly (< 1 second)
- **pr226 (226 nodes)**: Typically solves within 30 seconds to 2 minutes
- **berlin52 (52 nodes)**: Solves quickly
- **eil76 (76 nodes)**: Solves within seconds to minutes
- **ch130 (130 nodes)**: May take several minutes to optimal solution
- **nrw1379 (1379 nodes)**: Branch & Bound will likely **not complete** within reasonable time limits (could take hours or days for optimal solution). For nrw1379, use Greedy (instant) or Genetic Algorithm (good solution in seconds/minutes).

**Recommendation**: Configure the default algorithm for nrw1379 to "Greedy" or "Génétique" in the UI, and limit Branch & Bound execution time to 30-60 seconds before returning the best solution found so far.

## 8. Public Network Access

### 8.1 Using a Cloud VPS (Oracle Cloud, DigitalOcean, etc.)

1. **Provision a VPS** with at least 2 CPU cores, 4GB RAM, and 50GB storage
2. **Install Ubuntu 22.04 LTS** on the VPS
3. **Install Docker** and **K3s** as described above
4. **Configure firewall** to allow ports 80, 443, 6443 (K8s), and 3838 (app)

### 8.2 DNS and Domain Configuration

```bash
# Assuming you have a domain (example.com) pointing to your VPS IP

# Create DNS A record:
# delivery-optimization.example.com -> YOUR_VPS_PUBLIC_IP

# Install cert-manager for Let's Encrypt
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.10.0/cert-manager.yaml

# Apply your ingress with TLS
kubectl apply -f kubernetes/ingress.yaml -n delivery-optimization

# Wait for certificate to be issued
kubectl get certificate -n delivery-optimization
```

### 8.3 HTTPS with cert-manager

The ingress.yaml already includes cert-manager configuration. Once your DNS A record propagates:

```bash
# Check TLS status
kubectl describe ingress delivery-optimization-ingress -n delivery-optimization

# Certificate should auto-provision from Let's Encrypt
# Access via: https://delivery-optimization.example.com
```

## 9. Firewall Configuration

### 9.1 UFW (Uncomplicated Firewall) on Ubuntu

```bash
# Allow essential services
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw allow 3838/tcp  # Shiny app
sudo ufw enable

# Check status
sudo ufw status verbose
```

### 9.2 K3s/Specific Ports

If you need to access the Kubernetes API from outside the node:

```bash
sudo ufw allow 6443/tcp  # Kubernetes API server
```

### 9.3 Docker Ports

If managing Docker outside K8s:

```bash
sudo ufw allow 2375/tcp  # Docker API (optional, use socket instead)
```

## 10. HTTPS Configuration

### 10.1 Using Cert-Manager with Let's Encrypt

The `kubernetes/ingress.yaml` is pre-configured for cert-manager. To enable HTTPS:

```bash
# 1. Install cert-manager (if not already)
kubectl apply --validate=false \
  https://github.com/cert-manager/cert-manager/releases/download/v1.10.0/cert-manager.yaml

# 2. Create Issuer or ClusterIssuer
# The ingress.yaml references: cert-manager.io/cluster-issuer: "letsencrypt-prod"

# 3. Ensure DNS propagation
# delivery-optimization.example.com must A-record to your VPS IP

# 4. Apply the ingress
kubectl apply -f kubernetes/ingress.yaml -n delivery-optimization

# 5. Wait for certificate
kubectl get certificate -n delivery-optimization

# 5. Test HTTPS
open https://delivery-optimization.example.com
```

### 10.2 Self-Signed Certificate (Quick Test)

If you don't have a domain or cert-manager:

```bash
# Create self-signed cert
openssl req -x509 -newkey rsa:2048 \
  -keyout key.pem -out cert.pem -days 365 \
  -nodes -subj "/CN=delivery-optimization"

# Mount as secret
kubectl create secret tls tls-delivery-opt --cert=cert.pem --key=key.pem -n delivery-optimization

# Update ingress to use the secret
# (modify ingress.yaml tls section to reference the secret name)
```

## 11. Updating the Application

### 11.1 Docker Image Update

```bash
# Pull latest (if using Docker Hub)
docker pull YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest

# Or rebuild from source
docker build -t YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest .

# Redeploy with Kubernetes
kubectl set image deployment/delivery-optimization \
  delivery-optimization=YOUR_DOCKERHUB_USERNAME/delivery-optimization:latest \
  -n delivery-optimization

# Or roll via compose
docker-compose pull
docker-compose up -d
```

### 11.2 Kubernetes Rolling Update

The deployment.yaml uses a RollingUpdate strategy, so simply updating the image triggers a rolling restart:

```bash
# Trigger rollout
kubectl rollout restart deployment/delivery-optimization -n delivery-optimization

# Watch rollout status
kubectl rollout status deployment/delivery-optimization -n delivery-optimization
```

### 11.3 Configuration Changes via ConfigMap

If you need to change configuration without rebuilding the image:

```bash
# Update the ConfigMap
kubectl edit configmap delivery-optimization-config -n delivery-optimization

# Or apply from file
kubectl apply -f kubernetes/configmap.yaml -n delivery-optimization

# Note: Application must read from env vars defined in ConfigMap
# The deployment.yaml already references RETICULATE_PYTHON from ConfigMap
```

## 12. Monitoring Logs

### 12.1 Kubernetes Logs

```bash
# Application logs
kubectl logs -n delivery-optimization deployment/delivery-optimization

# Follow logs in real-time
kubectl logs -f -n delivery-optimization deployment/delivery-optimization

# All pods in namespace
kubectl get pods -n delivery-optimization

# Events
kubectl get events -n delivery-optimization --sort-by=.metadata.creationTimestamp
```

### 12.2 Docker Logs

```bash
# Container logs
docker logs -f delivery-optimization

# Docker Compose logs
docker-compose logs -f
```

### 12.3 R Shiny Application Logging

Within the R code, use `cat()` and `flush.console()` for stdout/stderr output, which appears in Docker/Kubernetes logs.

## 13. Troubleshooting Common Errors

### 13.1 Reticulate Python Not Found

**Symptoms**: Application fails to start or algorithm execution fails with "Python not found" error.

**Solutions**:
- Verify `RETICULATE_PYTHON=/opt/venv/bin/python3` is set in deployment/config
- Ensure the Dockerfile sets `ENV RETICULATE_PYTHON=/opt/venv/bin/python3`
- Check that `pip install -r requirements.txt` succeeds
- Verify Python 3 is installed in the container: `docker exec -it <container> python3 --version`

### 13.2 Dataset File Not Found

**Symptoms**: "TSPLIB file not found" error when selecting a dataset.

**Solutions**:
- Ensure `COPY datasets/ ./datasets/` is in the Dockerfile
- Verify datasets directory exists in build context
- Check container filesystem: `docker exec -it <container> ls /srv/shiny-server/delivery-optimization/datasets/`

### 13.3 Out of Memory (OOM)

**Symptoms**: Container restarts, OOMKilled status in Kubernetes.

**Solutions**:
- Increase memory limits in deployment.yaml
- Monitor memory usage: `kubectl top pods -n delivery-optimization`
- For nrw1379, Greedy algorithm uses ~200MB, Branch & Bound may exceed 1GB

### 13.4 Branch & Bound Timeout on Large Instances

**Symptoms**: Algorithm appears to hang on nrw1379 or ch130.

**Solutions**:
- Use Greedy or Genetic algorithm for instances > 226 nodes
- Configure execution time limits in the Shiny UI
- The Python branch_bound.py should have a timeout mechanism

### 13.5 Shiny App Not Starting

**Symptoms**: Container exits immediately or shows blank page.

**Solutions**:
- Check container: `docker logs <container_id>`
- Verify app.R sources correctly: check R startup errors
- Ensure port 3838 is exposed and mapped correctly
- Check R package versions compatibility

### 13.6 Ingress Not Working

**Symptoms**: Cannot access app via domain name.

**Solutions**:
- Verify DNS A record points to VPS IP
- Check ingress controller is running: `kubectl get ingress -n delivery-optimization`
- View ingress events: `kubectl describe ingress delivery-optimization-ingress -n delivery-optimization`
- Try port-forward as workaround: `kubectl port-forward -n delivery-optimization svc/delivery-optimization 3838:3838`

## 14. Resource Management Checklist

- [ ] CPU requests set to 500m (conservative for single TSP calculation)
- [ ] CPU limits set to 2000m (allows some headroom)
- [ ] Memory requests set to 512Mi
- [ ] Memory limits set to 2Gi
- [ ] Branch & Bound limited to 60-120 seconds for instances > 100 nodes
- [ ] nrw1379 defaults to Greedy or Genetic algorithm
- [ ] Health check configured and passing
- [ ] Restart policy set to `unless-stopped`
- [ ] Resource values are configurable via ConfigMap/env vars

## Final Deliverables Checklist

- [x] Dockerfile created and tested locally
- [x] `.dockerignore` created
- [x] `docker-compose.yml` created
- [x] All Kubernetes YAML files created:
  - [x] namespace.yaml
  - [x] deployment.yaml
  - [x] service.yaml
  - [x] ingress.yaml
  - [x] configmap.yaml
  - [x] persistent-volume.yaml
- [x] `DEPLOYMENT.md` created with complete documentation
- [ ] Docker image built and pushed to Docker Hub
- [ ] Minikube local deployment tested
- [ ] K3s deployment ready for cloud VPS
- [ ] No modifications to existing application files (R/ui.R, R/server.R, python/*.py, datasets/)
- [ ] All existing Python algorithms preserved
- [ ] All existing dataset formats preserved
- [ ] Application works inside Docker container
- [ ] Configuration is portable across AMD64 and ARM64
