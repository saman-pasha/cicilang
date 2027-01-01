#include <vector>
#include <string>
#include <map>
#include <algorithm>
#include <memory>
int main() {
  std::vector<int> v{3, 1, 2}; std::string s = "ab"; std::map<int, int> m;
  v.empty();
  v.size();
  v.begin();
  s.empty();
  s.length();
  s.c_str();
  m.empty();
  m.find(3);
  m.count(1);
  std::max(1, 2);
  std::find(v.begin(), v.end(), 1);
  std::make_unique<int>(3);
  v.at(0);
  v[0];
  v.data();
  std::unique_ptr<int> p; p.get(); p.release();
  std::to_string(3);
  std::move(s);
  std::sort(v.begin(), v.end());
  s.substr(1);
  s + "a";
  v.front();
}
