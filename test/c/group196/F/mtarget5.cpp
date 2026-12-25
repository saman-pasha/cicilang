template <class T> int h(T t) { return (int)t; } template <class T> double h(T t, int k) { return (double)t * k; } template <class T> const T *cp(const T *p) { return p; } namespace n { struct S { int v; }; template <class T> S mk(T t) { return S{(int)t}; } template <class T, int N> int len(T (&)[N]) { return N; } }
using namespace n; template <class... A> int cnt(A...) { return sizeof...(A); } typedef int I; template <class T> I td(T t) { return (I)t; } template <class T> auto au(T t) { return t; } template <class T> void vd(T &t) { t = 9; } template <class T> bool eq(T a, T b) { return a == b; }
int main() {
  int (*a)(char) = h; double (*b)(char, int) = h; const int *(*c)(const int *) = cp; S (*d)(int) = mk; int (*e)(int (&)[3]) = n::len; int (*f)(int, char) = cnt; int (*g)(long) = td; long (*i)(long) = au; void (*j)(int &) = vd; bool (*k)(short, short) = &eq; n::S (*l)(short) = &n::mk; int (*m)() = cnt;
  int v[3] = {1, 2, 3}; j(v[0]); return a(1) + (int)b(2, 3) + *c(v) + d(4).v + e(v) + f(1, 'c') + g(5) + (int)i(6) + k(1, 1) + l(7).v + m() - 44;
}
