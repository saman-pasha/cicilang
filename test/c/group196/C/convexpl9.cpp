// static_cast to a class template's instance through an explicit conversion function template, beside constructors that take not the value
template <unsigned N> class Bits { unsigned long w_ = 0; public: constexpr Bits() = default; constexpr explicit Bits(unsigned long v) : w_(v) {} unsigned long get() const { return w_; }
  explicit operator bool() const { return w_; } template <unsigned M> explicit operator Bits<M>() const { return Bits<M>(w_ + M); } };
template <class T> struct W { T v; W(T a) : v(a) {} explicit operator bool() const { return true; } template <class U> explicit operator W<U>() const { return W<U>(U(v) + 1); } };
int main() { Bits<100> b(11); auto s = static_cast<Bits<8>>(b); W<double> d(11); auto t = static_cast<W<int>>(d); W<long> l(d); W<char> c{d}; return s.get() + t.v + l.v + c.v; }
