// templates whose patterns name a type through its namespaces -- a class, an enumeration, a template-id over the pattern's parameter and over none, a pointer to a member of a plain struct --, by a relative, a full and a global scope, in a member template too (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
namespace n1 { namespace n2 { struct D { int w; }; enum E { E0 }; template <class U> struct B { U u; }; }
  template <class T> int t2(T, n2::D &d) { return d.w; }
  template <class T> int t3(T, n2::D *, const n2::D &, n2::E, n2::B<T> &) { return 0; }
  template <class T> int t4(T n2::D::*p, n2::D &d) { return (int)(d.*p); }
  template <class T> n2::D t5(T, n1::n2::D d) { return d; }
  struct K { template <class T> int km(T, n2::D &, n2::B<int> *) const { return 1; } };
}
template <class T> int t6(T, n1::n2::D &d, ::n1::n2::E) { return d.w; }
int main() { n1::n2::D d{5}; n1::n2::B<int> b{1}; n1::K k; return n1::t2(1, d) + n1::t3(1, &d, d, n1::n2::E0, b) + n1::t4(&n1::n2::D::w, d) + n1::t5(1, d).w + k.km(1, d, &b) + t6(1, d, n1::n2::E0); }
namespace n1 { template <class T> int t7(T, n2::B<int> &, n2::B<n2::D> *) { return 0; } template <class U> struct V { U u; }; template <class T> int t8(T, V<long> *, V<V<int>> &, const V<n2::E> &) { return 0; } }
template <class T> struct G { T t; }; template <class T> int t9(T, G<int> &, G<G<char>> *, n1::V<short> &) { return 0; }
int main2() { n1::n2::B<int> b{1}; n1::V<n1::V<int>> vv{}; n1::V<n1::n2::E> ve{}; G<int> g{1}; n1::V<short> vs{}; return n1::t7(1, b, nullptr) + n1::t8(1, nullptr, vv, ve) + t9(1, g, nullptr, vs); }
