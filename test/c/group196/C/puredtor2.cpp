// 1.6.214: a class whose destructor alone is pure is abstract
struct Va { virtual ~Va() = 0; };
struct W : Va {};
struct V2 {
  virtual int f() = 0;
  virtual ~V2() = 0; };
void g(Va &);
int main() {
  new Va;
  Va v;
  W w;
  V2 b;
  g(w);
}
