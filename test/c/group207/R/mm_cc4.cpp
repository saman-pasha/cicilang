struct A { int a; };
template <class T> int via(T &&t) { t.a = 90; return t.a; }
int main() { A a{1}; const A ca{2}; 
  A x = A(a), y(A(ca)); via(x.a, y.a); via((A)a); }
