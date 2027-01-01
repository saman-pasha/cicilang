struct A {};
int f(double) { return 1; }
int g() { return f(A{}); }
int f(A) { return 2; }
int main() { return g(); }
