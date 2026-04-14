```shell
oc edit cm argocd-rbac-cm -n openshift-gitops
```

```yaml
data:
  policy.csv: |
    g, my-dev-group, role:admin
    g, "system:cluster-admins", role:admin
  scopes: '[groups]'
```

```shell
oc label namespace quarkus-app argocd.argoproj.io/managed-by=openshift-gitops
```
