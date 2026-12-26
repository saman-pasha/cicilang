struct S { int v = 1; S() {} S(int x) : v(x) {} };
struct C1 { int v; C1(int x) : v(x) {} };
struct A1 { int x, y; };
void a1(const int &);
void a1(double);
template <class T> void a2(T &);
void a2(C1);
void a2(A1);
void a3(C1);
void a3(A1);
void a4(C1);
template <class T> void a4(T &);
int main() { S s;
 a1(nullptr);
 a3(s);
 a4(S()); }
