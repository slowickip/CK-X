#!/bin/bash
kubectl -n shop get httproute shop-route -o json 2>/dev/null | jq -e '
 any(.spec.rules[];
   ((.matches // [])==[] or any(.matches[]?; .path.value=="/" and ((.path.type // "PathPrefix")=="PathPrefix") and ((.headers // [])==[])))
   and any(.backendRefs[]?; .name=="shop-v1" and .port==8080 and .weight==80)
   and any(.backendRefs[]?; .name=="shop-v2" and .port==8080 and .weight==20)
   and ((.backendRefs|length)==2))' >/dev/null
