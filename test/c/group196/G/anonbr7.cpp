// a default member initializer of an anonymous struct that names a member, where the inner braces give its member nothing and an
// item follows, is refused by name, never built with what the name is where the list stands (1.6.196)
struct D { int a; struct { int b; int c = b; }; int d; };
int main() {
  int b = 9; D e = { 1, { 2 } };
  D d = { 1, { 2 }, 8 }; return d.c + e.c + b; }
