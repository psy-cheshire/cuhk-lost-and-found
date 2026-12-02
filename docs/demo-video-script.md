# 2-3 minute demonstration plan

Run the final committed version with `bin/rails db:seed` first. Keep the browser at a readable zoom level and do not use real personal information.

1. **0:00-0:20 - Problem and accounts**
   - Show the homepage and explain that students search campus facilities while staff manage each facility independently.
   - Point out the course-demonstration disclaimer.

2. **0:20-0:45 - Public search**
   - Open **Browse items**.
   - Search for `bottle` or filter by **Front Hill** group in the facility selector.
   - Show that public listings omit claimant contact details and ownership evidence.

3. **0:45-1:20 - Student claim**
   - Sign in as `alice@student.cuhk.edu.hk` with `demo1234`.
   - Open an available item and choose **Submit a claim**.
   - Enter contact information and ownership evidence.
   - Submit and show the **Under review** claim page.

4. **1:20-1:55 - Staff approval**
   - Sign out and sign in as `library@staff.cuhk.edu.hk` with `staff1234`.
   - Open the staff workspace, find the pending claim, and show the private claimant details.
   - Choose **Approve claim**.
   - Explain that the claimant can now collect from the facility and other pending claims are rejected.
   - Choose **Mark collected** after the handover.
   - Optionally reject another pending claim first to show that the item reopens when no claims remain pending.

5. **1:55-2:20 - Invalid access**
   - Remaining signed in as University Library staff, open a University Sports Centre item URL directly, for example from the staff item list or an existing `/staff/items/<id>` URL for the other tenant.
   - Show the not-found response, or sign in as a student and directly open `/staff` to show the role redirect.

6. **2:20-2:40 - Engineering evidence**
   - Show the README test summary and briefly mention 61 passing RSpec examples, 3 passing Cucumber scenarios, 93.93% coverage, and the GitHub Actions workflow.

The seed data includes a contested item at University Sports Centre so the video can also demonstrate multiple claims and the one-success rule.
