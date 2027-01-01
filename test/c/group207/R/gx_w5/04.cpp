struct S { static constexpr double d = 2.5; static constexpr int di = (int)d; static constexpr int e = d; }; static_assert(S::di == 2 && S::e == 2);
