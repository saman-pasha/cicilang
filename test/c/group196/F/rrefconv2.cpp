#include <cstdio>
#include <string>
#include <vector>
#include <map>
struct T { std::string s; T(const char *p) : s(p) { std::printf("+ "); } T(const T &o) : s(o.s) { std::printf("c "); } T &operator=(const T &o) { s = o.s; std::printf("= "); return *this; } T &operator=(T &&o) { s = std::move(o.s); std::printf("M "); return *this; } T(T &&o) : s(std::move(o.s)) { std::printf("m "); } };
int main() { std::vector<T> v; v.reserve(8); v.push_back("abc"); T t("x"); v.push_back(t); v.push_back(std::move(t)); v.insert(v.begin(), "q"); v.emplace_back("z"); std::map<int, T> m; m.insert({1, "p"}); m.emplace(2, "r"); m.insert_or_assign(3, "w"); std::vector<std::string> w; w.push_back("k"); w.push_back({3, 'c'}); std::string a = "x"; a += "y"; std::printf("\n%d %d %s %s\n", (int)v.size(), (int)m.size(), w[1].c_str(), a.c_str()); return 0; }
