# CUHK Lost & Found

A fictional CSCI 3100 course project: a multi-tenant lost-and-found service for CUHK facilities. Students search non-sensitive listings and submit private claims; facility staff review claims and record collection for their own facility only.

> This project is not affiliated with or endorsed by CUHK. Do not enter real credentials or personal data.

## Project information

- **Repository:** <https://github.com/psy-cheshire/cuhk-lost-and-found>
- **Live demo:** <https://cuhk-lost-and-found-production.up.railway.app>
- **Runtime:** Ruby 3.3.14 and Ruby on Rails 8.1.4.1
- **Databases:** SQLite for development/test; PostgreSQL in production
- **Tests:** RSpec, Cucumber, Capybara, SimpleCov

## Features

- Students can search by keyword and filter listings by facility and category.
- Public pages exclude private claimant information.
- Signed-in students can submit one private claim per item and view their own claims.
- Staff can manage inventory only for their assigned facility.
- Staff can approve or reject claims and record collection.
- Items support available, claim-pending, collected, and expired states.
- Only one claim can succeed for an item; approval rejects the other pending claims.
- Server-side authorization and database constraints prevent cross-role and cross-facility access.

## Demo accounts

| Role | Email | Password | Facility |
|---|---|---|---|
| Student | `alice@student.cuhk.edu.hk` | `demo1234` | None |
| Student | `bella@student.cuhk.edu.hk` | `demo1234` | None |
| Staff | `library@staff.cuhk.edu.hk` | `staff1234` | University Library |
| Staff | `sports@staff.cuhk.edu.hk` | `staff1234` | University Sports Centre |

All seeded names, contact details, and ownership evidence are synthetic.

## Run locally

Requires Ruby 3.3.14, Bundler, and SQLite 3.

```bash
git clone https://github.com/psy-cheshire/cuhk-lost-and-found.git
cd cuhk-lost-and-found
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open <http://127.0.0.1:3000>.

## Verification

Run the complete local checks with:

```bash
bin/verify
```

Latest local verification on 2026-12-05:

- RSpec: 67 examples, 0 failures.
- Cucumber: 3 scenarios and 54 steps.
- SimpleCov line coverage: 97.63% (371/380 relevant application lines).
- RuboCop, Brakeman, and Rails eager loading also passed.

GitHub Actions runs RSpec, Cucumber, and Brakeman on every push to `main` and every pull request:

<https://github.com/psy-cheshire/cuhk-lost-and-found/actions/workflows/ci.yml>

The TDD/BDD example for private claim submission is documented by [`claim_submission_spec.rb`](spec/services/claim_submission_spec.rb), [`claims_spec.rb`](spec/requests/claims_spec.rb), [`ClaimSubmission`](app/services/claim_submission.rb), and [`lost_and_found_workflow.feature`](features/lost_and_found_workflow.feature).

## Known limitations

- CUHK email ownership is not verified; only the address format is validated.
- Ownership evidence is plain text; file upload and retention policies are out of scope.
- Expired listings are updated when public or staff pages load rather than by a scheduled job.
- The free hosting plan can sleep after inactivity.

## Reused code and AI acknowledgement

Built with Rails and the open-source gems declared in [`Gemfile`](Gemfile). OpenAI Codex was used in December 2026 to help scaffold the application, draft views/tests/documentation, and run verification. The final author remains responsible for understanding, correctness, originality, and every submitted line.
