struct R { int k; int &r; };
struct O { R a; };
int main() { O o = { 1 }; (void)o; return 0; }
