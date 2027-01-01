#include <iostream>
#include <optional>
#include <iomanip>
#include <cstdio>
#include <string>
#include <algorithm>
#include <vector>
#include <numeric>
namespace n1 {
int go() { int cout = 3, endl = 4, nullopt = 5, hex = 6, setw = 7, left = 8, in_place = 9, string = 2, ignore = 1; std::optional<int> o = std::nullopt; std::cout << cout << std::hex << 255 << std::endl << endl << std::setw(4) << std::left << 1 << "|" << o.has_value() << nullopt + hex + setw + left + in_place + string << std::endl; std::optional<int> p(std::in_place, 3); return *p; }
}
namespace n2 {
int go() { int cout = 3; std::cout << cout << "\n"; return 0; }
}
namespace n3 {
int go() { int endl = 4; std::cout << endl << std::endl; return 0; }
}
namespace n4 {
int go() { int hex = 6, setw = 7, left = 8; std::cout << std::hex << 255 << std::setw(4) << std::left << 1 << "|" << hex + setw + left << std::endl; return 0; }
}
namespace n5 {
int go() { int nullopt = 5, in_place = 9, string = 2, ignore = 1; std::optional<int> o = std::nullopt; std::optional<int> p(std::in_place, 3); std::string s = "ab"; printf("%d %d %d %s\n", nullopt + in_place + string + ignore, o.has_value(), *p, s.c_str()); return 0; }
}
namespace n6 {
int sq(int a, int b) { return a * 10 + b; }
int go() { std::vector<int> v{ 3, 1, 2 }; auto max = std::max(4, 5); auto count = std::count(v.begin(), v.end(), 1); auto sort = 3; std::sort(v.begin(), v.end()); auto begin = std::begin(v); int accumulate = std::accumulate(v.begin(), v.end(), 0); auto find = std::find(v.begin(), v.end(), 2); int size = std::size(v), swap = 1, move = 2; std::swap(size, swap); int z = std::move(move); auto greater = std::greater<int>{}; std::sort(std::begin(v), std::end(v), greater); printf("%d %d %d %d %d %d %d %d %d %d\n", max, (int)count, sort, *begin, accumulate, (int)(find - v.begin()), size, swap, z, v[0]); return 0; }
}
namespace n7 {
int go() { int max = 3; max = std::max(max, 7); return max; }
}
namespace n8 {
int go() { auto max = std::max(4, 5); max = std::max(max, 7); return max; }
}
namespace n9 {
int go() { int a[3] = { 4, 8, 2 }; int max = 0; for (int x : a) max = std::max(max, x); int min = a[0]; for (int x : a) min = std::min(x, min); return max * 10 + min; }
}
namespace n10 {
int go() { std::vector<int> v{ 3, 1, 2 }; auto begin = 3; auto x = std::begin(v); return *x + begin; }
}
namespace n11 {
int go() { std::vector<int> v{ 3, 1, 2 }; int k = 4; auto begin = k; auto x = std::begin(v); int end = 3; auto y = std::end(v); return *x + begin + (y - x) + end; }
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
}
