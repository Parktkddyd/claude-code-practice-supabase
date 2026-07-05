# Shrimp Task Manager - Project Rules

**This document is exclusively for AI Agent operational guidance.**

## Project Overview

- **Project Name**: Next.js + Supabase Authentication Starter
- **Technology Stack**: Next.js 15 (App Router), React 19, TypeScript 5+, Supabase, Tailwind CSS 3.4, shadcn/ui
- **Core Purpose**: Full-stack authentication starter kit with server and client components

## Project Architecture

### Directory Structure

```
app/                          # Next.js App Router
├── auth/                     # Public authentication pages
│   ├── login/
│   ├── sign-up/
│   ├── forgot-password/
│   ├── confirm/             # Email callback route
│   ├── error/               # Error page
│   ├── callback/            # OAuth callback
│   ├── sign-up-success/
│   └── update-password/
├── protected/               # Authenticated-only pages (protected via middleware)
├── layout.tsx               # Root layout with ThemeProvider
└── page.tsx                 # Home page

components/                   # React components
├── ui/                      # shadcn/ui components
├── tutorial/                # Tutorial/guide components
├── auth-button.tsx          # Login/logout button (server component)
├── login-form.tsx           # Client login form
├── sign-up-form.tsx         # Client signup form
├── forgot-password-form.tsx # Client password recovery form
├── update-password-form.tsx # Client password update form
├── google-signin-button.tsx # OAuth button
├── theme-switcher.tsx       # Theme toggle
├── hero.tsx                 # Hero section
├── env-var-warning.tsx      # Environment variable warning
├── deploy-button.tsx        # Deploy CTA
├── logout-button.tsx        # Logout button
├── next-logo.tsx            # Logo components
└── supabase-logo.tsx

lib/
├── supabase/
│   ├── client.ts           # Browser-based Supabase client (for 'use client' components)
│   ├── server.ts           # Server-based Supabase client (for server components/routes)
│   ├── proxy.ts            # Proxy configuration
│   └── database.types.ts   # Generated Supabase types
└── utils.ts                # Utility functions (cn(), hasEnvVars)
```

### Key Files and Interactions

| File                             | Purpose                              | Dependencies                       | When to Modify                      |
| -------------------------------- | ------------------------------------ | ---------------------------------- | ----------------------------------- |
| `lib/supabase/client.ts`         | Browser Supabase instance            | database.types.ts                  | When client-side auth logic changes |
| `lib/supabase/server.ts`         | Server Supabase instance             | database.types.ts, next/headers    | When server-side auth logic changes |
| `lib/supabase/database.types.ts` | Generated TypeScript types           | Auto-generated from Supabase       | When database schema changes        |
| `components/login-form.tsx`      | Login form component                 | client.ts, database.types.ts       | When login flow changes             |
| `components/sign-up-form.tsx`    | Signup form component                | client.ts, database.types.ts       | When signup flow changes            |
| `components/auth-button.tsx`     | Server component showing auth status | server.ts, next/link               | When user display changes           |
| `app/page.tsx`                   | Home page                            | Multiple UI components, hasEnvVars | When homepage layout changes        |

## Code Standards

### Naming Conventions

**Variables and Functions**

- Use `camelCase` for variables and functions
- Example: `userEmail`, `fetchUserData`, `handleSubmit`

**React Components**

- Use `PascalCase` for component names
- Example: `LoginForm`, `AuthButton`, `UserProfile`

**File Names**

- Use `kebab-case` for all file names
- Example: `login-form.tsx`, `auth-button.tsx`, `google-signin-button.tsx`

**Constants**

- Use `UPPER_SNAKE_CASE` for constants (if any)
- Example: `MAX_RETRY_COUNT`, `API_TIMEOUT`

### Code Formatting

- **Indentation**: 2 spaces (enforced by Prettier and .editorconfig)
- **Line Length**: Keep lines readable, use Prettier defaults
- **Semicolons**: Included (Prettier setting)

### Comments

- Add JSDoc comments only when **WHY** is non-obvious
- Example from code: `lib/supabase/server.ts` has a comment about Fluid compute considerations
- Do NOT explain WHAT code does (code should be self-explanatory)
- Maximum 1 line per comment
- Avoid multi-line comment blocks

## Functionality Implementation Standards

### Supabase Client Selection

**Use `server.ts`** in these scenarios:

- Server Components (default in App Router)
- API routes (`app/api/**/route.ts`)
- Server Actions
- When you need cookie-based session persistence
- When accessing protected resources server-side

**Use `client.ts`** in these scenarios:

- Components with `'use client'` directive
- Components with user interactions (forms, buttons)
- Client-side state management
- When browser-based session is sufficient

**Rule**: Each function should create a new Supabase client instance. Do NOT store client as a global variable (Fluid compute consideration).

### Component Server/Client Distinction

- **Default**: Server Components (no `'use client'` directive)
- **Client Components**: Must have explicit `'use client'` directive at top
- **Interactive Components**: Must be client components (forms, buttons, etc.)
- **Example from codebase**:
  - `auth-button.tsx`: Server component (displays auth status)
  - `login-form.tsx`: Client component (has form interactions)
  - `google-signin-button.tsx`: Client component (has click handler)

### Authentication Flow

- **Signup**: `sign-up-form.tsx` → `client.ts` → Supabase Auth
- **Login**: `login-form.tsx` → `client.ts` → Supabase Auth
- **Password Recovery**: `forgot-password-form.tsx` → `client.ts`
- **OAuth**: `google-signin-button.tsx` → `client.ts` → Supabase OAuth
- **Session Check**: Server components use `server.ts` to verify session

### Type Safety

- Always import types from `lib/supabase/database.types.ts`
- Example: `type Profile = Database['public']['Tables']['profiles']['Row']`
- Never use `any` type
- Leverage generated Supabase types for database queries

## Framework/Plugin/Third-party Library Usage Standards

### Next.js App Router

- Folder structure = route structure
- `layout.tsx` in each folder creates nested layouts
- `page.tsx` renders the actual page component
- `route.ts` creates API endpoints

### React 19

- Server Components by default
- Use `'use client'` to mark client components explicitly
- Use React hooks (`useState`, `useEffect`, `useCallback`) in client components

### Supabase (@supabase/ssr)

- Use `createServerClient` for server-side operations
- Use `createBrowserClient` for client-side operations
- Always pass `Database` generic type for type safety
- Example: `createBrowserClient<Database>(...)`

### Tailwind CSS + shadcn/ui

- Use shadcn/ui components as base UI elements
- Apply Tailwind classes for customization
- Use `cn()` utility from `lib/utils.ts` to merge class names
- Support dark mode via `next-themes`

### Environment Variables

- Public variables: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
- Never expose private keys on client-side
- Check `hasEnvVars` boolean from `lib/utils.ts` before rendering auth components

## Workflow Standards

### Development Commands

```bash
npm run dev         # Start development server
npm run build       # Production build
npm start           # Run production server
npm run lint        # Run ESLint
npm run typecheck   # Run TypeScript check
npm run format      # Format with Prettier
npm run format:check # Check formatting
```

### Git Hooks (Husky + lint-staged)

- Pre-commit: Auto-runs ESLint fix and Prettier formatting
- Prevents commits with lint errors
- Always run `npm run typecheck` before pushing

### Supabase Migrations

```bash
supabase migration new migration_name    # Create migration
supabase migration up                    # Apply locally
supabase migration push                  # Deploy to remote
npx supabase gen types typescript --project-id <id> > lib/supabase/database.types.ts  # Update types
```

## AI Decision-making Standards

### When to use `server.ts` vs `client.ts`

**Decision Tree**:

1. Is this a Server Component or API route? → Use `server.ts`
2. Does it need to interact with user input/forms? → Use `client.ts`
3. Does it need cookie-based session persistence? → Use `server.ts`
4. Is it client-only logic? → Use `client.ts`

### When to create new components vs reuse existing

1. Check if shadcn/ui has the component → Use shadcn/ui
2. Check if similar component exists in `components/` → Reuse it
3. If truly unique, create in appropriate subdirectory

### File modification checklist for multi-file changes

**When modifying authentication logic**:

- [ ] Check if both `client.ts` and `server.ts` need updates
- [ ] Check if `database.types.ts` reflects schema changes
- [ ] Check if form components need updates
- [ ] Check if error handling is consistent

**When adding new database feature**:

- [ ] Create/update migration file in `supabase/migrations/`
- [ ] Update `database.types.ts`
- [ ] Update related server/client functions
- [ ] Update React components if needed

## Prohibited Actions

### Strictly Forbidden

1. **Do NOT** store Supabase client instances as global variables
   - Always create new client in each function
   - Reason: Fluid compute compatibility

2. **Do NOT** use `any` type in TypeScript
   - Always import and use types from `database.types.ts`
   - Use proper typing for all variables/functions

3. **Do NOT** expose private Supabase keys on client-side
   - Only `NEXT_PUBLIC_*` variables should be accessible to browser
   - Private keys must stay in `.env.local` or server-side only

4. **Do NOT** create new auth flow that bypasses Supabase
   - Use Supabase auth exclusively for this project
   - Do not implement custom JWT or session logic

5. **Do NOT** mix server and client logic in same file
   - Use `'use client'` directive if client logic is needed
   - Create separate files if both are needed

6. **Do NOT** modify `database.types.ts` manually
   - Always regenerate from Supabase schema
   - Use: `npx supabase gen types typescript --project-id <id>`

7. **Do NOT** create multi-line comment blocks
   - Keep comments to 1 line maximum
   - Let code be self-explanatory

8. **Do NOT** break existing file relationships
   - When modifying forms, check if auth flow still works
   - When changing schemas, update all affected components

### Red Flags - Review Carefully

- [ ] Changes to `lib/supabase/` directory
- [ ] Addition of new environment variables
- [ ] Changes to authentication flow
- [ ] Modifications to `app/layout.tsx` or root configuration
- [ ] Introduction of new dependencies in `package.json`

## Multi-File Coordination Matrix

| Change Type            | Files to Modify                                                      | Check Points                       |
| ---------------------- | -------------------------------------------------------------------- | ---------------------------------- |
| Database schema change | `supabase/migrations/*.sql`, `database.types.ts`, related components | Regenerate types, test queries     |
| Auth flow change       | `client.ts`, `server.ts`, form components, auth routes               | Both server and client consistency |
| New page/feature       | `app/*/`, `components/`, potential `lib/` additions                  | Navigation links, RLS policies     |
| Component addition     | `components/`, potentially `app/layout.tsx`                          | Import statements, type imports    |
| Environment variable   | `.env.local`, `lib/utils.ts`, components using it                    | isEnvVars logic, fallbacks         |

---

**Last Updated**: 2026-07-05  
**Document Version**: 1.0  
**For**: AI Agents (claude, code-reviewer, nextjs-supabase-expert, etc.)
