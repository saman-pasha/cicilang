extern "C" int printf(const char *, ...); extern const int k = 3; static const int s = 3;
template <const int &R> struct W { template <class U> int h() { return &R == &k; } }; int main() { W<k> a; printf("%d\n", a.h<int>()); }
