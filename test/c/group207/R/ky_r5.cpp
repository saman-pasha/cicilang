#include <algorithm>
#include <cstdio>
#include <cmath>
#include <vector>
#include <string>
#include <map>
#include <utility>
#include <numeric>
namespace n1 {
int clampi(int x, int min, int max) { return std::min(std::max(x, min), max); }
double f(double floor, double pow) { return std::floor(floor) + std::pow(pow, 2) + std::abs(pow) + std::fabs(floor); }
struct S { int max = 1, min = 9, swap = 2; void add(int x) { max = std::max(max, x); min = std::min(min, x); std::swap(swap, max); } int g() const { auto l = [this](int x) { return std::max(x, max); }; return l(3) + std::max(this->max, min); } static int abs; int h() { return std::abs(abs) + ::std::abs(-3); } }; int S::abs = -4;
int go() { int max = 2; auto l = [&](int x) { max = std::max(max, x); return std::max<int>(max, 3); }; l(8); auto m = [max = max](int x) { return std::max(max, x); }; S s; s.add(5); s.add(0); printf("%d %d %d %.1f %d %d %d %d %d\n", clampi(12, 0, 10), max, m(3), f(2.5, -3), s.max, s.min, s.swap, s.g(), s.h()); int max2[2] = { 1, 2 }; for (int max : max2) printf("%d ", std::max(max, 2)); return 0; }
}
namespace n2 {
int go() { std::string string = "ab"; std::vector<std::string> vector{ string, std::string("c") }; std::map<int, std::string> map; map[1] = vector[1]; std::pair<int, int> pair = std::make_pair(1, 2); std::pair<int, int> p2 = std::pair<int, int>(pair.second, pair.first); std::string to_string = std::to_string(pair.first) + std::to_string(5); auto move = std::move(string); auto get = std::get<0>(pair); printf("%s %zu %s %d %s %s %d\n", string.c_str(), vector.size(), map[1].c_str(), p2.first, to_string.c_str(), move.c_str(), get); return 0; }
}
namespace n3 {
using namespace std;
int go() { vector<int> data{ 3, 1, 2 }; int size = data.size(), count = 0; for (int x : data) count += x; sort(data.begin(), data.end()); auto it = find(data.begin(), data.end(), 2); int index = it - data.begin(); int sum = accumulate(begin(data), end(data), 0); int next = 4, prev = 5, left = 1, right = 2, hex = 7, distance = 3, unique = 1; printf("%d %d %d %d %d %d\n", size, count, index, sum, next + prev + left + right + hex + distance + unique, *max_element(data.begin(), data.end())); return 0; }
}
namespace n4 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto begin = std::begin(v); std::sort(std::begin(v), std::end(v)); return *begin; }
}
namespace n5 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto find = std::find(v.begin(), v.end(), 2); printf("%d\n", (int)(find - v.begin())); return 0; }
}
namespace n6 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto max = std::max(4, 5); max = std::max(max, 7); auto min = std::min(max, 3); return max + min; }
}
namespace n7 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto begin = 3; auto x = std::begin(v); return *x + begin; }
}
namespace n8 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto count = std::count(v.begin(), v.end(), 1); printf("%d\n", (int)count); auto sort = 3; std::sort(v.begin(), v.end()); printf("%d %d\n", sort, v[0]); return 0; }
}
namespace n9 {
int go() { std::vector<int> v{ 3, 1, 2 }; int swap = 1, size = 3; std::swap(size, swap); auto x = std::size(v); return size * 10 + swap + x; }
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
}
