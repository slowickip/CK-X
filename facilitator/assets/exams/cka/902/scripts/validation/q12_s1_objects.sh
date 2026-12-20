#!/bin/bash
kubectl -n cicd get sa deploy-bot >/dev/null 2>&1 && kubectl -n cicd get role deployer >/dev/null 2>&1 && kubectl -n cicd get rolebinding deployer-binding -o json 2>/dev/null | jq -e '.roleRef.name=="deployer" and .roleRef.kind=="Role" and any(.subjects[]; .kind=="ServiceAccount" and .name=="deploy-bot" and .namespace=="cicd")' >/dev/null
