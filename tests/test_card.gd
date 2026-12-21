extends GutTest

const DATA := {
	"id": "DMATH-W1-LZ1-C1", "title": "Aussagen", "text": "Ein **Satz**.",
	"source": "skript.pdf", "page": 3.0,
}

func test_fields_from_json():
	var card := Card.new(DATA)
	assert_eq(card.id, "DMATH-W1-LZ1-C1")
	assert_eq(card.title, "Aussagen")
	assert_eq(card.text, "Ein **Satz**.")
	assert_eq(card.source, "skript.pdf")
	assert_eq(card.page, 3)

func test_page_is_int():
	assert_eq(typeof(Card.new(DATA).page), TYPE_INT)
