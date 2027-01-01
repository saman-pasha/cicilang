#include <cstdlib>
#include <map>
#include <memory>
#include <string>
#include <vector>
extern "C" int printf(const char *, ...);
struct Node1 { int val1; std::vector<std::unique_ptr<Node1>> kids1; Node1 *up1 = nullptr; explicit Node1(int v1) : val1(v1) {} void put1(Node1 *o1) { kids1.back()->up1 = o1; } };
int go1() { Node1 t1(1); t1.kids1.push_back(std::make_unique<Node1>(2)); t1.put1(&t1); return t1.kids1[0]->up1->val1 - 1; }
struct Node2 { int val2; std::vector<std::unique_ptr<Node2>> kids2; Node2 *up2 = nullptr; explicit Node2(int v2) : val2(v2) {} void put2(Node2 *o2) { kids2.back()->up2 = o2; } };
int go2() { Node2 t2(1); t2.kids2.push_back(std::make_unique<Node2>(2)); t2.put2(&t2); return t2.kids2[0]->up2->val2 - 1; }
struct E3 { const char *s3 = nullptr; }; struct M3 { std::map<int, E3> m3; void set3(int k3, const char *s3) { m3[k3].s3 = s3; } const char *get(int k3) { return m3[k3].s3; } };
int go3() { M3 m3; m3.set3(1, "a"); char b3[] = "x"; m3.set3(2, b3); return m3.get(1)[0] - 'a' + m3.get(2)[0] - 'x'; }
struct N4 { int k4; std::unique_ptr<N4> l4; };
struct T4 { std::unique_ptr<N4> root4;
  static std::unique_ptr<N4>* slot4(std::unique_ptr<N4>& r4, int k4) { auto* p4 = &r4; while (*p4 && (*p4)->k4 != k4) p4 = &(*p4)->l4; return p4; }
  bool insert(int k4) { auto* s4 = slot4(root4, k4); if (*s4) return false; *s4 = std::make_unique<N4>(k4); return true; } };
int go4() { T4 t4; printf("%d", t4.insert(3)); printf("%d\n", t4.insert(3)); return 0; }
struct Base5 { int &r5; explicit Base5(int &x5) : r5(x5) {} }; struct D5 : Base5 { int k5; D5(int &x5, int y5) : Base5(x5), k5(y5) {} int sum5() { return r5 + k5; } };
std::unique_ptr<D5> mk5(int &x5) { return std::make_unique<D5>(x5, 2); } D5 mk2_5(int &x5) { return D5(x5, 3); }
int go5() { int x5 = 1; auto p5 = mk5(x5); x5 = 7; printf("%d %d\n", p5->sum5(), mk2_5(x5).sum5()); static int s5 = 3; auto q5 = [] { return D5(s5, 1); }(); printf("%d\n", q5.sum5()); return 0; }
struct Fd6 { template <class T6> void operator()(T6 *p6) const { delete p6; } };
int go6() { std::unique_ptr<int, Fd6> b6(new int(5)); return *b6 - 5; }
struct De7 { void operator()(int *p7) const { delete p7; } };
int go7() { std::unique_ptr<int, De7> b7(new int(5)); return *b7 - 5; }
int go8() { std::unique_ptr<int, decltype([](int *p8) { delete p8; })> c8(new int(6)); auto d8 = [](int *p8) { delete p8; }; std::unique_ptr<int, decltype(d8)> e8(new int(7), d8); return *c8 + *e8 - 13; }
int go9() { std::unique_ptr<int, decltype([](int *p9) { std::free(p9); })> c9((int *)std::malloc(4)); *c9 = 6; return *c9 - 6; }
int go10() { std::shared_ptr<int> c10(new int(6), [](int *p10) { delete p10; }); return *c10 - 6; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
}
