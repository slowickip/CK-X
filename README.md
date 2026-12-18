
![Master Kubernetes the Right Way (2)](https://github.com/user-attachments/assets/16edd8d8-5f96-4422-8659-3bb490b77204)

# CK-X Simulator 🚀


A powerful Kubernetes certification practice environment that provides a realistic exam-like experience for kubernetess exam preparation.

> **This fork replaces the k3d/k3s cluster with a real kubeadm cluster running in Multipass VMs**
> (`controlplane` + `node01`, Ubuntu 24.04, containerd, Calico). You `ssh` into real nodes, edit real
> `/etc/kubernetes/manifests`, break and fix the real kubelet and etcd, and every exam starts from a clean
> VM snapshot. See [Real-node cluster (Multipass)](#real-node-cluster-multipass) below.

## Real-node cluster (Multipass)

```
 Mac ─┬─ Docker:  nginx :30080 → webapp, remote-desktop, remote-terminal, facilitator, redis
      │           jumphost "ckad9999"  (kubectl, helm, ssh → nodes)  ──┐
      ├─ Multipass VMs (192.168.252.0/24)                             │
      │     controlplane  kubeadm control plane, etcd, Calico  ◀──────┤
      │     node01        worker                               ◀──────┘
      └─ ckx host agent 127.0.0.1:9999  (restores the "clean" snapshot when an exam starts)
```

### Requirements
- macOS (Apple silicon or Intel) with ~10 GB free RAM
- [Multipass](https://canonical.com/multipass) 1.16.5+: `brew install --cask multipass` (default QEMU driver; snapshots are needed)
- Docker Desktop or OrbStack, `python3`

### Usage
```bash
./ckx cluster up      # first time only, ~10 min: VMs, kubeadm init/join, add-ons, "clean" snapshot
./ckx start           # VMs + host agent + containers  → http://localhost:30080
./ckx stop            # stop everything
```

Other commands:

| Command | What it does |
|---|---|
| `./ckx reset` | Roll every node back to the clean snapshot (also done automatically when an exam starts) |
| `./ckx snapshot` | Re-take the clean snapshot from the current cluster (e.g. after pre-pulling more images) |
| `./ckx status` | VMs, snapshots, nodes, host agent and containers |
| `./ckx ssh node01` | SSH into a node as `candidate` (passwordless `sudo -i`, like the exam) |
| `./ckx kubectl get pods -A` | kubectl on the control plane |
| `./ckx cluster destroy` | Delete the VMs and their snapshots |

Settings live in [`cluster/cluster.env`](cluster/cluster.env) and can be overridden per run, e.g.
`CKX_WORKERS=2 ./ckx cluster up` for a 3-node cluster (needed by the *CKA Advanced Administration* lab,
which uses `node01` and `node02`), or `CKX_K8S_VERSION=1.38`.

### What is in the cluster
- Kubernetes via kubeadm (default v1.37, one minor behind upstream so `kubeadm upgrade` can be practised)
- containerd with systemd cgroups, `crictl` configured
- Calico CNI (NetworkPolicy works), pod CIDR `10.244.0.0/16`
- metrics-server (`kubectl top`), local-path-provisioner (`local-path` default StorageClass)
- `etcdctl`/`etcdutl` on `controlplane`, matching the cluster's etcd version
- `k` alias and completion on every node; common images (nginx, busybox, redis, httpd) pre-pulled in the snapshot

### How the exam flow changed
- `jumphost/scripts/prepare-exam-env.sh` asks the host agent to restore the snapshot, syncs kubeconfig,
  SSH key and node IPs from `cluster/state` (mounted at `/opt/ckx`), then runs the lab setup scripts.
- From the exam terminal: `ssh ckad9999`, then `kubectl ...` or `ssh controlplane` / `ssh node01`.
- If the host agent is not running the exam still starts, but on the un-reset cluster (a warning is logged);
  run `./ckx reset` yourself in that case.
- Lab changes: CKA Core Concepts Q2 (static pod) now targets `node01`; CKA Advanced Administration uses
  `node01`/`node02` instead of `k3d-cluster-agent-0/1`.
- The `kind-cluster/` (k3d) image is no longer used by `docker-compose.yaml`.

## Major Features

- **Realistic exam environment** with web-based interface and remote desktop support
- Comprehensive practice labs for **CKAD, CKA, CKS**, and other Kubernetes certifications
- **Smart evaluation system** with real-time solution verification
- **Docker-based deployment** for easy setup and consistent environment
- **Timed exam mode** with real exam-like conditions and countdown timer 


## 

Watch live demo video showcasing the CK-X Simulator in action:

[![CK-X Simulator Demo](https://img.youtube.com/vi/EQVGhF8x7R4/0.jpg)](https://www.youtube.com/watch?v=EQVGhF8x7R4)

## Installation

#### Linux & macOS
```bash
curl -fsSL https://raw.githubusercontent.com/sailor-sh/CK-X/master/scripts/install.sh | bash
```

#### Windows ( make sure WSL2 is enabled in the docker desktop )
```powershell
irm  https://raw.githubusercontent.com/sailor-sh/CK-X/master/scripts/install.ps1 | iex
```

### Manual Installation
For detailed installation instructions, please refer to our [Deployment Guide](scripts/COMPOSE-DEPLOY.md).

## Community & Support

- Join our [Discord Community](https://discord.gg/6FPQMXNgG9) for discussions and support
- Feature requests and pull requests are welcome

## Adding New Labs

Check our [Lab Creation Guide](docs/how-to-add-new-labs.md) for instructions on adding new labs.

## Contributing

We welcome contributions! Whether you want to:
- Add new practice labs
- Improve existing features
- Fix bugs
- Enhance documentation


## Disclaimer

CK-X is an independent tool, not affiliated with CNCF, Linux Foundation, or PSI. We do not guarantee exam success. Please read our [Privacy Policy](docs/PRIVACY_POLICY.md) and [Terms of Service](docs/TERMS_OF_SERVICE.md) for more details about data collection, usage, and limitations.

## Acknowledgments

- [DIND](https://www.docker.com/)
- [K3D](https://k3d.io/stable/)
- [Node](https://nodejs.org/en)
- [Nginx](https://nginx.org/)
- [ConSol-Vnc](https://github.com/ConSol/docker-headless-vnc-container/)

## License

This project is licensed under the Business Source License 1.1 (BSL 1.1). Personal, educational, research, and non-production use is allowed, but commercial/production usage and SaaS monetization require a separate commercial license from Sailor.sh. See the `LICENSE` file for full terms.
