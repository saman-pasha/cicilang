// a name of std written bare in a file with no using
#include <string>
#include <vector>
#include <map>
string g1;
const string g2 = "a";
string f(string s, const string &t) {
  string u = s;
  vector<string> v;
  std::vector<string> w;
  vector<int> x{1, 2};
  for (string q : v) { }
  static string z; delete new string("a"); string *p = nullptr;
  if (string::npos == 3) return string("a");
  auto l = [](string a) { return a; };
  std::map<string, vector<int>> m;
  map<int, int> n;
  return static_cast<string>(t);
}
struct S { string a; vector<int> b; string h() const; };
string S::h() const { return a; }
template <class T> vector<T> k(vector<T> a);
typedef string str; using V = vector<int>;
unsigned long y = sizeof(string);
int main() { string a, b; pair<int, int> p; return 0; }
