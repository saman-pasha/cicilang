// THE ENUMERATION OF AN ENUMERATOR IN A CLASS OR A NAMESPACE, BY ITS SCOPE (1.6.219)
namespace n { enum E { a, b }; enum class F { c };
  void g(int *);
  void h(int *, F);
  void f13() { g(a); }
  void f14() { g(F::c); }
  void f15() { E e = a; g(e); }
  void f16() { h(a, F::c); }
  void f17(E e) { h(nullptr, e); }
}
int main() { return 0; }
