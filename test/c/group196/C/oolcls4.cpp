struct A { void f(); static int k; int g(); };
void A::f() {}
void A::f() {}
int A::k = 1;
int A::g() { return 1; }
int A::k = 2;
int A::g() { return 1; }
int main() {}
