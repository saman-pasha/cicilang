int n; struct S { static constexpr int n = 5; }; struct D : S { static constexpr int w = n; }; static_assert(D::w == 5);
