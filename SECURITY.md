# 보안 가이드

## Firebase 설정 보안

### 1. API 키 관리
- `google-services.json` 파일은 Git에 커밋하지 마세요
- 환경변수를 사용하여 API 키를 관리하세요
- `.env.example` 파일을 참고하여 `.env` 파일을 생성하세요

### 2. 설정 방법
```bash
# .env 파일 생성
cp .env.example .env

# 실제 값으로 수정
GOOGLE_API_KEY=your_actual_api_key
PROJECT_ID=your_actual_project_id
```

## 파일 보안

### 1. 이미지 파일 검증
- 파일 확장자와 MIME 타입 검증
- 파일 시그니처(매직 바이트) 검증
- 파일 크기 제한 (최대 50MB)

### 2. 허용된 이미지 형식
- JPEG, PNG, WebP, HEIC/HEIF
- BMP, TIFF, GIF, ICO
- RAW 형식 (CR2, NEF, ARW, DNG)

## 개발 시 주의사항

1. 사용자 입력 데이터는 항상 검증하세요
2. 로그에 민감한 정보를 기록하지 마세요
3. 에러 메시지에 시스템 정보를 노출하지 마세요
4. 파일 경로는 항상 검증하세요