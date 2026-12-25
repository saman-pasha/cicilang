extern "C" int printf(const char *, ...); struct G { ~G() { printf("~G "); } };
void t() { throw 3; }
struct P { P() {} P(const P &) { t(); } P &operator=(const P &) { t(); return *this; } }; struct Q { P p; int k = 2; };
struct R { R() { t(); } }; struct S { R r; }; struct D { int v = (t(), 1); };
struct N { N() noexcept {} N(const N &) noexcept { printf("copy "); } }; struct NN { N n[2]; };
struct V { virtual void f() { t(); } virtual void g() noexcept { printf("g "); } virtual ~V() {} };
struct W : V { void f() noexcept override { printf("Wf "); } void g() noexcept override { printf("Wg "); } };
struct X : V { void f() override { t(); }  };
void nt() noexcept { printf("nt "); }
template <class F> void tr(F f) { try { G g; f(); printf("ok "); } catch (int e) { printf("caught %d ", e); } printf("\n"); }
int main() {
  Q q; tr([&] { Q r = q; }); tr([&] { Q r; r = q; }); tr([] { S s; }); tr([] { D d; }); tr([] { NN a; NN b = a; });
  V v; W w; X xo; X *x = &xo; V &rv = v, &rw = w; tr([&] { rv.f(); }); tr([&] { rw.f(); }); tr([&] { w.f(); W *p = &w; p->f(); rv.g(); rw.g(); }); tr([&] { x->f(); }); tr([] { V *b = new X; delete b; });
  void (*p)() noexcept = nt; void (*u)() = t; void (V::*m)() = &V::f; void (W::*mn)() noexcept = &W::f; tr([&] { p(); }); tr([&] { u(); }); tr([&] { (v.*m)(); }); tr([&] { (w.*mn)(); });
  return 0;
}
