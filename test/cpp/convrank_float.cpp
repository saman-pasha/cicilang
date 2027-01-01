struct D { operator double() const { return 1.5; } };
int g(long) { return 1; }
int g(float) { return 2; }
int main() { D d; return g(d); }
