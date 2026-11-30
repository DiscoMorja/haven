@tool
class_name DetRng
extends RefCounted
## Deterministic integer PRNG (xorshift32). The same seed gives the same sequence on every
## platform and Godot version, because it never touches Godot's RNG or floats.
## The combat sim never uses randomness. This is for shops, events, bots and tests.

const MASK := 0xFFFFFFFF

var state: int


func _init(seed_value: int = 1) -> void:
	state = mix(seed_value)
	if state == 0:
		state = 0x9E3779B9


func next_u32() -> int:
	var x := state
	x ^= (x << 13) & MASK
	x ^= x >> 17
	x ^= (x << 5) & MASK
	state = x
	return x


## An int in [0, n). Modulo bias is negligible for the small n we use.
func below(n: int) -> int:
	assert(n > 0)
	return next_u32() % n


## An int in [lo, hi], inclusive.
func range_int(lo: int, hi: int) -> int:
	return lo + below(hi - lo + 1)


func pick(items: Array) -> Variant:
	return items[below(items.size())]


## Hashes two ints into a 32-bit seed. Use it to derive sub-seeds, e.g.
## DetRng.new(DetRng.mix(run_seed, round_index)). Never use hash() for this: it isn't
## guaranteed stable across Godot versions.
static func mix(a: int, b: int = 0) -> int:
	return _fmix32(_fmix32(a & MASK) ^ ((b & MASK) + 0x9E3779B9 & MASK))


## MurmurHash3's 32-bit finalizer.
static func _fmix32(h: int) -> int:
	h &= MASK
	h ^= h >> 16
	h = _mul32(h, 0x85EBCA6B)
	h ^= h >> 13
	h = _mul32(h, 0xC2B2AE35)
	h ^= h >> 16
	return h


## (a * b) mod 2^32 for 32-bit a and b, split so no intermediate overflows 64 bits.
static func _mul32(a: int, b: int) -> int:
	var lo := a * (b & 0xFFFF)
	var hi := (a * (b >> 16)) & 0xFFFF
	return (lo + (hi << 16)) & MASK
