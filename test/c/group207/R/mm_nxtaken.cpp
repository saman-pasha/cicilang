extern "C" int printf(const char *, ...);
struct T0 { T0(int) {} ~T0() noexcept(false) {} }; struct Q { Q(int) {} };
struct V { int k = 0; void a() noexcept {} void a(int) { throw 1; } void a(Q) noexcept {} virtual void v() noexcept {} virtual void v(int) { throw 2; } void c() { static_assert(!noexcept(a(1))); static_assert(noexcept(a())); static_assert(!noexcept(this->a(1))); static_assert(!noexcept(v(1))); } };
namespace n { struct W { W(int) noexcept {} W(double) { throw 3; } W(const W &) noexcept {} }; }
int f(int) noexcept(sizeof(int) == 8) { throw 4; }
int main() { V v, *p = &v; const V &r = v; printf("%d%d%d%d%d\n", noexcept(p->a()), noexcept(p->a(1)), noexcept(v.a(Q(1))), noexcept(p->v()), noexcept(p->v(1)));
  printf("%d%d%d%d\n", noexcept(n::W(1)), noexcept(n::W(1.5)), noexcept(f(1)), noexcept(n::W(n::W(1))));
  try { v.a(1); } catch (int e) { printf("c%d ", e); } try { p->v(1); } catch (int e) { printf("c%d ", e); } try { n::W w(1.5); } catch (int e) { printf("c%d ", e); } try { f(1); } catch (int e) { printf("c%d\n", e); } p->c(); return 0; }
