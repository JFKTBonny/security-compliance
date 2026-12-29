# CIS Benchmarks Lab

Measure a local Kubernetes cluster against the CIS Kubernetes Benchmark with [kube-bench](https://github.com/aquasecurity/kube-bench).

**You need:** Docker, [kind](https://kind.sigs.k8s.io/), and `kubectl`.

## 1. Create a practice cluster

```bash
kind create cluster --name cis-lab
```

## 2. Run the benchmark

```bash
kubectl --context kind-cis-lab apply -f https://raw.githubusercontent.com/aquasecurity/kube-bench/main/job.yaml
kubectl --context kind-cis-lab wait --for=condition=complete job/kube-bench --timeout=180s
kubectl --context kind-cis-lab logs job/kube-bench > kube-bench-report.txt
```

The job mounts folders from the host so it can read configuration files. Run it only on clusters you are allowed to inspect.

## 3. Read the results

| Result | Meaning |
|---|---|
| `PASS` | The setting matches the benchmark |
| `FAIL` | The setting does not match and should be reviewed |
| `WARN` | A person needs to check it |
| `INFO` | Information only |

```bash
grep '^\[FAIL\]' kube-bench-report.txt
```

The report also includes a remediation for each failed check.

## 4. Decide what to do

For each failure, choose one:

- **Fix it**, then run the benchmark again and keep both reports as evidence.
- **Record an exception** in the [register](templates/exception-register.csv) with a reason, an approver, and an expiry date.
- **Mark it not applicable**, and write down why. On managed services such as EKS, AKS, or GKE, the provider runs the control plane, so use the benchmark written for that service.

Do not aim for 100% without thinking. A justified exception is better than a setting that breaks production.

## 5. Clean up

```bash
kind delete cluster --name cis-lab
```

## Exercise

Choose three failures. For each, write the risk in one sentence, your decision, and the evidence you would show an auditor.
