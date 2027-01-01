#include <compare>
struct P { int a; auto operator<=>(const P &) const = default; };
struct Q { int a; int operator<=>(const Q &) const { return 0; } };
struct R { int a; void operator<=>(const R &) const { } };
int main() { P p{1}, q{2}; Q r{1}; R s{2}; int i = 1, j = 2; double d = 1;
  p <=> q;
  r <=> r;
  i <=> j;
  d <=> j;
  s <=> s;
  return i; }
