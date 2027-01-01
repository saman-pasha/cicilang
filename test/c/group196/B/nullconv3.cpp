// a bool of nullptr by a direct initialization (1.6.214)
struct A { bool b{nullptr}; bool c = bool(nullptr); };
struct B { bool b; B() : b(nullptr) {} B(int) : b{nullptr} {} };
bool g{nullptr}; bool h(nullptr);
int main() { bool l{nullptr}; bool m(nullptr); A a; B b; B b2(1); bool q = static_cast<bool>(nullptr); return l || m || a.b || b.b || b2.b || g || h || q || a.c; }
