// a set of functions for a pointer to a noexcept function ([over.over]/3, [conv.fctptr]; 1.6.214)
int g(int) noexcept; int g(int, int); int (*q)(int) noexcept = g; int (*r)(int, int) = g; int (*s)(int) = &g; void u(int (*)(int) noexcept); void v() { u(g); int (*w)(int) noexcept = &g; }
int d1(int) noexcept { return 1; } int d1(double) { return 2; } int (*da)(int) noexcept = d1; namespace n { int e(int) noexcept; int e(); } int (*ea)(int) noexcept = n::e; int (*eb)(int) noexcept = &n::e;
int h(int); int h(int, int); int (*ha)(int, int) noexcept = h;
