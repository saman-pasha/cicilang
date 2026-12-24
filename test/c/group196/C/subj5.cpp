struct S { static int a __attribute__((used)); static inline int b __attribute__((used)) = 1; static const int c __attribute__((used)) = 2; __attribute__((retain)) static int d, e; int m __attribute__((used)); [[gnu::used]] static int f; static constexpr int g [[gnu::used]] = 1; };
[[gnu::used]] extern int x; extern int y [[gnu::retain]];
namespace n { extern int z __attribute__((used)); }
extern "C" { extern int w __attribute__((used)); int w2 __attribute__((used)); }
extern "C" int w3 __attribute__((used)); extern "C" int w4 [[gnu::used]];
int S::a __attribute__((used)) = 1;
template <class T> struct Q { static int a __attribute__((used)); };
