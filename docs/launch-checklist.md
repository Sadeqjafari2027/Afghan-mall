# AFGHAN MALL — V1 launch checklist

## Hosting and configuration
- [ ] Confirm the public GitHub Pages URL and HTTPS deployment.
- [ ] Create the Supabase project in the owner's account.
- [ ] Keep project secrets outside the repository and outside browser code.
- [ ] Apply and review `supabase/schema.sql` in a non-production project first.

## Authentication and authorization
- [ ] Configure phone OTP and a supported SMS provider.
- [ ] Test OTP rate limits, expiry, resend limits, and abuse protection.
- [ ] Assign the owner admin role only through trusted server-side tooling.
- [ ] Verify every table has RLS enabled and test with two different customer accounts.
- [ ] Verify customers cannot read, edit, or enumerate another customer's requests.

## Request workflow
- [ ] Build server-side request creation and return the generated request code only after database confirmation.
- [ ] Build a secure request-code lookup that does not reveal personal details to unauthenticated visitors.
- [ ] Add owner-only status changes and an audit/progress event for each change.
- [ ] Keep customer notes short and warn customers not to enter identity numbers or attach documents in notes.
- [ ] Confirm the FIDA process and all official fees from authoritative sources before publishing them.

## Documents and privacy
- [ ] Keep uploads disabled until private storage and authorization are implemented.
- [ ] Define allowed file types, file size limits, malware scanning, retention, and deletion process.
- [ ] Use private buckets and short-lived signed URLs; never public document URLs.
- [ ] Test that one customer cannot access another customer's files.
- [ ] Publish a clear privacy notice and support contact.

## Admin and operations
- [ ] Restrict the admin panel and all admin APIs server-side.
- [ ] Configure WhatsApp support without sending sensitive documents through personal chat.
- [ ] Define service hours, holidays, response expectations, and escalation process.
- [ ] Test mobile layout, Dari RTL, Pashto RTL, and English LTR.
- [ ] Back up the database and document a recovery process.

## Go-live gate
Real customer registration and document intake stay disabled until all relevant items above are complete and independently tested.
