# Map layout and key policies

THE KEY CONTRACT. `Map[K, V]` hashes and compares its keys by the key type's
natural equality and hash, `std.collections.natural.eq[K]` and `hash[K]`,
resolved at compile time: an integer key hashes with a multiply-xorshift
mixer and compares with `==`, a `str` key by content, a record key field by
field. nothing is stored in the record and no call is made per probe.
`MapBy[K, V]` is the spelling for a key the type does not carry a hash or
equality for: it stores the two functions and calls them through their
pointers, so a reader can tell from the type name whether a probe is direct
or indirect. they are runtime values because mach cannot yet take a
function as a comptime parameter of a generic (briar-systems/mach#3706,
#3707).

THE KEYED MAP. `Map`'s hash is public arithmetic, so a peer who chooses the
keys can choose keys that collide and make every probe walk the whole
cluster. `MapKeyed[K, V]` is the spelling for a map whose keys an untrusted
peer can influence: a connection id, a header name, an address. it compares
keys by `natural.eq[K]` as `Map` does and hashes them with
`natural.hash_keyed[K]`, SipHash-2-4 over the natural encoding under a key it
stores, which `std.crypto.hash.siphash.random_key` draws. a hash costs more
than `Map`'s mixer, so reach for it where the keys are not the program's own.
whether `Map` itself should be keyed is an open question, not settled here.

THE LAYOUT. three buffers of `cap` slots: keys, values, and one control
byte per slot. a control byte is `EMPTY` (0xFF), `DELETED` (0x80, a
tombstone), or the top seven bits of the key's hash with the high bit clear,
which marks the slot full. the slots fall in aligned groups of eight, whose
control bytes a probe reads as one word and matches against the hash's seven
bits with word arithmetic, so a group's mismatches are rejected together
without touching the key buffer. the probe starts at the group the hash's low
bits choose and steps by a stride that grows a group each step, which visits
every group, and ends at a group with an empty slot. The control buffer retains full hashes for keys that
require a memory walk, natural records wider than two hash words, keyed
hashing, and custom callbacks. This costs eight bytes per slot and allows
growth and compaction to move those entries without recomputing hashes.

the hash a stored function returns is multiplied by an odd constant first,
so one whose high bits are all zero still fills the control byte.

capacity is always a power of two of at least two groups, so the group for a
hash and every probe step is a mask rather than a divide. the invariant is
asserted where the capacity is set. full and deleted slots stay at most seven
eighths of the capacity, so every probe meets an empty slot. a removed slot
whose group still has an empty slot becomes empty again, since no probe has
passed through that group, and only a removal from a full group leaves a
tombstone.

one core serves the three records: each carries a zero-size `policy` field,
the public entry point hands its value to the core, and the core is
generic over the record and the policy and dispatches on `$type_of(p)`, the
same shape `sort` and `heap` use. The metadata layout depends only on the key and policy.
