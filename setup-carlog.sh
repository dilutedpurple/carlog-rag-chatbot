#!/usr/bin/env bash
set -Eeuo pipefail
export AWS_PAGER=""
REGION=${AWS_REGION_OVERRIDE:-ap-southeast-2}
STACK=carlog-week3-mvp
DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$DIR"
trap 'echo "실패: line $LINENO. CloudFormation 이벤트 및 cleanup-carlog.sh 확인" >&2' ERR
aws sts get-caller-identity --query Account --output text
MODEL=${MODEL_ID:-apac.amazon.nova-lite-v1:0}
TOKEN=$(python3 -c 'import secrets; print(secrets.token_urlsafe(24))')
if aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" >/dev/null 2>&1; then
  echo '기존 스택이 있습니다. cleanup-carlog.sh 실행 후 재시도하세요.'; exit 1
fi
aws bedrock-runtime converse --region "$REGION" --model-id "$MODEL" --messages '[{"role":"user","content":[{"text":"Reply OK"}]}]' --inference-config '{"maxTokens":16}' --query 'output.message.content[0].text' --output text
aws cloudformation deploy --region "$REGION" --stack-name "$STACK" --template-file template.yaml --capabilities CAPABILITY_IAM --parameter-overrides "ModelId=$MODEL" "AccessToken=$TOKEN" --tags Project=CarLogWeek3MVP
get_output(){ aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue | [0]" --output text; }
BUCKET=$(get_output CorpusBucket)
URL=$(get_output ServiceUrl)
aws s3 cp corpus.json "s3://$BUCKET/corpus.json" --region "$REGION" --content-type application/json
printf '\n웹 접속 주소 (개인 실습용, 공유 금지):\n%s/#%s\n' "$URL" "$TOKEN"
printf '%s\n' "$URL" > service-url.txt
curl --fail-with-body -sS --max-time 35 "$URL/ask" -H 'Content-Type: application/json' -H "X-CarLog-Token: $TOKEN" -d '{"question":"엔진오일 교체 시기는 어떻게 판단하나요?"}' | tee test-result.json
printf '\n로그 확인: aws logs tail /aws/lambda/%s --region %s --since 10m\n' "$(get_output FunctionName)" "$REGION"
