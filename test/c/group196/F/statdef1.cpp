struct A { A(); ~A(); int j; }; struct A2 { A2(); int j; }; struct S { static A a; static int *p; static A b; static A2 c; static int i; }; struct W { A w; static A wa; }; class Q { static A qa; }; 
A S::a = 1;
A2 S::c = 1;
A S::b(1, 2);
A W::wa = 1;
A Q::qa = 1;
int *S::p = 5; int f() { return *S::p; }
int S::i = "x"; 
