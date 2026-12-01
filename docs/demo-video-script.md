# 2-3 minute demonstration plan

Run the final committed version with `bin/rails db:seed` first. Keep the browser at a readable zoom level and do not use real personal information.

1. **0:00-0:20 - Problem and accounts**
   - Show the homepage and explain that students search campus facilities while staff manage each facility independently.
   - Point out the course-demonstration disclaimer.

2. **0:20-0:45 - Public search**
   - Open **Browse items**.
   - Search for `bottle` or filter by **Front Hill**.
   - Show that public listings omit claimant contact details and ownership evidence.

3. **0:45-1:20 - Student claim**
   - Sign in as `alex.chan@student.cuhk.edu.hk` with `DemoPass123!`.
   - Open an available item and choose **Submit a claim**.
   - Enter clearly fictional contact information and ownership evidence.
   - Submit and show the **Under review** claim page.

4. **1:20-1:55 - Staff approval**
   - Sign out and sign in as `library.staff@library.cuhk.edu.hk` with `StaffPass123!`.
   - Open the staff workspace, find the pending claim, and show the private claimant details.
   - Choose **Approve & record collection**.
   - Explain that the item becomes collected and any other pending claim is automatically rejected.

5. **1:55-2:20 - Invalid access**
   - Remaining signed in as University Library staff, open a University Sports Centre item URL directly, for example from the staff item list or an existing `/staff/items/<id>` URL for the other tenant.
   - Show the not-found response, or sign in as a student and directly open `/staff` to show the role redirect.

6. **2:20-2:40 - Engineering evidence**
   - Show the README test summary and briefly mention 47 passing RSpec examples, 2 passing Cucumber scenarios, 93.31% coverage, and the GitHub Actions workflow.

For the submitted claim to be approved, the selected available item must not already be claim pending. The seed data intentionally includes a contested item at University Sports Centre so that one approval and the automatic rejection rule can also be demonstrated.
