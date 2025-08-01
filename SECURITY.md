# 🔒 보안 가이드

## 중요 보안 설정

### 1. 키스토어 설정
```bash
# 환경변수 설정 (Windows)
set KEYSTORE_PASSWORD=your_password
set KEY_PASSWORD=your_password  
set KEY_ALIAS=your_alias
set KEYSTORE_FILE=path_to_keystore

# 환경변수 설정 (macOS/Linux)
export KEYSTORE_PASSWORD=your_password
export KEY_PASSWORD=your_password
export KEY_ALIAS=your_alias
export KEYSTORE_FILE=path_to_keystore
```

### 2. 파일 검증
- 이미지 파일만 허용 (jpg, jpeg, png, heic, webp)
- 파일 크기 제한: 50MB
- 파일 존재 및 유효성 검사

### 3. Git 보안
- `key.properties` 파일은 절대 커밋하지 마세요
- `.gitignore`에 보안 파일들이 제외되어 있습니다

### 4. 빌드 전 체크리스트
- [ ] 환경변수 설정 완료
- [ ] key.properties 파일 로컬에만 존재
- [ ] 하드코딩된 비밀번호 없음
- [ ] 광고 ID 환경변수 설정
- [ ] ProGuard 규칙 확인
- [ ] 파일 시그니처 검증 활성화

### 5. 환경변수 목록
```bash
# 키스토어 관련
KEYSTORE_PASSWORD=your_password
KEY_PASSWORD=your_password
KEY_ALIAS=your_alias
KEYSTORE_FILE=path_to_keystore

# 광고 ID (프로덕션용)
ADMOB_APP_ID=your_app_id
ADMOB_BANNER_ID=your_banner_id
ADMOB_BOTTOM_BANNER_ID=your_bottom_banner_id
ADMOB_INTERSTITIAL_ID=your_interstitial_id
ADMOB_APP_OPEN_ID=your_app_open_id
```