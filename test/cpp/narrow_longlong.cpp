enum E { e0 };
int main() { int x{e0}; char c{e0}; long long ll = 1LL << 40; int y{ll}; return x + c + y; }
