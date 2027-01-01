// what the order of a specialization and an instance keeps: a specialization declared first, names that ask no body, bodies made at the unit's end, two templates of one name, variable templates' explicit instances (1.6.214)
#include <cstdio>
template <class T> int f(T t) { return 1; }
template <> int f<int>(int);
int k = f(1);
template <> int f<int>(int a) { return 2; }
template <class T> int g(T t) { return f(t) * 10; }
int size = sizeof(f(1L));
decltype(f('a')) kind;
template <> int f<long>(long a) { return 3; }
template <> int f<char>(char a) { return 4; }
template <> int f<short>(short a) { return 5; }
int kg = g((short)1);
template <class T> int two(T t) { return 1; }
template <> int two(int *a) { return 2; }
template <class T> int two(T *t) { return 3; }
template <> int two(int *a) { return 4; }
template <class T> struct B { T v; int g() { return 1; } int h() { return 10 * g(); } };
void takes(B<int>);
B<int> gives();
extern B<int> later;
typedef B<int> TB;
struct Holds { B<int> *p; B<int> m(); static B<int> s; };
template <> struct B<int> { int k = 7; };
B<long> bl;
int kh = bl.h();
template <> int B<long>::g() { return 2; }
template <class T> T make() { return 1; }
template <> int make<int>() { return 5; }
template <> long make<long>() { return 6; }
template <class T> T v = 1;
template int v<int>;
template <> long v<long> = 9;
extern template int two<short>(short);
extern template int two<short>(short);
template int two<short>(short);
int main() {
  B<int> b;
  int i = 0;
  printf("%d %d %d %d %d %d\n", k, f(1L), f('a'), f((short)1), kg, size);
  printf("%d %d %d %d %d\n", two(&i), two(1), b.k, kh, make<int>());
  printf("%ld %d %ld %d\n", make<long>(), v<int>, v<long>, two((short)1));
  return 0;
}
