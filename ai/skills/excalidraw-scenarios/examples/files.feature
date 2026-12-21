Feature: Files of the whiteboard
  Exports as downloads, a saved drawing, and a drawing file opened.

  Scenario: An SVG export shows the text
    Given I am on the whiteboard
    When I add the text "Ship it"
    And I export the drawing as SVG
    Then the saved file should be an SVG image
    And the exported image should show the text "Ship it"

  Scenario: Save a drawing, and open one
    Given I am on the whiteboard
    When I draw a rectangle
    And I save the drawing to a file
    Then the saved drawing should hold 1 rectangle
    When I open the drawing file "weekly-plan.json"
    Then the canvas should hold 7 elements
    And the canvas should show the text "Weekly plan"
