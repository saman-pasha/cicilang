// a default argument against its parameter, where the function declares it (1.6.214)
struct Q { int a; };
struct R { R(int); };
enum E { A };
enum class K { A };
struct Base { };
struct Derived : Base { };
extern Base base;
int fn();
void f1(int *k = 3, int j = "b");
void f2(int, int * = 3);
void f3(Q q = 3);
void f4(R r = "a");
void f5(const int *p = "a") { }
void f6(int k = nullptr, bool b = nullptr);
void f7(E e = 3, K k = 3, int i = K::A);
void f8(void (*p)(int) = 3, void (*q)(int) = fn);
void f9(const char *s = 'a', Derived *d = &base);
void f10(int k = zz);
void f11(int &k = 3);
struct S {
  static int a;
  int b;
  void m(int *k = a);
  S(int *k = 3) { }
  static void st(int k = "a") { }
};
template <class T> void t1(T t, int k = "a");
template <class T> void t2(T t, T k = "a") { }
template <class T> struct C {
  void m(int *k = 3);
  void n(T *k = 3);
};
namespace n { void f(int *k = 3); }
int main() { return 0; }
