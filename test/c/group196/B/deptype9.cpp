// a deprecated enumeration in a case label, a nested class of a deprecated one as a type (1.6.196)
enum class [[deprecated]] E : char { a, b };
enum class [[deprecated("w")]] G { a, b };
enum [[deprecated]] H { ha, hb };
int f(E e, G g, H h) {
  switch (e) { case E::a: break; case E::b: break; }
  switch (g) { case G::a: break; case G::b: break; }
  switch (h) { case ha: break; case H::hb: break; }
  return 0; }
namespace a { struct [[deprecated]] Old { int v = 0; struct Nest { int n; }; enum { red }; }; }
struct H1 { a::Old *p; };
struct H2 { a::Old::Nest n; };
struct H3 { using T = a::Old; T t; };
struct H4 { int c = a::Old::red; };
int m2() {
  a::Old::Nest q; int k = a::Old::red; auto z = sizeof(a::Old::Nest); (void)z;
  return q.n + k; }
int r = a::Old::red;
void f(a::Old::Nest);
a::Old::Nest g1; a::Old::Nest *g2(int);
int main() { return 0; }
