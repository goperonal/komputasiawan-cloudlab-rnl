# Modul Praktikum Komputasi Awan (Cloud Computing Lab)

Repositori ini memuat materi dan kode praktikum komputasi awan (*Cloud Computing & DevOps*) yang telah dimodernisasi ke standar industri terbaru (2024–2026). Materi mencakup konsep **Virtualisasi Lokal**, **Configuration Management**, **Containerization**, **Container Orchestration**, dan **Infrastructure as Code (IaC)**.

---

## 📚 Daftar Isi & Peta Materi

```
Cloud-Lab-1/
├── 1. Virtualisasi & Otomasi Lokal
│   ├── Vagrant-SingleVM/          # Dasar pembuatan 1 VM Ubuntu 22.04 LTS
│   ├── Vagrant-MultipleVM/        # Multi-VM & Puppet configuration
│   ├── Vagrant-Shell/             # 3-Tier Web Cluster (Web, LB, DB) via Bash Provisioning
│   └── Vagrant-Ansible/           # 3-Tier Web Cluster via Ansible Playbook & HAProxy
│
├── 2. Containerization
│   └── Docker-Multi/              # Multi-container Azure Voting App (Flask + Redis 7)
│
├── 3. Container Orchestration (Kubernetes)
│   ├── Kubernetes-Cluster/        # Deployment & Service AKS + Managed Identity ACR
│   └── Kubernetes-Scaling/        # Resource Request/Limit & Autoscaling (HPA)
│
└── 4. Infrastructure as Code (Terraform)
    ├── Terraform-Provisioning/    # Azure VM Provisioning (HAProxy + 2x Apache)
    └── Terraform-Applications/    # Deployment CMS WordPress & Moodle LMS (PHP 8.x)
```

---

## 🛠️ Prasyarat Perangkat Lunak (Tools)

* **Virtualisasi Lokal:** [Vagrant](https://www.vagrantup.com/) & [VirtualBox](https://www.virtualbox.org/) (atau QEMU/Parallels untuk Mac Apple Silicon)
* **Container:** [Docker Engine](https://docs.docker.com/) atau [OrbStack](https://orbstack.dev/)
* **Cloud & Orchestration:** [Azure CLI (`az`)](https://learn.microsoft.com/en-us/cli/azure/), [Kubectl](https://kubernetes.io/docs/tasks/tools/), dan [Terraform](https://www.terraform.io/)

---

## 🚀 Panduan Eksekusi Per Modul

### 1. Docker Multi-Container (`Docker-Multi`)
Aplikasi pemungutan suara (*voting*) interaktif berbasis Python Flask dan database in-memory Redis 7.

> [!NOTE]
> **Anti-Konflik Port:** Frontend web berjalan di port `8080` (bukan port sistem 80), dan database Redis diisolasi 100% di dalam internal network sehingga tidak bertabrakan dengan Docker/Redis lokal Anda.

```bash
cd Docker-Multi

# 1. Jalankan aplikasi kontainer
docker compose up -d --build

# 2. Buka di browser
# http://localhost:8080

# 3. Matikan kontainer setelah selesai
docker compose down
```

---

### 2. Kubernetes Cluster & Scaling (`Kubernetes-Cluster` & `Kubernetes-Scaling`)
Men-deploy dan meng-autoscale aplikasi voting di Azure Kubernetes Service (AKS).

```bash
# 1. Hubungkan AKS ke ACR menggunakan Azure Managed Identity (Modern Standard)
cd Kubernetes-Cluster
bash attach-acr.sh

# 2. Deploy aplikasi ke cluster Kubernetes
kubectl apply -f azure-vote-all-in-one-redis.yaml

# 3. Cek status pod dan public IP service
kubectl get pods
kubectl get service azure-vote-front --watch

# 4. Autoscaling (HPA)
cd ../Kubernetes-Scaling
kubectl apply -f azure-vote-all-in-one-redis.yaml
kubectl apply -f hpa.yaml

# Pantau status autoscaling
kubectl get hpa
```

---

### 3. Vagrant & Configuration Management (`Vagrant-*`)
Membangun klaster server virtual di lingkungan lokal.

#### A. Vagrant Ansible (Rekomendasi)
Membangun arsitektur 3 VM (2 Web Server Apache + 1 HAProxy Load Balancer) yang dikonfigurasi otomatis menggunakan Ansible:
```bash
cd Vagrant-Ansible

# Jalankan seluruh VM dan provisioning
vagrant up

# Tes Load Balancer melalui port forward host:
# http://localhost:8090 (Load Balancer)
# http://localhost:8091 (Web Server 1)
# http://localhost:8092 (Web Server 2)

# Hentikan/hapus VM jika sudah selesai
vagrant destroy -f
```

#### B. Vagrant Shell
```bash
cd Vagrant-Shell
vagrant up
```

---

### 4. Terraform Cloud Provisioning (`Terraform-*`)
Membuat infrastruktur virtual machine dan aplikasi di Microsoft Azure.

```bash
cd Terraform-Provisioning

# 1. Login ke Azure CLI
az login

# 2. Inisialisasi Terraform
terraform init

# 3. Buat file tfvars dari template
cp terraform.tfvars.example terraform.tfvars

# 4. Review & Deploy infrastruktur
terraform plan
terraform apply

# 5. Hapus resource setelah selesai praktikum (mencegah biaya cloud)
terraform destroy
```

---

## 🛡️ Catatan Perubahan & Modernisasi

1. **OS Base Image:** Diperbarui dari `Ubuntu 20.04 LTS (Focal)` ke `Ubuntu 22.04 LTS (Jammy)`.
2. **Kubernetes API:** Menghapus label usang `"beta.kubernetes.io/os"` $\rightarrow$ diperbarui menjadi `kubernetes.io/os: linux`.
3. **Azure Authentication:** Mengganti skrip Service Principal manual dengan metode resmi **Azure Managed Identity** (`--attach-acr`).
4. **Alokasi Sumber Daya:** Alokasi RAM VM lokal dioptimalkan menjadi 512 MB per VM agar aman dijalankan di laptop dengan RAM 8 GB.
5. **Docker Compose:** Mengadopsi spesifikasi Docker Compose V2 modern tanpa tag `version: '3'` dan mengisolasi port jaringan internal.
