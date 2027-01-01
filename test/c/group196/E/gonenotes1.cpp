struct X { X() = delete; X(int); }; struct NC { NC(int); }; struct RF { int &r; }; struct CM { int a; const int c; }; struct ND { ~ND() = delete; };
struct Y { X x; };
struct Z : Y { int k; };
struct W { NC n; int m; }; struct V { int v = 1;
  ND d; };
class P { ~P(); }; struct Q { P p; };
void f1() { X x; }
void f2() { X a[2]; }
void f3() { Y y; }
void f4() { Z z; }
void f5() { W w; }
void f6() { RF r; }
void f7() { CM c; }
void f8() { V v; }
void f9() { Q q; }
int main() { return 0; }
