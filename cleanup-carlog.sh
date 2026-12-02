#!/usr/bin/env bash
set -Eeuo pipefail
export AWS_PAGER=""
REGION=${AWS_REGION_OVERRIDE:-ap-southeast-2}
STACK=carlog-week3-mvp
META=$(aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" --output json)
TAG=$(python3 -c 'import json,sys; print(next((x["Value"] for x in json.load(sys.stdin)["Stacks"][0].get("Tags",[]) if x["Key"]=="Project"),""))' <<< "$META")
[[ "$TAG" == CarLogWeek3MVP ]] || { echo '소유 태그 불일치: 삭제 중단'; exit 1; }
BUCKET=$(aws cloudformation list-stack-resources --region "$REGION" --stack-name "$STACK" --query "StackResourceSummaries[?LogicalResourceId=='Corpus' && ResourceStatus!='DELETE_COMPLETE'].PhysicalResourceId | [0]" --output text)
if [[ "$BUCKET" != None && -n "$BUCKET" ]]; then
  aws s3 rm "s3://$BUCKET" --recursive --region "$REGION"
fi
aws cloudformation delete-stack --region "$REGION" --stack-name "$STACK"
aws cloudformation wait stack-delete-complete --region "$REGION" --stack-name "$STACK"
echo 'CarLog 실습 스택 삭제 완료.'
