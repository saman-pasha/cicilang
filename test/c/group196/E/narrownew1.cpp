struct A { char a; }; struct B { char a; B() = default; int k = 1; }; struct C { A a; short s; };
int f1(int n) { A *q = new A{n}; delete q; return 0; }
int f2(int n) { C *q = new C{{n}, 2}; delete q; return 0; }
int f3(int n) { C *q = new C{{'a'}, n}; delete q; return 0; }
int f4(int n) { A *q = new A[2]{{n}, {1}}; delete[] q; return 0; }
int main() { return 0; }
