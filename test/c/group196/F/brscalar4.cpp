struct Q { Q(int); }; 
struct R { static void e(Q q); void f(Q q); };
void g(Q q);
void k(R r) { R::e({"a"}); r.f({"a"}); g({"a"}); R::e("a"); r.f("a"); g("a"); }
