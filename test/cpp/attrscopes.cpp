// the subjects of every scope in C++ (1.6.169): a namespace's and a linkage specification's declarations are the file's; a
// class's members; another language's name with arguments of which clang says another word
namespace n1 { __attribute__((cold)) long k1; }
extern "C" { void k2(int a) __attribute__((stdcall)); }
namespace n3 { namespace m { static short k3 __attribute__((cold)) = 1; } }
namespace { __attribute__((cold)) int k4, k5; }
namespace n6 { __attribute__((noreturn(1))) void k6(void); __attribute__((hot, cold)) void k7(void); }
struct S8 { __attribute__((cold)) int m; int n __attribute__((cold)); };
void k9(void) { __attribute__((cold)) int v; (void)v; l: __attribute__((cold)); goto l; }
void k10(__attribute__((cold)) int p);
typedef int t11 __attribute__((cold));
enum E12 { e12a __attribute__((cold)) };
void k13(void) { __attribute__((counted_by)) long v; (void)v; }
__attribute__((btf_type_tag)) int k15;
int k16(int a) __attribute__((cold)) { return a; }
class K17 { public: __attribute__((cold)) long m; private: int n __attribute__((cold)); };
struct B18 { int b; }; struct K18 : B18 { long m __attribute__((cold)); };
struct K19 : public B18, K17 { __attribute__((cold)) short m : 3; unsigned n : 5 __attribute__((cold)); };
void k20(void) { static long v __attribute__((cold)); (void)v; }
void k21(long __attribute__((cold)), int b);
extern long w22; void k22(void) { extern long w22 __attribute__((cold)); (void)w22; }
struct K23 { static long m __attribute__((section("__DATA,__x"))); int n __attribute__((cold)); };   // a name that Mach-O takes too: on a Mac the check is this file by clang++
extern long w24; void cl24(long *); void k24(void) { extern long w24 __attribute__((cleanup(cl24))); (void)w24; }
int main() { return 0; }
