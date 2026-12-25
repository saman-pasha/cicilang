void g() noexcept; void g(int); void g(double) noexcept;
void h() noexcept; void h(int) noexcept;
void i(); void (&r)() = i; void (&q)() noexcept = h; typedef void F(); F k; typedef void G() noexcept; G l;
struct M { M() noexcept(false); }; struct T { M m; }; struct U { int a; }; struct V { M m; V(); }; struct W { T t; };
static_assert(noexcept(g()) && !noexcept(g(1)) && noexcept(g(1.0)) && noexcept(h()) && noexcept(h(2)));
static_assert(!noexcept((i)()) && noexcept((h)()) && !noexcept(r()) && noexcept(q()) && !noexcept(k()) && noexcept(l()));
static_assert(noexcept(U()) && !noexcept(V()));
