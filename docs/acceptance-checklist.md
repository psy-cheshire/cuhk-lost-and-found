# Final acceptance checklist

This checklist mirrors the CSCI 3100 final rubric and the Option B rules.

## 1. Reproducible local setup

Install Ruby 3.3.14 and Bundler, then run:

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Expected result:

- The server starts at <http://127.0.0.1:3000>.
- `/up` returns a successful health response.
- The seed command reports 4 zones, 4 facilities, 6 users, 11 items, and 5 claims.

## 2. One-command automated verification

Run:

```bash
bin/verify
```

Expected result:

- RSpec reports 67 examples and 0 failures.
- SimpleCov reports at least 80% coverage; the current result is 94.19%.
- Cucumber reports 3 scenarios, 54 steps, and 0 failures.
- RuboCop reports no offenses.
- Brakeman reports no security warnings.
- Rails eager loading succeeds.

The command runs the suites sequentially because RSpec and Cucumber share the SQLite test database.

## 3. Option B core workflow

### Story 1: Search listings

1. Open **Browse items** while signed out.
2. Search for `bottle`.
3. Filter by **University Sports Centre** and **Sports equipment**.

Expected result: matching open items appear, including items already awaiting review. Public pages do not show claim contact details or ownership evidence.

### Story 2: Submit a claim

1. Sign in as `alice@student.cuhk.edu.hk` with `demo1234`.
2. Open an available item and choose **Submit a claim**.
3. Enter contact information and ownership evidence.

Expected result: the claim is created as **Pending review**, and the item state becomes **Claim pending**. The student can see only their own claims.

### Story 3: Staff approval and collection

1. Sign out and sign in as `library@staff.cuhk.edu.hk` with `staff1234`.
2. Open the pending claim from the Library workspace.
3. Choose **Approve claim**.
4. After handover, choose **Mark collected**.

Expected result: approval shows **Claim approved** and tells the claimant where to
collect the item. Marking collected changes the claim and item states to
**Collected**.

## 4. Business-rule failure checks

### One successful claim

The seeded **Red water bottle** at University Sports Centre has two pending claims.

1. Sign in as `sports@staff.cuhk.edu.hk` with `staff1234`.
2. Approve one of its claims.

Expected result: exactly one claim becomes approved and the other becomes rejected.
After **Mark collected**, the item becomes collected. Processing the rejected claim
must fail.

### Expired listing

In a Rails console, create an item with `expires_at` earlier than the current time, then open or reload the public listings.

Expected result: the item becomes **Expired** and cannot accept a new claim.

### Duplicate claim

Submit a claim with Alice, then sign in as Bella and submit a second claim for the same item.

Expected result: both users have pending claims while the item remains visible. A second claim by either user is rejected.

### Claim rejection

1. Sign in as Library Staff and reject Bella's pending claim for the headphones.

Expected result: that claim becomes **Rejected** and the item returns to **Available**.

The rejected student can then open **Update claim**, add more evidence, and submit
again. The claim returns to **Pending review** without creating a duplicate record.

## 5. Authentication, roles, and direct-URL isolation

### Student cannot enter staff workspace

1. Sign in as a student.
2. Visit `/staff`.

Expected result: redirect to the homepage with a message that facility staff access is required.

### Staff cannot enter student claim workflow

1. Sign in as a staff account.
2. Visit `/claims` or `/items/<id>/claims/new`.

Expected result: redirect to the homepage with a message that a student account is required.

### Library staff cannot access Sports Centre records

1. Sign in as Library Staff.
2. Visit a University Sports Centre claim URL such as `/staff/claims/<sports-claim-id>`.
3. Repeat with a Sports Centre item URL such as `/staff/items/<sports-item-id>`.

Expected result: both requests return **404 Not found**. Staff controllers scope records through the signed-in staff member's facility.

## 6. Persistence, validation, and filters

- Create a found item as staff; reload the page and confirm it persists.
- Submit an invalid registration or item form; confirm visible validation errors.
- Search by title, category, facility, or zone name.
- Filter public listings by facility and category.
- Filter staff inventory by keyword, status, and category.
- Confirm every item defaults to a 60-day expiry unless a valid expiry is supplied by the model.

## 7. Test quality and evidence

Review these files:

- `spec/services/claim_submission_spec.rb`: multiple claimants, duplicate claim, expiry, and role rejection.
- `spec/services/claim_approval_spec.rb`: one successful claim, automatic rejection, second approval failure, cross-facility denial.
- `spec/services/claim_collection_spec.rb`: approved-to-collected transition and authorization.
- `spec/services/claim_rejection_spec.rb`: reopen item, other claims remaining, cross-facility denial.
- `spec/requests/staff_spec.rb`: server-side direct-URL isolation.
- `features/lost_and_found_workflow.feature`: end-to-end claim, one-success rule, and isolation scenarios.

The README explains one TDD/BDD iteration and links the tests to implementation.

## 8. Final submission evidence

Before submitting, confirm all of the following are accessible:

- [ ] Public GitHub repository URL.
- [ ] Exact commit SHA that matches the submitted version.
- [ ] Successful GitHub Actions run for that SHA.
- [x] Public HTTPS deployment URL.
- [ ] Demo accounts for two roles and at least two facilities.
- [ ] README with setup, seeding, run, and test instructions.
- [ ] README coverage result and reproduction method.
- [ ] Reused-code and AI acknowledgement.
- [ ] 2-3 minute video link showing the main workflow and one denied action.
- [ ] Course demonstration disclaimer is visible in the application.
