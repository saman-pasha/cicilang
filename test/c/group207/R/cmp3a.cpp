// THE TOKEN <=> AT C++17 (1.6.219)
struct R { int v; };
bool a(int x, int y) { return (x <=> y) < 0; }
bool b(int x, int y) { return x <=> y; }
int c = 1 <=> 2;
int main() { return 0; }
