enum class C { x, y }; int main() { C *q = new C{9}; delete q; C *q2 = new C{C::y}; delete q2; return 0; }
