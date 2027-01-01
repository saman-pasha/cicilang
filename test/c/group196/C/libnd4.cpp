#include <string>
#include <string_view>
#include <sstream>
int main() {
  std::string_view sv = "abc"; sv.size();
  sv.substr(1);
  sv.find('b');
  std::ostringstream os; os.str();
  os << 1;
  os.good();
  std::string t = "a"; t + "b";
  t.append("c");
  t.compare("a");
  t[0];
  std::to_string(1) + "x";
  std::stoi("1");
}
