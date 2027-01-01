extern "C" int puts(const char *);
extern "C" int printf(const char *, ...);
extern "C" unsigned long strlen(const char *);
struct S { int n; };
static unsigned long strlen(const S &s) { return s.n; }
unsigned long (*g)(const char *) = strlen; unsigned long (*g1)(const S &) = strlen;
int main() { unsigned long (*p)(const char *) = strlen; return (int)(p("abc") + g("ab") + g1(S{4})) - 9; }
