template <class T> struct L { static constexpr T t3 = 3; }; static_assert(L<double>::t3 == 3);
