# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

Next.js 15 + React 19 기반의 Supabase 인증 스타터 킷입니다. Next.js의 App Router를 사용하며 클라이언트/서버 모두에서 Supabase와 상호작용할 수 있도록 설계되었습니다.

## 주요 기술 스택

- **프레임워크**: Next.js 15 (App Router), React 19
- **데이터베이스/인증**: Supabase (PostgreSQL + Auth)
- **스타일링**: Tailwind CSS 3.4, shadcn/ui
- **타입스크립트**: 5.0+, 엄격한 모드 활성화
- **테마**: next-themes (라이트/다크 모드)
- **아이콘**: lucide-react

## 프로젝트 구조

```
app/                          # Next.js App Router
├── auth/                     # 인증 페이지 (login, sign-up, forgot-password 등)
│   └── confirm/             # 이메일 확인 콜백 (route.ts)
├── protected/               # 인증 필수 페이지 (layout.tsx로 보호)
├── layout.tsx               # 루트 레이아웃 (ThemeProvider 포함)
└── page.tsx                 # 메인 홈페이지

components/                   # React 컴포넌트
├── ui/                      # shadcn/ui 컴포넌트 (button, input, card 등)
├── tutorial/                # 튜토리얼/가이드 컴포넌트
├── auth-button.tsx          # 로그인/로그아웃 버튼
├── login-form.tsx           # 로그인 폼
├── sign-up-form.tsx         # 회원가입 폼
├── forgot-password-form.tsx # 비밀번호 재설정 폼
└── theme-switcher.tsx       # 테마 전환 토글

lib/                         # 유틸리티 및 설정
├── supabase/
│   ├── client.ts            # 클라이언트 측 Supabase 인스턴스
│   ├── server.ts            # 서버 측 Supabase 인스턴스 (쿠키 기반)
│   ├── proxy.ts             # 프록시 설정
│   └── database.types.ts    # 생성된 Supabase 타입 정의
└── utils.ts                 # 유틸리티 함수 (cn() 등)

supabase/                    # Supabase 로컬 개발 설정
└── migrations/              # SQL 마이그레이션 파일
    ├── 20260705103115_create_profiles_table.sql
    ├── 20260705103149_fix_security_warnings.sql
    └── (추가 마이그레이션 파일들)

app/globals.css             # Tailwind CSS 전역 스타일
components.json             # shadcn/ui 설정
tailwind.config.ts          # Tailwind 설정
tsconfig.json               # TypeScript 설정 (@/* 경로 별칭)
```

## 주요 개념

### Supabase 인증 흐름

- **Server-Side Auth**: `lib/supabase/server.ts` - 서버 컴포넌트에서 사용
  - 쿠키 기반 세션 관리 (`@supabase/ssr`)
  - 각 함수에서 새로운 클라이언트 생성 (Fluid Compute 대비)
- **Client-Side Auth**: `lib/supabase/client.ts` - 클라이언트 컴포넌트에서 사용
  - 브라우저 메모리에 세션 유지
- **RLS (Row Level Security)**: `profiles` 테이블에서 사용자 자신의 데이터만 접근 가능

### 데이터베이스 구조

- **profiles 테이블**: `auth.users`와 연결된 사용자 프로필
  - `id` (UUID, PK, 외래키)
  - `email` (text, NOT NULL)
  - `display_name`, `avatar_url` (nullable)
  - `created_at`, `updated_at` (타임스탐프)
- **자동 트리거**:
  - 새 사용자 생성 시 프로필 자동 생성
  - 프로필 업데이트 시 `updated_at` 자동 갱신

### 라우팅

- `auth/login`, `auth/sign-up` - 인증 페이지 (공개)
- `protected/*` - 인증 필수 페이지 (middleware로 보호)
- `auth/confirm` - 이메일 확인 콜백 (Route Handler)

## 자주 쓰는 명령어

```bash
# 개발 서버 시작
npm run dev

# 프로덕션 빌드
npm run build

# 프로덕션 서버 시작
npm start

# ESLint 실행
npm run lint
```

## Supabase 로컬 개발

```bash
# Supabase 로컬 스택 시작 (별도 설정 필요)
supabase start

# 마이그레이션 적용
supabase migration up

# 원격 프로젝트로 마이그레이션 배포
supabase migration push
```

## TypeScript 경로 별칭

`@/*` = 프로젝트 루트 디렉토리

- `@/components` - components 디렉토리
- `@/lib` - lib 디렉토리
- `@/app` - app 디렉토리

## 환경 변수

`.env.local` (커밋하지 않음):

```env
NEXT_PUBLIC_SUPABASE_URL=<your-project-url>
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=<your-publishable-key>
```

생성된 타입 업데이트:

```bash
npx supabase gen types typescript --project-id <project-id> > lib/supabase/database.types.ts
```

## 코드 작성 가이드

- **컴포넌트 스타일**: shadcn/ui 컴포넌트 사용, Tailwind 클래스 명명
- **서버/클라이언트 구분**: `'use client'` 지시문으로 클라이언트 컴포넌트 명시
- **Supabase 클라이언트**: 서버는 `server.ts`, 클라이언트는 `client.ts` 사용
- **에러 처리**: 폼 제출 시 사용자 친화적인 에러 메시지 표시
- **타입 안전성**: `database.types.ts`의 생성된 타입 활용

## 배포

Vercel 배포 시:

1. GitHub에 푸시
2. Vercel 프로젝트 생성 및 연결
3. 환경 변수 설정 (Supabase 통합으로 자동 가능)
4. 자동 배포

## 참고 자료

- [Supabase Auth Helpers](https://supabase.com/docs/guides/auth/auth-helpers/nextjs-ssr)
- [shadcn/ui 설치 및 사용](https://ui.shadcn.com/docs/installation/next)
- [Next.js 15 App Router](https://nextjs.org/docs/app)
- [Tailwind CSS](https://tailwindcss.com/docs)
