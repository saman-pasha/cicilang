#include <cstdio>
#include <source_location>
namespace n1 {
void w(std::source_location s=std::source_location::current()){ printf("%u:%u\n", s.line(), s.column()); }
int go(){ w(); w();
  w(), w(); int a = (w(), 1) + (w(), 2); return a - 3; }
}
namespace n2 {
int go(){ auto l=[](int i){ puts(__PRETTY_FUNCTION__); puts(__func__); puts(__FUNCTION__); }; l(2); auto g = [](auto x, int y) { puts(__PRETTY_FUNCTION__); }; g(1, 2); [] { puts(__PRETTY_FUNCTION__); }(); return 0; }
}
namespace n3 {
namespace n { struct S { void f(int, const char *) const { puts(std::source_location::current().function_name()); } template <class T> T g(T t) { puts(std::source_location::current().function_name()); return t; } static int h() { puts(std::source_location::current().function_name()); return 0; } }; template <class T, int N> void k() { puts(std::source_location::current().function_name()); } }
int go(){ n::S s; s.f(1, ""); s.g(2.5); n::S::h(); n::k<int, 3>(); [] { puts(std::source_location::current().function_name()); }(); [](auto a) { puts(std::source_location::current().function_name()); }(1); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
}
