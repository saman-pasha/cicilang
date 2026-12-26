#include <cstdio>
#include <string>
#include <utility>
struct Base { virtual ~Base() {} };
struct I0 { std::string n; I0(const char *s) : n(s) {} ~I0() { std::printf("~%s ", n.c_str()); } };
struct I1 : Base { std::string n; I1(const char *s) : n(s) {} ~I1() { std::printf("~%s ", n.c_str()); } };
struct I2 { virtual int id() { return 1; } std::string n; I2(const char *s) : n(s) {} ~I2() { std::printf("~%s ", n.c_str()); } };
struct I3 : Base { std::string n; I3(const char *s) : n(s) {} };
int main() { { I0 a("a"); a = I0("one"); I0 b(std::move(a)); } { I1 a("a"); a = I1("two"); I1 b(std::move(a)); } { I2 a("a"); a = I2("three"); I2 b(std::move(a)); }
  I3 a("a"), c("ccc"); a = std::move(c); std::printf("[%s] ", c.n.c_str()); I3 b(std::move(a)); std::printf("[%s]\n", a.n.c_str()); }
