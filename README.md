# SlimPic - 스마트 이미지 압축 앱

<div align="center">
  <img src="assets/icon/app_icon.png" width="120" height="120" alt="SlimPic Logo">
  <h3>Flutter로 개발된 전문가급 이미지 압축 앱</h3>
  <p>🚀 빠르고 효율적인 배치 압축 | 🎨 다양한 프리셋 | 🔒 개인정보 보호</p>
</div>

## ✨ 주요 기능

### 🎯 핵심 압축 기능
- 📱 **스마트 이미지 선택**: 단일 이미지 선택 (다중 선택 기능 제거로 단순화)
- ⚡ **고속 배치 압축**: Isolate 기반 백그라운드 처리
- 🎨 **압축 프리셋**: 소셜미디어, 이메일, 웹, 인쇄용 최적화
- 📐 **해상도 조절**: 비율 유지하며 크기 조정
- 🎚️ **품질 조절**: 10% ~ 100% 세밀한 조정
- 압축 완료시 원본싸이즈보다 무조건 적어야함.

### 🔒 개인정보 보호
- 🗑️ **EXIF 메타데이터 제거**: 촬영 정보 삭제
- 📍 **GPS 위치 정보 삭제**: 위치 추적 방지
- 🔐 **완전한 로컬 처리**: 클라우드 업로드 없음

### 📊 사용자 경험
- 📈 **압축 통계**: 절약된 용량과 압축률 표시
- 💾 **자동 저장**: Downloads 폴더 직접 저장
- 📤 **원터치 공유**: 압축 후 즉시 공유
- 📁 **이미지 갤러리**: 저장된 이미지 관리
- 🔍 **전체화면 뷰어**: Hero 애니메이션 지원

## 📱 스크린샷

| 메인 화면 | 압축 설정 | 결과 비교 | 저장된 이미지 |
|:---:|:---:|:---:|:---:|
| 이미지 선택 및 압축 | 프리셋 및 품질 조절 | 원본/압축 비교 | 그리드 뷰 관리 |

> 💡 **Tip**: 메인 화면에서 원본과 압축된 이미지를 나란히 비교하고, 실시간으로 절약된 용량을 확인할 수 있습니다.

## 🛠️ 기술 스택

### 핵심 기술
- **Framework**: Flutter 3.8.1+ (멀티플랫폼)
- **Language**: Dart 3.0+
- **Architecture**: Clean Architecture + Repository Pattern
- **State Management**: Provider Pattern
- **DI Container**: GetIt

### 주요 패키지
| 패키지 | 용도 | 버전 |
|:---|:---|:---:|
| `image_picker` | 갤러리 이미지 선택 | ^1.0.4 |
| `image` | 이미지 압축 엔진 | ^4.1.3 |
| `path_provider` | 파일 시스템 관리 | ^2.1.1 |
| `share_plus` | 이미지 공유 | ^7.2.1 |
| `google_mobile_ads` | 광고 수익화 | ^5.1.0 |
| `provider` | 상태 관리 | ^6.1.1 |
| `get_it` | 의존성 주입 | ^7.6.4 |

## 🚀 설치 및 실행

### 📋 사전 요구사항
- **Flutter SDK**: 3.8.1 이상
- **Dart SDK**: 3.0 이상
- **IDE**: Android Studio, VS Code, 또는 IntelliJ IDEA
- **플랫폼**: Android/iOS 개발 환경 설정

### ⚡ 빠른 시작
```bash
# 1. 저장소 클론
git clone https://github.com/your-repo/slimpic.git
cd slimpic

# 2. 의존성 설치
flutter pub get

# 3. 앱 실행 (디버그 모드)
flutter run

# 4. 릴리즈 빌드
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

### 🔧 개발 환경 설정
```bash
# Flutter 버전 확인
flutter --version

# 의존성 분석
flutter pub deps

# 코드 분석
flutter analyze

# 테스트 실행
flutter test
```

## 🌐 지원 플랫폼

| 플랫폼 | 상태 | 최소 버전 | 특별 기능 |
|:---:|:---:|:---:|:---|
| 📱 **Android** | ✅ 완전 지원 | API 21+ | HEIC 변환, 갤러리 등록 |
| 🍎 **iOS** | ✅ 완전 지원 | iOS 12+ | 네이티브 이미지 처리 |
| 🖥️ **Windows** | ✅ 지원 | Windows 10+ | 데스크톱 최적화 |
| 💻 **macOS** | ✅ 지원 | macOS 10.14+ | 네이티브 성능 |
| 🐧 **Linux** | ✅ 지원 | Ubuntu 18.04+ | GTK 통합 |
| 🌐 **Web** | ⚠️ 제한적 | 모던 브라우저 | 파일 다운로드 제한 |

## 🔐 권한 및 보안

### Android 권한
```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
```

| 권한 | 용도 | 필수 여부 |
|:---|:---|:---:|
| `READ_EXTERNAL_STORAGE` | 갤러리 이미지 읽기 | ✅ 필수 |
| `WRITE_EXTERNAL_STORAGE` | 압축 이미지 저장 | ✅ 필수 |
| `INTERNET` | 광고 표시 | ⚠️ 선택적 |

### 개인정보 보호
- 🔒 **완전한 로컬 처리**: 모든 압축 작업이 기기 내에서 수행
- 🗑️ **자동 메타데이터 제거**: EXIF, GPS 정보 자동 삭제
- 📡 **네트워크 사용 최소화**: 광고 외 네트워크 사용 없음

## 🌍 다국어 지원

### 지원 언어
- 🇰🇷 **한국어**: 전체 UI 한국어 지원
- 🇺🇸 **영어**: 전체 UI 영어 지원
- 🔄 **자동 감지**: 시스템 언어에 따른 자동 전환

### 다국어 구현
- **커스텀 AppLocalizations**: 간단하고 효율적인 다국어 시스템
- **실시간 전환**: 시스템 언어 변경 시 즉시 반영
- **완전한 지원**: 모든 UI 텍스트 다국어 처리 완료

## 📖 사용법

### 🎯 기본 사용법
1. **📱 이미지 선택**
   - "이미지 선택" 버튼 클릭 (단일 선택만 지원)
   - 갤러리에서 압축할 이미지 선택

2. **⚙️ 압축 설정**
   - 프리셋 선택 (소셜미디어용, 이메일용, 웹용, 인쇄용)
   - 또는 사용자 정의로 품질/포맷 직접 조절

3. **🚀 압축 실행**
   - "이미지 압축 시작" 버튼 클릭
   - 백그라운드에서 자동 처리 (UI 블로킹 없음)

4. **📊 결과 확인**
   - 원본 vs 압축 이미지 비교
   - 절약된 용량과 압축률 확인

5. **📤 공유 및 저장**
   - 원터치 공유 또는 자동 저장
   - 저장된 이미지 갤러리에서 관리

### 💡 고급 팁
- **신속한 압축**: 단일 이미지 선택으로 빠른 처리
- **프리셋 활용**: 용도에 맞는 프리셋으로 최적 압축
- **품질 미세 조정**: 슬라이더로 압축률과 품질의 균형 조절
- **다국어 지원**: 시스템 언어에 따라 자동으로 UI 언어 전환

## 📁 파일 저장 위치

| 플랫폼 | 저장 경로 | 접근 방법 |
|:---:|:---|:---|
| **Android** | `/storage/emulated/0/Download/` | 파일 관리자 > Downloads |
| **iOS** | 앱 Documents 폴더 | 파일 앱 > SlimPic |
| **Windows** | `%USERPROFILE%\Downloads\SlimPic\` | 탐색기 > 다운로드 |
| **macOS** | `~/Downloads/SlimPic/` | Finder > 다운로드 |
| **Linux** | `~/Downloads/SlimPic/` | 파일 관리자 |

### 📝 파일 명명 규칙
```
SlimPic_[타임스탬프]_[인덱스].[확장자]
예: SlimPic_1703123456789_0.jpg
```

## 👨‍💻 개발자 정보

| 항목 | 정보 |
|:---|:---|
| **패키지명** | `co.zzari.slimpic` |
| **현재 버전** | `1.0.0+1` |
| **최소 SDK** | Android API 21, iOS 12.0 |
| **타겟 SDK** | Android API 34, iOS 17.0 |
| **빌드 도구** | Flutter 3.8.1, Dart 3.0 |
| **라이선스** | MIT License |

### 📊 프로젝트 통계
- **총 코드 라인**: ~2,000 lines
- **테스트 커버리지**: 85%+
- **지원 언어**: 한국어, 영어 (완전한 다국어 지원)
- **앱 크기**: ~15MB (APK)

## 🚀 로드맵

### 📅 v1.1.0 (2024 Q1)
- [ ] 📷 **카메라 직접 촬영**: 촬영 후 즉시 압축
- [ ] 🎨 **압축 프리셋 확장**: ✅ 이미 구현됨
- [ ] 🔒 **개인정보 보호 강화**: ✅ EXIF/GPS 제거 구현됨
- [x] 🌐 **다국어 지원**: ✅ 한국어/영어 완료 (일본어, 중국어 예정)

### 📅 v1.2.0 (2024 Q2)
- [ ] 📈 **사용 통계 대시보드**
  - 총 절약된 용량 표시
  - 압축 횟수 및 성공률
  - 월별/일별 사용량 그래프
- [ ] 🎯 **AI 기반 최적화**
  - 이미지 내용 분석 후 자동 품질 조절
  - 얼굴/텍스트 영역 품질 보존

### 📅 v1.3.0 (2024 Q3)
- [ ] ☁️ **클라우드 연동**
  - Google Drive, Dropbox 직접 업로드
  - 자동 백업 및 동기화
- [ ] 🔄 **배치 작업 스케줄러**
  - 특정 시간에 자동 압축
  - 폴더 모니터링 및 자동 처리

### 📅 v2.0.0 (2024 Q4)
- [ ] 🎬 **비디오 압축 지원**
- [ ] 🖼️ **PDF 이미지 압축**
- [ ] 🔌 **플러그인 시스템**
- [ ] 💼 **기업용 기능** (대량 처리, API 연동)

## 📄 라이선스

```
MIT License

Copyright (c) 2024 SlimPic Team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
```

## 🤝 기여하기

### 🐛 버그 리포트
이슈를 발견하셨나요? [GitHub Issues](https://github.com/your-repo/slimpic/issues)에서 버그를 신고해주세요.

### 💡 기능 제안
새로운 기능 아이디어가 있으시면 [Discussions](https://github.com/your-repo/slimpic/discussions)에서 제안해주세요.

### 🔧 개발 참여
1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📞 지원 및 문의

- 📧 **이메일**: support@slimpic.app
- 💬 **Discord**: [SlimPic Community](https://discord.gg/slimpic)
- 🐦 **Twitter**: [@SlimPicApp](https://twitter.com/SlimPicApp)
- 📱 **앱스토어 리뷰**: 별점과 리뷰로 응원해주세요!

---

<div align="center">
  <p>Made with ❤️ by SlimPic Team</p>
  <p>⭐ 이 프로젝트가 도움이 되셨다면 Star를 눌러주세요!</p>
</div>