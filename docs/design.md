## Household Management System Design

### Architecture

#### Household search and joining (final sprint)

`GET /join-household?q=...` performs a parameterized PostgreSQL `ILIKE` query
with escaped wildcard characters, a 100-character query limit, deterministic
name/id ordering, and at most 20 results. Only household IDs and names are
selected; existing memberships are excluded. Blank searches list no households.
This intentionally permits authenticated non-members to discover household names;
household details and membership data remain protected by existing authorization.

Selecting a result uses `GET /join-household?household_id=...`. The join form
posts that ID with the invitation code. The server checks both together before
creating membership, so a valid code for another household cannot bypass the
selection. Missing/deleted selections return 404. The original code-only POST
remains supported. Membership creation and notifications reuse the existing flow.
Shared `?code=...` invitations retain their preview and prefilled code and bind
the form to the invited household. An explicit search selection takes precedence
if both ID and code are supplied; the POST still requires a matching pair.
The existing theme toggle is retained and result links use theme color variables
with fallbacks for both onboarding palettes. Tests follow the join redirect to
the final member page, supporting the separate House Hub navigation update.
No schema changes or JavaScript are required. The form reuses onboarding styles
and adds responsive result links with keyboard focus indicators.

Roommate OS follows the Model-View-Controller (MVC) architecture
provided by Ruby on Rails.

The application uses PostgreSQL for persistent storage and
Active Record for database interactions.

The current implementation includes:

- User: stores registered user information and authentication data.
- Household: represents a shared household created by a user.
- HouseholdMembership: connects users with households and allows
  multiple users to belong to the same household.
- Expense: a shared cost in a household, with title, description, amount,
  date, optional due date, and the member who paid.
- ExpenseParticipant: one member's share of an expense, with the amount
  owed and a pending/paid status.
- InventoryItem: a supply in one room of a household, with a count and a
  low-stock threshold.
- ShoppingItem: an item on the household's shopping list, with the member
  who added it and, once bought, the member who bought it.

### Resource reservations (US-10)

`SharedResource` belongs to a household and has many `Reservation` records. Each reservation references its resource and booker and stores start/end timestamps and an optional purpose. Household ownership is derived from the resource. Request lookups are membership-scoped; only the booker or a household admin may edit/cancel, and admins add resources.

Application validation explains conflicts, while a PostgreSQL exclusion constraint prevents overlapping time ranges for the same resource under concurrent writes. Adjacent bookings are allowed. `CalendarService` projects reservations directly into typed calendar items, avoiding duplicated events and synchronization jobs. Personal view selects the booker's reservations; household view displays all household bookings. The month grid expands reservations across occupied dates.


The resource reservation functionality was implemented and merged into `main` through [PR #94](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94) on December 6, 2026.

The implementation uses Rails model validation, resource-level locking, database transactions, and PostgreSQL exclusion constraints to prevent conflicting reservations.

Resource reservations are integrated into the personal and household calendars and support day, week, and month views.

See the [Resource Reservations Documentation](resource-reservations.md) for implementation details, routes, permissions, concurrency handling, and deployment requirements.

Tracking issue: [Issue #90](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/90).


### Model Relationships

- A user can belong to multiple households.
- A household can have multiple users.
- HouseholdMembership represents the many-to-many relationship.
- Each household retains a reference to the user who created it.
- Every household has a unique invitation code.

The creator reference identifies the original household creator.
Household creators receive an admin membership when creating a household.
`Household#admin?` checks the user's current household membership role,
allowing administrative privileges to be transferred independently
of the original creator.

### Authentication

The application uses Rails session-based authentication.

Passwords are securely hashed through `has_secure_password`
and bcrypt rather than stored as plain text.

Users must log in to access household-related functionality.

### Household Authorization

Household information is accessible only to users who belong
to that household.

Controllers use the current user's household associations
when retrieving household information.

Dashboard read access is the same for admin and member roles. Mutation
permissions are module-specific: chore/event creators and household admins
can manage those items; expense edits/deletions remain creator-only and
members can mark only their own expense shares paid.

### Household Creation

When an authenticated user creates a household:

1. The application validates the household name.
2. A new Household record is created.
3. A unique invitation code is generated.
4. A HouseholdMembership record connects the creator with the admin role.
5. The user is redirected to the household details page.

Household creation and membership creation occur within a
database transaction to maintain data consistency.

### Invitation Workflow

Users can join existing households using invitation codes.

1. An existing member shares the household's invitation code.
2. Another registered user logs in.
3. The user enters the invitation code.
4. The application looks up the corresponding household.
5. If the code is valid and the user is not already a member,
   a HouseholdMembership record is created.
6. The user is redirected to the household details page.

Invalid codes are rejected, and duplicate memberships are prevented.

### Important Design Decisions

**Shared dashboard access:** Every household member can view their household's
dashboard. Admin/member roles affect module mutations, not dashboard visibility.

**Separate membership model:** HouseholdMembership supports
many-to-many relationships between users and households.

**Unique invitation codes:** Random invitation codes allow
roommates to join households without requiring public household
directories.

**Server-rendered interface:** Rails views and forms support
essential workflows without requiring JavaScript.

**Membership-based authorization:** Household records are
accessed through the logged-in user's memberships to prevent
unauthorized access to private household information.

### US02 Expense Management Design

**Data model:** A household has many expenses. Each expense belongs to the
household and to the member who paid (`created_by`), and has one
ExpenseParticipant per member who shares the cost. Participants store
`amount_owed`, `payment_status` (`pending` or `paid`), and `paid_at`.

**Splitting:** Expenses can be split equally among all members, equally among
selected members, or by custom percentages. Splits are computed in integer
cents so shares always add up exactly to the expense amount. Custom
percentages must each be between 0 and 100 and total 100%. Only household
members can be participants, so tampered user ids are ignored.

**Consistency:** An expense and its split are saved in one transaction, so an
invalid split leaves no orphaned expense.

**Permissions:** Any household member can add an expense. Only the creator can
edit or delete it, and members can mark only their own share as paid. Once
any share is paid, the amount and split are locked.

**Balances:** `BalanceCalculator` sums pending shares only. For a user it
returns amounts owed to them, amounts they owe, and the net, for one household
or all households. It can also net balances per roommate. Balances are
calculated on request and never stored.

**Routes:** Expense pages are nested under
`/households/:household_id/expenses` (index, new, show, edit, and
`mark_paid`). Access is checked through household membership, and an expense
from another household returns 404.

### US04 Chores and Shared Calendar Design

**Owner:** Aditya VSM. **Story points:** 23 (#11 Chore Creation & Assignment, 8;
#25 Chore Completion Tracking, 7; #40 Calendar Integration and Connectivity with
Chores and Expense Due Dates, 8).

**Data model:** A household has many chores and events. A Chore stores its
`title`, `description`, optional `due_at`, `frequency` (`NONE`, `DAILY`,
`WEEKLY`, `MONTHLY`), and creator; ChoreAssignment links a chore to one or more
members. An Event stores its `name`, `start_timestamp`, `end_timestamp`,
`all_day`, `recurring`, and optional `recurrence_until`. EventAttendee links
members to events, and EventException stores a moved or cancelled single
occurrence of a recurring event.

**Recurrence:** Repeating chores and events are stored once and expanded on
request by `CalendarService`, which returns each occurrence within a date range
and applies event exceptions. Nothing is pre-generated.

**Permissions:** Any household member can create chores and events. Only the
creator or a household admin can edit or delete them.

**Routes:** Chore pages are nested under `/households/:household_id/chores`.
Events use a JSON API (`/households/:household_id/events` and `/events/:id`),
and `/households/:household_id/calendar` returns a combined JSON feed of events,
chores, reservations, and imported schedules. `/calendar` supports **Today (Day)**,
**1 Week**, and **Month** views (`period=day|week|month`) across either the logged-in
user's personal schedule (`view=personal`) or household members (`view=household`),
filtered by household and category. All lookups are scoped to the user's households.

#### Multi-Timescale Views & `.ics` Schedule Import (PR #86, PR #93 — Issues #84, #85)

- **Day & Week Time Grid (`HomeHelper`, `calendar_scroll_controller.js`):**
  Renders a 24-hour scrollable hourly grid alongside an All-Day row, clusters
  overlapping timed items side-by-side (`HomeHelper#layout_timed_events`), auto-scrolls
  to the current time or first event, and computes the red current-time line and
  `is-today` highlights using the browser's local timezone (`new Date()`), keeping
  the indicator accurate regardless of server UTC timezone.
- **Privacy-Preserving `.ics` Import (`ClassSchedule`, `IcsScheduleParser`, `ClassSchedulesController`):**
  - `POST /calendar/upload_schedule` accepts `.ics` files up to **5 MB** (`MAX_FILE_SIZE`),
    normalizes UTF-8 encoding, rejects empty/non-`.ics`/malformed files, and expands
    `VEVENT` blocks in memory via `IcsScheduleParser` without saving raw files, titles,
    course codes, or locations.
  - Supports `TZID` timezone resolution across Daylight Saving Time transitions,
    `DURATION`, `EXDATE`, and `DAILY`/`WEEKLY` `RRULE`s with positive `INTERVAL`, `COUNT`,
    and `UNTIL`; explicitly raises `UnsupportedRecurrenceError` for unsupported frequencies
    (e.g., `MONTHLY`, `YEARLY`).
  - `ClassSchedule.import_for_user` validates all built intervals before replacing the
    user's existing schedules inside a transaction, preserving prior valid schedules on failure.
  - `DELETE /calendar/clear_schedule` removes the user's imported schedule intervals.
- **Imported Schedules Visibility Toggle (`class_toggle_controller.js`):**
  `HomeController#calendar` keeps imported schedule intervals in the rendered DOM so
  the **Imported Schedules** switch (`show_classes=1|0`, backed by `localStorage` and URL
  query state) toggles visibility immediately across Day/Week/Month navigation without
  re-fetching.

See the [US04 database](us04/db/chores.md) and [API](us04/api/calendar.md) references for details.

### US06 Shared Shopping List and Supply Tracking Design

**Owner:** Vasanth. **Story points:** 50 (Sprint 2: #14 Inventory Management
Layout, 8; #45 Inventory Management Integration and Backend Wiring, 8; #13
Shared Shopping Lists, 6. Sprint 3 & 4: #114 Inventory Item History, 8; #112
Room Management and One-Click Invite Links, 6; #115 Shopping List: Bought
Quantity and Restock, 6; #113 Inventory Item Owner, 4; #116 Inventory: Type a
Count Directly, 4).

**Data model:** A household has many inventory items and shopping items. An
InventoryItem stores its `room` (living room, kitchen, bedroom, bathroom, or
patio), `name`, `quantity`, `low_stock_threshold`, and an optional `owner`
(blank means shared). A ShoppingItem stores
its `name`, `quantity`, `priority` (low, normal, high), `category`, the member
who added it (`added_by`), and, once bought, `purchased_by` and
`purchased_at`. A shopping item can link to the inventory item it restocks;
a typed item links to the inventory item with the same name when there is
exactly one. An InventoryActivity records each `added`, `updated`, `removed`,
or `restocked` change with the member, item name, room, and a jsonb `details`
column holding the before and after values.

**Default items:** The first time a member opens the inventory or the
dashboard, `Household#ensure_default_inventory!` adds starter items for every
room and sets `inventory_seeded_at`, so deleted defaults are not re-created.
A row lock on the household prevents two first visits from seeding twice.

**Low-stock rule:** An item is low on stock when its count is at or below its
threshold. The default threshold of 0 flags items that have run out.

**Shopping list:** The list opens as a pop-up from the inventory page. The
`cart=open` URL parameter opens it, so it works without JavaScript and stays
open after each action. Low-stock supplies are suggested under **Running
low**; adding one links the shopping item to that supply.

**Consistency:** Names are unique within a room for inventory, and among
unbought items for the shopping list, ignoring case. Validations and unique
database indexes enforce both. Counts are kept between 0 and 9,999 by
validations and check constraints, and the +/− buttons update counts inside a
row lock. Marking an item as bought records the buyer and restocks the linked
supply in one transaction, using the quantity the buyer entered.

**History:** Changes are logged by the controllers and `ShoppingItem#purchase!`
through `InventoryActivity`. The log keeps the item name and room, so entries
remain after an item is deleted. Repeated +/− clicks on the same item by the
same member within five minutes are merged into one entry.

**Permissions:** Any household member can manage the inventory and the
shopping list, because supplies are shared. Bought items stay as purchase
history and cannot be bought again or removed.

**Routes:** Inventory pages are nested under
`/households/:household_id/inventory` (index, create, update, destroy, and
`adjust`), the history under `/households/:household_id/inventory/history`,
and the shopping list under `/households/:household_id/shopping` (create,
destroy, and `purchase`). Both controllers find the household through
`current_user.households` using the shared `InventoryPage` concern, and items
from another household return 404.

### US08 Household Dashboard Design

**Owner:** Bhaumik Patel. **Story points:** 22 (#7 Basic Dashboard Layout, 8;
#17 Dashboard Integration, 8; #44 Clear Unpaid Balances and Payment Status on
Dashboard, 6). **Implementation snapshot:** main `e7d1eb3`,
November 2, 2026, after PRs #33, #34, and #35 merged. This section describes
the dashboard integration and acknowledges the modules supplied by teammates.

#### Request Flow and Access Boundary

1. Successful login resets the session, saves `session[:user_id]`, and redirects
   to `/`. `HomeController#index` lists only the signed-in user's households.
   Users without a household can create or join one.
2. Selecting a household opens `GET /households/:household_id/dashboard`.
   `DashboardsController` requires login and finds the household through
   `current_user.households` before reading members or module data.
3. A missing household or a household belonging only to other users returns
   404. Signed-out users are redirected to login.
4. The controller obtains scoped summaries from shared models/services and
   renders `app/views/dashboards/show.html.erb`. It creates no dashboard table
   and stores no duplicate balances, schedules, or completion records.

#### Data Sources and Display Rules

| Dashboard section | Source and behavior |
| --- | --- |
| Members | `Household#users`, sorted by name/id; highlights the current user and displays admin badges using `Household#admin?`. |
| Bills and balances | US02's `BalanceCalculator` and pending `ExpenseParticipant` records, restricted to this household and user. Shows amounts owed/owing separately from net balances. Equal opposing debts remain **Payments pending** until shares are paid. |
| Due bills | The user's unpaid shares for expenses paid by someone else, with `Expense.due_by(5)` including overdue dates. Undated expenses do not enter the due-date list; pending shares are available as a fallback preview. |
| Scheduled chores | US04's `CalendarService#chores_for`, from today's start through the end of day seven, using the application time zone. Sorts by timestamp, title, and chore id, then displays five dates, current household assignees, and an overflow count. Includes all household assignments, while the personal calendar filters to its user. |
| Inventory | US06 PR #35 calls `ensure_default_inventory!` after membership authorization, then reads household inventory. The module seeds starter items once under a household lock. Alerts show items at or below their per-item low-stock threshold (PR #38), ordered by latest update then name, capped at five with an overflow count. |
| Voting | US09 models and routes exist, but the dashboard card remains a placeholder. A future summary must select this household's proposed rules and exclude rules already voted on by the current user. |

#### Navigation and Updates

- Household selection, member display, summary cards, and shared header use
  server-rendered ERB and responsive CSS in `dashboard.css`.
- Expense links target the household's expense pages. Payment forms submit
  `PATCH /households/:household_id/expenses/:id/mark_paid` with the participant
  id; US02 enforces membership and ownership of that share.
- The chore card links to `/households/:household_id/chores`; Calendar in the
  shared header opens `/calendar`. Inventory links to the household's
  `/households/:household_id/inventory` page.
- The next dashboard request reads current records after module changes.
  There is no background polling or cached dashboard snapshot. Core links and
  payment forms work without JavaScript; dynamic enhancements are optional.

#### Integration Decisions and Limits

Bhaumik's PR #29 established the dashboard foundation, PR #32 refined the US02
balance/payment presentation, and PR #33 integrated Aditya's calendar/chore
module with regression coverage. US02's financial implementation, US06's
inventory card, and US09's voting module remain teammate contributions.

The recurrence fix advances both the timestamp and recurrence index before
collecting dates, preventing duplicate daily/weekly/monthly chore occurrences.
Role migration repairs support fresh and previously upgraded schemas without
removing existing roles when the newer constraint is already installed.

Chore schedules do not imply completion status: the model has no completion
records, so the UI explicitly discloses that limitation. Inventory alerts use
per-item low-stock thresholds, which fulfill the US08 low-stock criterion.
An implemented empty module is distinguished from an unconnected summary;
the voting card still needs integration despite its module being available.

Dashboard request/service tests and Cucumber workflows cover household
isolation, date boundaries, recurring schedules, payment status, navigation,
and refresh after changes. Historical results are recorded in the
[US08 verification report](us08/us08-integration-verification.md); subsequent
module merges require verification of the final combined revision. Remaining
acceptance and delivery tasks are listed in the [US08 backlog](backlog.md#us08--household-dashboard).

### US09 Household Rules & Agreements Design

**Owner:** Dheeraj Sai Madhalam. **Story points:** 22 (#18 Household
Rules/Agreements – Core Backend Engine, Multi-Table Schema & Voting API, 8; #42
Household Rules/Agreements – Frontend Design System, Dashboard Module
Integration, 6; #43 Product Ideation, System Architecture & Application Design
Specification, 8). **Implementation Reference:** [PR #34](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/34), Issue [#18](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/18), and [US09 Architecture & UI/UX Mockups](us09/README.md).

#### Data Model & Architecture

- **`Rule`**: Represents a proposed, approved, rejected, or archived household agreement.
  - Attributes: `household_id`, `created_by_id`, `title` (max 120 chars), `description`, `category` (enum list), `status` (`proposed`, `approved`, `rejected`, `archived`), `approved_at`, `parent_rule_id` (optional self-reference for amendment proposals), and `amendment_reason`.
  - Belongs to `household` and `created_by` (User).
  - Has many `rule_votes` and `rule_revisions`.
- **`RuleVote`**: Records an individual roommate's vote on an open proposal.
  - Attributes: `rule_id`, `user_id`, `decision` (`approve` or `reject`).
  - Uniqueness constraint on `[:rule_id, :user_id]` guarantees one vote per member per proposal.
  - Validates that the voter is a current member of the rule's household.
- **`RuleRevision`**: Maintains an auditable version snapshot of approved agreements.
  - Attributes: `rule_id`, `proposed_by_id`, `description`, `reason`, `version`, `approved_at`.
  - Ordered chronologically by version number.

#### Democratic Quorum & Threshold Computation

- The approval threshold is computed dynamically at runtime based on active household membership:
  $$\text{majority threshold} = \left\lfloor \frac{\text{total household members}}{2} \right\rfloor + 1$$
- Single-member households auto-approve proposals upon creation ($1 \ge 1$).
- Odd-numbered households (e.g., 3 members) require strictly $>50\%$ (2 of 3 approvals).
- Even-numbered households (e.g., 4 members) require 3 approvals out of 4 (as 2 out of 4 is exactly 50% and not a majority).
- The maximum allowed rejections before a proposal is mathematically defeated is:
  $$\text{max rejections allowed} = \text{total household members} - \text{majority threshold}$$
  Exceeding this number transitions the proposal status to `rejected`.

#### Amendment Lifecycle & Atomic Resolution

- Only approved active rules can be amended (`parent_rule.status == "approved"`).
- Proposing an amendment creates a new proposal linked to the original rule via `parent_rule_id` and captures the rationale in `amendment_reason`.
- Roommates vote on the amendment proposal using the standard democratic threshold.
- Upon reaching majority approval, an atomic transaction:
  1. Updates the parent rule's `description` with the approved amendment text.
  2. Marks the amendment proposal status as `approved`.
  3. Inserts a new `RuleRevision` record with version number $N+1$, timestamp, and rationale.
- If the amendment proposal is rejected, the active agreement on the parent rule remains completely unchanged.

#### Dynamic Member Departure Handling

- When a roommate leaves the household (`HouseholdMembership#destroy`):
  1. Any pending votes cast by the departing member on open proposals in that household are automatically removed (`cleanup_pending_votes_and_reevaluate_rules`).
  2. The majority threshold updates dynamically to reflect the smaller household size.
  3. All open proposals in the household are automatically re-evaluated against the new quorum, ensuring rules do not remain stalled when household composition changes.

#### Access Control & Routing

- All endpoints are nested under `/households/:household_id/rules`:
  - `GET /`: Rules hub listing active approved rules, open proposals under vote, and past proposals.
  - `GET /new`, `POST /`: Proposal creation.
  - `GET /:id`: Rule detail view and revision history.
  - `POST /:id/vote`: Submit an `approve` or `reject` vote.
  - `GET /:id/amend`, `POST /:id/amend`: Propose an amendment.
  - `GET /:id/history`: Chronological audit log of revisions.
- Authorization enforces session authentication (`require_login`) and household membership (`check_membership`). Accessing rules belonging to another household is rejected with 404 Not Found.
- Server-rendered HTML styled with standard Roommate OS dashboard classes ensures complete usability across desktop and mobile browsers without requiring JavaScript.

### House Hub, Emergency Vault & Dashboard Connection (PR #59, PR #68 — Issues #49, #50)

- **Dashboard Integration (`DashboardsController#show`, `app/views/dashboards/show.html.erb`):**
  Card `04` (**House Hub**) displays live status for the current user's open vote count, active voting state, or enacted rule count, and links directly to `household_rules_path(@household)`.
- **Emergency Vault & Property Info (`Households` columns, `RulesController#update_vault`):**
  - Stores shared household metadata on `households`: `wifi_ssid`, `wifi_password`, `trash_pickup`, `landlord_hotline`, `apartment_name`, `mailing_address`, and `map_link`.
  - Validates `map_link` URLs to `http://` or `https://` schemes (`Household` validation).
  - Restricts updates (`PATCH /households/:household_id/rules/vault`) to current household administrators inside a row-lock transaction and logs non-confidential changes via `HouseholdActivityLogger`.
  - Provides show/hide Wi-Fi password controls, one-click copy buttons for credentials and hotline numbers, and an embedded residence map preview with external Google Maps / Apple Maps links.

### Profile Avatars, Theme System & UI Polish (PR #59, PR #68, PR #74, PR #86 — Issues #48, #67, #69, #70, #73)

- **Customizable Profile Avatars (`ProfilesController#update`, `User`, `ApplicationHelper#user_avatar_tag`):**
  - `users.avatar_key` defaults to `"initials"` and supports 12 curated emoji presets (`User::AVATAR_PRESETS`), SHA-256 Gravatar URLs (`"gravatar"`), or user initials.
  - Accessible from the shared top navigation bar and dashboard member list via `_avatar_picker_modal.html.erb` (`PATCH /profile`).
- **Light & Dark Theme (`app/assets/stylesheets/dark_theme.css`, `theme_controller.js`):**
  - Defaults to **Light Mode** (`roommate_theme` in `localStorage`) with an inline `<head>` initialization script in `app/views/layouts/application.html.erb` to prevent flash of unstyled content (FOUC).
  - Accessible across public auth pages, onboarding, and authenticated dashboard views via `_theme_toggle.html.erb`, applying `data-theme="dark"` CSS variable overrides and custom dark palette rules.
- **Sticky Navigation Header, Responsive Mobile UI & Flash Toasts:**
  - Replaced the redundant left sidebar with a single universal sticky topbar (`_dashboard_header.html.erb`) featuring household switcher dropdown, module quick-tabs, calendar shortcut, notifications, theme toggle, avatar trigger, and responsive mobile layout rules.
  - Added animated auto-dismissing flash toast notifications (`flash_toast_controller.js`) in `application.html.erb` with hover-pause and manual dismiss controls.

### Household Activity Audit Logs — Issue #22

#### Architecture

The household activity history feature provides a unified view
of activities across multiple household modules.

Components:

- HouseholdActivity: stores centralized activity records.
- HouseholdActivityLogger: reusable service for recording activities.
- HouseholdActivityQuery: combines centralized records with
  existing InventoryActivity records.
- HouseholdActivitiesController: authenticated, household-scoped
  JSON endpoint for retrieving activity history.
- Activity History modal: accessible from House Hub.
- Stimulus activity-history controller: manages asynchronous
  loading, searching, filtering, and pagination.

#### Design Decisions

- Applied the Service Object pattern to centralize logging
  and history retrieval.
- Reused existing inventory history rather than duplicating records.
- Integrated activity logging into mutation transactions.
- Preserved actor names and subject names for historical reference.
- Used existing avatar dialog styling for UI consistency.
- Loaded activity records asynchronously when the modal opens.
- Returned 25 activity records per page.

#### Security and Data Integrity

- Activity history retrieval requires household membership.
- No public endpoints are provided for editing or deleting
  individual activity records.
- Confidential invitation codes and vault values are excluded.
- User-provided activity descriptions are rendered as text.
- Household deletion removes associated activity records.
- Historical records retain actor names after user removal.

#### Limitations

- Combined activity filtering and pagination are performed in memory.
- Existing inventory history retains its quantity-change aggregation.
- Non-inventory activities are not retroactively reconstructed.
- Automatically generated recurring expenses and automatic
  rule status transitions are not separately logged.

#### Deployment

Requires the CreateHouseholdActivities database migration.
No additional dependencies or environment variables are required.

### Household Rename

Household renaming extends the existing household management
functionality using RulesController#update_vault.

The implementation reuses the existing administrator authorization,
household name validation, and vault editing modal.

Name changes and corresponding activity records are saved within
the same transaction. The household's primary key, invitation code,
memberships, and associated records remain unchanged.

Activity History records the original and updated household names.
Unchanged names and invalid updates do not generate rename records.

No additional database tables or routes are required.
### Notification Settings Modal Design

Email notification preferences are accessible through the
existing household notification dropdown.

#### Implementation

- Removed the standalone settings link from the household
  selection page.
- Added a Notification Settings action to the household
  notification dropdown.
- Implemented a reusable HTML dialog using the existing
  avatar picker design system.
- Used Stimulus controllers to manage modal interactions,
  asynchronous saving, cancellation, and feedback.
- Extended NotificationPreferencesController to support
  JSON responses while preserving existing HTML behavior.
- Retained the existing NotificationPreference model and
  email notification delivery services.

#### Security and Data Integrity

- Authentication is required to update preferences.
- Users can modify only their own notification preferences.
- Preferences are account-wide rather than household-specific.
- Unsaved changes are discarded when the dialog closes.
- Failed requests display an error instead of a success message.
- Existing in-app notification functionality is preserved.

#### Deployment

No new database migrations, dependencies, or environment
configuration variables are required.
### US01 Household Deletion Design

#### Architecture

The household deletion feature follows the existing Rails MVC
architecture and uses Active Record associations to remove
household-specific records.

#### Request Flow

1. An administrator opens the House Hub.
2. The Danger Zone partial displays the Delete Household action.
3. Turbo displays a confirmation warning before form submission.
4. The form submits DELETE /households/:id.
5. HouseholdsController retrieves the household through
   the authenticated user's household associations.
6. Administrator permissions are checked inside a row-lock transaction.
7. The household and its dependent records are deleted.
8. The current household session reference is cleared.
9. The administrator is redirected to the household selection page.

#### Authorization

- Authentication is required.
- Only current household administrators may delete a household.
- Authorization depends on the membership role, not the original
  household creator.
- Regular members and non-members cannot delete a household.
- The deletion controls are hidden from regular members.
- Server-side authorization is enforced independently of the UI.

#### Data Integrity

Household deletion uses Active Record dependent associations
within a transaction.

Household-specific records include:

- Memberships
- Events and shared personal events
- Chores, templates, assignments, and completions
- Expenses and expense participants
- Rules, votes, and revision history
- Inventory and shopping items
- Inventory activity history
- Household notifications

Household memberships use dependent: :delete_all during complete
household deletion to avoid unnecessary rule-voting callbacks.
Individual membership removal continues to execute its callbacks.

User accounts, unrelated households, private personal events,
and individual class schedules are preserved.

#### Design Decisions

- Permanent deletion was chosen instead of soft deletion.
- Existing dependent associations are reused.
- The RESTful destroy action avoids unnecessary custom routes.
- The Danger Zone is implemented as a reusable ERB partial.
- Confirmation warnings reduce accidental deletion.
- Row locking and transactions help maintain data consistency.
- No additional database migration is required for this feature.

#### Integration Considerations

Shared resource and reservation cleanup must be verified after
integration with PR #94.

#### Testing

Deletion-specific RSpec model and request tests cover authorization,
dependent record deletion, invitation invalidation, UI visibility,
and preservation of unrelated data.


### Notification System Architecture — Issues #19 and #20

Roommate OS implements two independent notification delivery mechanisms: in-app notifications and email notifications.

#### Architecture Components

| Component | Responsibility |
|---|---|
| Notification | Stores persistent in-app notifications and read status |
| NotificationPreference | Stores account-wide email notification preferences |
| InAppNotificationDispatcher | Generates notifications for chore assignments and low inventory |
| HouseholdNotificationDispatcher | Selects email recipients based on household activity and preferences |
| HouseholdNotificationMailer | Constructs household notification emails |
| NotificationReminderJob | Executes upcoming responsibility reminder processing |
| InAppDueReminderService | Generates notifications for chores and unpaid bills due the following day |
| NotificationsController | Handles authorized notification read-status updates |
| NotificationPreferencesController | Handles user notification preference updates |

#### Notification Architecture Diagram

```mermaid
flowchart TD
    A["Household activity"] --> B["Rails Controller"]

    B --> C["InAppNotificationDispatcher"]
    C --> D[("Notifications")]

    B --> E["HouseholdNotificationDispatcher"]
    E --> F[("Notification Preferences")]
    F --> G["HouseholdNotificationMailer"]
    G --> H["Active Job"]
    H --> I["SMTP Provider"]
    I --> J["Recipient Email"]

    K["Configured Scheduler"] -.-> L["NotificationReminderJob"]
    L --> M["InAppDueReminderService"]
    M --> N["Upcoming Chores and Bills"]
    M --> D

    D --> O["Household Notification Panel"]
    O --> P["NotificationsController"]
    P --> D
```

#### Email Notification Design

Email preferences are stored per user rather than per household.

Users can independently enable or disable:

- Bills and expense notifications.
- Chore notifications.
- Household activity notifications.

The email dispatcher identifies relevant recipients, excludes the actor from supported activity notifications, and checks recipient preferences before scheduling email delivery.

Household notification emails are submitted asynchronously using Action Mailer and Active Job.

#### In-App Notification Design

In-app notifications are persisted in PostgreSQL and associated with a specific user and household.

Supported notification categories include:

- Chore assignment.
- Upcoming chore reminders.
- Upcoming bill reminders.
- Low inventory alerts.

The notification panel displays unread notifications and allows users to update their read status.

Email notification preferences do not disable in-app notifications.

#### Reminder Deduplication

Upcoming responsibility reminders use a deduplication key containing the reminder category, associated record, occurrence date, and recipient identifier.

A unique database index on `notifications.dedupe_key` prevents repeated reminder records when the reminder service is executed multiple times.

Low inventory alerts are generated when an item transitions into a low-stock state, reducing repeated alerts for an item that is already low.

#### Authorization and Privacy

- Notifications are associated with individual recipients.
- Notifications are restricted to households accessible to the current user.
- Users cannot mark another user's notifications as read.
- Users can modify only their own email preferences.

#### Production Considerations

Email delivery requires a correctly configured SMTP provider and functioning Active Job execution.

Scheduled in-app reminders require periodic execution of the notification reminder job.

The notification functionality is implemented in the application. Automatic reminder scheduling and successful email delivery must be verified separately in the production environment.

### Password Recovery and Account Security

Password recovery allows registered users to securely regain access to their accounts through email-based reset links.

#### Architecture Components

- PasswordResetsController
- PasswordResetMailer
- User model
- Rails secure password and password reset token functionality
- Configured SMTP email provider

#### Password Recovery Flow

```mermaid
sequenceDiagram
    actor User
    participant Controller as PasswordResetsController
    participant Model as User Model
    participant Mailer as PasswordResetMailer
    participant SMTP as Email Provider

    User->>Controller: Submit password reset request
    Controller->>Model: Find registered email

    alt Registered email
        Controller->>Mailer: Generate password reset email
        Mailer->>SMTP: Deliver reset link
    end

    Controller-->>User: Generic confirmation response

    User->>Controller: Open password reset link
    Controller->>Model: Validate reset token

    alt Valid token
        Controller-->>User: Display password reset form
        User->>Controller: Submit new password
        Controller->>Model: Validate and save password
        Model-->>Controller: Password updated
        Controller-->>User: Redirect to login
    else Invalid or expired token
        Controller-->>User: Redirect to password recovery
    end
```

#### Security Design

- Passwords are stored as secure password digests rather than plaintext.
- Password reset tokens expire.
- Successfully changing a password invalidates the previously issued reset token.
- Generic reset-request responses prevent disclosure of whether an email address is registered.
- Password reset requests are rate-limited.
- Invalid password submissions are rejected without replacing the existing password.
- Successful password resets clear the current session.

#### Automated Verification

RSpec request tests verify password reset requests, valid and invalid tokens, expired tokens, password validation, and successful password changes.

Additional Cucumber acceptance scenarios developed during the final quality cleanup verify password recovery workflows from the application interaction perspective.

See the [Testing and Quality Assurance Guide](testing-and-quality.md) for verification results and integration status.

### Password Recovery and Account Security

Password recovery allows registered users to securely regain access to their accounts through email-based reset links.

#### Architecture Components

- PasswordResetsController
- PasswordResetMailer
- User model
- Rails secure password and password reset token functionality
- Configured SMTP email provider

#### Password Recovery Flow

```mermaid
sequenceDiagram
    actor User
    participant Controller as PasswordResetsController
    participant Model as User Model
    participant Mailer as PasswordResetMailer
    participant SMTP as Email Provider

    User->>Controller: Submit password reset request
    Controller->>Model: Find registered email

    alt Registered email
        Controller->>Mailer: Generate password reset email
        Mailer->>SMTP: Deliver reset link
    end

    Controller-->>User: Generic confirmation response

    User->>Controller: Open password reset link
    Controller->>Model: Validate reset token

    alt Valid token
        Controller-->>User: Display password reset form
        User->>Controller: Submit new password
        Controller->>Model: Validate and save password
        Model-->>Controller: Password updated
        Controller-->>User: Redirect to login
    else Invalid or expired token
        Controller-->>User: Redirect to password recovery
    end
```

#### Security Design

- Passwords are stored as secure password digests rather than plaintext.
- Password reset tokens expire.
- Successfully changing a password invalidates the previously issued reset token.
- Generic reset-request responses prevent disclosure of whether an email address is registered.
- Password reset requests are rate-limited.
- Invalid password submissions are rejected without replacing the existing password.
- Successful password resets clear the current session.

#### Automated Verification

RSpec request tests verify password reset requests, valid and invalid tokens, expired tokens, password validation, and successful password changes.

Additional Cucumber acceptance scenarios developed during the final quality cleanup verify password recovery workflows from the application interaction perspective.

See the [Testing and Quality Assurance Guide](testing-and-quality.md) for verification results and integration status.

### Architectural Patterns and Design Rationale

Roommate OS combines the architectural conventions provided by Ruby on Rails with reusable application-level design patterns.

| Pattern | Application Example | Rationale |
|---|---|---|
| Model-View-Controller (MVC) | Rails models, controllers, and ERB views | Separates persistence, request handling, and presentation |
| Active Record | User, Household, Expense, Chore, Rule, and other domain models | Encapsulates relational persistence, associations, and validations |
| Service Object | BalanceCalculator, CalendarService, ExpenseAnalytics, HouseholdActivityLogger | Separates complex domain logic from controllers |
| Query Object | HouseholdActivityQuery | Centralizes activity history retrieval, filtering, and aggregation |
| Background Job | NotificationReminderJob and asynchronous mail delivery | Separates deferred processing from interactive requests |
| Database Transaction | Household deletion, resource booking, and activity logging | Preserves consistency when related operations must succeed together |
| Database Constraint | Reservation exclusion constraint, unique indexes, and foreign keys | Enforces critical data-integrity rules at the persistence layer |

#### Major Technology Choices

| Technology | Justification |
|---|---|
| Ruby on Rails | Provides an integrated MVC framework, routing, authentication support, database migrations, and testing conventions |
| PostgreSQL | Supports relational data integrity, transactions, indexing, and exclusion constraints |
| ERB | Enables server-rendered HTML using Rails application data |
| Stimulus | Adds targeted interactive behavior without requiring a separate frontend application |
| CSS | Supports consistent responsive styling and light/dark themes |
| Action Mailer | Provides structured email construction and delivery |
| Active Job | Provides a standardized interface for deferred processing |
| RSpec | Supports focused model, service, request, and integration verification |
| Cucumber | Supports executable acceptance scenarios linked to user-facing requirements |
| SimpleCov | Measures automated test coverage |
| RuboCop | Enforces consistent Ruby code quality and formatting |
| GitHub Actions | Automatically executes regression tests during integration |
| Heroku | Provides managed application hosting and PostgreSQL integration |

#### Overall Design Assessment

The architecture prioritizes maintainability, household-scoped security, consistent data management, and incremental feature development.

Server-rendered views reduce frontend complexity, while targeted JavaScript supports interactive features such as dialogs, notifications, calendar controls, and preference updates.

Reusable services and database constraints support separation of concerns and provide additional safeguards for complex household operations.

The architecture allows future functionality to be introduced through additional models, controllers, services, and views without requiring a complete redesign.


Cucumber scenarios cover successful deletion, unauthorized deletion,
and deletion by the final remaining household administrator.
