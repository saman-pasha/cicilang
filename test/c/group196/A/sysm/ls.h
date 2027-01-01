static word_t lsa[WIDTH] = {1, 2, 3};
#ifndef MINE
#define MINE 9
#endif
static inline int lsum(void) { word_t s = 0; for (int i = 0; i < WIDTH; i++) s += lsa[i]; return s + MINE; }
static signed char lsc = 300;
static int lsu(void) { signed char c = 400; return c; }
