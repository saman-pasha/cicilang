struct inc3 pool[3]; struct inc3 *e4(void) { struct inc3 *n = &pool[1]; n = pool; int k = pool; return n; }
struct inc3 *g5(void) { struct inc3 loc[2]; struct inc3 *n = loc; n = &loc[1]; { int loc = 1; n = loc; } return loc; }
struct H { struct inc3 mem[2]; int ok; }; int h1(struct H *h) { struct inc3 *n = h->mem; int mem; n = mem; return h->mem + h->ok; }
