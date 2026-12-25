// an attribute of the guidelines or of Microsoft among the rest: one such name failed the whole walk (1.6.218)
enum [[gsl::suppress("x")]] E { A [[gsl::suppress("x")]], B [[gsl::suppress]] };
typedef int T [[gsl::suppress("x")]];
[[gsl::suppress(1)]] int a;
[[gsl::suppress]] int b;
[[gsl::Owner]] int c;
[[gsl::Owner(int)]] int c2;
[[gsl::Pointer(int)]] void d();
struct [[gsl::Owner(int)]] O { int o [[gsl::Owner(int)]]; };
struct [[gsl::Owner]] O2 { };
struct [[gsl::Owner(1)]] O3 { };
struct [[gsl::Pointer("x")]] O4 { };
[[msvc::noinline]] void e();
[[msvc::constexpr]] void e2();
[[clang::suppress("x")]] int f;
enum [[clang::suppress("x")]] E2 { A2 [[clang::suppress("x")]] };
[[omp::directive(parallel)]] void e3();
[[nodiscrd]] int z();
int main() { return 0; }
