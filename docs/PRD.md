# 모임 이벤트 관리 MVP - PRD

> 작성일: 2026-07-05
> 상태: Draft (개발 착수용)
> 대상: 1인 개발 / 소규모 프로젝트 (기업용 형식 배제, 개발자 친화적 문서)

---

## 1. 프로덕트 개요

### 1.1 비전

정기 모임(스터디, 동호회, 소모임 등)을 운영하는 주최자가 **"이번에 몇 명 오나요?"**라는 질문에
카톡방을 뒤지지 않고 한 화면에서 바로 답할 수 있게 한다.

### 1.2 목표 (MVP 기준)

- 주최자가 그룹을 만들고 멤버를 초대한다.
- 주최자가 그룹 안에 이벤트(모임 일정)를 만든다.
- 멤버는 각 이벤트에 참석/불참으로 응답한다.
- 주최자는 이벤트별 참석 인원 현황을 한눈에 확인한다.

### 1.3 MVP 범위가 아닌 것 (명시적 제외)

- 실시간 동기화 (Supabase Realtime) → `router.refresh()`로 대체
- 알림/이메일 리마인더
- 그룹/이벤트 상세 권한 세분화 (역할은 "주최자 vs 멤버" 2단계만)
- 댓글, 채팅 등 커뮤니케이션 기능
- 결제/정산 기능
- 반복 이벤트(recurring event)
- 이미지 업로드 (그룹/이벤트 커버 등)

이 목록은 "나중에 필요하면 추가"할 후보이지, 지금 설계에서 자리를 비워두지 않는다.

---

## 2. 사용자 스토리 / 주요 기능

기존 스타터킷은 `profiles` 테이블(1:1 사용자 프로필)만 있는 상태다. 이번 PRD는 그 위에
그룹 단위의 다인원 협업 흐름을 얹는다.

### 2.1 사용자 스토리

| #    | As a        | I want to                                       | So that                                    |
| ---- | ----------- | ----------------------------------------------- | ------------------------------------------ |
| US-1 | 주최자      | 그룹을 생성한다                                 | 모임 단위로 멤버와 이벤트를 관리할 수 있다 |
| US-2 | 주최자      | 멤버를 이메일로 초대한다                        | 기존 가입자를 그룹에 추가할 수 있다        |
| US-3 | 주최자      | 그룹 안에 이벤트(일시/장소)를 만든다            | 모임 일정을 공지할 수 있다                 |
| US-4 | 멤버        | 이벤트에 참석/불참으로 응답한다                 | 주최자가 인원을 파악하게 돕는다            |
| US-5 | 멤버        | 자신의 응답을 나중에 변경한다                   | 일정이 바뀌면 응답을 수정할 수 있다        |
| US-6 | 주최자      | 이벤트별 참석/불참/미응답 인원 수와 명단을 본다 | 준비물, 좌석 등을 계획할 수 있다           |
| US-7 | 모든 사용자 | 자신이 속한 그룹 목록을 본다                    | 여러 모임을 오가며 관리/참여할 수 있다     |

### 2.2 핵심 기능 목록 (기능 ID 부여)

| ID   | 기능명              | 설명                                                           | 페이지             |
| ---- | ------------------- | -------------------------------------------------------------- | ------------------ |
| F001 | 그룹 생성           | 그룹명 입력 후 생성, 생성자는 자동으로 주최자(owner) 권한 부여 | 그룹 목록 페이지   |
| F002 | 그룹 목록 조회      | 내가 속한(주최자+멤버) 그룹을 카드 형태로 표시                 | 그룹 목록 페이지   |
| F003 | 그룹 상세 조회      | 그룹명, 멤버 수, 이벤트 목록 표시                              | 그룹 상세 페이지   |
| F004 | 멤버 초대           | 이메일로 기존 가입 사용자를 그룹에 추가 (미가입자는 에러 안내) | 그룹 상세 페이지   |
| F005 | 멤버 목록 조회      | 그룹 내 멤버 이름/이메일/역할(주최자·멤버) 표시                | 그룹 상세 페이지   |
| F006 | 멤버 제거           | 주최자가 멤버를 그룹에서 제외 (본인 제외 불가)                 | 그룹 상세 페이지   |
| F007 | 이벤트 생성         | 제목, 일시, 장소(선택) 입력 후 이벤트 생성                     | 그룹 상세 페이지   |
| F008 | 이벤트 목록 조회    | 그룹 내 이벤트를 날짜순으로 표시                               | 그룹 상세 페이지   |
| F009 | 이벤트 상세 조회    | 이벤트 정보 + 내 응답 상태 + 전체 응답 현황 표시               | 이벤트 상세 페이지 |
| F010 | 참석 응답 등록/수정 | 참석/불참 버튼으로 응답 등록, 이미 응답한 경우 값 변경         | 이벤트 상세 페이지 |
| F011 | 참석 인원 현황      | 참석/불참/미응답 인원 수 요약 + 응답자 명단 표시               | 이벤트 상세 페이지 |
| F012 | 이벤트 삭제         | 주최자가 이벤트를 삭제 (응답 데이터 함께 삭제)                 | 이벤트 상세 페이지 |

### 2.3 최소 인증 기능 (기존 구현 재사용)

| ID   | 기능명                   | 설명                                                                       | 페이지                         |
| ---- | ------------------------ | -------------------------------------------------------------------------- | ------------------------------ |
| F020 | 회원가입/로그인/로그아웃 | 기존 Supabase Auth 스타터킷 기능 그대로 사용 (이메일+비밀번호, 구글 OAuth) | 로그인 페이지, 회원가입 페이지 |

> F020은 이미 구현되어 있으므로 이번 PRD의 개발 범위에는 포함하지 않는다. 단, 멤버 초대(F004)가
> "가입된 사용자"를 전제로 하므로 의존 관계를 명시해 둔다.

### 2.4 역할 모델 (단순화)

- **owner (주최자)**: 그룹을 만든 사람. 멤버 초대/제거, 이벤트 생성/삭제 가능.
- **member (멤버)**: 초대받은 사람. 이벤트 조회, 참석 응답만 가능.
- 그룹당 owner는 1명으로 고정 (MVP에서는 owner 위임/공동 주최 기능 없음).

---

## 3. 데이터 모델

기존 `profiles` 테이블(사용자당 1행, `auth.users`와 1:1)에 이어 4개 테이블을 추가한다.

### 3.1 ERD 개요

```
auth.users (기존)
  └─ profiles (기존, 1:1)
  └─ groups (owner_id → profiles.id, 1:N)
       └─ group_members (group_id, user_id, N:M 조인 테이블)
       └─ events (group_id → groups.id, 1:N)
            └─ event_responses (event_id, user_id, N:M 조인 테이블)
```

### 3.2 groups

| 필드       | 설명        | 타입/관계                            |
| ---------- | ----------- | ------------------------------------ |
| id         | 고유 식별자 | UUID (PK, default gen_random_uuid()) |
| name       | 그룹명      | text, not null                       |
| owner_id   | 그룹 생성자 | UUID → profiles.id                   |
| created_at | 생성일시    | timestamptz, default now()           |
| updated_at | 수정일시    | timestamptz, default now()           |

### 3.3 group_members

| 필드      | 설명        | 타입/관계                                           |
| --------- | ----------- | --------------------------------------------------- |
| id        | 고유 식별자 | UUID (PK)                                           |
| group_id  | 소속 그룹   | UUID → groups.id (on delete cascade)                |
| user_id   | 멤버 사용자 | UUID → profiles.id (on delete cascade)              |
| role      | 역할        | text, check ('owner' \| 'member'), default 'member' |
| joined_at | 가입일시    | timestamptz, default now()                          |

- `(group_id, user_id)` unique 제약 → 중복 초대 방지.
- 그룹 생성 시 owner를 이 테이블에도 role='owner'로 함께 insert (트리거 또는 애플리케이션 로직).

### 3.4 events

| 필드       | 설명        | 타입/관계                            |
| ---------- | ----------- | ------------------------------------ |
| id         | 고유 식별자 | UUID (PK)                            |
| group_id   | 소속 그룹   | UUID → groups.id (on delete cascade) |
| title      | 이벤트 제목 | text, not null                       |
| event_at   | 모임 일시   | timestamptz, not null                |
| location   | 장소        | text, nullable                       |
| created_by | 생성자      | UUID → profiles.id                   |
| created_at | 생성일시    | timestamptz, default now()           |
| updated_at | 수정일시    | timestamptz, default now()           |

### 3.5 event_responses

| 필드         | 설명           | 타입/관계                                              |
| ------------ | -------------- | ------------------------------------------------------ |
| id           | 고유 식별자    | UUID (PK)                                              |
| event_id     | 대상 이벤트    | UUID → events.id (on delete cascade)                   |
| user_id      | 응답자         | UUID → profiles.id (on delete cascade)                 |
| status       | 응답 상태      | text, check ('attending' \| 'not_attending'), not null |
| responded_at | 응답(갱신)일시 | timestamptz, default now()                             |

- `(event_id, user_id)` unique 제약 → upsert로 응답 등록/수정 처리.
- "미응답"은 별도 행이 없는 상태로 표현 (row 부재 = 미응답).

### 3.6 RLS 정책 방향 (기존 profiles 패턴 확장)

- `groups`: select는 그룹 멤버만, insert는 인증된 사용자 본인이 owner_id로만, update/delete는 owner만.
- `group_members`: select는 같은 그룹 멤버만, insert/delete는 해당 그룹 owner만 (본인 탈퇴는 예외적으로 허용 검토).
- `events`: select/insert/update/delete 모두 "해당 group_id의 멤버 여부"를 `group_members` 서브쿼리로 확인. 생성/삭제는 owner만.
- `event_responses`: select는 같은 그룹 멤버만 (참석 현황 조회), insert/update는 본인 행만 (`user_id = auth.uid()`).
- 순환 참조로 인한 RLS 무한 재귀를 피하기 위해, 그룹 멤버 여부 확인은 `security definer` 함수(`public.is_group_member(group_id, user_id)`)로 감싸서 재사용한다 (기존 마이그레이션의 `handle_new_user`처럼 `security definer` + `search_path=''` 패턴 재사용).

### 3.7 마이그레이션 파일 구성 (3개)

1. `xxxxx_create_groups_and_members.sql` — `groups`, `group_members` 테이블 + RLS + 헬퍼 함수 + 그룹 생성 트리거(owner 자동 멤버 등록)
2. `xxxxx_create_events.sql` — `events` 테이블 + RLS
3. `xxxxx_create_event_responses.sql` — `event_responses` 테이블 + RLS + `updated_at`/`responded_at` 트리거

---

## 4. 라우팅 구조

기존 `/protected` 세그먼트 하위에 `/groups`를 추가한다. URL 파라미터는 그룹/이벤트의 `id`(UUID)를 사용한다.

```
app/protected/
├── layout.tsx                          # 기존 (전역 인증 가드, 변경 없음)
├── page.tsx                            # 기존 (protected 홈)
└── groups/
    ├── page.tsx                        # 그룹 목록 페이지 (F001, F002)
    └── [groupId]/
        ├── page.tsx                    # 그룹 상세 페이지 (F003~F008)
        └── events/
            └── [eventId]/
                └── page.tsx            # 이벤트 상세 페이지 (F009~F012)
```

| 경로                                           | 페이지      | 인증               | 설명                               |
| ---------------------------------------------- | ----------- | ------------------ | ---------------------------------- |
| `/protected/groups`                            | 그룹 목록   | 필수               | 내가 속한 그룹 목록 + 그룹 생성 폼 |
| `/protected/groups/[groupId]`                  | 그룹 상세   | 필수 + 그룹 멤버만 | 멤버 관리 + 이벤트 목록/생성       |
| `/protected/groups/[groupId]/events/[eventId]` | 이벤트 상세 | 필수 + 그룹 멤버만 | 참석 응답 + 인원 현황              |

- 그룹 멤버가 아닌 사용자가 URL을 직접 입력해 접근하면 RLS에 의해 데이터가 조회되지 않으므로,
  서버 컴포넌트에서 데이터 부재를 확인해 `notFound()` 또는 그룹 목록으로 리다이렉트한다.
- 그룹/이벤트 생성·수정·삭제는 별도 API Route 없이, 서버 컴포넌트에서 호출하는 **Server Action**으로 처리한다 (기존 스타터킷이 Route Handler를 `auth/confirm`에만 한정 사용하는 패턴과 일치).

---

## 5. 컴포넌트 명세

기존 컴포넌트 패턴(=`"use client"` + `useState` 수동 폼 + `lib/supabase/client.ts`, shadcn/ui new-york 스타일)을 그대로 확장한다.

### 5.1 그룹 목록 페이지 (`app/protected/groups/page.tsx`)

- 서버 컴포넌트: `lib/supabase/server.ts`로 내가 속한 그룹 목록 조회 (`group_members` join `groups`).
- 하위에 클라이언트 컴포넌트 배치:

| 컴포넌트            | 파일                                        | 역할                                                                                            |
| ------------------- | ------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `GroupList`         | `components/groups/group-list.tsx`          | 그룹 카드 목록 렌더링 (그룹명, 멤버 수, 역할 뱃지)                                              |
| `CreateGroupDialog` | `components/groups/create-group-dialog.tsx` | shadcn `Dialog` + `Input` + `Button`으로 그룹명 입력 후 생성 (F001), 성공 시 `router.refresh()` |

### 5.2 그룹 상세 페이지 (`app/protected/groups/[groupId]/page.tsx`)

- 서버 컴포넌트: 그룹 정보, 멤버 목록, 이벤트 목록을 병렬 조회. 현재 사용자의 role 확인 후 owner 전용 UI 노출 여부 결정.

| 컴포넌트             | 파일                                         | 역할                                                                 |
| -------------------- | -------------------------------------------- | -------------------------------------------------------------------- |
| `GroupHeader`        | `components/groups/group-header.tsx`         | 그룹명, 멤버 수 표시 (F003)                                          |
| `MemberList`         | `components/groups/member-list.tsx`          | 멤버 이름/이메일/역할 표시, owner인 경우 제거 버튼 노출 (F005, F006) |
| `InviteMemberDialog` | `components/groups/invite-member-dialog.tsx` | 이메일 입력 → 멤버 초대, 미가입 이메일 에러 처리 (F004)              |
| `EventList`          | `components/groups/event-list.tsx`           | 이벤트를 날짜순 리스트로 표시, 클릭 시 상세 페이지 이동 (F008)       |
| `CreateEventDialog`  | `components/groups/create-event-dialog.tsx`  | 제목/일시/장소 입력 폼 (F007), owner만 노출                          |

### 5.3 이벤트 상세 페이지 (`app/protected/groups/[groupId]/events/[eventId]/page.tsx`)

- 서버 컴포넌트: 이벤트 정보, 전체 응답 목록, 내 응답 상태 조회.

| 컴포넌트            | 파일                                       | 역할                                                              |
| ------------------- | ------------------------------------------ | ----------------------------------------------------------------- |
| `EventDetail`       | `components/groups/event-detail.tsx`       | 제목/일시/장소 표시, owner인 경우 삭제 버튼 노출 (F009, F012)     |
| `AttendanceButtons` | `components/groups/attendance-buttons.tsx` | "참석" / "불참" 버튼, 클릭 시 upsert 후 `router.refresh()` (F010) |
| `AttendanceSummary` | `components/groups/attendance-summary.tsx` | 참석/불참/미응답 인원 수 카운트 + 명단 리스트 (F011)              |

### 5.4 공통/재사용 컴포넌트

| 컴포넌트      | 파일                                 | 역할                                    |
| ------------- | ------------------------------------ | --------------------------------------- |
| `RoleBadge`   | `components/groups/role-badge.tsx`   | shadcn `Badge`로 owner/member 뱃지 표시 |
| `StatusBadge` | `components/groups/status-badge.tsx` | 참석/불참/미응답 뱃지 표시              |

> shadcn/ui에서 신규로 추가 설치가 필요한 컴포넌트: `dialog`, `avatar`(선택). 기존에 이미 설치된 `button`, `card`, `input`, `label`, `checkbox`, `dropdown-menu`, `badge`는 그대로 재사용한다.

### 5.5 데이터 흐름 원칙

- 폼 제출은 기존 `SignUpForm`과 동일하게 클라이언트 컴포넌트에서 `createClient()`(브라우저) 호출 → 성공 시 `router.refresh()`로 서버 컴포넌트 데이터 재조회.
- Realtime 구독 없음. 다른 멤버의 응답 변경은 새로고침 전까지 반영되지 않음 (MVP 제약사항, 섹션 7 참고).

---

## 6. 검증 계획

기업용 QA 프로세스 대신, MVP 완성도를 확인하는 최소 체크리스트로 구성한다.

### 6.1 마이그레이션 검증

- [ ] `supabase migration up` (로컬)으로 3개 마이그레이션이 순서대로 에러 없이 적용되는가
- [ ] `groups`, `group_members`, `events`, `event_responses` 4개 테이블에 RLS가 활성화되어 있는가 (`get_advisors` 또는 Supabase Studio에서 확인)
- [ ] 다른 그룹의 멤버가 아닌 계정으로 로그인 시 해당 그룹/이벤트 데이터가 조회되지 않는가 (RLS 우회 여부 수동 테스트)

### 6.2 기능별 수동 시나리오 테스트

| 시나리오           | 확인 항목                                                                                |
| ------------------ | ---------------------------------------------------------------------------------------- |
| 그룹 생성 (F001)   | 그룹 생성 즉시 그룹 목록에 표시되고, 생성자가 owner role로 group_members에 등록되는가    |
| 멤버 초대 (F004)   | 가입된 이메일 초대 성공 / 미가입 이메일 초대 시 명확한 에러 메시지 표시 / 중복 초대 방지 |
| 멤버 제거 (F006)   | member는 제거 가능, owner 본인은 제거 버튼이 노출되지 않는가                             |
| 이벤트 생성 (F007) | owner만 생성 폼이 보이는가, member 계정으로 접근 시 폼이 숨겨지는가                      |
| 참석 응답 (F010)   | 최초 응답 등록, 응답 변경(참석↔불참) 모두 정상 반영되는가                                |
| 인원 현황 (F011)   | 참석/불참/미응답 합계가 그룹 전체 멤버 수와 일치하는가                                   |
| 이벤트 삭제 (F012) | 삭제 시 관련 event_responses가 cascade로 함께 삭제되는가                                 |
| 권한 경계          | member 계정이 다른 owner의 그룹 관리 기능(초대/삭제)에 접근 시도 시 차단되는가           |

### 6.3 코드 품질 검증 (기존 프로젝트 도구 재사용)

- [ ] `npm run lint` 통과
- [ ] `npm run typecheck` 통과 (특히 `database.types.ts` 재생성 후 타입 에러 없는지)
- [ ] `npm run build` 통과
- [ ] 신규 테이블 추가 후 `npx supabase gen types typescript --project-id <project-id> > lib/supabase/database.types.ts` 로 타입 갱신

---

## 7. 제약사항 / 향후 계획

### 7.1 알려진 제약사항 (MVP 트레이드오프)

- **실시간성 없음**: 멤버가 응답을 바꿔도 다른 사용자 화면은 `router.refresh()`(수동 새로고침 또는 페이지 재진입) 전까지 갱신되지 않는다. 다인원이 동시에 보는 화면에서는 최신 상태가 아닐 수 있음을 인지한다.
- **단일 owner 구조**: 공동 주최자, 권한 위임 불가. owner가 탈퇴/삭제되는 경우에 대한 처리는 MVP 범위 밖 (그룹 삭제 시 owner만 가능하도록 제한).
- **초대는 가입자 한정**: 이메일로 미가입자를 초대할 수 없다 (가입 유도 이메일 발송 없음). 이는 인증 시스템을 최소화하기 위한 의도적 제약.
- **이벤트 단건 관리**: 반복 일정, 시리즈 이벤트 개념 없음. 매번 개별 이벤트로 생성해야 함.

### 7.2 향후 확장 후보 (MVP 이후, 우선순위 미정)

- Supabase Realtime을 이용한 참석 현황 실시간 갱신
- 이메일 초대 링크 (미가입자 대상)
- 그룹/이벤트 커버 이미지 업로드
- 반복 이벤트 템플릿
- 참석 응답에 "미정" 상태 추가 (현재는 참석/불참 2값)
- 이벤트별 댓글/공지사항
- 모바일 푸시 알림 (일정 하루 전 리마인더)

### 7.3 의도적으로 미룬 설계 결정

- `event_responses.status`를 boolean이 아닌 text + check 제약으로 설계한 이유: 이후 "미정(maybe)" 등 상태 추가 시 컬럼 타입 변경 없이 check 제약만 수정하면 되도록.
- `group_members.role`을 enum 타입 대신 text + check로 설계한 이유: Postgres enum은 값 추가/제거 시 마이그레이션이 번거로우므로, MVP 단계에서는 text + check가 더 유연함.
