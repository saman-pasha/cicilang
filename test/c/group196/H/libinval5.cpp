// a string's own forms: its shipped members, an iterator, a find's place, a view made again
#include <cstdio>
#include <string>
#include <string_view>
#include <vector>
static int a() { std::string s = "ab"; auto it = s.begin(); int n = *it; s.push_back('c'); it = s.begin(); n += *it; s.insert(0, "x"); it = s.begin() + 1; return n + *it; }
static int b() { std::string s = "a,b", t; const char *p = s.c_str(); t = p; t += p; t.append(p); return (int)t.size() + p[0]; }
static int c() { std::string s = "abc"; std::string_view v = s; std::string t = std::string(v.substr(1)) + "z"; s = t; v = s; return (int)v.size() + v[0]; }
static void add(std::string &out, const char *w) { const char *b = out.c_str(); int n = b[0]; out += w; out += (char)n; }
static int d() { std::string s = "q"; add(s, "rs"); const char *c = s.data(); return c[3] + (int)s.length(); }
static int e() { std::vector<int> x{1}, y{2}; auto &w = x; int *p = &x[0]; w.swap(y); x.clear(); return *p + y[0]; }
int main() { std::printf("%d %d %d %d %d\n", a(), b(), c(), d(), e()); return 0; }
