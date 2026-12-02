Feature: Facility-scoped lost and found claims
  As a CUHK student
  I want to claim a found item from the facility holding it
  So that collection can be verified without exposing my private details

  Background:
    Given the "Central Campus" zone exists
    And the "Front Hill" zone exists
    And the "University Library" facility exists in "Central Campus"
    And the "University Sports Centre" facility exists in "Front Hill"
    And a student account named "Alex"
    And a staff account named "Library Staff" at "University Library"
    And a found item "Black headphones" at "University Library"

  Scenario: Student claim is approved and collection is recorded
    When I sign in as "Alex"
    And I open the listing for "Black headphones"
    And I submit a claim with contact "alex@student.cuhk.edu.hk" and evidence "Blue case mark"
    Then I should see the claim is pending review
    When I sign out
    And I sign in as "Library Staff"
    And I open the pending claim for "Black headphones"
    And I approve the claim
    Then I should see the claim is approved
    When I mark the approved claim collected
    Then I should see collection is recorded
    And the item "Black headphones" should be collected
    And the claim should be collected

  @allow-rescue
  Scenario: Staff cannot use URL manipulation to review another facility's claim
    Given a student account named "Morgan"
    And a found item "Red bottle" at "University Sports Centre"
    And a claim by "Morgan" for "Red bottle"
    When I sign in as "Library Staff"
    And I try to open the staff claim for "Red bottle"
    Then I should see a not found response
    And the claim for "Red bottle" should remain pending

  Scenario: Multiple claims are accepted but only one collection succeeds
    Given a student account named "Morgan"
    And a staff account named "Sports Staff" at "University Sports Centre"
    And a found item "Red bottle" at "University Sports Centre"
    And a claim by "Alex" for "Red bottle"
    And a claim by "Morgan" for "Red bottle"
    When I sign in as "Sports Staff"
    And I open the pending claim for "Red bottle"
    And I approve the claim
    Then the claim should be approved
    And all other claims for "Red bottle" should be rejected
    When I mark the approved claim collected
    Then the item "Red bottle" should be collected
    And the claim should be collected
