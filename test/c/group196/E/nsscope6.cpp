extern "C" int printf(const char *, ...);
template <class T> struct Vec { T d[4]; int n = 0; void push(T x) { d[n++] = x; } T &at(int i) { return d[i]; } struct It { T *p; T &operator*() const { return *p; } }; It begin() { return It{d}; } };
template <class T> T mx(T a, T b) { return a > b ? a : b; } int total = 7;
namespace lib { template <class T> struct Vec { T d[4]; int n = 10; void push(T x); int size() const { return n; } struct It { T *p; int k = 3; }; It begin() { return It{d}; } template <class U> int cnv(U u); };
 template <class T> void Vec<T>::push(T x) { n += x; int n = 5; total += n; } int total = 70; template <class T> template <class U> int Vec<T>::cnv(U u) { return n + u + total; }
 template <class T> T mx(T a, T b) { return a < b ? a : b; } template <> int mx<int>(int a, int b) { return a * 100 + b; } template <class T> int use(T t) { Vec<T> v; v.push(t); return v.size() + 3 + mx(t, t); }
 template <class T, int total = 4> struct P { T a[total]; int s() { return total; } }; template <class total> int nm(total x) { return x + 1; } struct Q { int total; Q(int total) : total(total + 1) {} Q &operator+=(int x) { total += x; return *this; } };
 struct R : Vec<int> { int z() { return n + size(); } using Vec<int>::push; }; int arr() { int total[3] = {1, 2, 3}; int s = 0; for (int x : total) s += x; return s + lib::total; } auto tr(int x) -> decltype(total) { return x; } }
int main() { Vec<int> v; v.push(4); printf("%d %d %d\n", v.at(0), *v.begin(), mx(3, 4)); lib::Vec<int> w; w.push(3); printf("%d %d %d %d %d\n", w.n, lib::total, total, 3, w.cnv(1.5)); printf("%d %d %d %d\n", lib::mx(3, 4), lib::mx(3.0, 4.0) == 3.0, lib::use(2), lib::use('a'));
 lib::P<int> p; lib::Q q(3); q += 4; lib::R r; r.push(1); printf("%d %d %d %d %d %d\n", p.s(), lib::nm(3), q.total, r.z(), lib::arr(), lib::tr(5)); }
