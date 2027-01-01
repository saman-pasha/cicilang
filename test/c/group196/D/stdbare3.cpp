// the places where std's names are bare with no using: a namespace std's braces, a class's bases, a macro's arguments, a skipped group; and names of the program's own
#include <string>
#include <vector>
#include <memory>
#include <iostream>
#include <map>
#include <list>
#include <queue>
struct P { int v; };
namespace std { template <> struct hash<P> { size_t operator()(const P &p) const { string s = "a"; return s.size() + p.v; } }; }
struct W : private std::unique_ptr<int> { W(int *t) : unique_ptr<int>(t) {} int &at() { return **this; } };
struct Er : public std::runtime_error { Er() : runtime_error("e") {} using runtime_error::what; };
template <class T> struct X;
template <> struct X<int> : std::exception { X() : exception() {} };
struct Y final : std::logic_error { Y() : logic_error("y") {} };
#define STR(x) #x
#if 0
string bad; list<int> q;
#endif
struct L { P deque; int list; };
int main() {
  std::hash<P> h; std::unique_ptr<int> w0(new int(4)); W w(w0.release());
  std::cout << STR(tuple<int>) << h(P{2}) << w.at() << std::endl;
  try { throw Er(); } catch (std::exception &e) { std::cout << e.what() << std::endl; }
  try { throw Y(); } catch (std::logic_error &e) { std::cout << e.what() << std::endl; }
  X<int> x; L l{{2}, 1}; std::vector<int> queue{1}; int *map = &queue[0]; auto set = [map](int multiset) { return *map << multiset; };
  enum { less, greater }; std::vector<int> pair = { 3 }, &cin = pair; cin.push_back(less); int any = set(2) << greater;
  return l.list - 1 + any - 8 + l.deque.v - 2 + (int)pair.size() - 2; }
