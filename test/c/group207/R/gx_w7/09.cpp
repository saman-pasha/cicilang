template <class T> struct Q { static constexpr T k = 1 / 0; }; int g() { return Q<int>::k; }
