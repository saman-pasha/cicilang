extern "C" int printf(const char *, ...);
namespace N { int a[3]; }
int main() { [[maybe_unused]] int a = 5; int s = (int)sizeof(decltype(N::a)); printf("%d\n", s); }
