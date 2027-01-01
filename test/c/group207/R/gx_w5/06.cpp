template <class T> struct T1 { static constexpr T v = T(3); }; struct U { static constexpr long l = T1<long>::v + 4; }; static_assert(U::l == 7);
