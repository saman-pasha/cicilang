#define ATTR __attribute__((nosuch))
ATTR int ha;
int hb __attribute__((bogus));
#ifdef NOPE
const const int skipped;
#endif
const const int hc = 3;
static const char *esc = "\q"; /* a /* b */
static int f1(void) { return 2 ^ 8; }
unsigned long big = 18446744073709551615;
