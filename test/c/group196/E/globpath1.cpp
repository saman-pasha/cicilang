extern "C" int printf(const char *, ...);
struct In { int w = 100; };
struct G { struct In { int w = 1; }; struct N : ::In { }; struct M : In { }; struct O { ::In i; In j; int f() { ::In q; In r; return q.w * 1000 + r.w; } }; ::In k; ::In *p = nullptr; ::In g(::In a) { ::In b = a; b.w++; return b; } };
int main() { printf("%d %d %d %d %d\n", G::N().w, G::M().w, G::O().i.w, G::O().j.w, G::O().f()); G g; printf("%d %d %d\n", g.k.w, g.g(In{5}).w, (int) sizeof(*g.p)); }
