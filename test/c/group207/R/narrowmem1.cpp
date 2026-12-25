// A CONSTRUCTOR'S BRACED INITIALIZERS THAT NARROW (1.6.219)
struct S { int a; unsigned char b;
  S() : a{2.5}, b{300} {}
};
int main() { S s; return s.a; }
