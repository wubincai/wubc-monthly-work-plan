#!/bin/bash
# find_month_base.sh - 查找或创建月份工作计划与重点工作Base
# 用法: bash find_month_base.sh <月份数字>

set -e

MONTH=$1
if [ -z "$MONTH" ]; then
  echo "用法: bash find_month_base.sh <月份数字>"
  exit 1
fi

MONTH_PLAN_TITLE="${MONTH}月工作计划"
WORK_ITEM_TITLE="${MONTH}月重点工作（会员营销部）"
SPACE_ID="7490053072341843987"
PARENT_NODE_TOKEN="XKQDwn4HaiTo9NkJz5RcYWMsnRg"

echo "=== 查找 ${MONTH_PLAN_TITLE} ==="

# 1. 列出父节点下所有子节点，查找月份工作计划
NODES=$(lark-cli api GET "/open-apis/wiki/v2/spaces/${SPACE_ID}/nodes" \
  --params "{\"page_size\":50,\"parent_node_token\":\"${PARENT_NODE_TOKEN}\"}" \
  --as user 2>/dev/null)

PLAN_NODE=$(echo "$NODES" | python3 -c "
import sys, json
data = json.load(sys.stdin)
items = data.get('data', {}).get('items', [])
target = '${MONTH_PLAN_TITLE}'
for item in items:
    if item['title'] == target:
        print(json.dumps(item))
        break
")

if [ -z "$PLAN_NODE" ]; then
  echo "未找到 ${MONTH_PLAN_TITLE}，需要创建..."
  # 创建月份工作计划docx
  CREATE_RESULT=$(lark-cli docs +create --api-version v2 \
    --content "<title>${MONTH_PLAN_TITLE}</title><p>${MONTH}月工作计划</p>" \
    --as user 2>/dev/null)
  NEW_DOC_TOKEN=$(echo "$CREATE_RESULT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
print(data['data']['document']['document_id'])
" 2>/dev/null)

  # 将文档移到知识空间
  MOVE_RESULT=$(lark-cli wiki +move --obj-token "$NEW_DOC_TOKEN" --obj-type docx \
    --target-space-id "$SPACE_ID" --target-parent-node "$PARENT_NODE_TOKEN" \
    --as user 2>/dev/null)

  # 重新获取节点信息
  NODES=$(lark-cli api GET "/open-apis/wiki/v2/spaces/${SPACE_ID}/nodes" \
    --params "{\"page_size\":50,\"parent_node_token\":\"${PARENT_NODE_TOKEN}\"}" \
    --as user 2>/dev/null)
  PLAN_NODE=$(echo "$NODES" | python3 -c "
import sys, json
data = json.load(sys.stdin)
items = data.get('data', {}).get('items', [])
for item in items:
    if item['title'] == '${MONTH_PLAN_TITLE}':
        print(json.dumps(item))
        break
")
fi

PLAN_NODE_TOKEN=$(echo "$PLAN_NODE" | python3 -c "import sys,json;print(json.loads(sys.stdin.read())['node_token'])")
echo "✅ 找到: ${MONTH_PLAN_TITLE} -> node_token: ${PLAN_NODE_TOKEN}"

echo ""
echo "=== 查找 ${WORK_ITEM_TITLE} ==="

# 2. 在月份工作计划节点下查找重点工作Base
CHILD_NODES=$(lark-cli api GET "/open-apis/wiki/v2/spaces/${SPACE_ID}/nodes" \
  --params "{\"page_size\":50,\"parent_node_token\":\"${PLAN_NODE_TOKEN}\"}" \
  --as user 2>/dev/null)

WORK_ITEM_NODE=$(echo "$CHILD_NODES" | python3 -c "
import sys, json
data = json.load(sys.stdin)
items = data.get('data', {}).get('items', [])
target = '${WORK_ITEM_TITLE}'
for item in items:
    if item['title'] == target:
        print(json.dumps(item))
        break
")

if [ -z "$WORK_ITEM_NODE" ]; then
  echo "未找到 ${WORK_ITEM_TITLE}，需要创建..."

  # 获取参考Base的字段结构
  REF_NODE=$(lark-cli api GET "/open-apis/wiki/v2/spaces/get_node" \
    --params "{\"token\":\"OQrHwaPVbinxl6kyb3ScSJIdn1f\"}" \
    --as user 2>/dev/null)
  REF_OBJ_TOKEN=$(echo "$REF_NODE" | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['data']['node']['obj_token'])")

  # 复制6月Base作为新月份的基础
  COPY_RESULT=$(lark-cli base +base-copy --base-token "$REF_OBJ_TOKEN" --new-name "${MONTH}月重点工作（会员营销部）" --as user 2>/dev/null)
  NEW_APP_TOKEN=$(echo "$COPY_RESULT" | python3 -c "import sys,json;print(json.load(sys.stdin)['data']['app_token'])" 2>/dev/null)

  # 清空已有记录
  if [ -n "$NEW_APP_TOKEN" ]; then
    TABLE_ID=$(lark-cli base +table-list --base-token "$NEW_APP_TOKEN" --as user 2>/dev/null | \
      python3 -c "import sys,json;print(json.load(sys.stdin)['data']['tables'][0]['id'])")
    RECORDS=$(lark-cli base +record-list --base-token "$NEW_APP_TOKEN" --table-id "$TABLE_ID" --as user 2>/dev/null)
    RECORD_IDS=$(echo "$RECORDS" | python3 -c "
import sys, json
data = json.load(sys.stdin)
ids = [r['id'] for r in data['data'].get('items',[])]
if ids: print(','.join(ids))
" 2>/dev/null)
    if [ -n "$RECORD_IDS" ]; then
      lark-cli base +record-delete --base-token "$NEW_APP_TOKEN" --table-id "$TABLE_ID" --record-ids "$RECORD_IDS" --as user >/dev/null 2>&1
    fi
  fi

  # 将Base移入知识空间
  if [ -n "$NEW_APP_TOKEN" ]; then
    lark-cli wiki +move --obj-token "$NEW_APP_TOKEN" --obj-type bitable \
      --target-space-id "$SPACE_ID" --target-parent-node "$PLAN_NODE_TOKEN" \
      --as user >/dev/null 2>&1

    # 重新获取节点信息
    CHILD_NODES=$(lark-cli api GET "/open-apis/wiki/v2/spaces/${SPACE_ID}/nodes" \
      --params "{\"page_size\":50,\"parent_node_token\":\"${PLAN_NODE_TOKEN}\"}" \
      --as user 2>/dev/null)
    WORK_ITEM_NODE=$(echo "$CHILD_NODES" | python3 -c "
import sys, json
data = json.load(sys.stdin)
items = data.get('data', {}).get('items', [])
for item in items:
    if item['title'] == '${WORK_ITEM_TITLE}':
        print(json.dumps(item))
        break
")
  fi
fi

WORK_OBJ_TOKEN=$(echo "$WORK_ITEM_NODE" | python3 -c "
import sys,json;d=json.loads(sys.stdin.read());print(d['obj_token'])
")
WORK_NODE_TOKEN=$(echo "$WORK_ITEM_NODE" | python3 -c "
import sys,json;d=json.loads(sys.stdin.read());print(d['node_token'])
")
WORK_URL=$(echo "$WORK_ITEM_NODE" | python3 -c "import sys,json;d=json.loads(sys.stdin.read());print(d['url'])")

echo "✅ 找到: ${WORK_ITEM_TITLE}"
echo "obj_token: ${WORK_OBJ_TOKEN}"
echo "node_token: ${WORK_NODE_TOKEN}"
echo "url: ${WORK_URL}"
echo ""
echo "TABLE_ID=$(lark-cli base +table-list --base-token "${WORK_OBJ_TOKEN}" --as user 2>/dev/null | python3 -c "import sys,json;print(json.load(sys.stdin)['data']['tables'][0]['id'])")"
