extern "C" int printf(const char *, ...);
struct Tok { enum Kind { Num = 3, Op } kind; double val; };
struct A { enum K { X = 1, Y } k; }; struct B { enum { X = 5, Z } k; int q; }; struct C2 { enum K { X = 9 } k[2]; enum class E2 { P, Q } e; }; int X = 100;
Tok g1 = { Tok::Op, 1.5 }; Tok arr[] = { { Tok::Num, 1 }, { Tok::Op, 2 } }; const B cb = { B::Z, 3 };
Tok mk(Tok::Kind k) { return { k, 7 }; } int cnt(const Tok *t, int n, Tok::Kind k) { int r = 0; for (int i = 0; i < n; i++) if (t[i].kind == k) ++r; return r; }
template <class T> int first() { return T::X; } template <Tok::Kind K> int kk() { return K; }
int main() {
  Tok t = g1; t.kind = Tok::Num; Tok u = { Tok::Op }; Tok *p = &u; printf("%d %d %d %g\n", t.kind, u.kind, p->kind == Tok::Op, mk(Tok::Num).val); switch (t.kind) { case Tok::Num: printf("num\n"); break; case Tok::Op: printf("op\n"); }
  A a{ A::Y }; B b; b.k = B::Z; C2 c{ { C2::X }, C2::E2::Q }; printf("%d %d %d %d %d %d %d\n", A::X, B::X, C2::X, X, a.k, b.k, (int)c.e); printf("%d %d %d %d %zu %zu %d\n", cnt(arr, 2, Tok::Op), first<A>(), first<B>(), kk<Tok::Num>(), sizeof(Tok), sizeof(B), cb.k);
}
