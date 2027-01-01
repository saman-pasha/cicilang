template <class T> struct Q { static constexpr T k = T(1) / T(0); }; int g() { return Q<int>::k; }
