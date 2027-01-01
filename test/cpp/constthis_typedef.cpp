// A CONST OBJECT BY A TYPEDEF'S NAME (1.6.83)
struct S { int v; int get() { return v; } };
typedef const S CS;
int main() { CS s{}; return s.get(); }
