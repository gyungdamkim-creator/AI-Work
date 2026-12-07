# 노브랜드 장보기 — 아이폰에 설치하기

두 가지 방법이 있어요. **Mac이 없으면 1번**, Mac이 있고 진짜 앱으로 쓰고 싶으면 2번.

---

## 1. 웹앱으로 설치 (Mac 필요 없음, 5분)

`docs/` 폴더가 홈 화면 앱으로 설치되는 웹앱(PWA)이에요. 인터넷 주소(https)에 한 번 올려 두면, 아이폰 Safari에서 홈 화면에 추가할 수 있어요. 한 번 열고 나면 매장 안에서 인터넷이 약해도 열려요.

### 1-1. GitHub Pages로 주소 만들기 (아이폰 Safari만으로 가능)

1. Safari에서 https://github.com/gyungdamkim-creator/AI-Work/settings 를 열고 로그인해요.
2. **General** 화면 맨 아래 **Danger Zone** → **Change visibility** → **Change to public**을 눌러요. 확인 칸을 차례로 누르고 저장소 이름 `gyungdamkim-creator/AI-Work`를 입력해 확정해요.
3. 설정 메뉴에서 **Pages**로 가요. 폰 화면에서는 위쪽 메뉴 목록 안에 있어요.
4. **Build and deployment → Source**: `Deploy from a branch`
   **Branch**: `claude/friendly-carson-frajh8`, 폴더 `/docs` → **Save**
5. 1~2분 뒤 Pages 화면 위에 **Your site is live at https://gyungdamkim-creator.github.io/AI-Work/** 가 떠요.

> 나중에 이 브랜치를 main에 합치면, Pages의 Branch를 `main` / `/docs`로 바꿔 주세요.
>
> 다른 방법: 저장소를 비공개로 두고 싶으면 Netlify(https://app.netlify.com)에 GitHub로 가입한 뒤 이 저장소를 연결하고, 게시 폴더(Publish directory)를 `docs`로 정해도 돼요.

### 1-2. 아이폰에 설치

1. 아이폰 **Safari**로 https://gyungdamkim-creator.github.io/AI-Work/ 를 열어요. 크롬이 아닌 Safari여야 해요.
2. 아래쪽 **공유 버튼(□↑)** → **홈 화면에 추가** → **추가**를 눌러요.
3. 홈 화면에 빨간 바탕에 노란 가격표 모양의 **장보기** 아이콘이 생겨요. 누르면 주소창 없이 앱처럼 열려요.

가격과 목록은 아이폰 안에 저장돼요. 다른 기기로 옮길 때는 목록 화면 아래의 **가격 백업/불러오기**를 쓰세요.

---

## 2. 네이티브 앱으로 설치 (Mac + Xcode 필요)

`ios/` 폴더가 SwiftUI로 만든 아이폰 앱이에요.

**준비물:** Mac, Xcode 16 이상(App Store에서 무료), 아이폰(iOS 17 이상), 아이폰과 Mac을 잇는 케이블, Apple ID.

1. Mac에서 이 저장소를 내려받고 `ios/NoBrandShopping.xcodeproj`를 더블클릭해 Xcode로 열어요.
2. 왼쪽 목록에서 맨 위 **NoBrandShopping** → **Signing & Capabilities** 탭으로 가요.
   - **Team**: 내 Apple ID를 골라요. 없으면 *Add an Account…*로 로그인해요. 유료 개발자 계정이 없어도 돼요.
   - **Bundle Identifier**: `com.example.nobrandshopping`을 `com.내이름.nobrandshopping`처럼 나만의 값으로 바꿔요.
3. 아이폰을 케이블로 연결하고, Xcode 위쪽 기기 목록에서 내 아이폰을 골라요.
4. 아이폰에서 **설정 → 개인정보 보호 및 보안 → 개발자 모드**를 켜고 재시동해요. 처음 한 번만 하면 돼요.
5. Xcode에서 **▶ (Run)** 버튼을 눌러요.
6. 처음 실행하면 아이폰에서 "신뢰하지 않는 개발자"라고 나와요. **설정 → 일반 → VPN 및 기기 관리**에서 내 Apple ID를 **신뢰**한 뒤 앱을 다시 열어요.

> 무료 Apple ID로 설치한 앱은 **7일마다** 만료돼요. 만료되면 Mac에 연결하고 ▶를 다시 누르면 데이터는 그대로 두고 다시 설치돼요. 기간 제한 없이 쓰거나 가족에게 TestFlight로 나눠 주려면 Apple Developer Program(연 129,000원)이 필요해요.

### 앱 기능

- **가격표 탭**
  - 카테고리별 노브랜드 기준가와 검색이 있어요.
  - 노란 가격 칸을 누르면 가격을 고칠 수 있어요.
  - 카드를 길게 누르면 기준가로 되돌릴 수 있어요.
  - 오른쪽 위 **+**로 상품을 직접 추가해요.
- **장보기 목록 탭**
  - 합계, 예산 대비 남은 금액, 기준가 대비 차이를 보여 줘요.
  - 오른쪽으로 밀면 샀음 표시, 왼쪽으로 밀면 빼기예요.
  - 수량을 바꿀 수 있고, 목록을 카카오톡 등으로 보낼 수 있어요.
- **설정 탭**
  - 가격 확인일과 예산을 정해요.
  - 모든 가격을 기준가로 되돌릴 수 있어요.
  - 백업을 내보내고 클립보드에서 불러올 수 있어요.
- 빼기, 수정, 초기화 같은 작업은 4초 동안 화면 아래 **되돌리기**로 취소할 수 있어요.

기준가는 노브랜드 매장 가격대를 참고한 **예시 값**이에요. 실제 가격은 매장과 시기마다 다르니 매장 가격표를 보고 고쳐 쓰세요.
