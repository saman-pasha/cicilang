// 1.6.214: ... of the same members, in functions and members
extern "C" int printf(const char *, ...);
typedef struct { int a; } T; typedef struct { int a; } U; typedef enum { x1, x2 } V; typedef const T CT;
int f(T) { return 1; } int f(U) { return 2; } int f(V) { return 3; } int f(T *) { return 4; } int f(U *) { return 5; } int f(const T *) { return 6; } int g(const U &); int g(const T &) { return 7; } int g(const U &) { return 8; }
struct S { int m(T) { return 1; } int m(U) { return 2; } int k(const T &) const; int k(const U &) const; }; int S::k(const T &) const { return 3; } int S::k(const U &) const { return 4; } int operator+(T, T) { return 1; } int operator+(U, U) { return 2; }
void w(const T); void w(T t) { printf("w%d\n", t.a); }
int main() { T t{1}; U u{2}; const T c{3}; S s; printf("%d %d %d %d %d %d %d %d\n", f(t), f(u), f(x2), f(&t), f(&u), f(&c), g(t), g(u)); printf("%d %d %d %d %d %d\n", s.m(t), s.m(u), s.k(t), s.k(u), t + t, u + u); w(c); }
