/* cicilang 1.6.214: a function template's instance beside a plain overload of its name whose parameters are the instance's arguments */
extern "C" int printf(const char *, ...);
template<class T> const char *kind(T) { return "any"; } const char *kind(int) { return "int"; } const char *kind(double) { return "double"; }
template<class T> T big(T a, T b) { return a < b ? b : a; } int big(int a, int b) { return -1; }
namespace n { int h(int) { return 1; } int h(char) { return 2; } template<class T> int h(T *) { return 3; } }
template<class T> struct Box { T v; }; int pr(int) { return 1; } int pr(const char *) { return 2; } template<class T> int pr(const Box<T> &) { return 3; } template<class T> int pr(const T *, int) { return 4; }
template<class T> int id(T) { return sizeof(T); } int id(int) { return 100; } int id(short) { return 200; }
int main() {
  int k = 0; printf("%s %s %s %s %s\n", kind(1), kind(1.5), kind('c'), kind<int>(3), kind<>(4)); printf("%d %d %d %d\n", big(1, 2), big<int>(1, 2), (int)big(1.5, 2.5), big<>(3, 4));
  printf("%d %d %d\n", n::h(&k), n::h(3), n::h('c')); Box<int> b{ 1 }; Box<char> c{ 2 }; printf("%d %d %d %d %d\n", pr(b), pr(1), pr(c), pr("x"), pr(&k, 1));
  int (*p)(int) = id; int (*q)(int) = id<int>; int (*r)(long) = id; printf("%d %d %d %d %d\n", p(1), q(1), r(1), id<int>(5), id(5)); return 0;
}
