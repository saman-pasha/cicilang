/* the line, the file and the column that clang gives as constants in C++ (1.6.218, ccl_srcloc_lit/4) */
static int gl = __builtin_LINE();
const char *f = __builtin_FILE();
enum { E = __builtin_LINE() };
int a[__builtin_LINE()];
static int g2 = 1 +
 __builtin_LINE();
int c = __builtin_COLUMN();
int main(void) { static int s = __builtin_LINE(); return gl + g2 + E + sizeof a / sizeof a[0] + s - 29; }
