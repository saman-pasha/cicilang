#include <memory>
#include <string>
#include <utility>
#include <vector>
extern "C" int printf(const char *, ...);
struct Node1 { int val1; std::vector<std::unique_ptr<Node1>> kids1; Node1 *up1 = nullptr; };
int go1() { Node1 t1{1, {}}; t1.kids1.push_back(std::make_unique<Node1>(Node1{2, {}, &t1})); return t1.kids1[0]->val1 - 2 + t1.kids1[0]->up1->val1 - 1; }
template <class T2> struct Node2 { T2 val2; std::vector<std::unique_ptr<Node2>> kids2; Node2 *up2 = nullptr; };
int go2() { Node2<int> t2{1, {}}; Node2<int> u2 = std::move(t2); return u2.val2 - 1; }
template <class T3> struct Node3 { T3 val3; std::vector<std::unique_ptr<Node3<T3>>> kids3; Node3 *up3 = nullptr; Node3(T3 v3) : val3(v3) {} Node3 *add3(T3 v3) { kids3.push_back(std::make_unique<Node3<T3>>(v3)); kids3.back()->up3 = this; return kids3.back().get(); } };
int go3() { Node3<int> t3{1}; t3.add3(2)->add3(3); return t3.kids3[0]->kids3[0]->val3 - 3 + t3.kids3[0]->up3->val3 - 1; }
template <class T4> struct Node4 { T4 val4; std::vector<std::unique_ptr<int>> kids4; Node4 *up4 = nullptr; };
int go4() { Node4<int> t4{1, {}}; Node4<int> u4 = std::move(t4); return u4.val4 - 1; }
struct Node5 { int val5; std::vector<std::unique_ptr<int>> kids5; };
int go5() { Node5 t5{1, {}}; Node5 u5 = std::move(t5); return u5.val5 - 1; }
struct Node6 { int val6; std::vector<std::unique_ptr<int>> kids6; Node6(int v6) : val6(v6) {} };
int go6() { Node6 t6{1}; Node6 u6 = std::move(t6); return u6.val6 - 1; }
struct Node7 { int val7; std::vector<int> v7; std::string s7; };
Node7 id7(Node7 n7) { return n7; }
int go7() { Node7 t7{1, {1, 2}, "a long string that is no short one"}; Node7 u7 = std::move(t7); printf("%zu %zu %zu\n", t7.v7.size(), t7.s7.size(), u7.v7.size()); Node7 w7; w7 = std::move(u7); printf("%zu %zu %zu\n", u7.v7.size(), u7.s7.size(), w7.v7.size()); Node7 x7 = id7(std::move(w7)); printf("%zu %zu\n", w7.v7.size(), x7.v7.size()); Node7 y7{std::move(x7)}; printf("%zu %zu\n", x7.v7.size(), y7.v7.size()); std::vector<Node7> q7; q7.push_back(std::move(y7)); printf("%zu %zu\n", y7.v7.size(), q7[0].v7.size()); Node7 *p7 = new Node7(std::move(q7[0])); printf("%zu %zu\n", q7[0].v7.size(), p7->v7.size()); delete p7; return 0; }
struct Node8 { int val8; std::vector<std::unique_ptr<int>> kids8; };
int go8() { Node8 t8{1, {}}; t8.kids8.push_back(std::make_unique<int>(3)); Node8 *p8 = new Node8(std::move(t8)); int k8 = *p8->kids8[0]; delete p8; return k8 - 3; }
struct Node9 { int val9; std::unique_ptr<int> kid9; };
int go9() { Node9 t9{1, std::make_unique<int>(3)}; Node9 u9 = std::move(t9); return *u9.kid9 - 3 + (t9.kid9 != nullptr); }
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
}
