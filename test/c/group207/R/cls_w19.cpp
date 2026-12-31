struct A { enum class E { a }; enum F { b }; }; namespace n { enum class G { c }; }
int main() { int x = A::E::a;
  int y = n::G::c;
  int z = A::b;
  int w; w = A::E::a;
  A::F f = 0;
  A::F g = A::E::a;
  char c = {A::E::a};
  int d(A::E::a);
  double e = n::G::c; bool h = A::E::a; int i{n::G::c}; }
void k(int); int m() { k(A::E::a); return A::E::a; } int o = A::E::a; struct P { int q = A::E::a; };
