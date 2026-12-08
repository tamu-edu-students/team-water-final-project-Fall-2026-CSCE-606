# User Stories - Roommate OS

## US-01: Create household and invite roommates
**As a** user, **so that** everyone can collaborate in a shared living space, **I want to** create a household and invite roommates.

**Timeline:** Sprint 2 (October 25 – October 31, 2026)

**Acceptance criteria**
- Given I am logged in, when I submit a household name, then the household is created and I am its first member.
- Given a household exists, when I share its invitation code, then a roommate who enters the code is added to the household.
- Given an invitation code is invalid or I already belong to the household, when I enter it, then an error message is shown and no one is added.

---

### US-01 Extension: Delete a Household

**As a** household administrator,
**so that** households that are no longer needed can be removed,
**I want to** permanently delete a household and its associated data.

**Acceptance Criteria:**
- Given I am a current household administrator, when I confirm
  household deletion, then the household is permanently removed.
- Given I am a regular member or non-member, when I attempt to
  delete the household, then the request is rejected.
- Given a household contains associated records, when it is deleted,
  then its household-specific records are removed.
- Given a household is deleted, then user accounts, unrelated
  households, and private personal data remain unaffected.
- Given a household is deleted, then its invitation code
  is no longer valid.

**Implementation Status:** Implemented and merged into `main` through [PR #95 — Admin-Only Household Deletion](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/95).

The implementation includes administrator authorization, confirmation warnings, transactional deletion of household-specific records, and automated tests for preservation of unrelated household and user data.

---

## US-02: Record and split shared expenses
**As a** roommate, **so that** household finances remain transparent, **I want to** record shared expenses, split bills equally or by custom amounts, and track outstanding balances.

**Timeline:** Sprint 2 (October 25 – October 31, 2026)

**Acceptance criteria**
- Given I enter an expense with an amount and payer, when I choose an equal split, then each roommate's share is calculated automatically.
- Given I choose a custom split, when the amounts do not sum to the total, then the expense is rejected with a validation message.
- Given expenses exist, when I open the balances view, then I see what each roommate owes or is owed.

---

## US-03: Mark bill portion as paid
**As a** roommate, **so that** the household can track outstanding payments, **I want to** mark my portion of a bill as paid.

**Timeline:** Sprint 2 (October 25 – October 31, 2026)

**Acceptance criteria**
- Given I have an unpaid share, when I mark it paid, then its status updates and my outstanding balance decreases by that amount.
- Given a share is already paid, when I view it, then the mark-as-paid option is disabled.

---

## US-04: Create, assign, and schedule chores
**As a** household member, **I want to** create and assign chores to myself or other household members **so that** household responsibilities are clearly distributed and tracked.

**Issue:** [#11 — Chore Creation & Assignment](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/11)

**Story Points:** 8

**Timeline:** Sprint 2 (October 25 – October 31, 2026)

**Acceptance criteria**
- Given I create a chore, when I set an assignee and a recurrence (e.g. weekly), then it appears on the assignee's list for each occurrence.
- Given a recurring chore, when I open the calendar, then each occurrence appears on its date.
- Given a chore has no assignee, when I save it, then a validation error is shown.

---

## US-05: Complete a chore
**As a** household member, **I want to** track and update the completion status of my assigned chores **so that** I can monitor my responsibilities and keep other household members informed about completed tasks.

**Issue:** [#25 — Chore Completion Tracking](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/25)

**Story Points:** 7

**Timeline:** Initially planned for Sprint 3; implemented in PR #83 (November 29, 2026).

**Implementation Status:** Implemented and merged into `main` through [PR #83 — Chore Completion Tracking](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/83).

The implementation supports completion tracking, recurring occurrence handling, completion history, duplicate prevention, authorization checks, and completion-aware dashboard and calendar integration.

**Acceptance Criteria:**
- Given a chore is assigned to me, when I mark its current occurrence as complete, then the completion is recorded and visible in the household's completion history.
- Given a chore has already been completed for an occurrence, when I attempt to complete it again, then a duplicate completion is prevented.
- Given a recurring chore occurrence is completed, when a future occurrence becomes due, then the future occurrence remains available.
- Given I am not authorized to complete a chore, when I attempt to mark it complete, then the action is rejected.
- Given an occurrence is completed, when I view the household calendar or dashboard, then that completed occurrence is excluded from upcoming responsibilities.

**Implementation:** [PR #83 — Chore Completion Tracking](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/83)

---

### US-04 Extension: Shared calendar for chores and expense due dates
**As a** household member, **I want to** view my assigned chores and upcoming expense due dates in a shared household calendar **so that** I can manage my responsibilities, track deadlines, and avoid missing important tasks or payments.

**Issue:** [#40 — Calendar Integration and Connectivity with Chores and Expense Due Dates](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/40)

**Story Points:** 8

---

## US-06: Shared shopping list and supply tracking
**As a** roommate, **so that** we can coordinate purchases and avoid running out of necessities, **I want to** maintain a shared shopping list and track essential household supplies.

**Timeline:** Sprint 2 (October 25 – October 31, 2026); extensions in Sprint 3 & 4 (November 23 – December 7, 2026).

**Story Points:** 50 (22 Sprint 2 + 28 Sprint 3 & 4)

**Implementation Status:** Implemented and merged in [PR #35](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/35), [PR #38](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/38), [PR #75](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/75), [PR #76](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/76), [PR #77](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/77), [PR #107](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/107), and [PR #109](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/109) (Issues #13, #14, #45, #112, #113, #114, #115, #116).

**Acceptance criteria**
- Given I add an item to the list, when any roommate opens it, then the item is visible to them.
- Given a tracked supply falls to or below its set threshold, when inventory is updated, then it is flagged as low and can be added to the list.
- Given an item is purchased, when I check it off, then it is removed from the active list.

### Sprint 3 & 4 Inventory, Shopping & Household Enhancements (Issues #112, #113, #114, #115, #116)

- **Room Management and One-Click Invite Links (#112, [PR #75](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/75)):** My Households shows member counts and roles, admins copy a one-click invite link, and users return to the page they wanted after logging in.
- **Inventory Item Owner (#113, [PR #76](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/76)):** Items can have an owner; items without one show **Shared**.
- **Inventory Item History (#114, [PR #77](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/77)):** A history page lists every item added, updated, removed, or restocked, with who and when, filterable by room.
- **Bought Quantity and Restock (#115, [PR #107](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/107)):** The buyer enters how many were bought, and that amount restocks the inventory.
- **Type a Count Directly (#116, [PR #109](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/109)):** The item count can be typed and saved instead of clicking +/− many times.

---

## US-07: Track bills and receive reminders
**As a** roommate, **so that** payments are made on time, **I want to** track upcoming and recurring bills and receive reminders.

**Timeline:** Sprint 3 (planned)

**Acceptance criteria**
- Given a bill has a due date and recurrence, when I save it, then future occurrences are scheduled automatically.
- Given a bill is due within the reminder window (e.g. 3 days), when the window begins, then roommates with unpaid shares are notified.
- Given a bill is paid in full, when the reminder job runs, then no reminder is sent.

**Implementation Status:** Bill tracking, outstanding payment status, notification preferences, and in-app reminder functionality are implemented in the main application.

In-app notifications are integrated through [PR #81](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/81).

The reminder service supports notifications for upcoming assigned chores and unpaid bills. Automatic scheduled reminder execution depends on production job configuration.

Email notification preferences are accessible through the household notification panel following [PR #99](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/99).

Final verification of scheduled reminder delivery must be performed against the production environment.
---

## US-08: Household dashboard
**As a** roommate, **so that** I can quickly understand what requires my attention, **I want to** see a dashboard showing chores, bills, inventory alerts, and votes.

**Timeline:** Sprint 2 (October 25 – October 31, 2026)

**Acceptance criteria**
- Given I log in, when the dashboard loads, then it shows my open chores, unpaid bills, low-stock alerts, and open votes.
- Given I have nothing pending in a category, when the dashboard loads, then that section shows an empty-state message.

**Implementation Status:** The household dashboard and associated module integrations are included in `main`.

The dashboard provides summaries of household members, chores, expenses, outstanding balances, inventory alerts, and household rules.

Chore completion integration was merged through [PR #83](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/83).

House Hub integration provides access to household agreements, voting activity, and shared household information.

Final production verification is tracked separately from source-code integration.

---

## US-09: Propose and vote on household rules
**As a** roommate, **so that** household expectations can be discussed clearly, **I want to** propose and vote on a household rule.

**Timeline:** Sprint 2 (October 25 – October 31, 2026); House Hub & Emergency Vault extensions in Sprint 3 (November 2026).

**Implementation Status:** Implemented and merged in [PR #34](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/34), [PR #59](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/59), and [PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68) (Issues #18, #42, #43, #49, #50). Includes rule proposals, democratic majority voting, amendments with revision history, dashboard House Hub card integration, and the shared Household Info & Emergency Vault with residence map links. See [US09 Architecture & UI/UX Mockups](us09/README.md) for Story #43 design artifacts.

**Acceptance criteria**
- Given I submit a rule proposal, when it is saved, then all roommates can see it and vote.
- Given I have already voted, when I try to vote again, then my vote is not counted twice.
- Given all roommates have voted or the voting period ends, when results are tallied, then the outcome is shown as accepted or rejected.

---

### Sprint 3 & 4 Calendar, Profile & Theme Enhancements (Issues #48, #67, #69, #70, #73, #84, #85)

- **Calendar Multi-Timescale Views & `.ics` Schedule Upload ([PR #86](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/86), [PR #93](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/93)):** Implemented **Today (Day)**, **1 Week**, and **Month** calendar views, browser local-timezone current-time indicator, privacy-preserving `.ics` schedule upload (with DST-preserving `TZID`, `DAILY`/`WEEKLY` + `INTERVAL`, 5 MB limit, and transactional validation), and the persistent **Imported Schedules** toggle.
- **Customizable Profile Avatars ([PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68)):** Users can select Initials, 12 curated Emoji Presets, or Gravatar from the avatar modal (`PATCH /profile`).
- **Light/Dark Theme & Responsive UI ([PR #59](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/59), [PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68), [PR #74](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/74), [PR #86](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/86)):** Added Light Mode (default) and Dark Mode toggle across all pages, universal sticky topbar navigation, responsive mobile fixes, and animated flash toast notifications.

---

## US-10: View reservations and unavailable-slot feedback
**As a** roommate, **so that** I can plan around other roommates' bookings, **I want to** view existing reservations and receive clear feedback when a time slot is unavailable.

**Timeline:** Sprint 3 (planned)

**Acceptance criteria**
- Given reservations exist, when I open the reservations view, then I see each booked slot and who reserved it.
- Given I request a slot that overlaps an existing reservation, when I submit, then the booking is rejected with a message naming the conflict.
- Given I request an open slot, when I submit, then the reservation is created.


**Implementation Owner:** Bhaumik Patel.

**Implementation Status:** Implemented and merged into `main` through [PR #94 — Shared Resource Reservations](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94).

The implementation includes:

- Administrator-only resource creation.
- Household resource reservation listings.
- Booking creation and unavailable-slot feedback.
- Owner and administrator reservation modification and cancellation.
- Database-enforced overlap prevention.
- Calendar integration and category filtering.
- Automated model, request, concurrency, and acceptance tests.

**Tracking Issue:** [Issue #90](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/issues/90).

**Technical Documentation:** [Resource Reservations](resource-reservations.md).

Story points are maintained through the team's agreed project tracking process.

---

# Additional stories (stretch)

## US-011: External Calendar Integration
**As a** roommate  
**I want to** sync household events with my personal calendar  
**So that** I can manage all commitments in one place  

**Story Points:** 5

**Acceptance Criteria:**
- iCal feed generation for chores and bills
- Google Calendar integration via API
- Selective sync options (chores, bills, or both)
- Real-time updates to external calendars
- Color coding for different event types
- Timezone handling for all members

**Implementation Status:** Partially implemented. Roommate OS supports `.ics` schedule imports, privacy-preserving busy-time storage, calendar visibility controls, and day/week/month views. Full external calendar synchronization remains future work.
---

## US-012: Guest Management
**As a** roommate  
**I want to** notify others when I'm having guests over  
**So that** everyone can plan accordingly  

**Acceptance Criteria:**
- Guest visits can be scheduled with date/time
- Number of guests specified
- Other members receive notifications
- Recurring guest schedules supported
- Guest parking information shareable

---

## US-013: Household Rules and Agreements
**As a** roommate  
**I want to** propose and vote on household rules  
**So that** expectations are clear and agreed upon  

**Acceptance Criteria:**
- Rules can be proposed by any member
- Voting mechanism with majority threshold
- Approved rules displayed prominently
- Amendment process available
- History of rule changes tracked

**Implementation Status:** Covered by the implemented US-09 functionality, including rule proposals, majority voting, approved agreements, amendments, and revision history.
---

## US-014: Shared Document Storage
**As a** roommate  
**I want to** store and access important household documents  
**So that** everyone has access to necessary information  

**Acceptance Criteria:**
- Secure document upload (PDF, images)
- Categories for organization (lease, utilities, etc.)
- Version control for updated documents
- Access permissions by role
- Maximum file size limits enforced

**Implementation Status:** Future work. Roommate OS provides an Emergency Vault for shared household information, but general document uploads, document categorization, and document version management have not been implemented as part of this story.
---
### Additional Integrated Enhancements

The final application also includes enhancements introduced through usability feedback, development reviews, and subsequent backlog refinement:

- Password recovery.
- Household search by name.
- Household administrator security and membership management.
- Household renaming and deletion.
- Predefined chore templates and duplicate detection.
- Recurring expenses and expense analytics.
- Calendar category filtering and schedule imports.
- Inventory ownership and activity history.
- In-app notifications and email preferences.
- Centralized household activity history.
- Profile avatars, responsive navigation, and light/dark themes.
Detailed implementation evidence is maintained in the [Product Backlog](backlog.md), corresponding GitHub issues, and pull requests.

**Last Updated:** December 7, 2026.

## Definition of Done (All Stories)

A user story or Increment is considered complete only when:

- The implementation satisfies the agreed acceptance criteria.
- Cucumber acceptance tests include appropriate happy and sad paths.
- All RSpec examples and Cucumber scenarios pass.
- RSpec line coverage is at least 90%.
- Cucumber line coverage is at least 90%.
- Combined line coverage is at least 90%.
- RuboCop reports zero offenses in the required code areas.
- Changes have been reviewed and approved through a pull request.
- The completed Increment is deployed to production and verified.
- Relevant user-facing and technical documentation is updated.

Testing results must be reverified after integration into the final `main` branch.

See [Testing, Quality Assurance, and Definition of Done](testing-and-quality.md) for verification commands and evidence.

## Notes
- All stories are independent and can be completed within a single sprint
- Story points based on team velocity of 20-25 points per sprint
- Priority determined by MVP requirements and user value
- Each story includes Cucumber feature files in /features directory
