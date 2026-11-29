# AFGHAN MALL | افغان مال

Mobile-first service website for Afghan customers.

## V1 scope
- Document preparation
- FIDA guidance / initial request

Passport services, smart form completion, translation, and other future services remain inactive until separately approved.

## Current status
The repository includes a static GitHub Pages website and an initial Supabase database schema in `supabase/schema.sql`. The schema is prepared but has **not** been applied to a Supabase project. The live website does not yet have a working database, SMS OTP, request submission, request tracking, or admin backend.

## Security boundaries
- Do not accept passport scans, identity cards, FIDA documents, or other sensitive files until private storage, strict access controls, retention rules, and server-side authorization have been implemented and tested.
- Do not collect sensitive identity numbers in the public static site.
- Never put Supabase service-role keys, SMS provider secrets, or private credentials in HTML, JavaScript, GitHub Pages, or chat.
- Use Row Level Security (RLS) on every customer table.
- Assign the admin role only through trusted server-side tooling, never through a customer-editable field.
- Do not claim a request was submitted unless the backend confirms it and returns a request code.
- Do not publish unverified government fees, procedures, or approval guarantees.

## Planned architecture
1. Responsive static frontend hosted on GitHub Pages.
2. Supabase Auth phone OTP.
3. Supabase Postgres with Row Level Security.
4. Server-side/Edge Functions for request creation, secure tracking, and admin actions.
5. Private document storage only after a security review.
6. Owner-only admin panel with an audit trail.
7. Payment workflow only after fees and verification rules are approved.

## Database preparation
Review `supabase/schema.sql` before applying it to a new Supabase project. It defines request records and progress events only; it deliberately does not implement document storage or payments.

## Launch readiness
Follow `docs/launch-checklist.md`. Real customer intake must remain disabled until authentication, authorization, privacy, and request workflows have been tested.
