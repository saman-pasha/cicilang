#include <string>
#include <vector>
#include <memory>
struct Base { Base(int) {} virtual void g(int) {} virtual ~Base() {} };
struct Mid { int q; Mid(int a) : q(a) {} };
class D : public Base, Mid { std::string s; int n; double d; std::vector<int> v;
public: D() : s("a"), Base(1), Mid(2), d(0), n(3) {} D(int k); explicit D(const std::string &t, int unused) : Base(2), Mid(3), v(3), s(t) { int here; } void g(int) override {} int use() { return n + (int)d; } };
D::D(int k) : Mid(k), Base(k), n(1) { std::string local; std::string other = "x"; std::unique_ptr<int> up; std::vector<int> w(3); auto it = w.begin(); size_t z = 0; if (z == n) n++; const char *c = "a"; }
template <class T> struct Box { T t; Box(T a) : t(a) {} int f(int nouse) { int inner = 1; return 0; } };
static void cb(int a, char b, void *) { auto r = [a](int i) { int deep; return i; }; r(1); }
namespace ns { static int hidden(int q) { return q; } namespace { struct T3 { int z; }; int deepf(int); } }
struct Agg { int a, b; Agg() = default; Agg(int x) : b(x), a(b) {} };
int main(int argc, char **argv) { D dd; D d2(1); Box<int> b(1); b.f(2); cb(1, 'c', nullptr); for (auto &x : std::vector<int>{1, 2}) { }  Agg ag(3); int cnt = 0; cnt++; int k2 = 1; k2 = 2; std::vector<int> vv; for (int i = 0; i < vv.size(); ++i) {} bool bb = argc > sizeof(int); try { } catch (const std::exception &e) { } return 0; }
