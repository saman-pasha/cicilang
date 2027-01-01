struct X { }; 
struct Cfg { int a = 1; Cfg(X); Cfg(int a) : a(a) {}
 Cfg() = default; Cfg(int, int);
  };
int main() { Cfg c1("x"); return c1.a; }
