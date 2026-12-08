## Sprint 1: Foundation & Infrastructure (Weeks 1-2)

**Overview:**
Sprint 1 focuses on establishing the technical foundation, development environment, and core authentication system that will support all future features. This includes setting up the infrastructure needed for continuous integration and deployment.

**Sprint Goal:**
Establish a secure, testable, and deployable application foundation with user authentication and basic project infrastructure to enable rapid feature development in subsequent sprints.

**Sprint Backlog Items:**
- F-004: User Registration & Authentication (5 points)
  - Implement secure user signup, login, password reset
  - Session management and authorization framework
- F-023: Docker & CI/CD Setup (5 points)
  - Containerization for consistent development
  - Automated testing pipeline
  - GitHub Actions configuration
- Basic Rails application structure with RuboCop integration
- Database schema setup for initial data model
- Testing framework setup (RSpec, Cucumber)
- Development environment configuration

**Backlog Work Items:**
- Set up PostgreSQL database with initial migrations
- Configure RuboCop for automated Ruby code analysis
- Create User model with secure password handling
- Implement authentication controllers and views
- Set up Docker containers for development
- Configure CI/CD pipeline with automated tests
- Create basic application layout and navigation
- Write authentication tests to ensure security
- Deploy minimal application to staging environment

---

## Sprint 2: Core Household Management Features (Weeks 3-4)

**Overview:**
Sprint 2 delivers the essential household management features that allow roommates to create households, manage expenses, assign chores, track inventory, and establish house rules through a unified dashboard.

**Sprint Goal:**
Enable complete household operations by implementing creation, expense tracking, chore management, inventory control, and collaborative decision-making features that provide immediate value to roommates.

**Sprint Backlog Items:**
- F-005: Household Creation (8 points)
  - Create households with unique names and invite codes
- F-006: Household Membership Management (8 points)
  - Join via invite codes, role assignment (admin/regular)
- F-007: Basic Dashboard Layout (3 points)
  - Responsive dashboard showing household overview
- F-008: Shared Expense Creation (8 points)
  - Add expenses with descriptions, amounts, dates
- F-009: Expense Splitting Logic (8 points)
  - Equal and custom splits with precise decimal calculations
- F-010: Balance Tracking (8 points)
  - Calculate individual balances and payment history
- F-011: Chore Creation & Assignment (8 points)
  - Create one-off and recurring chores
- F-025: Chore Completion Tracking (7 points)
  - Mark complete, track history, handle recurring schedules
- F-013: Shared Shopping Lists (5 points)
  - Create and manage household shopping lists
- F-014: Inventory Management (5 points)
  - Track quantities, low-stock thresholds, purchase history
- F-018: Household Rules/Agreements (3 points)
  - Propose, vote on, and display household rules

**Backlog Work Items:**
- Create membership join flow with code validation
- Build expense management with custom/equal split algorithms
- Implement precise decimal arithmetic for calculations
- Develop chore assignment and rotation system
- Create shopping list with low-stock alerts
- Build voting mechanism for house rules
- Integrate all features into unified dashboard
- Write comprehensive tests for all features
- Ensure core functionality works without JavaScript

**Note:** Sprint 2 totals 71 story points, which exceeds typical velocity. The team should prioritize household creation (F-002, F-003) and expense management (F-005, F-006, F-007) as the highest priority items, with other features moved to Sprint 3 if needed.

---

## Sprint 3: Deployment and MVP for the user study (Weeks 5-6)

**Overview:**
Sprint 3 takes the features built in Sprint 2 and turns them into something a stranger can use. That means deploying to a public URL, finishing the MVP of every feature (household, dashboard, expenses, chores and calendar, inventory, house rules and voting), and making sure they work together on the dashboard. The sprint ends with a user study kit: demo data, test accounts, task scripts, and a feedback form.

**Sprint Goal:**
Deliver a deployed, stable MVP of all six features at a public URL, with seeded demo data and a study script, so participants can complete the core household tasks without developer help.

**Sprint Backlog Items:**
- F-050 Link household rules section to dashboard
- F-049 Househub, vault and info
- F-070 Mobile navigation responsive fixes
- F-067 Dashboard and Home Page Frontend Design and Implementation
- F-020 Email Reminders
- F-040 Calendar integration and connectivity with chores and expense due dates (8 points)
- F-043 Production Ideation, System Architecture & Application UI/UX Design Specification

**Backlog Work Items:**
- Deploy to Heroku with a Procfile, a single DATABASE_URL, and release-phase migrations, keeping Render as a fallback
- Complete expense management: splits, editing, due dates, recurring bills, and mark as paid
- Complete chore assignment, recurrence, and the shared calendar
- Complete inventory by room with low-stock alerts
- Complete house rules proposals and voting
- Connect every module's real data to the dashboard cards
- Apply admin and member permissions consistently across modules
- Run the full test suite and a fresh-database migration check on the combined branch
- Seed a demo household, create test accounts, and write the study task script and feedback form

---

## Sprint 4: Refinement from the user study (Weeks 7-8)

**Overview**
Sprint 4 acts on what the user study showed. The findings fall into three groups: account and access (password recovery, household search, room management, admin leaving), content entry (a predefined chore list), and the calendar (full integration, including academic schedules). The first group touches who can get into a household, so it needs the most care around privacy and permissions.

**Sprint Goal**
Remove the main friction the user study found: users can recover their accounts, find and join households without trading codes by hand, pick chores from a list, see everything on one calendar, and admins can leave a household safely.

**Sprint Backlog**
- F-048 Implement profile photo for the users
- F-069 Modern animated flash notifications
- F-060 Updates to Calendar to show personal/household events based on toggle
- F-073 Dark Mode and Light mode for the Website
- F-047 Forgot Password implementation
- F-056 Improve Frontend UI and Responsiveness
- F-021 Expense Analytics
- F-019 In-app Notifications
- F-058 Calendar Category Filters

**Backlog Work Items**
- Build forgot password with time-limited, single-use reset tokens and a reset email
- Add household search by name, showing only the name and member count
- Add a predefined chores dropdown with a custom chore option
- Show chores, bill due dates, and events together in month, week, and day views
- Add an academic schedule import, after a short spike to choose the approach
- Require another admin before the last admin can leave, and warn about unpaid shares
- Build a room management page listing the user's households, with invite links and admin approval of join requests
- Write tests for each new flow and re-run the study tasks with a few participants
