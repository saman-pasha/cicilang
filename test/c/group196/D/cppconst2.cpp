// a floating condition of an assertion converts to a bool; a floating enumerator is none (1.6.196; [dcl.pre]/10, [conv.bool])
constexpr int k = 5; constexpr double d = 1.5; constexpr float zf = 0;
static_assert(d); static_assert(d > 1); static_assert(!zf);
struct S { static_assert(d * 2, "f"); };
template <class T> struct Q { static_assert(T(2)); };
Q<double> q;
#ifdef BAD
enum E { a1 = 2.5, a2 };
enum { b1 = zz };
int f() {
  static_assert(zf);
  static_assert(k == 4);
  enum { c1 = d };
  return a2;
}
#endif
int main() { static_assert(d - 1.0); int a[k]; return sizeof(a) - 20; }
