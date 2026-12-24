#include <functional>
#include <utility>
struct NoD { ~NoD() = delete; };
struct A { std::pair<int, NoD> p; };
struct B { int k = 3;
  std::reference_wrapper<int> r; };
struct D : B { };
struct T { std::reference_wrapper<int> r; void f() {} virtual ~T() {} };
void f1() { A a; }
int f2() { B *p = new B(); delete p; return 0; }
void f3() { D d; }
void f4() { T t; }
int main() { return 0; }
