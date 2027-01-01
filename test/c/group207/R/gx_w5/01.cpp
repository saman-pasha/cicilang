struct S { static constexpr const char *s = "abc"; }; struct D : S { static constexpr char c = s[1]; }; static_assert(D::c == 'b');
