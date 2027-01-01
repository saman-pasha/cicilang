struct Fn { int operator()(int) const; int operator()(int *, int = 0); }; struct None { None(); int a; };
struct B { void operator()(int); }; struct D : B { int k; };
struct Sur { using FP = int (*)(int); operator FP() const; }; 
struct S { Fn f; None n; D d; Sur s; void m() { f("x"); n(); this->n(1); d("y"); f(1); d(2); s(1); } void c() const { d(1); f(1); f(nullptr); } };
