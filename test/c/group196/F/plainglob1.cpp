struct N { int k; }; struct E { };
N g = 1;
N h{1}; N h2 = {1}; N h3 = "x"; E e = 1; static N g4 = 1.5;
void f() { static N s = 1; N x = 1; }
