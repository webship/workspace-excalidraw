Feature: A plan on the whiteboard
  Shapes, a label, an arrow that connects them, and what the canvas holds.

  Scenario: Two steps connected by an arrow
    Given I am on the whiteboard
    Then the canvas should be empty
    When I draw a rectangle
    And I label the rectangle "Start"
    And I draw an ellipse
    And I connect the rectangle to the ellipse with an arrow
    Then an arrow should connect the rectangle to the ellipse
    And the canvas should hold 4 elements
    And the canvas should show the text "Start"

  Scenario: A note beside the plan
    Given I am on the whiteboard
    When I draw a diamond
    And I add the text "Ask the team"
    Then the canvas should hold 1 diamond
    And the canvas should hold 1 text
