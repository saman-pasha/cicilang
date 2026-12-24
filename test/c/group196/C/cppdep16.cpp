// the read's words of deprecated types beside the lowering's of functions, constructors and instances, on lines of both (1.6.196)
typedef int num_t [[deprecated("n")]];
struct [[deprecated("p")]] Pt { int x, y; };
struct Box { [[deprecated("box")]] Box(int n) : v(n) {} Box() : v(0) {} [[deprecated]] operator int() const { return v; } [[deprecated("add")]] Box &operator+=(int k) { v += k; return *this; } int v; };
template <class T> [[deprecated("tw")]] T twice(T t) { return t + t; }
enum Col { red [[deprecated("r")]], green };
[[deprecated("mk")]] Box mk(num_t n);
Box mk(int n) { return Box(n); }
namespace [[deprecated("ns")]] geo { inline int area(int w) { return w; } }
int f(int k) {
  num_t a = twice(k); Box b(a);
  b += 2; Pt p = {1, 2};
  for (num_t i = 0; i < 2; i++) a += geo::area(i);
  { long num_t = 4; int red = 2; a += (int)num_t + red; }
  Box c = mk(green);
  num_t d = red + twice(1);
  return a + b + (int)c + p.x + d + (int)sizeof(Pt);
}
int main() { return f(1) == 0; }
