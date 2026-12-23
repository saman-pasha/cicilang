#include <typeinfo>
struct S { int m; S operator++(); S operator++(int); S &operator=(int); virtual ~S(); };
struct P { int v; P operator+(int); };
int f(int); int gi; int arr[3];
int zz = sizeof(gi++);
int za[sizeof(gi++)];
template <class T> int tf(T t) { return sizeof(t++) + sizeof(gi++); }
int g(int i, S s, int *p) {
  int r = sizeof(i++);
  r += sizeof(s++);
  r += sizeof(s = 1);
  r += sizeof(new int);
  r += sizeof(new int(i++));
  r += noexcept(i++);
  r += noexcept(new int);
  decltype(i++) q = 1;
  decltype(i = 2) t = q;
  decltype((i)) u = i;
  decltype(new int) w = 0;
  r += typeid(i++).before(typeid(int));
  r += alignof(i++);
  r += sizeof(f(i++));
  r += sizeof(f(1));
  r += sizeof(throw 1, 2);
  r += sizeof(delete p, 2);
  r += sizeof(sizeof(i++));
  r += sizeof(i || (i++, 2));
  r += sizeof(int[3]);
  r += sizeof(arr[i++]);

  auto l = [i]() mutable { return sizeof(i++); };
  static_assert(sizeof(gi++) == 4, "");
  enum { E = sizeof(gi++) };
  switch (r) { case sizeof(gi++): r = 1; }
  return r + t + u + !w + l() + E;
}
int main() { return tf(1); }
