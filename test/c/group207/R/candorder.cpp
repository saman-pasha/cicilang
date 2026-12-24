// THE CANDIDATES OF ONE DISTANCE (1.6.207): clang++ notes those that have too few parameters first, then those that have too many
void f(int, int, int);
void f(int);
void g(int);
void g(int, int, int);
struct A { A(int); A(int, int, int); };
struct B { B(int, int, int); B(int); };
int main() {
  f(1, 2);
  g(1, 2);
  A a(1, 2);
  B b(1, 2);
}
