// A DEFAULT MEMBER INITIALIZER THAT IS AN ERROR, AND THE CONSTRUCTORS THAT TAKE IT (1.6.219)
struct X { X() = delete; X(int) {} };
struct Y { Y(int); };
struct W {
  W() : a(1) {}
  W(int) : a(2), x(1) {}
  W(char);
  int a;
  X x = X();
};
W::W(char) {}
struct V { X x = X(); int b; };
struct U { U() {} Y y = Y(); };
int main() { V v; W w; (void)w; return v.b; }
