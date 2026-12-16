# CKA practice tasks

Original tasks written from the public [CKA curriculum](https://github.com/cncf/curriculum/tree/master/cka).
They are not real exam questions, and the real exam may ask about these topics differently.

**How to use this file**

- Give yourself about 7 minutes per task. The exam is 2 hours for 15-20 tasks. Tasks 1-5 take longer.
- Use only what the exam allows: `kubernetes.io/docs`, `kubernetes.io/blog`, `helm.sh/docs`,
  `gateway-api.sigs.k8s.io`, and man pages. Finding the right page is part of the task. Installing
  third-party tools for the lab (Helm, controllers, provisioners) is the exception.
- Open a **Hint** only when stuck. Hints give a direction, not a command.
- A task is finished when you have proved the **Done when** line, not when the YAML applies.
- Create any namespace a task names if it doesn't exist.

Do task 1 first; nearly everything else needs a cluster. Tasks marked ⚠️ can break the cluster.

## Cluster architecture, installation and configuration (25%)

**1. Build a cluster.** Make `cka-cp-1` the control plane and join both workers. Use Calico as the CNI.
The pod network must not overlap the VPC (`10.0.0.0/24`) or the Service network.
*Done when:* all three nodes are `Ready` and Pods on different workers can reach each other.

**2. Prepare a node yourself.** Recreate the lab with `preinstall_packages = false`. Install a container
runtime and the Kubernetes packages on every node, and stop the packages upgrading by accident.
*Done when:* task 1 works on these nodes.
<details><summary>Hint</summary>The kubelet and the runtime must agree on who manages cgroups.</details>

**3. Upgrade the cluster.** ⚠️ Move every node up one minor version. Workloads on a node must be moved
off before its kubelet is upgraded.
*Done when:* every node reports the new version and is schedulable as before.
<details><summary>Hint</summary>If the new version can't be found, look at where the packages come from.</details>

**4. Back up and restore etcd.** ⚠️ Create a Deployment `keep-me` in `default`. Save an etcd snapshot to
`/opt/backup/etcd.db`. Delete the Deployment, then restore the snapshot into a new data directory.
*Done when:* `keep-me` is back and the cluster is healthy.
<details><summary>Hint</summary>Saving and restoring use two different tools. The preinstalled client is older than the cluster's etcd, so get the release that matches it.</details>

**5. Highly available control plane.** ⚠️ On a fresh lab, make all three nodes control plane nodes behind
one stable endpoint name.
*Done when:* after you shut down one node, the API still answers through that name.
<details><summary>Hint</summary>The endpoint has to be chosen before the first node is initialised. With no load balancer here, a hosts file entry that you repoint by hand is enough.</details>

**6. RBAC for a user.** Create a user `dana` with a client certificate issued through the Kubernetes API.
`dana` may list and read Pods and their logs in `team-a`, and nothing else.
*Done when:* you have shown one allowed and one denied request as `dana`.

**7. RBAC for a workload.** A Pod in `ci` using ServiceAccount `deployer` must be able to create and update
Deployments in `staging` only.
*Done when:* it works in `staging` and is refused in `default`.
<details><summary>Hint</summary>The binding and its subject don't have to be in the same namespace.</details>

**8. Helm.** Install a chart of your choice into `web` as release `site` with 2 replicas. Change it to 3
replicas, then return to the first revision. Also save the rendered manifests to `/opt/site.yaml` without
installing them.
*Done when:* the release history shows all three revisions and 2 replicas are running.

**9. Kustomize.** Write a base with one Deployment and one Service. Add a `prod` overlay that changes the
namespace, replica count and image tag without editing the base.
*Done when:* applying the overlay gives the `prod` values and the base is unchanged.

**10. CRDs and operators.** Install cert-manager. Save a list of the CRDs it added to `/opt/crds.txt`, and
the built-in documentation for a Certificate's `spec.subject` field to `/opt/subject.txt`.
*Done when:* both files are correct and a self-signed Certificate becomes ready.

**11. Extension interfaces.** For `cka-worker-1`, write to `/opt/node-info.txt`: the runtime and its
version, the socket the kubelet uses to reach it, and the CNI plugin in use.
*Done when:* you can point to where each answer comes from.

## Workloads and scheduling (15%)

**12. Rolling update and rollback.** Run `shop` with 4 replicas. Update its image without ever going below
4 available Pods. Then update it to an image that doesn't exist, and recover.
*Done when:* the rollout history explains what happened and 4 Pods are available.

**13. Configuration.** Give one Pod a ConfigMap both as files and as environment variables, plus a single
Secret key as an environment variable. Then change the ConfigMap.
*Done when:* you can explain which values changed inside the running Pod and which did not.

**14. Autoscaling.** Scale `shop` between 2 and 6 replicas at 50% CPU. It must wait 30 seconds before
scaling down.
*Done when:* you have seen it scale up under load and back down again.
<details><summary>Hint</summary>If the target shows as unknown, two separate things could be missing: one in the cluster, one in the Deployment.</details>

**15. Scheduling.** Reserve `cka-worker-2` for Pods that explicitly tolerate it. Run `batch` only on that
node, and make sure other new Pods don't land there.
*Done when:* both halves are proven.
<details><summary>Hint</summary>A toleration allows; it doesn't attract.</details>

**16. Priority.** Create a PriorityClass `critical` that ranks one below the highest user-defined one
(create that first if there isn't one), and use it in an existing Deployment.
*Done when:* on a full node, its Pod evicts a lower-priority Pod.

**17. Resource defaults.** In `limited`, containers that don't set resources must still get requests and
limits, and the namespace as a whole must not request more than 1 CPU.
*Done when:* a Pod without resources receives the defaults and one that exceeds the total is rejected.

**18. Static Pod and per-node Pod.** Run a static Pod on `cka-worker-1`. Separately, run one copy of a
logging Pod on every node, including the control plane.
*Done when:* the static Pod returns after you delete it, and the logging Pod is on all three nodes.

**19. Self-healing and sidecars.** Create a Pod that restarts when its app hangs, receives traffic only
when ready, and has a sidecar that starts before the app and streams its log file.
*Done when:* you have triggered each behaviour.

## Services and networking (20%)

**20. Services.** Expose `shop` inside the cluster, then also on port 30080 of every node. List the Pod
addresses behind the Service.
*Done when:* it answers from a Pod and from another node.

**21. NetworkPolicy.** In `secure`, block all incoming and outgoing traffic. Then allow only `frontend` Pods
to reach `api` Pods on their app port, by Service name.
*Done when:* `frontend` succeeds and any other Pod fails.
<details><summary>Hint</summary>If it works by IP address but not by name, something else needs to get out.</details>

**22. Ingress.** Install an Ingress controller. Route `/shop` and `/blog` on `lab.local` to two Services.
*Done when:* both paths return the right app. There is no cloud load balancer here, so use a node port.

**23. Gateway API.** Install the CRDs and a controller, then replace the Ingress from task 22 with a Gateway
and an HTTPRoute. Add HTTPS, and send 10% of `/shop` traffic to a second version.
*Done when:* the Ingress is deleted and everything still works.

**24. CoreDNS.** Back up the DNS configuration. Make `*.corp.internal` queries go to `10.0.0.53`, leaving
everything else alone. Nothing listens on that address, so those lookups will fail.
*Done when:* cluster and internet names still resolve, and you can show where `corp.internal` queries go.

## Storage (10%)

**25. Static provisioning.** Create a 1Gi PersistentVolume that keeps its data after its claim is deleted.
Claim it, write a file, then delete the claim.
*Done when:* a new claim binds to the same volume and the file is still there.
<details><summary>Hint</summary>The volume remembers its old claim.</details>

**26. Dynamic provisioning.** Install a provisioner that uses local disk. Make its StorageClass the default,
and delay creating volumes until a Pod needs one.
*Done when:* a claim that names no class stays pending until a Pod uses it, then binds.

**27. Access modes.** Try to run two Pods on different nodes that use the same `ReadWriteOnce` claim from
task 26.
*Done when:* you can explain what happened, and what `ReadWriteOncePod` would change.

## Troubleshooting (30%)

The exam gives you something already broken. Here you plant the fault first. To keep it honest, plant one,
do something else for a while, then start from the symptom.

**28. A worker is `NotReady`.** Return it to service, and make sure it survives a reboot.
<details><summary>Fault to plant (spoiler)</summary>Stop and disable the kubelet on a worker.</details>

**29. A worker is `NotReady`, and its kubelet keeps restarting.**
<details><summary>Fault to plant (spoiler)</summary>In the kubelet's config file, point the client CA at a file that doesn't exist, then restart it.</details>

**30. A worker is `NotReady`, but its kubelet is running.**
<details><summary>Fault to plant (spoiler)</summary>Stop the container runtime on a worker.</details>

**31. The API server doesn't answer.** ⚠️ `kubectl` is no help here.
<details><summary>Hint</summary>The container still exists on the node, and so do its logs.</details>
<details><summary>Fault to plant (spoiler)</summary>Copy the API server's manifest to a different directory, then change the etcd port in the original.</details>

**32. New Pods stay `Pending` with no events.** ⚠️
<details><summary>Fault to plant (spoiler)</summary>Give the scheduler's manifest an image tag that doesn't exist.</details>

**33. Scaling a Deployment changes nothing.** ⚠️ Existing Pods are fine.
<details><summary>Fault to plant (spoiler)</summary>Point the controller manager's manifest at a kubeconfig that doesn't exist.</details>

**34. Pods can reach each other by IP address but not by name.**
<details><summary>Fault to plant (spoiler)</summary>Put a syntax error in the CoreDNS configuration, then delete its Pods so they all restart.</details>

**35. A Service never answers, though its Pods are healthy.** There are two faults.
<details><summary>Fault to plant (spoiler)</summary>Make the Service select a label the Pods don't have, and send traffic to a port the app doesn't use.</details>

**36. An app keeps crashing.** Find the reason from the container that already died.
<details><summary>Fault to plant (spoiler)</summary>Run a container that prints an error and exits with a non-zero code after 10 seconds.</details>

**37. A Pod and its claim are both stuck `Pending`.**
<details><summary>Fault to plant (spoiler)</summary>Have the claim ask for a StorageClass that doesn't exist.</details>

**38. Resource usage.** Write the name of the Pod using the most CPU in the whole cluster to
`/opt/top-pod.txt`, and the node using the most memory to `/opt/top-node.txt`.

**39. Container output.** From a Pod with several containers, save only the lines containing `ERROR` from
one named container to `/opt/errors.txt`.

**40. Events.** Save all cluster events, oldest first, to `/opt/events.txt`. Delete a Pod and identify the
events it caused.

*Tasks 28-37 are done when the symptom is gone and you can name the cause in one sentence.*
