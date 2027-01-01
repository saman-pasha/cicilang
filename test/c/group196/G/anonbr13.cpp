// ... a designator inside, and a member's default initializer that names a member (1.6.196)
struct D { int a; struct { int b; int c = b; }; int d; };
int main() {
  int b = 9;
  D d = { 1, { .b = 2 }, 8 }; return d.c + b; }
