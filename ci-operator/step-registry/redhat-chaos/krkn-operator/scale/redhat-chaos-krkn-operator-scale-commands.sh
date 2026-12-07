#!/bin/bash
set -o errexit
set -o nounset
set -o pipefail
set -x

readonly WORK_DIR=/tmp/kube-burner-ocp
readonly REPOSITORY=${KUBE_BURNER_OCP_REPOSITORY:-https://github.com/kube-burner/kube-burner-ocp.git}
readonly REF=${KUBE_BURNER_OCP_REF:-pull/576/head}

rm -rf "${WORK_DIR}"
git clone --depth 1 --no-checkout "${REPOSITORY}" "${WORK_DIR}"
git -C "${WORK_DIR}" fetch --depth 1 origin "${REF}"
git -C "${WORK_DIR}" checkout --detach FETCH_HEAD

ARCH=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/amd64/')
make -C "${WORK_DIR}" ARCH="${ARCH}" build

"${WORK_DIR}/bin/${ARCH}/kube-burner-ocp" krkn-crd-scale \
  --iterations="${KRKN_CRD_SCALE_ITERATIONS}" \
  --namespace="${TARGET_NAMESPACE}" \
  --category-replicas="${KRKN_CRD_SCALE_CATEGORY_REPLICAS}" \
  --user-replicas="${KRKN_CRD_SCALE_USER_REPLICAS}" \
  --user-group-replicas="${KRKN_CRD_SCALE_USER_GROUP_REPLICAS}" \
  --provider-config-replicas="${KRKN_CRD_SCALE_PROVIDER_CONFIG_REPLICAS}" \
  --churn-cycles="${KRKN_CRD_SCALE_CHURN_CYCLES}" \
  --churn-duration="${KRKN_CRD_SCALE_CHURN_DURATION}" \
  --churn-delay="${KRKN_CRD_SCALE_CHURN_DELAY}" \
  --churn-percent="${KRKN_CRD_SCALE_CHURN_PERCENT}" \
  --churn-mode="${KRKN_CRD_SCALE_CHURN_MODE}" \
  --local-indexing \
  --ignore-health-check

find /tmp -maxdepth 1 -type d -name 'collected-metrics-*' -exec cp -R {} "${ARTIFACT_DIR}/" \;
