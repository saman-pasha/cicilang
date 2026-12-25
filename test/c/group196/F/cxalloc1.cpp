constexpr int a() { int *p = new int(3); int r = *p; delete p; return r; }
constexpr int b() { int *p = new int[2]{1, 2}; int r = p[5]; delete[] p; return r; }
static_assert(a() == 3);
static_assert(b() == 3);
constexpr int x = a();
constexpr int y = b();
int z = a();
const int w = a();
int main() { return z + w; }
