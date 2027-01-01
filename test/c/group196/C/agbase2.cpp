extern "C" int printf(const char *, ...);
struct A { int a; A(int x) : a(x) {} }; struct M { int m = 7; }; struct L : A { int k = 9; }; struct K : A { int k; };
struct O { L l; int z = 2; }; L mk() { return { 4 }; } int take(L l) { return l.a * 10 + l.k; } L gl{ 8 };
int main() { K k{ 1, 2 }; printf("%d %d\n", k.a, k.k); O o{ { 3 } }; printf("%d %d %d\n", o.l.a, o.l.k, o.z); L r = mk(); printf("%d %d\n", r.a, r.k); printf("%d\n", take({ 6 })); printf("%d %d\n", gl.a, gl.k); L *p = new L{ 2 }; printf("%d %d\n", p->a, p->k); delete p; L arr[2] = { { 1 }, { 2, 3 } }; printf("%d %d %d\n", arr[0].k, arr[1].a, arr[1].k); static L s{ 7 }; printf("%d %d\n", s.a, s.k); printf("%d\n", L{ 5 }.k); L c = r; printf("%d %d\n", c.a, c.k); }
