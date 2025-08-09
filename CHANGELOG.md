# 📝 SlimPic 변경 로그

## [1.0.0+5] - 2025-01-01

### ✨ Added
- 온보딩 시스템 (첫 실행 시 4단계 가이드)
- 스마트 제안 시스템 (AI 기반 압축 설정 추천)
- 이미지 비교 슬라이더 뷰
- 키보드 단축키 지원 (Ctrl+O, Ctrl+Shift+O, Ctrl+Enter, F1)
- 설정 자동 저장 기능
- 파일 시그니처 검증 (매직 넘버 검사)
- 도움말 툴팁 시스템
- 압축 프리셋 (소셜미디어/이메일/웹/인쇄용)
- 해상도 직접 제어 기능

### 🔒 Security
- 환경변수 기반 인증정보 관리
- ProGuard 난독화 규칙 추가
- EXIF 메타데이터 자동 제거
- 파일 확장자 및 시그니처 검증 강화
- 하드코딩된 광고 ID를 환경변수로 변경

### 🔧 Changed
- 플로팅 액션 메뉴를 단순한 FAB로 변경
- 에러 핸들링 개선 (구체적 예외 처리)
- 메모리 관리 최적화 (자동 리소스 해제)
- 빌드 스크립트 에러 핸들링 강화

### 🗑️ Removed
- 빠른 작업 위젯 (미완성 기능)
- 드래그 앤 드롭 위젯 (사용되지 않음)
- 배치 진행률 다이얼로그 (복잡성 제거)
- 호환성 문제가 있던 패키지들 (file_picker, vibration, flutter_local_notifications)

### 🐛 Fixed
- UI 오버플로우 오류 완전 해결
- Null safety 오류 수정
- 빌드 오류 및 호환성 문제 해결
- 텍스트 오버플로우 방지 (ellipsis 처리)
- 메모리 누수 방지

### 📦 Dependencies
- Added: shared_preferences ^2.2.2
- Added: photo_view ^0.14.0
- Added: url_launcher ^6.2.2
- Added: package_info_plus ^4.2.0
- Removed: file_picker ^6.1.1
- Removed: vibration ^1.8.4
- Removed: flutter_local_notifications ^16.3.0

## [1.0.0+4] - 2024-12-31

### 🚀 Initial Release
- 기본 이미지 압축 기능
- 단일/다중 이미지 선택
- JPEG/PNG 포맷 지원
- 품질 조절 슬라이더
- 압축 결과 미리보기
- 이미지 공유 기능
- 저장된 이미지 갤러리
- 광고 통합 (AdMob)
- Clean Architecture 적용
- Provider 상태 관리
- GetIt 의존성 주입

---

## 📋 버전 관리 규칙

### 버전 번호 형식
- **Major.Minor.Patch+Build** (예: 1.0.0+5)
- **Major**: 주요 기능 변경 또는 호환성 변경
- **Minor**: 새로운 기능 추가
- **Patch**: 버그 수정
- **Build**: 빌드 번호 (Play Store/App Store 업로드용)

### 변경 유형
- **✨ Added**: 새로운 기능
- **🔧 Changed**: 기존 기능 변경
- **🗑️ Removed**: 기능 제거
- **🐛 Fixed**: 버그 수정
- **🔒 Security**: 보안 관련 변경
- **📦 Dependencies**: 의존성 변경

### 릴리즈 주기
- **Major**: 6개월 ~ 1년
- **Minor**: 1개월 ~ 3개월  
- **Patch**: 1주일 ~ 1개월
- **Hotfix**: 즉시 (심각한 버그 수정)