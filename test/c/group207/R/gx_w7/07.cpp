int h(); template <class T> struct Q { static constexpr T k = h(); }; int g() { return Q<int>::k; }
