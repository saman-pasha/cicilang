// 1.6.214: a tag that a record's member defines, before the file's of its name: the file's own is the bare name's after the record
extern "C" int printf(const char *, ...);
struct A { struct S { int v; } s; S t; char pad[sizeof(S)]; enum { E = sizeof(S) }; }; struct S { double v; }; int a[sizeof(S)]; enum { K = sizeof(S), O = __builtin_offsetof(A, t) }; struct S2 { S s; }; static_assert(sizeof(S2) == 8, ""); template <int N> struct I { int k[N]; }; I<sizeof(S)> i; S arr[2] = { { 1.5 }, { 2.5 } };
int main() { int b[sizeof(S)]; S l = { 0.5 }; A x = {}; x.s = { 3 }; printf("%d %d %d %d %d %d %d %d\n", (int)sizeof(a), K, O, (int)sizeof(i), (int)sizeof(b), (int)sizeof(A), (int)sizeof(x.pad), (int)A::E); printf("%g %g %d %d\n", arr[1].v, l.v, x.s.v, (int)sizeof(arr)); return 0; }
