COMMON(int) bset(box *b);
static inline int bget(box *b) { return ((box *)b)->n; }
