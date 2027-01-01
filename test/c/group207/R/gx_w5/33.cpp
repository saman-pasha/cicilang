template <class T> struct L { static constexpr T t3 = 3; }; static_assert(L<float>::t3 == 3);
