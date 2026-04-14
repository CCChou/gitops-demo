export OCP_DOMAIN="ocp.qfnkm.sandbox1706.opentlc.com"
export YAML_DIR=${PWD}/yaml

# 創建 gitea server
printf "[$(date)] \e[32mINFO\e[0m：開始執行 create_gitea...\n"

# 檢查 gitea pod 是否存在
GITEA_STATUS=$(oc get pod -l app=gitea -n gitea -ojsonpath='{.items[0].status.containerStatuses[0].ready}' 2>/dev/null)

if [ "${GITEA_STATUS}x" == "truex" ]; then
    printf "[$(date)] \e[32mINFO\e[0m：GITEA 已建立，請執行帳號登錄\n"
    exit 1
fi

oc get sa gitea-sa -n gitea > /dev/null 2>&1
gitea_sa_status=$?

# 建立 gitea 權限
if [ $gitea_sa_status -eq 0 ]; then
    printf "[$(date)] \e[32mINFO\e[0m：ServiceAccount [gitea-sa] 已存在\n"
else
    oc apply -f ${YAML_DIR}/gitea/ns_gitea.yaml
    oc create sa gitea-sa -n gitea
    oc adm policy add-scc-to-user anyuid -z gitea-sa -n gitea
fi

# 配置鏡像參數
envsubst < ${YAML_DIR}/gitea/create-gitea.yaml |oc apply -f -
oc apply -f ${YAML_DIR}/gitea/postgresql.yaml

printf "[$(date)] \e[32mINFO\e[0m：create_gitea 執行完成\n"
printf "[$(date)] \e[32mINFO\e[0m：post_install 腳本執行完成，GITEA 已建立，請執行帳號登錄\n"
