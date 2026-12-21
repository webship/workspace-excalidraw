Feature: Changes taken back
  Select, delete, undo and redo.

  Scenario: Undo a delete, then redo it
    Given I am on the whiteboard
    When I draw a rectangle
    And I draw an ellipse
    And I select the ellipse
    And I delete the selection
    Then the canvas should hold 1 element
    When I undo
    Then the canvas should hold 2 elements
    When I redo
    Then the canvas should hold 1 element
    And I should not be able to redo
