/* cicilang 1.6.214: a memory order that the operation takes not, with the notes of the macros that write it */
int b;
#define REL __ATOMIC_RELEASE
#define LOAD(p, o) __atomic_load_n(p, o)
int f(void) { return __atomic_load_n(&b, __ATOMIC_RELEASE); }
int g(void) { return __atomic_load_n(&b, REL); }
int h(void) { return LOAD(&b, REL) + LOAD(&b, 9); }
int i(void) { return __atomic_exchange_n(&b, 1, 9) + __atomic_fetch_add(&b, 1, -1); }
