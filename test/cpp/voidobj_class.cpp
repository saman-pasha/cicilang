void g() {}
class Fo { public: int operator()(int x) const { return x; } } fo;
int main() { return fo(g()); }
