#define UN __attribute__((unavailable))
#define UM(m) __attribute__((unavailable(m)))
enum E { A UN, B UM("no B"), C };
struct UM("nos") S { int a; };
class UN K;
typedef int T UM("no T");
using V __attribute__((unavailable)) = long;
enum UN E2 { X, Y };
namespace n { struct UN N { int v; }; enum class F { P UN, Q }; }
struct D { S *p; int k; };
int f(T x) { return x; }
int g() { return A + C; }
int h() { return B; }
S s;
K *kp;
V v;
E2 e2;
n::N *np; int i = (int)n::F::P;
template <class Z> int t(Z z) { S q; return 0; }
struct UN W { W *next; int m() { W w; return 0; } };
int main() { return C; }
