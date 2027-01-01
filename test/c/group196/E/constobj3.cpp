// aggregates whose items are objects written by their class's name
extern "C" int printf(const char *, ...);
struct S { int a; constexpr S(int x) : a(x) {} constexpr int f() const { return a; } }; struct T { S s[2]; int k; };
const T t = { { S(5), 6 }, 7 }; T t2 = { { 8, 9 }, 7 }; const S m[2][2] = { { 1, 2 }, { 3, 4 } };
struct U { S s; int k; S t; }; U u{ S(5), 7, S(3) }; U u2{ 5, 7, 3 };
int main() { T l = { { S(5), 6 }, 7 }; printf("%d %d %d %d %d %d %d\n", t.s[0].a, t.s[1].a, t2.s[1].f(), m[1][0].a, l.s[1].a, u.t.a, u2.s.a); return 0; }
