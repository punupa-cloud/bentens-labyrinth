extends GutTest

const SYMBOLS := "äöüÄÖÜß«»–…·×∀∃¬∧∨⊕→↔⇒⇔≡∈∉⊂⊆∪∩∅ℕℤℚℝ≤≥≠≈∞√∑∏²³ⁿ₀₁₂ₙₖᵢ⌊⌋⌈⌉λπΣ"

func test_font_has_all_symbols():
	var font: Font = load("res://ui/main_theme.tres").default_font
	var missing := ""
	for symbol in SYMBOLS:
		if not font.has_char(symbol.unicode_at(0)):
			missing += symbol
	assert_eq(missing, "")
