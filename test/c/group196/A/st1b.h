#ifdef A_ON
struct sw { char on[50]; };
#else
struct sw { char off[5]; };
#endif
#ifndef SZ
#define SZ 3
#endif
enum { sz = SZ };
static int copied(void) { word_t w[4] = { 1, 2, 3, 4 }; return (int) (w[3] + sizeof(word_t[2])); }
