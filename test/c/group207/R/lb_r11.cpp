#include <cstdio>
#include <expected>
#include <sstream>
#include <typeinfo>
#include <string>
namespace n4 {
struct Er { int k; };
int go() { std::expected<int, int> r = std::unexpected(3); try { (void)r.value(); } catch (const std::bad_expected_access<int> &e) { printf("%d\n", e.error()); } std::expected<int, std::string> s = std::unexpected("no"); try { (void)s.value(); } catch (std::bad_expected_access<std::string> &e) { printf("%s\n", e.error().c_str()); }
  std::expected<void, Er> t = std::unexpected(Er{ 4 }); try { t.value(); } catch (const std::bad_expected_access<void> &e) { printf("%s\n", e.what()); } try { t.value(); } catch (const std::exception &e) { printf("%s\n", e.what()); } std::stringstream ss; std::ostream &o = ss; printf("%d %d\n", typeid(o) == typeid(std::stringstream), typeid(ss) == typeid(std::ostream)); return 0; }
}
int main() {
  printf(" = %d\n", n4::go());
}
