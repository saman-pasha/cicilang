// ... through classes, nested namespaces and an alias of one, and a template's argument.
extern "C" int printf(const char*,...);
namespace n1 { struct S { enum E { p = 1, q }; }; enum { a = 3 }; }
namespace n2 { struct S { enum E { p = 7, q }; }; enum { a = 4 }; namespace in { enum M { Fast = 30 }; } }
namespace n1 { enum M { Fast = 40 }; namespace in { enum M { Fast = 60 }; } }
enum M { Fast = 50 };
template <int N> struct I { static const int v = N; };
int main(){ printf("%d %d %d %d\n", (int)n1::S::q, (int)n2::S::q, (int)n2::S::E::q, (int)n2::a);
  printf("%d %d %d %d %d\n", (int)n2::in::M::Fast, (int)n1::M::Fast, (int)n1::in::M::Fast, (int)M::Fast, (int)::M::Fast);
  namespace z = n2::in; printf("%d %d\n", (int)z::M::Fast, I<n1::in::M::Fast>::v); return 0; }
