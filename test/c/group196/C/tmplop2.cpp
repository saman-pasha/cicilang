// ... whose types name instances by its parameters (1.6.214)
template <int M, int S> struct Dim { static constexpr int m = M, s = S; };
template <class D, class R = double> class Q { R v_; public: constexpr explicit Q(R v = R()) : v_(v) {} constexpr R raw() const { return v_; } };
template <class A, class B> using Mul = Dim<A::m + B::m, A::s + B::s>;
template <class A, class B, class R1, class R2> constexpr auto operator*(Q<A, R1> a, Q<B, R2> b) { return Q<Mul<A, B>, decltype(a.raw() * b.raw())>(a.raw() * b.raw()); }
int main() { Q<Dim<1, 0>> a(2.0); return (a * a).raw() - 4; }
