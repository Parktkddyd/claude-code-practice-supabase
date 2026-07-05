# 모임 이벤트 관리 MVP 개발 로드맵

정기 모임 주최자가 "이번에 몇 명 오나요?"라는 질문에 카톡방을 뒤지지 않고 한 화면에서 바로 답할 수 있게 하는 그룹/이벤트/참석 관리 서비스입니다.

## 개요

모임 이벤트 관리 MVP는 스터디·동호회·소모임을 운영하는 주최자를 위한 참석 현황 관리 도구로, 다음 기능을 제공합니다:

- **그룹 관리**: 그룹 생성, 멤버 이메일 초대, 멤버 목록/역할 관리 (F001~F006)
- **이벤트 관리**: 그룹 내 이벤트(일시/장소) 생성, 날짜순 조회, 삭제 (F007~F009, F012)
- **참석 응답**: 멤버의 참석/불참 응답 등록·수정 및 이벤트별 인원 현황 요약 (F010, F011)

> 기반: Next.js 15 App Router + React 19 + Supabase(PostgreSQL/Auth) + shadcn/ui. 기존 스타터킷의 `profiles` 테이블과 Supabase Auth(이메일/비밀번호, 구글 OAuth) 위에 그룹 단위 협업 흐름을 얹습니다.

> **개발 전략 (스키마 후행 배치)**: 이 로드맵은 Phase 1에서 **즉시 마이그레이션을 실행하지 않습니다**. 대신 Phase 1에서는 타입 시그니처와 라우팅 골격만 먼저 세우고, **Phase 2에서 더미 데이터로 UI/UX를 완성**한 뒤, 화면 플로우가 확정되면서 드러난 데이터 요구사항을 반영해 **Phase 3에서 실제 데이터베이스 스키마·RLS를 구현**합니다. 이렇게 하면 UI 검증 이후 필요한 스키마 보완을 거쳐 마이그레이션을 한 번에 안정적으로 확정할 수 있어, 조기 마이그레이션 후 재작업(rework)을 줄일 수 있습니다.

## 개발 워크플로우

1. **작업 계획**
   - 기존 코드베이스(`app/protected`, `lib/supabase`, `supabase/migrations`)를 학습하고 현재 상태 파악
   - 새로운 작업을 포함하도록 `ROADMAP.md` 업데이트
   - 우선순위 작업은 마지막 완료된 작업 다음에 삽입

2. **작업 생성**
   - 기존 마이그레이션 패턴(`security definer` + `search_path=''`)과 컴포넌트 패턴(`"use client"` + `createClient()` + `router.refresh()`)을 파악
   - 고수준 명세서, 관련 파일, 수락 기준, 구현 단계 포함
   - DB/비즈니스 로직 작업 시 "## 테스트 체크리스트" 섹션 필수 포함 (수동 시나리오 + RLS 우회 검증)

3. **작업 구현**
   - 작업 파일의 명세서를 따라 기능 구현
   - Server Action / 클라이언트 폼 구현 후 실제 계정으로 시나리오 테스트 수행
   - 각 단계 완료 후 진행 상황 업데이트
   - 각 단계 완료 후 중단하고 추가 지시를 기다림

4. **로드맵 업데이트**
   - 로드맵에서 완료된 작업을 ✅로 표시 (`/update-roadmap` 스킬 활용)

## 기술적 결정 사항 (PRD 기반)

- **데이터 변경은 Server Action 우선**: 그룹/이벤트/응답 생성·수정·삭제는 별도 API Route 없이 Server Action으로 처리 (`auth/confirm`만 Route Handler를 쓰는 기존 패턴 유지).
- **실시간 없음**: Realtime 구독 대신 `router.refresh()`로 서버 컴포넌트 데이터 재조회.
- **RLS 무한 재귀 회피**: 그룹 멤버 여부 확인은 `public.is_group_member(...)` `security definer` 함수로 감싸 재사용 (**Phase 3에서 구현**). Phase 1~2 단계에서는 실제 RLS를 적용하지 않고 더미 데이터로 화면 플로우를 확정하며, Phase 3에서 스키마와 함께 RLS를 실제 구축한다.
- **역할 2단계**: owner(주최자) / member(멤버). 그룹당 owner 1명 고정.
- **미응답 = row 부재**: `event_responses`에 행이 없으면 미응답으로 간주.

## 구조 우선 접근법 (Structure-First)

이 로드맵은 **골격(타입·라우팅) → UI → 스키마 → 기능 → 최적화** 순서를 따릅니다.

- **Phase 1**에서 타입 시그니처와 라우트 골격, shadcn 컴포넌트만 먼저 세워 Phase 2의 UI 작업이 정상 빌드되도록 합니다. (실제 마이그레이션은 하지 않음)
- **Phase 2**에서는 더미 데이터로 모든 페이지·컴포넌트의 정적 마크업을 완성해 전체 화면 플로우를 먼저 체험할 수 있게 합니다.
- **Phase 3**에서 UI로 확정된 데이터 요구사항을 반영해 실제 데이터베이스 스키마·RLS·헬퍼 함수를 구현합니다.
- **Phase 4**에서 더미 데이터를 실제 Supabase 조회/Server Action으로 교체하며 핵심 기능을 구현합니다.
- **Phase 5**에서 RLS 검증, 통합 테스트, 품질 게이트, 배포로 마무리합니다.

> UI 작업(Phase 2)은 스키마(Phase 3)에 앞서 진행되므로, 화면 플로우가 확정된 뒤 실제 스키마를 설계·구현할 수 있습니다. Phase 4의 각 기능 Task는 대응되는 Phase 2 UI Task와 Phase 3 스키마가 준비되면 착수할 수 있습니다.

---

## 개발 단계

### Phase 1: 애플리케이션 골격 구축

타입 시그니처와 라우팅 골격만 먼저 설정하여 Phase 2의 UI 작업이 정상 빌드되도록 한다. 이 단계에서는 실제 마이그레이션을 실행하지 않으며, 신규 테이블에 대한 타입 골격과 조회 함수 시그니처, 라우트 스캐폴딩만 준비한다. (실제 스키마·조회 로직은 각각 Phase 3, Phase 4에서 구현.)

- **Task 004: TypeScript 타입 시그니처 정의 및 데이터 조회 헬퍼 골격** - 우선순위
  - **설명 및 영향 범위**: 신규 테이블(groups/group_members/events/event_responses)에 대한 타입 정의와 `lib/`의 그룹/이벤트/응답 조회용 서버 함수 **시그니처 골격**을 작성. 이후 모든 페이지가 이 타입/헬퍼에 의존. (실제 테이블 생성 및 `database.types.ts` 재생성은 Phase 3에서, 조회 로직 채우기는 Phase 4의 Task 004-IMPL에서 진행. 여기서는 시그니처/타입 골격까지만.)
  - **예상 난이도**: 낮음
  - **관련 파일**: `lib/supabase/database.types.ts` (수동 타입 골격 또는 임시 인터페이스), `lib/queries/groups.ts` (신규), `lib/queries/events.ts` (신규)
  - 구현 사항:
    - [ ] 신규 4개 테이블에 대응하는 TypeScript 인터페이스/타입 골격 정의 (실제 `gen types` 재생성은 Phase 3)
    - [ ] 그룹 목록/상세 조회 함수 시그니처 정의 (`group_members` join `groups`)
    - [ ] 이벤트 목록/상세 조회 함수 시그니처 정의
    - [ ] 응답 현황 집계 조회 함수 시그니처 정의 (참석/불참/미응답)
    - [ ] 각 조회 함수에 JSDoc 주석 추가 (본문은 미구현 스텁)
  - **테스트 체크리스트**:
    - [ ] `npm run typecheck` 통과
    - [ ] 4개 신규 테이블 타입이 시그니처 수준으로 정의됨

- **Task 005: 라우팅 골격 및 shadcn 컴포넌트 설치** - 우선순위
  - **설명 및 영향 범위**: `/protected/groups` 하위 라우트 구조와 빈 페이지 스캐폴딩, 신규 shadcn 컴포넌트 설치. 이후 모든 Phase 2~5 페이지의 기반.
  - **예상 난이도**: 낮음
  - **관련 파일**: `app/protected/groups/page.tsx`, `app/protected/groups/[groupId]/page.tsx`, `app/protected/groups/[groupId]/events/[eventId]/page.tsx`
  - 구현 사항:
    - [ ] 그룹 목록/상세/이벤트 상세 3개 페이지 빈 껍데기 생성
    - [ ] shadcn `dialog` 컴포넌트 설치 (`avatar` 선택)
    - [ ] 기존 protected 홈에서 그룹 목록으로의 네비게이션 링크 추가
    - [ ] 비멤버 접근 시 `notFound()` / 리다이렉트 처리 골격
  - **테스트 체크리스트**:
    - [ ] 3개 경로 접근 시 인증 가드 정상 동작
    - [ ] `npm run build` 통과

### Phase 2: UI/UX 완성 (더미 데이터 활용)

라우팅 골격 위에서 모든 페이지·컴포넌트의 **정적 마크업**을 하드코딩된 더미 데이터로 완성한다. 이 단계에서는 Supabase 조회나 Server Action을 연결하지 않고, shadcn/ui 기반 화면과 반응형 레이아웃, 사용자 플로우만 확정한다. 여기서 확정된 화면 요구사항이 Phase 3 스키마 설계의 입력이 된다. 기존 `SignUpForm` 패턴(`"use client"` + `useState`)의 시각적 구조를 재사용한다.

- **Task 006-UI: 공통 뱃지 컴포넌트 및 그룹 목록 UI (F001, F002)** - 우선순위
  - **설명 및 영향 범위**: 재사용 뱃지 컴포넌트와 그룹 목록/생성 다이얼로그의 정적 마크업. 더미 그룹 배열로 카드·빈 상태·다이얼로그 UI 완성 (생성 로직은 Phase 4 Task 006).
  - **예상 난이도**: 낮음
  - **관련 파일**: `components/groups/role-badge.tsx`, `components/groups/status-badge.tsx`, `components/groups/group-list.tsx`, `components/groups/create-group-dialog.tsx`, `app/protected/groups/page.tsx`, `lib/dummy/groups.ts` (신규)
  - 구현 사항:
    - [ ] `RoleBadge`: owner/member 뱃지 (shadcn `Badge`)
    - [ ] `StatusBadge`: 참석/불참/미응답 뱃지
    - [ ] `GroupList`: 더미 그룹 배열로 카드 렌더링 (그룹명, 멤버 수, 역할 뱃지)
    - [ ] `CreateGroupDialog`: Dialog + Input + Button 마크업 (제출 핸들러는 빈 스텁)
    - [ ] 그룹 미소속 시 빈 상태(empty state) UI
    - [ ] 반응형(모바일/데스크톱) 카드 그리드 및 다이얼로그 레이아웃
  - **테스트 체크리스트**:
    - [ ] 더미 데이터로 그룹 카드가 정상 렌더링됨
    - [ ] 빈 상태 UI가 더미 빈 배열에서 노출됨
    - [ ] `npm run build` 통과

- **Task 007-UI: 그룹 상세 헤더·멤버 목록 UI (F003, F005, F006)**
  - **설명 및 영향 범위**: 그룹 상세 페이지의 헤더와 멤버 목록 정적 마크업. 더미 멤버 배열로 이름/이메일/역할 표시, owner 조건부 제거 버튼 UI (제거 로직은 Phase 4 Task 007).
  - **예상 난이도**: 낮음
  - **관련 파일**: `app/protected/groups/[groupId]/page.tsx`, `components/groups/group-header.tsx`, `components/groups/member-list.tsx`, `lib/dummy/groups.ts`
  - 구현 사항:
    - [ ] `GroupHeader`: 그룹명, 멤버 수 표시 (F003)
    - [ ] `MemberList`: 더미 멤버로 이름/이메일/역할 뱃지 표시 (F005)
    - [ ] owner 뷰일 때 제거 버튼 노출 마크업 (더미 role 플래그로 분기, F006)
    - [ ] 멤버 목록 반응형 레이아웃
  - **테스트 체크리스트**:
    - [ ] 더미 멤버 목록이 역할 뱃지와 함께 렌더링됨
    - [ ] owner 더미 플래그일 때만 제거 버튼이 보임
    - [ ] `npm run build` 통과

- **Task 008-UI: 멤버 초대 다이얼로그 UI (F004)**
  - **설명 및 영향 범위**: 이메일 초대 다이얼로그의 정적 마크업과 에러/성공 메시지 표시 영역 (실제 가입자 확인·초대 로직은 Phase 4 Task 008).
  - **예상 난이도**: 낮음
  - **관련 파일**: `components/groups/invite-member-dialog.tsx`
  - 구현 사항:
    - [ ] `InviteMemberDialog`: 이메일 입력 폼 + 제출 버튼 마크업 (owner 조건부 노출)
    - [ ] 에러 메시지 표시 영역 (빨간색 강조 스타일)
    - [ ] 성공 안내 표시 영역
  - **테스트 체크리스트**:
    - [ ] 다이얼로그 열기/닫기 UI 동작
    - [ ] 에러/성공 메시지 영역 스타일 확인
    - [ ] `npm run build` 통과

- **Task 009-UI: 이벤트 목록·생성 UI (F007, F008)**
  - **설명 및 영향 범위**: 그룹 상세 페이지 내 이벤트 목록과 생성 다이얼로그의 정적 마크업. 더미 이벤트 배열로 날짜순 리스트 표시 (생성 로직은 Phase 4 Task 009).
  - **예상 난이도**: 낮음
  - **관련 파일**: `components/groups/event-list.tsx`, `components/groups/create-event-dialog.tsx`, `lib/dummy/events.ts` (신규)
  - 구현 사항:
    - [ ] `EventList`: 더미 이벤트를 날짜순 리스트로 표시 (F008), 항목 클릭 시 상세 라우트 링크
    - [ ] `CreateEventDialog`: 제목/일시/장소(선택) 입력 폼 마크업 (owner 조건부 노출, F007)
    - [ ] 이벤트 없음 빈 상태 UI
    - [ ] 반응형 리스트/폼 레이아웃
  - **테스트 체크리스트**:
    - [ ] 더미 이벤트가 날짜순으로 렌더링됨
    - [ ] 생성 다이얼로그 폼 필드 노출 확인
    - [ ] `npm run build` 통과

- **Task 010-UI: 이벤트 상세·삭제 UI (F009, F012)**
  - **설명 및 영향 범위**: 이벤트 상세 페이지의 정보 표시와 owner 삭제 버튼 정적 마크업 (삭제 로직은 Phase 4 Task 010).
  - **예상 난이도**: 낮음
  - **관련 파일**: `app/protected/groups/[groupId]/events/[eventId]/page.tsx`, `components/groups/event-detail.tsx`, `lib/dummy/events.ts`
  - 구현 사항:
    - [ ] `EventDetail`: 더미 이벤트로 제목/일시/장소 표시 (F009)
    - [ ] owner 뷰일 때 삭제 버튼 노출 마크업 (F012)
    - [ ] 이벤트 상세 반응형 레이아웃
  - **테스트 체크리스트**:
    - [ ] 더미 이벤트 정보가 정상 표시됨
    - [ ] owner 더미 플래그일 때만 삭제 버튼 노출
    - [ ] `npm run build` 통과

- **Task 011-UI: 참석 버튼·인원 현황 UI (F010, F011)**
  - **설명 및 영향 범위**: 참석/불참 버튼과 인원 현황 요약의 정적 마크업. 더미 응답 데이터로 하이라이트·카운트·명단 표시 (upsert/집계 로직은 Phase 4 Task 011, 012).
  - **예상 난이도**: 낮음
  - **관련 파일**: `components/groups/attendance-buttons.tsx`, `components/groups/attendance-summary.tsx`, `lib/dummy/events.ts`
  - 구현 사항:
    - [ ] `AttendanceButtons`: "참석"/"불참" 버튼, 더미 내 응답 상태 하이라이트
    - [ ] `AttendanceSummary`: 참석/불참/미응답 인원 수 요약 카드
    - [ ] 상태별 응답자 명단 리스트 마크업 (StatusBadge 재사용)
    - [ ] 반응형 요약/명단 레이아웃
  - **테스트 체크리스트**:
    - [ ] 더미 응답 기준으로 버튼 하이라이트가 표시됨
    - [ ] 참석/불참/미응답 카운트·명단이 렌더링됨
    - [ ] `npm run build` 통과

### Phase 3: 데이터베이스 스키마 및 RLS 구현

Phase 2에서 UI/UX가 완성된 후, 화면 플로우로 확정된 데이터 요구사항을 반영해 실제 데이터베이스 스키마·RLS·헬퍼 함수를 구현한다. 필요 시 UI 보완 후 진행한다. 기존 마이그레이션 파일 5개 다음 순번으로 신규 마이그레이션 3개를 추가하며, 기존 마이그레이션 패턴(`security definer` + `search_path=''`)을 따른다.

- **Task 001: groups / group_members 테이블 및 헬퍼 함수 마이그레이션** - 우선순위
  - **설명 및 영향 범위**: `groups`, `group_members` 테이블 생성, RLS 정책, `is_group_member()` 헬퍼 함수, 그룹 생성 시 owner 자동 등록 트리거. 이후 모든 테이블 RLS가 이 헬퍼에 의존.
  - **예상 난이도**: 높음 (RLS 순환 참조 회피 설계가 핵심)
  - **관련 파일**: `supabase/migrations/xxxxx_create_groups_and_members.sql`
  - 구현 사항:
    - [ ] `groups` 테이블 (id, name, owner_id → profiles.id, created_at, updated_at)
    - [ ] `group_members` 테이블 (id, group_id, user_id, role text check('owner'|'member') default 'member', joined_at) + `(group_id, user_id)` unique 제약
    - [ ] `public.is_group_member(group_id uuid, user_id uuid)` `security definer` + `search_path=''` 함수 작성
    - [ ] `groups` RLS: select=멤버만, insert=본인 owner_id만, update/delete=owner만
    - [ ] `group_members` RLS: select=같은 그룹 멤버만, insert/delete=해당 그룹 owner만
    - [ ] 그룹 생성 시 owner를 role='owner'로 자동 insert하는 트리거 또는 함수
    - [ ] `updated_at` 자동 갱신 트리거 (기존 profiles 패턴 재사용)
  - **테스트 체크리스트**:
    - [ ] `supabase migration up` 로컬 적용 시 에러 없음
    - [ ] 두 테이블에 RLS 활성화됨 (`get_advisors` 또는 Studio 확인)
    - [ ] 그룹 생성 시 owner가 group_members에 role='owner'로 등록됨
    - [ ] `is_group_member()` 호출 시 RLS 무한 재귀 없음
    - [ ] 비멤버 계정으로 다른 그룹 select 시 0행 반환

- **Task 002: events 테이블 마이그레이션**
  - **설명 및 영향 범위**: `events` 테이블 생성 및 RLS. 그룹 멤버 여부를 `is_group_member()`로 확인, 생성/삭제는 owner만.
  - **예상 난이도**: 중간
  - **관련 파일**: `supabase/migrations/xxxxx_create_events.sql`
  - 구현 사항:
    - [ ] `events` 테이블 (id, group_id → groups.id on delete cascade, title, event_at timestamptz not null, location nullable, created_by, created_at, updated_at)
    - [ ] `events` RLS: select=그룹 멤버, insert/update/delete=owner만 (is_group_member + role 확인)
    - [ ] `updated_at` 자동 갱신 트리거
  - **테스트 체크리스트**:
    - [ ] 마이그레이션 순서대로 적용됨
    - [ ] RLS 활성화 확인
    - [ ] owner만 이벤트 insert 가능, member는 select만 가능
    - [ ] 그룹 삭제 시 events가 cascade 삭제됨

- **Task 003: event_responses 테이블 마이그레이션**
  - **설명 및 영향 범위**: `event_responses` 테이블 생성 및 RLS. upsert 기반 참석 응답 저장, `(event_id, user_id)` unique.
  - **예상 난이도**: 중간
  - **관련 파일**: `supabase/migrations/xxxxx_create_event_responses.sql`
  - 구현 사항:
    - [ ] `event_responses` 테이블 (id, event_id → events.id on delete cascade, user_id → profiles.id on delete cascade, status text check('attending'|'not_attending') not null, responded_at) + `(event_id, user_id)` unique 제약
    - [ ] `event_responses` RLS: select=같은 그룹 멤버, insert/update=본인 행만 (`user_id = auth.uid()`)
    - [ ] `responded_at` 자동 갱신 트리거
  - **테스트 체크리스트**:
    - [ ] 3개 마이그레이션 순차 적용 시 에러 없음
    - [ ] RLS 활성화 확인
    - [ ] 본인 응답만 insert/update 가능
    - [ ] 이벤트 삭제 시 응답 cascade 삭제됨
    - [ ] upsert로 응답 변경(참석↔불참) 정상 동작
  - **DB 스키마 확정 후 후속 작업**:
    - [ ] `npx supabase gen types typescript`로 `lib/supabase/database.types.ts` 재생성
    - [ ] Phase 1(Task 004)에서 정의한 타입 골격을 생성된 실제 타입으로 정합화
    - [ ] `npm run typecheck` 통과

### Phase 4: 핵심 기능 구현

Phase 3의 DB 스키마 위에서 Phase 2에서 완성한 UI의 더미 데이터를 실제 Supabase 조회와 Server Action으로 교체한다. 기존 컴포넌트 패턴(`"use client"` + `createClient()` + `router.refresh()`)과 Phase 1의 `lib/queries/*` 헬퍼를 채워 넣는다.

- **Task 004-IMPL: 데이터 조회 헬퍼 구현** - 우선순위
  - **설명 및 영향 범위**: Phase 1(Task 004)에서 정의한 조회 함수 시그니처의 실제 Supabase 쿼리 본문 구현. 이후 모든 서버 컴포넌트가 이 헬퍼로 데이터를 가져옴.
  - **예상 난이도**: 중간
  - **관련 파일**: `lib/queries/groups.ts`, `lib/queries/events.ts`
  - 구현 사항:
    - [ ] 내가 속한 그룹 목록 조회 구현 (`group_members` join `groups`, 멤버 수/내 역할 포함)
    - [ ] 그룹 상세(정보/멤버/이벤트) 조회 구현
    - [ ] 이벤트 목록/상세 조회 구현
    - [ ] 응답 현황 집계 조회 구현 (참석/불참/미응답)
  - **테스트 체크리스트**:
    - [ ] 각 헬퍼가 실제 계정 데이터로 정확한 결과 반환
    - [ ] `npm run typecheck` 통과

- **Task 006: 그룹 목록 데이터 연동 및 그룹 생성 (F001, F002)**
  - **설명 및 영향 범위**: 그룹 목록 페이지를 서버 컴포넌트 실제 조회로 교체하고, 그룹 생성 다이얼로그에 생성 로직 연결. 생성은 클라이언트 폼.
  - **예상 난이도**: 중간
  - **관련 파일**: `app/protected/groups/page.tsx`, `components/groups/group-list.tsx`, `components/groups/create-group-dialog.tsx`
  - 구현 사항:
    - [ ] 서버 컴포넌트에서 내가 속한 그룹 목록 실제 조회로 교체 (멤버 수, 내 역할 포함)
    - [ ] `CreateGroupDialog` 제출 시 그룹 생성 (F001), 성공 시 `router.refresh()`
    - [ ] 생성자 owner 자동 등록(트리거) 결과 반영 확인
    - [ ] 그룹 카드 클릭 시 상세 페이지 이동 연결
  - **테스트 체크리스트**:
    - [ ] 그룹 생성 즉시 목록에 표시됨
    - [ ] 생성자가 owner role로 group_members에 등록됨
    - [ ] 그룹 카드 클릭 시 상세 페이지로 이동

- **Task 007: 그룹 상세 데이터 연동 및 멤버 제거 (F003, F005, F006)**
  - **설명 및 영향 범위**: 그룹 상세 헤더/멤버 목록을 실제 조회로 교체하고 멤버 제거 Server Action 구현. owner만 제거 가능, 본인 제외.
  - **예상 난이도**: 중간
  - **관련 파일**: `app/protected/groups/[groupId]/page.tsx`, `components/groups/group-header.tsx`, `components/groups/member-list.tsx`
  - 구현 사항:
    - [ ] 서버 컴포넌트에서 그룹 정보/멤버/이벤트 병렬 조회 + 현재 사용자 role 확인
    - [ ] `GroupHeader`/`MemberList` 실제 데이터 바인딩 (F003, F005)
    - [ ] 멤버 제거 Server Action (owner 본인 제거 불가, F006), 성공 시 `router.refresh()`
    - [ ] 비멤버 URL 직접 접근 시 데이터 부재 → `notFound()`/리다이렉트
  - **테스트 체크리스트**:
    - [ ] member는 제거 가능, owner 본인은 제거 버튼 미노출
    - [ ] member 계정으로 접근 시 제거 버튼 숨겨짐
    - [ ] 비멤버 URL 직접 접근 시 데이터 미조회 → notFound/리다이렉트

- **Task 008: 멤버 초대 기능 구현 (F004)**
  - **설명 및 영향 범위**: 이메일로 기존 가입 사용자를 그룹에 추가. 미가입 이메일은 명확한 에러, 중복 초대 방지.
  - **예상 난이도**: 높음 (가입자 존재 확인 + 중복 초대 방지 로직)
  - **관련 파일**: `components/groups/invite-member-dialog.tsx`, `lib/queries/groups.ts`
  - 구현 사항:
    - [ ] 이메일로 `profiles` 조회 → 가입자 존재 확인
    - [ ] 미가입 이메일 초대 시 사용자 친화적 에러 메시지 (빨간색 강조)
    - [ ] `(group_id, user_id)` unique 위반 시 중복 초대 안내
    - [ ] 초대 성공 시 `router.refresh()`로 멤버 목록 갱신
    - [ ] owner만 초대 실행 가능하도록 권한 확인
  - **테스트 체크리스트**:
    - [ ] 가입된 이메일 초대 성공
    - [ ] 미가입 이메일 초대 시 명확한 에러 표시
    - [ ] 이미 멤버인 이메일 중복 초대 방지
    - [ ] member 계정에서는 초대 실행 차단

- **Task 009: 이벤트 목록 연동 및 생성 (F007, F008)**
  - **설명 및 영향 범위**: 그룹 상세 내 이벤트 목록을 실제 조회로 교체하고 이벤트 생성 Server Action 구현 (owner만).
  - **예상 난이도**: 중간
  - **관련 파일**: `components/groups/event-list.tsx`, `components/groups/create-event-dialog.tsx`
  - 구현 사항:
    - [ ] `EventList` 실제 `event_at` 날짜순 데이터 바인딩 (F008), 클릭 시 상세 이동
    - [ ] 이벤트 생성 Server Action (created_by 자동 설정, F007)
    - [ ] owner만 생성 실행 가능하도록 권한 확인
    - [ ] 생성 성공 시 `router.refresh()`
  - **테스트 체크리스트**:
    - [ ] owner만 생성 가능, member는 차단됨
    - [ ] 생성한 이벤트가 날짜순 정렬로 목록에 표시됨
    - [ ] 일시 입력 검증 (필수값)

- **Task 010: 이벤트 상세 연동 및 삭제 (F009, F012)**
  - **설명 및 영향 범위**: 이벤트 상세를 실제 조회로 교체하고 owner 삭제 Server Action 구현. 응답 데이터 cascade 삭제.
  - **예상 난이도**: 중간
  - **관련 파일**: `app/protected/groups/[groupId]/events/[eventId]/page.tsx`, `components/groups/event-detail.tsx`
  - 구현 사항:
    - [ ] 서버 컴포넌트에서 이벤트 정보 + 내 응답 + 전체 응답 실제 조회
    - [ ] `EventDetail` 실제 데이터 바인딩 (F009)
    - [ ] 이벤트 삭제 Server Action (owner만, F012), 성공 시 그룹 상세로 리다이렉트
    - [ ] 비멤버 접근 시 notFound/리다이렉트
  - **테스트 체크리스트**:
    - [ ] owner만 삭제 실행 가능
    - [ ] 삭제 시 관련 event_responses가 cascade로 함께 삭제됨
    - [ ] 삭제 후 그룹 상세로 리다이렉트

- **Task 011: 참석 응답 등록/수정 (F010)**
  - **설명 및 영향 범위**: 참석/불참 버튼으로 upsert 응답. 이미 응답한 경우 값 변경. 본인 행만(RLS).
  - **예상 난이도**: 중간
  - **관련 파일**: `components/groups/attendance-buttons.tsx`
  - 구현 사항:
    - [ ] `AttendanceButtons` 실제 내 응답 상태 조회로 하이라이트 반영
    - [ ] `(event_id, user_id)` upsert로 응답 등록/수정 (본인 행만, RLS)
    - [ ] 응답 후 `router.refresh()`로 현황 갱신
  - **테스트 체크리스트**:
    - [ ] 최초 응답 등록 정상 반영
    - [ ] 응답 변경(참석↔불참) 정상 반영
    - [ ] 다른 사용자 행 수정 시도 시 RLS 차단

- **Task 012: 참석 인원 현황 요약 구현 (F011)**
  - **설명 및 영향 범위**: 참석/불참/미응답 인원 수와 명단을 실제 집계로 계산. 미응답 = 전체 멤버 - 응답자.
  - **예상 난이도**: 중간
  - **관련 파일**: `components/groups/attendance-summary.tsx`, `lib/queries/events.ts`
  - 구현 사항:
    - [ ] `AttendanceSummary` 실제 집계 데이터 바인딩 (참석/불참/미응답 인원 수)
    - [ ] 각 상태별 응답자 명단 실제 데이터 바인딩
    - [ ] 미응답 = 전체 그룹 멤버 - (참석 + 불참) 계산 구현
  - **테스트 체크리스트**:
    - [ ] 참석/불참/미응답 합계가 그룹 전체 멤버 수와 일치
    - [ ] 응답 변경 시 현황 카운트 즉시 반영 (refresh 후)
    - [ ] 명단이 정확한 상태별로 분류됨

- **Task 006-1: 핵심 기능 통합 테스트 (owner/member 교차)**
  - **설명 및 영향 범위**: Phase 4 완료 시점에 전체 사용자 플로우(그룹 생성 → 초대 → 이벤트 생성 → 응답 → 현황)를 두 개 이상 계정으로 연결 검증. 기능 간 데이터 흐름과 권한 분기를 통합적으로 확인.
  - **예상 난이도**: 중간
  - **관련 파일**: 전체 (Task 006~012)
  - 구현 사항:
    - [ ] owner 계정: 그룹 생성 → 멤버 초대 → 이벤트 생성 전체 플로우 검증
    - [ ] member 계정: 초대 수락 → 이벤트 조회 → 참석 응답 플로우 검증
    - [ ] `router.refresh()` 기반 데이터 갱신이 각 화면에서 반영되는지 확인
    - [ ] 에러 핸들링/엣지 케이스: 미가입 초대, 중복 초대, 필수값 누락, 권한 없는 접근
  - **테스트 체크리스트**:
    - [ ] owner/member 교차 플로우가 끊김 없이 연결됨
    - [ ] 각 에러/엣지 케이스에서 사용자 친화적 처리 확인
    - [ ] 권한 없는 기능 접근이 UI/서버 양쪽에서 차단됨

### Phase 5: 고급 기능 및 최적화

전체 기능을 RLS·시나리오 관점에서 검증하고 코드 품질 게이트를 통과한 뒤 배포한다.

- **Task 013: 마이그레이션 및 RLS 통합 검증**
  - **설명 및 영향 범위**: PRD 6.1 기준 마이그레이션·RLS 검증. 권한 경계 수동 테스트.
  - **예상 난이도**: 중간
  - **관련 파일**: `supabase/migrations/*`
  - 구현 사항:
    - [ ] 3개 마이그레이션 순차 적용 재확인 (clean DB에서)
    - [ ] 4개 테이블 RLS 활성화 `get_advisors`로 확인
    - [ ] 비멤버 계정으로 RLS 우회 여부 수동 테스트
  - **테스트 체크리스트**:
    - [ ] `get_advisors` security 경고 0건 (또는 문서화된 예외만)
    - [ ] 비멤버 계정이 다른 그룹/이벤트/응답에 접근 불가

- **Task 014: 기능별 수동 시나리오 통합 테스트**
  - **설명 및 영향 범위**: PRD 6.2 시나리오 테이블 전체를 두 개 이상 계정(owner/member)으로 검증.
  - **예상 난이도**: 중간
  - **관련 파일**: 전체
  - 구현 사항:
    - [ ] 그룹 생성(F001) → 목록 표시 + owner 등록 확인
    - [ ] 멤버 초대(F004) 가입/미가입/중복 케이스
    - [ ] 멤버 제거(F006) owner 본인 제외 확인
    - [ ] 이벤트 생성(F007) owner/member 권한 분기
    - [ ] 참석 응답(F010) 등록·변경
    - [ ] 인원 현황(F011) 합계 정합성
    - [ ] 이벤트 삭제(F012) cascade 확인
    - [ ] 권한 경계: member의 owner 기능 접근 차단
  - **테스트 체크리스트**:
    - [ ] 8개 시나리오 전부 통과
    - [ ] owner/member 계정 각각으로 교차 검증 완료

- **Task 015: 코드 품질 검증 및 배포**
  - **설명 및 영향 범위**: PRD 6.3 기준 lint/typecheck/build 통과 후 Vercel 배포.
  - **예상 난이도**: 낮음
  - **관련 파일**: 전체, `lib/supabase/database.types.ts`
  - 구현 사항:
    - [ ] `database.types.ts` 최종 재생성 확인
    - [ ] `npm run lint` 통과
    - [ ] `npm run typecheck` 통과
    - [ ] `npm run build` 통과
    - [ ] Vercel 배포 및 환경 변수 확인
  - **테스트 체크리스트**:
    - [ ] 3개 품질 게이트(lint/typecheck/build) 모두 통과
    - [ ] 프로덕션 환경에서 그룹 생성 → 이벤트 → 응답 플로우 동작 확인

---

## 진행 상황 요약

| Phase                                    | 작업 범위                                               | 상태 |
| ---------------------------------------- | ------------------------------------------------------- | ---- |
| Phase 1: 애플리케이션 골격 구축          | 타입 시그니처·라우팅 골격·shadcn 설치 (Task 004, 005)   | 대기 |
| Phase 2: UI/UX 완성 (더미 데이터)        | 전체 페이지·컴포넌트 정적 마크업 (Task 006-UI~011-UI)   | 대기 |
| Phase 3: 데이터베이스 스키마 및 RLS 구현 | 마이그레이션·RLS·헬퍼 함수 (Task 001~003)               | 대기 |
| Phase 4: 핵심 기능 구현                  | 조회/Server Action 연동 (Task 004-IMPL, 006~012, 006-1) | 대기 |
| Phase 5: 고급 기능 및 최적화             | RLS 검증·통합 테스트·배포 (Task 013~015)                | 대기 |

> 상태 표기: `대기` → `진행 중` → `✅ 완료`. 각 Task 완료 시 체크박스를 채우고 Phase 상태를 갱신한다.
>
> **Task ID 규칙**: Task 번호는 원본 기능 매핑을 유지한다. DB 스키마 Task(001~003)는 후행 배치되어 Phase 3에 위치하고, Phase 2의 UI 전용 작업은 원본 Task 번호에 `-UI` 접미사(예: `Task 006-UI`), Phase 4의 기능 구현은 원본 번호(예: `Task 006`)를 유지한다. `Task 004`는 골격(Phase 1, 시그니처/타입 정의)과 구현(`Task 004-IMPL`, Phase 4)으로 분리되며, `Task 006-1`은 Phase 4 통합 테스트다.
