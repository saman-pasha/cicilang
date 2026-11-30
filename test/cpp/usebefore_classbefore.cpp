int f() { return sizeof(Later); }
struct Later { int a; };
int main() { return f() - 4; }
