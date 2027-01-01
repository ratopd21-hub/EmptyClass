extends Node

signal puzzle_solved

const REQUIRED_SYMBOLS := ["circle", "triangle", "square", "cross"]
var submitted_symbols: Array[String] = []

func submit_symbol(symbol_id: String) -> bool:
    if not REQUIRED_SYMBOLS.has(symbol_id):
        return false
    if submitted_symbols.has(symbol_id):
        return false
    submitted_symbols.append(symbol_id)
    if is_solved():
        puzzle_solved.emit()
        GameState.ending_unlocked = true
    return true

func is_solved() -> bool:
    if submitted_symbols.size() != REQUIRED_SYMBOLS.size():
        return false
    for symbol_id in REQUIRED_SYMBOLS:
        if not submitted_symbols.has(symbol_id):
            return false
    return true

func reset() -> void:
    submitted_symbols.clear()
