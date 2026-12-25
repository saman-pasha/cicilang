// ... C++23's explicit object parameter of a lambda, whose `this' ends no value (1.6.218)
int f1() { auto fact = [](this auto self, int n) { if (n <= 1) return 1; return n * self(n - 1); }; return fact(3) }
struct S { int a; S *me(this S &s, int n) { return &s; } int g() { return this->a } };
int main() { S s{1}; return s.me(1)->a }
