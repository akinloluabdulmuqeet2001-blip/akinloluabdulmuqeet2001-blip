# LaunchBoard — React + TypeScript project workspace

A small, interactive product-management dashboard built with React, TypeScript and Vite.

## Features
- Create and delete projects
- Update project status (Planned, In progress, Done)
- Search project names, owners and descriptions
- Filter by project status
- Summary metrics and completion rate
- Responsive layout and accessible form labels
- Browser-local persistence with localStorage

## Run locally
Requires Node.js 18+.

```bash
npm install
npm run dev
```

Create a production build with `npm run build`; preview it with `npm run preview`.

## Technical decisions
- React function components and hooks
- TypeScript domain types for project status and records
- Derived filtering and metrics rather than duplicated state
- localStorage is wrapped with a safe initial read
- No backend, authentication, multi-user sync or production data is included

This is a portfolio demonstration. It is not represented as a paid client deployment or a production SaaS product.
