int * [[maybe_unused]] p1; int * [[deprecated]] p2;
int * [[gnu::aligned(8)]] p5; int * [[clang::nomerge]] p6;
int * [[gnu::cold, gnu::hot]] p8;
int f1(int) [[maybe_unused]]; int f2(int) [[nodiscard]];
int f4(int) [[gnu::noreturn]]; int f5(int) [[gnu::section("x")]];
int f6(int) [[deprecated]]; int f8(int) [[clang::overloadable]];
int a1[3] [[gnu::unused]]; int a2[3] [[maybe_unused]]; int (* [[gnu::unused]] q)(int);
int [[gnu::unused]] b1; int [[maybe_unused]] b2; int [[gnu::aligned(8)]] b3;
const [[gnu::cold]] int b4 = 1; int [[gnu::weak]] b6; extern [[gnu::cold]] int b7;
void g(int [[gnu::unused]] x, int * [[maybe_unused]] y) { int [[gnu::unused]] z; int * [[gnu::unused]] w; }
int f7(int) [[gnu::weak]]; int k(void) { return f1(1) + f7(1); }
