struct A { int x, y; };
int main() { A &r = {5, 6}; return r.x; }
