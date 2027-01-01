/* ... the second: its names of the first's, each of another kind or value */
extern int count; enum { P2 = 40, P0 }; typedef char *shared_t; struct st { double d[4]; };
const char *names_b[] = { "two", "three" }; static long same(shared_t x) { return x[0] + P2; }
int both(int a) { l: if (a < 0) { a++; goto l; } return a * 2; }
int use_b(void) { struct st s = { { P0 } }; char t[] = "b"; return (int)same(t) + count + (int)sizeof s + (int)s.d[0]; }
