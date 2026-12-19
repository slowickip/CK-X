#!/bin/bash
kubectl -n shop get httproute shop-route -o json 2>/dev/null | jq -e '
 any(.spec.rules[];
   any(.matches[]?;
     .path.value=="/api" and ((.path.type // "PathPrefix")=="PathPrefix")
     and any(.headers[]?; (.name|ascii_downcase)=="x-canary" and .value=="true" and ((.type // "Exact")=="Exact")))
   and ([.backendRefs[]?|{name,port}]==[{"name":"shop-v2","port":8080}]))' >/dev/null
