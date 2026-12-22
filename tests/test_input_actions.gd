extends GutTest

const ACTIONS := [
	"answer_1", "answer_2", "answer_3", "answer_4", "confirm",
	"move_up", "move_down", "move_left", "move_right",
]

func test_all_actions_have_a_key():
	for action in ACTIONS:
		assert_true(InputMap.has_action(action), action + " is missing")
		if InputMap.has_action(action):
			assert_gt(InputMap.action_get_events(action).size(), 0, action + " has no key")
