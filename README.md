# CUHK Lost & Found

A fictional course demonstration of a multi-tenant lost-and-found service for CUHK facilities. Students search non-sensitive listings and submit private claims; facility staff review claims and record collection for their own facility only.

<<<<<<< HEAD
> This is a fictional CSCI 3100 course project. It is not affiliated with or endorsed by CUHK. Do not enter real credentials, contact details, ownership evidence, or other sensitive information.

## Project information

- **Topic:** Lost and found for CUHK facilities
- **Repository:** <https://github.com/psy-cheshire/cuhk-lost-and-found>
- **Live demo:** <https://cuhk-lost-and-found-production.up.railway.app>
- **Framework:** Ruby on Rails 8.1.4.1
- **Runtime:** Ruby 3.3.14
- **Databases:** SQLite in development/test, PostgreSQL in production
- **Tests:** RSpec, Cucumber, Capybara, SimpleCov
=======
> This project is not affiliated with or endorsed by CUHK. Do not enter real credentials, contact details, ownership evidence, or other sensitive information.

## Project information

- **Topic:**  Option B - Lost and found for CUHK facilities
- **Final membership:** Gao Ziyue (solo)
- **Repository:** <https://github.com/psy-cheshire/cuhk-lost-and-found>
- **Live demo:** <https://cuhk-lost-and-found-production.up.railway.app>
- **Runtime:** Ruby 3.3.14 and Ruby on Rails 8.1.4.1
- **Databases:** SQLite in development/test; PostgreSQL in production
>>>>>>> 4b78f0e (Refine README)

## Implemented features

- Students can search by keyword and filter listings by facility and category.
- Public pages expose only non-sensitive item details.
- Signed-in students can submit one private claim per item and view their own claims.
- Facility staff can manage and filter inventory for their assigned facility only.
- Staff can review private claimant details, approve or reject a claim, and record collection after handover.
- Items support available, claim-pending, collected, and expired states.
- Only one claim can succeed for an item; approval rejects the other pending claims.
- Server-side role checks and facility-scoped queries prevent cross-role and cross-facility access.
- Validation, request-log filtering, and a partial unique database index protect business rules and private data.

## Demo accounts

| Role | Email | Password | Facility |
|---|---|---|---|
| Student | `alice@student.cuhk.edu.hk` | `demo1234` | None |
| Student | `bella@student.cuhk.edu.hk` | `demo1234` | None |
| Staff | `library@staff.cuhk.edu.hk` | `staff1234` | University Library |
| Staff | `sports@staff.cuhk.edu.hk` | `staff1234` | University Sports Centre |

The seed data also includes New Asia College and Shaw College staff accounts. All demo names, contact details, and ownership evidence are synthetic.

## Local setup

Prerequisites: Git, a Ruby version manager such as rbenv, Ruby 3.3.14, Bundler, and SQLite 3.

```bash
git clone https://github.com/psy-cheshire/cuhk-lost-and-found.git
cd cuhk-lost-and-found
ruby -v  # must report 3.3.14
bundle config set --local path "vendor/bundle/ruby-3.3.14"
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open <http://127.0.0.1:3000>.

## Tests and development evidence

Run all tests and coverage with:

```bash
bin/verify
```

`bin/verify` prepares the test database and runs RSpec, Cucumber, RuboCop, Brakeman, and Rails eager loading.

Latest local verification on 2026-12-05:

- RSpec: 67 examples, 0 failures
- Cucumber: 3 scenarios and 54 steps, all passing
- SimpleCov line coverage: 94.19% (373/396 relevant application lines)

SimpleCov writes the browsable report to `coverage/index.html`. Coverage includes models, controllers, services, and helpers; framework code, configuration, migrations, and views are excluded.

TDD/BDD iteration example: US2 states, "As a student, I want to submit a private claim so that the facility can verify my ownership." Tests in [`claim_submission_spec.rb`](spec/services/claim_submission_spec.rb) and [`claims_spec.rb`](spec/requests/claims_spec.rb) define duplicate, expiry, and multi-claim rules before [`ClaimSubmission`](app/services/claim_submission.rb) implements them with a locked transaction. The corresponding Cucumber flow is in [`lost_and_found_workflow.feature`](features/lost_and_found_workflow.feature).

CI evidence for the submitted version: **TO BE ADDED**

## Known limitations

- CUHK email ownership is not verified; only the address format is validated.
- Ownership evidence is plain text; file upload and retention policies are out of scope.
- Expired listings are updated when public or staff pages load rather than by a scheduled job.
- Evidence revisions do not have a separate immutable history.
- The free hosting plan can sleep after inactivity.

## Reused code, libraries, and AI acknowledgement

<<<<<<< HEAD
- Built with Rails and the open-source gems declared in [`Gemfile`](Gemfile).
- OpenAI Codex was used in December 2026 to help scaffold the application, draft views/tests/documentation, and run verification. 
=======
- The project uses Rails and the open-source gems declared in [`Gemfile`](Gemfile).
- OpenAI Codex was used to help scaffold the application, draft views/tests/documentation, and run verification. The final author remains responsible for understanding, correctness, originality, and every submitted line.
>>>>>>> 4b78f0e (Refine README)
