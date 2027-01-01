#include <algorithm>
#include <cstdlib>
#include <map>
#include <memory>
#include <string>
#include <tuple>
#include <utility>
#include <vector>
extern "C" int printf(const char *, ...);
int iw_first = iw_undeclared;   // an error of the file first, after which the check goes on from one function to the next
extern "C" int puts(const char *);
struct De1 { void operator()(int *p1) const { delete p1; delete p1; } }; int go1() { std::unique_ptr<int, De1> b1(new int(5)); return *b1; }
struct De2 { void operator()(int *p2) const { delete p2; printf("%d", *p2); } }; int go2() { std::unique_ptr<int, De2> b2(new int(5)); return *b2; }
struct De3 { void operator()(int *p3) const { delete p3; } }; int go3() { std::unique_ptr<int, De3> b3(new int(5)); int *q3 = new int(4); De3()(q3); return *q3; }
struct FC4 { bool mine4; int operator()(std::FILE* f4) const noexcept { if (mine4) { std::fclose(f4); } return std::fgetc(f4); } };
int go4() { std::unique_ptr<std::FILE, FC4> f4(std::tmpfile(), FC4{true}); std::fputs("x", f4.get()); puts("ok"); }
void f5(int *p5) { delete p5; } int go5() { int *q5 = new int(3); f5(q5); return 0; }
struct D6 { void operator()(int *p6) const { delete p6; } }; int go6() { int *q6 = new int(3); D6()(q6); return 0; }
struct R7 { std::vector<int> v7; };
int go7() {
  std::vector<std::string> v7{"a", "b"}; auto &x7 = v7[0]; x7 += "c"; auto &y7 = v7.back(); y7 = x7; std::vector<std::string> w7 = std::move(v7); printf("%s %s\n", w7[0].c_str(), w7[1].c_str());
  std::map<std::string, std::vector<int>> m7; auto &q7 = m7["k"]; q7.push_back(1); q7.push_back(2); for (auto &[k7, t7] : m7) { for (auto &i7 : t7) i7 *= 3; auto &f7 = t7.front(); f7 += 1; } printf("%d %d\n", q7[0], m7["k"][1]);
  std::vector<R7> rs7(2); for (auto &r7 : rs7) { r7.v7.push_back(4); auto &z7 = r7.v7; z7.push_back(5); } auto &last7 = rs7.back(); last7.v7.clear(); rs7.pop_back(); printf("%zu %zu\n", rs7.size(), rs7[0].v7.size());
  const auto &cv7 = w7; const std::string *best7 = nullptr; for (const auto &s7 : cv7) if (!best7 || s7 > *best7) best7 = &s7; printf("%s\n", best7->c_str());
  int *p7 = nullptr; for (auto &i7 : rs7[0].v7) if (i7 == 5) p7 = &i7; *p7 = 9; printf("%d\n", rs7[0].v7[1]);
}
struct P8 { std::pair<std::string, int> q8{"a", 1}; std::pair<std::string, int> &get() { auto &[n8, k8] = q8; n8 += "b"; k8++; return q8; } const std::string &name8() const { const auto &[n8, k8] = q8; return n8; } };
int go8() {
  P8 p8; auto &[n8, k8] = p8.get(); k8 = 7; printf("%s %d %s\n", n8.c_str(), p8.q8.second, p8.name8().c_str());
  std::tuple<int, std::string> t8{1, "x"}; auto &s8 = std::get<1>(t8); s8 = "yy"; auto &[a8, b8] = t8; a8 = 5; printf("%d %s %s\n", std::get<0>(t8), b8.c_str(), s8.c_str());
  int i8 = 3, j8 = 9; int &m8 = const_cast<int &>(std::max(i8, j8)); m8 = 1; printf("%d %d\n", i8, j8);
  std::map<int, std::string> mp8{{1, "q"}, {2, "r"}}; auto it8 = mp8.find(2); auto &[key8, val8] = *it8; val8 += "!"; mp8.erase(1); printf("%d %s\n", key8, val8.c_str());
  std::pair<int, int> z8{3, 4}; auto [u8, w8] = z8; std::swap(u8, w8); auto &[g8, h8] = z8; std::swap(g8, h8); printf("%d %d %d %d\n", u8, w8, z8.first, z8.second);
}
int main() { return 0; }
