namespace n { enum class c { p, q }; enum e { r }; }
using enum n::c;
using n::c::q;
struct S { using enum n::e;
  int k = 1; };
template <class T> int f() { using enum n::c; return (int) q; }
int main() { using enum n::c;
  using n::c::p; { using n::e; }
  int a[3] = {7, 4, 5}; return a[1] + f<int>() - 5; }
