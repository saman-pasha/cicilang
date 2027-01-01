enum { E8 = _Alignof(word *) };
static inline int qb2(void) { return sizeof(word[W2]) + E8 - 8; }
