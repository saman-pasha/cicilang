extern "C" int printf(const char *, ...);
struct L { const char *n; L(const char *n) : n(n) {} L(const L &o) : n(o.n) {} ~L() {} };
L mk() { L a("p"); return a; } L mk2(bool f) { L a("p"), b("q"); if (f) return a; return b; }
int main() { L a = mk(); L b = mk2(true); printf("%s %s\n", a.n, b.n); return 0; }
