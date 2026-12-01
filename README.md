# CUHK Lost & Found

A course demonstration of a multi-tenant lost-and-found service for CUHK facilities. Students search non-sensitive listings and submit private claims; facility staff review claims and record collection for their own facility only.

> This is a fictional CSCI 3100 course project. It is not affiliated with or endorsed by CUHK. Do not enter real credentials, contact details, ownership evidence, or other sensitive information.

The interface uses a deep purple and warm-gold palette inspired by CUHK branding, with high-contrast white content surfaces and accessible status colours.

## Project information

- **Topic:** CSCI 3100 Fall 2026, Option B - Lost and found for CUHK facilities
- **Final membership:** Gao Ziyue (solo)
- **Repository:** <https://github.com/psy-cheshire/cuhk-lost-and-found>
- **Framework:** Ruby on Rails 8.1.4.1
- **Runtime:** Ruby 3.3.14
- **Databases:** SQLite in development/test, PostgreSQL in production
- **Tests:** RSpec, Cucumber, Capybara, SimpleCov

The Render deployment blueprint is included in [`render.yaml`](render.yaml). A public deployment URL and the final demonstration-video URL must be attached through the course submission channel before the due date.

## Implemented features

### Student workflow

- Register and sign in with a format-validated CUHK email address.
- Browse only available, non-expired items.
- Search by keyword and filter by campus zone, facility, and category.
- See public fields only: title, category, found date, reference, zone, and facility.
- Submit a private claim with contact information and fictional ownership evidence.
- View only their own claims and their review decisions.

### Facility staff workflow

- Sign in to a workspace isolated to their assigned facility.
- Add, edit, and filter that facility's inventory.
- See only claims belonging to that facility.
- Review private claimant contact details and ownership evidence.
- Approve one claim and record collection.

### Core business rules

- An item moves through `available -> claim_pending -> collected`; overdue listings become `expired`.
- A claim can be submitted only while the item is available and unexpired.
- The same user cannot submit duplicate claims for one item.
- Only one claim can be approved for an item. Approval happens in a database transaction and rejects every other pending claim.
- The partial unique database index on approved claims provides a second line of defence against concurrent success.
- Staff cannot read or update another facility's items or claims through direct URLs or parameter changes.
- Public pages never expose claimant contact details, ownership evidence, or staff-only item descriptions.
- Listings default to a 60-day expiry based on their found time.

## Demo accounts and data

`db/seeds.rb` creates three facilities across two campus zones: University Library, University Sports Centre, and Shaw College.

| Role | Email | Password | Facility |
|---|---|---|---|
| Student | `alex.chan@student.cuhk.edu.hk` | `DemoPass123!` | None |
| Student | `morgan.lee@student.cuhk.edu.hk` | `DemoPass123!` | None |
| Staff | `library.staff@library.cuhk.edu.hk` | `StaffPass123!` | University Library |
| Staff | `sports.staff@sports.cuhk.edu.hk` | `StaffPass123!` | University Sports Centre |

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

- **RSpec:** 47 examples, 0 failures
- **Cucumber:** 2 scenarios, 30 steps, all passing
- **SimpleCov line coverage:** 93.31% (293 / 314 relevant application lines)

SimpleCov writes the browsable report to `coverage/index.html`. Coverage includes models, controllers, services, and helpers; generated framework code, specs, config, migrations, and views are excluded.

The GitHub Actions workflow in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) prepares the test database, runs RSpec, runs Cucumber, performs a Brakeman security scan, and uploads the coverage artifact. After the final commit is pushed, link the successful GitHub Actions run for that exact SHA in the final submission.

## TDD/BDD development example

The claim-submission iteration started from US2: "As a student, I want to submit a private claim so that the facility can verify my ownership."

The tests were written first in [`claim_submission_spec.rb`](spec/services/claim_submission_spec.rb) and [`claims_spec.rb`](spec/requests/claims_spec.rb). They specified that a valid claim moves the item to `claim_pending`, expired items cannot be claimed, staff cannot use the student workflow, and duplicate claims from one user fail. The initial implementation lacked those rules and failed. [`ClaimSubmission`](app/services/claim_submission.rb) was then added with a row lock around item state and claim creation. The tests were rerun until all passed.

The equivalent BDD acceptance flow is in [`lost_and_found_workflow.feature`](features/lost_and_found_workflow.feature): search/open a listing, submit a private claim, switch to facility staff, approve collection, and also verify a direct-URL cross-facility rejection.

## Deployment

The app uses `DATABASE_URL` for PostgreSQL in production and exposes `/up` as its health-check endpoint.

To deploy on Render:

1. Push the repository to GitHub.
2. In Render, choose **New > Blueprint** and select this repository.
3. Apply the included [`render.yaml`](render.yaml).
4. After the first deploy, run `bundle exec rails db:seed` from the Render shell if demo records are not present.
5. Visit `/up`, then verify the student and staff demo accounts.
6. Put the resulting public HTTPS URL in this README and in the final course submission.

The real database URL and `SECRET_KEY_BASE` are generated by Render and are not committed.

## Known limitations

- CUHK email ownership is not verified; only the address format is validated.
- Ownership evidence is plain text for the demonstration. File upload and retention policies are out of scope.
- Expired listings are updated when public or staff pages load. A production-scale service would add a scheduled job.
- Claim decisions are final in this small workflow; an audited staff correction flow is not implemented.
- Public deployment and video hosting require owner access to the project's external accounts, so those links must be added after the final push.

## Reused code, libraries, and AI acknowledgement

- Built with Rails and the open-source gems declared in [`Gemfile`](Gemfile), following Rails conventions and the techniques taught in CSCI 3100 lectures.
- No other student's project or past submission was copied or adapted.
- OpenAI Codex was used in December 2026 to help scaffold the application, draft views/tests/documentation, and run verification. The final author remains responsible for understanding, correctness, originality, and every submitted line.

The proposal named Rails 7.x and Ruby 3.3.8. Before final verification, the runtime was deliberately updated to supported, security-patched releases: Ruby 3.3.14 and Rails 8.1.4.1. The implementation continues to use the MVC, ActiveRecord, REST, validation, controller-filter, TDD, and BDD patterns covered by the course lectures.

## Submission checklist

- [ ] Commit and push the final version.
- [ ] Record the successful GitHub Actions run and attach its exact commit SHA.
- [ ] Apply `render.yaml` and add the deployed HTTPS URL.
- [ ] Record a 2-3 minute unedited demonstration of search, claim submission, staff approval, and one rejected access attempt.
- [ ] Add the video link to the course submission channel.

A timing and flow guide for recording the video is available in [`docs/demo-video-script.md`](docs/demo-video-script.md).
