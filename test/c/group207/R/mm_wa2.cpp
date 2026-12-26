#include <cstdio>
template <class T> struct Vec { typedef typename T::SCT ES; ES e; Vec(ES e = ES()) : e(e) {} };
template <class T> int sz(const Vec<T> &) { return (int)sizeof(T); }
template <class V> struct el; template <class T> struct el<Vec<T>> { typedef T type; static const int v = 7; };
class Ch; struct Str { Vec<Ch> split(int) const; Vec<Ch> &ref(); static Vec<Ch> *q; }; Vec<Ch> *gq; Vec<Ch> mk(int);
struct Ch { typedef char SCT; int w[3]; };
Vec<Ch> *Str::q = nullptr;
template <class T> auto get(const T &t) -> decltype(t.split(1).e) { return t.split(1).e; }
Vec<Ch> Str::split(int n) const { return Vec<Ch>((char)(n + 'a')); }
Vec<Ch> mk(int n) { return Vec<Ch>((char)n); }
int main() { Str s; auto v = s.split(1); std::printf("%d %d %d %c %d %c\n", sz(s.split(0)), sz(*&v), el<decltype(v)>::v, get(s), sz(mk(3)), mk('z').e); }
