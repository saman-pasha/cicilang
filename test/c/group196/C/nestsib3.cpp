struct Out { class In; struct User { In *p; };
  struct Aft { In v; };
  class In { public: int v = 4; }; struct After { In v; }; };
struct P { int k;
  struct Q { Q q; }; };
struct P2 {
  struct R { P2 p; }; };
struct X; namespace n { struct X2; struct Y { struct Z { X x; }; };
  struct Y2 { X2 y; }; }
template <class T> struct B { struct I { T v; }; }; struct D : B<int> { struct N { I i;
    X z; }; };
int main() { return 0; }
