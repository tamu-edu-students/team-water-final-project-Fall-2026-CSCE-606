# US-10: Resource reservations

Owner: Bhaumik Patel. Tracking issue: [#90](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/90). No story-point estimate is assigned by this document.

Implementation: [PR #94](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94). Full local verification after integrating main `fe88198`: 582 RSpec examples, 0 failures; 190 Cucumber scenarios and 1,005 steps passed. Peer review and GitHub CI remain the merge checks. Category controls from merged PR #65 are integrated and tested.

## User flow

From a household, open **Reservations** in the navigation bar. An admin adds named resources (for example a study room, projector, or washing machine). Members select a resource, enter start/end times and an optional purpose, then book it. The list shows the time range, booker, and purpose; resource and past/upcoming filters and pagination help locate bookings. Errors preserve the form and identify the conflicting booking.

Members can edit or cancel their own reservations. Household admins can edit or cancel any household reservation. Cancellation releases the slot immediately. Adding resources is admin-only. Resource editing/removal, recurring bookings, approval queues, and email notifications are outside this story.

## Data and conflict prevention

- `SharedResource` belongs to a household; names are trimmed and unique within that household, ignoring case.
- `Reservation` belongs to a shared resource and a user, with `starts_at`, `ends_at`, and optional `purpose`. Its household comes from its resource, preventing contradictory household/resource IDs.
- Times use the application's configured `Time.zone` (currently UTC), explicitly displayed beside the form. Storage uses Rails UTC timestamps.
- Intervals are half-open: `[starts_at, ends_at)`. A booking ending at 11:00 does not conflict with one starting at 11:00. End must be strictly after start.
- Rails validation provides readable conflict details. Application writes lock the resource before checking availability. A PostgreSQL GiST exclusion constraint on resource ID and `tsrange` prevents overlaps even when validation is bypassed. A savepoint rolls back a database collision before displaying the retry message.
- Users are taken from the session, never submitted ownership fields. Household and resource lookups are scoped to current membership. Bookings remain visible after a booker leaves; admins can manage them. User deletion is restricted while reservations exist.

## Calendar integration

`CalendarService#reservations_for` supplies `CalendarItem` values with `type: :reservation`, ID, resource name, start/end, booker and resource ID. It reads bookings directly; edits and cancellations require no event synchronization.

The household calendar includes all household reservations. The personal calendar includes the current user's bookings. Multi-day bookings appear on every occupied date, with a midnight end excluded. Day/week views clip each reservation to that day's occupied hours. Calendar items open a specific booking even when it is past or beyond the first list page. Each day's Add menu opens a date-prefilled form. Category controls from merged PR #65 filter items before spreading reservations across occupied dates. Regression tests cover reservation inclusion/exclusion and personal-view scoping in day, week, and month views. The day/week calendar and imported schedules merged in #86/#93 are preserved.

## Routes

All routes require login and household membership.

| Method | Route | Purpose |
| --- | --- | --- |
| GET | `/households/:household_id/reservations` | List and booking form; optional `resource_id`, `period=past` |
| GET | `/households/:household_id/reservations/new?date=YYYY-MM-DD` | Date-prefilled form |
| GET | `/households/:household_id/reservations/:id` | View a specific booking |
| POST | `/households/:household_id/reservations` | Create a booking |
| GET/PATCH | `/households/:household_id/reservations/:id/edit` / `/households/:household_id/reservations/:id` | Edit a booking (owner/admin) |
| DELETE | `/households/:household_id/reservations/:id` | Cancel (owner/admin) |
| POST | `/households/:household_id/shared_resources` | Add a named resource (admin) |

Booking fields are nested under `reservation`: `shared_resource_id`, `starts_at`, `ends_at`, `purpose`. Resource fields are nested under `shared_resource`: `name`, `description`. Invalid bookings return HTML with status 422, unauthorized mutations 403, and inaccessible household/resource IDs 404. Successful mutations redirect. Existing calendar JSON endpoint returns reservations as additional typed items.

## Verification and deployment

Run `bin/rails db:migrate` during deployment. Migration `20261130190000` enables PostgreSQL's `btree_gist` extension, creates the two tables, and adds the duration and exclusion constraints. No seed data or external credentials are required. Existing households start with an empty resource list; their admin creates resources.

Focused checks:

```sh
bundle exec rspec spec/models/reservation_spec.rb spec/models/reservation_concurrency_spec.rb spec/requests/reservations_spec.rb
bundle exec cucumber features/resource_reservations.feature
```

Coverage includes free slots, every overlap shape, adjacency, invalid timestamps, ownership forgery, household isolation, owner/admin permissions, resource uniqueness, edit rollback, cancellation, calendar scoping, overnight/midnight behavior, a database conflict after stale validation, and simultaneous writes on separate connections. Run the full RSpec and Cucumber suites before merge.
