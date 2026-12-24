// the members of an explicit specialization defined out of its class, with no `template <>'
extern "C" int printf(const char *, ...);
template <class T> struct Lim; template <> struct Lim<int> { static const char *nm; static int k; static const int c; static void f(); int g(); Lim(); ~Lim(); operator int() const; bool operator<(int) const; int v; struct N { int h(); }; };
const char *Lim<int>::nm = "int"; int Lim<int>::k; const int Lim<int>::c = 7;
void Lim<int>::f() { printf("f %s %d %d\n", nm, k, c); }
int Lim<int>::g() { return v; }
Lim<int>::Lim() : v(4) { ++k; }
Lim<int>::~Lim() { printf("d %d\n", v); }
Lim<int>::operator int() const { return v + 1; }
bool Lim<int>::operator<(int x) const { return v < x; }
int Lim<int>::N::h() { return 11; }
template <class T> struct Lim<T *> { static int k; int two(); }; template <class T> int Lim<T *>::k = sizeof(T); template <class T> int Lim<T *>::two() { return 2 * k; }
namespace n { template <class T, int K = 3> struct Q { int h() { return K; } }; template <> struct Q<char *, 3> { static long k; int h(); }; long Q<char *>::k = 9; } typedef char *S;
int n::Q<S, 3>::h() { return (int)k; }
int main() { Lim<int>::f(); { Lim<int> a; printf("%d %d %d %d %d\n", a.g(), (int)a, a < 5, a < 4, Lim<int>::N().h()); } Lim<int>::f(); printf("%d %d %d\n", Lim<char *>().two(), n::Q<char *>().h(), n::Q<int>().h()); }
