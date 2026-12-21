Feature: The site answers, and the whiteboard draws, undoes and exports
  As the owner of the site
  I want drawing, undo and an export to work on the board
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The site has no accounts: each scenario opens the board, which starts empty.

  @critical
  Scenario: The board answers, empty
    Given I am on the whiteboard
    Then the whiteboard should be ready
    And the canvas should be empty
    And the "Selection" tool should be active

  Scenario: Draw, label and connect two shapes
    Given I am on the whiteboard
    When I draw a rectangle
    And I label the rectangle "Start"
    And I draw an ellipse
    And I connect the rectangle to the ellipse with an arrow
    Then the canvas should hold 4 elements
    And an arrow should connect the rectangle to the ellipse

  Scenario: Undo and redo a delete
    Given I am on the whiteboard
    When I draw a diamond
    And I select the diamond
    And I delete the selection
    Then the canvas should be empty
    When I undo
    Then the canvas should hold 1 diamond
    When I redo
    Then the canvas should be empty

  Scenario: Export an SVG image with its text
    Given I am on the whiteboard
    When I add the text "Ship it"
    And I export the drawing as SVG
    Then the saved file should be an SVG image
    And the exported image should show the text "Ship it"

  Scenario: Reset the canvas
    Given I am on the whiteboard
    When I draw a rectangle
    And I reset the canvas
    Then the canvas should be empty
