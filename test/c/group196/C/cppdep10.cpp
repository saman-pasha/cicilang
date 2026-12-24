struct __attribute__((deprecated("use N"))) S { int a; };
class [[deprecated]] D { public: int b; };
enum [[deprecated("e")]] E { X, Y [[deprecated("y")]] };
S s;
struct S t;
D d;
E e = X;
int main() { S l{1}; return Y + l.a; }
