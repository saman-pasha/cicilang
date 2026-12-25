extern "C" int printf(const char *, ...);
struct Base { int v = 1; static int s; using T = char; enum { K = 5 }; template <class X> int tm(X) const { return 1; } int operator()(int) const { return 1; } virtual int vf() const { return 1; } }; int Base::s = 10;
struct Mid : virtual Base { int o = 0; }; struct Oth : virtual Base { int v = 2; static int s; using T = long; enum { K = 6 }; template <class X> int tm(X) const { return 2; } int operator()(int) const { return 2; } int vf() const override { return 2; } }; int Oth::s = 20;
struct Bot : Mid, Oth { int in() const { return v * 10 + s; } T tt = 0; int cv() const { return vf(); } };
int main() { Bot b; b.v = 7; printf("%d %d %d %zu %d %d %d\n", b.v, b.Oth::v, b.Mid::v, sizeof(b.tt), b.s, b.in(), b.cv()); printf("%d %d %d\n", b.tm(1), b(3), b.vf()); Bot *p = &b; const Mid &m = b; printf("%d %d %d\n", p->v, m.v, m.vf()); int Bot::*q = &Bot::v; printf("%d\n", b.*q); }
