#include <cstdio>
#include <memory>
#include <string>
#include <string_view>
#include <iostream>
namespace n1 {
struct Arr { int a[3] = {1, 2, 3}; struct It { int *p; int &operator*() const { return *p; } It &operator++() { ++p; return *this; } bool operator!=(const It &o) const { return p != o.p; } }; It begin() { return {a}; } It end() { return {a + 3}; } };
int go() { Arr r; int s = 0; for (int x : r) s += x; return s - 6; }
}
namespace n2 {
struct It { int *p = nullptr; int &operator*() const { return *p; } It &operator++() { p = nullptr; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct L { int a = 4; It begin() { return It{&a}; } It end() { return It(); } };
int go() { L l; int s = 0; for (int x : l) s += x; return s - 4; }
}
namespace n3 {
struct It { int *p = nullptr; int &operator*() const { return *p; } It &operator++() { p = nullptr; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct L { int a = 4; It begin() { return It{&a}; } It end() { return It{nullptr}; } };
int go() { L l; int s = 0; for (int x : l) s += x; return s - 4; }
}
namespace n4 {
struct It { int *p; int &operator*() const { return *p; } It &operator++() { p = nullptr; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct L { int a = 4; It begin() { return It{&a}; } It end() { return It{nullptr}; } };
int go() { L l; int s = 0; for (int x : l) s += x; return s - 4; }
}
namespace n5 {
struct It { int *p; int &operator*() const { return *p; } It &operator++() { p = nullptr; return *this; } bool operator!=(const It &o) const { return p != o.p; } };
struct L { int a = 4; It begin() { return It{&a}; } It end() { return It{nullptr}; } };
int go() { L l; It b = l.begin(); It e = l.end(); return b != e ? *b - 4 : 1; }
}
namespace n6 {
struct It { int *p; };
It end() { return It{nullptr}; } It end2() { It r; r.p = nullptr; return r; }
int go() { It e = end(); It f = end2(); return e.p == f.p ? 0 : 1; }
}
namespace n7 {
struct N { int v; N* next; };
struct L { N a[2]{{1, nullptr}, {2, nullptr}};
    class It { N* p = nullptr; public: It() = default; explicit It(N* q) : p(q) {} int& operator*() const { return p->v; } It& operator++() { p = p->next; return *this; } friend bool operator!=(It a, It b) { return a.p != b.p; } };
    It begin() { a[0].next = &a[1]; return It(a); } It end() { return It(); } };
int go() { L l; for (int& x : l) x *= 3; for (int x : l) printf("%d ", x); return 0; }
}
namespace n8 {
template <class T> class List { struct Node { T v; std::unique_ptr<Node> next; }; std::unique_ptr<Node> head;
public: class It { Node* p = nullptr; public: It() = default; explicit It(Node* q) : p(q) {} T& operator*() const { return p->v; } It& operator++() { p = p->next.get(); return *this; } friend bool operator!=(It a, It b) { return a.p != b.p; } };
    void add(T v) { head = std::make_unique<Node>(Node{std::move(v), std::move(head)}); } It begin() { return It(head.get()); } It end() { return It(); } };
int go() { List<std::string> l; l.add("a"); l.add("b"); for (auto& x : l) x += "!"; for (auto& x : l) printf("%s ", x.c_str()); return 0; }
}
namespace n9 {
struct L { std::string_view s; explicit L(std::string_view t) : s(t) {} void go() { std::string_view op = "=="; s.remove_prefix(op.size()); } };
int go() { L l("==a"); l.go(); return (int)l.s.size() - 1; }
}
namespace n10 {
struct L { std::string_view s; explicit L(std::string_view t) : s(t) {} void go(int k) { s.remove_prefix(k); } void g2() { s = s.substr(1); } void g3() { s = s.substr(0, s.find(' ')); } };
int go() { L l("==a b"); l.go(1); l.g2(); l.g3(); return (int)l.s.size() - 1; }
}
namespace n11 {
struct L { std::string_view s; explicit L(std::string_view t) : s(t) {} void go(const std::string &o) { s.remove_prefix(o.size()); } std::string_view word() { auto w = s.substr(0, s.find(' ')); s.remove_prefix(w.size()); return w; } };
int go() { L l("==a b"); l.go("x"); auto w = l.word(); return (int)w.size() - 2; }
}
namespace n12 {
int go() { std::string_view s = "abcd"; std::string_view op = "ab"; s.remove_prefix(op.size()); return (int)s.size() - 2; }
}
namespace n13 {
std::string_view f() { std::string_view p = "[abc]"; return p.substr(1, 3); }
std::string_view g(std::string_view p) { p = p.substr(1); return p.substr(0, 2); }
std::string_view h(std::string_view p) { auto b = p.find_first_not_of(' '); if (b == p.npos) return {}; return p.substr(b, p.find_last_not_of(' ') - b + 1); }
int go() { std::cout << f() << g("xyz") << h("  q ") << '\n'; return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
}
