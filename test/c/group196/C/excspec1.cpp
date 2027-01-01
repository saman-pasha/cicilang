int f(int);
int f(int) noexcept;
int g(int) noexcept;
int g(int);
int h(int);
int h(int) __attribute__((nothrow));
int h(int);
int k(int) { return 1; }
int k(int) noexcept;
struct S { int m(int); int n(int) noexcept; };
int S::m(int) noexcept { return 1; }
int S::n(int) { return 1; }
int l(int); int l(long) noexcept; int l(int);
int p(int) noexcept(true);
int p(int) noexcept(false);
int q(int) noexcept(false);
int q(int);
