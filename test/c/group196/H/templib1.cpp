// pointers into temporaries of the library that are used while they live, and values that outlive them
#include <cstdio>
#include <cstring>
#include <string>
#include <string_view>
#include <tuple>
#include <vector>
static const char *data(const char *p) { return std::string_view(p).data(); }
static int len(const std::string &s) { int n = (int)std::strlen((s + "x").c_str()); n += (int)std::string(s).size(); return n; }
static int tup() { int x = 7; int *p = std::get<0>(std::make_tuple(&x)); return *p; }
static int ext() { const std::string &r = std::string("abc"); const char *c = r.c_str(); return c[1]; }
static int loop() { int n = 0; for (char c : std::string("ab")) n += c; for (int i : std::vector<int>{1, 2}) n += i; return n; }
static int copy() { std::string t = "abcdefghijklmnopqrstuvwxyz"; std::string u = std::string(t).c_str(); const char *q = std::strchr(u.c_str(), 'c'); return *q; }
int main() { std::puts(data("text")); std::printf("%d %d %d %d %d\n", len("ab"), tup(), ext(), loop(), copy()); return 0; }
