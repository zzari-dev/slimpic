# 🚀 SlimPic 배포 가이드

## 📋 배포 전 체크리스트

### ✅ 필수 확인사항
- [ ] 모든 테스트 통과 확인
- [ ] 버전 번호 업데이트 (pubspec.yaml)
- [ ] 릴리즈 노트 작성 완료
- [ ] 환경변수 설정 완료
- [ ] 키스토어 파일 준비
- [ ] 광고 ID 프로덕션 설정
- [ ] ProGuard 규칙 확인
- [ ] 앱 아이콘 및 스플래시 확인

### 🔐 보안 설정

#### 환경변수 설정
```bash
# Windows
set KEYSTORE_PASSWORD=your_actual_password
set KEY_PASSWORD=your_actual_password
set KEY_ALIAS=your_actual_alias
set KEYSTORE_FILE=path_to_your_keystore.jks

# macOS/Linux
export KEYSTORE_PASSWORD=your_actual_password
export KEY_PASSWORD=your_actual_password
export KEY_ALIAS=your_actual_alias
export KEYSTORE_FILE=path_to_your_keystore.jks
```

#### 광고 ID 설정 (프로덕션)
```bash
# Windows
set ADMOB_APP_ID=ca-app-pub-your-actual-id~app-id
set ADMOB_BANNER_ID=ca-app-pub-your-actual-id/banner-id
set ADMOB_BOTTOM_BANNER_ID=ca-app-pub-your-actual-id/bottom-banner-id
set ADMOB_INTERSTITIAL_ID=ca-app-pub-your-actual-id/interstitial-id
set ADMOB_APP_OPEN_ID=ca-app-pub-your-actual-id/app-open-id

# macOS/Linux
export ADMOB_APP_ID=ca-app-pub-your-actual-id~app-id
export ADMOB_BANNER_ID=ca-app-pub-your-actual-id/banner-id
export ADMOB_BOTTOM_BANNER_ID=ca-app-pub-your-actual-id/bottom-banner-id
export ADMOB_INTERSTITIAL_ID=ca-app-pub-your-actual-id/interstitial-id
export ADMOB_APP_OPEN_ID=ca-app-pub-your-actual-id/app-open-id
```

## 🏗️ 빌드 프로세스

### Android APK 빌드
```bash
# 1. 의존성 설치
flutter pub get

# 2. 코드 분석
flutter analyze

# 3. 테스트 실행
flutter test

# 4. 릴리즈 APK 빌드
flutter build apk --release

# 5. App Bundle 빌드 (Play Store용)
flutter build appbundle --release
```

### iOS 빌드
```bash
# 1. iOS 의존성 설치
cd ios && pod install && cd ..

# 2. iOS 릴리즈 빌드
flutter build ios --release

# 3. Xcode에서 Archive 및 업로드
open ios/Runner.xcworkspace
```

### 다른 플랫폼 빌드
```bash
# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Linux
flutter build linux --release

# Web
flutter build web --release
```

## 📱 플랫폼별 배포

### 🤖 Google Play Store

#### 1. 준비사항
- Google Play Console 계정
- 개발자 등록 ($25 일회성 수수료)
- 앱 서명 키 설정
- 개인정보 처리방침 URL

#### 2. 업로드 과정
```bash
# App Bundle 생성
flutter build appbundle --release

# 생성된 파일 위치
# build/app/outputs/bundle/release/app-release.aab
```

#### 3. Play Console 설정
- 앱 정보 입력 (제목, 설명, 스크린샷)
- 연령 등급 설정
- 콘텐츠 등급 설정
- 개인정보 처리방침 링크
- 앱 카테고리 선택

### 🍎 Apple App Store

#### 1. 준비사항
- Apple Developer Program 가입 ($99/년)
- App Store Connect 계정
- iOS 배포 인증서
- 프로비저닝 프로파일

#### 2. 업로드 과정
```bash
# iOS 빌드
flutter build ios --release

# Xcode에서 Archive
# Product > Archive > Distribute App
```

#### 3. App Store Connect 설정
- 앱 메타데이터 입력
- 스크린샷 업로드
- 앱 리뷰 정보 제공
- 가격 및 가용성 설정

## 🔍 품질 보증

### 테스트 체크리스트
- [ ] 단위 테스트 통과
- [ ] 위젯 테스트 통과
- [ ] 통합 테스트 통과
- [ ] 수동 테스트 완료
- [ ] 다양한 기기에서 테스트
- [ ] 메모리 누수 확인
- [ ] 성능 프로파일링

### 보안 검증
- [ ] 하드코딩된 비밀번호 없음
- [ ] API 키 환경변수 처리
- [ ] 파일 검증 로직 작동
- [ ] EXIF 데이터 제거 확인
- [ ] ProGuard 난독화 적용

## 📊 배포 후 모니터링

### 지표 추적
- 앱 다운로드 수
- 사용자 평점 및 리뷰
- 크래시 리포트
- 성능 지표
- 사용자 행동 분석

### 대응 계획
- 긴급 패치 배포 프로세스
- 사용자 피드백 수집 및 대응
- 정기 업데이트 일정
- A/B 테스트 계획

## 🚨 긴급 배포 (Hotfix)

### 심각한 버그 발견 시
1. **즉시 대응**
   ```bash
   # 핫픽스 브랜치 생성
   git checkout -b hotfix/critical-bug-fix
   
   # 버그 수정
   # 코드 수정...
   
   # 테스트
   flutter test
   
   # 빌드 및 배포
   flutter build apk --release
   ```

2. **배포 우선순위**
   - 보안 취약점: 즉시
   - 앱 크래시: 24시간 이내
   - 주요 기능 오류: 48시간 이내
   - UI/UX 문제: 1주일 이내

## 📋 배포 완료 후 작업

### 문서 업데이트
- [ ] 릴리즈 노트 게시
- [ ] 변경 로그 업데이트
- [ ] README 파일 수정
- [ ] API 문서 업데이트 (해당시)

### 커뮤니케이션
- [ ] 사용자 공지사항 발송
- [ ] 소셜 미디어 업데이트
- [ ] 블로그 포스트 작성
- [ ] 프레스 릴리즈 (주요 업데이트시)

### 다음 버전 준비
- [ ] 다음 버전 마일스톤 생성
- [ ] 사용자 피드백 수집 계획
- [ ] 기능 로드맵 업데이트
- [ ] 개발팀 회고 진행

---

## 📞 지원 및 문의

**기술 지원**: support@slimpic.app  
**비즈니스 문의**: business@slimpic.app  
**GitHub**: https://github.com/your-repo/slimpic  
**Discord**: https://discord.gg/slimpic