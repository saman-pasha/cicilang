#include <iterator>
#include <algorithm>
#include <iostream>
#include <sstream>
#include <vector>
int main() { const char *p = "stream"; std::copy(p, p + 6, std::ostreambuf_iterator<char>(std::cout)); std::cout << '\n'; std::ostringstream o; std::string s = "abc"; std::copy(s.begin(), s.end(), std::ostreambuf_iterator<char>(o)); std::copy(p, p + 2, std::ostream_iterator<char>(o, ","));
  std::istringstream i("12 34"); std::vector<int> v{std::istream_iterator<int>(i), std::istream_iterator<int>()}; std::vector<bool> b(9, true), c(9); std::copy(b.begin(), b.end(), c.begin()); std::fill_n(b.begin(), 4, false); std::swap_ranges(b.begin(), b.end(), c.begin());
  std::cout << o.str() << v.size() << v[1] << std::count(c.begin(), c.end(), true) << std::count(b.begin(), b.end(), true) << '\n'; }
