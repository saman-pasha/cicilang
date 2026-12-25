// a return against its function's result: a member's, a template's at its definition and again in each instance
template<class T> int t1(T t) { return; }
template<class T> void t2(T t) { return 1; }
template<class T> void t3(T t) { return t; }
template<class T> T t4(T t) { return; }
template<class T> int t5(T t) { if (t) return; auto l = [] { return; }; l(); return 1; }
template<class T> struct M { int m1() { return; }
 void m2() { return 1; } void m3() { return m2(); } void m4() { return T(); } };
struct P { int m1() { return; } void m2() { return 1; } };
int f1() { return; }
void f2() { return 1; }
int main() { t1(1); t2(1); t3(1); t4(1); t5(1); M<int> m; m.m1(); m.m2(); m.m4(); return 0; }
