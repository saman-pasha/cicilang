// an overrider whose result is another: by the slot that it overrides, its qualifiers too, the note at the nearest base's
struct A { virtual int f(); virtual int g() const; virtual int h(int); virtual A *k(); virtual int m() &; virtual int n(long); virtual void p(int); };
struct B : A { int f(); long g(); int h(int); long h(long); };
struct C : B { long f(); };
struct D : B { void h(int); int *k(); long m() &&; long n(int); double g() const; };
struct E : A { bool m() &; char n(long) { return 0; } void p(int); int p(long); };
struct F : A { using A::h;
  virtual int h(char); };
struct G : F { long h(int); };
int main() { return 0; }
