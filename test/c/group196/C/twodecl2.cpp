#define COLD __attribute__((cold))
#define A(x) __attribute__((x))


int b1(int x) { return x; }
int b1(int) COLD;
int b1(int) COLD, b2(int);
static int b3(int);
static int b3(int) COLD;
static int b3(int x) { return x; }
static int b3(int) COLD;
static int b3(int) A(hot);
int b2(int x) { return x + b3(x); }
int __attribute__((noinline, unused)) b2(int);
int v1 = 1;
extern int v1 A(aligned(16));
int v2;
extern int v2 A(section("a"));
extern int v2 A(section("b"));
int v3 = 2, v4 = 3;
extern int v3 A(unused), v4 A(weak);
int c1(int) A(sysv_abi);
int c1(int) A(ms_abi);
int c2(int) A(cdecl);
int c2(int);
int c3(int);
int c3(int) A(sysv_abi);
int c4(int) A(noreturn);
int c4(int);
int c5(int) A(ms_abi);
int c5(int x) { return x; }
int c6(int x) { return x; }
int c6(int) A(ms_abi);
[[gnu::cold]] int d1(int);
[[gnu::hot]] int d1(int);
int d2(int x) { return x; }
[[gnu::cold]] int d2(int);
int e1(int) A(visibility("hidden"));
int e1(int) A(visibility("hidden"));
int e2(int) A(error("x"));
int e2(int);
int e3(int);
int e3(int) A(warning("w"));
void f1(const char *, ...) A(sentinel);
void f1(const char *, ...) A(format(printf, 1, 2));
int g1(int x) { return x; } int g1(double) COLD; int g1(int y) COLD; namespace n { int g1(int) COLD; int g2(int); int g2(int) A(ms_abi); } namespace m { int g2(int) A(ms_abi); int g2(int x) { return x; } }
extern "C" { int h1(int); } extern "C" int h1(int) A(internal_linkage); struct S { int m(int) COLD; }; int S::m(int a) { return a; }
int k1;
extern int k1 COLD;
extern int k1 A(unused);
extern int k2;
extern int k2 A(unused);
int k2;
extern int k2 A(retain);
