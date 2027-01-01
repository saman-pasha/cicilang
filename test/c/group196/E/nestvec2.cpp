// inheritance, virtual bases, abstract classes, covariant results, name hiding, using, access through friends, nested classes, local classes, pointers to members
#include <cstdio>
#include <vector>
struct Log { virtual ~Log() { std::printf("~L "); } virtual void put(const char *s) = 0; void put(int i) { std::printf("i%d ", i); } };
struct A : virtual Log { int a; A(int x) : a(x) {} void put(const char *s) override { std::printf("A:%s ", s); } using Log::put; virtual A *clone() const { return new A(*this); } };
struct B : virtual Log { int b = 5; void put(const char *s) override { std::printf("B:%s ", s); } protected: int hid() const { return b; } friend struct Peek; };
struct C final : A, B { C(int x) : A(x + 1), B() { b = x; } void put(const char *s) override { A::put(s); B::put(s); } C *clone() const override { return new C(*this); } using B::hid; };
struct Peek { static int see(const B &b) { return b.hid(); } };
class Tree { struct Node { int k; int l = -1, r = -1; Node(int x) : k(x) {} }; std::vector<Node> ns; int n = 0;
public: Tree() = default; Tree(const Tree &) = delete; Tree &operator=(const Tree &) = delete;
  int add(int k) { int at = 0; if (ns.empty()) { ns.push_back(Node(k)); return ++n; } while (true) { Node &x = ns[at]; if (x.k == k) return at; int &nx = k < x.k ? x.l : x.r; if (nx < 0) { nx = (int)ns.size(); break; } at = nx; } ns.push_back(Node(k)); return ++n; }
  template <class F> void walk(F &&f) const { struct W { F &f; const std::vector<Node> &v; void go(int i) { if (i < 0) return; go(v[i].l); f(v[i].k); go(v[i].r); } }; W{f, ns}.go(0); }
  int size() const { return n; } };
struct M { int x, y; int sum(int k) const { return x + y + k; } int dif(int k) const { return x - y - k; } };
int main() {
  C c(7); Log &l = c; l.put("hi"); c.A::put(3); std::printf("%d %d %d\n", c.a, c.hid(), Peek::see(c));
  A *p = c.clone(); p->put("yo"); std::printf("%d %d\n", dynamic_cast<B *>(p)->b, dynamic_cast<C *>(p) == p); delete p; std::printf("\n");
  Tree t; for (int k : {5, 2, 8, 2, 9, 1}) t.add(k); int s = 0; t.walk([&](int k) { s = s * 10 + k; }); std::printf("%d %d\n", s, t.size());
  int M::*pm = &M::y; int (M::*pf[])(int) const = {&M::sum, &M::dif}; M m{9, 4}; m.*pm = 6; const M *q = &m; std::printf("%d %d %d\n", (m.*pf[0])(1), (q->*pf[1])(1), q->*pm); return 0;
}
