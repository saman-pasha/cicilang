// decltype((::o)) through a directive
extern "C" int printf(const char *, ...);
namespace w_ { int o = 1; } using namespace w_; int main() { decltype((::o)) d = ::o; d++; printf("%d\n", o); }
