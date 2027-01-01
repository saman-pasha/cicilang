#include <vector>
#include <set>
#include <list>
#include <deque>
#include <array>
#include <functional>
struct Q : std::vector<int> { void t() { empty();
  size();
  this->begin();
  clear(); } };
int main() {
  std::set<int> s{1, 2}; s.count(1);
  s.insert(3); s.size();
  s.erase(1);
  std::list<int> l{1}; l.empty();
  l.remove(1); l.front();
  std::deque<int> d{1}; d[0];
  d.pop_back();
  std::array<int, 2> a{1, 2}; a[0];
  a.size();
  a.at(1);
  std::function<int(int)> f = [](int x) { return x; }; f(1);
  std::vector<int> v{1, 2}; std::next(v.begin());
  std::distance(v.begin(), v.end());
  std::hash<int>{}(3);
  std::less<int>{}(1, 2);
  std::plus<>{}(1, 2);
  Q q; q.empty();
  const std::vector<int> &cv = v; cv.at(0);
  std::vector<int> *pv = &v; pv->empty(); (*pv).size();
}
