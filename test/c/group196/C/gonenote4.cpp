struct C { private: C(); }; struct D { C c; }; struct E : C { }; struct P { protected: P(); }; struct R { P p; };
int main() {
  D d;
  E e;
  R r;
  C c;
  P p;
}
