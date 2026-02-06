# Runtopilot

Apple Watch 심박수 기반 실시간 러너스하이 유도 코칭 앱

## 개요

Runtopilot은 Apple Watch에서 실시간으로 심박수를 모니터링하고, 러너스하이를 경험할 수 있도록 트레드밀 속도와 인클라인을 자동으로 추천해주는 앱입니다.

## 러너스하이 과학

- **러너스하이**는 최대심박수의 70-85% (Zone 3-4)에서 20분 이상 유지할 때 엔도르핀과 엔도카나비노이드 분비로 발생합니다
- Runtopilot은 심박수를 이 "스윗 스팟"에 정확히 유지시키기 위해 4단계 페이즈로 코칭합니다

## 4-Phase 코칭 시스템

| 페이즈 | 시간 | 목표 | 설명 |
|--------|------|------|------|
| Warm Up | 0~5분 | Zone 1-2 | 몸을 천천히 깨우기 |
| Build Up | 5~15분 | Zone 2-3 | 점진적으로 심박수 올리기 |
| Sustain High | 15~40분 | Zone 3-4 | 러너스하이 존 유지 |
| Cool Down | 40분~ | Zone 1-2 | 서서히 마무리 |

## 프로젝트 구조

```
Runtopilot/
├── Shared/                     # iOS & watchOS 공유 코드
│   ├── Models/
│   │   ├── HeartRateData.swift          # 심박수 데이터 모델
│   │   ├── CoachingRecommendation.swift # 속도/인클라인 추천 모델
│   │   ├── RunnerProfile.swift          # 러너 프로필 (나이, 안정시HR 등)
│   │   └── WorkoutPhase.swift           # 운동 페이즈 정의
│   └── Engine/
│       ├── HeartRateZoneCalculator.swift # 5-Zone 심박수 존 계산
│       └── RunnerHighCoach.swift        # 핵심 코칭 알고리즘
│
├── Runtopilot/                 # iOS 앱
│   ├── RuntopilotApp.swift
│   ├── ContentView.swift
│   ├── Views/
│   │   ├── DashboardView.swift          # 메인 대시보드
│   │   ├── LiveCoachingView.swift       # 실시간 코칭 화면
│   │   ├── ProfileSetupView.swift       # 프로필 설정
│   │   └── SessionHistoryView.swift     # 세션 기록
│   ├── ViewModels/
│   │   └── CoachingViewModel.swift      # 코칭 상태 관리
│   └── Services/
│       ├── WatchConnector.swift         # WatchConnectivity (iPhone 측)
│       └── HapticFeedbackService.swift  # 햅틱 피드백
│
└── RuntopilotWatch/            # watchOS 앱
    ├── RuntopilotWatchApp.swift
    ├── Views/
    │   └── WatchWorkoutView.swift       # 워치 운동 화면
    └── Services/
        ├── HeartRateMonitor.swift        # HealthKit 심박수 모니터링
        └── PhoneConnector.swift          # WatchConnectivity (Watch 측)
```

## 핵심 기술

- **HealthKit**: Apple Watch 심박수 실시간 수집
- **WatchConnectivity**: Watch <-> iPhone 실시간 데이터 통신
- **HKWorkoutSession**: 백그라운드 심박수 모니터링
- **SwiftUI**: 반응형 UI (iOS + watchOS)

## 코칭 알고리즘

```
심박수 < 목표 존 하한  ->  속도 UP 또는 인클라인 UP
심박수 = 목표 존       ->  현재 페이스 유지
심박수 > 목표 존 상한  ->  속도 DOWN 또는 인클라인 DOWN
```

심박수 추세(상승/하강)를 함께 분석하여 과도한 조정을 방지합니다.

## Xcode 프로젝트 설정

1. Xcode에서 새 프로젝트 생성: **iOS App with Watch App**
2. 위 소스 파일들을 해당 타겟에 추가
3. Capabilities에서 **HealthKit** 활성화 (iOS + watchOS 모두)
4. `Shared/` 폴더의 파일들은 양쪽 타겟 모두에 추가
5. Build & Run

## 요구사항

- iOS 17.0+
- watchOS 10.0+
- Xcode 15.0+
- Apple Watch (심박수 센서 필수)
