// ::w beside the name declared
extern "C" int printf(const char *, ...);
namespace w_ { int w = 2; } using namespace w_;
int main() { int & w = ::w; w = 8; printf("%d\n", w_::w); }
