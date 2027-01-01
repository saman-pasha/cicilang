struct A { struct N { }; typedef int N; };
struct B { typedef int N; struct N { }; };
struct C { typedef int N; typedef long N; };
struct D { typedef int N; typedef int N; };
struct E { using N = int; using N = int; };
struct F { enum N { a }; using N = int; };
struct G { struct N; struct N { int a; }; };
struct H { typedef struct N { } N; };
struct J { typedef int N; int N; };
struct K { int N; typedef int N; };
int main() { }
