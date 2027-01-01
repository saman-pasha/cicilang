int n; struct S { static constexpr int n = 5; }; struct D : S { int a[n]; }; static_assert(sizeof(D) == 20);
