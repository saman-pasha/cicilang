#include <typeinfo>
extern "C" int printf(const char *, ...);
struct K { virtual int f(); virtual ~K() {} int v = 1; };
struct L : K { int f() override; int w = 2; };
struct M2 { virtual int g(); }; struct V : K, M2 { int f() override; int g() override { return 7; } };
struct W { virtual int h() { return 3; } virtual ~W() {} };
const char *n1(); int t1(K *); void th(int); const std::type_info &ti(int);
