# Task 01: A Service with no endpoints

**Suggested time:** 7 minutes. **Namespace:** `service-no-endpoints`

The `storefront` Deployment is running, but requests to the `storefront` Service time out.

Fix it so that:

1. The Service `storefront` in namespace `service-no-endpoints` routes traffic to all ready `storefront` Pods on port 80.
2. An HTTP request to `http://storefront.service-no-endpoints` from inside the cluster returns `200`.
3. Do not delete or recreate the Deployment or the Service. Edit them in place.

Check your work with `make verify TASK=cka/01-service-no-endpoints`.

This is an original practice task based on the public CKA curriculum (Services and Networking, Troubleshooting). It is not a real exam question.
