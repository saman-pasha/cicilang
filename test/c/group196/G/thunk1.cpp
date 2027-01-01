// a class whose overrides stand in it, in two units' own files: each thunk is one definition in the program
#include <cstdio>
struct L { virtual int f() { return 1; } virtual ~L() {} int l = 1; }; struct R { virtual int g() const { return 2; } virtual ~R() {} int r = 2; };
struct Both : L, R { int f() override { return 10 + l; } int g() const override { return 20 + r; } };
R *make(); int use(R *);
int main() { Both b; R *p = make(); std::printf("%d %d %d %d\n", p->g(), use(&b), b.f(), use(p)); delete p; return 0; }
