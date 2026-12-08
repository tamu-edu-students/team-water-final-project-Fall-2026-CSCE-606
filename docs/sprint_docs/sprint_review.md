## Sprint 1 Review: Foundation & Infrastructure

**Overview:**
Sprint 1 successfully established the technical foundation for Roommate OS, delivering core authentication functionality and development infrastructure. The team completed user registration and login capabilities, set up the CI/CD pipeline with Docker containerization, and implemented automated code quality checks using RuboCop. The sprint delivered the essential groundwork needed to support rapid feature development in subsequent sprints.

**Key Work Presented:**
- **User Authentication System (F-004 - 5 points):** Fully functional user registration, secure login, password reset, and session management
- **Docker & CI/CD Infrastructure (F-023 - 5 points):** Containerized development environment with automated testing pipeline via GitHub Actions
- **Code Quality Framework:** RuboCop integration for automated Ruby code analysis to prevent code quality issues
- **Database Schema:** Initial PostgreSQL setup with models for User, Household, HouseholdMembership, and related entities as per the data model
- **Testing Framework:** RSpec and Cucumber configured for test-first development approach
- **Basic Application Layout:** Responsive navigation and foundation for household dashboard

**Progress Towards Product Goal:**
The sprint achieved its goal of establishing a secure, testable foundation. Progress towards the product goal of "reducing confusion, forgotten responsibilities, and conflicts between roommates" includes:
- ✅ Authentication system ensures secure, personalized household access
- ✅ Infrastructure supports the Definition of Done requirement that "Core functionality does not depend on JavaScript"
- ✅ CI/CD pipeline ensures all future features meet quality standards
- ✅ Database schema ready to support all MVP features (chores, bills, inventory)

**Product Backlog Adjustments:**
Based on Sprint 1 learnings and velocity (10 points completed):
- **Refined Estimates:** Expense management features (F-008, F-009, F-010) may need to be split across Sprint 2 and 3 given the 24-point total
- **Added Items:** 
  - Basic error handling framework (discovered need during authentication implementation)
  - Deployment configuration for staging environment
- **Reprioritized:** Dashboard Integration (F-017) may need to begin earlier to support incremental feature delivery
- **Risk Identified:** "Incorrect Expense Calculations" risk mitigation requires additional unit tests for decimal arithmetic before implementing F-009

The team is well-positioned to begin delivering user-facing features in Sprint 2, with all foundational infrastructure now in place.


## Sprint 2 Review: Core Features and Integration

**Review Date:** November 2, 2026  
**Stakeholder:** Professor Philip Ritchey

### Overview

Sprint 2 focused on implementing and integrating the core features of Roommate OS, including household management, expenses, chores, calendar events, household rules, and dashboard functionality.

### Key Work Completed

- **Household Management:** Household creation, invitation codes, joining households, and access restrictions.
- **Expense Management:** Expense CRUD, equal/custom splitting, payment tracking, and balance calculations.
- **Chores & Calendar:** Chore creation, assignments, recurring schedules, and calendar event management.
- **Household Rules:** Rule proposals, majority voting, amendments, and revision history.
- **Dashboard:** Integrated household information, expense summaries, upcoming bills, and scheduled chores.
- **Inventory & Shopping List:** Room-based inventory management, item quantity tracking, configurable low-stock alerts, shared shopping lists, purchase tracking, and automatic inventory restocking.
- **Testing:** Expanded RSpec and Cucumber tests and resolved integration conflicts.

### Testing and Quality Verification

Verified locally on November 2, 2026, after integrating household inventory, low-stock alerts, and shopping-list functionality.

| Metric | Result |
|---|---|
| RSpec | 253 examples, 0 failures |
| Cucumber | 80 scenarios, 455 steps, all passed |
| RSpec Line Coverage | 96.06% |
| Cucumber Line Coverage | 91.10% |
| Combined Line Coverage | 97.09% |
| RuboCop | 121 files inspected, 0 offenses |

All automated tests passed. RSpec, Cucumber, and combined line coverage exceeded the required 90% threshold, with zero RuboCop offenses.

### Professor's Feedback and Team Decisions

During the Sprint Review, the professor provided feedback, and the team identified the following improvements:

1. **Deployment:** Deploy during the next sprint. Explore Heroku and Render first, with AWS as the last option.
2. **Admin & Membership:** The team identified that leaving a household and selecting a replacement admin were not implemented. The team agreed to add member departure functionality and a process to select or vote for a new admin when the current admin leaves.
3. **Invitation Security:** Allow invitation codes to be regenerated or revoked if compromised.
4. **Expense History:** Add detailed expense history showing past expenses, costs, and spending breakdowns.

### Product Backlog Adjustments

Based on the review, the team will prioritize:

- Deploying Roommate OS to the cloud.
- Implementing household member departure and admin succession.
- Adding invitation code regeneration and revocation.
- Improving expense history and summaries.
- Completing remaining dashboard integrations, chore completion tracking, and other unfinished workflows.

### Review Outcome

Sprint 2 delivered functional household management workflows and integrated several major features. The team met the automated testing and line-coverage requirements with zero RuboCop offenses.

The review helped identify missing functionality and establish priorities for the next sprint, particularly deployment, household membership changes, invitation security, and expense transparency.

## Sprint 3 Review: Deployment & MVP for the User Study

### Overview
Sprint 3 delivered a deployed, working MVP of Roommate OS that real users could try. The team deployed the app to Heroku, completed the MVP of all core features (household management, the dashboard, shared expenses, chores and calendar, inventory, and house rules and voting), and connected them through the household dashboard. The sprint ended with a user study whose findings define the Sprint 4 priorities.

### Key Work Presented
- Production Deployment: The app runs on Heroku with a Procfile that runs migrations on each release, a single DATABASE_URL configuration, and a Render setup kept as a fallback
- Core Feature MVP: Household creation and invitations, the household dashboard, shared expense management, chore assignment and the shared calendar, inventory with low-stock alerts, and house rules with voting are all usable end to end
- Dashboard Integration: Each dashboard card shows its feature's real data and links to the matching page, with access limited to household members
- Testing and Quality: RSpec and Cucumber coverage was extended for each feature, and migrations were checked against an empty database before deploys.
- User Study Materials: Seeded demo data, test accounts, a task script, and feedback
- User Study Results: 6 participants completed the core household tasks, and their feedback was collected and grouped
- Usability Study Evidence: [Roommate OS Usability Study and Feedback](../user-study.md)

### Progress Towards Product Goal:
The sprint moved Roommate OS from separate features to a product people can use. Progress towards the product goal of "reducing confusion, forgotten responsibilities, and conflicts between roommates" includes:

✅ A public deployment lets roommates reach one shared place for their household
✅ All core features are available together, so bills, chores, supplies, and house rules live in one dashboard
✅ Users completed the core tasks without developer help
✅ The study gave concrete evidence of what blocks and slows people down

### Product Backlog Adjustments Based on the user study and Sprint 3 learnings:
**Added Items:**
- Forgot password and account recovery
- Household search by name
- Predefined chores dropdown alongside custom chores
- Full calendar integration, including academic schedules
- Admin leaving and admin succession
- Room management: viewing households and sharing access without manually exchanging invitations
**Reprioritized:** Access-related items (search, room management, admin leaving) move up, since they decide who can enter a household
**Risk Identified:** Deployment depends on one teammate's Heroku account, so collaborator access and documented deploy steps are needed. The free hosting tiers can sleep or expire between study sessions


## Sprint 4 Review: Refinement from the User Study

### Overview

Sprint 4 focused on addressing usability feedback, completing outstanding functionality, improving application reliability, and preparing Roommate OS for final delivery.

The team prioritized account recovery, household access, calendar integration, chore completion, notifications, household management, and user interface improvements.

### Completed Functionality

| Feature | GitHub Evidence | Status |
|---|---|---|
| Password recovery | [PR #66](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/66) | Integrated |
| Household search | [PR #78](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/78) | Integrated |
| Room management and one-click invite links | [PR #75](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/75) | Integrated |
| Calendar category filters | [PR #65](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/65) | Integrated |
| House Hub, Emergency Vault, avatars, and mobile navigation | [PR #68](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/68) | Integrated |
| Light and Dark Mode | [PR #74](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/74) | Integrated |
| Household interface improvements | [PR #79](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/79) | Integrated |
| Inventory enhancements and history | [PR #76](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/76), [PR #77](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/77) | Integrated |
| Shopping list bought quantity, typed inventory counts, and Inventory tab | [PR #107](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/107), [PR #109](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/109), [PR #111](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/111) | Integrated |
| In-app notifications | [PR #81](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/81) | Integrated |
| Chore completion and history | [PR #83](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/83) | Integrated |
| Calendar schedule imports and timescale views | [PR #86](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/86), [PR #93](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/93) | Integrated |
| Shared resource reservations | [PR #94](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/94) | Integrated |
| Administrator-only household deletion | [PR #95](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/95) | Integrated |
| Notification settings modal | [PR #99](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/99) | Integrated |
| Household activity history and renaming | [PR #104](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/pull/104) | Integrated |
| Final RuboCop cleanup and password recovery acceptance tests | Final quality cleanup | Integrated |

### User Study Feedback and Outcomes

| Feedback or Improvement Area | Implementation Outcome |
|---|---|
| Forgotten password recovery | Secure email-based password recovery |
| Difficulty finding households | Household name search with invitation-code verification |
| Simplifying chore creation | Predefined chore templates and custom chores |
| Calendar usability | Category filters, day/week/month views, and imported schedules |
| Household access management | Invitation security, member management, and administrator succession |
| Interface consistency | Responsive navigation, avatars, and light/dark themes |
| Tracking shared responsibilities | Chore completion history, notifications, and centralized activity history |

### Final Testing and Quality

The final local regression testing performed on December 7, 2026, produced the following results:

| Metric | Result |
|---|---|
| RSpec examples | 667 |
| RSpec failures | 0 |
| RSpec line coverage | 95.85% |
| RSpec branch coverage | 83.04% |
| Cucumber scenarios | 215, all passed |
| Cucumber steps | 1,107, all passed |
| Cucumber line coverage | 90.71% |
| Cucumber branch coverage | 72.35% |
| Combined line coverage | 97.46% |
| Combined branch coverage | 86.68% |
| RuboCop | 238 files inspected, 0 offenses |

All locally verified automated testing, line coverage, and lint requirements were satisfied.

The final quality cleanup addressed 62 RuboCop offenses and increased Cucumber line coverage from 89.55% to 90.71% through five additional password recovery acceptance scenarios.

See the [Testing and Quality Assurance Guide](../testing-and-quality.md) for detailed verification evidence.

### Product Backlog Adjustments

Core household management functionality and usability-driven improvements were prioritized for final delivery.

Full external calendar synchronization, dedicated guest management, general document storage, and additional reservation enhancements remain potential future improvements.

The [Product Backlog](../backlog.md) and [User Stories](../user_stories.md) document the final implementation scope.

### Sprint Outcome

Sprint 4 delivered an expanded and refined version of Roommate OS that addresses major usability concerns identified during the user study.

The application includes integrated household management, chores, expenses, calendars, inventory, shopping lists, rules, resource reservations, notifications, and activity history.

The source-code integration and local quality verification support final project delivery. Production smoke testing and verification of scheduled reminder execution remain separate release-verification activities.

### Final Delivery Evidence

- [Deployed Roommate OS Application](https://roommate-os-f05137c13f1c.herokuapp.com/)
- [GitHub Project Board](https://github.com/orgs/tamu-edu-students/projects/203)
- [GitHub Actions](https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606/actions)
- [User Guide](../user-guide.md)
- [System Design](../design.md)
- [Testing and Quality Assurance](../testing-and-quality.md)
- [Usability Study](../user-study.md)

**Last Updated:** December 7, 2026.

