## Parses a text level into a Board.
class_name Level
extends RefCounted

const LEGEND := {
	"#": "wall",
	".": "floor",
}


static func parse(source: String) -> Board:
	var normalized := source.replace("\r\n", "\n").replace("\r", "\n")
	var lines := normalized.strip_edges().split("\n", false)
	assert(not lines.is_empty(), "Level cannot be empty")

	var width := lines[0].length()
	assert(width > 0, "Level cannot have empty rows")

	var board := Board.new()
	board.size = Vector2i(width, lines.size())

	for y in lines.size():
		var line: String = lines[y]
		assert(line.length() == width, "Level rows must have equal width")

		for x in width:
			var symbol := line.substr(x, 1)
			assert(LEGEND.has(symbol), "Unknown level symbol: " + symbol)
			board.tiles[Vector2i(x, y)] = LEGEND[symbol]

	return board
