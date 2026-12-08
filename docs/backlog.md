## Product Backlog

**Product Goal:** Give roommates one shared place to run their household,
reducing confusion, forgotten responsibilities, and conflicts between roommates.

Items are listed in priority order. Detailed story sections follow.


| Priority | Item | Owner | Final Integration Status |
|---|---|---|---|
| 1 | US01 Household creation and invitations | Aditi Chidambara | Integrated; includes invitation security, member management, renaming, and deletion |
| 2 | US02 Shared expense management | Wyatt Soper | Integrated; includes expense splitting, recurring expenses, and balance calculations |
| 3 | US04 Chores and shared calendar (#11, #25, #40, #84, #85) | Aditya VSM / Dheeraj Sai Madhalam / Team | Integrated; includes chore completion, recurrence, calendar filters, and schedule imports |
| 4 | US06 Shared shopping list and supply tracking (#14, #45, #13, #112, #113, #114, #115, #116) | Purna Vasanth Repalle | Integrated; includes inventory ownership, inventory history, typed counts, bought quantities, and one-click invite links |
| 5 | US09 Household rules, House Hub & UI/UX (#18, #42, #43, #48, #49, #50, #67, #69, #70, #73) | Dheeraj Sai Madhalam | Integrated; includes voting, amendments, House Hub, Emergency Vault, and UI enhancements |
| 6 | US08 Household dashboard (#7, #17, #44) | Bhaumik Patel | Integrated; dashboard summaries and cross-module integrations implemented |
| 7 | Production deployment (#24) | Team | Deployed to Heroku; final release verification tracked separately |
| 8 | Bill tracking and payment management (#15, #16) | Team | Integrated; includes payment status, outstanding balances, and recurring bills |
| 9 | In-app notifications and email reminders (#19, #20) | Aditi Chidambara | In-app and email notification features integrated; scheduled reminder execution requires production verification |
| 10 | Expense analytics (#21) | Wyatt Soper | Integrated; includes spending charts, repayment summaries, and reporting periods |
| 11 | Activity audit logs (#22) | Team | Integrated through PR #104 |
| 12 | US10 Shared resource reservations (#90) | Bhaumik Patel | Integrated through PR #94; includes booking conflict prevention and calendar integration |

**Status interpretation:** Integrated indicates that the corresponding functionality is included in the main branch. Final completion under the project's Definition of Done additionally requires applicable testing, peer review, deployment, and production verification.

**Last Updated:** December 7, 2026.

### Production Deployment Status

Roommate OS has been deployed to Heroku.

**Application URL:** https://roommate-os-f05137c13f1c.herokuapp.com/

Deployment configuration and environment setup are documented in [Technical Setup and Deployment Guide](technical-setup.md).

Final production verification is still required after integrating the remaining pull requests. This includes checking authentication, household management, chores, expenses, inventory, calendar functionality, and household rules on the deployed application.

### US-10 — Resource reservations

**Owner:** Bhaumik Patel
**Tracking:** [Issue #90](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/90); estimate remains team-owned.
**Status:** Implemented in [PR #94](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94), ready for review. Full local verification passed against main `ad2d29a`: 667 RSpec examples and 210 Cucumber scenarios. The category filters from merged PR #65 are integrated and tested, and household deletion removes its resources and bookings without affecting other households. GitHub CI, peer review, and merge remain required before marking the complete story Done.

- Admins add household resources; members book slots and view who booked each resource.
- Overlapping bookings are rejected with conflict feedback; PostgreSQL also protects against simultaneous requests.
- Bookers/admins can edit or cancel bookings; household access and ownership are enforced.
- Reservations appear in the household/personal calendar with links and date-prefilled booking forms.
- Responsive booking UI, dark-mode styles, model/request/concurrency specs, and six acceptance scenarios are included.
- Category controls from merged PR #65 filter reservations across day, week, and month views, including overnight bookings. See [resource reservation implementation and verification](resource-reservations.md).

### Final sprint: Household Search

**Owner:** Bhaumik Patel. **Status:** Implemented and merged in [PR #78](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/78).
**Estimate:** To be agreed by the team.

As a roommate, I want to search for a household by name and enter its invitation
code so that I can find and join the correct household securely.

Acceptance criteria:
- Authenticated users can search by a partial name, ignoring case.
- Search shows up to 20 household names, excluding existing memberships, with
  clear empty results and a prompt to narrow broad searches.
- Selecting a result displays the household name and requires its matching code.
- Invalid codes retain the selection; another household's code cannot join it.
- Existing code-only joining and duplicate membership prevention remain available.
- Results do not disclose invitation codes, email addresses, or member details.

Coverage: `spec/requests/household_search_spec.rb` and
`features/household_search.feature`.

### US01 — Household Creation & Invitations

**Status:** Implemented and tested

#### Completed Functionality
- User registration, login, and logout
- Household creation with automatic membership
- Household roles with administrator-specific membership management permissions and household-scoped access controls
- Unique invitation code generation
- Joining households using invitation codes
- Duplicate membership prevention
- Membership-based household access restrictions
- Validation and error handling

#### Acceptance Testing

Six Cucumber scenarios have been implemented and passed:

1. Create a new household.
2. Join a household using a valid invitation code.
3. Reject an invalid invitation code.
4. Prevent duplicate household memberships.
5. Require authentication before joining a household.
6. Prevent non-members from accessing household details.

RSpec model and request tests also pass.


#### Future Improvements
- Rate limiting invitation code submissions
- Invitation expiration, if required
- Further accessibility and security testing

### US08 — Household Dashboard

**Owner:** Bhaumik Patel

**Story Points:** 22
- #7 Basic Dashboard Layout (8)
- #17 Dashboard Integration (8)
- #44 Clear Unpaid Balances and Payment Status on Dashboard (6)

**Current Status:** Implemented and integrated into `main`.

The household dashboard provides centralized summaries of household members, chores, expenses, outstanding balances, inventory alerts, household rules, and voting activity.

Subsequent integrations include chore completion tracking, recurring expense handling, House Hub navigation, notification access, and responsive interface improvements.

The historical implementation and verification records below document the development of the dashboard across multiple sprints.

#### Bhaumik's Completed Work

- [PR #29](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/29): household selection after login, member-only dashboard, actual member list, responsive layout, shared navigation, and explicit unavailable-module states.
- [PR #32](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/32): refined the US02 dashboard integration so a zero net balance with unpaid shares says **Payments pending** instead of **Settled up**; clarified net balances, improved payment-button labels, and added expense workflow coverage.
- [PR #33](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/33): added scheduled chores from today through seven days ahead, including recurring dates and current assignees; shows five dates with a total/overflow indication and links to chore management and calendar navigation.
- Resolved conflicts between household, expense, and calendar/chore modules;
  repaired duplicated recurring chore dates and role migration compatibility;
  retained household scoping and module authorization.
- Added request, service, and executable acceptance coverage for dashboard
  navigation, household isolation, calendar workflows, authorization, and refresh
  after changes. Essential dashboard flows use server-rendered links/forms.

#### Current Integration and Ownership

- US01 supplies authentication, households, and memberships. US02's expense
  module and original dashboard balances were supplied through PR #31; the
  dashboard displays pending shares, decimal balances, and bills due within
  five days or already overdue, with actions for the user's own payments.
- Aditya's PR #27 supplies calendar/chore models and management pages; US08
  uses its `CalendarService` instead of creating duplicate scheduling models.
- The teammate-owned US06 PRs #35 and #38 supply inventory and its dashboard
  card: household item counts and up to five items at or below their per-item
  low-stock threshold.
- Household rules and pending voting activity are integrated through the dashboard's House Hub summary and navigation.
- Completed chore occurrences are excluded from upcoming responsibilities through the chore completion integration.

#### Verification Evidence

PR #33's resolved revision `a680b37` passed 163 RSpec examples and 59 Cucumber
scenarios / 310 steps locally. Line coverage was 94.47% RSpec, 90.52% Cucumber,
and 95.92% combined; RuboCop inspected 62 files with zero offenses. GitHub CI
also passed. These results describe that integration revision, not a new test
run including the later US09/US06 merges or a production deployment.

See [verification details](us08/us08-integration-verification.md) and the
[US08 design](design.md#us08-household-dashboard-design).

#### Remaining Acceptance and Delivery Work

- Connect proposed household rules that the current user has not voted on to
  the voting card and household-scoped rules pages.
- Add unfinished/overdue chore summaries once US04 supplies completion state,
  including completion of individual recurring occurrences. Scheduled dates
  alone do not establish whether a chore is unfinished.
- Verify final combined coverage/lint and mobile/desktop behavior after module
  integration, and retain production deployment and demonstration evidence.
- Reconcile the closed [#17 integration issue](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/17) with these remaining criteria by reopening it or creating linked follow-up tasks. [#7](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/7) records the completed foundation.

The [integration guide](us08/us08-integration.md) records PR #33's scope; the
dated status above accounts for the subsequent inventory and voting merges.


### US02 — Shared Expense Management

**Status:** Implemented and tested

#### Completed Functionality
- Create expenses with title, description, amount, and date
- Equal split among all household members or a selected subset
- Custom percentage split with a 100% total check
- Exact-cent splitting, with leftover cents distributed so shares always sum to the expense total
- Expense and split saved together in a transaction, so an invalid split leaves no orphaned expense
- Participants limited to household members, so tampered user ids are ignored
- Per-member payment status (pending/paid), with members able to mark only their own portion as paid
- Expense detail page showing the full split, who has paid, and when
- Household balance summary showing amounts owed to you, amounts you owe, and the net balance
- Membership-based access restrictions on all expense actions
- Form that works without JavaScript, with a live percentage total as an enhancement

#### Acceptance Testing

Eight Cucumber scenarios have been implemented:

1. Create an expense with an equal split.
2. Create an expense with a custom split.
3. Split an expense between selected members only.
4. Reject a custom split that does not total 100 percent.
5. Mark a payment as complete.
6. Reject a negative expense amount.
7. Require login to create an expense.
8. Calculate precise decimal splits.

RSpec model, controller, and `BalanceCalculator` service tests cover split rounding, member scoping, validation failures, rollback, authorization, and balance calculations per household and combined.

#### Future Improvements
- Outstanding balances page (route exists, action not yet built)
- Combined balance across all households on the dashboard
- Person-by-person settlement (who owes whom)
- Uniqueness validation and database index for one participant per expense
- Browser-driven test for the login redirect scenario
- Pagination and filtering of the expense list

### US09 — Household Rules and Agreements

**Owner:** Dheeraj Sai Madhalam

**Story Points:** 50 total (22 Sprint 2 + 28 Sprint 3–4)
- **Sprint 2 (22):**
  - #18 Household Rules/Agreements – Core Backend Engine, Multi-Table Schema & Voting API (8)
  - #42 Household Rules/Agreements – Frontend Design System, Dashboard Module Integration (6)
  - #43 Product Ideation, System Architecture & Application Design Specification (8) — see [architecture diagrams and UI/UX mockups](us09/README.md)
- **Sprint 3 & 4 (28):**
  - #67 Dashboard and Home Page Frontend Design and Implementation (6)
  - #49 Househub, vault and info (5)
  - #84 Integrate class schedule to the calendar (5)
  - #85 Add daily, weekly calendar views and update calendar time blocks (3)
  - #73 Dark Mode and Light mode for the Website (3)
  - #48 Implement profile photo for the users (2)
  - #69 Modern animated flash notifications (2)
  - #50 Link Household rules section to dashboard (1)
  - #70 Mobile navigation responsive fixes (1)

**Status:** Implemented and merged ([PR #34](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/34), [PR #59](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/59), [PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68), [PR #74](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/74), [PR #86](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/86), [PR #93](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/93); Issues [#18](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/18), [#42](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/42), [#43](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/43), [#48](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/48), [#49](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/49), [#50](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/50), [#67](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/67), [#69](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/69), [#70](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/70), [#73](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/73), [#84](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/84), [#85](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/85))

#### Completed Functionality
- Propose household rules with category tags (`General`, `Noise & Quiet Hours`, `Guests & Visitors`, `Cleanliness & Chores`, `Shared Spaces`, `Food & Kitchen`), title, and description.
- Democratic voting mechanism with dynamically computed majority threshold: $\lfloor \frac{\text{household members}}{2} \rfloor + 1$.
- Automatic casting of the proposer's vote as `approve` on proposal creation.
- Real-time vote tallies and automatic status transitions (`proposed` $\to$ `approved` or `rejected`).
- One-vote-per-member enforcement with unique database index constraint on `[:rule_id, :user_id]`.
- Prominent display of active, approved house rules at the top of the household rules hub.
- Amendment workflow allowing roommates to propose changes to approved rules with explicit rationales.
- Atomic amendment resolution: upon majority approval, the parent rule's active agreement is updated and a new version is recorded in the revision history. If rejected, the active agreement remains unaffected.
- Full chronological revision history (`RuleRevision`) tracking versions, proposers, timestamps, and amendment reasons.
- Dynamic member departure handling: when a roommate leaves the household (`HouseholdMembership` is destroyed), their pending votes on active proposals are discarded, the majority threshold is updated, and open proposals are automatically re-evaluated.
- Strict session authentication (`require_login`) and household membership scoping (`check_membership`), ensuring private and isolated household governance.
- Server-rendered interface styled in full consistency with the Roommate OS Dashboard design system (`.dashboard-shell`, `.dashboard-card`, `.dashboard-overview`, `.dashboard-button`), completely functional without JavaScript.

#### Acceptance Testing

Eight Cucumber scenarios have been implemented and verified in `features/household_rules.feature`:

1. Member proposes a new household rule.
2. Reject proposing a rule with missing details.
3. Voting mechanism approves rule with majority threshold.
4. Voting mechanism rejects rule when majority opposes.
5. Prevent duplicate voting on the same proposal.
6. Propose an amendment to an approved rule.
7. Approve an amendment and track revision history.
8. Prevent non-members from viewing household rules.

Comprehensive RSpec model and request tests (`spec/models/rule_spec.rb`, `spec/models/rule_vote_spec.rb`, `spec/models/rule_revision_spec.rb`, `spec/requests/rules_spec.rb`) cover validations, odd and even household majority math, tie-breaking, departure re-evaluation hooks, amendment validations, cascading deletes, and multi-tenant security isolation.

#### Sprint 3 & 4 Extensions Completed (Dheeraj Sai Madhalam)
- **House Hub, Emergency Vault & Dashboard Integration (`#49`, `#50` — PR #59, PR #68):** Connected House Hub Card `04` on the dashboard to active rule counts and open votes awaiting the user; added shared vault storage (`wifi_ssid`, `wifi_password`, `trash_pickup`, `landlord_hotline`, `apartment_name`, `mailing_address`, `map_link`) with admin-only editing (`PATCH /households/:id/rules/vault`), show/hide & copy actions, and embedded map + Google/Apple Maps links (`features/household_rules_security.feature`, `spec/requests/rules_spec.rb`).
- **Customizable Profile Avatars (`#48` — PR #68):** Added `users.avatar_key`, `ProfilesController#update`, and avatar picker modal supporting initials, 12 emoji presets, and Gravatar (`spec/requests/profiles_spec.rb`).
- **Dashboard UI/UX Redesign, Sticky Topbar, Flash Toasts & Light/Dark Theme (`#67`, `#69`, `#70`, `#73` — PR #59, PR #68, PR #74, PR #86):** Replaced the redundant sidebar with a universal sticky top navigation bar, equalized dashboard card heights, added responsive mobile nav fixes, added animated auto-dismissing flash toast notifications (`flash_toast_controller.js`), and added light-by-default / dark-mode theme support (`dark_theme.css`, `theme_controller.js`, `spec/requests/theme_spec.rb`).
- **Calendar `.ics` Schedule Upload, Multi-Timescale Views & Timezone Fix (`#84`, `#85` — PR #86, PR #93):** Added Day (`Today`), `1 Week`, and `Month` calendar views with 24-hour scrollable grid, overlapping event layout, browser local-timezone current-time line (`calendar_scroll_controller.js`), privacy-preserving `.ics` parsing (`IcsScheduleParser`, `ClassSchedule`, `ClassSchedulesController`) with DST-aware timezone handling and 5 MB / transactional rollback validation, and persistent **Imported Schedules** toggle (`class_toggle_controller.js`). Verified with `features/class_schedule.feature` (24 scenarios), `spec/services/ics_schedule_parser_spec.rb`, `spec/models/class_schedule_spec.rb`, `spec/requests/class_schedules_spec.rb`, `spec/requests/calendar_class_schedules_spec.rb`, and `spec/requests/calendar_timescale_views_spec.rb`.

#### Future Improvements
- Optional voting deadlines/expiration for open proposals (e.g., auto-closing after 7 days).
- Email and in-app notifications when a new proposal or amendment is submitted.


### US06 — Shared Shopping List and Supply Tracking

**Owner:** Vasanth

**Story Points:** 50 total (22 Sprint 2 + 28 Sprint 3–4)
- **Sprint 2 (22):**
  - #14 Inventory Management Layout (8)
  - #45 Inventory Management Integration and Backend Wiring (8)
  - #13 Shared Shopping Lists (6)
- **Sprint 3 & 4 (28):**
  - #114 Inventory Item History (8)
  - #112 Room Management and One-Click Invite Links (6)
  - #115 Shopping List: Bought Quantity and Restock (6)
  - #113 Inventory Item Owner (4)
  - #116 Inventory: Type a Count Directly (4)

**Status:** Implemented and merged ([PR #35](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/35), [PR #38](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/38), [PR #75](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/75), [PR #76](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/76), [PR #77](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/77), [PR #107](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/107), [PR #109](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/109); Issues [#13](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/13), [#14](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/14), [#45](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/45), [#112](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/112), [#113](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/113), [#114](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/114), [#115](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/115), [#116](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/116))

#### Completed Functionality — Supply Tracking (#14)
- Inventory organized into five rooms: Living room, Kitchen, Bedroom, Bathroom, and Patio
- Default items for each room, created once per household; deleted defaults are not re-created
- Add, edit, and delete items with a name and count
- Quick +/− buttons that keep counts between 0 and 9,999
- Per-item low-stock threshold; items at or below it are flagged as **Low stock** or **Out of stock**
- Duplicate names rejected within a room (case-insensitive), backed by a unique database index
- Dashboard inventory card links to the inventory and lists up to five low-stock items (US08)

#### Completed Functionality — Shopping List (#13)
- Shopping list button at the top right of the inventory page, showing the number of items to buy
- Pop-up list that works without JavaScript
- Items added with name, quantity, priority (high, normal, low), and category (Groceries, Cleaning, Toiletries, Household, Other)
- Every roommate sees the same list; each item shows who added it, with high-priority items first
- Low-stock supplies are suggested under **Running low** and can be added in one click
- Checking an item off as bought removes it from the active list, records who bought it and when, and restocks the linked supply
- **Recently bought** shows the household's purchase history
- An item can be on the list only once until it is bought
- Household-scoped access; non-members and other households' items return 404

#### Completed Functionality — Sprint 3 & 4 (#112–#116)
- **Room management and invite links (#112):** each household on **My Households** shows its member count and your role; admins can copy a one-click invite link that previews the household and pre-fills the code; after logging in, users return to the page they were trying to open
- **Item owner (#113):** an optional owner on each item, with household member names suggested; items without one show **Shared**
- **Item history (#114):** every item added, updated, removed, or restocked is logged with who, when, and what changed; the full history page filters by room, and quick +/− clicks within five minutes are merged into one entry
- **Bought quantity (#115):** the buyer enters how many were actually bought, and that amount restocks the inventory; a typed shopping item links to the inventory item with the same name
- **Type a count (#116):** the count between the +/− buttons can be typed directly and saved
- **Inventory tab:** the top navigation links to the inventory and stays highlighted on the inventory, history, and shopping list pages

#### Acceptance Testing

Twenty Cucumber scenarios cover the inventory and shopping list, and two more cover invite links and member counts:

1. Open the inventory from the top navigation.
2. Choose a room to see its default items.
3. Add an item with a count.
4. Add an item with an owner.
5. Reject a duplicate item in the same room.
6. Edit an item.
7. Delete an item.
8. An item that runs out shows on the dashboard.
9. An item at its low-stock threshold shows on the dashboard.
10. See who changed items in the history.
11. Type a new count instead of clicking plus many times.
12. Non-members cannot see the inventory.
13. Adding an item without selecting a room or with an invalid count change.
14. Open the shopping list from the inventory page.
15. Add an item to the shopping list.
16. Reject an item that is already on the list.
17. A low-stock item is suggested and restocked when bought.
18. Record how many were actually bought.
19. A typed item restocks the matching inventory item.
20. Remove an item from the shopping list.
21. Join a household from a shared invite link.
22. See member counts on my households.

RSpec model and request tests cover validations, thresholds, default items, count limits, owners, history logging, typed counts, bought quantities, priorities and categories, purchases and restocking, invite links, authorization, household isolation, and the dashboard card.

#### Verification Evidence

After the Sprint 3 & 4 stories were merged (December 7, 2026), the full suite
passed 687 RSpec examples and 219 Cucumber scenarios / 1,133 steps locally.
Line coverage was 95.88% RSpec, 90.58% Cucumber, and 97.48% combined; the
inventory, history, and shopping list models and controllers have 100%
combined line coverage. RuboCop inspected 239 files with zero offenses.
Brakeman reported two warnings: a weak-confidence HEAD/GET note on saving the
return page after login (harmless, since HEAD requests render nothing) and one
outside US06.

#### Future Improvements
- Editing items already on the shopping list
- Custom rooms and categories
- Shopping list count on the dashboard


### US04 — Chores and Shared Calendar

**Owner:** Aditya VSM

**Story Points:** 23
- [#11](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/11) Chore Creation & Assignment (8)
- [#25](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/25) Chore Completion Tracking (7)
- [#40](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/40) Calendar Integration and Connectivity with Chores and Expense Due Dates (8)

**Status:** Chore creation, assignment, and the shared calendar are merged
(PR #27). Chore completion tracking (#25) and expense due dates on the calendar
(#40) are not yet on `main`.

#### Completed Functionality
- Create chores with a title, optional description, and optional due date and time
- Assign each chore to one or more household members
- Repeat chores daily, weekly, or monthly
- Household admins and chore creators can edit or delete chores
- Personal month calendar at `/calendar` showing events and chores across all of the user's households
- Household events JSON API with attendees, recurrence, and edits or cancellations of single occurrences
- Household calendar JSON feed that combines events and chores
- Household-scoped access for chores, events, and the calendar

#### Acceptance Testing

Seven Cucumber scenarios in `features/calendar_integration.feature` have been implemented and passed:

1. A single event can be created, listed, edited, and deleted.
2. A moved recurring event appears at its destination date.
3. Event permissions distinguish creators, admins, and other members.
4. Invalid event data is rejected without saving.
5. Calendar range and member filters reject invalid requests.
6. Invalid mutations preserve the stored event.
7. Invalid single-event changes preserve the stored event.

RSpec service and request tests (`calendar_service_spec`, `chore_recurrence_spec`,
`calendars_spec`, `events_spec`, `calendar_integration_spec`) cover recurrence
expansion, occurrence exceptions, validation, authorization, and household isolation.

See the [chores user guide](us04/chores-user-guide.md) and the
[calendar](us04/api/calendar.md) and [chores](us04/api/chores.md) API references.

#### Remaining Work
- Mark chores complete and keep completion history (#25)
- Show expense due dates on the shared calendar (#40)

### Issue #22 — Household Activity Audit Logs

Status: Implemented; automated tests passing; pending review.

Implementation:
- Centralized household activity model and logging service.
- Integrated chores, expenses, rules, membership, shopping,
  and household information changes.
- Reused existing inventory activity history from PR #77.
- Added an Activity History button and modal in House Hub.
- Implemented search, category filtering, and pagination.
- Restricted history access to current household members.
- Added RSpec and Cucumber tests.
- Updated user-facing and technical documentation.

Testing:
- RSpec: 570 examples, 0 failures.
- Cucumber: 190 scenarios, 995 steps, all passed.
- RSpec line coverage: 95.55%.
- RSpec branch coverage: 80.66%.
- Cucumber line coverage: 90.41%.
- Cucumber branch coverage: 71.84%.
- Combined line coverage: 97.38%.
- Combined branch coverage: 84.70%.
- Audit integrity tests: all 7 passed.

Deployment requires a database migration.

### US-01 Extension — Rename Household

**Status:** Implemented and merged into `main` through [PR #104](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/104).

Household administrators can rename existing households through the Edit Vault & Info interface without affecting associated memberships, invitation codes, or household records.

Name changes are recorded in the centralized household activity history.

Testing:
- RSpec: 580 examples, 0 failures.
- Cucumber: 193 scenarios, 1005 steps, all passed.
- RSpec line coverage: 95.60%.
- RSpec branch coverage: 80.99%.
- Cucumber line coverage: 90.47%.
- Cucumber branch coverage: 72.22%.

No additional database migrations or deployment configuration required.

### Household Activity History and Rename — Integration

The activity audit logs and household rename features have been
combined into a single feature branch based on the updated main.

Final integration testing:
- RSpec: 594 examples, 0 failures.
- Cucumber: 193 scenarios, 1005 steps, all passed.
- RSpec line coverage: 95.90%.
- RSpec branch coverage: 81.77%.
- Cucumber line coverage: 90.49%.
- Cucumber branch coverage: 72.17%.
- Combined line coverage: 97.72%.
- Combined branch coverage: 85.78%.

Both features passed regression testing alongside the calendar
category filters introduced in PR #65.
### Notification Settings Model Enhancement

- Related issues: #19 (In-app notifications) and #20 (Email notifications).
- Status: Implemented and automated tests passing; pending PR review.
- Removed the email notification settings link from the home page.
- Added notification settings to the existing household notification panel.
- Implemented a modal consistent with the profile avatar picker.
- Added asynchronous preference saving without page navigation.
- Preserved account-wide email preferences and existing in-app notifications.
- Added request specs and Cucumber acceptance scenarios.
- Updated user guide and system design documentation.

Testing results:
- RSpec: 548 examples, 0 failures.
- Cucumber: 189 scenarios, 990 steps, all passed.
- RSpec line coverage: 95.30%.
- RSpec branch coverage: 80.76%.
- Cucumber line coverage: 90.26%.
- Cucumber branch coverage: 72.35%.
- Combined line coverage: 97.26%.
- Combined branch coverage: 84.96%.
- Targeted RuboCop: 3 files inspected, 0 offenses.

No additional migrations or deployment configuration required.
### US01 Extension — Household Deletion

**Owner:** Aditi Chidambara

**Status:** Implemented and merged into `main` through [PR #95](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/95) on December 4, 2026.

The implementation provides administrator-only household deletion, confirmation warnings, transactional cleanup of household-specific records, and preservation of unrelated households and user accounts.

Production availability and deletion behavior are subject to final release verification.

#### Completed Functionality

- Admin-only permanent household deletion.
- Membership-scoped authorization.
- Danger Zone section in the House Hub.
- Confirmation warning before deletion.
- Transactional deletion of household-specific data.
- Preservation of user accounts and unrelated households.
- Invalidation of the deleted household's invitation code.
- Success and error feedback.

#### Verification Evidence

Full local regression suite on December 4, 2026:

- RSpec: 554 examples, 0 failures.
- Cucumber: 187 scenarios and 982 steps, all passed.
- RSpec line coverage: 95.44%.
- RSpec branch coverage: 80.86%.
- Cucumber line coverage: 90.40%.
- Cucumber branch coverage: 72.49%.

Repository-wide RuboCop reported 58 formatting offenses
outside the household deletion files.

Source-code integration is complete. Final production verification is tracked separately.

Combined coverage results:
- Combined line coverage: 97.39% (2244/2304 lines).
- Combined branch coverage: 85.04% (671/789 branches).
- All required line coverage thresholds have been satisfied.

---

## Final Backlog Assessment

The four development sprints delivered the core Roommate OS household management application and additional usability-driven improvements.

### Delivered Functionality

- Account registration, authentication, and password recovery.
- Household creation, search, invitations, and member management.
- Household security, administrator reassignment, renaming, and deletion.
- Chore creation, assignment, recurrence, and completion tracking.
- Shared expenses, payment tracking, recurring bills, and analytics.
- Personal and household calendar coordination.
- Inventory management, ownership, history, and shopping lists.
- Household rules, voting, amendments, and Emergency Vault.
- Shared resource reservations with conflict prevention.
- In-app notifications and configurable email preferences.
- Centralized household activity history.
- Responsive interface improvements, avatars, and light/dark themes.

### Remaining and Future Scope

| Item | Current Status |
|---|---|
| US-011 External Calendar Integration | Partially implemented through `.ics` schedule import; full external synchronization remains future work |
| US-012 Guest Management | Dedicated guest management workflow remains future work |
| US-013 Household Rules and Agreements | Covered by the implemented US-09 rules and agreements functionality |
| US-014 Shared Document Storage | Future work; the Emergency Vault does not provide general document upload and version management |
| Recurring resource reservations | Future enhancement |
| External payment processing | Outside the current expense tracking implementation |
| Scheduled reminder operations | Reminder service implemented; production scheduling and execution require verification |

### Final Quality Evidence

Local regression verification following the final quality cleanup recorded:

- 667 passing RSpec examples.
- 215 passing Cucumber scenarios.
- 1,107 passing Cucumber steps.
- 95.85% RSpec line coverage.
- 90.71% Cucumber line coverage.
- 97.46% combined line coverage.
- Zero RuboCop offenses across 238 inspected files.

These results describe the locally tested quality cleanup revision. Integration and production verification are documented separately.

See the [Testing and Quality Assurance Guide](testing-and-quality.md) for detailed results.

### Project Tracking and Evidence

- [GitHub Project Board](https://github.com/orgs/tamu-edu-students/projects/203)
- [GitHub Issues](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues)
- [Pull Requests](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pulls)
- [GitHub Actions](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions)
- [User Stories](user_stories.md)
- [Sprint Documentation](sprint_docs/)

**Last Updated:** December 7, 2026.
