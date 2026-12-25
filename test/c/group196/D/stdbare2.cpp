// ... beside a namespace std's own braces, and of a header that the file does not include
#include <iostream>
#include <string>
#include <vector>
#include <memory>
struct A { int n; A(int n = 0) : n(n) {} };
namespace std { template <> struct hash<A> { size_t operator()(const A &a) const { string s; return a.n; } }; }
vector<int> v;
string name(const string &s) { return s; }
int main() {
  string a = name("x");
  pair<int, string> r;
  map<string, int> none;
  cout << a << std::endl;
  return 0;
}
