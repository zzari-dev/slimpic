# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2025-01-24

### Added
- 🆕 **HEIC 완전 지원**: Android 9+ 기기에서 HEIC 파일 자동 변환 및 메타데이터 읽기
- 🔄 **새로 시작 기능**: 압축 완료 후 초기 화면으로 돌아가는 버튼 추가
- 🌐 **완전한 다국어 지원**: 한국어/영어 UI 완성
- 📊 **상세 이미지 정보**: 압축 전후 이미지 메타데이터 비교 표시
- 🔒 **개인정보 보호 강화**: EXIF/GPS 메타데이터 자동 제거
- 📁 **저장된 이미지 관리**: DCIM/SlimPic 폴더의 압축 이미지 그리드 뷰

### Improved
- ⚡ **압축 성능 향상**: Isolate 기반 백그라운드 처리로 UI 반응성 개선
- 🎯 **UI 단순화**: 단일 이미지 선택으로 사용자 경험 개선
- 🔧 **안정성 향상**: 에러 처리 및 로깅 시스템 개선
- 📱 **네이티브 통합**: Android MediaStore API 활용한 갤러리 등록

### Fixed
- 🐛 HEIC 파일 형식 감지 오류 수정
- 🐛 저장된 이미지 로딩 경로 문제 해결
- 🐛 압축 결과 표시 오류 수정
- 🐛 Firebase 설정 오류 해결

### Technical
- 🏗️ Clean Architecture + Repository Pattern 적용
- 📦 의존성 업데이트 및 최적화
- 🔐 환경변수 기반 설정 관리
- 📝 코드 문서화 및 주석 개선

## [1.0.0] - 2025-01-20

### Added
- 🎉 **초기 릴리즈**: SlimPic 이미지 압축 앱 출시
- 📱 기본 이미지 압축 기능
- 🎚️ 품질 조절 슬라이더
- 📤 이미지 공유 기능
- 💾 자동 저장 기능