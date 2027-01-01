struct T { int a; T(int v); }; struct P { int a; };
namespace n { T f(int); P p(); T &&m(); int i(); }
int main() {
  T &f = n::f(3);
  P &p = n::p();
  T &m = n::m();
  int &i = n::i();
}
