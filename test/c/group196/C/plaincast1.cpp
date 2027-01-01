// 1.6.214: a scalar cast to a plain record before C++20's parenthesized aggregates, and a list for a record of no members
struct Al { int k; }; struct No {}; struct Fn { int k; int f() { return k; } }; union Un { int a; float b; };
int main() {
  auto a = Al(1);
  auto b = static_cast<Al>(2.5);
  auto c = new Al(3);
  auto d = No{1};
  auto e = No(1);
  auto f = Un(1);
  auto g = (Al)7;
  auto h = new Fn(1);
  Al i = Al{4};
}
