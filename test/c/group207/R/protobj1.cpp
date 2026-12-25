// A PROTECTED MEMBER THROUGH ANOTHER CLASS'S OBJECT (1.6.219)
struct Base { protected: int secret = 3; int sf(); static int st; static int sg(); };
struct Derived : Base { int peek(Base &b) { return b.secret; } int peek2(Base *b) { return b->secret; }
  int peek3(Base &b) { return b.sf(); }
  int peek4(Base &b) { b.secret = 3; return b.st + b.sg(); }
  int peek5(Base &b) { int x = b.secret + 1; if (b.secret) return x; return Base::secret; } };
struct Other { int peek(Base &b) { return b.secret; } };
struct D2 : Derived { int p(Base &b) { return b.secret; } int q(Derived &d) { return d.secret; } int r(D2 &d) { return d.secret; } };
int f(Base &b) { return b.secret; }
int main() { return 0; }
