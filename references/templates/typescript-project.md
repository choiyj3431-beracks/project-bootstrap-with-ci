# TypeScript 프로젝트 골격 상세

## 첫 push CI 통과를 위한 최소 코드

### `src/index.ts`
```typescript
/**
 * <Project> entry point.
 */

export const VERSION = "0.1.0";

export interface HealthStatus {
  healthy: boolean;
  version: string;
}

export function getHealth(): HealthStatus {
  return { healthy: true, version: VERSION };
}
```

### `tests/health.test.ts`
```typescript
import { describe, it, expect } from "vitest";
import { VERSION, getHealth } from "../src/index.js";

describe("health", () => {
  it("exposes a non-empty version", () => {
    expect(VERSION).toBeTruthy();
    expect(typeof VERSION).toBe("string");
  });

  it("returns healthy status", () => {
    const status = getHealth();
    expect(status.healthy).toBe(true);
    expect(status.version).toBe(VERSION);
  });
});
```

### `vitest.config.ts`
```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    coverage: {
      thresholds: {
        lines: 70,
        functions: 70,
        branches: 70,
        statements: 70,
      },
    },
  },
});
```

## package.json 핵심 scripts

```json
{
  "scripts": {
    "lint": "eslint . --ext .ts,.tsx",
    "format": "prettier --write \"**/*.{ts,tsx,json,md}\"",
    "format:check": "prettier --check \"**/*.{ts,tsx,json,md}\"",
    "typecheck": "tsc --noEmit",
    "test": "vitest run --coverage",
    "harness": "npm run lint && npm run format:check && npm run typecheck && npm run test"
  }
}
```

## tsconfig.json strict 옵션 (메모리 기준)

ci-harness-template의 tsconfig.json 그대로. 핵심:
- `strict: true`
- `noUncheckedIndexedAccess: true`
- `exactOptionalPropertyTypes: true`
- `isolatedModules: true`

## eslint flat config

```javascript
import tseslint from "@typescript-eslint/eslint-plugin";
import tsparser from "@typescript-eslint/parser";

export default [
  {
    files: ["**/*.{ts,tsx}"],
    languageOptions: { parser: tsparser },
    plugins: { "@typescript-eslint": tseslint },
    rules: {
      "@typescript-eslint/no-explicit-any": "warn",
      "no-console": ["warn", { allow: ["warn", "error"] }],
    },
  },
];
```

## React/Next.js 프로젝트의 경우

위에 추가:
- `next.config.mjs` 또는 `vite.config.ts`
- `tsconfig.json`에 `"jsx": "preserve"` 또는 `"react-jsx"`
- vitest 대신 `@testing-library/react` + `jsdom`

## frontend domain 분리 (사용자 철학)

서버는 헥사고날 + DDD, 프론트는 vertical concern 도메인 설계:

```
src/
├── features/              # vertical slices
│   ├── auth/
│   │   ├── api.ts
│   │   ├── components/
│   │   ├── hooks/
│   │   └── types.ts
│   └── dashboard/
│       └── ...
├── shared/                # cross-cutting (UI kit, utils)
└── app/                   # routing, providers
```

각 feature는 독립. cross-feature import는 shared/ 통해서만.
