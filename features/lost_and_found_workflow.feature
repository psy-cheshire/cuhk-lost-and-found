Feature: Facility-scoped lost and found claims
  As a CUHK student
  I want to claim a found item from the facility holding it
  So that collection can be verified without exposing my private details

  Background:
    Given the "Central Campus" zone exists
    And the "University Library" facility exists in "Central Campus"
    And the "University Sports Centre" facility exists in "Central Campus"
    And a student account named "Alex"
    And a staff account named "Library Staff" at "University Library"
    And a found item "Black headphones" at "University Library"

  Scenario: Student claim is approved and collection is recorded
    When I sign in as "Alex"
    And I open the listing for "Black headphones"
    And I submit a claim with contact "alex@student.cuhk.edu.hk" and evidence "Fictional blue case"
    Then I should see the claim is pending review
    When I sign out
    And I sign in as "Library Staff"
    And I open the pending claim for "Black headphones"
    And I approve the claim and record collection
    Then I should see the collection is approved
    And the item "Black headphones" should be collected
    And the claim should be approved

  @allow-rescue
  Scenario: Staff cannot use URL manipulation to review another facility's claim
    Given a student account named "Morgan"
    And a found item "Red bottle" at "University Sports Centre"
    And a claim by "Morgan" for "Red bottle"
    When I sign in as "Library Staff"
    And I try to open the staff claim for "Red bottle"
    Then I should see a not found response
    And the claim for "Red bottle" should remain pending
