// a static data member's initializer against its type, out of its class and in it, and a scalar for a class at file scope (1.6.214)
struct Q { int a; };
struct R { R(int); };
int g(int);
struct B {
  static int *p; static int i; static int arr[]; static const char *s; static Q q; static R r; static int &ref; static float f; static int j, k, u;
  static const int c = "a";
  static inline int in = "a";
  static inline int *ip = 3;
  static constexpr int *cp = 3;
};
int *B::p = 3;
int B::i = "a";
int B::arr[] = { 1, "a" };
const char *B::s = 'a';
Q B::q = 3;
R B::r = "a";
int &B::ref = 3;
float B::f = nullptr;
int B::j = "a", B::k = g("a");
int B::u = zz + 1;
namespace n { struct M { static int *w; struct D { static int *w; }; }; }
int *n::M::w = 3;
int *n::M::D::w = 4;
Q gq = 3;
R gr = "a";
int main() { return 0; }
