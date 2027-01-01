struct A { enum class E { a, b }; };
int main() { A::E e = A::E::a; int x = e; }
