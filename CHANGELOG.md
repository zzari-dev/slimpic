# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.2] - 2024-12-19

### Added
- 📱 **HEIC 파일 지원**
  - Android에서 HEIC/HEIF 파일을 JPEG로 자동 변환
  - ImageDecoder API 사용 (Android 9+ 필요)
  - 네이티브 변환으로 고품질 유지
  - 변환 실패 시 사용자 친화적 에러 메시지

### Technical
- `ImageService`: HEIC 감지 및 변환 로직 추가
- `MainActivity`: convertHeic 메서드 구현
- Android 9 이상에서 HEIC → JPEG 변환 지원

### Supported Formats
- ✅ HEIC/HEIF → JPEG 변환
- ✅ 기존 모든 이미지 형식 유지

## [1.0.1] - 2024-12-19

### Added
- 🌍 **완전한 다국어 지원 구현**
  - 한국어 (ko) 및 영어 (en) 지원
  - 시스템 언어 자동 감지 및 전환
  - 커스텀 AppLocalizations 클래스 구현
  - 모든 UI 텍스트 다국어 처리 완료

### Changed
- 📱 **단일 이미지 선택으로 단순화**
  - 다중 선택 기능 제거로 사용자 경험 개선
  - 더 빠르고 직관적인 이미지 처리
  - UI 복잡성 감소

### Technical
- `lib/core/app_localizations.dart`: 다국어 지원 클래스 추가
- `lib/l10n/`: 다국어 리소스 파일 추가
- 모든 하드코딩된 한국어 텍스트를 다국어 키로 변경
- 메인 화면, 저장된 이미지 화면, 이미지 비교 위젯 다국어 지원

### Supported Languages
- 🇰🇷 한국어 (Korean)
- 🇺🇸 영어 (English)

## [1.0.0] - 2024-12-18

### Added
- 🚀 **초기 릴리즈**
  - Flutter 기반 이미지 압축 앱
  - 고품질 이미지 압축 엔진
  - EXIF/GPS 메타데이터 자동 제거
  - 다양한 압축 프리셋 지원
  - 실시간 이미지 비교 기능
  - 저장된 이미지 갤러리 관리
  - 광고 수익화 시스템 통합

### Features
- **이미지 압축**: 고급 압축 알고리즘으로 최적화
- **개인정보 보호**: 완전한 로컬 처리, 메타데이터 제거
- **사용자 경험**: 직관적인 UI/UX, 실시간 미리보기
- **멀티플랫폼**: Android, iOS, Windows, macOS, Linux 지원

### Technical Stack
- **Framework**: Flutter 3.8.1+
- **Language**: Dart 3.0+
- **Architecture**: Clean Architecture + Repository Pattern
- **State Management**: Provider Pattern
- **DI Container**: GetIt

---

## 버전 관리 규칙

### 버전 번호 체계
- **Major (X.0.0)**: 호환성이 깨지는 주요 변경사항
- **Minor (0.X.0)**: 새로운 기능 추가 (하위 호환성 유지)
- **Patch (0.0.X)**: 버그 수정 및 소규모 개선

### 변경사항 분류
- **Added**: 새로운 기능
- **Changed**: 기존 기능의 변경
- **Deprecated**: 곧 제거될 기능
- **Removed**: 제거된 기능
- **Fixed**: 버그 수정
- **Security**: 보안 관련 수정
- **Technical**: 기술적 개선사항

### 이모지 가이드
- 🚀 새로운 기능
- 🐛 버그 수정
- 📱 UI/UX 개선
- 🔒 보안 강화
- ⚡ 성능 개선
- 🌍 다국어 지원
- 📚 문서 업데이트
- 🔧 기술적 개선