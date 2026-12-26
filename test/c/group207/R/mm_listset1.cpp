#include <cstddef>
struct S { int s = 2; S() {} S(int x) : s(x) {} };
struct A { int x, y; };
struct X { explicit X(double); };
struct C5 { operator bool() const; };
struct NoD { NoD(int, int); };
enum class EC { a };
enum E { e1 };
void a1(int);
void a1(S &);
void a1(EC);
void a1(A);
void a1(X);
void a1(NoD);
void a1(int *);
void a1(E);
void a1(std::nullptr_t);
void a1(S);
void a1(int &);
void a1(int (&&)[2]);
void b1(EC); void b2(S &); void b3(X); void b4(int *); void b5(int); void b6(A); void b7(E);
int main() {
  b1({1});
  b2({1});
  b3({2.5});
  b4({1, 2});
  b5({1, 2});
  b6({1, 2, 3});
  b7({1});
  b5({nullptr});
  a1({"a", "b"});
  a1({1, 2});
  a1({});
  a1({2.5});
}
