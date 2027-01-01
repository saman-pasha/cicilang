extern "C" int printf(const char *, ...);
struct B { virtual ~B() { printf("~B\n"); } int b = 1; };
struct D : B { ~D() { printf("~D\n"); } int d = 2; };
struct P { ~P() { printf("~P\n"); } int p; };
struct Q : P { ~Q() { printf("~Q\n"); } };
union Hold { D d; Q q; int i; Hold() : i(0) {} ~Hold() {} };
void end(B *b) { b->~B(); }
void end(B &b) { b.~B(); }
void base(B *b) { b->B::~B(); }
void end(P *p) { p->~P(); }
template <class T> void kill(T &t) { t.~T(); }
int main() {
  Hold h;
  static_assert(sizeof(h) >= sizeof(D), "");
  D a, b, c;
  end(&a);
  end(b);
  base(&c);
  B &r = a;
  kill(r);
  Q q;
  end(&q);
  kill(q);
}
