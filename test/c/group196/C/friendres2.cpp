// ... an operator's, of a class template's instance (1.6.214)
template <class R> class Q { R v_{}; public: explicit Q(R v) : v_(v) {} friend constexpr auto operator<=>(Q a, Q b) { return a.v_ < b.v_ ? -1 : a.v_ > b.v_ ? 1 : 0; } }; int main() { Q<long> a(4), b(5); return (a < b) - 1; }
