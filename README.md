# CUHK Lost & Found

A course demonstration of a multi-tenant lost-and-found service for CUHK facilities. Students search non-sensitive listings and submit private claims; facility staff review claims and record collection for their own facility only.

> This is a fictional CSCI 3100 course project. It is not affiliated with or endorsed by CUHK. Do not enter real credentials, contact details, ownership evidence, or other sensitive information.

The interface uses a deep purple and warm-gold palette inspired by CUHK branding, with high-contrast white content surfaces and accessible status colours.

## Project information

- **Topic:** CSCI 3100 Fall 2026, Option B - Lost and found for CUHK facilities
- **Final membership:** Gao Ziyue (solo)
- **Repository:** <https://github.com/psy-cheshire/cuhk-lost-and-found>
- **Live demo:** <https://cuhk-lost-and-found-production.up.railway.app>
- **Framework:** Ruby on Rails 8.1.4.1
- **Runtime:** Ruby 3.3.14
- **Databases:** SQLite in development/test, PostgreSQL in production
- **Tests:** RSpec, Cucumber, Capybara, SimpleCov

The Railway deployment configuration is included in [`railway.json`](railway.json). A public deployment URL and the final demonstration-video URL must be attached through the course submission channel before the due date.

## CSCI 3100 requirement mapping

| Course requirement | Implementation | Evidence |
|---|---|---|
| Complete Option B workflow | Search, private claim, staff review, approve/collection, or reject | `app/controllers/`, `features/lost_and_found_workflow.feature` |
| Required item states | Available, claim pending, collected, plus expiry handling | `app/models/item.rb` |
| One successful claim per item | Transactional approval plus partial unique database index | `app/services/claim_approval.rb`, `spec/services/claim_approval_spec.rb` |
| Private claimant data | Contact and evidence shown only to the claimant and facility staff | Request and Cucumber isolation scenarios |
| Authenticated roles | Student and facility-staff roles enforced on the server | `app/controllers/application_controller.rb` |
| Multiple organizations | Four zones and four representative facilities | `db/seeds.rb` |
| Organization isolation | Every staff lookup is scoped through the signed-in user's facility | `app/controllers/staff/` |
| Persistent relational data | SQLite/PostgreSQL with validations and migrations | `db/` |
| Search/filter | Keyword, facility, category, status, and staff inventory filters | `spec/requests/items_spec.rb` |
| Unit and acceptance tests | RSpec and Cucumber, including failure cases | `spec/`, `features/` |
| CI and coverage | GitHub Actions runs tests and audit; SimpleCov is above 80% | `.github/workflows/ci.yml` |
| Reproducible documentation | Setup, seed, run, accounts, test, deployment, limitations | This README |

## Implemented features

### Student workflow

- Register and sign in with a format-validated CUHK email address.
- Student accounts use `@student.cuhk.edu.hk`; staff accounts use `@staff.cuhk.edu.hk`.
- Browse non-expired items that are available or awaiting a claim decision.
- Search by keyword and filter by facility and category.
- See public fields only: title, category, found date, reference, zone, and facility.
- Submit a private claim with contact information and ownership evidence.
- View only their own claims and their review decisions.

### Facility staff workflow

- Sign in to a workspace isolated to their assigned facility.
- Add, edit, and filter that facility's inventory.
- See only claims belonging to that facility.
- Review private claimant contact details and ownership evidence.
- Approve one claim, then mark it collected after handover, or reject an unsupported claim.

### Core business rules

- An item moves through `available -> claim_pending -> collected`; overdue listings become `expired`.
- Multiple users may claim the same item while it remains open and unexpired.
- The same user cannot submit duplicate claims for one item.
- A rejected user can update the same claim with additional evidence while the item remains open.
- Only one claim can be approved for an item. Approval happens in a database transaction and rejects every other pending claim.
- An approved claim remains separate from collection until staff confirm handover.
- Recording collection changes the claim and item status to `Collected`.
- Rejecting the final pending claim reopens the item for future claims.
- The partial unique database index on approved/collected claims provides a second line of defence against concurrent success.
- Staff cannot read or update another facility's items or claims through direct URLs or parameter changes.
- Public pages never expose claimant contact details or ownership evidence.
- Contact details and ownership evidence are filtered from application request logs.
- Listings default to a 60-day expiry based on their found time.

## Demo accounts and data

`db/seeds.rb` creates four representative facilities across four CUHK campus zones:

- Central Campus: University Library
- Front Hill: University Sports Centre
- Top of the Hill: New Asia College
- Rear Hill: Shaw College

The seeded item set demonstrates available, claim-pending, collected, and expired
states across all supported categories. Automatically generated references use
`LF-######`: `LF` means Lost and Found, followed by a six-digit unique
reference. For example, `LF-183204`.

| Role | Email | Password | Facility |
|---|---|---|---|
| Student | `alice@student.cuhk.edu.hk` | `demo1234` | None |
| Student | `bella@student.cuhk.edu.hk` | `demo1234` | None |
| Staff | `library@staff.cuhk.edu.hk` | `staff1234` | University Library |
| Staff | `sports@staff.cuhk.edu.hk` | `staff1234` | University Sports Centre |
| Staff | `newasia@staff.cuhk.edu.hk` | `staff1234` | New Asia College |
| Staff | `shaw@staff.cuhk.edu.hk` | `staff1234` | Shaw College |

All names, emails, contact details, and claim evidence in the seed data are synthetic.

## Local setup

Prerequisites: Git, Ruby 3.3.14, Bundler, and SQLite 3.

```bash
git clone https://github.com/psy-cheshire/cuhk-lost-and-found.git
cd cuhk-lost-and-found
rbenv install 3.3.14
rbenv rehash
bundle config set --local path "vendor/bundle/ruby-3.3.14"
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open <http://127.0.0.1:3000>.

The Ruby-version-specific bundle directory prevents native gems built with a different Ruby installation from being reused.

## Running the tests

```bash
bundle exec rails db:test:prepare
bundle exec rspec
bundle exec cucumber --publish-quiet
```

For the complete automated acceptance run, use:

```bash
bin/verify
```

The detailed rubric-aligned manual checks are in [`docs/acceptance-checklist.md`](docs/acceptance-checklist.md).

Current local results for the submitted implementation:

- **RSpec:** 67 examples, 0 failures
- **Cucumber:** 3 scenarios, 54 steps, all passing
- **SimpleCov line coverage:** 94.19% (373 / 396 relevant application lines)

SimpleCov writes the browsable report to `coverage/index.html`. Coverage includes models, controllers, services, and helpers; generated framework code, specs, config, migrations, and views are excluded.

The GitHub Actions workflow in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) prepares the test database, runs RSpec, runs Cucumber, performs a Brakeman security scan, and uploads the coverage artifact. After the final commit is pushed, link the successful GitHub Actions run for that exact SHA in the final submission.

[![CI](https://github.com/psy-cheshire/cuhk-lost-and-found/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/psy-cheshire/cuhk-lost-and-found/actions/workflows/ci.yml?query=branch%3Amain)

The live deployment was checked directly at `/up`, through both demo roles, and with a cross-facility direct URL that returned 404.

## TDD/BDD development example

The claim-submission iteration started from US2: "As a student, I want to submit a private claim so that the facility can verify my ownership."

The tests were written first in [`claim_submission_spec.rb`](spec/services/claim_submission_spec.rb) and [`claims_spec.rb`](spec/requests/claims_spec.rb). They specified that a valid claim moves the item to `claim_pending`, another user may still claim it, expired items cannot be claimed, and duplicate claims from one user fail. [`ClaimSubmission`](app/services/claim_submission.rb) uses a row lock around claim creation so concurrent requests cannot break these rules.

The BDD acceptance flows in [`lost_and_found_workflow.feature`](features/lost_and_found_workflow.feature) cover claim submission and collection, two claims with one successful collection, and a direct-URL cross-facility rejection.

## Deployment

The app uses `DATABASE_URL` for external PostgreSQL in production and exposes `/up` as its health-check endpoint. Deployment uses Railway's card-free Free plan and a Neon Free PostgreSQL database.

To deploy on Railway:

1. Create a Neon project and copy its pooled PostgreSQL connection string.
2. Push the repository to GitHub.
3. In Railway, create a project and deploy the repository's `main` branch.
4. Railway reads [`railway.json`](railway.json) and builds the included [`Dockerfile`](Dockerfile).
5. Set `DATABASE_URL` to the Neon connection string, `RAILS_ENV=production`, `RAILS_SERVE_STATIC_FILES=true`, and generate a strong `SECRET_KEY_BASE`.
6. Generate a public Railway domain. The Docker entrypoint prepares the database and runs migrations on startup.
7. If demo records are absent, run `bundle exec rails db:seed` once from the Railway service shell.
8. Visit `/up`, then verify the student and staff demo accounts.
9. Put the resulting public HTTPS URL in this README and in the final course submission.

The database URL and `SECRET_KEY_BASE` are configured as hosted environment variables and are not committed.

## Known limitations

- CUHK email ownership is not verified; only the address format is validated.
- Ownership evidence is plain text for the demonstration. File upload and retention policies are out of scope.
- Expired listings are updated when public or staff pages load. A production-scale service would add a scheduled job.
- Staff can approve or reject pending claims, but there is no separate immutable history of each evidence revision.
- The live deployment uses Railway's Free plan, which can sleep after inactivity. The demonstration video must still be recorded and linked.

## Reused code, libraries, and AI acknowledgement

- Built with Rails and the open-source gems declared in [`Gemfile`](Gemfile), following Rails conventions and the techniques taught in CSCI 3100 lectures.
- No other student's project or past submission was copied or adapted.
- OpenAI Codex was used in December 2026 to help scaffold the application, draft views/tests/documentation, and run verification. The final author remains responsible for understanding, correctness, originality, and every submitted line.

The proposal named Rails 7.x and Ruby 3.3.8. Before final verification, the runtime was deliberately updated to supported, security-patched releases: Ruby 3.3.14 and Rails 8.1.4.1. The implementation continues to use the MVC, ActiveRecord, REST, validation, controller-filter, TDD, and BDD patterns covered by the course lectures.

## Submission checklist

- [x] Commit and push the final version.
- [ ] Record the successful GitHub Actions run and attach its exact commit SHA.
- [x] Deploy to Railway and add the public HTTPS URL.
- [ ] Record a 2-3 minute unedited demonstration of search, claim submission, staff approval, and one rejected access attempt.
- [ ] Add the video link to the course submission channel.

A timing and flow guide for recording the video is available in [`docs/demo-video-script.md`](docs/demo-video-script.md).
