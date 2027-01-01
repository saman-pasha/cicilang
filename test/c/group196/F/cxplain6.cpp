namespace n { template <class T> T id(T x) { return x; } }
constexpr int a = n::id(3);
