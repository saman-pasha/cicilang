struct M { M() noexcept(false); }; struct T { M m; }; struct W { T t; };
static_assert(!noexcept(T()));
static_assert(!noexcept(W()));
static_assert(!noexcept(T{}));
static_assert(!noexcept(new T));
