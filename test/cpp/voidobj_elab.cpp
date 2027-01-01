void g() {}
struct Fo { int operator()(int x) const { return x; } };
struct Fo fo;
int main() { return fo(g()); }
