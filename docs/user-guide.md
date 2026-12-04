# Roommate OS - User Guide

## 1. Introduction

Roommate OS is a web-based household management application designed to help roommates organize their shared living responsibilities.

Instead of using separate applications or group chats to manage chores, shared expenses, groceries, household rules, and schedules, roommates can manage these activities in one centralized platform.

**Live Application:** https://roommate-os-f05137c13f1c.herokuapp.com/

### Main Features

- User registration and authentication
- Household creation and invitation management
- Shared household dashboard
- Chore creation, assignment, and recurring schedules
- Shared calendar and personal events
- Expense splitting and payment tracking
- Household inventory and shopping lists
- Household rules, voting, and amendments
- Email notification preferences

## 2. Getting Started

### 2.1 Create an Account

1. Open the Roommate OS application.
2. Click **Sign Up**.
3. Enter your name, email address, and password.
4. Submit the registration form.
5. Log in using your registered credentials if necessary.

Each user has an individual account and can participate in multiple households.

### 2.2 Log In

1. Navigate to the Login page.
2. Enter your registered email address and password.
3. Click **Log In**.
4. After successful authentication, access your households.

Authentication is required to access household-specific features.

### 2.3 Log Out

Use the **Log Out** option to securely end your session.

## 3. Household Management

### 3.1 Create a Household

1. Log in to your account.
2. Select **Create Household**.
3. Enter a household name.
4. Submit the form.

The household is created, and the creator becomes its administrator.

### 3.2 Join an Existing Household

1. Obtain an invitation code or invitation link from an existing household member.
2. Select **Join Household**.
3. Enter the invitation code.
4. Submit the form.

After successful verification, the household appears in your account.

Invalid invitation codes are rejected, and users cannot join the same household more than once.

### 3.3 Manage Members and Invitations

Household members can view their roommates and share invitation information.

Household administrators can regenerate invitation codes to invalidate the previous code. Administrators can also remove members.

Members can leave a household. An administrator who is the last remaining administrator must assign another member as the successor before leaving.

### 3.4 Household Permissions

Roommate OS supports two household roles:

- **Admin:** The household creator or a member assigned administrative privileges.
- **Member:** A user who joins the household.

All members can participate in supported household activities, subject to feature-specific permissions.

For example, household administrators can edit or delete any chore, while regular members can edit or delete chores they created.

## 4. Household Dashboard

After opening a household, navigate to its dashboard.

The dashboard provides a centralized overview of household activities, including:

- Household members
- Scheduled chores
- Shared expenses and outstanding balances
- Upcoming bills and payments
- Inventory alerts
- Household rules and voting information
- Navigation to other household features

Select a dashboard card or its associated link to access the corresponding feature.

## 5. Chore Management

### 5.1 View Chores

1. Open your household.
2. Navigate to **Chores**.
3. Review the pending, upcoming, and complete chore lists available on the page.

The chores page displays chore titles, descriptions, assigned members, categories, and schedules.

Users can filter chores by category and search for specific chores.

### 5.2 Create a Chore

1. Open the Chores page.
2. Select a common chore template or create a custom chore.
3. Enter the chore title and optional description.
4. Choose a category.
5. Assign the chore to one or more household members.
6. Set an optional due date.
7. Choose a frequency.
8. Submit the form.

Supported frequencies are:

- None (one-time chore)
- Daily
- Weekly
- Monthly

Chores may be assigned only to members of the same household.

### 5.3 Edit or Delete a Chore

Household administrators and the creator of a chore can edit or delete it.

To edit a chore:

1. Locate the chore in the chore list.
2. Select **Edit**.
3. Modify the relevant details.
4. Save the changes.

To delete a chore:

1. Locate the chore.
2. Select **Delete**.
3. Confirm the deletion.

Changes to scheduled chores are reflected in the shared calendar.

### 5.4 Recurring Chores

Chores configured with daily, weekly, or monthly frequencies generate recurring scheduled occurrences based on their due dates.

This allows households to manage ongoing responsibilities without manually creating a new chore each time.

**Implementation note:** Chore completion tracking, completed-history filtering, and automatic seven-day visibility rules are being developed separately and are not yet part of the current main branch.

## 6. Calendar Management

### 6.1 View the Calendar

1. Open the shared calendar using the navigation or dashboard.
2. Navigate between calendar dates or months.
3. Review scheduled household activities.

The calendar brings together relevant scheduled items, such as:

- Household events
- Chore due dates
- Expense due dates
- Personal events where applicable

### 6.2 Create and Manage Events

Users can create household events with event names, descriptions, start times, and end times.

Events may be configured as one-time or recurring activities.

Recurring events support daily, weekly, and monthly schedules.

Authorized users can update or delete events. For recurring events, supported actions include editing or removing an individual occurrence or the whole series.

### 6.3 Calendar Updates

Changes to chore schedules, events, or applicable expense due dates are reflected through their associated calendar data.

The calendar helps household members coordinate responsibilities and avoid scheduling conflicts.

## 7. Expense Management

### 7.1 Add a Shared Expense

1. Open the household's **Expenses** section.
2. Select the option to create an expense.
3. Enter the expense title, amount, description, and relevant dates.
4. Choose the household members participating in the expense.
5. Select a splitting method.
6. Save the expense.

### 7.2 Split Expenses

Roommate OS supports:

- **Equal Splitting:** Divides an expense equally among selected participants.
- **Custom Splitting:** Allows custom percentage allocations among selected participants.

The application records each participant's share for balance calculation and payment tracking.

### 7.3 View Balances

Open the expense balances section or household dashboard to review outstanding amounts.

The application distinguishes unpaid shares and amounts owed between roommates.

### 7.4 Mark a Payment as Paid

1. Open the relevant expense.
2. Locate your outstanding payment share.
3. Select the payment completion action.
4. Confirm the update.

Users can mark only their own payment shares as paid.

### 7.5 Edit or Delete Expenses

Expense creators can edit or delete expenses, subject to payment-related restrictions.

This helps prevent unauthorized changes to shared financial records.

## 8. Inventory Management

### 8.1 View Household Inventory

1. Open the **Inventory** section.
2. Select a room or inventory category.
3. Review the available items and quantities.

Inventory is organized by household rooms to make supplies easier to locate and manage.

### 8.2 Add or Update Inventory Items

Users can:

- Add new items
- Edit item information
- Increase or decrease quantities
- Set low-stock thresholds
- Remove items

### 8.3 Low-Stock Alerts

Items are flagged when their quantities fall below the configured threshold.

The household dashboard displays inventory alerts so roommates can identify supplies that need replenishment.

## 9. Shared Shopping List

### 9.1 Add a Shopping Item

1. Open the household shopping list.
2. Enter an item name and quantity.
3. Select its category and priority where applicable.
4. Add the item to the shared list.

### 9.2 Purchase an Item

1. Locate the item in the shopping list.
2. Mark it as purchased.
3. Review the updated shopping information.

Purchased items can update associated inventory quantities, helping keep the household's stock information current.

## 10. Household Rules and Voting

### 10.1 View Household Rules

Open the household rules section to review approved agreements, open proposals, and past proposals.

### 10.2 Propose a New Rule

1. Navigate to **Household Rules**.
2. Select the option to propose a rule.
3. Enter its title, category, and description.
4. Submit the proposal.

The rule becomes available for household members to review and vote on.

### 10.3 Vote on a Proposal

1. Open the list of pending rule proposals.
2. Select a proposal.
3. Choose **Approve** or **Reject**.
4. Submit your vote.

Each member may vote once per proposal.

Voting outcomes are determined by the application's majority-voting rules.

### 10.4 Amend an Existing Rule

Approved rules can be amended through a new proposal.

1. Open an approved rule.
2. Choose the amendment option.
3. Enter the proposed changes.
4. Submit the amendment.
5. Allow household members to vote on the proposal.

The application maintains revision history for household agreements.

### 10.5 Household Information

The household rules area also includes shared household information and vault details, such as Wi-Fi information, trash pickup, and landlord contact details where configured.

Administrators manage updates to this information.

## 11. Email Notifications

Roommate OS supports configurable email notifications for selected household activities, including certain expense, chore, membership, and rule-related events.

To manage preferences:

1. Log in.
2. Open **Notification Preferences**.
3. Review the available email notification settings.
4. Enable or disable the relevant preferences.
5. Save your changes.

Successful email delivery depends on the application's email configuration.

## 12. Common Problems and Troubleshooting

| Problem | Suggested Action |
|---|---|
| Cannot log in | Check your registered email and password. |
| Invalid household invitation | Ask an administrator for an updated invitation code. |
| Cannot access a household | Confirm that you are a member of that household. |
| Cannot edit a chore | Confirm that you are the chore creator or a household administrator. |
| Cannot edit an expense | Only the expense creator can make supported changes. |
| Cannot mark another person's payment | Each member can mark only their own payment shares as paid. |
| Cannot vote again | A member may vote only once on an open proposal. |
| Inventory item is flagged | Check its quantity and low-stock threshold. |
| Email notifications do not arrive | Check your notification preferences and contact the application administrator if necessary. |

## 13. Security and Access Control

Roommate OS uses authenticated user accounts and household-scoped access controls.

Important restrictions include:

- Household information is restricted to authorized members.
- Invitation codes are required to join existing households.
- Users cannot assign chores to members of unrelated households.
- Chore modifications follow administrator and creator permissions.
- Expense modifications and payment actions follow ownership restrictions.
- Household rule voting prevents duplicate votes.
- Administrative actions are restricted according to household roles.

Users should keep their passwords private and avoid publicly sharing household invitation codes or sensitive household information.

## 14. Support and Project Resources

**GitHub Repository:** https://github.com/tamu-edu-students/team-water-final-project-Fall-2026-CSCE-606

**Project Board:** https://github.com/orgs/tamu-edu-students/projects/203

**Live Application:** https://roommate-os-f05137c13f1c.herokuapp.com/

For technical setup, database architecture, and deployment details, refer to the repository README and the technical documentation in the `docs/` directory.

---

*This guide describes functionality documented or implemented on the main branch as of November 29, 2026. Features under development may become available after their corresponding pull requests are reviewed, merged, and deployed.*

## Household Activity History

Roommate OS provides a centralized history of household activities.

### Access Activity History

1. Log in and open a household.
2. Navigate to House Hub.
3. Click the Activity History button.
4. View recent household activities in the popup.
5. Use the search field to find activities or roommates.
6. Use the category filter to narrow the displayed activities.
7. Select Load More to view additional records.

### Tracked Activities

- Chores: creation, updates, deletion, and completion.
- Expenses: creation, updates, deletion, and payment completion.
- Inventory: item additions, updates, removals, and restocking.
- Shopping: additions, purchases, and removals.
- Rules: proposals, votes, and amendment proposals.
- Membership: joining, leaving, removal, and admin reassignment.
- Household information: vault updates and invitation code regeneration.

### Important Information

- Activity history is available to current household members.
- Records are displayed with the responsible user and timestamp.
- Activities are displayed newest first.
- Activity history is read-only through the application interface.
- Confidential vault values and invitation codes are not recorded.
- Existing inventory history is included.
- Other activities are recorded from the date activity logging was enabled.

## Rename a Household

Household administrators can change the display name of an
existing household.

1. Open the household and navigate to House Hub.
2. Select Edit Vault & Info.
3. Update the Household Name field.
4. Select Save Changes.

The updated name is reflected throughout the application.
Existing memberships, invitation codes, chores, expenses,
rules, and other household data remain unchanged.

Household name changes are recorded in Activity History.
Only household administrators can rename a household.
Empty household names are not permitted.
