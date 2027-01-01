struct S { int a; int f(int); void g() const; int ar[2]; }; struct T {}; 
int (S::*pf)(int) = &S::f; int S::*pd = &S::a; void (S::*pg)() const = &S::g; int (S::*pr)[2] = &S::ar;
int main() { int i = pf; int j = pd;
 int k = pg; int l = pr; T t = pf;
 int S::*volatile v = pf; int S::**w = pd; const int S::*c = &S::a; int m = c; int n = v; int (S::*&rr)(int) = pf; int o = rr; int S::*arr[3]; int p = arr; pd = pf; return 0; }
