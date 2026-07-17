# 002-10 macOS ScreenshotTidy

## 프로젝트 개요
메뉴바/Dock 아이콘 없는 백그라운드 스크린샷 정리기. reorx ScreenshotOrganizer(메뉴바 아이콘 차지)를 대체.
~/Desktop 의 스크린샷·녹화 파일을 날짜 폴더로 자동 이동.

## 기술 스택
- Swift (AppKit, NSApplication .accessory) — 단일 파일 swiftc 컴파일
- 빌드: build.sh → ~/Applications/ScreenshotTidy.app

## 동작
- ~/Desktop 를 3초마다 폴링
- 스크린샷(`Screenshot/Screen Shot/스크린샷 *.png`) → `~/Desktop/YYYY/MM/`
- 화면 녹화(`Screen Recording/화면 기록 *.mov,*.mp4`) → `~/Desktop/recordings/YYYY/MM/`
- 날짜는 파일명(YYYY-MM-DD)에서 추출, 없으면 파일 생성일
- 로그: ~/Library/Logs/screenshot-tidy.log

## 핵심 규칙
- 메뉴바 아이콘 없음(NSStatusItem 미생성) + Dock 없음(.accessory + LSUIElement).
- 안전장치: 엄격한 파일명 패턴만, 최상위 파일만, 2초 이상 안정된 파일만 이동.
- 처음 실행 시 macOS가 "데스크탑 폴더 접근 허용" 묻는다 → 허용해야 동작(TCC).
- 종료: `pkill -x ScreenshotTidy`. 로그인 시 자동 실행은 로그인 항목(Login Items)으로 등록.

## 하지 말 것
- reorx ScreenshotOrganizer와 동시 실행 장기화 금지(둘 다 같은 파일 노리면 경쟁). 검증 후 reorx는 종료.
- 이모지 사용 금지(전역 정책).
