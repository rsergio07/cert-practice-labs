# Solution 01

Two faults, both in the Service:

1. The selector says `app: store-front`, the Pods are labeled `app: storefront`. No Pod matches, so there are no endpoints.
2. `targetPort` is `8080`, nginx listens on `80`. After fixing the selector the endpoints appear, but traffic still fails.

Find it fast:

```bash
kubectl -n service-no-endpoints get endpointslices -l kubernetes.io/service-name=storefront
kubectl -n service-no-endpoints get pods --show-labels
kubectl -n service-no-endpoints describe svc storefront
```

Fix in place:

```bash
kubectl -n service-no-endpoints patch svc storefront --type merge \
  -p '{"spec":{"selector":{"app":"storefront","tier":"web"},"ports":[{"port":80,"targetPort":80}]}}'
```

Exam habit: when a Service "doesn't work", compare three things in this order: endpoints, labels vs selector, targetPort vs containerPort.
