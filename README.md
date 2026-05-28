# School ERP SaaS MVP

A multi-tenant School ERP SaaS MVP built with **Next.js, TypeScript, Tailwind CSS, and Supabase**, ready for Vercel.

## What is included (MVP)
- Multi-tenant architecture using `school_id` in all core domain tables
- School-code login workflow (`school code + email/phone + password`)
- Role-based panel entry points:
  - Super Admin
  - Principal/Admin
  - Teacher
  - Student
  - Parent
- Starter dashboard UX with responsive SaaS layout, cards, sections, and sidebar navigation
- Billing data model with:
  - default ₹4 per active student/month
  - custom pricing rules
  - subscriptions and invoices
  - SQL function to compute monthly bill from active students
- Supabase RLS and helper SQL functions for school isolation and super admin access

## Stack
- Next.js 15 App Router
- TypeScript
- Tailwind CSS
- Supabase Auth + Postgres + RLS
- Vercel deployment

## Project setup
1. Install dependencies
   ```bash
   npm install
   ```
2. Create local env
   ```bash
   cp .env.example .env.local
   ```
3. Fill env values from your Supabase project.
4. Run `supabase/schema.sql` in Supabase SQL editor.
5. Start dev server:
   ```bash
   npm run dev
   ```

## Environment variables
See `.env.example`.

## Demo logins (seed these manually in Supabase)
- Super Admin: `GLOBAL01` / `admin@erp.local` / `Password@123`
- Principal: `TRV2026` / `principal@trv.local` / `Password@123`
- Teacher: `TRV2026` / `teacher1@trv.local` / `Password@123`
- Student: `TRV2026` / `student1@trv.local` / `Password@123`
- Parent: `TRV2026` / `parent1@trv.local` / `Password@123`

## Deployment (Vercel)
1. Import repository into Vercel.
2. Add env vars from `.env.example`.
3. Build command: `npm run build`.
4. Deploy.

## Next build steps to reach full production
- Add CRUD server actions/APIs for students, teachers, classes, sections, attendance, fees, notices
- Add report filters/search/pagination
- Add invoice generation cron (monthly)
- Add audit logs and activity timeline
- Add robust automated tests and CI checks
