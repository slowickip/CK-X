#!/bin/bash
A=system:serviceaccount:cicd:deploy-bot
for v in create get list update; do [ "$(kubectl auth can-i $v deployments.apps -n cicd --as=$A)" = yes ] || { echo "cannot $v deployments"; exit 1; }; done
[ "$(kubectl auth can-i delete deployments.apps -n cicd --as=$A)" = no ] || { echo "can delete deployments"; exit 1; }
[ "$(kubectl auth can-i create deployments.apps -n default --as=$A)" = no ] || { echo "has access outside cicd"; exit 1; }
[ "$(kubectl auth can-i list secrets -n cicd --as=$A)" = no ] || { echo "can list secrets"; exit 1; }
exit 0
