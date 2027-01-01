#include <cstdio>
#include <string>
#include <vector>
#include <map>
struct E { std::string a; std::vector<int> v; int k = 1; ~E() {} E() = default; E(const E &) = default; }; struct F { E e; std::string b[2]; }; struct G { std::map<int, E> m; const char *n = "n"; F *self = nullptr; };
E mk(int k) { E e; e.a = std::string(30, 'a' + k); e.k = k; return e; }
int main() { E e; e = mk(3); E g; g = e; F f, h; f.e = g; f.b[1] = "zz"; h = f; h = static_cast<F &&>(f); G a, b; a.m[3] = g; a.self = &h; b = a; G c; c = std::move(b); std::vector<F> vf(2); vf[1] = h; vf.erase(vf.begin()); std::printf("%s %d %s %s %s %s\n", g.a.c_str(), h.e.k, h.b[1].c_str(), c.m[3].a.c_str(), c.self->b[1].c_str(), vf[0].b[1].c_str()); return 0; }
