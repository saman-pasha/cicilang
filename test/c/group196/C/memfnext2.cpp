extern "C" int printf(const char *, ...);
struct C { int v; int m(); int k() { return v; } virtual int w(); };
int (C::*pm)() = &C::m; int (C::*pk)() = &C::k; int (C::*tab[])() = { &C::m, &C::k, &C::w };
int C::w() { return 9; }
int main() { C c; c.v = 4; printf("%d %d %d %d\n", (c.*pm)(), (c.*pk)(), (c.*tab[0])(), (c.*tab[2])()); }
int C::m() { return v + 1; }
