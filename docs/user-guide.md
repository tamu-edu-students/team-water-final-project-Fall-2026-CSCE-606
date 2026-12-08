# Roommate OS - User Guide

## 1. Introduction

Roommate OS is a web-based household management application designed to help roommates organize their shared living responsibilities.

Instead of using separate applications or group chats to manage chores, shared expenses, groceries, household rules, and schedules, roommates can manage these activities in one centralized platform.

**Live Application:** https://roommate-os-f05137c13f1c.herokuapp.com/

### Main Features

- User registration, authentication, and password recovery
- Household creation, search, and secure invitation management
- Household member management and role-based permissions
- Household renaming and administrator-only deletion
- Shared household dashboard
- Chore creation, assignment, predefined templates, and recurring schedules
- Chore completion tracking and completion history
- Personal and household calendars with day, week, and month views
- Calendar category filters and imported `.ics` schedules
- Shared expense splitting, recurring expenses, and payment tracking
- Expense analytics and roommate balance summaries
- Household inventory, item ownership, and inventory history
- Shared shopping lists and automatic inventory restocking
- Household rules, voting, amendments, and revision history
- House Hub and Emergency Vault
- Shared resource reservations and booking conflict prevention
- In-app notifications and configurable email preferences
- Centralized household activity history
- Customizable profile avatars and light/dark mode
- Responsive desktop and mobile interfaces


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

### 2.4 Reset a Forgotten Password

If you forget your password:

1. Open the Roommate OS login page.
2. Select **Forgot Password**.
3. Enter the email address associated with your account.
4. Submit the password reset request.
5. Check your email for the password reset link.
6. Open the link and enter a new password.
7. Return to the login page and sign in with your new password.

Password reset links expire for security reasons. If a link is invalid or expired, submit a new password reset request.

If the email does not arrive, check your spam folder and verify that you entered the correct email address.

Password recovery depends on the application's email delivery configuration.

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
3. Enter the invitation code. If you opened a shared invitation link, the code is already filled in and the household name is shown.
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

### 3.5 Find a Household by Name

Users can search for an existing household before joining it.

1. Log in to Roommate OS.
2. Open the option to join an existing household.
3. Enter the household name or part of its name in the search field.
4. Select the correct household from the search results.
5. Enter the invitation code provided by its administrator.
6. Submit the join request.

Household search is case-insensitive and supports partial names.

Selecting a household does not automatically grant access. A valid invitation code belonging to the selected household is still required.

For security and privacy:

- Search results display household names without revealing invitation codes or member details.
- Households the user already belongs to are excluded from the search results.
- A code belonging to another household cannot be used to join the selected household.
- Invalid invitation codes do not create memberships.

Users can also continue to join households directly using invitation codes or shared invitation links.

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

### 5.5 Complete a Chore

Assigned household members can mark chores as completed.

1. Open your household.
2. Navigate to the **Chores** page.
3. Locate a chore assigned to you.
4. Select **Mark Complete**.

The application records the completed occurrence, the responsible household member, and the completion time.

Completed occurrences are removed from upcoming responsibilities in the household dashboard and calendar.

Only assigned household members can complete a chore. Duplicate completion of the same occurrence is prevented.

### 5.6 View Completed Chores

The chores page provides views for active and completed responsibilities.

- **Active & Recent:** Displays active chores and recently completed one-time chores.
- **Completed History:** Displays recorded chore completions.

Completed one-time chores remain visible in the active and recent view for seven days before appearing only in completion history.

### 5.7 Completing Recurring Chores

Recurring chores are completed one occurrence at a time.

For example, completing a weekly kitchen-cleaning chore does not cancel next week's scheduled occurrence.

The application records each completed occurrence separately and preserves future scheduled responsibilities.

### 5.8 Predefined Chores and Duplicate Prevention

Roommate OS provides predefined chore templates for common household responsibilities.

Users can select an existing template or create a custom chore when necessary.

The application checks for similar chore names to reduce duplicate entries caused by minor spelling differences, capitalization, or punctuation.

Selecting a predefined chore preserves its associated name and category.

## 6. Calendar Management

### 6.1 View the Calendar

1. Open the shared calendar using the calendar icon in the top navigation bar or from the dashboard.
2. Choose **My calendar** (your assigned chores, personal events, and your own imported schedule) or **Household calendar** (shared household schedule across members).
3. Switch between **Today** (24-hour day grid), **1 Week** (7-day hourly grid), and **Month** views, and use **Today** or the arrow controls to navigate dates.
4. In **Today** and **1 Week** views, a red current-time line marks your browser's local time and the grid automatically scrolls near your current time or first scheduled event.

The calendar brings together relevant scheduled items, such as:

- Household events
- Chore due dates
- Expense due dates
- Personal events where applicable
- Shared resource reservations
- Imported `.ics` schedule blocks (shown anonymously without exposing course codes or event titles)

### 6.2 Import `.ics` Schedules and Toggle Visibility

1. On the Calendar page, click **Upload Schedule (.ics)**.
2. Choose a `.ics` file (up to 5 MB) exported from your school portal (e.g., Howdy) or calendar app (Google Calendar, Apple Calendar, Outlook).
3. Click **Upload and Import**. Invalid or unsupported files are rejected with an error message without removing your existing schedule.
4. Use the **Imported Schedules** switch in the calendar header to show or hide imported schedule blocks at any time; your preference persists across view changes and page navigation.

**Privacy Note:** Event titles, course codes, and locations from uploaded `.ics` files are never saved or shown—only busy time intervals appear on the calendar.

### 6.3 Create and Manage Events

Users can create household events with event names, descriptions, start times, and end times.

Events may be configured as one-time or recurring activities.

Recurring events support daily, weekly, and monthly schedules.

Authorized users can update or delete events. For recurring events, supported actions include editing or removing an individual occurrence or the whole series.

### 6.4 Calendar Updates

Changes to chore schedules, events, or applicable expense due dates are reflected through their associated calendar data.

The calendar helps household members coordinate responsibilities and avoid scheduling conflicts.

### 6.5 Filter Calendar Categories

The calendar provides category filters that allow users to control which scheduled responsibilities are displayed.

Available categories include:

- Bills
- Chores
- Events
- Guest visits
- Reservations

Users can enable or disable individual categories according to their preferences.

Selecting **Show All** restores all calendar categories.

Category selections are preserved when navigating between dates and switching between day, week, and month views.

Imported schedule visibility is controlled separately using the **Imported Schedules** toggle.

### 6.6 Personal and Household Calendars

Roommate OS supports personal and household calendar views.

The personal calendar displays relevant responsibilities belonging to the current user, including assigned chores, personal events, applicable bills, imported schedules, and personal resource bookings.

The household calendar displays shared activities and reservations belonging to the selected household.

Calendar visibility is restricted according to household membership and the applicable event access permissions.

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

### 7.6 Recurring Expenses

Recurring expenses allow households to manage regular payments such as rent, internet bills, utilities, and subscriptions.

When creating an expense, users can select a supported recurring frequency:

- Weekly
- Every two weeks
- Monthly
- Yearly

A due date is required for recurring expenses.

Upcoming expense occurrences are generated automatically when the relevant application pages are accessed. Generated expenses preserve the applicable amount and participant shares.

The application prevents duplicate generation of the same recurring bill.

### 7.7 Expense Analytics

The Expenses page provides spending analytics to help household members understand their shared financial responsibilities.

Users can select a reporting period of three, six, or twelve months.

The analytics section includes:

- Total household spending during the selected period.
- Spending during the current month.
- Average expense amount.
- Outstanding repayments.
- Monthly spending comparisons.
- Completed and outstanding repayment summaries.
- Balances between household members.
- Contributions compared with each member's share of expenses.

Charts and available table views help users review financial information in different formats.

Expense analytics are restricted to the applicable household.

Roommate OS records shared financial responsibilities and payment status. It does not directly transfer money between users or process bank transactions.

## 8. Inventory Management

### 8.1 View Household Inventory

1. Select **Inventory** in the top navigation.
2. Select a room.
3. Review the available items and quantities.

Inventory is organized by household rooms to make supplies easier to locate and manage.

### 8.2 Add or Update Inventory Items

Users can:

- Add new items
- Edit item information
- Increase or decrease quantities with the **+** and **−** buttons
- Type a new count between the buttons and press Enter
- Set low-stock thresholds
- Remove items

### 8.3 Low-Stock Alerts

Items are flagged as **Low stock** when their count is at or below the configured threshold, and as **Out of stock** at zero.

The household dashboard displays inventory alerts so roommates can identify supplies that need replenishment.

### 8.4 Assign Inventory Ownership

Inventory items can optionally have an owner.

When adding or editing an inventory item, users can specify its owner; household member names are suggested. Items without an assigned owner are displayed as **Shared**.

Ownership labels help roommates distinguish personal belongings from shared household supplies.

### 8.5 View Inventory History

Roommate OS maintains a history of changes made to household inventory.

1. Navigate to the household inventory page.
2. Open any room.
3. Locate the **Item history** section.
4. Select **View full history**.

Inventory history includes information such as:

- Date and time of the activity.
- Household member responsible for the activity.
- Item name and room.
- Type of inventory change.
- Quantity or ownership changes.
- Item additions, removals, and restocking.

Users can filter inventory history by room.

Inventory-related changes are also available through the centralized Activity History feature in House Hub.

## 9. Shared Shopping List

### 9.1 Add a Shopping Item

1. Open the inventory page and select the **Shopping list** button.
2. Enter an item name and quantity.
3. Select its category and priority where applicable.
4. Add the item to the shared list.

If the name matches exactly one inventory item, the list shows which room it restocks.

### 9.2 Purchase an Item

1. Locate the item in the shopping list.
2. Enter how many you actually bought (it defaults to the listed quantity).
3. Select **Bought**.

The item moves to **Recently bought** with the buyer and date, and the bought amount is added to the linked inventory item.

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

### 10.5 House Hub, Emergency Vault & Residence Info

The **House Hub** (`House Hub` tab in the navigation bar or Card `04` on the dashboard) also stores shared household reference and emergency details:

- **Wi-Fi Network (SSID) & Password:** Toggle **Show** / **Hide** to reveal the Wi-Fi password or click **Copy** to copy it to your clipboard.
- **Trash & Recycling Pickup:** View scheduled pickup days and times.
- **Landlord / Maintenance Hotline:** Copy the emergency contact number in one click.
- **Apartment / Residence Address & Map:** View the apartment name and mailing address alongside an embedded map preview and quick links to **Google Maps** or **Apple Maps**.

Household administrators can click **Edit Vault & Info** in House Hub to update vault details, household name, or the map link (`http://` or `https://`).

### 10.6 Profile Avatars and Appearance (Light / Dark Mode)

- **Customize Profile Avatar:** Click your avatar icon in the top navigation bar (or **Edit Avatar** next to your name on the dashboard) to choose **Initials**, one of 12 curated **Emoji Presets**, or **Gravatar** (`SHA-256` email lookup), then select **Save Avatar**.
- **Switch Light / Dark Mode:** Use the sun/moon theme button in the top navigation bar (also available on login, signup, and household onboarding pages) to toggle between **Light Mode** (default) and **Dark Mode**. Your preference is saved in your browser (`roommate_theme`).

## 11. Notifications

Roommate OS supports configurable email notifications for
selected household activities.

### 11.1 Manage Notification Preferences

1. Log in and open a household.
2. Click the notification bell in the navigation bar.
3. Select **Notification Settings** from the notification panel.
4. Enable or disable the available email notification categories:
   - Bills & Expenses
   - Chore Notifications
   - Household Activities
5. Select **Save Preferences**.

Preferences are saved without navigating away from the current page.

Select **Cancel**, the close icon, or press Escape to discard
unsaved changes when no save is in progress.

### 11.2 Important Information

- Notification preferences apply across all households.
- Email preferences do not disable in-app notifications.
- Both administrators and regular members can manage their own preferences.
- Successful email delivery depends on the application's email configuration.

### 11.3 In-App Notifications

Roommate OS provides in-app notifications to help household members stay informed about important responsibilities and updates.

Supported notifications include:

- Chore assignments and reassignments.
- Low inventory alerts.
- Upcoming chore reminders.
- Upcoming unpaid bill reminders.

### 11.4 View Notifications

1. Log in and open a household.
2. Locate the notification bell in the navigation bar.
3. Review the unread notification count.
4. Click the bell to open the notification panel.
5. Review recent notifications and mark notifications as read using the available controls.

Notifications are scoped to the relevant user and household.

### 11.5 Upcoming Responsibility Reminders

The application includes a reminder service that generates notifications for assigned chores and outstanding bill payments due the following day.

Duplicate reminder notifications are prevented.

Automatic scheduled reminders depend on the reminder job being configured and executed in the production environment.

### 11.6 Email and In-App Notification Differences

Email notifications and in-app notifications are separate delivery mechanisms.

| Feature | Email Notifications | In-App Notifications |
|---|---|---|
| Delivery | Registered email address | Application notification panel |
| Preferences | Configurable by the user | Separate from email preferences |
| External email provider required | Yes | No |
| Access | Email inbox | Roommate OS application |

Disabling an email notification category does not disable the corresponding in-app notification functionality.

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

## 15. Delete a Household

Household administrators can permanently delete a household
when it is no longer needed.

### Steps to Delete a Household

1. Log in as a household administrator.
2. Open the household you want to delete.
3. Navigate to the **House Hub**.
4. Locate the **Danger Zone** section.
5. Select **Delete Household**.
6. Review the confirmation warning and confirm the deletion.

After successful deletion, the administrator is redirected
to the household selection page.

### Important Information

- Only current household administrators can delete a household.
- Deletion permanently removes household-specific records and memberships.
- Existing invitation codes become invalid.
- User accounts and unrelated households are preserved.
- Private personal events and individual class schedules are preserved.
- Household deletion cannot be undone.

## 16. Shared Resource Reservations

Roommate OS allows household members to reserve shared resources and avoid scheduling conflicts.

Examples of shared resources include washing machines, study rooms, projectors, parking spaces, and other household equipment.

### 16.1 Add a Shared Resource

Only household administrators can create shared resources.

1. Open your household.
2. Navigate to **Reservations**.
3. Locate the option to add a resource.
4. Enter a descriptive resource name.
5. Save the resource.

Resource names must be unique within the household.

### 16.2 Reserve a Resource

1. Navigate to the household's **Reservations** page.
2. Select an available resource.
3. Enter the reservation start and end times.
4. Enter an optional purpose.
5. Submit the reservation.

The application displays existing reservations, their time ranges, and the household members who made them.

Reservation times use the application time zone displayed on the booking form.

### 16.3 Reservation Conflict Prevention

Roommate OS prevents overlapping reservations for the same resource.

If a requested time overlaps an existing reservation, the application rejects the request and displays conflict information.

For example:

- Existing reservation: 10:00 AM to 11:00 AM.
- Requested reservation: 10:30 AM to 11:30 AM.

The requested reservation is rejected because the time slots overlap.

A new reservation beginning at 11:00 AM is permitted because the previous reservation has ended.

### 16.4 Edit or Cancel a Reservation

Household members can edit or cancel their own reservations.

Household administrators can manage any reservation within their household.

Cancelling a reservation releases its time slot for other household members.

### 16.5 View and Filter Reservations

The reservations page supports filtering by resource and past or upcoming bookings.

Users can review reservation details, including the resource, booking time, responsible household member, and optional purpose.

### 16.6 Calendar Integration

Reservations are integrated into the Roommate OS calendar.

- Household calendars display reservations belonging to the selected household.
- Personal calendars display reservations made by the current user.
- Reservations can be viewed in day, week, and month views.
- Calendar category filters can show or hide reservations.
- Editing or cancelling a reservation updates the associated calendar information.

### 16.7 Current Reservation Limitations

The current reservation implementation does not include recurring bookings, approval queues, resource editing or removal, or reservation-specific email notifications.

For additional implementation details, refer to the [Resource Reservations Documentation](resource-reservations.md).
---

**Last Updated:** December 7, 2026.

This guide describes the functionality integrated into the Roommate OS main branch. Availability in the hosted application depends on the current production release and applicable deployment configuration.
