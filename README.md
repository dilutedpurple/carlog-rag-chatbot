# CarLog — 자동차 관리 RAG 챗봇
분산 클라우드 컴퓨팅 3주차 MVP. API Gateway → Lambda → S3 문서 검색 → Amazon Bedrock Nova Lite → 답변 및 출처. CloudWatch 로그로 디버깅한다.

## CloudShell
```bash
git clone https://github.com/dilutedpurple/carlog-rag-chatbot.git
cd carlog-rag-chatbot
bash setup-carlog.sh
```
기본 리전 ap-southeast-2. AWS CLI 권한과 Bedrock 모델 접근 필요. 출력된 토큰 포함 URL은 개인 실습용으로만 사용한다. 실제 AWS 배포 검증은 아직 하지 않았다. 자체 작성 문서 기반이며 제조사 공식 매뉴얼은 아니다.
## 삭제
캡처 후 같은 리전에서 `bash cleanup-carlog.sh` 실행. Bedrock 등 사용량 과금 가능. 삭제 후 URL은 작동하지 않는다.
## 제출
웹 질문, 답변, 출처, 배포 로그, 삭제 화면을 캡처하고 DEBUG.md에 실제 오류와 수정 결과를 기록한다.
