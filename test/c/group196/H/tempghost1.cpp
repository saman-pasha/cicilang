// a temporary that a walk registered and the statement does not name is destroyed by nothing
#include <cstdio>
#include <cstring>
#include <string>
static int len(const std::string &s) { int n = (int)std::strlen((s + "x").c_str()); return n; }
static int cond(const std::string &s) { int k = 0; while (std::strlen((s + "yy").c_str()) > 3u + k) k++; return k; }
static int fr(const std::string &s) { int t = 0; for (size_t i = 0; i < std::strlen((s + "z").c_str()); i++) t++; return t; }
static bool eq(const std::string &s) { if (std::strcmp((s + "x").c_str(), "abx") == 0) return true; return false; }
static size_t ret(const std::string &s) { return std::strlen((s + "xyz").c_str()); }
int main() { std::printf("%d %d %d %d %zu %d\n", len("ab"), cond("abcd"), fr("ab"), eq("ab"), ret("ab"), std::strcmp((std::string("a") + "b").c_str(), "ab")); return 0; }
