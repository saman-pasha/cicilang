struct A { friend virtual void f();
 friend static void g();
 friend inline void h() { }
 friend constexpr int k() { return 1;
 }
 friend explicit void m();
 friend mutable void n();
 };
