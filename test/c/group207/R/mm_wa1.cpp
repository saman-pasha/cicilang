#include <cstdio>
#include <vector>
template <class T> struct Vec { typedef std::vector<T> SCT; typedef typename T::SCT ES; ES e; Vec(const std::vector<ES> &v) : e(ES()), n((int)v.size()) {} Vec() : e(ES()), n(0) {} int n; int d() const { return (int)sizeof(T); } const T &at(const std::vector<T> &v) { return v[0]; } };
template <class T> struct Out { typedef typename T::ES ES; Vec<T> *in; ES first() const { return ES(); } };
class Ch; class Fl;
class Str {
public:
  int k; Vec<Ch> *p; Out<Vec<Fl>> *o;
  Str(const Vec<Ch> &v); Str() : k(0), p(nullptr), o(nullptr) {}
  operator Vec<Ch>() const; Vec<Ch> split(int) const; int g(const Vec<Ch> &) const; int h(Vec<Ch> *); int nest(const Vec<Fl> &) const;
};
class Ch { public: typedef char SCT; char c; int w[3]; Ch(char c) : c(c) {} ~Ch() { std::printf("~%c ", c); } };
class Fl { public: typedef double SCT; double d; };
Str::Str(const Vec<Ch> &v) : k(v.n), p(nullptr), o(nullptr) {}
Str::operator Vec<Ch>() const { return Vec<Ch>(std::vector<char>(k)); }
Vec<Ch> Str::split(int n) const { return Vec<Ch>(std::vector<char>(n)); }
int Str::g(const Vec<Ch> &v) const { return v.n + v.d(); }
int Str::h(Vec<Ch> *v) { p = v; return p->n; }
int main() {
  Str s; s.k = 2; Vec<Ch> v = s; Str t(s.split(5)); std::vector<Ch> c; c.push_back(Ch('q'));
  std::printf("%d %d %d %d %c %d\n", v.n, t.k, s.g(v), s.h(&v), v.at(c).c, (int)sizeof(Vec<Fl>().e));
}
