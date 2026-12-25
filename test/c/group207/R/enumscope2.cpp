// OPERANDS OF AN ENUMERATION TYPE (1.6.219)
namespace n { enum E { a }; enum class G { c }; int f() { E e = a; return *e; } int f2(G g) { return *g; } }
struct S { enum F { b }; int g(F f) { return *f; } int h(F f) { return f->x; } int k(F f) { return f.x; } };
enum H { d } h1;
int t() { return *h1; }
int main() { return 0; }
