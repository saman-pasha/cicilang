struct A { int v; }; bool operator==(const A &, const A &); int main() { A a, b; return a != b; }
